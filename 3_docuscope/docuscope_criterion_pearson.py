"""Correlate the qualitative grading criteria with selected DocuScope categories,
separately for each model, with Pearson's r only (no significance tests).

What is correlated
    Each data point is one response, i.e. one model x question. For every
    criterion, the value of a response is its grade for that question: the
    mean over the raters in data/ratings/ (r1.csv ... r6.csv) who rated it,
    blank cells skipped. It is NOT the criterion's overall mean across all
    questions. Every rater counts for every model, RAG included. For every DocuScope
    category, the value is the category's share of that response's tokens
    (output/analysis/docuscope_per_response_values.csv, written by
    docuscope_analysis.py).

    So one cell of the heatmap (model M, criterion C, category D) is Pearson's
    r between the 24 per-question grades of C for model M and the 24
    per-question shares of D in model M's responses. The rows of the heatmap
    list the criteria, but every row is built from per-question grades.
    Correlating within each model keeps differences between the models from
    driving the result.

Where a criterion got the same grade for every question of a model, r is
undefined and the cell is marked n/a.

Writes to output/criterion_pearson/: the table of r values (long and wide
format) and the heatmap as PNG and PDF.

Run after docuscope_analysis.py.
"""
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common.models import LABELS
from common.paths import DATA

RATINGS_DIR = DATA / "ratings"
CATEGORIES_CSV = (Path(__file__).resolve().parent / "output" / "analysis"
                  / "docuscope_per_response_values.csv")
OUTPUT_DIR = Path(__file__).resolve().parent / "output" / "criterion_pearson"

# Model name in the ratings -> model label in the DocuScope values (plot label).
MODELS = {"GPT4": LABELS["gpt_4"], "GPT5": LABELS["gpt_5_2"], "RAG": LABELS["rag"]}

CATEGORIES = ["Description", "Forceful", "Narrative", "Negative"]


def load_responses():
    """Return one row per model x question, a column per criterion and category.

    Criterion columns hold the grade of that single question (per-question
    grade), not the criterion's overall mean.
    """
    ratings = pd.concat(
        [pd.read_csv(path) for path in sorted(RATINGS_DIR.glob("r*.csv"))],
        ignore_index=True,
    )
    ratings["model"] = ratings["Model"].map(MODELS)
    ratings["question"] = ratings["Question"].str.removeprefix("Q").astype(int)
    ratings = ratings.drop(columns=["Model", "Question"]).melt(
        id_vars=["model", "question"], var_name="criterion", value_name="rating",
    ).dropna(subset=["rating"])
    # Mean over the raters of each response; blank cells were dropped above.
    grades = ratings.pivot_table(
        index=["model", "question"], columns="criterion", values="rating", aggfunc="mean",
    )

    categories = pd.read_csv(CATEGORIES_CSV).set_index(["model", "question"])
    responses = grades.join(categories[CATEGORIES], how="inner")
    if len(responses) != len(grades):
        raise ValueError(f"Only {len(responses)} of {len(grades)} graded responses "
                         "have DocuScope values")
    return responses, list(grades.columns)


def correlate(responses, criteria):
    """Return a long table of Pearson's r per model x criterion x category."""
    rows = []
    for model in MODELS.values():
        group = responses.loc[model]
        for criterion in criteria:
            for category in CATEGORIES:
                if group[criterion].nunique() < 2:
                    r = np.nan  # Constant grades: r is undefined
                else:
                    r = np.corrcoef(group[criterion], group[category])[0, 1]
                rows.append({"model": model,
                             "criterion (per-question grade)": criterion,
                             "category (per-response share)": category,
                             "n_questions": len(group),
                             "pearson_r": r})
    return pd.DataFrame(rows)


def plot(table, criteria):
    fig, axes = plt.subplots(1, len(MODELS), figsize=(11, 0.55 * len(criteria) + 2.2),
                             sharey=True)
    cmap = plt.get_cmap("RdBu_r").copy()
    cmap.set_bad("#ecebe8")

    for ax, model in zip(axes, MODELS.values()):
        group = table[table["model"].eq(model)]
        r = group.pivot(index="criterion (per-question grade)",
                        columns="category (per-response share)", values="pearson_r")
        r = r.loc[criteria, CATEGORIES]
        image = ax.imshow(np.ma.masked_invalid(r.to_numpy()), cmap=cmap,
                          vmin=-1, vmax=1, aspect="auto")

        for i, criterion in enumerate(criteria):
            for j, category in enumerate(CATEGORIES):
                value = r.loc[criterion, category]
                if np.isnan(value):
                    label, colour = "n/a", "#8a8984"
                else:
                    label = f"{value + 0.0:.2f}".replace("-0.00", "0.00").replace("0.", ".")
                    colour = "white" if abs(value) > 0.6 else "#1f1e1c"
                ax.text(j, i, label, ha="center", va="center", fontsize=8, color=colour)

        ax.set_xticks(range(len(CATEGORIES)), CATEGORIES, rotation=40, ha="right")
        ax.set_yticks(range(len(criteria)), criteria)
        ax.tick_params(length=0)
        ax.spines[:].set_visible(False)
        ax.set_title(model, fontsize=11)

    # One x label for all panels, under the middle one.
    axes[len(axes) // 2].set_xlabel(
        "DocuScope category\n(relative frequency per response)", fontsize=9)
    axes[0].set_ylabel("Criterion\n(grade per question, mean over graders)",
                       fontsize=9)

    colourbar = fig.colorbar(image, ax=axes, fraction=0.02, pad=0.02)
    colourbar.set_label("Pearson's r")
    colourbar.outline.set_visible(False)

    return fig


def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    responses, criteria = load_responses()

    table = correlate(responses, criteria)
    table.to_csv(OUTPUT_DIR / "criterion_category_pearson_per_model.csv",
                 index=False, float_format="%.6g")

    wide = table.pivot_table(index=["model", "criterion (per-question grade)"],
                             columns="category (per-response share)",
                             values="pearson_r", dropna=False)[CATEGORIES]
    wide.to_csv(OUTPUT_DIR / "criterion_category_pearson_per_model_wide.csv",
                float_format="%.6g")

    fig = plot(table, criteria)
    for extension in ("png", "pdf"):
        plot_path = OUTPUT_DIR / f"criterion_category_pearson_per_model.{extension}"
        fig.savefig(plot_path, dpi=200, bbox_inches="tight")
        print(f"Saved: {plot_path}")
    plt.close(fig)

    print("\nPearson's r (criterion = per-question grade, n = 24 per model):")
    print(wide.round(2).to_string())


if __name__ == "__main__":
    main()
