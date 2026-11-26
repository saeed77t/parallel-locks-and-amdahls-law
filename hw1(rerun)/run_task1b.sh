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
    OUT="$RES/task1b_test"
    REF_DIR="$RES/refs_test"
    PLOTS_DIR="$RES/plots_test"
    CAL_ENV="$RES/task1a_test/calibrated_W.env"
    PLOTS_ARG="--test"
else
    ITERS=${ITERS:-16000000}
    REPS=${REPS:-3}
    OUT="$RES/task1b"
    REF_DIR="$RES/refs"
    PLOTS_DIR="$RES/plots"
    CAL_ENV="$RES/task1a/calibrated_W.env"
    PLOTS_ARG=""
fi

mkdir -p "$OUT" "$REF_DIR" "$PLOTS_DIR"

exec > >(tee "$OUT/full_terminal.log") 2>&1

make -C "$SCRIPT_DIR" all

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

GOV="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
if [[ -r "$GOV" ]]; then cat "$GOV" > "$OUT/governor.txt"; else echo "Unavailable in Docker/WSL2" > "$OUT/governor.txt"; fi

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
print(f"H_AVAIL={len(rows)}")
print(f"MASK_2={','.join(str(c) for c in phys[:2])}")
print(f"MASK_4={','.join(str(c) for c in phys[:4])}")
print(f"MASK_ALL={all_cpus}")
PY
)"

THREADS=$(printf "%s\n" 2 4 "$H_AVAIL" | sort -n -u | tr '\n' ' ')

pin_mask() {
    local n="$1"
    if [[ "$n" -eq 2 ]]; then echo "$MASK_2"
    elif [[ "$n" -le 4 ]]; then echo "$MASK_4"
    else echo "$MASK_ALL"; fi
}

"$SCRIPT_DIR/build/task1b" makeref "$W50" 64 "$ITERS" "$REF_DIR/ref_W${W50}_C64.txt"
"$SCRIPT_DIR/build/task1b" makeref "$W10" 64 "$ITERS" "$REF_DIR/ref_W${W10}_C64.txt"
"$SCRIPT_DIR/build/task1b" makeref "$W50" 16 "$ITERS" "$REF_DIR/ref_W${W50}_C16.txt"
"$SCRIPT_DIR/build/task1b" makeref "$W10" 16 "$ITERS" "$REF_DIR/ref_W${W10}_C16.txt"

echo "lock,N,F,run,time_s,ops_min,ops_max,ok" > "$OUT/runs.csv"
echo "N,W,C,F_base,run,expected_total,actual_total,expected_hist_sum,actual_hist_sum,mismatched_buckets,ok" > "$OUT/details.csv"

for cfg in "$W50 64 0.5" "$W10 64 0.1" "$W50 16 NA" "$W10 16 NA"; do
    read -r w c flabel <<< "$cfg"
    ref="$REF_DIR/ref_W${w}_C${c}.txt"
    for n in $THREADS; do
        mask=$(pin_mask "$n")
        for run in $(seq 1 "$REPS"); do
            log="$OUT/N${n}_W${w}_C${c}_r${run}.txt"
            st=0
            timeout --kill-after=5s 90s taskset -c "$mask" \
                "$SCRIPT_DIR/build/task1b" "$n" "$w" "$c" "$run" "$ITERS" "$ref" "$flabel" \
                2>&1 | tee "$log" || st=$?
            if [[ "$st" -eq 0 ]] && grep -q '^CSV,' "$log"; then
                grep '^CSV,' "$log" | sed 's/^CSV,//' >> "$OUT/runs.csv"
                grep '^DETAIL,' "$log" | sed 's/^DETAIL,//' >> "$OUT/details.csv"
            else
                echo "no_lock,$n,$flabel,$run,error,NA,NA,0" >> "$OUT/runs.csv"
            fi
        done
    done
done

python3 "$SCRIPT_DIR/plots_task1b.py" $PLOTS_ARG
echo "Task 1b finished ($MODE)."
