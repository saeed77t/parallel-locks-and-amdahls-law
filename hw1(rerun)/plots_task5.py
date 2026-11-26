#!/usr/bin/env python3
"""IEEE-style plots and summary tables for Task 5."""
import csv
import statistics
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

plt.rcParams.update({
    "font.family": "serif",
    "font.serif": ["Times New Roman", "Liberation Serif", "DejaVu Serif"],
    "mathtext.fontset": "stix",
    "font.size": 8.5,
    "axes.titlesize": 9.2,
    "axes.titleweight": "bold",
    "axes.labelsize": 8.5,
    "xtick.labelsize": 7.5,
    "ytick.labelsize": 7.5,
    "legend.fontsize": 7.0,
    "axes.linewidth": 0.75,
    "grid.linewidth": 0.5,
    "grid.alpha": 0.35,
    "grid.linestyle": "--",
    "savefig.dpi": 300,
    "pdf.fonttype": 42,
    "svg.fonttype": "none",
})

ROOT = Path(__file__).resolve().parent
IS_TEST = "--test" in sys.argv[1:]
RES = ROOT / "results" / ("task5_test" if IS_TEST else "task5")
PLOTS = ROOT / "results" / ("plots_test" if IS_TEST else "plots")
PLOTS.mkdir(parents=True, exist_ok=True)


def valid_floats(rows, col):
    vals = []
    for r in rows:
        if r.get("ok") == "1":
            v = r.get(col, "")
            if v not in ("", "NA", "timeout", "error", "inf", None):
                vals.append(float(v))
    return vals


def med_minmax(vals):
    if not vals:
        return None, 0.0, 0.0
    m = statistics.median(vals)
    return m, m - min(vals), max(vals) - m


def main():
    settings = {}
    with (RES / "settings.txt").open() as f:
        for line in f:
            if "=" in line:
                k, v = line.strip().split("=", 1)
                settings[k] = v
    H = int(settings["H"])
    line_sz = int(settings["LINE_SIZE"])
    fs_threads = [int(x) for x in settings["FS_THREADS"].split()]

    with (RES / "task5a_runs.csv").open() as f:
        runs_5a = list(csv.DictReader(f))
    with (RES / "task5b_runs.csv").open() as f:
        runs_5b = list(csv.DictReader(f))

    placements = [
        ("smt_siblings", "SMT siblings\n(same core)", "L1 / L2"),
        ("diff_cores", "Diff. cores\n(same socket)", "L3"),
        ("diff_socket_numa", "Diff. socket\n/ NUMA", "Inter-socket"),
        ("unpinned", "Unpinned\n(OS default)", "OS scheduled"),
    ]
    sum_5a = []
    for key, lbl, path in placements:
        grp = [r for r in runs_5a if r["placement"] == key]
        if not grp:
            continue
        ns_m, ns_lo, ns_hi = med_minmax(valid_floats(grp, "ns_per_handoff"))
        t_m, _, _ = med_minmax(valid_floats(grp, "time_s"))
        op_m, _, _ = med_minmax(valid_floats(grp, "ops_total"))
        sum_5a.append({
            "placement": key, "label": lbl.replace("\n", " "), "short_label": lbl,
            "mask": grp[0]["mask"], "cache_path": path,
            "runs": len(grp), "passed": sum(1 for r in grp if r["ok"] == "1"),
            "median_time_s": t_m, "median_ops_total": op_m,
            "median_ns_per_handoff": ns_m, "ns_lo": ns_lo, "ns_hi": ns_hi,
            "sample_cpus": grp[0]["cpu_ids"],
        })

    if sum_5a:
        with (RES / "summary_5a.csv").open("w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=list(sum_5a[0].keys()))
            w.writeheader()
            w.writerows(sum_5a)

    sum_5b = []
    for n in fs_threads:
        for var in ("packed", "padded"):
            grp = [r for r in runs_5b if int(r["N"]) == n and r["variant"] == var]
            if not grp:
                continue
            t_m, t_lo, t_hi = med_minmax(valid_floats(grp, "time_s"))
            pt_m, pt_lo, pt_hi = med_minmax(valid_floats(grp, "per_thread_ns_per_inc"))
            ag_m, ag_lo, ag_hi = med_minmax(valid_floats(grp, "agg_ns_per_inc"))
            sum_5b.append({
                "N": n, "variant": var, "runs": len(grp),
                "passed": sum(1 for r in grp if r["ok"] == "1"),
                "median_time_s": t_m, "time_lo": t_lo, "time_hi": t_hi,
                "median_per_thread_ns_per_inc": pt_m, "per_thread_ns_lo": pt_lo, "per_thread_ns_hi": pt_hi,
                "median_agg_ns_per_inc": ag_m, "agg_ns_lo": ag_lo, "agg_ns_hi": ag_hi,
            })

    if sum_5b:
        with (RES / "summary_5b.csv").open("w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=list(sum_5b[0].keys()))
            w.writeheader()
            w.writerows(sum_5b)

    lines = [f"### Task 5a — Lock Hand-Off Cost (Lock={settings['HANDOFF_LOCK']}, N=2, W=0)"]
    lines.append("| Placement | taskset -c | Cache Path | Median Time (s) | Median Ops | ns / Hand-Off | Observed CPUs | Status |")
    lines.append("|---|---|---|---:|---:|---:|---|---|")
    for r in sum_5a:
        lines.append(
            f"| {r['label']} | `{r['mask']}` | {r['cache_path']} | {r['median_time_s']:.4f} | "
            f"{int(r['median_ops_total']):,} | **{r['median_ns_per_handoff']:.2f}** | `{r['sample_cpus']}` | {r['passed']}/{r['runs']} PASS |"
        )
    if settings.get("DIFF_NUMA_MASK", "NA") == "NA":
        lines.append("| Diff. socket / NUMA | N/A | Inter-socket | N/A | N/A | N/A | Single socket / 1 NUMA node | N/A |")

    lines.append(f"\n### Task 5b — False Sharing (Cache Line = {line_sz} B, Iters/Thread = {int(settings['FS_ITERS']):,})")
    lines.append("| N | Packed (s) | Padded (s) | Packed ns/inc (per-thread) | Padded ns/inc (per-thread) | Packed ns/inc (aggregate) | Padded ns/inc (aggregate) | Speedup |")
    lines.append("|---:|---:|---:|---:|---:|---:|---:|---:|")
    for n in fs_threads:
        pk = next(r for r in sum_5b if r["N"] == n and r["variant"] == "packed")
        pd = next(r for r in sum_5b if r["N"] == n and r["variant"] == "padded")
        sp = pk["median_time_s"] / pd["median_time_s"]
        lines.append(
            f"| {n} | {pk['median_time_s']:.4f} | {pd['median_time_s']:.4f} | "
            f"{pk['median_per_thread_ns_per_inc']:.2f} | {pd['median_per_thread_ns_per_inc']:.2f} | "
            f"{pk['median_agg_ns_per_inc']:.2f} | {pd['median_agg_ns_per_inc']:.2f} | **{sp:.2f}x** |"
        )
    (RES / "tables_task5.txt").write_text("\n".join(lines) + "\n")

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.16, 2.75), constrained_layout=True)

    x1 = np.arange(len(sum_5a))
    pal_5a = ["#009E73", "#0072B2", "#CC79A7", "#E69F00"]
    vals1 = [r["median_ns_per_handoff"] for r in sum_5a]
    lo1 = [r["ns_lo"] for r in sum_5a]
    hi1 = [r["ns_hi"] for r in sum_5a]
    ax1.bar(x1, vals1, yerr=[lo1, hi1], width=0.50,
            color=[pal_5a[i % len(pal_5a)] for i in range(len(sum_5a))],
            capsize=2.5, error_kw={"lw": 0.9})
    ymax1 = max(v + h for v, h in zip(vals1, hi1)) * 1.22
    for i, v in enumerate(vals1):
        ax1.text(i, v + hi1[i] + 0.02 * ymax1, f"{v:.1f} ns", ha="center", va="bottom", fontsize=7.0, fontweight="bold")
    ax1.set_xticks(x1)
    ax1.set_xticklabels([f"{r['short_label']}\n({r['mask']})" for r in sum_5a])
    ax1.set_ylabel("Latency per Hand-Off (ns)")
    ax1.set_title("(a) Task 5a: Lock Hand-Off Placement")
    ax1.set_ylim(0, ymax1)
    ax1.grid(True, axis="y")

    x2 = np.arange(len(fs_threads))
    w_bar = 0.35
    pk_vals = [next(r["median_time_s"] for r in sum_5b if r["N"] == n and r["variant"] == "packed") for n in fs_threads]
    pk_lo = [next(r["time_lo"] for r in sum_5b if r["N"] == n and r["variant"] == "packed") for n in fs_threads]
    pk_hi = [next(r["time_hi"] for r in sum_5b if r["N"] == n and r["variant"] == "packed") for n in fs_threads]
    pd_vals = [next(r["median_time_s"] for r in sum_5b if r["N"] == n and r["variant"] == "padded") for n in fs_threads]
    pd_lo = [next(r["time_lo"] for r in sum_5b if r["N"] == n and r["variant"] == "padded") for n in fs_threads]
    pd_hi = [next(r["time_hi"] for r in sum_5b if r["N"] == n and r["variant"] == "padded") for n in fs_threads]

    ax2.bar(x2 - w_bar / 2, pk_vals, yerr=[pk_lo, pk_hi], width=w_bar, color="#D55E00", capsize=2.2, label="Packed (false sharing)")
    ax2.bar(x2 + w_bar / 2, pd_vals, yerr=[pd_lo, pd_hi], width=w_bar, color="#009E73", capsize=2.2, label=f"Padded ({line_sz} B)")
    ymax2 = max(v + h for v, h in zip(pk_vals, pk_hi)) * 1.28
    for i, (pkv, pdv) in enumerate(zip(pk_vals, pd_vals)):
        sp = pkv / pdv
        ax2.text(i - w_bar / 2, pkv + pk_hi[i] + 0.02 * ymax2, f"{pkv:.2f}s", ha="center", va="bottom", fontsize=6.8)
        ax2.text(i + w_bar / 2, pdv + pd_hi[i] + 0.02 * ymax2, f"{pdv:.2f}s\n({sp:.1f}x)", ha="center", va="bottom", fontsize=6.8)
    ax2.set_xticks(x2)
    ax2.set_xticklabels([f"N={n}" + (" (H)" if n == H else "") for n in fs_threads])
    ax2.set_ylabel("Median Execution Time (s)")
    ax2.set_title(f"(b) Task 5b: False Sharing ({int(settings['FS_ITERS']):,} iters/thr)")
    ax2.set_ylim(0, ymax2)
    ax2.grid(True, axis="y")
    ax2.legend(loc="upper left", frameon=True)

    for ext in ("png", "svg", "pdf"):
        fig.savefig(PLOTS / f"task5_cache_effects.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
    plt.close(fig)
    print("Saved Task 5 plots in", PLOTS)


if __name__ == "__main__":
    main()
