"""
05_generate_charts.py
---------------------
Generates high-resolution analytical charts in `docs/images/` from the cleaned,
reconciled dataset (`data/processed/loans_clean.csv`).
"""

from pathlib import Path
import os

PROJECT_ROOT = Path(__file__).resolve().parents[1]
os.environ.setdefault("MPLCONFIGDIR", str(PROJECT_ROOT / ".matplotlib_cache"))

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns

CLEAN_CSV = PROJECT_ROOT / "data" / "processed" / "loans_clean.csv"
IMAGES_DIR = PROJECT_ROOT / "docs" / "images"


def generate_charts() -> None:
    IMAGES_DIR.mkdir(parents=True, exist_ok=True)
    df = pd.read_csv(CLEAN_CSV)

    sns.set_theme(style="whitegrid", context="notebook")
    navy = "#0F2942"
    blue = "#1D5B8C"
    red = "#C81E1E"
    amber = "#D97706"
    green = "#057A55"

    # 1. Default Rate & Loan Volume by Grade
    grade_df = (
        df.groupby("grade", as_index=False)
        .agg(loans=("loan_id", "count"), defaults=("is_default", "sum"))
        .assign(rate=lambda d: d["defaults"] / d["loans"] * 100)
        .sort_values("grade")
    )
    fig, ax1 = plt.subplots(figsize=(9, 5))
    ax1.bar(grade_df["grade"], grade_df["loans"], color="#CBD5E1", label="Total Loans")
    ax1.set_xlabel("Loan Grade (A = Lowest Risk, G = Highest Risk)")
    ax1.set_ylabel("Total Loan Applications", color=navy)
    ax2 = ax1.twinx()
    ax2.plot(grade_df["grade"], grade_df["rate"], color=red, marker="o", linewidth=2.5, label="Default Rate (%)")
    ax2.set_ylabel("Portfolio Default Rate (%)", color=red)
    for x, y in zip(grade_df["grade"], grade_df["rate"]):
        ax2.annotate(f"{y:.2f}%", (x, y), textcoords="offset points", xytext=(0, 8), ha="center", fontsize=9, fontweight="bold", color=red)
    plt.title("Loan Volume & Portfolio Default Rate by Credit Grade", fontsize=13, fontweight="bold", color=navy)
    fig.tight_layout()
    plt.savefig(IMAGES_DIR / "01_default_rate_by_grade.png", dpi=160)
    plt.close(fig)

    # 2. Default Rate by Income Band & Composite Risk Band (2-panel)
    fig, axes = plt.subplots(1, 2, figsize=(13, 5))

    inc_df = (
        df.groupby(["income_band_order", "income_band"], as_index=False)
        .agg(loans=("loan_id", "count"), defaults=("is_default", "sum"))
        .assign(rate=lambda d: d["defaults"] / d["loans"] * 100)
        .sort_values("income_band_order")
    )
    bars1 = axes[0].barh(inc_df["income_band"], inc_df["rate"], color=blue)
    axes[0].invert_yaxis()
    axes[0].set_title("Default Rate by Borrower Income Band", fontweight="bold", color=navy)
    axes[0].set_xlabel("Portfolio Default Rate (%)")
    for b in bars1:
        w = b.get_width()
        axes[0].text(w + 0.3, b.get_y() + b.get_height() / 2, f"{w:.2f}%", va="center", fontsize=9)
    axes[0].set_xlim(0, 23)

    risk_df = (
        df.groupby(["risk_band_order", "risk_band"], as_index=False)
        .agg(loans=("loan_id", "count"), defaults=("is_default", "sum"))
        .assign(rate=lambda d: d["defaults"] / d["loans"] * 100)
        .sort_values("risk_band_order")
    )
    risk_colors = [green, blue, amber, red]
    bars2 = axes[1].bar(risk_df["risk_band"], risk_df["rate"], color=risk_colors)
    axes[1].set_title("Default Rate by Composite Risk Band", fontweight="bold", color=navy)
    axes[1].set_ylabel("Portfolio Default Rate (%)")
    axes[1].tick_params(axis="x", rotation=15)
    for b in bars2:
        h = b.get_height()
        axes[1].text(b.get_x() + b.get_width() / 2, h + 0.6, f"{h:.2f}%", ha="center", fontsize=9, fontweight="bold")
    axes[1].set_ylim(0, 35)

    fig.tight_layout()
    plt.savefig(IMAGES_DIR / "02_income_and_risk_bands.png", dpi=160)
    plt.close(fig)

    # 3. Default Rate by Loan Purpose
    purp_df = (
        df.groupby("purpose_label", as_index=False)
        .agg(loans=("loan_id", "count"), defaults=("is_default", "sum"))
        .assign(rate=lambda d: d["defaults"] / d["loans"] * 100)
        .sort_values("rate", ascending=True)
    )
    fig, ax = plt.subplots(figsize=(10, 6))
    colors = [red if r >= 20 else (amber if r >= 15 else blue) for r in purp_df["rate"]]
    bars = ax.barh(purp_df["purpose_label"], purp_df["rate"], color=colors)
    ax.axvline(df["is_default"].mean() * 100, color=navy, linestyle="--", linewidth=1.2, label=f"Portfolio Avg ({df['is_default'].mean()*100:.2f}%)")
    for b, cnt in zip(bars, purp_df["loans"]):
        w = b.get_width()
        ax.text(w + 0.3, b.get_y() + b.get_height() / 2, f"{w:.2f}% (n={cnt:,})", va="center", fontsize=8.5)
    ax.set_xlim(0, 32)
    ax.set_xlabel("Portfolio Default Rate (%)")
    ax.set_title("Portfolio Default Rate by Loan Purpose", fontsize=13, fontweight="bold", color=navy)
    ax.legend(loc="lower right")
    fig.tight_layout()
    plt.savefig(IMAGES_DIR / "03_default_rate_by_purpose.png", dpi=160)
    plt.close(fig)

    print(f"Generated 3 analytical charts in {IMAGES_DIR}")


if __name__ == "__main__":
    generate_charts()
