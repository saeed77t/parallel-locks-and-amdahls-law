#!/bin/bash
set -euo pipefail
export LC_ALL=C

cd "$(dirname "$0")"

H=$(nproc)
REPS=${REPS:-3}
HANDOFF_LOCK=${HANDOFF_LOCK:-ticket}
HANDOFF_DUR=${HANDOFF_DUR:-1.0}
FS_ITERS=${FS_ITERS:-200000000}

# False-sharing thread counts: 2, 4, H (sorted unique)
FS_THREADS=$(printf "%s\n" 2 4 "$H" | sort -n -u | tr '\n' ' ')

MODE=${1:-main}

if [ "$MODE" = "test" ]; then
    REPS=1
    HANDOFF_DUR=0.25
    FS_ITERS=20000000
    OUT=${OUT:-results/task5_test}
elif [ "$MODE" = "main" ]; then
    OUT=${OUT:-results/task5}
else
    echo "Usage: ./run_task5.sh [test|main]"
    exit 1
fi

for file in task5.c plots_task5.py; do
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

LINE_SIZE=$(getconf LEVEL1_DCACHE_LINESIZE 2>/dev/null || echo 64)
echo "L1 Data Cache Line Size: $LINE_SIZE bytes" | tee "$OUT/cache_line_size.txt"

GOVERNOR="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
if [ -r "$GOVERNOR" ]; then
    cat "$GOVERNOR" | tee "$OUT/governor.txt"
else
    echo "Governor unavailable" | tee "$OUT/governor.txt"
fi

cp task5.c run_task5.sh plots_task5.py "$OUT/"

# Auto-detect CPU topology masks from lscpu -e
eval "$(python3 - "$OUT/lscpu_e.txt" <<'PY'
import sys

rows = []
with open(sys.argv[1]) as f:
    lines = [ln.strip() for ln in f if ln.strip()]

header = lines[0].split()
idx_cpu = header.index("CPU")
idx_node = header.index("NODE")
idx_sock = header.index("SOCKET")
idx_core = header.index("CORE")
idx_on = header.index("ONLINE") if "ONLINE" in header else None

for ln in lines[1:]:
    parts = ln.split()
    if idx_on is not None and parts[idx_on].lower() != "yes":
        continue
    rows.append({
        "cpu": int(parts[idx_cpu]),
        "node": parts[idx_node],
        "sock": parts[idx_sock],
        "core": parts[idx_core],
    })

smt_mask = "NA"
diff_core_mask = "NA"
diff_numa_mask = "NA"

for i in range(len(rows)):
    for j in range(i + 1, len(rows)):
        a, b = rows[i], rows[j]
        if smt_mask == "NA" and a["sock"] == b["sock"] and a["core"] == b["core"]:
            smt_mask = f"{a['cpu']},{b['cpu']}"
        if diff_core_mask == "NA" and a["sock"] == b["sock"] and a["core"] != b["core"]:
            diff_core_mask = f"{a['cpu']},{b['cpu']}"
        if diff_numa_mask == "NA" and (a["sock"] != b["sock"] or a["node"] != b["node"]):
            diff_numa_mask = f"{a['cpu']},{b['cpu']}"

print(f"SMT_MASK={smt_mask}")
print(f"DIFF_CORE_MASK={diff_core_mask}")
print(f"DIFF_NUMA_MASK={diff_numa_mask}")
PY
)"

echo ""
echo "===== EXPERIMENT SETTINGS ====="
echo "Mode: $MODE | H: $H | Repetitions: $REPS"
echo "Task 5a Lock: $HANDOFF_LOCK | Duration: ${HANDOFF_DUR}s"
echo "Detected Masks -> SMT siblings: $SMT_MASK | Diff cores: $DIFF_CORE_MASK | Diff socket/NUMA: $DIFF_NUMA_MASK"
echo "Task 5b Threads: $FS_THREADS | Iters/thread: $FS_ITERS | Cache line: ${LINE_SIZE}B"

cat > "$OUT/settings.txt" <<EOF
MODE=$MODE
H=$H
REPS=$REPS
HANDOFF_LOCK=$HANDOFF_LOCK
HANDOFF_DUR=$HANDOFF_DUR
SMT_MASK=$SMT_MASK
DIFF_CORE_MASK=$DIFF_CORE_MASK
DIFF_NUMA_MASK=$DIFF_NUMA_MASK
FS_THREADS=$FS_THREADS
FS_ITERS=$FS_ITERS
LINE_SIZE=$LINE_SIZE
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
echo "===== COMPILING TASK 5 (WITH -DUSE_PAUSE) ====="
gcc -std=c11 -O2 -Wall -Wextra -pthread -DUSE_PAUSE \
    task5.c -o task5_bench 2>&1 | tee "$OUT/build.log"

# Save assembly to verify volatile loop in 5b and ticket lock in 5a
gcc -std=c11 -O2 -pthread -DUSE_PAUSE -S task5.c -o "$OUT/task5.s"

# CSV headers
echo "placement,mask,lock,N,run,time_s,ops_total,ops_0,ops_1,ns_per_handoff,cpu_s,context_switches,cpu_ids,ok,status" \
    > "$OUT/task5a_runs.csv"

echo "variant,N,line_size,iters_per_thread,run,time_s,ns_per_inc,cpu_s,context_switches,cpu_ids,ok,status" \
    > "$OUT/task5b_runs.csv"

run_5a_case() {
    local placement="$1"
    local mask="$2"
    local run="$3"

    echo ""
    echo "--------------------------------------"
    echo "TASK 5A | Placement=$placement | Mask=$mask | Lock=$HANDOFF_LOCK | Run=$run/$REPS"
    echo "--------------------------------------"

    local base="$OUT/5a_${placement}_run${run}"
    local logfile="$base.txt"
    local cmd=("./task5_bench" "handoff" "$HANDOFF_LOCK" "$HANDOFF_DUR" "$run")

    if [ -n "$EVENTS" ]; then
        cmd=(perf stat -e "$EVENTS" -o "$base.perf.txt" -- "${cmd[@]}")
    fi

    if [ "$mask" != "unpinned" ]; then
        cmd=(taskset -c "$mask" "${cmd[@]}")
    fi

    local status=0
    timeout --kill-after=5s 90s "${cmd[@]}" 2>&1 | tee "$logfile" || status=$?

    local csv
    csv=$(sed -n 's/^CSV5A,//p' "$logfile" || true)

    if [ "$status" -eq 0 ] && [ -n "$csv" ]; then
        echo "$placement,\"$mask\",$csv,ok" >> "$OUT/task5a_runs.csv"
    else
        local result="error"
        if [ "$status" -eq 124 ] || [ "$status" -eq 142 ] || grep -q 'PARALLEL_TIMEOUT' "$logfile"; then
            result="timeout"
        fi
        echo "RESULT: $result (exit=$status)"
        echo "$placement,\"$mask\",$HANDOFF_LOCK,2,$run,$result,,,,,,,,0,$result" >> "$OUT/task5a_runs.csv"
    fi
}

run_5b_case() {
    local variant="$1"
    local n="$2"
    local run="$3"

    echo ""
    echo "--------------------------------------"
    echo "TASK 5B | Variant=$variant | N=$n | Iters=$FS_ITERS | Run=$run/$REPS"
    echo "--------------------------------------"

    local base="$OUT/5b_${variant}_N${n}_run${run}"
    local logfile="$base.txt"
    local cmd=("./task5_bench" "$variant" "$n" "$FS_ITERS" "$run")

    if [ -n "$EVENTS" ]; then
        cmd=(perf stat -e "$EVENTS" -o "$base.perf.txt" -- "${cmd[@]}")
    fi

    local status=0
    timeout --kill-after=5s 90s "${cmd[@]}" 2>&1 | tee "$logfile" || status=$?

    local csv
    csv=$(sed -n 's/^CSV5B,//p' "$logfile" || true)

    if [ "$status" -eq 0 ] && [ -n "$csv" ]; then
        echo "$csv,ok" >> "$OUT/task5b_runs.csv"
    else
        local result="error"
        if [ "$status" -eq 124 ] || [ "$status" -eq 142 ] || grep -q 'PARALLEL_TIMEOUT' "$logfile"; then
            result="timeout"
        fi
        echo "RESULT: $result (exit=$status)"
        echo "$variant,$n,$LINE_SIZE,$FS_ITERS,$run,$result,,,,,0,$result" >> "$OUT/task5b_runs.csv"
    fi
}

echo ""
echo "===== RUNNING TASK 5A: LOCK HAND-OFF COST ====="
if [ "$SMT_MASK" != "NA" ]; then
    for run in $(seq 1 "$REPS"); do
        run_5a_case "smt_siblings" "$SMT_MASK" "$run"
    done
else
    echo "No SMT siblings detected on this CPU."
fi

if [ "$DIFF_CORE_MASK" != "NA" ]; then
    for run in $(seq 1 "$REPS"); do
        run_5a_case "diff_cores" "$DIFF_CORE_MASK" "$run"
    done
fi

if [ "$DIFF_NUMA_MASK" != "NA" ]; then
    for run in $(seq 1 "$REPS"); do
        run_5a_case "diff_socket_numa" "$DIFF_NUMA_MASK" "$run"
    done
else
    echo ""
    echo "Note: Single socket / single NUMA node detected -> 'diff_socket_numa' is N/A."
fi

for run in $(seq 1 "$REPS"); do
    run_5a_case "unpinned" "unpinned" "$run"
done

echo ""
echo "===== RUNNING TASK 5B: FALSE SHARING (PACKED VS. PADDED) ====="
for n in $FS_THREADS; do
    for variant in packed padded; do
        for run in $(seq 1 "$REPS"); do
            run_5b_case "$variant" "$n" "$run"
        done
    done
done

echo ""
echo "===== RUNNING ANALYSIS AND PLOTS ====="
python3 plots_task5.py "$OUT"

echo ""
echo "TASK 5 EXECUTION FINISHED"
echo "All results saved in: $OUT"