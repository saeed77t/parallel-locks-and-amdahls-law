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
    REPS=${REPS:-2}
    TIMEOUT_S=${TIMEOUT_S:-3}
    OUT="$RES/task2_test"
    REF_DIR="$RES/refs_test"
    PLOTS_DIR="$RES/plots_test"
    CAL_ENV="$RES/task1a_test/calibrated_W.env"
    PLOTS_ARG="--test"
else
    ITERS=${ITERS:-16000000}
    REPS=${REPS:-10}
    TIMEOUT_S=${TIMEOUT_S:-60}
    OUT="$RES/task2"
    REF_DIR="$RES/refs"
    PLOTS_DIR="$RES/plots"
    CAL_ENV="$RES/task1a/calibrated_W.env"
    PLOTS_ARG=""
fi

mkdir -p "$OUT" "$REF_DIR" "$PLOTS_DIR"

exec > >(tee "$OUT/full_terminal.log") 2>&1

make -C "$SCRIPT_DIR" all assembly

W50=1
if [[ -f "$CAL_ENV" ]]; then
    # shellcheck disable=SC1090
    source "$CAL_ENV"
elif [[ -f "$RES/task1a/calibrated_W.env" ]]; then
    # shellcheck disable=SC1091
    source "$RES/task1a/calibrated_W.env"
fi

lscpu > "$OUT/lscpu.txt"
lscpu -e > "$OUT/lscpu_e.txt"
GOV="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
if [[ -r "$GOV" ]]; then cat "$GOV" > "$OUT/governor.txt"; else echo "Unavailable in Docker/WSL2" > "$OUT/governor.txt"; fi

MASK_2=$(python3 - "$OUT/lscpu_e.txt" <<'PY'
import sys
with open(sys.argv[1]) as f:
    lines = [l.strip() for l in f if l.strip()]
hdr = lines[0].split()
i_cpu, i_sock, i_core = hdr.index("CPU"), hdr.index("SOCKET"), hdr.index("CORE")
i_on = hdr.index("ONLINE") if "ONLINE" in hdr else None
seen = {}
for ln in lines[1:]:
    p = ln.split()
    if i_on is not None and p[i_on].lower() != "yes":
        continue
    seen.setdefault((p[i_sock], int(p[i_core])), int(p[i_cpu]))
phys = list(seen.values())
print(",".join(str(c) for c in phys[:2]))
PY
)

"$SCRIPT_DIR/build/task2_atomic" makeref "$W50" "$ITERS" "$REF_DIR/ref_task2_W${W50}.txt"

echo "lock,N,F,run,time_s,ops_min,ops_max,ok" > "$OUT/runs.csv"
echo "lock,W,F,run,expected_total,actual_total,expected_hist,actual_hist,mismatched_buckets,expected_max,actual_max,ok" > "$OUT/details.csv"

for variant in plain volatile atomic; do
    for run in $(seq 1 "$REPS"); do
        log="$OUT/${variant}_W${W50}_r${run}.txt"
        echo "=== Task 2 | variant=$variant | W=$W50 | run=$run/$REPS (mask=$MASK_2) ==="
        st=0
        timeout --kill-after=5s "$((TIMEOUT_S + 15))s" taskset -c "$MASK_2" \
            "$SCRIPT_DIR/build/task2_${variant}" "$W50" "$run" "$ITERS" "$REF_DIR/ref_task2_W${W50}.txt" "0.5" "$TIMEOUT_S" \
            2>&1 | tee "$log" || st=$?
        if [[ "$st" -eq 0 ]] && grep -q '^CSV,' "$log"; then
            grep '^CSV,' "$log" | cut -d',' -f2- >> "$OUT/runs.csv"
            grep '^DETAIL,' "$log" | cut -d',' -f2- >> "$OUT/details.csv"
        else
            res="error"
            if [[ "$st" -eq 124 || "$st" -eq 142 ]] || grep -q 'PARALLEL_TIMEOUT' "$log"; then
                res="timeout"
            fi
            echo "peterson_${variant},2,0.5,$run,$res,,,0" >> "$OUT/runs.csv"
        fi
    done
done

python3 "$SCRIPT_DIR/plots_task2.py" $PLOTS_ARG
echo "Task 2 finished ($MODE)."
