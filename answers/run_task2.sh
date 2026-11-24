#!/bin/bash

set -uo pipefail

export LC_ALL=C

cd "$(dirname "$0")"


# ==================================
# 1. Experiment settings
# ==================================

ITERS=${ITERS:-20000000}

REPS=${REPS:-10}

VARIANTS=${VARIANTS:-"0 1 2"}

WORKLOADS=${WORKLOADS:-"1 10"}

OUT=${OUT:-results/task2}


# ==================================
# 2. Check required files
# ==================================

if [ ! -f task2.c ] || [ ! -f benchmark.h ]; then

    echo "ERROR: task2.c or benchmark.h is missing"

    exit 1

fi


# Preserve previous results

if [ -e "$OUT" ]; then

    OUT="${OUT}_$(date +%Y%m%d_%H%M%S)_$$"

fi

mkdir -p "$OUT"

exec > >(tee "$OUT/full_terminal.log") 2>&1


# ==================================
# 3. System information
# ==================================

echo "===== SYSTEM INFORMATION ====="

lscpu | tee "$OUT/lscpu.txt"

lscpu -e > "$OUT/lscpu_e.txt"

gcc --version | tee "$OUT/gcc_version.txt"

uname -a > "$OUT/system.txt"

nproc > "$OUT/nproc.txt"

taskset -pc $$ > "$OUT/affinity.txt" 2>&1

cp task2.c benchmark.h run_task2.sh "$OUT/"

echo ""
echo "Iterations: $ITERS"
echo "Repetitions: $REPS"
echo "Variants: $VARIANTS"
echo "Workloads: $WORKLOADS"


# ==================================
# 4. Check perf availability
# ==================================

EVENTS=""

if command -v perf >/dev/null 2>&1; then

    if perf stat \
        -e task-clock,context-switches,cycles,instructions,cache-misses \
        -- true > "$OUT/perf_probe.txt" 2>&1
    then

        EVENTS="task-clock,context-switches,cycles,instructions,cache-misses"

    elif perf stat \
        -e task-clock,context-switches \
        -- true > "$OUT/perf_basic_probe.txt" 2>&1
    then

        EVENTS="task-clock,context-switches"

    fi

fi


if [ -n "$EVENTS" ]; then

    echo "Perf available: $EVENTS" |
        tee "$OUT/perf_status.txt"

    echo "Perf measures the whole process, including serial reference."

else

    echo "Perf unavailable." |
        tee "$OUT/perf_status.txt"

    echo "Using getrusage CPU time and context switches."

fi


# ==================================
# 5. Create CSV files
# ==================================

echo "lock,N,F,run,time_s,ops_min,ops_max,ok" \
    > "$OUT/runs.csv"

echo "lock,W,run,expected_total,actual_total,expected_hist,actual_hist,mismatched_buckets,expected_max,actual_max,ok" \
    > "$OUT/details.csv"


# ==================================
# 6. Compile and run all variants
# ==================================

for v in $VARIANTS
do

    if [ "$v" -eq 0 ]; then

        name="plain"

    elif [ "$v" -eq 1 ]; then

        name="volatile"

    elif [ "$v" -eq 2 ]; then

        name="atomic"

    else

        echo "Invalid variant: $v"

        exit 1

    fi


    echo ""
    echo "===== COMPILING $name ====="


    # Compile executable

    gcc -std=c11 -O2 -Wall -Wextra -pthread \
        -DVARIANT="$v" \
        -DTOTAL_ITERS="${ITERS}ULL" \
        task2.c \
        -o "task2_$name" \
        2>&1 | tee "$OUT/build_$name.txt"

    if [ $? -ne 0 ]; then

        echo "Compilation failed"

        exit 1

    fi


    # Generate optimized assembly

    gcc -std=c11 -O2 -Wall -Wextra -pthread \
        -DVARIANT="$v" \
        -DTOTAL_ITERS="${ITERS}ULL" \
        -S task2.c \
        -o "$OUT/$name.s" || exit 1


    # Extract relevant assembly instructions

    grep -n -E 'occupied|last|xchg|mfence' \
        "$OUT/$name.s" \
        > "$OUT/assembly_$name.txt" || true


    # Test both workloads

    for W in $WORKLOADS
    do

        if [ "$W" -eq 1 ]; then

            F="0.5"

        elif [ "$W" -eq 10 ]; then

            F="0.1"

        else

            echo "Invalid W: $W"

            exit 1

        fi


        # Repeat experiments

        for run in $(seq 1 "$REPS")
        do

            echo ""
            echo "================================="
            echo "LOCK: $name"
            echo "W: $W"
            echo "F: $F"
            echo "RUN: $run / $REPS"
            echo "================================="


            base="$OUT/${name}_W${W}_run${run}"

            logfile="$base.txt"


            # Run experiment

            if [ -n "$EVENTS" ]; then

                timeout 120s \
                    perf stat \
                    -e "$EVENTS" \
                    -o "$base.perf.txt" \
                    -- "./task2_$name" "$W" "$run" \
                    2>&1 | tee "$logfile"

                status=$?

                if [ -f "$base.perf.txt" ]; then

                    cat "$base.perf.txt"

                fi

            else

                timeout 120s \
                    "./task2_$name" "$W" "$run" \
                    2>&1 | tee "$logfile"

                status=$?

            fi


            # Save completed results

            if [ "$status" -eq 0 ] &&
               grep -q '^CSV,' "$logfile"
            then

                grep '^CSV,' "$logfile" |
                    cut -d',' -f2- \
                    >> "$OUT/runs.csv"

                grep '^DETAIL,' "$logfile" |
                    cut -d',' -f2- \
                    >> "$OUT/details.csv"

            else

                if [ "$status" -eq 124 ] ||
                   [ "$status" -eq 142 ]
                then

                    result="timeout"

                else

                    result="error"

                fi

                echo "RESULT: $result"
                echo "Exit status: $status"

                echo "peterson_$name,2,$F,$run,$result,,,0" \
                    >> "$OUT/runs.csv"

            fi

        done

    done

done


# ==================================
# 7. Print raw results
# ==================================

echo ""
echo "===== ALL RAW RESULTS ====="

cat "$OUT/runs.csv"

echo ""
echo "===== DETAILED CORRECTNESS ====="

cat "$OUT/details.csv"


# ==================================
# 8. Summarize results using Python
# ==================================

python3 - "$OUT" <<'PY'

import csv
import sys

from statistics import median

folder = sys.argv[1]

groups = {}

with open(folder + "/runs.csv") as f:

    for row in csv.DictReader(f):

        key = (row["lock"], row["F"])

        if key not in groups:
            groups[key] = []

        groups[key].append(row)


with open(folder + "/summary.csv", "w") as f:

    writer = csv.writer(f)

    writer.writerow([
        "lock",
        "F",
        "runs",
        "passed",
        "wrong_result",
        "timeouts",
        "other_errors",
        "all_correct",
        "median_pass_time_s"
    ])

    for key, rows in groups.items():

        lock, F = key

        passed = 0
        wrong = 0
        timeouts = 0
        errors = 0

        times = []

        for row in rows:

            if row["time_s"] == "timeout":

                timeouts += 1

            elif row["time_s"] == "error":

                errors += 1

            elif row["ok"] == "1":

                passed += 1

                times.append(float(row["time_s"]))

            else:

                wrong += 1

        if times:

            med = round(median(times), 6)

        else:

            med = "NA"

        if passed == len(rows):

            all_correct = "YES"

        else:

            all_correct = "NO"

        writer.writerow([
            lock,
            F,
            len(rows),
            passed,
            wrong,
            timeouts,
            errors,
            all_correct,
            med
        ])


        print("\n=================================")
        print("Lock:", lock)
        print("F:", F)
        print("Total runs:", len(rows))
        print("Passed:", passed)
        print("Wrong results:", wrong)
        print("Timeouts:", timeouts)
        print("Other errors:", errors)
        print("All correct:", all_correct)
        print("Median successful time:", med)
        print("=================================")

PY


# ==================================
# 9. Final summary
# ==================================

echo ""
echo "===== FINAL SUMMARY ====="

cat "$OUT/summary.csv"

echo ""
echo "All results saved in: $OUT"