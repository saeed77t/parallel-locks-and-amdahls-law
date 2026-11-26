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
    OUT="$RES/task4_test"
    REF_DIR="$RES/refs_test"
    PLOTS_DIR="$RES/plots_test"
    CAL_ENV="$RES/task1a_test/calibrated_W.env"
    PLOTS_ARG="--test"
else
    ITERS=${ITERS:-16000000}
    REPS=${REPS:-3}
    OUT="$RES/task4"
    REF_DIR="$RES/refs"
    PLOTS_DIR="$RES/plots"
    CAL_ENV="$RES/task1a/calibrated_W.env"
    PLOTS_ARG=""
fi

mkdir -p "$OUT" "$REF_DIR" "$PLOTS_DIR"

exec > >(tee "$OUT/full_terminal.log") 2>&1

make -C "$SCRIPT_DIR" all assembly

W50=1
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
print(f"MASK_2={','.join(str(c) for c in phys[:2])}")
print(f"MASK_4={','.join(str(c) for c in phys[:4])}")
print(f"MASK_ALL={all_cpus}")
PY
)"
H2=$((2 * H))
THREADS=$(printf "%s\n" 1 2 4 8 "$H" "$H2" | sort -n -u | tr '\n' ' ')

pin_mask() {
    local n="$1"
    if [[ "$n" -eq 1 ]]; then echo "$MASK_1"
    elif [[ "$n" -eq 2 ]]; then echo "$MASK_2"
    elif [[ "$n" -le 4 ]]; then echo "$MASK_4"
    else echo "$MASK_ALL"; fi
}

cat > "$OUT/settings.txt" <<EOF
MODE=$MODE
H=$H
H2=$H2
ITERS=$ITERS
REPS=$REPS
W50=$W50
W10=$W10
THREADS=$THREADS
EOF

"$SCRIPT_DIR/build/task4_bench" makeref serial 1 "$W50" 1 "$ITERS" "$REF_DIR/ref_task4_W${W50}.txt"
"$SCRIPT_DIR/build/task4_bench" makeref serial 1 "$W10" 1 "$ITERS" "$REF_DIR/ref_task4_W${W10}.txt"

echo "lock,N,F,run,time_s,ops_min,ops_max,ok,W,ops_total,expected_hist,actual_hist,mismatched_buckets,cpu_time_s,context_switches" > "$OUT/runs.csv"

run_case() {
    local mode="$1" lock="$2" n="$3" w="$4" flabel="$5" run="$6"
    local ref="$REF_DIR/ref_task4_W${w}.txt"
    local mask
    mask=$(pin_mask "$n")
    local log="$OUT/${lock}_F${flabel}_N${n}_r${run}.txt"
    local cmd=("$SCRIPT_DIR/build/task4_bench" "$mode" "$lock" "$n" "$w" "$run" "$ITERS" "$ref" "$flabel")
    if [[ -n "$PERF_EVENTS" ]]; then
        cmd=("$PERF_BIN" stat -e "$PERF_EVENTS" -o "${log%.txt}.perf.txt" -- "${cmd[@]}")
    fi
    local st=0
    timeout --kill-after=5s 90s taskset -c "$mask" "${cmd[@]}" 2>&1 | tee "$log" || st=$?
    local csv metrics
    csv=$(sed -n 's/^CSV,//p' "$log" || true)
    metrics=$(sed -n 's/^METRICS,//p' "$log" || true)
    if [[ "$st" -eq 0 && -n "$csv" && -n "$metrics" ]]; then
        echo "$csv,$w,$metrics" >> "$OUT/runs.csv"
    else
        local res="error"
        if [[ "$st" -eq 124 || "$st" -eq 142 ]] || grep -q 'PARALLEL_TIMEOUT' "$log"; then res="timeout"; fi
        echo "$lock,$n,$flabel,$run,$res,,,0,$w,,,,,," >> "$OUT/runs.csv"
    fi
}

for cfg in "$W50 0.5" "$W10 0.1"; do
    read -r w flabel <<< "$cfg"
    for run in $(seq 1 "$REPS"); do
        run_case serial serial 1 "$w" "$flabel" "$run"
    done
    for lock in $LOCKS; do
        for n in $THREADS; do
            for run in $(seq 1 "$REPS"); do
                run_case fixed "$lock" "$n" "$w" "$flabel" "$run"
            done
        done
    done
done

python3 "$SCRIPT_DIR/plots_task4.py" $PLOTS_ARG
echo "Task 4 finished ($MODE)."
