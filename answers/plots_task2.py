import csv
from pathlib import Path
from statistics import median

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt


# ==========================================
# 1. Input and output folders
# ==========================================

ROOT = Path(__file__).resolve().parent

RESULTS = ROOT / "results" / "task2"

PLOTS = RESULTS / "plots"

PLOTS.mkdir(parents=True, exist_ok=True)


# ==========================================
# 2. Read experimental results
# ==========================================

with open(RESULTS / "runs.csv") as file:

    runs = list(csv.DictReader(file))


with open(RESULTS / "details.csv") as file:

    details = list(csv.DictReader(file))


variants = ["plain", "volatile", "atomic"]

fractions = ["0.5", "0.1"]

groups = []

labels = []

for variant in variants:

    for F in fractions:

        group = []

        for row in runs:

            if (
                row["lock"] == "peterson_" + variant
                and float(row["F"]) == float(F)
            ):
                group.append(row)

        if not group:
            raise ValueError(
                f"Missing results: {variant}, F={F}"
            )

        groups.append(group)

        labels.append(
            variant.capitalize() + "\nF = " + F
        )


# ==========================================
# 3. General plot settings
# ==========================================

plt.rcParams["font.size"] = 11

plt.rcParams["axes.titlesize"] = 15

plt.rcParams["axes.labelsize"] = 12

plt.rcParams["figure.figsize"] = (10, 6)


def save_plot(filename):

    plt.tight_layout()

    plt.savefig(
        PLOTS / filename,
        dpi=300,
        bbox_inches="tight"
    )

    plt.close()

    print("Saved:", PLOTS / filename)


# ==========================================
# PLOT 1: Correctness of each variant
# ==========================================

passed = []

wrong = []

timeouts = []

other_errors = []


for group in groups:

    p = 0
    w = 0
    t = 0
    e = 0

    for row in group:

        if row["time_s"] == "timeout":

            t += 1

        elif row["time_s"] == "error":

            e += 1

        elif row["ok"] == "1":

            p += 1

        else:

            w += 1

    passed.append(p)

    wrong.append(w)

    timeouts.append(t)

    other_errors.append(e)


x = list(range(len(labels)))

plt.figure()

plt.bar(
    x,
    passed,
    color="seagreen",
    label="Correct"
)

plt.bar(
    x,
    wrong,
    bottom=passed,
    color="firebrick",
    label="Wrong result"
)

bottom = []

for i in x:

    bottom.append(passed[i] + wrong[i])


plt.bar(
    x,
    timeouts,
    bottom=bottom,
    color="darkorange",
    label="Timeout"
)


bottom = []

for i in x:

    bottom.append(
        passed[i] + wrong[i] + timeouts[i]
    )


plt.bar(
    x,
    other_errors,
    bottom=bottom,
    color="gray",
    label="Other error"
)


for i in x:

    total = len(groups[i])

    plt.text(
        i,
        total + 0.2,
        f"{passed[i]}/{total} PASS",
        ha="center"
    )


plt.xticks(x, labels)

plt.ylabel("Number of experiments")

plt.title("Task 2 - Peterson Lock Correctness")

plt.ylim(0, max(map(len, groups)) + 2)

plt.legend(loc="upper center")

plt.grid(axis="y", alpha=0.25)

save_plot("01_correctness.png")


# ==========================================
# PLOT 2: Median execution time
# ==========================================

plt.figure()

for i in x:

    times = []

    for row in groups[i]:

        if row["time_s"] not in ["timeout", "error"]:

            times.append(float(row["time_s"]))


    if not times:

        plt.text(
            i,
            1,
            "TIMEOUT",
            ha="center",
            rotation=90,
            color="darkorange"
        )

    else:

        med = median(times)

        if passed[i] == len(groups[i]):

            color = "seagreen"

            status = "Correct"

        else:

            color = "firebrick"

            status = "Incorrect"


        plt.bar(i, med, color=color)

        plt.text(
            i,
            med + 0.25,
            f"{med:.3f} s\n{status}",
            ha="center"
        )


plt.xticks(x, labels)

plt.ylabel("Median execution time (seconds)")

plt.title("Task 2 - Median Time of Completed Runs")

plt.ylim(bottom=0)

plt.grid(axis="y", alpha=0.25)

save_plot("02_execution_time.png")


# ==========================================
# PLOT 3: Shared counter error
# ==========================================

plt.figure()

for W in [1, 10]:

    if W == 1:

        F = "0.5"

        marker = "o"

    else:

        F = "0.1"

        marker = "s"


    for variant in ["volatile", "atomic"]:

        run_numbers = []

        errors = []

        for row in details:

            if (
                row["lock"] == "peterson_" + variant
                and int(row["W"]) == W
            ):

                expected = int(row["expected_total"])

                actual = int(row["actual_total"])

                error = (
                    abs(expected - actual)
                    / expected
                ) * 100

                run_numbers.append(int(row["run"]))

                errors.append(error)


        if variant == "volatile":

            color = "firebrick"

        else:

            color = "seagreen"


        plt.plot(
            run_numbers,
            errors,
            marker=marker,
            color=color,
            linestyle="-" if W == 1 else "--",
            label=f"{variant.capitalize()}, F={F}"
        )


plt.xlabel("Repetition")

plt.ylabel("Shared counter error (%)")

plt.title("Task 2 - Shared Counter Error")

plt.xticks(range(1, 11))

plt.ylim(-3, 60)

plt.legend()

plt.grid(alpha=0.3)

save_plot("03_counter_error.png")


# ==========================================
# PLOT 4: Lost histogram updates
# ==========================================

plt.figure()

for W in [1, 10]:

    if W == 1:

        F = "0.5"

        marker = "o"

    else:

        F = "0.1"

        marker = "s"


    for variant in ["volatile", "atomic"]:

        run_numbers = []

        lost_updates = []

        for row in details:

            if (
                row["lock"] == "peterson_" + variant
                and int(row["W"]) == W
            ):

                expected = int(row["expected_hist"])

                actual = int(row["actual_hist"])

                lost = expected - actual

                run_numbers.append(int(row["run"]))

                lost_updates.append(lost)


        if variant == "volatile":

            color = "firebrick"

        else:

            color = "seagreen"


        plt.plot(
            run_numbers,
            lost_updates,
            marker=marker,
            color=color,
            linestyle="-" if W == 1 else "--",
            label=f"{variant.capitalize()}, F={F}"
        )


plt.xlabel("Repetition")

plt.ylabel("Missing histogram updates")

plt.title("Task 2 - Histogram Errors")

plt.xticks(range(1, 11))

plt.legend()

plt.grid(alpha=0.3)

plt.ticklabel_format(
    style="plain",
    axis="y"
)

save_plot("04_histogram_error.png")


# ==========================================
# PLOT 5: Atomic Peterson speedup
# ==========================================

# Actual serial median times from Task 1a

serial_times = {
    "0.5": 3.458347,
    "0.1": 18.294570
}


speedups = []

amdahl_limits = []


for F in fractions:

    times = []

    for row in runs:

        if (
            row["lock"] == "peterson_atomic"
            and float(row["F"]) == float(F)
            and row["ok"] == "1"
        ):

            times.append(float(row["time_s"]))


    if not times:

        raise ValueError(
            f"No correct atomic results for F={F}"
        )


    parallel_time = median(times)

    serial_time = serial_times[F]

    speedup = serial_time / parallel_time

    speedups.append(speedup)


    # Amdahl's Law for two threads
    # Using target serial fraction

    N = 2

    fraction = float(F)

    amdahl = 1 / (
        fraction + (1 - fraction) / N
    )

    amdahl_limits.append(amdahl)


x_speed = [0, 1]

width = 0.32

plt.figure()


plt.bar(
    [i - width / 2 for i in x_speed],
    speedups,
    width=width,
    color="seagreen",
    label="Measured speedup"
)


plt.bar(
    [i + width / 2 for i in x_speed],
    amdahl_limits,
    width=width,
    color="steelblue",
    label="Amdahl (target F)"
)


for i in x_speed:

    plt.text(
        i - width / 2,
        speedups[i] + 0.04,
        f"{speedups[i]:.3f}",
        ha="center"
    )

    plt.text(
        i + width / 2,
        amdahl_limits[i] + 0.04,
        f"{amdahl_limits[i]:.3f}",
        ha="center"
    )


plt.axhline(
    y=1,
    color="black",
    linestyle="--",
    label="Serial baseline"
)


plt.xticks(
    x_speed,
    ["F = 0.5", "F = 0.1"]
)

plt.ylabel("Speedup")

plt.title("Task 2 - Atomic Peterson vs Amdahl's Law")

plt.ylim(0, 2.3)

plt.legend()

plt.grid(axis="y", alpha=0.25)

save_plot("05_atomic_speedup.png")


# ==========================================
# 4. Final summary
# ==========================================

print()

print("=" * 50)

print("TASK 2 PLOTS CREATED SUCCESSFULLY")

print("=" * 50)

print("Number of experimental runs:", len(runs))

print("Number of completed runs:", len(details))

print("Number of correct runs:", sum(passed))

print("Number of wrong runs:", sum(wrong))

print("Number of timeouts:", sum(timeouts))

print("Number of other errors:", sum(other_errors))

print()

print("Atomic speedup:")

for i in range(len(fractions)):

    print(
        "F =", fractions[i],
        "| Speedup =", round(speedups[i], 6),
        "| Amdahl =", round(amdahl_limits[i], 6)
    )

print()

print("Plots saved in:", PLOTS)