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
    REPS=${REPS:-1}
    HANDOFF_DUR=${HANDOFF_DUR:-0.05}
    FS_ITERS=${FS_ITERS:-2000000}
    OUT="$RES/task5_test"
    PLOTS_DIR="$RES/plots_test"
    PLOTS_ARG="--test"
else
    REPS=${REPS:-3}
    HANDOFF_DUR=${HANDOFF_DUR:-1.0}
    FS_ITERS=${FS_ITERS:-200000000}
    OUT="$RES/task5"
    PLOTS_DIR="$RES/plots"
    PLOTS_ARG=""
fi

HANDOFF_LOCK=${HANDOFF_LOCK:-ticket}

mkdir -p "$OUT" "$PLOTS_DIR"

exec > >(tee "$OUT/full_terminal.log") 2>&1

make -C "$SCRIPT_DIR" all assembly

lscpu > "$OUT/lscpu.txt"
lscpu -e > "$OUT/lscpu_e.txt"
LINE_SIZE=$(getconf LEVEL1_DCACHE_LINESIZE 2>/dev/null || echo 64)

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
i_cpu, i_node, i_sock, i_core = hdr.index("CPU"), hdr.index("NODE"), hdr.index("SOCKET"), hdr.index("CORE")
i_on = hdr.index("ONLINE") if "ONLINE" in hdr else None
rows = []
for ln in lines[1:]:
    p = ln.split()
    if i_on is not None and p[i_on].lower() != "yes":
        continue
    rows.append((int(p[i_cpu]), p[i_node], p[i_sock], int(p[i_core])))

seen = {}
for cpu, n, s, c in rows:
    seen.setdefault((s, c), cpu)
phys = list(seen.values())
all_cpus = ",".join(str(c) for c, _, _, _ in rows)
print(f"H={len(rows)}")
print(f"MASK_2={','.join(str(c) for c in phys[:2])}")
print(f"MASK_4={','.join(str(c) for c in phys[:4])}")
print(f"MASK_ALL={all_cpus}")

smt = dc = dn = "NA"
for i in range(len(rows)):
    for j in range(i + 1, len(rows)):
        c1, n1, s1, k1 = rows[i]
        c2, n2, s2, k2 = rows[j]
        if smt == "NA" and s1 == s2 and k1 == k2: smt = f"{c1},{c2}"
        if dc == "NA" and s1 == s2 and k1 != k2: dc = f"{c1},{c2}"
        if dn == "NA" and (s1 != s2 or n1 != n2): dn = f"{c1},{c2}"
print(f"SMT_MASK={smt}")
print(f"DIFF_CORE_MASK={dc}")
print(f"DIFF_NUMA_MASK={dn}")
PY
)"

FS_THREADS=$(printf "%s\n" 2 4 "$H" | sort -n -u | tr '\n' ' ')

pin_mask() {
    local n="$1"
    if [[ "$n" -eq 2 ]]; then echo "$MASK_2"
    elif [[ "$n" -le 4 ]]; then echo "$MASK_4"
    else echo "$MASK_ALL"; fi
}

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

echo "placement,mask,lock,N,run,time_s,ops_total,ops_0,ops_1,ns_per_handoff,cpu_s,context_switches,cpu_ids,ok,status" > "$OUT/task5a_runs.csv"
echo "variant,N,line_size,iters_per_thread,run,time_s,per_thread_ns_per_inc,agg_ns_per_inc,cpu_s,context_switches,cpu_ids,ok,status" > "$OUT/task5b_runs.csv"

run_5a() {
    local placement="$1" mask="$2" run="$3"
    local log="$OUT/5a_${placement}_r${run}.txt"
    local cmd=("$SCRIPT_DIR/build/task5_bench" "handoff" "$HANDOFF_LOCK" "$HANDOFF_DUR" "$run")
    if [[ -n "$PERF_EVENTS" ]]; then
        cmd=("$PERF_BIN" stat -e "$PERF_EVENTS" -o "${log%.txt}.perf.txt" -- "${cmd[@]}")
    fi
    if [[ "$mask" != "unpinned" ]]; then
        cmd=(taskset -c "$mask" "${cmd[@]}")
    fi
    local st=0
    timeout --kill-after=5s 90s "${cmd[@]}" 2>&1 | tee "$log" || st=$?
    local csv
    csv=$(sed -n 's/^CSV5A,//p' "$log" || true)
    if [[ "$st" -eq 0 && -n "$csv" ]]; then
        echo "$placement,\"$mask\",$csv,ok" >> "$OUT/task5a_runs.csv"
    else
        echo "$placement,\"$mask\",$HANDOFF_LOCK,2,$run,error,,,,,,,,0,error" >> "$OUT/task5a_runs.csv"
    fi
}

if [[ "$SMT_MASK" != "NA" ]]; then
    for run in $(seq 1 "$REPS"); do run_5a "smt_siblings" "$SMT_MASK" "$run"; done
fi
if [[ "$DIFF_CORE_MASK" != "NA" ]]; then
    for run in $(seq 1 "$REPS"); do run_5a "diff_cores" "$DIFF_CORE_MASK" "$run"; done
fi
if [[ "$DIFF_NUMA_MASK" != "NA" ]]; then
    for run in $(seq 1 "$REPS"); do run_5a "diff_socket_numa" "$DIFF_NUMA_MASK" "$run"; done
fi
for run in $(seq 1 "$REPS"); do run_5a "unpinned" "unpinned" "$run"; done

for n in $FS_THREADS; do
    mask=$(pin_mask "$n")
    for variant in packed padded; do
        for run in $(seq 1 "$REPS"); do
            log="$OUT/5b_${variant}_N${n}_r${run}.txt"
            local_cmd=("$SCRIPT_DIR/build/task5_bench" "$variant" "$n" "$FS_ITERS" "$run")
            if [[ -n "$PERF_EVENTS" ]]; then
                local_cmd=("$PERF_BIN" stat -e "$PERF_EVENTS" -o "${log%.txt}.perf.txt" -- "${local_cmd[@]}")
            fi
            st=0
            timeout --kill-after=5s 90s taskset -c "$mask" "${local_cmd[@]}" 2>&1 | tee "$log" || st=$?
            local_csv=$(sed -n 's/^CSV5B,//p' "$log" || true)
            if [[ "$st" -eq 0 && -n "$local_csv" ]]; then
                echo "$local_csv,ok" >> "$OUT/task5b_runs.csv"
            else
                echo "$variant,$n,$LINE_SIZE,$FS_ITERS,$run,error,,,,,,0,error" >> "$OUT/task5b_runs.csv"
            fi
        done
    done
done

python3 "$SCRIPT_DIR/plots_task5.py" $PLOTS_ARG
echo "Task 5 finished ($MODE)."
