#!/usr/bin/env python3
"""Turn results/results.csv into results/table.md and results/plot.png.

    .venv/bin/python scripts/table.py [results/results.csv]

Needs matplotlib: .venv/bin/pip install matplotlib (or the package's `figures` extra).

Several rounds of the same (N, variant) are reduced to their median. The compile cost is the
build plus the first solve; for casadi only rows with an empty kernel cache (cache = cold) count,
since that is the cost of the first run. A run that hit the time cap has no breakdown: its compile
cost is shown as a lower bound ">1800 s" and it has no steady-state numbers.
"""

import csv
import statistics
import sys
from collections import defaultdict
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SOURCE = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "results/results.csv"
OUT = SOURCE.parent

# categorical slots 1-4 of the reference palette, plus a marker each as a second encoding
VARIANTS = [
    ("casadi", "CasADi (C kernels)", "#257de0", "o"),
    ("julia_kernel", "Julia kernel (ForwardDiff + KLU)", "#f47230", "s"),
    ("mtk_rodas5p", "MTK, Rodas5P", "#00b894", "^"),
    ("mtk_fbdf", "MTK, FBDF", "#f2a600", "D"),
]
SHORT = {"casadi": "CasADi", "julia_kernel": "Julia kernel", "mtk_rodas5p": "MTK Rodas5P",
         "mtk_fbdf": "MTK FBDF"}
# vertical nudge of the direct label [points], so labels of nearby lines do not collide
NUDGE = {"casadi": 0, "julia_kernel": 0, "mtk_rodas5p": 6, "mtk_fbdf": -6}
TEXT, MUTED, GRID = "#191919", "#666666", "#e6e6e6"


def load():
    rows = []
    with SOURCE.open() as handle:
        for row in csv.DictReader(handle):
            for key in ("n", "round", "steps", "rejected"):
                row[key] = int(row[key]) if row[key] else None
            for key in ("us_per_step", "flight_s", "build_s", "first_s", "wall_s", "load1"):
                row[key] = float(row[key]) if row[key] else None
            rows.append(row)
    return rows


def collect(rows):
    """{(variant, n): {metric: [values over rounds]}} and the timeout cap per (variant, n)."""
    data, timeouts = defaultdict(lambda: defaultdict(list)), {}
    for row in rows:
        key = (row["variant"], row["n"])
        if row["status"] == "timeout":
            timeouts[key] = row["wall_s"]
        if row["status"] != "ok":
            continue
        for metric in ("steps", "us_per_step", "flight_s", "build_s", "first_s"):
            data[key][metric].append(row[metric])
        if row["cache"] != "warm":
            data[key]["compile_s"].append(row["build_s"] + row["first_s"])
    return data, timeouts


def median(data, variant, n, metric):
    values = data.get((variant, n), {}).get(metric)
    return statistics.median(values) if values else None


def fmt(value, digits=3):
    return "–" if value is None else f"{value:.{digits}g}"


def table(data, timeouts, ns, title, metric, digits=3, bound=False):
    lines = [f"### {title}", "", "| N | states | " + " | ".join(v[1] for v in VARIANTS) + " |",
             "|---:|---:|" + "---:|" * len(VARIANTS)]
    for n in ns:
        cells = []
        for variant, *_ in VARIANTS:
            value = median(data, variant, n, metric)
            if value is None and bound and (variant, n) in timeouts:
                cells.append(f">{timeouts[(variant, n)]:.0f} (timeout)")
            elif value is None and (variant, n) in timeouts:
                cells.append("timeout")
            else:
                cells.append(fmt(value, digits))
        lines.append(f"| {n} | {6 * n:,} | " + " | ".join(cells) + " |")
    return "\n".join(lines) + "\n"


def write_table(rows, data, timeouts, ns):
    rounds = sorted({row["round"] for row in rows})
    loads = [row["load1"] for row in rows if row["load1"] is not None]
    text = [
        "# Results", "",
        f"{len(rounds)} round(s); medians over rounds. Machine load average at the start of a run: "
        f"{min(loads):.1f}–{max(loads):.1f}. One core and one thread per run, tolerance 1e-6.", "",
        "N is the number of point masses in the chain (6N states). A timeout is a run that took "
        "longer than the cap in total, so it has no steady-state numbers.", "",
        table(data, timeouts, ns, "Time per step [µs] (steady state, minimum of 20 repeats)",
              "us_per_step", 4),
        table(data, timeouts, ns, "Steps in the 5 s flight", "steps", 5),
        table(data, timeouts, ns,
              "Flight time [s] (steps × time per step; the integration cost of one 5 s flight)",
              "flight_s", 3),
        table(data, timeouts, ns,
              "Compile cost [s] (build + first solve; casadi with an empty kernel cache)",
              "compile_s", 3, bound=True),
        table(data, timeouts, ns, "– of which build [s]", "build_s", 3),
        table(data, timeouts, ns, "– of which first solve [s]", "first_s", 3),
    ]
    (OUT / "table.md").write_text("\n".join(text))


def style(axis, title, ylabel):
    axis.set_xscale("log")
    axis.set_yscale("log")
    axis.set_title(title, loc="left", fontsize=11, color=TEXT)
    axis.set_xlabel("masses N", color=MUTED)
    axis.set_ylabel(ylabel, color=MUTED)
    axis.grid(True, which="major", color=GRID, linewidth=0.8)
    axis.set_axisbelow(True)
    axis.tick_params(colors=MUTED)
    for side in ("top", "right"):
        axis.spines[side].set_visible(False)
    for side in ("left", "bottom"):
        axis.spines[side].set_color(GRID)


def plot(data, timeouts, ns):
    figure, axes = plt.subplots(1, 3, figsize=(15, 4.6), facecolor="white")
    panels = [("us_per_step", "Time per step", "µs per step"),
              ("flight_s", "Flight time (steps × time per step)", "seconds per 5 s flight"),
              ("compile_s", "Compile cost (build + first solve)", "seconds")]
    for axis, (metric, title, ylabel) in zip(axes, panels):
        style(axis, title, ylabel)
        for variant, label, color, marker in VARIANTS:
            points = [(n, median(data, variant, n, metric)) for n in ns]
            points = [(n, v) for n, v in points if v is not None]
            if points:
                x, y = zip(*points)
                axis.plot(x, y, color=color, marker=marker, markersize=7, linewidth=2,
                          markeredgecolor="white", markeredgewidth=1.5, label=label)
                if len(ns) > 1:  # direct label at the line's end
                    axis.annotate(SHORT[variant], (x[-1], y[-1]),
                                  xytext=(8, NUDGE[variant]), textcoords="offset points",
                                  fontsize=8, color=TEXT, va="center")
        if metric == "compile_s":  # runs that hit the cap: only a lower bound, no breakdown
            at = defaultdict(list)
            for (name, n), cap in timeouts.items():
                at[(n, cap)].append(name)
            for (n, cap), names in at.items():
                for i, name in enumerate(names):
                    _, _, color, marker = next(v for v in VARIANTS if v[0] == name)
                    axis.plot([n * 1.12 ** (i - (len(names) - 1) / 2)], [cap], marker="^",
                              markersize=11, color=color, markeredgecolor=TEXT,
                              markeredgewidth=1.2, linestyle="none")
                axis.annotate("timeout: " + " and ".join(SHORT[v] for v in names)
                              + f",\n> {cap:.0f} s in total", (n, cap), xytext=(0, 14),
                              textcoords="offset points", fontsize=8, color=TEXT, ha="center")
        axis.margins(x=0.22, y=0.15)
    axes[0].legend(frameon=False, fontsize=8, loc="upper left", labelcolor=TEXT)
    figure.suptitle("Chain of N point masses, 5 s flight at tolerance 1e-6, one core",
                    x=0.01, ha="left", fontsize=12, color=TEXT)
    figure.tight_layout(rect=(0, 0, 1, 0.95))
    figure.savefig(OUT / "plot.png", dpi=150)


def main():
    rows = load()
    data, timeouts = collect(rows)
    ns = sorted({row["n"] for row in rows})
    write_table(rows, data, timeouts, ns)
    plot(data, timeouts, ns)
    print(f"wrote {OUT / 'table.md'} and {OUT / 'plot.png'}")


main()
