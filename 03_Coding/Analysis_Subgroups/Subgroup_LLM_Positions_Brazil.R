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
#
# This script uses objects created by Subgroup_Analysis_Brazil.R (PCA, human
# subgroup coordinates, OUT_DIR, rescaling constants). If you have already run
# that script in the same R session, they are reused; if not, it is run first
# (it must be in the same folder as this file).
#
# Outputs (in OUT_DIR):
#   Subgroups_LLM_variant_coordinates.csv  one row per model x subgroup x variant
#   Subgroups_LLM_vs_Human.csv             positions and L2 distances
#   Subgroups_LLM_vs_Human_on_map.png      map, one panel per variable
###############################################################################

#################### SETTINGS ####################

# <<< SET: folder with the two model files:
#   Guilherme_WideTable_Part3_subgroup_scores_gpt-5.6-terra.csv
#   Guilherme_WideTable_Part3_subgroup_scores_gpt-6-astra.csv
LLM_DIR <- "/Users/nataliahorst/Desktop/Dissertação_oficial/Dissertação no R/Subgrupos/Subgrupos LLMs/Subgroups_Results"

# Model name shown in tables and plots = file suffix
MODELS <- c("GPT-5.6-terra" = "gpt-5.6-terra",
            "GPT-6-astra"   = "gpt-6-astra")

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

files_needed <- sprintf("Guilherme_WideTable_Part3_subgroup_scores_%s.csv", MODELS)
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

# Model subgroup codes (spreadsheet) -> category names used in tables and plots.
# Within each variable, the rows follow the same order as the categories of the
# WVS script (Male, Female; youngest to oldest; Low, Medium, High).
subgroup_key <- tribble(
  ~variable,   ~subgroup, ~category,
  "sex",       "male",    "Male",
  "sex",       "female",  "Female",
  "age",       "17-29",   "17 to 29 years",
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

#################### 2. SUBGROUP POSITIONS AND DISTANCES ####################

# Human subgroup positions from Subgroup_Analysis_Brazil.R. Its first two
# columns are the variable and the category (named variable/category or
# variavel/categoria, depending on the version), both factors. Categories are
# matched by their order within each variable, so the labels of the WVS script
# (English or Portuguese) do not matter.
VARIABLES <- c("brazil", "sex", "age", "education", "income")
human_raw <- coord_subgrupos
stopifnot(is.factor(human_raw[[1]]), is.factor(human_raw[[2]]),
          nlevels(human_raw[[1]]) == length(VARIABLES),
          all(c("RC1_final", "RC2_final") %in% names(human_raw)))

human <- tibble(
  variable  = VARIABLES[as.integer(human_raw[[1]])],
  wvs_label = as.character(human_raw[[2]]),
  order     = as.integer(human_raw[[2]]),
  RC1_human = human_raw$RC1_final,
  RC2_human = human_raw$RC2_final
) %>%
  arrange(variable, order) %>%
  group_by(variable) %>%
  mutate(position = row_number()) %>%
  ungroup()

key_positions <- subgroup_key %>%
  group_by(variable) %>%
  mutate(position = row_number()) %>%
  ungroup() %>%
  select(variable, position, category)

human <- human %>%
  left_join(key_positions, by = c("variable", "position")) %>%
  mutate(category = if_else(variable == "brazil", "Brazil", category))

# Check: same number of categories per variable as the model subgroups
stopifnot(identical(as.integer(table(human$variable)[c("sex", "age", "education", "income")]),
                    as.integer(table(subgroup_key$variable)[c("sex", "age", "education", "income")])),
          !anyNA(human$category))
cat("WVS categories matched to the model subgroups:\n")
print(select(human, variable, wvs_label, category), n = Inf)

human <- select(human, variable, category, RC1_human, RC2_human)
human_brazil <- filter(human, variable == "brazil")

results <- variant_coords %>%
  group_by(model, variable, subgroup, category) %>%
  summarise(RC1_llm = mean(RC1), RC2_llm = mean(RC2),
            # prompt-wording spread: mean distance of the 10 variants to their mean
            variant_spread = mean(sqrt((RC1 - mean(RC1))^2 + (RC2 - mean(RC2))^2)),
            .groups = "drop") %>%
  left_join(human, by = c("variable", "category")) %>%
  mutate(
    # distance between model subgroup and WVS subgroup
    l2_llm_vs_human = sqrt((RC1_llm - RC1_human)^2 + (RC2_llm - RC2_human)^2),
    variable    = factor(variable, levels = c("sex", "age", "education", "income")),
    category    = factor(category, levels = subgroup_key$category)
  ) %>%
  arrange(model, variable, category)

print(results %>% mutate(across(where(is.numeric), ~ round(.x, 3))), n = Inf, width = Inf)
write.csv(results, file.path(OUT_DIR, "Subgroups_LLM_vs_Human.csv"), row.names = FALSE)
write.csv(variant_coords, file.path(OUT_DIR, "Subgroups_LLM_variant_coordinates.csv"), row.names = FALSE)

#################### 3. MAP ####################
# One panel per variable. Grey = WVS subgroups and Brazil (x); colours = models.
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

brazil_point <- tibble(RC1 = human_brazil$RC1_human, RC2 = human_brazil$RC2_human)

source_colours <- c("WVS" = "grey40", "GPT-5.6-terra" = "#0072B2", "GPT-6-astra" = "#D55E00")

plot_llm <- ggplot(plot_data, aes(x = RC1, y = RC2, color = source)) +
  geom_segment(data = arrows,
               aes(x = RC1_human, y = RC2_human, xend = RC1_llm, yend = RC2_llm, color = source),
               alpha = 0.35, linewidth = 0.4, arrow = arrow(length = unit(0.12, "cm")),
               show.legend = FALSE) +
  geom_point(data = brazil_point, aes(x = RC1, y = RC2), inherit.aes = FALSE,
             shape = 4, size = 3, stroke = 1, color = "grey40") +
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
       caption = "x = Brazil (WVS)")
plot_llm
ggsave(file.path(OUT_DIR, "Subgroups_LLM_vs_Human_on_map.png"), plot = plot_llm, width = 10, height = 8)

cat("Done. Outputs written to:", OUT_DIR, "\n")
