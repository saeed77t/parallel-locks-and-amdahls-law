#!/bin/bash
set -euo pipefail
export LC_ALL=C

cd "$(dirname "$0")"

ITERS=${ITERS:-20000000}
REPS=${REPS:-3}
H=$(nproc)
H2=$((2 * H))
LOCKS="tas ttas backoff ticket mutex"
WORKLOADS="1 10"

# Build sorted unique thread list: 1, 2, 4, 8, H, 2H
THREADS=$(printf "%s\n" 1 2 4 8 "$H" "$H2" | sort -n -u | tr '\n' ' ')

MODE=${1:-main}

if [ "$MODE" = "test" ]; then
    ITERS=200000
    REPS=1
    OUT=${OUT:-results/task4_test}
elif [ "$MODE" = "main" ]; then
    OUT=${OUT:-results/task4}
else
    echo "Usage: ./run_task4.sh [test|main]"
    exit 1
fi

for file in task4.c benchmark.h plots_task4.py; do
    if [ ! -f "$file" ]; then
        echo "Missing file: $file"
        exit 1
    fi
done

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
    cat "$GOVERNOR" | tee "$OUT/governor.txt"
else
    echo "Governor unavailable" | tee "$OUT/governor.txt"
fi

cp task4.c benchmark.h run_task4.sh plots_task4.py "$OUT/"

echo ""
echo "===== EXPERIMENT SETTINGS ====="
echo "Mode: $MODE"
echo "H: $H | 2H: $H2"
echo "Threads: $THREADS"
echo "Workloads (W): $WORKLOADS"
echo "Locks: $LOCKS"
echo "Iterations: $ITERS | Repetitions: $REPS"

cat > "$OUT/settings.txt" <<EOF
MODE=$MODE
H=$H
H2=$H2
ITERS=$ITERS
REPS=$REPS
THREADS=$THREADS
EOF

# Check perf availability
EVENTS=""
if command -v perf >/dev/null 2>&1; then
    if perf stat -e task-clock,context-switches,cycles,instructions,cache-misses \
        -- true > "$OUT/perf_probe.txt" 2>&1; then
        EVENTS="task-clock,context-switches,cycles,instructions,cache-misses"
    elif perf stat -e task-clock,context-switches \
        -- true > "$OUT/perf_basic_probe.txt" 2>&1; then
        EVENTS="task-clock,context-switches"
    fi
fi

if [ -n "$EVENTS" ]; then
    echo "Perf available: $EVENTS" | tee "$OUT/perf_status.txt"
else
    echo "Perf unavailable. Using getrusage fallback." | tee "$OUT/perf_status.txt"
fi

echo ""
echo "===== COMPILING TASK 4 (WITH -DUSE_PAUSE) ====="
gcc -std=c11 -O2 -Wall -Wextra -pthread -DUSE_PAUSE \
    task4.c -o task4_bench 2>&1 | tee "$OUT/build.log"

# Prepare CSV header
echo "lock,N,F,run,time_s,ops_min,ops_max,ok,W,ops_total,expected_hist,actual_hist,mismatched_buckets,cpu_time_s,context_switches" \
    > "$OUT/runs.csv"

run_case() {
    local mode="$1"
    local lock="$2"
    local n="$3"
    local w="$4"
    local run="$5"
    local ref="$6"
    local F

    if [ "$w" -eq 1 ]; then F="0.5"; else F="0.1"; fi

    echo ""
    echo "--------------------------------------"
    echo "LOCK=$lock | F=$F (W=$w) | N=$n | RUN=$run/$REPS"
    echo "--------------------------------------"

    local base="$OUT/${lock}_F${F}_N${n}_run${run}"
    local logfile="$base.txt"
    local cmd=("./task4_bench" "$mode" "$lock" "$n" "$w" "$run" "$ITERS" "$ref")

    if [ -n "$EVENTS" ]; then
        cmd=(perf stat -e "$EVENTS" -o "$base.perf.txt" -- "${cmd[@]}")
    fi

    local status=0
    timeout --kill-after=5s 90s "${cmd[@]}" 2>&1 | tee "$logfile" || status=$?

    local csv metrics result
    csv=$(sed -n 's/^CSV,//p' "$logfile" || true)
    metrics=$(sed -n 's/^METRICS,//p' "$logfile" || true)

    if [ "$status" -eq 0 ] && [ -n "$csv" ] && [ -n "$metrics" ]; then
        echo "$csv,$w,$metrics" >> "$OUT/runs.csv"
    else
        if [ "$status" -eq 124 ] || [ "$status" -eq 142 ] || grep -q 'PARALLEL_TIMEOUT' "$logfile"; then
            result="timeout"
        else
            result="error"
        fi
        echo "RESULT: $result (exit=$status)"
        echo "$lock,$n,$F,$run,$result,,,0,$w,,,,,," >> "$OUT/runs.csv"
    fi
}

# Step 1: Generate exact serial reference files once per W
echo ""
echo "===== GENERATING SERIAL REFERENCES ====="
for W in $WORKLOADS; do
    ./task4_bench makeref serial 1 "$W" 1 "$ITERS" "$OUT/ref_W${W}.txt"
done

# Step 2: Run Serial Baselines (3x for F=0.5 and 3x for F=0.1)
echo ""
echo "===== SERIAL BASELINES ====="
for W in $WORKLOADS; do
    for run in $(seq 1 "$REPS"); do
        run_case serial serial 1 "$W" "$run" "$OUT/ref_W${W}.txt"
    done
done

# Step 3: Full Amdahl Sweep (5 locks x all N x both F x 3 reps)
echo ""
echo "===== TASK 4: AMDAHL SWEEP ====="
for W in $WORKLOADS; do
    for lock in $LOCKS; do
        for n in $THREADS; do
            for run in $(seq 1 "$REPS"); do
                run_case fixed "$lock" "$n" "$W" "$run" "$OUT/ref_W${W}.txt"
            done
        done
    done
done

echo ""
echo "===== RUNNING ANALYSIS AND PLOTS ====="
python3 plots_task4.py "$OUT"

echo ""
echo "TASK 4 EXECUTION FINISHED"
echo "All results saved in: $OUT"