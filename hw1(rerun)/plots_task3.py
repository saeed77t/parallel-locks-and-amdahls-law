#!/usr/bin/env python3
"""IEEE-style plots and summary CSV for Task 3 (Lock Zoo)."""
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

LOCK_ORDER = ["tas", "ttas", "backoff", "ticket", "mutex"]
LOCK_COLORS = {"tas": "#D55E00", "ttas": "#0072B2", "backoff": "#009E73", "ticket": "#CC79A7", "mutex": "#E69F00"}

ROOT = Path(__file__).resolve().parent
IS_TEST = "--test" in sys.argv[1:]
RES = ROOT / "results" / ("task3_test" if IS_TEST else "task3")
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
    H2 = int(settings["H2"])
    ITERS = int(settings["ITERS"])

    with (RES / "runs.csv").open() as f:
        runs = list(csv.DictReader(f))

    t_serial = statistics.median(valid_floats([r for r in runs if r["experiment"] == "serial"], "time_s"))

    groups = {}
    for r in runs:
        groups.setdefault((r["experiment"], r["lock"], int(r["N"]), r["pause"]), []).append(r)

    summary = []
    for (exp, lock, n, pause), grp in sorted(groups.items()):
        t_m, t_lo, t_hi = med_minmax(valid_floats(grp, "time_s"))
        c_m, _, _ = med_minmax(valid_floats(grp, "cpu_time_s"))
        sw_m, _, _ = med_minmax(valid_floats(grp, "context_switches"))
        op_m, _, _ = med_minmax(valid_floats(grp, "ops_total"))
        j_m, j_lo, j_hi = med_minmax(valid_floats(grp, "jain"))
        mm_m, _, _ = med_minmax(valid_floats(grp, "max_min"))
        cost_ns = ((t_m - t_serial) / ITERS) * 1e9 if (exp == "uncontended" and t_m is not None) else None
        speedup = (t_serial / t_m) if (exp in ("uncontended", "pause_comparison") and t_m) else None
        summary.append({
            "experiment": exp, "lock": lock, "N": n, "pause": pause,
            "runs": len(grp), "passed": sum(1 for r in grp if r["ok"] == "1"),
            "median_time_s": t_m, "time_lo": t_lo, "time_hi": t_hi,
            "median_cpu_s": c_m, "median_switches": sw_m,
            "median_ops": op_m, "median_jain": j_m, "jain_lo": j_lo, "jain_hi": j_hi,
            "median_max_min": mm_m, "lock_cost_ns": cost_ns, "speedup": speedup,
        })

    with (RES / "summary.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(summary[0].keys()))
        w.writeheader()
        w.writerows(summary)

    fig, (ax1, ax2, ax3) = plt.subplots(1, 3, figsize=(7.16, 2.75), constrained_layout=True)

    x = np.arange(len(LOCK_ORDER))
    costs, clo, chi, cols = [], [], [], []
    for lk in LOCK_ORDER:
        grp = groups[("uncontended", lk, 1, "pause")]
        per_run = [((float(r["time_s"]) - t_serial) / ITERS) * 1e9 for r in grp if r["ok"] == "1"]
        m, lo, hi = med_minmax(per_run)
        costs.append(m); clo.append(lo); chi.append(hi)
        cols.append(LOCK_COLORS[lk])

    ax1.bar(x, costs, yerr=[clo, chi], color=cols, width=0.56, capsize=2.2, error_kw={"lw": 0.8})
    ax1.axhline(0, color="black", lw=0.7)
    y_bot_a = min(0.0, min(v - lo for v, lo in zip(costs, clo)) - 4.0)
    y_top_a = max(10.0, max(v + hi for v, hi in zip(costs, chi)) * 1.18)
    for i, v in enumerate(costs):
        ax1.text(i, max(0.0, v) + chi[i] + 0.02 * y_top_a, f"{v:.1f}", ha="center", va="bottom", fontsize=6.6, fontweight="bold")
    ax1.set_xticks(x)
    ax1.set_xticklabels(["TAS", "TTAS", "Backoff", "Ticket", "Mutex"], rotation=25, ha="right")
    ax1.set_ylabel("Est. Δ Time/Op vs. Serial (ns)")
    ax1.set_title("(a) Est. Uncontended Δ Cost (N=1)")
    ax1.set_ylim(y_bot_a, y_top_a)
    ax1.grid(True, axis="y")

    w_bar = 0.36
    j_h, jh_lo, jh_hi, j_2h, j2h_lo, j2h_hi = [], [], [], [], [], []
    for lk in LOCK_ORDER:
        rh = next(s for s in summary if s["experiment"] == "fairness" and s["lock"] == lk and s["N"] == H)
        r2 = next(s for s in summary if s["experiment"] == "fairness" and s["lock"] == lk and s["N"] == H2)
        j_h.append(rh["median_jain"] or 0.0); jh_lo.append(rh["jain_lo"]); jh_hi.append(rh["jain_hi"])
        j_2h.append(r2["median_jain"] or 0.0); j2h_lo.append(r2["jain_lo"]); j2h_hi.append(r2["jain_hi"])

    ax2.bar(x - w_bar / 2, j_h, yerr=[jh_lo, jh_hi], width=w_bar, color="#0072B2", capsize=2.0, label=f"N=H ({H})")
    ax2.bar(x + w_bar / 2, j_2h, yerr=[j2h_lo, j2h_hi], width=w_bar, color="#D55E00", capsize=2.0, label=f"N=2H ({H2})")
    ax2.axhline(1.0, color="black", ls="--", lw=0.9, label="Ideal (J=1)")
    ax2.set_xticks(x)
    ax2.set_xticklabels(["TAS", "TTAS", "Backoff", "Ticket", "Mutex"], rotation=25, ha="right")
    ax2.set_ylabel("Jain's Fairness Index $J$")
    ax2.set_title("(b) Fairness (W=0)")
    ax2.set_ylim(0, 1.32)
    ax2.grid(True, axis="y")
    ax2.legend(loc="upper center", ncol=2, frameon=True, columnspacing=0.6)

    xp = np.arange(2)
    p_t, p_lo, p_hi, np_t, np_lo, np_hi = [], [], [], [], [], []
    for n in (H, H2):
        rp = next(s for s in summary if s["experiment"] == "pause_comparison" and s["N"] == n and s["pause"] == "pause")
        rn = next(s for s in summary if s["experiment"] == "pause_comparison" and s["N"] == n and s["pause"] == "nopause")
        p_t.append(rp["median_time_s"]); p_lo.append(rp["time_lo"]); p_hi.append(rp["time_hi"])
        np_t.append(rn["median_time_s"]); np_lo.append(rn["time_lo"]); np_hi.append(rn["time_hi"])
    b1 = ax3.bar(xp - w_bar / 2, p_t, yerr=[p_lo, p_hi], width=w_bar, color="#009E73", capsize=2.2, label="-DUSE_PAUSE")
    b2 = ax3.bar(xp + w_bar / 2, np_t, yerr=[np_lo, np_hi], width=w_bar, color="#CC79A7", capsize=2.2, label="No pause")
    ymax_c = max(v + h for v, h in zip(p_t + np_t, p_hi + np_hi)) * 1.28
    for b, v, hi in zip(b1, p_t, p_hi):
        ax3.text(b.get_x() + b.get_width() / 2, v + hi + 0.02 * ymax_c, f"{v:.2f}s", ha="center", va="bottom", fontsize=6.6)
    for b, v, hi in zip(b2, np_t, np_hi):
        ax3.text(b.get_x() + b.get_width() / 2, v + hi + 0.02 * ymax_c, f"{v:.2f}s", ha="center", va="bottom", fontsize=6.6)
    ax3.set_xticks(xp)
    ax3.set_xticklabels([f"N={H} (H)", f"N={H2} (2H)"])
    ax3.set_ylabel("Median Time (s)")
    ax3.set_title("(c) TTAS Spin Hint (F=0.1)")
    ax3.set_ylim(0, ymax_c)
    ax3.grid(True, axis="y")
    ax3.legend(loc="upper left", frameon=True)

    for ext in ("png", "svg", "pdf"):
        fig.savefig(PLOTS / f"task3_lock_zoo.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
    plt.close(fig)
    print("Saved Task 3 plots in", PLOTS)


if __name__ == "__main__":
    main()
