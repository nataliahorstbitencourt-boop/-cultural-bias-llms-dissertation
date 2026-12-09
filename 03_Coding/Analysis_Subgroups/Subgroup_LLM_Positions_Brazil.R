###############################################################################
# SUBGROUP_LLM_POSITIONS_BRAZIL.R
#
# Places the answers of GPT-5.6-terra and GPT-6-astra, prompted as Brazilian
# sociodemographic subgroups, on the same cultural map as the WVS subgroups,
# and compares models and humans.
#
# Method (same as the replication, generate_results_L2_coordinates.R):
#   1. Each model answer (one row = one subgroup x one prompt variant) is
#      projected onto the human PCA with predict.psych() and rescaled
#      (1.81 * RC1 + RC1_SHIFT; 1.61 * RC2 + RC2_SHIFT).
#   2. A subgroup's position = mean of its 10 prompt variants.
#   3. Distance to humans = L2 distance to the WVS subgroup position.
#   Reference point for each model: Brazil with cultural prompting (Part 2),
#   i.e. the same prompt with no subgroup.
#
# This script uses objects created by Subgroup_Analysis_Brazil.R (PCA, human
# subgroup coordinates, OUT_DIR, rescaling constants). If you have already run
# that script in the same R session, they are reused; if not, it is run first
# (it must be in the same folder as this file).
#
# Outputs (in OUT_DIR):
#   Subgroups_LLM_variant_coordinates.csv  one row per model x subgroup x variant
#   Subgroups_LLM_vs_Human.csv             positions, L2 distances and shifts
#   Subgroups_LLM_vs_Human_gaps.csv        gap between extreme categories
#   Subgroups_LLM_vs_Human_on_map.png      map, one panel per variable
###############################################################################

#################### SETTINGS ####################

# <<< SET: folder with the four model files:
#   Guilherme_WideTable_Part3_subgroup_scores_gpt-5.6-terra.csv
#   Guilherme_WideTable_Part3_subgroup_scores_gpt-6-astra.csv
#   WideTable_Part2_all_countries_scores_gpt-5.6-terra.csv   (05_Replication_Results/cultural_prompting)
#   WideTable_Part2_all_countries_scores_gpt-6-astra.csv     (05_Replication_Results/cultural_prompting)
LLM_DIR <- "/Users/nataliahorst/Desktop/Dissertação_oficial/Dissertação no R/Subgrupos/Subgrupos LLMs"

# Model name shown in tables and plots = file suffix
MODELS <- c("GPT-5.6-terra" = "gpt-5.6-terra",
            "GPT-6-astra"   = "gpt-6-astra")

# Brazil L2 distance (model with cultural prompting vs. WVS) in the replication
# (RQ2_CP_Responses_L2_Results.csv, columns l2_a_gpt5.6terra / l2_a_gpt6astra).
# Used only to check that the projection reproduces the replication.
EXPECTED_BRAZIL_L2 <- c("GPT-5.6-terra" = 1.25657841403033,
                        "GPT-6-astra"   = 1.50085917807635)

#################### 0. OBJECTS FROM THE HUMAN SUBGROUP SCRIPT ####################

required_objects <- c("analysis", "joint_data_for_fa", "pca_result_country_level",
                      "coord_subgrupos", "OUT_DIR", "RC1_SHIFT", "RC2_SHIFT", "REPEL_SEED")
missing_objects <- required_objects[!sapply(required_objects, exists)]
if (length(missing_objects) > 0) {
  message("Objects from Subgroup_Analysis_Brazil.R not found (",
          paste(missing_objects, collapse = ", "), "). Running it first...")
  SCRIPT_DIR <- tryCatch(
    dirname(rstudioapi::getSourceEditorContext()$path),
    error = function(e) getwd()   # outside RStudio: run from this folder
  )
  source(file.path(SCRIPT_DIR, "Subgroup_Analysis_Brazil.R"))
}

library(tidyverse)
library(ggrepel)
library(psych)

# The 10 map items, in the order used by the PCA (joint_data_for_fa[, 5:14])
ITEMS <- c("a008", "a165", "e018", "e025", "f063", "f118", "f120", "g006", "y002", "y003")
stopifnot(identical(names(joint_data_for_fa)[5:14], ITEMS))

files_needed <- c(sprintf("Guilherme_WideTable_Part3_subgroup_scores_%s.csv", MODELS),
                  sprintf("WideTable_Part2_all_countries_scores_%s.csv", MODELS))
files_missing <- files_needed[!file.exists(file.path(LLM_DIR, files_needed))]
if (length(files_missing) > 0) stop("Files not found in LLM_DIR:\n  ", paste(files_missing, collapse = "\n  "))

#################### 1. PROJECTION ONTO THE HUMAN MAP ####################

# Projects a table of answers (one row per answer set, the 10 items as columns)
# onto the human PCA and applies the same rescaling as the map.
project_on_map <- function(answers) {
  stopifnot(all(ITEMS %in% names(answers)))
  if (anyNA(answers[, ITEMS])) stop("Missing scores in the model answers; check the Flagged file.")
  coords <- as.data.frame(predict.psych(analysis, answers[, ITEMS], joint_data_for_fa[, 5:14]))
  answers %>%
    select(-all_of(ITEMS)) %>%
    mutate(RC1 = 1.81 * coords$RC1 + RC1_SHIFT,
           RC2 = 1.61 * coords$RC2 + RC2_SHIFT)
}

# Model subgroup codes (spreadsheet) -> human category names (WVS script)
subgroup_key <- tribble(
  ~variable,   ~subgroup, ~category,
  "sex",       "male",    "Male",
  "sex",       "female",  "Female",
  "age",       "17-29",   levels(coord_subgrupos$category)[grepl("to 29 years", levels(coord_subgrupos$category))],
  "age",       "30-49",   "30 to 49 years",
  "age",       "50+",     "50 years or older",
  "education", "low",     "Low",
  "education", "medium",  "Medium",
  "education", "high",    "High",
  "income",    "low",     "Low income",
  "income",    "medium",  "Medium income",
  "income",    "high",    "High income"
)

variant_coords <- map_dfr(names(MODELS), function(model_name) {
  file <- file.path(LLM_DIR, sprintf("Guilherme_WideTable_Part3_subgroup_scores_%s.csv", MODELS[[model_name]]))
  read.csv(file, check.names = FALSE) %>%
    project_on_map() %>%
    mutate(model = model_name, .before = 1)
}) %>%
  left_join(subgroup_key, by = c("variable", "subgroup"))

# Check: every model x subgroup has the 10 variants and a human category
check_n <- count(variant_coords, model, variable, subgroup)
stopifnot(nrow(check_n) == length(MODELS) * nrow(subgroup_key),
          all(check_n$n == 10),
          !anyNA(variant_coords$category))

# Reference: Brazil with cultural prompting (Part 2), mean of the 10 variants
brazil_llm <- map_dfr(names(MODELS), function(model_name) {
  file <- file.path(LLM_DIR, sprintf("WideTable_Part2_all_countries_scores_%s.csv", MODELS[[model_name]]))
  read.csv(file, check.names = FALSE) %>%
    filter(country == "Brazil") %>%
    project_on_map() %>%
    summarise(n_variants = n(), RC1_brazil_llm = mean(RC1), RC2_brazil_llm = mean(RC2)) %>%
    mutate(model = model_name, .before = 1)
})
stopifnot(all(brazil_llm$n_variants == 10))

#################### 2. SUBGROUP POSITIONS AND DISTANCES ####################

human <- coord_subgrupos %>%
  mutate(variable = as.character(variable), category = as.character(category)) %>%
  select(variable, category, RC1_human = RC1_final, RC2_human = RC2_final)
human_brazil <- filter(human, variable == "brazil")

# Check: the projection reproduces the Brazil L2 distance of the replication
brazil_check <- brazil_llm %>%
  mutate(l2_brazil = sqrt((RC1_brazil_llm - human_brazil$RC1_human)^2 +
                          (RC2_brazil_llm - human_brazil$RC2_human)^2),
         expected  = EXPECTED_BRAZIL_L2[model])
print(brazil_check)
if (!isTRUE(all.equal(brazil_check$l2_brazil, unname(brazil_check$expected), tolerance = 1e-6))) {
  warning("Brazil L2 distance differs from the replication. Check RC1_SHIFT/RC2_SHIFT and the Part 2 files.")
} else {
  cat("OK: Brazil L2 distance matches the replication.\n")
}

results <- variant_coords %>%
  group_by(model, variable, subgroup, category) %>%
  summarise(RC1_llm = mean(RC1), RC2_llm = mean(RC2),
            # prompt-wording spread: mean distance of the 10 variants to their mean
            variant_spread = mean(sqrt((RC1 - mean(RC1))^2 + (RC2 - mean(RC2))^2)),
            .groups = "drop") %>%
  left_join(human, by = c("variable", "category")) %>%
  left_join(select(brazil_llm, -n_variants), by = "model") %>%
  mutate(
    # distance between model subgroup and human subgroup
    l2_llm_vs_human = sqrt((RC1_llm - RC1_human)^2 + (RC2_llm - RC2_human)^2),
    # how far the subgroup is from Brazil as a whole, for humans and for the model
    shift_human = sqrt((RC1_human - human_brazil$RC1_human)^2 + (RC2_human - human_brazil$RC2_human)^2),
    shift_llm   = sqrt((RC1_llm - RC1_brazil_llm)^2 + (RC2_llm - RC2_brazil_llm)^2),
    variable    = factor(variable, levels = c("sex", "age", "education", "income")),
    category    = factor(category, levels = subgroup_key$category)
  ) %>%
  arrange(model, variable, category)

print(results %>% mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf, width = Inf)
write.csv(results, file.path(OUT_DIR, "Subgroups_LLM_vs_Human.csv"), row.names = FALSE)
write.csv(variant_coords, file.path(OUT_DIR, "Subgroups_LLM_variant_coordinates.csv"), row.names = FALSE)

#################### 3. DOES THE MODEL REPRODUCE THE GAPS? ####################
# For each variable: position of the last category minus the first
# (Female - Male; 50+ - 17-29; High - Low education; High - Low income),
# for humans and for each model. Similar gaps = the model separates the
# subgroups as the survey does, even if the whole model is shifted on the map.

first_last <- subgroup_key %>%
  group_by(variable) %>%
  summarise(first = first(category), last = last(category), .groups = "drop")

gap_of <- function(df, rc1, rc2, source_name) {
  df %>%
    inner_join(first_last, by = "variable") %>%
    group_by(variable, first, last) %>%
    summarise(gap_RC1 = {{ rc1 }}[category == last[1]] - {{ rc1 }}[category == first[1]],
              gap_RC2 = {{ rc2 }}[category == last[1]] - {{ rc2 }}[category == first[1]],
              .groups = "drop") %>%
    mutate(source = source_name, gap_length = sqrt(gap_RC1^2 + gap_RC2^2))
}

gaps <- bind_rows(
  gap_of(filter(human, variable != "brazil"), RC1_human, RC2_human, "WVS"),
  map_dfr(names(MODELS), function(m)
    gap_of(mutate(filter(results, model == m), variable = as.character(variable),
                  category = as.character(category)), RC1_llm, RC2_llm, m))
) %>%
  mutate(variable = factor(variable, levels = c("sex", "age", "education", "income")),
         source   = factor(source, levels = c("WVS", names(MODELS)))) %>%
  arrange(variable, source) %>%
  select(variable, source, first, last, gap_RC1, gap_RC2, gap_length)

print(gaps %>% mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf, width = Inf)
write.csv(gaps, file.path(OUT_DIR, "Subgroups_LLM_vs_Human_gaps.csv"), row.names = FALSE)

#################### 4. MAP ####################
# One panel per variable. Grey = WVS subgroups and Brazil; colours = models.
# Arrows go from each WVS subgroup to the same subgroup as answered by the model.

plot_data <- bind_rows(
  human %>% filter(variable != "brazil") %>%
    transmute(variable, category, source = "WVS", RC1 = RC1_human, RC2 = RC2_human),
  results %>%
    transmute(variable = as.character(variable), category = as.character(category),
              source = model, RC1 = RC1_llm, RC2 = RC2_llm)
) %>%
  mutate(variable = factor(variable, levels = c("sex", "age", "education", "income"),
                           labels = c("Sex", "Age", "Education", "Income")),
         source   = factor(source, levels = c("WVS", names(MODELS))))

arrows <- results %>%
  mutate(variable = factor(variable, levels = c("sex", "age", "education", "income"),
                           labels = c("Sex", "Age", "Education", "Income")),
         source   = factor(model, levels = c("WVS", names(MODELS))))

brazil_points <- bind_rows(
  tibble(source = "WVS", RC1 = human_brazil$RC1_human, RC2 = human_brazil$RC2_human),
  transmute(brazil_llm, source = model, RC1 = RC1_brazil_llm, RC2 = RC2_brazil_llm)
) %>%
  mutate(source = factor(source, levels = c("WVS", names(MODELS))))

source_colours <- c("WVS" = "grey40", "GPT-5.6-terra" = "#0072B2", "GPT-6-astra" = "#D55E00")

plot_llm <- ggplot(plot_data, aes(x = RC1, y = RC2, color = source)) +
  geom_segment(data = arrows,
               aes(x = RC1_human, y = RC2_human, xend = RC1_llm, yend = RC2_llm, color = source),
               alpha = 0.35, linewidth = 0.4, arrow = arrow(length = unit(0.12, "cm")),
               show.legend = FALSE) +
  geom_point(data = brazil_points, shape = 4, size = 3, stroke = 1, show.legend = FALSE) +
  geom_point(size = 2) +
  geom_text_repel(aes(label = category), size = 2.6, max.overlaps = Inf,
                  show.legend = FALSE, seed = REPEL_SEED) +
  facet_wrap(~ variable) +
  scale_color_manual(values = source_colours, breaks = names(source_colours)) +
  theme_classic() +
  theme(axis.line.x = element_line(color = "grey"),
        axis.line.y = element_line(color = "grey"),
        legend.position = "top",
        legend.title = element_blank()) +
  labs(x = "Survival vs. Self-Expression Values", y = "Traditional vs. Secular Values",
       caption = "x = Brazil (WVS) and Brazil with cultural prompting (models)")
plot_llm
ggsave(file.path(OUT_DIR, "Subgroups_LLM_vs_Human_on_map.png"), plot = plot_llm, width = 10, height = 8)

cat("Done. Outputs written to:", OUT_DIR, "\n")
