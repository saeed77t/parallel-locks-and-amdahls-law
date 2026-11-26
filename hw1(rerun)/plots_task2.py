#!/usr/bin/env python3
"""IEEE-style plots and summary CSV for Task 2 (Peterson lock)."""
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
RES = ROOT / "results" / ("task2_test" if IS_TEST else "task2")
T1A = ROOT / "results" / ("task1a_test" if IS_TEST and (ROOT / "results" / "task1a_test").exists() else "task1a")
PLOTS = ROOT / "results" / ("plots_test" if IS_TEST else "plots")
PLOTS.mkdir(parents=True, exist_ok=True)


def med_minmax(vals):
    if not vals:
        return None, 0.0, 0.0
    m = statistics.median(vals)
    return m, m - min(vals), max(vals) - m


def load_serial_baseline():
    sum_file = T1A / "summary.csv"
    if sum_file.exists():
        with sum_file.open() as f:
            for r in csv.DictReader(f):
                if abs(float(r["target_F"]) - 0.5) < 1e-6:
                    return float(r["median_serial_s"]), float(r["F_measured"])
    runs_file = T1A / "runs.csv"
    if runs_file.exists():
        with runs_file.open() as f:
            rows = [r for r in csv.DictReader(f) if abs(float(r["target_F"]) - 0.5) < 1e-6 and r["ok"] == "1"]
        if rows:
            return statistics.median(float(r["serial_time_s"]) for r in rows), float(rows[0]["F_measured"])
    return None, 0.5


def main():
    with (RES / "runs.csv").open() as f:
        runs = list(csv.DictReader(f))
    with (RES / "details.csv").open() as f:
        details = list(csv.DictReader(f))

    variants = ["plain", "volatile", "atomic"]
    labels = ["Plain (int)", "Volatile", "Atomic (seq_cst)"]
    summary = []
    for v in variants:
        r_grp = [r for r in runs if r["lock"] == f"peterson_{v}"]
        d_grp = [d for d in details if d["lock"] == f"peterson_{v}"]
        passed = sum(1 for r in r_grp if r["ok"] == "1")
        timeouts = sum(1 for r in r_grp if r["time_s"] == "timeout")
        errors = sum(1 for r in r_grp if r["time_s"] == "error")
        wrong = len(r_grp) - passed - timeouts - errors
        times = [float(r["time_s"]) for r in r_grp if r["time_s"] not in ("timeout", "error", "")]
        tm, tlo, thi = med_minmax(times)
        lost_pct = [100.0 * (int(d["expected_total"]) - int(d["actual_total"])) / int(d["expected_total"]) for d in d_grp]
        lm, llo, lhi = med_minmax(lost_pct)
        summary.append({
            "variant": v, "runs": len(r_grp),
            "passed": passed, "wrong": wrong, "timeouts": timeouts, "errors": errors,
            "median_time_s": tm, "time_lo": tlo, "time_hi": thi,
            "median_lost_total_pct": lm, "lost_lo": llo, "lost_hi": lhi,
        })

    t_ser, f_meas = load_serial_baseline()
    if t_ser is None:
        # Fallback if Task 2 ran standalone before Task 1a
        t_ser = summary[2]["median_time_s"] or 1.0

    for r in summary:
        if r["passed"] == r["runs"] and r["median_time_s"]:
            r["valid_speedup"] = t_ser / r["median_time_s"]
        else:
            r["valid_speedup"] = None

    with (RES / "summary.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(summary[0].keys()))
        w.writeheader()
        w.writerows(summary)

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.16, 2.8), constrained_layout=True)
    x = np.arange(len(variants))
    p_cnt = [r["passed"] for r in summary]
    w_cnt = [r["wrong"] for r in summary]
    t_cnt = [r["timeouts"] for r in summary]

    ax1.bar(x, p_cnt, color="#009E73", width=0.50, label="Pass (exact)")
    ax1.bar(x, w_cnt, bottom=p_cnt, color="#D55E00", width=0.50, label="Fail (race)")
    ax1.bar(x, t_cnt, bottom=np.array(p_cnt) + np.array(w_cnt), color="#E69F00", width=0.50, label="Timeout")
    for i, r in enumerate(summary):
        ax1.text(i, r["runs"] + 0.25, f"{r['passed']}/{r['runs']}", ha="center", va="bottom", fontsize=7.5, fontweight="bold")
    ax1.set_xticks(x)
    ax1.set_xticklabels(labels)
    ax1.set_ylabel("Runs")
    ax1.set_title("(a) Peterson Correctness (N=2, F=0.5)")
    ax1.set_ylim(0, max(r["runs"] for r in summary) * 1.45 + 1.0)
    ax1.grid(True, axis="y")
    ax1.legend(loc="upper center", ncol=3, frameon=True, columnspacing=0.8)

    amdahl_target = 1.0 / (0.5 + 0.5 / 2.0)
    amdahl_meas = 1.0 / (f_meas + (1.0 - f_meas) / 2.0)

    sp_vals, sp_lo, sp_hi, bar_cols, bar_valid = [], [], [], [], []
    for r in summary:
        r_grp = [row for row in runs if row["lock"] == f"peterson_{r['variant']}" and row["time_s"] not in ("timeout", "error", "")]
        is_valid = (r["passed"] == r["runs"])
        bar_valid.append(is_valid)
        if r_grp:
            sps = [t_ser / float(row["time_s"]) for row in r_grp]
            m, lo, hi = med_minmax(sps)
            sp_vals.append(m); sp_lo.append(lo); sp_hi.append(hi)
            bar_cols.append("#009E73" if is_valid else "#D55E00")
        else:
            sp_vals.append(0.0); sp_lo.append(0.0); sp_hi.append(0.0)
            bar_cols.append("#E69F00")

    bars = ax2.bar(x, sp_vals, yerr=[sp_lo, sp_hi], color=bar_cols, width=0.50, capsize=2.5, error_kw={"lw": 0.9})
    for i, b in enumerate(bars):
        if not bar_valid[i] and sp_vals[i] > 0:
            b.set_hatch("//")
            b.set_edgecolor("black")
    ax2.axhline(amdahl_target, color="black", ls="--", lw=1.2, label=f"Amdahl target ({amdahl_target:.3f}x)")
    ax2.axhline(amdahl_meas, color="#555555", ls=":", lw=1.2, label=f"Amdahl meas. ({amdahl_meas:.3f}x)")
    ax2.axhline(1.0, color="#888888", ls="-.", lw=0.9, label="Serial (1.0x)")
    for i, v in enumerate(sp_vals):
        if v == 0:
            txt = "HANG"
        elif not bar_valid[i]:
            txt = f"INVALID\n({v:.2f}x, {summary[i]['median_time_s']:.2f}s)"
        else:
            txt = f"{v:.2f}x\n({summary[i]['median_time_s']:.2f}s)"
        ax2.text(i, v + (sp_hi[i] if v > 0 else 0) + 0.05, txt, ha="center", va="bottom", fontsize=7.0)
    ax2.set_xticks(x)
    ax2.set_xticklabels(labels)
    ax2.set_ylabel("T_serial / T_variant (Valid = solid, Race = hatched)")
    ax2.set_title("(b) Elapsed-Time Ratio (N=2, F=0.5)")
    ax2.set_ylim(0, max(amdahl_target, max(sp_vals) + max(sp_hi)) * 1.38)
    ax2.grid(True, axis="y")
    ax2.legend(loc="upper center", ncol=2, frameon=True, columnspacing=0.8)

    for ext in ("png", "svg", "pdf"):
        fig.savefig(PLOTS / f"task2_peterson.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
    plt.close(fig)
    print("Saved Task 2 plots in", PLOTS)


if __name__ == "__main__":
    main()
