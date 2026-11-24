#!/bin/bash

set -euo pipefail

export LC_ALL=C

cd "$(dirname "$0")"

=

ITERS=${ITERS:-20000000}

REPS=${REPS:-3}

H=$(nproc)

H2=$((2 * H))

LOCKS="tas ttas backoff ticket mutex"

MODE=${1:-main}

if [ "$MODE" = "test" ]; then

    ITERS=100000
    REPS=1

    OUT=${OUT:-results/task3_test}

elif [ "$MODE" = "main" ]; then

    OUT=${OUT:-results/task3}

else

    echo "Usage: ./run_task3.sh [test]"
    exit 1

fi



for file in task3.c benchmark.h plots_task3.py
do

    if [ ! -f "$file" ]; then

        echo "Missing file: $file"

        exit 1

    fi

done


if [ "$H2" -gt 256 ] &&
   [ "$MODE" = "main" ]; then

    echo "Too many threads for MAX_THREADS"

    exit 1

fi


# Preserve previous results

if [ -e "$OUT" ]; then

    OUT="${OUT}_$(date +%Y%m%d_%H%M%S)_$$"

fi

mkdir -p "$OUT"

exec > >(tee "$OUT/full_terminal.log") 2>&1




echo "===== SYSTEM INFORMATION ====="

lscpu | tee "$OUT/lscpu.txt"

lscpu -e | tee "$OUT/lscpu_e.txt"

gcc --version | tee "$OUT/gcc_version.txt"

uname -a > "$OUT/system.txt"

taskset -pc $$ > "$OUT/affinity.txt" 2>&1 || true


GOVERNOR="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"

if [ -r "$GOVERNOR" ]; then

    cat "$GOVERNOR" |
        tee "$OUT/governor.txt"

else

    echo "Governor unavailable" |
        tee "$OUT/governor.txt"

fi


cp task3.c benchmark.h run_task3.sh plots_task3.py "$OUT/"


echo ""
echo "===== EXPERIMENT SETTINGS ====="

echo "Mode: $MODE"
echo "H: $H"
echo "2H: $H2"
echo "Iterations: $ITERS"
echo "Repetitions: $REPS"
echo "Locks: $LOCKS"
echo "Pinning: none"


cat > "$OUT/settings.txt" <<EOF
MODE=$MODE
H=$H
H2=$H2
ITERS=$ITERS
REPS=$REPS
EOF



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

    echo "Perf includes the whole process."
    echo "Internal timing excludes correctness reference."

else

    echo "Perf unavailable." |
        tee "$OUT/perf_status.txt"

    echo "Using getrusage CPU time and context switches."

fi




echo ""
echo "===== COMPILING WITH PAUSE ====="

gcc -std=c11 -O2 -Wall -Wextra -pthread \
    -DUSE_PAUSE \
    task3.c \
    -o task3_pause \
    2>&1 | tee "$OUT/build_pause.txt"


echo ""
echo "===== COMPILING WITHOUT PAUSE ====="

gcc -std=c11 -O2 -Wall -Wextra -pthread \
    task3.c \
    -o task3_nopause \
    2>&1 | tee "$OUT/build_nopause.txt"


# Generate assembly files

gcc -std=c11 -O2 -pthread \
    -DUSE_PAUSE \
    -S task3.c \
    -o "$OUT/pause.s"


gcc -std=c11 -O2 -pthread \
    -S task3.c \
    -o "$OUT/nopause.s"



echo "lock,N,F,run,time_s,ops_min,ops_max,ok,experiment,pause,ops_total,expected_total,actual_total,expected_hist,actual_hist,mismatched_buckets,expected_max,actual_max,cpu_time_s,context_switches,max_min,jain" \
    > "$OUT/runs.csv"


echo "experiment,lock,N,pause,run,thread_id,operations" \
    > "$OUT/thread_counts.csv"

=

run_case()
{
    local experiment="$1"
    local mode="$2"
    local lock="$3"
    local n="$4"
    local w="$5"
    local pause="$6"
    local run="$7"

    local F
    local logfile
    local base
    local status
    local csv
    local metrics
    local result
    local iters

    iters="$ITERS"

    if [ "$w" -eq 0 ]; then

        F="NA"
        iters=0

    elif [ "$w" -eq 1 ]; then

        F="0.5"

    else

        F="0.1"

    fi


    echo ""
    echo "======================================"
    echo "EXPERIMENT: $experiment"
    echo "LOCK: $lock"
    echo "N: $n"
    echo "W: $w"
    echo "F: $F"
    echo "PAUSE: $pause"
    echo "RUN: $run / $REPS"
    echo "======================================"


    base="$OUT/${experiment}_${lock}_N${n}_${pause}_run${run}"

    logfile="$base.txt"


    local cmd=(
        "./task3_${pause}"
        "$mode"
        "$lock"
        "$n"
        "$w"
        "$run"
        "$iters"
    )


    if [ -n "$EVENTS" ]; then

        cmd=(
            perf stat
            -e "$EVENTS"
            -o "$base.perf.txt"
            --
            "${cmd[@]}"
        )

    fi


    status=0

    timeout --kill-after=5s 120s \
        "${cmd[@]}" \
        2>&1 | tee "$logfile" || status=$?


    if [ -f "$base.perf.txt" ]; then

        cat "$base.perf.txt"

    fi


    csv=$(sed -n 's/^CSV,//p' "$logfile")

    metrics=$(sed -n 's/^METRICS,//p' "$logfile")


    # Save successful or completed incorrect runs

    if [ "$status" -eq 0 ] &&
       [ -n "$csv" ] &&
       [ -n "$metrics" ]
    then

        echo "$csv,$experiment,$pause,$metrics" \
            >> "$OUT/runs.csv"


        while IFS=, read -r tag tid count
        do

            echo "$experiment,$lock,$n,$pause,$run,$tid,$count" \
                >> "$OUT/thread_counts.csv"

        done < <(grep '^THREAD,' "$logfile" || true)


    # Save timeout or other execution error

    else

        if [ "$status" -eq 124 ] ||
           [ "$status" -eq 142 ] ||
           grep -q 'PARALLEL_TIMEOUT' "$logfile"
        then

            result="timeout"

        else

            result="error"

        fi

        echo "RESULT: $result"
        echo "Exit status: $status"


        {
            printf '%s' "$lock,$n,$F,$run,$result,,,0,$experiment,$pause"

            for ((j=0; j<12; j++))
            do
                printf ','
            done

            printf '\n'

        } >> "$OUT/runs.csv"

    fi
}



if [ "$MODE" = "test" ]; then

    echo ""
    echo "===== SMALL CORRECTNESS TEST ====="


    run_case serial serial serial 1 10 pause 1


    for lock in $LOCKS
    do

        run_case \
            test_fixed fixed "$lock" \
            2 10 pause 1

    done


    for lock in $LOCKS
    do

        run_case \
            fairness fair "$lock" \
            2 0 pause 1

    done


    run_case \
        test_fixed fixed ttas \
        2 10 nopause 1




else

    # Serial reference

    echo ""
    echo "===== SERIAL REFERENCE ====="

    for run in $(seq 1 "$REPS")
    do

        run_case \
            serial serial serial \
            1 10 pause "$run"

    done


    # Task 3a: uncontended lock cost

    echo ""
    echo "===== TASK 3A: UNCONTENDED COST ====="

    for lock in $LOCKS
    do

        for run in $(seq 1 "$REPS")
        do

            run_case \
                uncontended fixed "$lock" \
                1 10 pause "$run"

        done

    done


    # Task 3b: fairness

    echo ""
    echo "===== TASK 3B: FAIRNESS ====="

    for lock in $LOCKS
    do

        for n in "$H" "$H2"
        do

            for run in $(seq 1 "$REPS")
            do

                run_case \
                    fairness fair "$lock" \
                    "$n" 0 pause "$run"

            done

        done

    done


    # TTAS pause comparison

    echo ""
    echo "===== TTAS PAUSE COMPARISON ====="

    for n in "$H" "$H2"
    do

        for pause in pause nopause
        do

            for run in $(seq 1 "$REPS")
            do

                run_case \
                    pause_comparison fixed ttas \
                    "$n" 10 "$pause" "$run"

            done

        done

    done

fi



echo ""
echo "===== ASSEMBLY EVIDENCE ====="

{
    for variant in pause nopause
    do

        echo ""
        echo "===== $variant ====="

        grep -n -E '1099511628211|xchg|xadd|pause' \
            "$OUT/$variant.s" || true

        echo "===== TAKE LOCK ====="

        sed -n '/^take_lock:/,/\.size.*take_lock/p' \
            "$OUT/$variant.s"

        echo "===== RELEASE LOCK ====="

        sed -n '/^release_lock:/,/\.size.*release_lock/p' \
            "$OUT/$variant.s"

    done

} | tee "$OUT/assembly_analysis.txt"




echo ""
echo "===== ALL RAW RESULTS ====="

cat "$OUT/runs.csv"


echo ""
echo "===== PER-THREAD OPERATIONS ====="

cat "$OUT/thread_counts.csv"




echo ""
echo "===== ANALYSIS AND PLOTS ====="

python3 plots_task3.py "$OUT"




echo ""
echo "===== FINAL SUMMARY ====="

cat "$OUT/summary.csv"

echo ""
echo "TASK 3 EXECUTION FINISHED"

echo "All results saved in: $OUT"