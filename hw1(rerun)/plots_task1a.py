#!/usr/bin/env python3
"""IEEE-style calibration plot and summary CSV for Task 1a."""
import csv
import statistics
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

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
RES = ROOT / "results" / ("task1a_test" if IS_TEST else "task1a")
PLOTS = ROOT / "results" / ("plots_test" if IS_TEST else "plots")
PLOTS.mkdir(parents=True, exist_ok=True)


def med_minmax(vals):
    m = statistics.median(vals)
    return m, m - min(vals), max(vals) - m


def main():
    with (RES / "calibration_scan.csv").open() as f:
        scan_rows = list(csv.DictReader(f))
    with (RES / "runs.csv").open() as f:
        serial_rows = list(csv.DictReader(f))

    env = {}
    if (RES / "calibrated_W.env").exists():
        for line in (RES / "calibrated_W.env").read_text().splitlines():
            if "=" in line:
                k, v = line.strip().split("=", 1)
                env[k] = v

    w_vals = sorted({int(r["W"]) for r in scan_rows})
    scan_sum = []
    for w in w_vals:
        grp = [r for r in scan_rows if int(r["W"]) == w]
        tw_m, tw_lo, tw_hi = med_minmax([float(r["T_private_ns"]) for r in grp])
        tc_m, tc_lo, tc_hi = med_minmax([float(r["T_shared_ns"]) for r in grp])
        f_m, f_lo, f_hi = med_minmax([float(r["F_measured"]) for r in grp])
        scan_sum.append({
            "W": w, "T_private_ns": tw_m, "tw_lo": tw_lo, "tw_hi": tw_hi,
            "T_shared_ns": tc_m, "tc_lo": tc_lo, "tc_hi": tc_hi,
            "F_measured": f_m, "f_lo": f_lo, "f_hi": f_hi,
        })

    serial_summary = []
    for target in ("0.5", "0.1"):
        grp = [r for r in serial_rows if abs(float(r["target_F"]) - float(target)) < 1e-6 and r["ok"] == "1"]
        if not grp:
            continue
        times = [float(r["serial_time_s"]) for r in grp]
        serial_summary.append({
            "target_F": target,
            "W": int(grp[0]["W"]),
            "C": int(grp[0]["C"]),
            "F_measured": float(grp[0]["F_measured"]),
            "median_serial_s": statistics.median(times),
            "min_serial_s": min(times),
            "max_serial_s": max(times),
        })

    with (RES / "summary.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(serial_summary[0].keys()))
        w.writeheader()
        w.writerows(serial_summary)

    w50 = int(env.get("W50", serial_summary[0]["W"]))
    w10 = int(env.get("W10", serial_summary[-1]["W"]))
    f50 = next(r["F_measured"] for r in scan_sum if r["W"] == w50)
    f10 = next(r["F_measured"] for r in scan_sum if r["W"] == w10)

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.16, 2.7), constrained_layout=True)
    ws = [r["W"] for r in scan_sum]
    ax1.errorbar(ws, [r["F_measured"] for r in scan_sum],
                 yerr=[[r["f_lo"] for r in scan_sum], [r["f_hi"] for r in scan_sum]],
                 fmt="-o", color="#0072B2", capsize=2.2, elinewidth=0.8,
                 label=r"Measured $F = T_C / (T_W + T_C)$")
    ax1.axhline(0.5, color="#D55E00", ls="--", lw=1.0, label="Target $F=0.50$")
    ax1.axhline(0.1, color="#009E73", ls=":", lw=1.1, label="Target $F=0.10$")
    ax1.scatter([w50, w10], [f50, f10], color=["#D55E00", "#009E73"], s=42, zorder=5, edgecolor="black", lw=0.6)
    ax1.annotate(f"W={w50}\n(F={f50:.3f})", (w50, f50), xytext=(8, 6), textcoords="offset points", fontsize=7.0)
    ax1.annotate(f"W={w10}\n(F={f10:.3f})", (w10, f10), xytext=(-14, 14), textcoords="offset points", fontsize=7.0)
    ax1.set_xlabel("Private Work Parameter $W$")
    ax1.set_ylabel("Measured Serial Fraction $F$")
    ax1.set_title("(a) Serial Fraction vs. $W$ ($C=64$)")
    ax1.set_xticks(ws)
    ax1.set_ylim(-0.02, 0.96)
    ax1.grid(True)
    ax1.legend(loc="upper right", frameon=True)

    ax2.errorbar(ws, [r["T_private_ns"] for r in scan_sum],
                 yerr=[[r["tw_lo"] for r in scan_sum], [r["tw_hi"] for r in scan_sum]],
                 fmt="-s", color="#0072B2", capsize=2.2, elinewidth=0.8, label=r"$T_{\mathrm{private}}(W)$")
    ax2.errorbar(ws, [r["T_shared_ns"] for r in scan_sum],
                 yerr=[[r["tc_lo"] for r in scan_sum], [r["tc_hi"] for r in scan_sum]],
                 fmt="--^", color="#D55E00", capsize=2.2, elinewidth=0.8, label=r"$T_{\mathrm{shared}}(C=64)$")
    ax2.set_xlabel("Private Work Parameter $W$")
    ax2.set_ylabel("Time per Iteration (ns)")
    ax2.set_title("(b) Component Latency Calibration")
    ax2.set_xticks(ws)
    ax2.set_ylim(bottom=0)
    ax2.grid(True)
    ax2.legend(loc="upper left", frameon=True)

    for ext in ("png", "svg", "pdf"):
        fig.savefig(PLOTS / f"task1a_calibration.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
    plt.close(fig)
    print("Saved Task 1a plots in", PLOTS)


if __name__ == "__main__":
    main()
