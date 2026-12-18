"""Draws Figure 1 (layer diagram) and crops the emulator screenshots for
Figure 2. Run from the project root: python report/make_figures.py"""
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch
from PIL import Image

OUT = Path("report/figures")
OUT.mkdir(parents=True, exist_ok=True)
SHOTS = Path("report/screenshots")

INK = "#1f2937"
LAYER = {"presentation": "#e0f2f1", "domain": "#fff3e0", "data": "#e3f2fd"}
EDGE = {"presentation": "#00796b", "domain": "#ef6c00", "data": "#1565c0"}


def box(ax, x, y, w, h, text, fc, ec, size=8.5, weight="normal"):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.02,rounding_size=0.08",
                                fc=fc, ec=ec, lw=1.2))
    ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=size,
            color=INK, weight=weight, family="DejaVu Sans")


def arrow(ax, x1, y1, x2, y2, label=None, style="-|>", ls="-", color=INK, dy=0.12):
    ax.add_patch(FancyArrowPatch((x1, y1), (x2, y2), arrowstyle=style, mutation_scale=12,
                                 lw=1.3, color=color, linestyle=ls))
    if label:
        ax.text((x1 + x2) / 2, (y1 + y2) / 2 + dy, label, ha="center", va="bottom",
                fontsize=7.5, color=color, style="italic",
                bbox=dict(fc="white", ec="none", pad=0.6))


def layer_diagram():
    fig, ax = plt.subplots(figsize=(7.2, 2.95), dpi=220)
    ax.set_xlim(0, 12)
    ax.set_ylim(-0.05, 4.7)
    ax.axis("off")

    # Layer panels
    panels = [("presentation", 0.1, "Presentation (Flutter)"),
              ("domain", 4.15, "Domain (pure Dart)"),
              ("data", 8.2, "Data")]
    for key, x, title in panels:
        ax.add_patch(FancyBboxPatch((x, 0.35), 3.7, 4.25, boxstyle="round,pad=0.02,rounding_size=0.15",
                                    fc=LAYER[key], ec=EDGE[key], lw=1.6))
        ax.text(x + 1.85, 4.32, title, ha="center", va="center", fontsize=10,
                weight="bold", color=EDGE[key])

    # Presentation
    box(ax, 0.45, 3.05, 3.0, 0.8, "ExpensesScreen\n(stateless, state hoisted)", "white", EDGE["presentation"])
    box(ax, 0.45, 1.45, 3.0, 0.8, "ExpensesViewModel\n(immutable UiState)", "white", EDGE["presentation"])
    arrow(ax, 1.25, 3.05, 1.25, 2.25, None)
    ax.text(0.55, 2.6, "events", fontsize=7.5, color=INK, style="italic")
    arrow(ax, 2.65, 2.25, 2.65, 3.05, None)
    ax.text(2.78, 2.6, "state", fontsize=7.5, color=INK, style="italic")
    box(ax, 0.45, 0.6, 3.0, 0.55, "AddExpenseViewModel + sheet", "white", EDGE["presentation"], size=8)

    # Domain
    box(ax, 4.5, 3.05, 3.0, 0.8, "Use cases\n(AddExpense, WatchExpenses, …)", "white", EDGE["domain"], size=8)
    box(ax, 4.5, 1.85, 3.0, 0.75, "Expense · MonthlySummary\n(entities, money in cents)", "white", EDGE["domain"])
    box(ax, 4.5, 0.6, 3.0, 0.85, "«interface»\nExpenseRepository", "white", EDGE["domain"], weight="bold")
    arrow(ax, 6.0, 3.05, 6.0, 2.6)
    arrow(ax, 6.0, 1.85, 6.0, 1.45)

    # Data
    box(ax, 8.55, 3.05, 3.0, 0.8, "OfflineFirstExpense-\nRepository", "white", EDGE["data"], weight="bold")
    box(ax, 8.55, 1.75, 1.4, 0.85, "SQLite\n(local, source\nof truth)", "white", EDGE["data"], size=7.5)
    box(ax, 10.15, 1.75, 1.4, 0.85, "Remote API\n(simulated)", "white", EDGE["data"], size=7.5)
    box(ax, 8.55, 0.6, 3.0, 0.75, "ExpenseRecord\n(+ syncState, updatedAt)", "white", EDGE["data"], size=8)
    arrow(ax, 9.25, 3.05, 9.25, 2.6)
    arrow(ax, 10.85, 3.05, 10.85, 2.6)

    # Dependencies pointing inward to the domain
    arrow(ax, 3.45, 1.85, 4.5, 3.35, "uses", color=EDGE["presentation"], dy=-0.1)
    arrow(ax, 8.55, 3.3, 7.5, 1.05, "implements", style="-|>", ls="--", color=EDGE["data"], dy=-0.1)

    ax.text(6.0, 0.08, "main.dart (composition root, Provider) creates and wires every object",
            ha="center", va="center", fontsize=8, color=INK, style="italic")
    fig.tight_layout(pad=0.2)
    fig.savefig(OUT / "figure1_layers.png", dpi=220)
    plt.close(fig)


def crop(name, top, height, out):
    img = Image.open(SHOTS / name).convert("RGB")
    w, h = img.size
    m = 6  # the emulator draws a thin focus border around the screen
    img = img.crop((m, max(top, m), w - m, min(top + height, h - m)))
    img.save(OUT / out)


if __name__ == "__main__":
    layer_diagram()
    crop("01_list.png", 0, 1230, "fig2a_list.png")
    crop("02_validation_error_amount.png", 360, 1230, "fig2b_validation.png")
    crop("03_offline_banner_snackbar.png", 0, 1230, "fig2c_offline.png")
    print("figures written to", OUT)
