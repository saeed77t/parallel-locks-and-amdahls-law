#!/usr/bin/env bash
set -Eeuo pipefail
cd /hw1/answers

if [[ ! -f task1b.c || ! -f benchmark.h ]]; then
  echo 'ERROR: task1b.c and benchmark.h must be in /hw1/answers'
  exit 1
fi
if [[ -d results/task1b ]]; then
  mv results/task1b "results/task1b_backup_$(date +%Y%m%d_%H%M%S)_$$"
fi
mkdir -p results/task1b
exec > >(tee results/task1b/full_terminal.log) 2>&1

cp task1b.c results/task1b/source.c
cp benchmark.h results/task1b/benchmark_used.h
lscpu | tee results/task1b/lscpu.txt
lscpu -e | tee results/task1b/lscpu_e.txt
nproc | tee results/task1b/nproc.txt

printf 'lock,N,F,run,time_s,ops_min,ops_max,ok\n' > results/task1b/runs.csv
printf 'N,W,C,F_base,run,expected_total,actual_total,expected_hist_sum,actual_hist_sum,mismatched_buckets,ok\n' > results/task1b/details.csv

echo '=== COMPILE ==='
gcc -std=c11 -O2 -Wall -Wextra -pthread task1b.c -o task1b 2>&1 | tee results/task1b/build.log

if command -v perf >/dev/null 2>&1 && perf stat -e task-clock,context-switches -- true >results/task1b/perf_probe.txt 2>&1; then
  echo 'perf available (collect separately if desired)' | tee results/task1b/perf_status.txt
else
  echo 'perf unavailable or restricted in this environment' | tee results/task1b/perf_status.txt
fi

run_one() {
  local N="$1" W="$2" C="$3" run="$4" F_label log status
  if [[ "$C" -eq 64 && "$W" -eq 1 ]]; then F_label='0.5'
  elif [[ "$C" -eq 64 && "$W" -eq 10 ]]; then F_label='0.1'
  else F_label='NA'; fi
  log="results/task1b/N${N}_W${W}_C${C}_run${run}.txt"
  echo
  echo "====== N=$N W=$W C=$C run=$run ======" 
  set +e
  timeout 95s ./task1b "$N" "$W" "$C" "$run" 2>&1 | tee "$log"
  status=${PIPESTATUS[0]}
  set -e
  if [[ "$status" -eq 0 ]] && grep -q '^CSV,' "$log" && grep -q '^DETAIL,' "$log"; then
    grep '^CSV,' "$log" | sed 's/^CSV,//' >> results/task1b/runs.csv
    grep '^DETAIL,' "$log" | sed 's/^DETAIL,//' >> results/task1b/details.csv
  else
    echo "Run did not complete; exit status $status" | tee -a "$log"
    if [[ "$status" -eq 142 || "$status" -eq 124 || "$status" -eq 143 ]]; then
      echo "no_lock,$N,$F_label,$run,timeout,NA,NA,0" >> results/task1b/runs.csv
    else
      echo "no_lock,$N,$F_label,$run,error,NA,NA,0" >> results/task1b/runs.csv
    fi
  fi
}

# Standard C=64 experiments with W chosen in Task 1a.
for W in 1 10; do
  for N in 2 4 8; do
    for run in 1 2 3; do
      run_one "$N" "$W" 64 "$run"
    done
  done
done

# Extra smaller-critical-section experiment (NOT calibrated to the same F).
for N in 2 4 8; do
  for run in 1 2 3; do
    run_one "$N" 1 16 "$run"
  done
done

python3 - <<'PY'
import csv
from collections import defaultdict
from pathlib import Path
from statistics import median
p=Path('results/task1b')
with (p/'runs.csv').open() as f: runs=list(csv.DictReader(f))
with (p/'details.csv').open() as f: details=list(csv.DictReader(f))
groups=defaultdict(list)
for d in details:
    groups[(int(d['N']),int(d['W']),int(d['C']))].append(d)
rows=[]
for (N,W,C),values in sorted(groups.items(),key=lambda x:(x[0][2],x[0][1],x[0][0]),reverse=True):
    times=[float(r['time_s']) for r in runs if r['N']==str(N) and r['F']==('NA' if C==16 else ('0.5' if W==1 else '0.1')) and r['run'] in {v['run'] for v in values} and r['time_s'] not in ('timeout','error')]
    rows.append({'N':N,'W':W,'C':C,'successful_runs':len(values),'incorrect_runs':sum(v['ok']=='0' for v in values),'median_parallel_s':f'{median(times):.6f}' if len(times)==3 else 'NA','median_total_lost':median(int(v['expected_total'])-int(v['actual_total']) for v in values),'median_hist_updates_lost':median(int(v['expected_hist_sum'])-int(v['actual_hist_sum']) for v in values)})
cols=['N','W','C','successful_runs','incorrect_runs','median_parallel_s','median_total_lost','median_hist_updates_lost']
with (p/'summary.csv').open('w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=cols);w.writeheader();w.writerows(rows)
print('\n====== RAW CSV ======')
print((p/'runs.csv').read_text())
print('====== EXPECTED VS ACTUAL ======')
print((p/'details.csv').read_text())
print('====== SUMMARY ======')
print((p/'summary.csv').read_text())
print('NOTE: ok=0 is an expected observation in the deliberately unsafe no-lock experiment.')
print('NOTE: F=NA for C=16 because the F values calibrated in Task 1a apply to C=64 only.')
PY

echo '====== FILES SAVED ======'
ls -lh results/task1b