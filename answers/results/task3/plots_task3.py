import csv
import sys
import math

from pathlib import Path
from statistics import median


# ======================================
# 1. Input and output paths
# ======================================

ROOT = Path(__file__).resolve().parent

if len(sys.argv) > 1:

    RESULTS = Path(sys.argv[1]).resolve()

else:

    RESULTS = ROOT / "results" / "task3"


PLOTS = RESULTS / "plots"

PLOTS.mkdir(parents=True, exist_ok=True)


# ======================================
# 2. Read experiment settings
# ======================================

settings = {}

with open(RESULTS / "settings.txt") as file:

    for line in file:

        key, value = line.strip().split("=", 1)

        settings[key] = value


ITERS = int(settings["ITERS"])

H = int(settings["H"])

MODE = settings["MODE"]

REPS = int(settings["REPS"])


# ======================================
# 3. Read raw experimental results
# ======================================

with open(RESULTS / "runs.csv") as file:

    runs = list(csv.DictReader(file))


groups = {}

for row in runs:

    key = (
        row["experiment"],
        row["lock"],
        row["N"],
        row["pause"]
    )

    if key not in groups:

        groups[key] = []

    groups[key].append(row)


# ======================================
# 4. Calculate median of valid results
# ======================================

def get_median(rows, column):

    values = []

    for row in rows:

        if row["ok"] == "1":

            value = row.get(column, "")

            if value not in ["", "NA", "timeout", "error"]:

                values.append(float(value))

    if values:

        return median(values)

    return None


# ======================================
# 5. Calculate serial reference
# ======================================

serial_rows = []

for row in runs:

    if row["experiment"] == "serial":

        serial_rows.append(row)


serial_time = get_median(
    serial_rows,
    "time_s"
)


print()
print("===== SERIAL REFERENCE =====")
print("Median serial time:", serial_time)


if (
    MODE == "main"
    and serial_time is not None
    and serial_time < 2
):

    print("WARNING: Serial time is below 2 seconds.")


# ======================================
# 6. Summarize all experiments
# ======================================

summary = []

for key, rows in groups.items():

    experiment, lock, N, pause = key

    N = int(N)

    passed = 0
    wrong = 0
    timeouts = 0
    errors = 0

    for row in rows:

        if row["time_s"] == "timeout":

            timeouts += 1

        elif row["time_s"] == "error":

            errors += 1

        elif row["ok"] == "1":

            passed += 1

        else:

            wrong += 1


    time_s = get_median(rows, "time_s")

    cpu_time = get_median(rows, "cpu_time_s")

    switches = get_median(
        rows,
        "context_switches"
    )

    operations = get_median(
        rows,
        "ops_total"
    )

    jain = get_median(rows, "jain")

    ratio = get_median(rows, "max_min")


    lock_cost_ns = None

    speedup = None

    karp_flatt = None

    task_clock_ms = None


    if cpu_time is not None:

        task_clock_ms = cpu_time * 1000


    # Task 3a: average lock/unlock overhead

    if (
        experiment == "uncontended"
        and serial_time is not None
        and time_s is not None
    ):

        lock_cost_ns = (
            (time_s - serial_time)
            / ITERS
        ) * 1e9


    # Speedup for fixed-work experiments

    if (
        experiment in [
            "uncontended",
            "pause_comparison",
            "test_fixed"
        ]
        and serial_time is not None
        and time_s is not None
        and time_s > 0
    ):

        speedup = serial_time / time_s


        # Karp-Flatt only for 2 <= N <= H

        if 2 <= N <= H:

            karp_flatt = (
                (1 / speedup) - (1 / N)
            ) / (
                1 - (1 / N)
            )


    all_correct = (
        passed == len(rows)
        and len(rows) == REPS
    )


    summary.append({

        "experiment": experiment,

        "lock": lock,

        "N": N,

        "pause": pause,

        "runs": len(rows),

        "passed": passed,

        "wrong": wrong,

        "timeouts": timeouts,

        "errors": errors,

        "all_correct": all_correct,

        "median_time_s": time_s,

        "median_cpu_time_s": cpu_time,

        "median_task_clock_ms": task_clock_ms,

        "median_context_switches": switches,

        "median_operations": operations,

        "median_jain": jain,

        "median_max_min": ratio,

        "lock_cost_ns": lock_cost_ns,

        "speedup": speedup,

        "karp_flatt": karp_flatt

    })


# ======================================
# 7. Save summary CSV
# ======================================

fields = [
    "experiment",
    "lock",
    "N",
    "pause",
    "runs",
    "passed",
    "wrong",
    "timeouts",
    "errors",
    "all_correct",
    "median_time_s",
    "median_cpu_time_s",
    "median_task_clock_ms",
    "median_context_switches",
    "median_operations",
    "median_jain",
    "median_max_min",
    "lock_cost_ns",
    "speedup",
    "karp_flatt"
]


with open(
    RESULTS / "summary.csv",
    "w",
    newline=""
) as file:

    writer = csv.DictWriter(
        file,
        fieldnames=fields
    )

    writer.writeheader()

    writer.writerows(summary)


# ======================================
# 8. Print summaries
# ======================================

for row in summary:

    print()
    print("=" * 45)

    print("Experiment:", row["experiment"])
    print("Lock:", row["lock"])
    print("N:", row["N"])
    print("Pause:", row["pause"])

    print("Runs:", row["runs"])
    print("Passed:", row["passed"])
    print("Wrong results:", row["wrong"])
    print("Timeouts:", row["timeouts"])
    print("Other errors:", row["errors"])

    print("Median time:", row["median_time_s"])

    print(
        "Median CPU time:",
        row["median_cpu_time_s"]
    )

    print(
        "Median context switches:",
        row["median_context_switches"]
    )

    print(
        "Median total operations:",
        row["median_operations"]
    )

    print(
        "Jain index:",
        row["median_jain"]
    )

    print(
        "Max/min ratio:",
        row["median_max_min"]
    )

    print(
        "Lock overhead (ns):",
        row["lock_cost_ns"]
    )

    print("Speedup:", row["speedup"])

    print("Karp-Flatt:", row["karp_flatt"])


# ======================================
# 9. Overall validation
# ======================================

print()
print("===== VALIDATION =====")

print("Total experiments:", len(runs))

print(
    "Correct experiments:",
    sum(int(row["ok"]) for row in runs)
)

if MODE == "test":

    if (
        len(runs) == 12
        and all(row["ok"] == "1" for row in runs)
    ):

        print("SMALL TEST: PASS")

    else:

        print("SMALL TEST: REVIEW REQUIRED")


# ======================================
# 10. Import matplotlib
# ======================================

try:

    import matplotlib

    matplotlib.use("Agg")

    import matplotlib.pyplot as plt

except ImportError:

    print("Matplotlib is unavailable.")
    print("Summary CSV was created successfully.")

    sys.exit(0)


plt.rcParams["font.size"] = 11

plt.rcParams["axes.titlesize"] = 15

plt.rcParams["axes.labelsize"] = 12


names = {

    "tas": "TAS",

    "ttas": "TTAS",

    "backoff": "TTAS + Backoff",

    "ticket": "Ticket",

    "mutex": "Mutex",

    "serial": "Serial"

}


# ======================================
# 11. Function to create a bar plot
# ======================================

def bar_plot(
    rows,
    column,
    title,
    ylabel,
    filename,
    label_type
):

    if not rows:

        return


    fig, ax = plt.subplots(
        figsize=(12, 6)
    )

    labels = []

    positions = []

    values = []


    for i, row in enumerate(rows):

        name = names.get(
            row["lock"],
            row["lock"]
        )


        if label_type == "lock":

            label = name

        elif label_type == "fairness":

            label = (
                name
                + "\nN="
                + str(row["N"])
            )

        else:

            label = (
                "N="
                + str(row["N"])
                + "\n"
                + row["pause"]
            )


        labels.append(label)

        value = row[column]


        if value is None:

            ax.text(
                i,
                0.05,
                "N/A",
                ha="center",
                transform=ax.get_xaxis_transform()
            )

        elif not math.isfinite(value):

            ax.text(
                i,
                0.05,
                "Infinite",
                ha="center",
                transform=ax.get_xaxis_transform()
            )

        else:

            positions.append(i)

            values.append(value)


    bars = ax.bar(
        positions,
        values
    )


    for bar, value in zip(bars, values):

        ax.annotate(

            f"{value:.4g}",

            (
                bar.get_x() + bar.get_width() / 2,
                value
            ),

            xytext=(0, 5 if value >= 0 else -5),

            textcoords="offset points",

            ha="center",

            va="bottom" if value >= 0 else "top"

        )


    ax.set_xticks(range(len(labels)))

    ax.set_xticklabels(labels)

    ax.set_xlim(-0.6, len(labels) - 0.4)

    ax.set_ylabel(ylabel)

    ax.set_title(title)

    ax.grid(axis="y", alpha=0.25)

    ax.margins(y=0.2)

    ax.axhline(0, linewidth=0.8)


    if column == "median_jain":

        ax.set_ylim(0, 1.15)

        ax.axhline(
            1,
            linestyle="--",
            color="black",
            label="Perfect fairness"
        )

        ax.legend()


    fig.tight_layout()

    fig.savefig(
        PLOTS / filename,
        dpi=300,
        bbox_inches="tight"
    )

    plt.close(fig)

    print("Saved:", PLOTS / filename)


# ======================================
# 12. Select experiment groups
# ======================================

uncontended = [

    row for row in summary

    if row["experiment"] == "uncontended"

]


fairness = [

    row for row in summary

    if row["experiment"] == "fairness"

]


pause_comparison = [

    row for row in summary

    if row["experiment"] == "pause_comparison"

]


# ======================================
# PLOT 1: Uncontended lock cost
# ======================================

bar_plot(

    uncontended,

    "lock_cost_ns",

    "Task 3a - Uncontended Lock Overhead",

    "Estimated lock/unlock overhead (ns)",

    "01_uncontended_cost.png",

    "lock"

)


# ======================================
# PLOT 2: Jain fairness index
# ======================================

bar_plot(

    fairness,

    "median_jain",

    "Task 3b - Jain Fairness Index",

    "Jain's fairness index",

    "02_jain_fairness.png",

    "fairness"

)


# ======================================
# PLOT 3: Max/min ratio
# ======================================

bar_plot(

    fairness,

    "median_max_min",

    "Task 3b - Maximum / Minimum Ratio",

    "Max/min acquisition ratio",

    "03_max_min_ratio.png",

    "fairness"

)


# ======================================
# PLOT 4: Total acquisitions
# ======================================

bar_plot(

    fairness,

    "median_operations",

    "Task 3b - Total Lock Acquisitions",

    "Completed lock acquisitions",

    "04_fairness_operations.png",

    "fairness"

)


# ======================================
# PLOT 5: Pause execution time
# ======================================

bar_plot(

    pause_comparison,

    "median_time_s",

    "TTAS - Effect of PAUSE on Execution Time",

    "Median execution time (seconds)",

    "05_pause_time.png",

    "pause"

)


# ======================================
# PLOT 6: Pause CPU time
# ======================================

bar_plot(

    pause_comparison,

    "median_cpu_time_s",

    "TTAS - Effect of PAUSE on CPU Time",

    "Median accumulated CPU time (seconds)",

    "06_pause_cpu_time.png",

    "pause"

)


# ======================================
# PLOT 7: Pause context switches
# ======================================

bar_plot(

    pause_comparison,

    "median_context_switches",

    "TTAS - Effect of PAUSE on Context Switches",

    "Median number of context switches",

    "07_pause_context_switches.png",

    "pause"

)


print()

print("=" * 50)

print("TASK 3 ANALYSIS FINISHED")

print("=" * 50)

print("Summary:", RESULTS / "summary.csv")

print("Plots:", PLOTS)