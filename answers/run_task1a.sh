
#!/bin/bash

set -euo pipefail

cd /hw1/answers

# ==========================================
# 1. CREATE A FRESH RESULTS FOLDER
# ==========================================

if [ -d results ]; then
    mv results "results_backup_$(date +%Y%m%d_%H%M%S)"
fi

mkdir -p results

# EVERYTHING printed from this point forward
# is shown in the terminal AND saved to a file.

exec > >(tee results/full_terminal.log) 2>&1

echo "========================================"
echo "TASK 1A - COMPLETE EXPERIMENT"
echo "========================================"
date
echo

# ==========================================
# 2. SAVE SOURCE CODE AND SETTINGS
# ==========================================

echo "===== SOURCE FILES ====="

cp task1a_simple.c results/task1a_source.c
cp benchmark.h results/benchmark_used.h

grep -E '^#define (C|CAL_ITERS|TOTAL_ITERS|HASH_SAMPLES)' task1a_simple.c

echo

# ==========================================
# 3. HARDWARE INFORMATION
# ==========================================

echo "===== CPU INFORMATION ====="

lscpu | tee results/lscpu.txt

echo
echo "===== CPU TOPOLOGY ====="

lscpu -e | tee results/lscpu_e.txt

echo
echo "===== AVAILABLE PROCESSORS ====="

nproc | tee results/nproc.txt

echo
echo "===== CPU AFFINITY ====="

taskset -pc $$ | tee results/affinity.txt

echo
echo "===== CPU GOVERNOR ====="

GOV=/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor

if [ -r "$GOV" ]; then
    cat "$GOV" | tee results/cpu_governor.txt
else
    echo "Unavailable in Docker/WSL" | tee results/cpu_governor.txt
fi

echo
echo "===== SYSTEM AND COMPILER ====="

uname -a | tee results/system.txt
gcc -dumpfullversion -dumpversion | tee results/gcc_version.txt

# ==========================================
# 4. COMPILE C PROGRAM
# ==========================================

echo
echo "===== COMPILING TASK 1A ====="

gcc -std=c11 -O2 -Wall -Wextra -pthread \
    task1a_simple.c \
    -o task1a_simple \
    2>&1 | tee results/build.log

echo "Compilation successful."

# ==========================================
# 5. GENERATE AND INSPECT ASSEMBLY
# ==========================================

echo
echo "===== ASSEMBLY CHECK ====="

gcc -std=c11 -O2 -S \
    task1a_simple.c \
    -o results/task1a_simple.s

echo "Hash constant and surrounding instructions:"

grep -n -C 8 "1099511628211" \
    results/task1a_simple.s \
    | tee results/assembly_hash_evidence.txt || true

echo
echo "Multiplication and loop instructions:"

grep -n -m 8 -E 'imulq|jne' \
    results/task1a_simple.s \
    | tee -a results/assembly_hash_evidence.txt || true

if grep -q "1099511628211" results/task1a_simple.s; then
    echo "HASH CONSTANT FOUND"
else
    echo "WARNING: Hash constant not found."
fi

# ==========================================
# 6. CHECK PERF AVAILABILITY
# ==========================================

echo
echo "===== PERF AVAILABILITY ====="

PERF_EVENTS=""

if command -v perf >/dev/null 2>&1; then

    FULL_EVENTS="task-clock,context-switches,cycles,instructions,cache-misses"
    BASIC_EVENTS="task-clock,context-switches"

    if perf stat -e "$FULL_EVENTS" -- true \
        > results/perf_probe.txt 2>&1; then

        PERF_EVENTS="$FULL_EVENTS"
        echo "Full perf counters available."

    elif perf stat -e "$BASIC_EVENTS" -- true \
        > results/perf_probe.txt 2>&1; then

        PERF_EVENTS="$BASIC_EVENTS"
        echo "Basic perf counters available."

    else
        echo "Perf counters unavailable in this environment."
        cat results/perf_probe.txt
    fi

else
    echo "perf is not installed." | tee results/perf_probe.txt
fi

# ==========================================
# 7. RUN THE PROGRAM THREE TIMES
# ==========================================

for run in 1 2 3
do

    echo
    echo "========================================"
    echo "TASK 1A - RUN $run"
    echo "========================================"

    if [ -n "$PERF_EVENTS" ]; then

        timeout 60s perf stat \
            -e "$PERF_EVENTS" \
            -o "results/perf_run${run}.txt" \
            -- ./task1a_simple \
            | tee "results/task1a_run${run}.txt"

        echo
        echo "PERF STATISTICS - RUN $run"

        cat "results/perf_run${run}.txt"

    else

        timeout 60s ./task1a_simple \
            | tee "results/task1a_run${run}.txt"

        echo "Perf statistics unavailable for this run." \
            > "results/perf_run${run}.txt"

    fi

done

# ==========================================
# 8. CREATE CSV AND CALCULATE MEDIANS
# ==========================================

echo
echo "========================================"
echo "RESULTS ANALYSIS"
echo "========================================"

python3 - <<'PY'

import csv
from pathlib import Path
from statistics import median

folder = Path("results")

rows = []
issues = []

for run in (1, 2, 3):

    path = folder / f"task1a_run{run}.txt"
    content = path.read_text()

    csv_lines = [
        line for line in content.splitlines()
        if line.startswith("CSV,")
    ]

    if len(csv_lines) != 2:
        issues.append(
            f"Run {run}: expected 2 CSV rows, found {len(csv_lines)}"
        )

    if content.count("Correctness = PASS") != 2:
        issues.append(
            f"Run {run}: correctness checks did not both pass"
        )

    if content.count("Total = 20000000") != 2:
        issues.append(
            f"Run {run}: unexpected total"
        )

    if content.count("Histogram sum = 1280000000") != 2:
        issues.append(
            f"Run {run}: unexpected histogram sum"
        )

    for line in csv_lines:

        parts = next(csv.reader([line]))

        if len(parts) != 7:
            issues.append(f"Run {run}: malformed CSV line")
            continue

        try:
            row = {
                "run": run,
                "target_F": float(parts[1]),
                "W": int(parts[2]),
                "C": int(parts[3]),
                "F_measured": float(parts[4]),
                "serial_time_s": float(parts[5]),
                "ok": int(parts[6])
            }

            rows.append(row)

        except ValueError:
            issues.append(f"Run {run}: invalid numerical value")

# Save raw CSV

columns = [
    "run", "target_F", "W", "C",
    "F_measured", "serial_time_s", "ok"
]

with (folder / "task1a_raw.csv").open("w", newline="") as f:

    writer = csv.DictWriter(f, fieldnames=columns)
    writer.writeheader()
    writer.writerows(rows)

# Calculate medians

summary = []

for target in (0.5, 0.1):

    group = [
        row for row in rows
        if abs(row["target_F"] - target) < 0.000001
    ]

    if len(group) != 3:
        issues.append(
            f"Target {target}: expected 3 runs, found {len(group)}"
        )
        continue

    W_values = {row["W"] for row in group}

    if len(W_values) != 1:
        issues.append(f"Target {target}: W changed between runs")

    for row in group:

        if row["C"] != 64:
            issues.append(
                f"Run {row['run']}, target {target}: C is not 64"
            )

        if abs(row["F_measured"] - target) > 0.05:
            issues.append(
                f"Run {row['run']}, target {target}: "
                f"F={row['F_measured']:.6f} outside tolerance"
            )

        if row["serial_time_s"] < 2:
            issues.append(
                f"Run {row['run']}, target {target}: "
                "serial execution below 2 seconds"
            )

        if row["ok"] != 1:
            issues.append(
                f"Run {row['run']}, target {target}: correctness failed"
            )

    summary.append({
        "target_F": target,
        "W": group[0]["W"],
        "C": group[0]["C"],
        "median_F": median(
            row["F_measured"] for row in group
        ),
        "median_time_s": median(
            row["serial_time_s"] for row in group
        )
    })

# Save summary CSV

summary_columns = [
    "target_F", "W", "C",
    "median_F", "median_time_s"
]

with (folder / "task1a_summary.csv").open("w", newline="") as f:

    writer = csv.DictWriter(f, fieldnames=summary_columns)
    writer.writeheader()
    writer.writerows(summary)

# Print all raw results to terminal

print("\n===== RAW RESULTS =====")

for row in rows:
    print(
        f"Run {row['run']} | "
        f"Target={row['target_F']:.2f} | "
        f"W={row['W']} | "
        f"F={row['F_measured']:.6f} | "
        f"Time={row['serial_time_s']:.6f}s | "
        f"OK={row['ok']}"
    )

# Print summary to terminal

print("\n===== MEDIAN RESULTS =====")

for row in summary:
    print(
        f"Target={row['target_F']:.2f} | "
        f"W={row['W']} | "
        f"C={row['C']} | "
        f"Median F={row['median_F']:.6f} | "
        f"Median Time={row['median_time_s']:.6f}s"
    )

# Save and print validation

if issues:
    status = "REVIEW REQUIRED\n" + "\n".join(issues)
else:
    status = "PASS: All three runs passed the checked requirements."

(folder / "validation_status.txt").write_text(status + "\n")

print("\n===== VALIDATION =====")
print(status)

print("\n===== RAW CSV =====")
print((folder / "task1a_raw.csv").read_text())

print("===== SUMMARY CSV =====")
print((folder / "task1a_summary.csv").read_text())

PY

# ==========================================
# 9. SHOW SAVED FILES
# ==========================================

echo
echo "========================================"
echo "ALL SAVED FILES"
echo "========================================"

ls -lh results/

echo
echo "========================================"
echo "TASK 1A SCRIPT FINISHED"
echo "========================================"

echo "Full terminal log: results/full_terminal.log"
echo "Raw CSV: results/task1a_raw.csv"
echo "Median CSV: results/task1a_summary.csv"
echo "Validation: results/validation_status.txt"
