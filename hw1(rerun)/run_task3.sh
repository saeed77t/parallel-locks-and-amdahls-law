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
    REPS=${REPS:-1}
    FAIR_MS=${FAIR_MS:-50}
    OUT="$RES/task3_test"
    REF_DIR="$RES/refs_test"
    PLOTS_DIR="$RES/plots_test"
    CAL_ENV="$RES/task1a_test/calibrated_W.env"
    PLOTS_ARG="--test"
else
    ITERS=${ITERS:-16000000}
    REPS=${REPS:-3}
    FAIR_MS=${FAIR_MS:-1000}
    OUT="$RES/task3"
    REF_DIR="$RES/refs"
    PLOTS_DIR="$RES/plots"
    CAL_ENV="$RES/task1a/calibrated_W.env"
    PLOTS_ARG=""
fi

mkdir -p "$OUT" "$REF_DIR" "$PLOTS_DIR"

exec > >(tee "$OUT/full_terminal.log") 2>&1

make -C "$SCRIPT_DIR" all assembly

W10=9
if [[ -f "$CAL_ENV" ]]; then
    # shellcheck disable=SC1090
    source "$CAL_ENV"
elif [[ -f "$RES/task1a/calibrated_W.env" ]]; then
    # shellcheck disable=SC1091
    source "$RES/task1a/calibrated_W.env"
fi

lscpu > "$OUT/lscpu.txt"
lscpu -e > "$OUT/lscpu_e.txt"
LOCKS="tas ttas backoff ticket mutex"

GOV="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
if [[ -r "$GOV" ]]; then cat "$GOV" > "$OUT/governor.txt"; else echo "Unavailable in Docker/WSL2" > "$OUT/governor.txt"; fi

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
fi

eval "$(python3 - "$OUT/lscpu_e.txt" <<'PY'
import sys
with open(sys.argv[1]) as f:
    lines = [l.strip() for l in f if l.strip()]
hdr = lines[0].split()
i_cpu, i_sock, i_core = hdr.index("CPU"), hdr.index("SOCKET"), hdr.index("CORE")
i_on = hdr.index("ONLINE") if "ONLINE" in hdr else None
rows = []
for ln in lines[1:]:
    p = ln.split()
    if i_on is not None and p[i_on].lower() != "yes":
        continue
    rows.append((int(p[i_cpu]), p[i_sock], int(p[i_core])))
seen = {}
for cpu, s, c in rows:
    seen.setdefault((s, c), cpu)
phys = list(seen.values())
all_cpus = ",".join(str(c) for c, _, _ in rows)
print(f"H={len(rows)}")
print(f"MASK_1={phys[0]}")
print(f"MASK_ALL={all_cpus}")
PY
)"
H2=$((2 * H))

cat > "$OUT/settings.txt" <<EOF
MODE=$MODE
H=$H
H2=$H2
ITERS=$ITERS
REPS=$REPS
FAIR_MS=$FAIR_MS
W10=$W10
EOF

"$SCRIPT_DIR/build/task3_pause" makeref serial 1 "$W10" 1 "$ITERS" "$REF_DIR/ref_task3_W${W10}.txt"

echo "lock,N,F,run,time_s,ops_min,ops_max,ok,experiment,pause,ops_total,expected_total,actual_total,expected_hist,actual_hist,mismatched_buckets,expected_max,actual_max,cpu_time_s,context_switches,max_min,jain" > "$OUT/runs.csv"
echo "experiment,lock,N,pause,run,thread_id,operations" > "$OUT/thread_counts.csv"

run_case() {
    local exp="$1" mode="$2" lock="$3" n="$4" w="$5" pause="$6" run="$7" flabel="$8"
    local iters="$ITERS" ref="$REF_DIR/ref_task3_W${w}.txt"
    if [[ "$w" -eq 0 ]]; then iters=0; ref="-"; fi
    local mask="$MASK_ALL"
    if [[ "$n" -eq 1 ]]; then mask="$MASK_1"; fi
    local log="$OUT/${exp}_${lock}_N${n}_${pause}_r${run}.txt"
    local cmd=("$SCRIPT_DIR/build/task3_${pause}" "$mode" "$lock" "$n" "$w" "$run" "$iters" "$ref" "$flabel" "$FAIR_MS")
    if [[ -n "$PERF_EVENTS" ]]; then
        cmd=("$PERF_BIN" stat -e "$PERF_EVENTS" -o "${log%.txt}.perf.txt" -- "${cmd[@]}")
    fi
    local st=0
    timeout --kill-after=5s 90s taskset -c "$mask" "${cmd[@]}" 2>&1 | tee "$log" || st=$?
    local csv metrics
    csv=$(sed -n 's/^CSV,//p' "$log" || true)
    metrics=$(sed -n 's/^METRICS,//p' "$log" || true)
    if [[ "$st" -eq 0 && -n "$csv" && -n "$metrics" ]]; then
        echo "$csv,$exp,$pause,$metrics" >> "$OUT/runs.csv"
        while IFS=, read -r _tag tid cnt; do
            echo "$exp,$lock,$n,$pause,$run,$tid,$cnt" >> "$OUT/thread_counts.csv"
        done < <(grep '^THREAD,' "$log" || true)
    else
        local res="error"
        if [[ "$st" -eq 124 || "$st" -eq 142 ]] || grep -q 'PARALLEL_TIMEOUT' "$log"; then res="timeout"; fi
        echo "$lock,$n,$flabel,$run,$res,,,0,$exp,$pause,,,,,,,,,,,," >> "$OUT/runs.csv"
    fi
}

for run in $(seq 1 "$REPS"); do
    run_case serial serial serial 1 "$W10" pause "$run" "0.1"
done

for lock in $LOCKS; do
    for run in $(seq 1 "$REPS"); do
        run_case uncontended fixed "$lock" 1 "$W10" pause "$run" "0.1"
    done
done

for lock in $LOCKS; do
    for n in "$H" "$H2"; do
        for run in $(seq 1 "$REPS"); do
            run_case fairness fair "$lock" "$n" 0 pause "$run" "NA"
        done
    done
done

for n in "$H" "$H2"; do
    for pause in pause nopause; do
        for run in $(seq 1 "$REPS"); do
            run_case pause_comparison fixed ttas "$n" "$W10" "$pause" "$run" "0.1"
        done
    done
done

python3 "$SCRIPT_DIR/plots_task3.py" $PLOTS_ARG
echo "Task 3 finished ($MODE)."
