#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

MODE="main"
if [[ "${1:-}" == "--test" || "${TEST:-0}" == "1" ]]; then
    MODE="test"
fi

RES="$SCRIPT_DIR/results"
if [[ "$MODE" == "test" ]]; then
    ITERS=${ITERS:-200000}
    CAL_ITERS=${CAL_ITERS:-50000}
    REPS=${REPS:-1}
    OUT="$RES/task1a_test"
    PLOTS_DIR="$RES/plots_test"
    PLOTS_ARG="--test"
else
    ITERS=${ITERS:-16000000}
    CAL_ITERS=${CAL_ITERS:-2000000}
    REPS=${REPS:-3}
    OUT="$RES/task1a"
    PLOTS_DIR="$RES/plots"
    PLOTS_ARG=""
fi

mkdir -p "$OUT" "$PLOTS_DIR"

exec > >(tee "$OUT/full_terminal.log") 2>&1

echo "========================================"
echo "TASK 1A - CALIBRATION & SERIAL BASELINE ($MODE)"
echo "========================================"
date

make -C "$SCRIPT_DIR" all assembly

lscpu > "$OUT/lscpu.txt"
lscpu -e > "$OUT/lscpu_e.txt"
nproc > "$OUT/nproc.txt"
getconf LEVEL1_DCACHE_LINESIZE > "$OUT/cache_line_size.txt" 2>/dev/null || echo 64 > "$OUT/cache_line_size.txt"
gcc --version > "$OUT/gcc_version.txt"
uname -a > "$OUT/uname.txt"
taskset -pc $$ > "$OUT/affinity.txt" 2>&1 || true

GOV="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
if [[ -r "$GOV" ]]; then
    cat "$GOV" > "$OUT/governor.txt"
else
    echo "Unavailable in Docker/WSL2 ($GOV not present)" > "$OUT/governor.txt"
fi

PERF_BIN=""
PERF_EVENTS=""
if command -v perf >/dev/null 2>&1; then PERF_BIN="$(command -v perf)"; fi
for cand in /usr/lib/linux-tools/*/perf; do
    if [[ -x "$cand" ]]; then PERF_BIN="$cand"; fi
done
if [[ -n "$PERF_BIN" ]]; then
    if "$PERF_BIN" stat -e task-clock,context-switches,cycles,instructions,cache-misses -- true > "$OUT/perf_probe.txt" 2>&1; then
        PERF_EVENTS="task-clock,context-switches,cycles,instructions,cache-misses"
    elif "$PERF_BIN" stat -e task-clock,context-switches -- true >> "$OUT/perf_probe.txt" 2>&1; then
        PERF_EVENTS="task-clock,context-switches"
    fi
else
    echo "perf not found" > "$OUT/perf_probe.txt"
fi

if [[ -n "$PERF_EVENTS" ]]; then
    echo "Perf available: $PERF_EVENTS ($PERF_BIN)" | tee "$OUT/perf_status.txt"
else
    echo "Perf unavailable/denied; using getrusage(RUSAGE_THREAD) fallback." | tee "$OUT/perf_status.txt"
fi

if [[ "$MODE" == "main" ]]; then
    cp "$OUT/lscpu.txt" "$OUT/lscpu_e.txt" "$OUT/nproc.txt" "$OUT/cache_line_size.txt" \
       "$OUT/gcc_version.txt" "$OUT/uname.txt" "$OUT/affinity.txt" "$OUT/governor.txt" \
       "$OUT/perf_probe.txt" "$OUT/perf_status.txt" "$RES/"
fi

FIRST_CPU=$(python3 - "$OUT/lscpu_e.txt" <<'PY'
import sys
with open(sys.argv[1]) as f:
    lines = [l.strip() for l in f if l.strip()]
hdr = lines[0].split()
i_cpu = hdr.index("CPU")
i_on = hdr.index("ONLINE") if "ONLINE" in hdr else None
for ln in lines[1:]:
    p = ln.split()
    if i_on is not None and p[i_on].lower() != "yes":
        continue
    print(p[i_cpu])
    break
PY
)

taskset -c "$FIRST_CPU" "$SCRIPT_DIR/build/task1a" "$ITERS" "$CAL_ITERS" "$REPS" | tee "$OUT/task1a_output.txt"

echo "W,run,C,T_private_ns,T_shared_ns,F_measured" > "$OUT/calibration_scan.csv"
grep '^CAL,' "$OUT/task1a_output.txt" | cut -d',' -f2- >> "$OUT/calibration_scan.csv"

echo "W,C,T_private_ns,T_shared_ns,F_measured" > "$OUT/calibration_summary.csv"
grep '^CALSUM,' "$OUT/task1a_output.txt" | cut -d',' -f2- >> "$OUT/calibration_summary.csv"

echo "target_F,W,C,run,F_measured,serial_time_s,ok" > "$OUT/runs.csv"
grep '^CSV,' "$OUT/task1a_output.txt" | cut -d',' -f2- >> "$OUT/runs.csv"

CAL_LINE=$(grep '^CALIBRATED,' "$OUT/task1a_output.txt")
W50=$(echo "$CAL_LINE" | sed -n 's/.*W50=\([0-9]*\).*/\1/p')
W10=$(echo "$CAL_LINE" | sed -n 's/.*W10=\([0-9]*\).*/\1/p')
F50_MEAS=$(echo "$CAL_LINE" | sed -n 's/.*F50=\([0-9.]*\).*/\1/p')
F10_MEAS=$(echo "$CAL_LINE" | sed -n 's/.*F10=\([0-9.]*\).*/\1/p')

cat > "$OUT/calibrated_W.env" <<EOF
W50=$W50
W10=$W10
F50_MEAS=$F50_MEAS
F10_MEAS=$F10_MEAS
SERIAL_ITERS=$ITERS
EOF

python3 "$SCRIPT_DIR/plots_task1a.py" $PLOTS_ARG
echo "Task 1a finished ($MODE). Calibrated W50=$W50 (F=$F50_MEAS), W10=$W10 (F=$F10_MEAS)"
