# Model rating comparision
library(tidyverse)
library(ggpubr)
library(ggtext)

# Paths: anchored to this script (Rscript) or the working directory (interactive, set it to 5_rating_analysis/)
script_dir <- local({
  file_arg <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(file_arg) > 0) dirname(normalizePath(file_arg)) else getwd()
})
ratings_dir <- file.path(script_dir, "..", "data", "ratings")
output_dir <- file.path(script_dir, "output")

## load
files <- list.files(ratings_dir, pattern = "*.csv$", full.names = TRUE)

## append into one csv and bring to long format
complete <- lapply(files, function(f) {
  read.csv(f) |>
    mutate(Rater = tools::file_path_sans_ext(basename(f)))
}) |>
  bind_rows() |>
  relocate(Rater) |>
  pivot_longer(
    cols = -c(Rater, Question, Model),
    names_to = "Criteria",
    values_to = "Rating"
  )

complete$Rating <- as.numeric(complete$Rating)


complete <- complete |>
  mutate(Model = factor(Model,
    levels = c("GPT4", "GPT5", "RAG"),
    labels = c("GPT-4o", "GPT-5.2", "RAG")
  ))

view(complete)
head(complete)
summary(complete)

## group by model and criteria
complete |>
  group_by(Model, Criteria) |>
  summarise(across(Rating, list(mean = mean, sd = sd, min = min, max = max),
    na.rm = TRUE
  ))

## filter rag values for one rater
complete_1rater_rag <- complete |>
  filter(Model != "RAG" | Rater == "r6")

## rating distribution per criteria
complete_filtered <- complete |>
  filter(Model %in% c("GPT-4o", "GPT-5.2")) |>
  filter(!is.na(Rating))

## Overall histogram (all criteria combined)

green <- "#52AC7E"
orange <- "#DB7043"
blue <- "#4174CF"

ggplot(complete, aes(x = Rating, fill = Model, color = Model)) +
  geom_histogram(
    binwidth = 1,
    linewidth = 0.6,
    position = position_identity(),
    width = 1,
  ) +

  # facet_wrap(~Model) + # uncomment for non-overlapping bars

  scale_x_continuous(breaks = 1:5) +
  scale_y_continuous(
    breaks = scales::breaks_width(100),
    expand = expansion(mult = c(0, 0.05))
  ) +
  scale_fill_manual(values = c(
    "GPT-4o" = adjustcolor(blue, alpha.f = 0.3),
    "GPT-5.2" = adjustcolor(orange, alpha.f = 0.3),
    "RAG" = adjustcolor(green, alpha.f = 0.1)
  )) +
  scale_color_manual(values = c(
    "GPT-4o" = blue,
    "GPT-5.2" = orange,
    "RAG" = adjustcolor(green, alpha.f = 0.5)
  )) +
  geom_vline(
    data = complete |>
      group_by(Model) |>
      summarise(mean = mean(Rating, na.rm = TRUE)),
    aes(xintercept = mean, color = Model),
    linewidth = 0.8, linetype = "dashed", inherit.aes = FALSE
  ) +
  theme_pubr(base_family = "Helvetica") +
  # grids(axis = "y", color = "grey93", linetype = "solid") + # comment to remove grids
  labs(
    x = "Ratings (1-5)",
    y = "Count"
  )

ggsave(file.path(output_dir, "rating_dist_withRAG_overlap_nogrid.pdf"), device = "pdf", width = 5, height = 5)

# nolint start: object_usage_linter
plot <- function(data, title, colour, rag = NULL, rag_colour = green) {
  stats <- data |>
    group_by(Criteria) |>
    summarise(
      mean = mean(Rating, na.rm = TRUE),
      label = sprintf("<span style='color:deeppink'>**—**</span> Mean = %.2f", mean)
    )

  rag_line <- NULL
  if (!is.null(rag)) {
    rag_stats <- rag |>
      group_by(Criteria) |>
      summarise(rag_mean = mean(Rating, na.rm = TRUE))

    # append the RAG line to the same label (second row of the box)
    stats <- stats |>
      left_join(rag_stats, by = "Criteria") |>
      mutate(label = paste0(
        label,
        sprintf(
          "<br><span style='color:%s'>**- -**</span> RAG mean = %.2f",
          rag_colour, rag_mean
        )
      ))

    rag_line <- geom_vline(
      data = rag_stats,
      aes(xintercept = rag_mean),
      colour = rag_colour,
      linetype = "dashed",
      linewidth = 0.7
    )
  }

  ggplot(data, aes(x = Rating)) +
    geom_histogram(
      binwidth = 1,
      linewidth = 0.6,
      position = position_identity(),
      # width = 1,
      fill = adjustcolor(colour, alpha.f = 0.3),
      color = colour,
      # boundary = -0.5,
    ) +
    scale_x_continuous(breaks = 1:5) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.3))) +
    geom_vline(
      data = stats,
      aes(xintercept = mean),
      colour = "deeppink",
      linewidth = 0.7
    ) +
    geom_richtext(
      data = stats,
      aes(x = -Inf, y = Inf, label = label),
      hjust = 0, vjust = 1, halign = 0,
      label.margin = unit(c(0, 0, 0, 1), "pt"), # top, right, bottom, left gap to the panel edge
      size = 2.3,
      fill = "white", label.color = "black",
      inherit.aes = FALSE
    ) +
    rag_line +
    facet_wrap(~Criteria, ncol = 4) +
    theme_pubr(base_family = "Helvetica") +
    labs(
      title = title,
      x = "Ratings (1-5)",
      y = "Count"
    )
}
# nolint end

rag_data <- filter(complete, Model == "RAG")

plot(filter(complete, Model == "GPT-4o"), "GPT-4o", blue, rag = rag_data)
ggsave(file.path(output_dir, "criteria_ratings_4o_new.pdf"),
  device = "pdf",
  width = 8, height = 5
)

plot(filter(complete, Model == "GPT-5.2"), "GPT-5.2", orange, rag = rag_data)
ggsave(file.path(output_dir, "criteria_ratings_5.2_new.pdf"),
  device = "pdf",
  width = 8, height = 5
)

plot(filter(complete_1rater_rag, Model == "RAG"), "RAG", green) # adjustcolor(green, alpha.f = 0.3))
ggsave(file.path(output_dir, "criteria_ratings_rag_new.pdf"),
  device = "pdf",
  width = 8, height = 5
)

## Criteria x criteria correlation heatmap

crit_order <- c("Ambiguity", "Factuality", "Generalization", "Irrelevance", "Narrativity", "Recall", "Reduction", "Repetetion")

# one row per Rater x Question x Model, one column per criterion
cor_mat <- complete |> # change df according to filter
  # filter(Model == "RAG") |>  # uncomment for individual model
  pivot_wider(
    id_cols     = c(Rater, Question, Model),
    names_from  = Criteria,
    values_from = Rating
  ) |>
  select(all_of(unique(complete$Criteria))) |> # change df...
  cor(use = "pairwise.complete.obs")

# long format, keep lower triangle (upper right stays empty)
cor_long <- as_tibble(cor_mat, rownames = "row") |>
  pivot_longer(-row, names_to = "col", values_to = "r") |>
  mutate(
    row = factor(row, levels = crit_order),
    col = factor(col, levels = crit_order)
  ) |>
  filter(as.integer(col) <= as.integer(row))

ggplot(cor_long, aes(x = col, y = row, fill = r)) +
  geom_tile(color = "grey70", linewidth = 0.4) +
  geom_text(aes(label = sprintf("%.2f", r), color = r > 0.5), size = 3) +
  scale_color_manual(values = c("TRUE" = "white", "FALSE" = "black"), guide = "none") +
  scale_fill_gradient(
    low = "white",
    high = "black",
    labels = \(x) sprintf("%.2f", x),
    oob = scales::squish,
    name = NULL,
    guide = guide_colorbar(
      theme = theme(
        legend.key.height = unit(6, "cm"),
        legend.key.width  = unit(0.5, "cm"),
        legend.ticks      = element_line(colour = "grey50"),
        legend.frame      = element_rect(colour = "black", fill = NA)
      )
    )
  ) +
  scale_y_discrete(limits = rev) +
  labs(y = NULL, x = NULL) +
  theme_pubr(base_family = "Helvetica", legend = c(0.95, 0.8)) +
  theme(
    # legend.position = "right",
    axis.line       = element_blank(),
    axis.ticks      = element_blank(),
    axis.text.x     = element_text(angle = 45, hjust = 1)
  )

ggsave(file.path(output_dir, "criteria_heatmaps/criteria_correlation_1rater.pdf"), device = "pdf", width = 8, height = 8)

## Highest rated questions
complete_filtered |>
  group_by(Question, Model) |>
  summarise(M_Rating = mean(Rating, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = Model, values_from = M_Rating) |>
  mutate(M_Overall = (`GPT-4o` + `GPT-5.2`) / 2) |>
  arrange(desc(M_Overall)) |>
  print(n = 24)


## Rater means and sd per model per criteria
complete_filtered |>
  filter(!is.na(Rating)) |>
  group_by(Rater, Model, Criteria) |>
  summarise(mean_rating = mean(Rating), sd_rating = sd(Rating)) |>
  print(n = 80)


## Paired t-test
## make model ratings into wide format (for t-test)
complete_wide <- complete |>
  group_by(Rater, Question, Criteria, Model) |>
  summarise(Rating = mean(Rating, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(
    names_from = Model,
    values_from = Rating
  )

head(complete_wide)

## Summarise by model
complete_wide |>
  summarise(
    M_GPT4 = mean(`GPT-4o`, na.rm = TRUE), SD_GPT4o = sd(`GPT-4o`, na.rm = TRUE),
    M_GPT5 = mean(`GPT-5.2`, na.rm = TRUE), SD_GPT5.2 = sd(`GPT-5.2`, na.rm = TRUE)
  )

## overall
t.test(complete_wide$`GPT-4o`, complete_wide$`GPT-5.2`, paired = TRUE)

## group differences across raters
t <- complete_wide |>
  filter(!is.na(`GPT-4o`), !is.na(`GPT-5.2`)) |>
  group_by(Rater) |>
  summarise(
    t_test = list(t.test(`GPT-4o`, `GPT-5.2`, paired = TRUE)),
    .groups = "drop"
  )

## cohen's d
d_values <- complete_wide |>
  group_by(Criteria) |>
  summarise(
    cohens_d = mean(
      `GPT-4o` - `GPT-5.2`,
      na.rm = TRUE
    ) / sd(`GPT-4o` - `GPT-5.2`,
      na.rm = TRUE
    ),
    .groups = "drop"
  )

## per criterion
t_criteria <- complete_wide |>
  # filter(Criteria != "Irrelevance") |>
  # correction will apply for 7 tests
  group_by(Criteria) |>
  summarise(
    M_GPT4    = mean(`GPT-4o`, na.rm = TRUE),
    SD_GPT4   = sd(`GPT-4o`, na.rm = TRUE),
    M_GPT5    = mean(`GPT-5.2`, na.rm = TRUE),
    SD_GPT5   = sd(`GPT-5.2`, na.rm = TRUE),
    test      = list(t.test(`GPT-4o`, `GPT-5.2`, paired = TRUE)),
    .groups   = "drop"
  ) |>
  mutate(
    t_stat = map_dbl(test, ~ .x$statistic),
    df = map_dbl(test, ~ .x$parameter),
    p_value = map_dbl(test, ~ .x$p.value),
    p_bonferroni = p.adjust(p_value, method = "bonferroni"),
    mean_diff = map_dbl(test, ~ .x$estimate),
    ci_low = map_dbl(test, ~ .x$conf.int[1]),
    ci_high = map_dbl(test, ~ .x$conf.int[2])
  ) |>
  left_join(d_values, by = "Criteria") |>
  select(-test)

print(t_criteria)
print(d_values)
