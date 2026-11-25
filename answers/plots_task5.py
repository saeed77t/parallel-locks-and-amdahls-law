import csv
import sys
from pathlib import Path
from statistics import median

# 1. Input and output paths
ROOT = Path(__file__).resolve().parent
RESULTS = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "results" / "task5"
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
LINE_SIZE = int(settings["LINE_SIZE"])
FS_THREADS = [int(x) for x in settings["FS_THREADS"].split()]

def get_median(rows, col):
    vals = []
    for r in rows:
        if r["ok"] == "1":
            v = r.get(col, "")
            if v not in ("", "NA", "timeout", "error"):
                vals.append(float(v))
    return median(vals) if vals else None

# 3. Summarize Task 5a
with open(RESULTS / "task5a_runs.csv") as f:
    runs_5a = list(csv.DictReader(f))

PLACEMENT_INFO = [
    ("smt_siblings", "SMT siblings (same core)", "L1 / L2"),
    ("diff_cores", "Different cores, same socket", "L3"),
    ("diff_socket_numa", "Different sockets / NUMA", "Inter-socket"),
    ("unpinned", "Unpinned", "OS scheduled"),
]

summary_5a = []
for key, label, cache_path in PLACEMENT_INFO:
    rows = [r for r in runs_5a if r["placement"] == key]
    if not rows:
        continue
    passed = sum(1 for r in rows if r["ok"] == "1")
    summary_5a.append({
        "placement": key,
        "label": label,
        "mask": rows[0]["mask"],
        "cache_path": cache_path,
        "runs": len(rows),
        "passed": passed,
        "median_time_s": get_median(rows, "time_s"),
        "median_ops_total": get_median(rows, "ops_total"),
        "median_ns_per_handoff": get_median(rows, "ns_per_handoff"),
        "median_cpu_s": get_median(rows, "cpu_s"),
        "median_switches": get_median(rows, "context_switches"),
        "sample_cpus": rows[0]["cpu_ids"],
    })

if summary_5a:
    with open(RESULTS / "summary_5a.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(summary_5a[0].keys()))
        w.writeheader()
        w.writerows(summary_5a)

# 4. Summarize Task 5b
with open(RESULTS / "task5b_runs.csv") as f:
    runs_5b = list(csv.DictReader(f))

summary_5b = []
for n in FS_THREADS:
    for variant in ("packed", "padded"):
        rows = [r for r in runs_5b if int(r["N"]) == n and r["variant"] == variant]
        if not rows:
            continue
        passed = sum(1 for r in rows if r["ok"] == "1")
        summary_5b.append({
            "N": n,
            "variant": variant,
            "runs": len(rows),
            "passed": passed,
            "median_time_s": get_median(rows, "time_s"),
            "median_ns_per_inc": get_median(rows, "ns_per_inc"),
            "median_cpu_s": get_median(rows, "cpu_s"),
            "median_switches": get_median(rows, "context_switches"),
        })

if summary_5b:
    with open(RESULTS / "summary_5b.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(summary_5b[0].keys()))
        w.writeheader()
        w.writerows(summary_5b)

# 5. Print & save Markdown tables
lines = []
lines.append(f"### Task 5a — Lock Hand-Off Cost (Lock = {settings['HANDOFF_LOCK']}, N = 2, W = 0)")
lines.append("| Placement | `taskset -c` | Cache Path | Median Time (s) | Median Acquisitions | Median ns / Hand-Off | Observed CPUs | Status |")
lines.append("|---|---|---|---:|---:|---:|---|---|")
for r in summary_5a:
    t_s = f"{r['median_time_s']:.4f}" if r["median_time_s"] is not None else "NA"
    ops = f"{int(r['median_ops_total']):,}" if r["median_ops_total"] is not None else "NA"
    ns = f"{r['median_ns_per_handoff']:.2f}" if r["median_ns_per_handoff"] is not None else "NA"
    lines.append(
        f"| {r['label']} | `{r['mask']}` | {r['cache_path']} | {t_s} | {ops} | **{ns}** | `{r['sample_cpus']}` | {r['passed']}/{r['runs']} PASS |"
    )
if settings.get("DIFF_NUMA_MASK", "NA") == "NA":
    lines.append("| Different sockets / NUMA | N/A | Inter-socket | N/A | N/A | N/A | Single socket / 1 NUMA node | N/A |")

lines.append(f"\n### Task 5b — False Sharing: Packed vs. Padded (Cache Line = {LINE_SIZE} B, Iters/Thread = {int(settings['FS_ITERS']):,})")
lines.append("| N | Packed Median Time (s) | Padded Median Time (s) | Packed ns/inc | Padded ns/inc | Speedup (Packed / Padded) | Status |")
lines.append("|---:|---:|---:|---:|---:|---:|---|")
speedups_5b = []
for n in FS_THREADS:
    pk = next((r for r in summary_5b if r["N"] == n and r["variant"] == "packed"), None)
    pd = next((r for r in summary_5b if r["N"] == n and r["variant"] == "padded"), None)
    if not pk or not pd:
        continue
    t_pk, t_pd = pk["median_time_s"], pd["median_time_s"]
    sp = (t_pk / t_pd) if (t_pk and t_pd and t_pd > 0) else None
    speedups_5b.append((n, t_pk, t_pd, sp))
    lines.append(
        f"| {n} | {t_pk:.4f} | {t_pd:.4f} | {pk['median_ns_per_inc']:.2f} | {pd['median_ns_per_inc']:.2f} | **{sp:.2f}x** | {pk['passed']}/{pk['runs']} & {pd['passed']}/{pd['runs']} PASS |"
    )

table_text = "\n".join(lines) + "\n"
(RESULTS / "tables_task5.txt").write_text(table_text)
print("\n" + table_text)

# 6. Plots
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

plt.rcParams["font.size"] = 11
plt.rcParams["axes.titlesize"] = 14
plt.rcParams["axes.labelsize"] = 12

# Plot 1: Task 5a ns per hand-off
if summary_5a:
    fig, ax = plt.subplots(figsize=(9, 5.5))
    x = list(range(len(summary_5a)))
    vals = [r["median_ns_per_handoff"] for r in summary_5a]
    xlabels = [f"{r['label']}\n({r['mask']})" for r in summary_5a]
    bars = ax.bar(x, vals, color=["#2ca02c", "#1f77b4", "#ff7f0e"][:len(x)], width=0.55)
    for bar, v in zip(bars, vals):
        ax.annotate(f"{v:.2f} ns", (bar.get_x() + bar.get_width() / 2, v),
                    xytext=(0, 5), textcoords="offset points", ha="center", va="bottom", fontweight="bold")
    ax.set_xticks(x)
    ax.set_xticklabels(xlabels)
    ax.set_ylabel("Nanoseconds per lock hand-off (ns)")
    ax.set_title(f"Task 5a: Lock Hand-Off Cost by CPU Placement ({settings['HANDOFF_LOCK']} lock)")
    ax.set_ylim(0, max(vals) * 1.25)
    ax.grid(axis="y", alpha=0.3)
    fig.tight_layout()
    out1 = PLOTS / "01_handoff_ns.png"
    fig.savefig(out1, dpi=300, bbox_inches="tight")
    plt.close(fig)
    print("Saved:", out1)

# Plot 2: Task 5b Packed vs Padded execution time
if speedups_5b:
    fig, ax = plt.subplots(figsize=(9, 5.5))
    x = list(range(len(speedups_5b)))
    width = 0.35
    pk_vals = [t_pk for _, t_pk, _, _ in speedups_5b]
    pd_vals = [t_pd for _, _, t_pd, _ in speedups_5b]

    b1 = ax.bar([i - width / 2 for i in x], pk_vals, width=width, color="#d62728", label="Packed (false sharing)")
    b2 = ax.bar([i + width / 2 for i in x], pd_vals, width=width, color="#2ca02c", label=f"Padded ({LINE_SIZE}B cache line)")

    for bar, v in zip(b1, pk_vals):
        ax.annotate(f"{v:.3f} s", (bar.get_x() + bar.get_width() / 2, v),
                    xytext=(0, 4), textcoords="offset points", ha="center", va="bottom")
    for bar, v in zip(b2, pd_vals):
        ax.annotate(f"{v:.3f} s", (bar.get_x() + bar.get_width() / 2, v),
                    xytext=(0, 4), textcoords="offset points", ha="center", va="bottom")

    ax.set_xticks(x)
    ax.set_xticklabels([f"N = {n}" + (" (H)" if n == H else "") for n, _, _, _ in speedups_5b])
    ax.set_ylabel("Median execution time (seconds)")
    ax.set_title("Task 5b: False Sharing — Packed vs. Padded Execution Time")
    ax.set_ylim(0, max(pk_vals + pd_vals) * 1.22)
    ax.legend()
    ax.grid(axis="y", alpha=0.3)
    fig.tight_layout()
    out2 = PLOTS / "02_false_sharing_time.png"
    fig.savefig(out2, dpi=300, bbox_inches="tight")
    plt.close(fig)
    print("Saved:", out2)

    # Plot 3: Speedup of Padded over Packed
    fig, ax = plt.subplots(figsize=(8.5, 5))
    sp_vals = [sp for _, _, _, sp in speedups_5b]
    b3 = ax.bar(x, sp_vals, width=0.5, color="#1f77b4")
    for bar, v in zip(b3, sp_vals):
        ax.annotate(f"{v:.2f}x", (bar.get_x() + bar.get_width() / 2, v),
                    xytext=(0, 5), textcoords="offset points", ha="center", va="bottom", fontweight="bold")
    ax.axhline(1.0, color="black", linestyle="--", alpha=0.6, label="No speedup (1.0x)")
    ax.set_xticks(x)
    ax.set_xticklabels([f"N = {n}" + (" (H)" if n == H else "") for n, _, _, _ in speedups_5b])
    ax.set_ylabel("Speedup (T_packed / T_padded)")
    ax.set_title("Task 5b: Speedup from Eliminating False Sharing")
    ax.set_ylim(0, max(sp_vals) * 1.25)
    ax.legend()
    ax.grid(axis="y", alpha=0.3)
    fig.tight_layout()
    out3 = PLOTS / "03_false_sharing_speedup.png"
    fig.savefig(out3, dpi=300, bbox_inches="tight")
    plt.close(fig)
    print("Saved:", out3)

print("\nTASK 5 ANALYSIS FINISHED")
print("Tables:", RESULTS / "tables_task5.txt")
print("Plots:", PLOTS)