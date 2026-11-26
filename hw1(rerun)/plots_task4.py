#!/usr/bin/env python3
"""IEEE-style plots, summary CSV, and N=H table for Task 4."""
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

LOCK_ORDER = ["tas", "ttas", "backoff", "ticket", "mutex"]
LOCK_STYLE = {
    "tas":     {"label": "TAS",             "color": "#D55E00", "marker": "o", "ls": "-"},
    "ttas":    {"label": "TTAS",            "color": "#0072B2", "marker": "s", "ls": "--"},
    "backoff": {"label": "TTAS + Backoff",  "color": "#009E73", "marker": "^", "ls": "-"},
    "ticket":  {"label": "Ticket",          "color": "#CC79A7", "marker": "D", "ls": "-."},
    "mutex":   {"label": "pthread_mutex_t", "color": "#E69F00", "marker": "v", "ls": ":"},
}

ROOT = Path(__file__).resolve().parent
IS_TEST = "--test" in sys.argv[1:]
RES = ROOT / "results" / ("task4_test" if IS_TEST else "task4")
T1A = ROOT / "results" / ("task1a_test" if IS_TEST and (ROOT / "results" / "task1a_test").exists() else "task1a")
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


def load_measured_F():
    f_map = {"0.5": 0.5, "0.1": 0.1}
    sum_file = T1A / "summary.csv"
    if sum_file.exists():
        with sum_file.open() as f:
            for r in csv.DictReader(f):
                t = f"{float(r['target_F']):.1f}"
                if t in f_map:
                    f_map[t] = float(r["F_measured"])
    return f_map


def main():
    settings = {}
    with (RES / "settings.txt").open() as f:
        for line in f:
            if "=" in line:
                k, v = line.strip().split("=", 1)
                settings[k] = v
    H = int(settings["H"])
    H2 = int(settings["H2"])
    THREADS = [int(x) for x in settings["THREADS"].split()]

    with (RES / "runs.csv").open() as f:
        runs = list(csv.DictReader(f))

    f_meas_map = load_measured_F()
    serial_times = {}
    for F_str in ("0.5", "0.1"):
        serial_times[F_str] = statistics.median(valid_floats([r for r in runs if r["lock"] == "serial" and r["F"] == F_str], "time_s"))

    summary = []
    for F_str in ("0.5", "0.1"):
        F_target = float(F_str)
        F_meas = f_meas_map[F_str]
        t_ser = serial_times[F_str]
        for lk in LOCK_ORDER:
            for n in THREADS:
                grp = [r for r in runs if r["lock"] == lk and r["F"] == F_str and int(r["N"]) == n]
                if not grp:
                    continue
                passed = sum(1 for r in grp if r["ok"] == "1")
                timeouts = sum(1 for r in grp if r["time_s"] == "timeout")
                errors = sum(1 for r in grp if r["time_s"] == "error")
                t_vals = valid_floats(grp, "time_s")
                t_m, t_lo, t_hi = med_minmax(t_vals)
                sp_vals = [t_ser / t for t in t_vals if t > 0]
                sp_m, sp_lo, sp_hi = med_minmax(sp_vals)
                kf_vals = [((1.0 / (t_ser / t)) - 1.0 / n) / (1.0 - 1.0 / n) for t in t_vals if 2 <= n <= H]
                kf_m, kf_lo, kf_hi = med_minmax(kf_vals)
                cpu_m, _, _ = med_minmax(valid_floats(grp, "cpu_time_s"))
                sw_m, _, _ = med_minmax(valid_floats(grp, "context_switches"))
                n_eff = min(n, H)
                summary.append({
                    "F": F_str, "lock": lk, "N": n, "runs": len(grp),
                    "passed": passed, "timeouts": timeouts, "errors": errors,
                    "median_time_s": t_m, "time_lo": t_lo, "time_hi": t_hi,
                    "speedup": sp_m, "sp_lo": sp_lo, "sp_hi": sp_hi,
                    "amdahl_target": 1.0 / (F_target + (1.0 - F_target) / n_eff),
                    "amdahl_measured": 1.0 / (F_meas + (1.0 - F_meas) / n_eff),
                    "karp_flatt": kf_m, "kf_lo": kf_lo, "kf_hi": kf_hi,
                    "median_cpu_s": cpu_m,
                    "median_worker_cpu_ms_getrusage": (cpu_m * 1000.0) if cpu_m is not None else None,
                    "median_context_switches": sw_m,
                })

    with (RES / "summary.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(summary[0].keys()))
        w.writeheader()
        w.writerows(summary)

    table_lines = []
    for F_str in ("0.5", "0.1"):
        table_lines.append(f"### Task 4 Table at N = H ({H}), F = {F_str} (T_serial = {serial_times[F_str]:.4f} s)")
        table_lines.append("| Lock | Median Time (s) | Speedup S(H) | Karp-Flatt e(H) | Context Switches | Task-Clock / Worker CPU (ms, getrusage) | Status |")
        table_lines.append("|---|---:|---:|---:|---:|---:|---|")
        for lk in LOCK_ORDER:
            r = next(row for row in summary if row["F"] == F_str and row["lock"] == lk and row["N"] == H)
            ts = f"{r['median_time_s']:.4f}" if r["median_time_s"] is not None else "TIMEOUT"
            sv = f"{r['speedup']:.3f}" if r["speedup"] is not None else "NA"
            ev = f"{r['karp_flatt']:.4f}" if r["karp_flatt"] is not None else "NA"
            sw = f"{r['median_context_switches']:.1f}" if r["median_context_switches"] is not None else "NA"
            tc = f"{r['median_worker_cpu_ms_getrusage']:.1f}" if r["median_worker_cpu_ms_getrusage"] is not None else "NA"
            st = f"{r['passed']}/{r['runs']} PASS" if r["timeouts"] == 0 else f"{r['timeouts']} TIMEOUT"
            table_lines.append(f"| {lk} | {ts} | {sv} | {ev} | {sw} | {tc} | {st} |")
        table_lines.append("")
    (RES / "table_N_H.txt").write_text("\n".join(table_lines))

    x_pos = np.arange(len(THREADS))
    x_labels = [f"{n}\n(H)" if n == H else (f"{n}\n(2H)" if n == H2 else str(n)) for n in THREADS]

    for F_str, stem, ymax in [("0.5", "task4_speedup_F0p5", 2.38), ("0.1", "task4_speedup_F0p1", 6.1)]:
        F_target = float(F_str)
        F_meas = f_meas_map[F_str]
        fig, ax = plt.subplots(figsize=(4.8, 3.25), constrained_layout=True)
        amd_t = [1.0 / (F_target + (1.0 - F_target) / min(n, H)) for n in THREADS]
        amd_m = [1.0 / (F_meas + (1.0 - F_meas) / min(n, H)) for n in THREADS]
        ax.plot(x_pos, amd_t, "k--", lw=1.4, label=f"Amdahl bound (F={F_target:.2f}, cap H)")
        ax.plot(x_pos, amd_m, color="#555555", ls=":", lw=1.3, label=f"Amdahl bound (F_meas={F_meas:.3f}, cap H)")
        for lk in LOCK_ORDER:
            st = LOCK_STYLE[lk]
            xs, ys, ylo, yhi = [], [], [], []
            for idx, n in enumerate(THREADS):
                row = next((r for r in summary if r["F"] == F_str and r["lock"] == lk and r["N"] == n), None)
                if row and row["speedup"] is not None:
                    xs.append(idx); ys.append(row["speedup"])
                    ylo.append(row["sp_lo"]); yhi.append(row["sp_hi"])
            if xs:
                ax.errorbar(xs, ys, yerr=[ylo, yhi], color=st["color"], marker=st["marker"],
                            ls=st["ls"], capsize=2.0, elinewidth=0.75, label=st["label"])
        ax.axvline(THREADS.index(H), color="#777777", ls=":", lw=0.9)
        ax.axhline(1.0, color="#999999", ls="-.", lw=0.8)
        ax.set_xticks(x_pos)
        ax.set_xticklabels(x_labels)
        ax.set_xlabel("Number of Threads ($N$)")
        ax.set_ylabel("Speedup $S(N) = T_{\\mathrm{serial}} / T_{\\mathrm{lock}}(N)$")
        ax.set_title(f"Task 4: Strong-Scaling Speedup ($F={F_str}$, $C=64$)")
        ax.set_ylim(0, max(ymax, max(amd_t) * 1.3))
        ax.grid(True)
        ax.legend(loc="upper left", frameon=True, ncol=2)
        for ext in ("png", "svg", "pdf"):
            fig.savefig(PLOTS / f"{stem}.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
        plt.close(fig)

    kf_threads = [n for n in THREADS if 2 <= n <= H]
    kf_x = np.arange(len(kf_threads))
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.16, 2.85), constrained_layout=True)
    for ax, F_str, title in [(ax1, "0.5", "(a) Karp-Flatt $e(N)$ at $F=0.5$"), (ax2, "0.1", "(b) Karp-Flatt $e(N)$ at $F=0.1$")]:
        F_meas = f_meas_map[F_str]
        ax.axhline(float(F_str), color="black", ls="--", lw=1.1, label=f"Target F={F_str}")
        ax.axhline(F_meas, color="#555555", ls=":", lw=1.1, label=f"Meas. F={F_meas:.3f}")
        y_max_kf = float(F_str) * 2.0
        for lk in LOCK_ORDER:
            st = LOCK_STYLE[lk]
            xs, ys, ylo, yhi = [], [], [], []
            for idx, n in enumerate(kf_threads):
                row = next((r for r in summary if r["F"] == F_str and r["lock"] == lk and r["N"] == n), None)
                if row and row["karp_flatt"] is not None:
                    xs.append(idx); ys.append(row["karp_flatt"])
                    ylo.append(row["kf_lo"]); yhi.append(row["kf_hi"])
                    y_max_kf = max(y_max_kf, row["karp_flatt"] + row["kf_hi"])
            if xs:
                ax.errorbar(xs, ys, yerr=[ylo, yhi], color=st["color"], marker=st["marker"],
                            ls=st["ls"], capsize=2.0, elinewidth=0.75, label=st["label"])
        ax.set_xticks(kf_x)
        ax.set_xticklabels([f"{n}" + (" (H)" if n == H else "") for n in kf_threads])
        ax.set_xlabel("Number of Threads ($N$, $2 \\leq N \\leq H$)")
        ax.set_ylabel("Karp-Flatt Overhead $e(N)$")
        ax.set_title(title)
        ax.set_ylim(0, max(0.5, y_max_kf * 1.32))
        ax.grid(True)
        ax.legend(loc="upper left", ncol=2, frameon=True, columnspacing=0.7)
    for ext in ("png", "svg", "pdf"):
        fig.savefig(PLOTS / f"task4_karp_flatt.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
    plt.close(fig)

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.16, 2.75), constrained_layout=True)
    x = np.arange(len(LOCK_ORDER))
    w_bar = 0.36
    cpu_h, cpu_2h, sw_h, sw_2h = [], [], [], []
    for lk in LOCK_ORDER:
        rh = next(r for r in summary if r["F"] == "0.1" and r["lock"] == lk and r["N"] == H)
        r2 = next(r for r in summary if r["F"] == "0.1" and r["lock"] == lk and r["N"] == H2)
        cpu_h.append(rh["median_cpu_s"] or 0.0); cpu_2h.append(r2["median_cpu_s"] or 0.0)
        sw_h.append(rh["median_context_switches"] or 0.0); sw_2h.append(r2["median_context_switches"] or 0.0)

    ax1.bar(x - w_bar / 2, cpu_h, width=w_bar, color="#0072B2", label=f"N={H} (H)")
    ax1.bar(x + w_bar / 2, cpu_2h, width=w_bar, color="#D55E00", label=f"N={H2} (2H)")
    for i, val in enumerate(cpu_2h):
        if val == 0.0:
            ax1.text(i + w_bar / 2, 0.04, "TIMEOUT", transform=ax1.get_xaxis_transform(),
                     rotation=90, ha="center", va="bottom", fontsize=6.5, color="#D55E00", fontweight="bold")
    ax1.set_xticks(x)
    ax1.set_xticklabels(["TAS", "TTAS", "Backoff", "Ticket", "Mutex"], rotation=20, ha="right")
    ax1.set_ylabel("Total Worker CPU Time (s)")
    ax1.set_title("(a) CPU Time (Task-Clock Fallback, F=0.1)")
    ax1.grid(True, axis="y")
    ax1.legend(loc="upper left", frameon=True)

    pos_hx = [x[i] - w_bar / 2 for i, v in enumerate(sw_h) if v > 0]
    pos_hv = [v for v in sw_h if v > 0]
    pos_2hx = [x[i] + w_bar / 2 for i, v in enumerate(sw_2h) if v > 0]
    pos_2hv = [v for v in sw_2h if v > 0]
    if pos_hv:
        ax2.bar(pos_hx, pos_hv, width=w_bar, color="#0072B2", label=f"N={H} (H)")
    if pos_2hv:
        ax2.bar(pos_2hx, pos_2hv, width=w_bar, color="#D55E00", label=f"N={H2} (2H)")
    for i, val in enumerate(sw_2h):
        if val == 0.0:
            ax2.text(i + w_bar / 2, 0.04, "TIMEOUT", transform=ax2.get_xaxis_transform(),
                     rotation=90, ha="center", va="bottom", fontsize=6.5, color="#D55E00", fontweight="bold")
    if any(v > 0 for v in pos_hv + pos_2hv):
        ax2.set_yscale("log")
    ax2.set_xticks(x)
    ax2.set_xticklabels(["TAS", "TTAS", "Backoff", "Ticket", "Mutex"], rotation=20, ha="right")
    ax2.set_ylabel("Context Switches (log scale)")
    ax2.set_title("(b) Voluntary + Involuntary Switches (F=0.1)")
    ax2.grid(True, axis="y")
    ax2.legend(loc="upper left", frameon=True)
    for ext in ("png", "svg", "pdf"):
        fig.savefig(PLOTS / f"task4_oversubscription_ctxsw.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.05)
    plt.close(fig)
    print("Saved Task 4 plots in", PLOTS)


if __name__ == "__main__":
    main()
