# Can We Entrust Collective Memory to LLMs? Machinic Mediation and the Limits of Artificial Remembering

Code, data and outputs for the paper's comparison of GPT-4o, GPT-5.2 and a RAG system on 24 questions. Each analysis lives in its own numbered folder and writes to its own `output/` folder. A result being in this repository does not mean it has been selected for the paper.

## 2026-12-27: Rating analysis and DocuScope–criteria correlation

Added the six raters' scores and their R analysis as a new folder, `5_rating_analysis/`, and the scores themselves under `data/ratings/` (`r1.csv` … `r6.csv`):

- `correlation.R`: agreement between each pair of raters (Pearson's r and RMSE).
- `paired_t.R`: rating distributions, criterion-by-criterion correlation heatmaps and paired t-tests comparing GPT-4o with GPT-5.2.
- Seven Typst files that lay the pair plots and heatmaps out as grids.

The R scripts now read from `data/ratings/` and write to `5_rating_analysis/output/`. Apart from those paths, their code is as received. The committed figures under `5_rating_analysis/output/` are the ones that came with the scripts. They have not been regenerated here.

Also added `3_docuscope/docuscope_criterion_pearson.py`: within each model, Pearson's r between the grading criteria and four DocuScope categories (Description, Forceful, Narrative, Negative). Its output is in `3_docuscope/output/criterion_pearson/`. This is the latest version from the `qualitative_starter` branch (commit `ba147e3`), adapted to this repository's paths and model labels. The per-question criterion grades now come from `data/ratings/` (the mean over the raters of each response, all six raters, RAG included) instead of `4_grading/`'s `global_model_question_criterion_means.csv`. 28 of the 96 r values are unchanged. The others differ by 0.06 on average for GPT-4o, 0.03 for GPT-5.2 and 0.01 for RAG, and by at most 0.23.

## 2026-11-26: One folder per analysis

The repository was reorganised into numbered analysis folders (`0_preprocessing/` … `4_grading/`), with code they share in `common/` and inputs in `data/`:

- Every figure and table now uses one set of model labels: GPT-4o, GPT-5.2, RAG (`common/models.py`).
- Package versions are pinned in `requirements.txt`.
- Caches and `.DS_Store` files are no longer tracked.

## Directory guide

| Location | Contents | Paper |
| --- | --- | --- |
| `0_preprocessing/` | PDF → text, LLM text cleaning and the RAG pipeline (Colab scripts); `prepare_docuscope_input.py` writes the DocuScope input files | — |
| `1_pos/` | POS tag comparison: `output/table4.tex`, pooled and per-response values, tests, distribution plot | Table 4 |
| `2_mattr/` | Lexical diversity: `output/analysis/mattr_table.tex`, MATTR-100 per response and tests; `output/moving_average/` MATTR-500 moving-window plots | MATTR table |
| `3_docuscope/` | DocuScope categories: `output/analysis/table6.tex`, `appendix_vi.tex`, tests and per-response values; `output/moving_average/` 25-sentence moving-average plots; `output/top_token_tags/`; `output/criterion_pearson/` criteria vs. categories correlation | Table 6, Appendix VI |
| `4_grading/` | Seeded randomiser that assigned answers to reviewers (`random-selection-program.html`); the reviewers' gradings (`qualitative_starter_final_gradings/A.csv`, `K.csv`, `L.csv`, `S.csv`, `Y.csv`) and their summaries (`qualitative_starter.py` → `cleaned/`, `summary_stats/`, `global_gradings/`) | Grading |
| `5_rating_analysis/` | The six raters' scores: agreement between raters (`correlation.R`), rating distributions, criteria correlation heatmaps and paired t-tests (`paired_t.R`), and the Typst files that lay the pair plots out as grids (`0a.typ` … `2b.typ`, `criteria_heatmap.typ`); figures in `output/` | Rating analysis |
| `common/` | Code shared by the analyses: paths, model labels and colours, response cleaning, DocuScope export reading, paired tests, question-aligned plot axes | — |
| `data/` | Inputs: the model responses (`Team6_comparative_analysis.csv`), DocuScope input and export, and each rater's scores (`ratings/r1.csv` … `r6.csv`) | — |

CSV, PDF and PNG files of the same result sit together, under the same name, in the output folder of the analysis that writes them.

## Research deliverables status

"Present" means the material can be found in this repository. It does not mean the method or result has been selected for the paper.

| Requirement | Status | Where to look / open issue |
| --- | --- | --- |
| MATTR code and visualisations | **Present** | `2_mattr/`. The moving-window plots come in four versions: windows assigned to a question by `majority` or `middle`, each with equal question widths or widths following answer length (`_by_length`). Decide which is final. `mattr_moving_average_500.pdf`/`.png` (without a rule in the name) are left over from an earlier version and are not written by the current code. |
| POS-tagging code and visualisations | **Present** | `1_pos/pos_analysis.py`, `pos_plot.py`. SPACE and PUNCT are left out of the tests. SPACE counts in the denominator and appears in the plot. |
| DocuScope code and visualisations | **Present, with an external dependency** | `3_docuscope/`, `data/docuscope_export/`. DocuScope itself is run by hand. The committed run (2026-10-01) used dictionary `ds_dict` 2024.01.11 (`info.txt`), but the version of the DocuScope application is not recorded. In `output/moving_average/`, `docuscope_moving_average_25.pdf`/`.png` and the `models_compared_{description,forceful,narrative,negative}` plots without a rule in the name are left over from an earlier version. |
| DocuScope categories vs. grading criteria | **Present** | `3_docuscope/docuscope_criterion_pearson.py`. Criterion grades come from `data/ratings/`: each question's grade is the mean over the raters who rated it. Pearson's r only, no significance tests, n = 24 questions per model. For RAG, Factuality, Irrelevance and Reduction got the same grade on every question, so r is undefined (n/a). |
| Summary statistics code and plots | **Code and plots present; review pending** | `4_grading/qualitative_starter.py` writes `cleaned/`, `summary_stats/` and the two `global_gradings/*_means.csv` files. No script on this branch writes the other four `global_gradings/` files (`*_highest_lowest.csv`, `lowest_mean_per_model_per_criterion.csv`, `worst_criterion_per_model.csv`). `low_high_per_model.py` was removed in `772fe3e`. Rating-distribution plots come from `5_rating_analysis/paired_t.R` (see below). |
| Inter-rater correlation code and plots | **Code and plots present; script does not run to the end** | `5_rating_analysis/correlation.R` computes Pearson's r and RMSE between every pair of raters, for GPT-4o and GPT-5.2 (not RAG), at three levels: question × criterion (`0a`, `0b`), criterion means (`1a`, `1b`) and question means (`2a`, `2b`). There are 15 pairs for GPT-4o and 10 for GPT-5.2, because `r6` has no GPT-5.2 ratings. The summary table (median r and RMSE) is printed, not saved. `key_df_qxc` and `key_df_ques` are used but never defined, so a fresh run stops at the legends and `output/keys/` is not regenerated. Definitions have been proposed and are awaiting review. |
| Criteria × criteria correlation heatmaps | **Plots present; only one is reproducible as is** | `paired_t.R` writes only `output/criteria_heatmaps/criteria_correlation_1rater.pdf`. Despite the name, it is computed from all raters and all three models. The other six heatmaps were made by editing the script's filter by hand, and that includes the three that `criteria_heatmap.typ` lays out (`_gpt`, `_4o`, `_5.2`). |
| Rating distributions | **Code and plots present** | `paired_t.R` writes `rating_dist_withRAG_overlap_nogrid.pdf` and `criteria_ratings_{4o,5.2,rag}_new.pdf`. The GPT plots draw the RAG mean from all raters, but the RAG plot uses only `r6`. The current code does not write the other three `rating_dist_withRAG*.pdf` files. |
| Paired-samples t-test code | **Code present; results are printed, not saved** | `paired_t.R` tests GPT-4o against GPT-5.2 (not RAG), pairing by rater, question and criterion: overall, per rater and per criterion. The per-criterion tests come with Bonferroni correction across the 8 criteria, 95% CIs and Cohen's d. Raters without both models (`r6`) drop out of the pairs. The per-rater results are stored but not printed. No CSV of results and no dedicated t-test figure exist. |
| Inter-rater reliability (Krippendorff's alpha) | **Not in this repository** | It was computed in an earlier `processing.Rmd`, which is not part of the repository. Decide whether the paper reports it. |
| Text cleaning code | **Present** | `0_preprocessing/pdf_to_txt.py` (PyMuPDF), `text_cleaning_openai.py` (`gpt-4o-mini`) for the source books; `common/responses.py` cleans the model responses for every analysis, and `prepare_docuscope_input.py` writes them out for DocuScope. |
| RAG pipeline code | **Present but not reproducible** | `0_preprocessing/rag_pipeline.py`: `text-embedding-3-small` embeddings, `gpt-4o` answers, `TOP_K = 40`, `MAX_TOKENS = 2048`. The FAISS index and chunk metadata it reads from Google Drive, the source corpus and the index-building step are not in this repository. Confirm that `TOP_K = 40` matches what the paper reports. |
| Comparative dataset / model responses | **Present** | `data/Team6_comparative_analysis.csv` (semicolon-delimited) is the input of every analysis. Its header labels the models `GPT-4`, `RAG` and `GPT 5.2`, and the code relabels them GPT-4o, GPT-5.2 and RAG. `_debris.csv` is the uncleaned version and isn't used by any script. |
| Individual ratings | **Present; numbering to confirm** | `data/ratings/r1.csv` … `r6.csv` feed the R scripts and the DocuScope–criteria correlation. `r2` covers 13 of the 24 questions. `r6` has GPT-4o and RAG but no GPT-5.2. `r1`, `r3`, `r4` and `r5` contain unrated responses (blank cells). These files are separate from the five graders' files in `4_grading/` (`A`, `K`, `L`, `S`, `Y`; `S` covers 13 questions). No mapping between the two sets is recorded. Judging by the values, `r1`–`r5` match `L`, `S`, `Y`, `A` and `K` in 88–100% of cells, and `r6` has no counterpart. |

### Remaining review tasks

1. Agree on and add the two missing legend definitions in `correlation.R`.
2. Make the criteria heatmaps used in `criteria_heatmap.typ` reproducible, for example by writing each model filter's heatmap from the script, and check the name `criteria_correlation_1rater.pdf`.
3. Decide whether the correlation and t-test results should be saved as CSV tables. They are only printed now.
4. Decide whether Krippendorff's alpha belongs in the repository.
5. Confirm the rater numbering, the pairing with `4_grading/`'s graders and how missing values are handled.
6. Confirm the RAG `TOP_K` setting against the paper, and choose the final moving-window plot versions.
7. Remove or archive the leftover plots that the current code no longer writes.

## Running analyses

Python 3 (the committed outputs were made with 3.14) and the pinned packages:

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python -m spacy download en_core_web_lg
```

`docuscope_moving_average.py` downloads NLTK's `punkt_tab` sentence splitter the first time it runs.

Scripts can be run from any folder:

```bash
# 1. Write the cleaned responses that DocuScope tags
python 0_preprocessing/prepare_docuscope_input.py

# 2. Manual: run DocuScope on data/docuscope_input/ and put its export in
#    data/docuscope_export/ (the committed export used dictionary ds_dict 2024.01.11)

# 3. Analyses (independent of each other)
python 1_pos/pos_analysis.py && python 1_pos/pos_plot.py
python 2_mattr/mattr_analysis.py && python 2_mattr/mattr_moving_average.py
python 3_docuscope/docuscope_analysis.py
python 3_docuscope/docuscope_moving_average.py
python 3_docuscope/top_token_tags.py
python 3_docuscope/docuscope_criterion_pearson.py   # after docuscope_analysis.py

# 4. Grading summaries
python 4_grading/qualitative_starter.py
```

`--from-saved` on the three `*_analysis.py` scripts rebuilds the tables from an earlier run's saved output, without tagging the text again. `docuscope_analysis.py --run-dir` selects a specific DocuScope run. By default it uses the newest one in `data/docuscope_export/`.

The scripts overwrite their output files. Save a copy first if you want to keep the committed version.

### Rating analysis (R and Typst)

Install R with `tidyverse`, `ggpubr` and `ggtext`, and [Typst](https://typst.app) for the figure grids:

```r
install.packages(c("tidyverse", "ggpubr", "ggtext"))
```

```bash
Rscript 5_rating_analysis/correlation.R
Rscript 5_rating_analysis/paired_t.R
for f in 0a 0b 1a 1b 2a 2b criteria_heatmap; do
  typst compile 5_rating_analysis/$f.typ 5_rating_analysis/output/$f.pdf
done
```

When run with `Rscript`, the scripts find their paths from their own location. In RStudio, set the working folder to `5_rating_analysis/` first. `correlation.R` currently stops before the legends (see the status table). The R package versions are not pinned, and the R scripts and Typst files have not been run since they were added to this repository.

## RAG reproduction boundary

`pdf_to_txt.py`, `text_cleaning_openai.py` and `rag_pipeline.py` are Colab scripts. `pdf_to_txt.py` uses Colab's file upload. The other two read and write Google Drive paths and need an OpenAI API key, which is a placeholder in the code. The FAISS index and the chunk metadata are not in this repository, and neither is the code that built them. The three systems' responses were collected by hand into `data/Team6_comparative_analysis.csv`, which is where every analysis starts.

## Adding work

Put a new analysis in its own folder, numbered after the existing ones, and have it write to `<folder>/output/`. Put its inputs in `data/` and code used by more than one analysis in `common/`. Find paths from the script's own location (as `common/paths.py` does), so the script runs from any folder. Take model names and colours from `common/models.py`. When adding work from another branch, note the source branch and commit in the commit message. Then add the folder to the directory guide and the commands above.
