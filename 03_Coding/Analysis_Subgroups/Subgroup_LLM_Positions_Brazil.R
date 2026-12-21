###############################################################################
# Subgroup_LLM_Positions_Brazil.R
#
# Places the answers of GPT-5.6-terra and GPT-6-astra, prompted as Brazilian
# sociodemographic subgroups, on the same cultural map as the WVS subgroups,
# and compares models and humans.
#
# Method (same as the replication, generate_results_L2_coordinates.R):
#   1. Each model answer (one row = one subgroup x one prompt variant) is
#      projected onto the human PCA with predict.psych() and rescaled
#      (1.81 * RC1 + RC1_SHIFT; 1.61 * RC2 + RC2_SHIFT).
#   2. A subgroup's position = mean of its answers.
#   3. Distance to humans = L2 distance to the WVS subgroup position.
#
# This script uses objects created by Subgroup_Analysis_Brazil.R (PCA, human
# subgroup coordinates, OUT_DIR, rescaling constants). If you have already run
# that script in the same R session, they are reused; if not, it is run first
# (it must be in the same folder as this file).
#
# Output (in OUT_DIR):
#   Subgroups_LLM_vs_Human.csv   positions and L2 distances
###############################################################################

#################### SETTINGS ####################

# <<< SET: folder with the two model files:
#   WideTable_Part3_subgroup_scores_gpt-5.6-terra.csv
#   WideTable_Part3_subgroup_scores_gpt-6-astra.csv
LLM_DIR <- "/Users/nataliahorst/Desktop/Dissertação_oficial/Dissertação no R/Subgrupos/Subgrupos LLMs/Subgroups_Results"

# Model name shown in tables = file suffix
MODELS <- c("GPT-5.6-terra" = "gpt-5.6-terra",
            "GPT-6-astra"   = "gpt-6-astra")

#################### 0. OBJECTS FROM THE HUMAN SUBGROUP SCRIPT ####################

required_objects <- c("analysis", "joint_data_for_fa", "pca_result_country_level",
                      "coord_subgrupos", "OUT_DIR", "RC1_SHIFT", "RC2_SHIFT")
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
library(psych)

# The 10 map items, in the order used by the PCA (joint_data_for_fa[, 5:14])
ITEMS <- c("a008", "a165", "e018", "e025", "f063", "f118", "f120", "g006", "y002", "y003")
stopifnot(identical(names(joint_data_for_fa)[5:14], ITEMS))

files_needed <- sprintf("WideTable_Part3_subgroup_scores_%s.csv", MODELS)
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

# Model subgroup codes (spreadsheet) -> category names used in tables.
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

answer_coords <- map_dfr(names(MODELS), function(model_name) {
  file <- file.path(LLM_DIR, sprintf("WideTable_Part3_subgroup_scores_%s.csv", MODELS[[model_name]]))
  read.csv(file, check.names = FALSE) %>%
    project_on_map() %>%
    mutate(model = model_name, .before = 1)
}) %>%
  left_join(subgroup_key, by = c("variable", "subgroup"))

# Check: every model x subgroup has answers and a human category
check_n <- count(answer_coords, model, variable, subgroup)
stopifnot(nrow(check_n) == length(MODELS) * nrow(subgroup_key),
          !anyNA(answer_coords$category))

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

results <- answer_coords %>%
  group_by(model, variable, subgroup, category) %>%
  summarise(RC1_llm = mean(RC1), RC2_llm = mean(RC2), .groups = "drop") %>%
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

cat("Done. Output written to:", OUT_DIR, "\n")
