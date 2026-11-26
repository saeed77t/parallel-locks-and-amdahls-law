#!/usr/bin/env python3
"""IEEE-style race error plot and summary CSV for Task 1b."""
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
    "lines.linewidth": 1.4,
    "lines.markersize": 4.6,
    "savefig.dpi": 300,
    "pdf.fonttype": 42,
    "svg.fonttype": "none",
})

ROOT = Path(__file__).resolve().parent
IS_TEST = "--test" in sys.argv[1:]
RES = ROOT / "results" / ("task1b_test" if IS_TEST else "task1b")
PLOTS = ROOT / "results" / ("plots_test" if IS_TEST else "plots")
PLOTS.mkdir(parents=True, exist_ok=True)


def med_minmax(vals):
    m = statistics.median(vals)
    return m, m - min(vals), max(vals) - m


def main():
    with (RES / "details.csv").open() as f:
        details = list(csv.DictReader(f))

    groups = {}
    for d in details:
        key = (int(d["W"]), int(d["C"]), d["F_base"], int(d["N"]))
        groups.setdefault(key, []).append(d)

    summary = []
    for (w, c, fb, n), grp in sorted(groups.items()):
        tot_loss = [100.0 * (int(r["expected_total"]) - int(r["actual_total"])) / int(r["expected_total"]) for r in grp]
        hist_loss = [100.0 * (int(r["expected_hist_sum"]) - int(r["actual_hist_sum"])) / int(r["expected_hist_sum"]) for r in grp]
        tm, tlo, thi = med_minmax(tot_loss)
        hm, hlo, hhi = med_minmax(hist_loss)
        summary.append({
            "W": w, "C": c, "F_base": fb, "N": n, "runs": len(grp),
            "passed": sum(1 for r in grp if r["ok"] == "1"),
            "median_total_loss_pct": tm, "tot_lo": tlo, "tot_hi": thi,
            "median_hist_loss_pct": hm, "hist_lo": hlo, "hist_hi": hhi,
            "median_actual_total": statistics.median(int(r["actual_total"]) for r in grp),
            "expected_total": int(grp[0]["expected_total"]),
        })

    with (RES / "summary.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(summary[0].keys()))
        w.writeheader()
        w.writerows(summary)

    configs = sorted({(r["W"], r["C"], r["F_base"]) for r in summary}, key=lambda x: (x[1], x[0]), reverse=True)
    ns = sorted({r["N"] for r in summary})
    styles = [("#D55E00", "o", "-"), ("#0072B2", "s", "--"), ("#009E73", "^", "-."), ("#CC79A7", "D", ":")]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.16, 2.85), constrained_layout=True)
    x = np.arange(len(ns))
    for idx, (w, c, fb) in enumerate(configs):
        col, mk, ls = styles[idx % len(styles)]
        lbl = f"W={w}, C={c}" + (f" (F={fb})" if fb != "NA" else "")
        sub = [next(r for r in summary if r["W"] == w and r["C"] == c and r["N"] == n) for n in ns]
        ax1.errorbar(x, [r["median_total_loss_pct"] for r in sub],
                     yerr=[[r["tot_lo"] for r in sub], [r["tot_hi"] for r in sub]],
                     color=col, marker=mk, ls=ls, capsize=2.2, label=lbl)
        ax2.errorbar(x, [r["median_hist_loss_pct"] for r in sub],
                     yerr=[[r["hist_lo"] for r in sub], [r["hist_hi"] for r in sub]],
                     color=col, marker=mk, ls=ls, capsize=2.2, label=lbl)

    for ax, title, yl in [
        (ax1, "(a) Lost Updates on S->total", "Lost Total Updates (%)"),
        (ax2, "(b) Lost Histogram Updates", "Lost Histogram Updates (%)"),
    ]:
        ax.set_xticks(x)
        ax.set_xticklabels([f"N={n}" for n in ns])
        ax.set_xlabel("Number of Threads ($N$)")
        ax.set_ylabel(yl)
        ax.set_title(title)
        ax.set_ylim(-2, 108)
        ax.grid(True)

    handles, labels = ax1.get_legend_handles_labels()
    fig.legend(handles, labels, loc="upper center", bbox_to_anchor=(0.5, 1.07), ncol=4, frameon=True)

    for ext in ("png", "svg", "pdf"):
        fig.savefig(PLOTS / f"task1b_race_errors.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
    plt.close(fig)
    print("Saved Task 1b plots in", PLOTS)


if __name__ == "__main__":
    main()
