import csv
import sys
from pathlib import Path
from statistics import median

# 1. Input and output paths
ROOT = Path(__file__).resolve().parent
RESULTS = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "results" / "task4"
PLOTS = RESULTS / "plots"
PLOTS.mkdir(parents=True, exist_ok=True)

# 2. Read settings
settings = {}
with open(RESULTS / "settings.txt") as f:
    for line in f:
        if "=" in line:
            k, v = line.strip().split("=", 1)
            settings[k] = v

H = int(settings["H"])
H2 = int(settings["H2"])
REPS = int(settings["REPS"])
THREADS = [int(x) for x in settings["THREADS"].split()]

# 3. Read raw CSV
with open(RESULTS / "runs.csv") as f:
    runs = list(csv.DictReader(f))

def get_median(rows, col):
    vals = []
    for r in rows:
        if r["ok"] == "1":
            v = r.get(col, "")
            if v not in ("", "NA", "timeout", "error"):
                vals.append(float(v))
    return median(vals) if vals else None

# 4. Serial baselines per F
serial_times = {}
for F_str in ("0.5", "0.1"):
    s_rows = [r for r in runs if r["lock"] == "serial" and r["F"] == F_str]
    serial_times[F_str] = get_median(s_rows, "time_s")
    print(f"Serial baseline (F={F_str}): {serial_times[F_str]} s")

# 5. Summarize every (F, lock, N)
LOCKS = ["tas", "ttas", "backoff", "ticket", "mutex"]
summary = []

for F_str in ("0.5", "0.1"):
    F_val = float(F_str)
    t_serial = serial_times[F_str]

    for lock in LOCKS:
        for n in THREADS:
            rows = [
                r for r in runs
                if r["lock"] == lock and r["F"] == F_str and int(r["N"]) == n
            ]
            if not rows:
                continue

            passed = sum(1 for r in rows if r["ok"] == "1")
            timeouts = sum(1 for r in rows if r["time_s"] == "timeout")
            errors = sum(1 for r in rows if r["time_s"] == "error")
            wrong = len(rows) - passed - timeouts - errors

            med_time = get_median(rows, "time_s")
            med_cpu = get_median(rows, "cpu_time_s")
            med_sw = get_median(rows, "context_switches")
            med_task_clock_ms = (med_cpu * 1000.0) if med_cpu is not None else None

            speedup = (t_serial / med_time) if (t_serial and med_time and med_time > 0) else None

            # Karp-Flatt e(N) strictly for 2 <= N <= H
            karp_flatt = None
            if speedup is not None and 2 <= n <= H:
                karp_flatt = ((1.0 / speedup) - (1.0 / n)) / (1.0 - (1.0 / n))

            # Amdahl limit: cap N at H for N > H
            n_eff = min(n, H)
            amdahl = 1.0 / (F_val + (1.0 - F_val) / n_eff)

            summary.append({
                "F": F_str,
                "lock": lock,
                "N": n,
                "runs": len(rows),
                "passed": passed,
                "wrong": wrong,
                "timeouts": timeouts,
                "errors": errors,
                "median_time_s": med_time,
                "speedup": speedup,
                "amdahl_limit": amdahl,
                "karp_flatt": karp_flatt,
                "median_cpu_time_s": med_cpu,
                "median_task_clock_ms": med_task_clock_ms,
                "median_context_switches": med_sw,
            })

# 6. Save summary.csv
fields = list(summary[0].keys()) if summary else []
with open(RESULTS / "summary.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=fields)
    w.writeheader()
    w.writerows(summary)

# 7. Print and save the required Table at N = H
table_lines = []
for F_str in ("0.5", "0.1"):
    table_lines.append(f"\n### Task 4 Table at N = H ({H}), F = {F_str}")
    table_lines.append("| Lock | Median Time (s) | Speedup S(H) | Karp-Flatt e(H) | Context Switches | Task-Clock (ms) | Status |")
    table_lines.append("|---|---:|---:|---:|---:|---:|---|")
    for lock in LOCKS:
        row = next((r for r in summary if r["F"] == F_str and r["lock"] == lock and r["N"] == H), None)
        if not row:
            continue
        t_s = f"{row['median_time_s']:.4f}" if row["median_time_s"] is not None else "TIMEOUT"
        s_v = f"{row['speedup']:.3f}" if row["speedup"] is not None else "NA"
        e_v = f"{row['karp_flatt']:.4f}" if row["karp_flatt"] is not None else "NA"
        sw  = f"{row['median_context_switches']:.1f}" if row["median_context_switches"] is not None else "NA"
        tc  = f"{row['median_task_clock_ms']:.1f}" if row["median_task_clock_ms"] is not None else "NA"
        st  = f"{row['passed']}/{row['runs']} PASS" if row["timeouts"] == 0 else f"{row['timeouts']} TIMEOUT"
        table_lines.append(f"| {lock} | {t_s} | {s_v} | {e_v} | {sw} | {tc} | {st} |")

table_text = "\n".join(table_lines) + "\n"
(RESULTS / "table_N_H.txt").write_text(table_text)
print(table_text)

# 8. Plotting
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

plt.rcParams["font.size"] = 11
plt.rcParams["axes.titlesize"] = 14
plt.rcParams["axes.labelsize"] = 12

LABELS = {
    "tas": "TAS",
    "ttas": "TTAS",
    "backoff": "TTAS + Backoff",
    "ticket": "Ticket",
    "mutex": "pthread_mutex_t",
}
MARKERS = {
    "tas": "o",
    "ttas": "s",
    "backoff": "^",
    "ticket": "D",
    "mutex": "v",
}

x_pos = list(range(len(THREADS)))
x_labels = [str(n) + (" (H)" if n == H else (" (2H)" if n == H2 else "")) for n in THREADS]

for F_str in ("0.5", "0.1"):
    F_val = float(F_str)

    # Plot A: Speedup + Amdahl Curve
    fig, ax = plt.subplots(figsize=(10, 6))
    amdahl_y = [1.0 / (F_val + (1.0 - F_val) / min(n, H)) for n in THREADS]
    ax.plot(x_pos, amdahl_y, "k--", linewidth=2.2, label=f"Amdahl Bound (F={F_str})")

    for lock in LOCKS:
        xs, ys = [], []
        for idx, n in enumerate(THREADS):
            row = next((r for r in summary if r["F"] == F_str and r["lock"] == lock and r["N"] == n), None)
            if row and row["speedup"] is not None:
                xs.append(idx)
                ys.append(row["speedup"])
        if xs:
            ax.plot(xs, ys, marker=MARKERS[lock], linewidth=2, markersize=7, label=LABELS[lock])

    ax.axvline(x=THREADS.index(H), color="gray", linestyle=":", alpha=0.7)
    ax.axhline(y=1.0, color="gray", linestyle="-.", alpha=0.5, label="Serial Baseline (S=1)")
    ax.set_xticks(x_pos)
    ax.set_xticklabels(x_labels)
    ax.set_xlabel("Number of Threads (N)")
    ax.set_ylabel("Speedup S(N) = T_serial / T_lock(N)")
    ax.set_title(f"Task 4: Speedup vs. Amdahl's Law (F = {F_str})")
    ax.grid(True, alpha=0.3)
    ax.legend()
    fig.tight_layout()
    out_file = PLOTS / f"speedup_F{F_str}.png"
    fig.savefig(out_file, dpi=300, bbox_inches="tight")
    plt.close(fig)
    print("Saved:", out_file)

    # Plot B: Karp-Flatt e(N) for 2 <= N <= H
    kf_threads = [n for n in THREADS if 2 <= n <= H]
    kf_x = list(range(len(kf_threads)))
    fig, ax = plt.subplots(figsize=(10, 6))
    ax.axhline(y=F_val, color="black", linestyle="--", linewidth=2, label=f"Target Serial Fraction (F={F_str})")

    for lock in LOCKS:
        xs, ys = [], []
        for idx, n in enumerate(kf_threads):
            row = next((r for r in summary if r["F"] == F_str and r["lock"] == lock and r["N"] == n), None)
            if row and row["karp_flatt"] is not None:
                xs.append(idx)
                ys.append(row["karp_flatt"])
        if xs:
            ax.plot(xs, ys, marker=MARKERS[lock], linewidth=2, markersize=7, label=LABELS[lock])

    ax.set_xticks(kf_x)
    ax.set_xticklabels([str(n) for n in kf_threads])
    ax.set_xlabel("Number of Threads (N)")
    ax.set_ylabel("Karp-Flatt Serial Fraction e(N)")
    ax.set_title(f"Task 4: Karp-Flatt Metric e(N) (F = {F_str}, 2 <= N <= H)")
    ax.grid(True, alpha=0.3)
    ax.legend()
    fig.tight_layout()
    out_file = PLOTS / f"karp_flatt_F{F_str}.png"
    fig.savefig(out_file, dpi=300, bbox_inches="tight")
    plt.close(fig)
    print("Saved:", out_file)

print("\nTASK 4 ANALYSIS FINISHED")
print("Summary CSV:", RESULTS / "summary.csv")
print("N=H Table:", RESULTS / "table_N_H.txt")
print("Plots folder:", PLOTS)