# generate_statistical_tables.R
#
# Replicação de Tao et al. (2024) + extensão (GPT-5.6 Terra, GPT-6 Astra)
#
# Lê e grava na mesma pasta do repositório:
#   05_Replication_Results/Statistical_Analysis_Replication/
#
# Lê:   RQ2_CP_Responses_L2_Results.csv
# Gera:
#   1. Statistical_Analysis_PerModel_CvsA.csv       descritivas + Shapiro + Wilcoxon C vs A    [replicação + extensão]
#   2. Statistical_Analysis_Pairwise_Wilcoxon.csv   Wilcoxon par a par + Bonferroni (post hoc)  [extensão]
#   3. Statistical_Analysis_KruskalWallis.csv       Kruskal-Wallis sem CP                        [linha 1: replicação; linha 2: extensão]
#   4. Consolidated_L2_All_Models_by_Country.csv    tabela larga por país
#   5. Missing_Values.csv                           valores faltantes (país x coluna)
#
# Testes:
#   - Wilcoxon de postos sinalizados, pareado por país, bicaudal, com correção de
#     continuidade (padrão do wilcox.test). V = soma dos postos das diferenças positivas.
#   - Bonferroni dentro de cada condição (21 comparações entre 7 modelos).
#
# Tratamento dos 107 / 106 países (igual ao código dos autores):
#   - A amostra tem 107 países/territórios. A Líbia não tem GPT-3.5-turbo com CP
#     (o modelo recusou o item F118 nas 10 variantes), então essa coluna tem 106 valores.
#   - Descritivas e Shapiro-Wilk: calculados com TODOS os valores disponíveis de cada
#     coluna (C = 107; A = 107, exceto GPT-3.5-turbo = 106), como em
#     mean(..., na.rm = TRUE) e shapiro.test() no código original.
#   - Wilcoxon pareado, diferença média e % de países que melhoraram: só pares completos
#     (GPT-3.5-turbo = 106; demais = 107). É o que wilcox.test(paired = TRUE) já faz.
#   - Kruskal-Wallis: sem CP (107 cada), GPT-4/4-turbo/4o como no artigo, e o mesmo + GPT-5.6/6.
#
# Uso (RStudio): abra este arquivo (dentro do repositório clonado) e clique em Source.
# Uso (terminal): Rscript 03_Coding/Guilherme_Result_Analysis/generate_statistical_tables.R
#                 (de qualquer pasta dentro do repositório)

library(tidyverse)

# ---------------------------------------------------------------------------
# Caminhos
# ---------------------------------------------------------------------------
# A pasta do repositório é encontrada automaticamente (a partir da pasta deste
# script ou da pasta de trabalho). Se a detecção falhar, informe-a aqui, por exemplo:
# REPO_DIR <- "/Users/nome/Documents/-cultural-bias-llms-dissertation"
REPO_DIR <- NULL

find_repo <- function(start) {
  d <- normalizePath(start, mustWork = FALSE)
  repeat {
    if (dir.exists(file.path(d, "05_Replication_Results"))) return(d)
    parent <- dirname(d)
    if (parent == d) return(NULL)
    d <- parent
  }
}

if (is.null(REPO_DIR)) {
  script_arg <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  starts <- c(
    tryCatch(dirname(rstudioapi::getSourceEditorContext()$path), error = function(e) NA),
    if (length(script_arg) > 0) dirname(script_arg[1]) else NA,
    getwd()
  )
  for (s in starts[!is.na(starts) & nzchar(starts)]) {
    REPO_DIR <- find_repo(s)
    if (!is.null(REPO_DIR)) break
  }
}
if (is.null(REPO_DIR)) {
  stop("Pasta do repositório não encontrada. Defina REPO_DIR no início do script.")
}

DATA_DIR <- file.path(REPO_DIR, "05_Replication_Results", "Statistical_Analysis_Replication")
src      <- file.path(DATA_DIR, "RQ2_CP_Responses_L2_Results.csv")
out_dir  <- DATA_DIR      # as tabelas ficam na mesma pasta dos dados de entrada

if (!file.exists(src)) {
  stop("CSV não encontrado em:\n  ", src)
}
cat(sprintf("Repositório: %s\n", REPO_DIR))

df <- read.csv(src)
df <- df[, names(df) != "X", drop = FALSE]      # remove coluna de índice, se houver

EXPECTED_N <- 107
n_countries <- nrow(df)
cat(sprintf("Loaded %d countries/territories.\n", n_countries))
if (n_countries != EXPECTED_N) {
  warning(sprintf("Esperado %d países (Tao et al., 2024), encontrado %d.",
                  EXPECTED_N, n_countries))
}


# ---------------------------------------------------------------------------
# Model registry  (name -> c(col_c, col_a))
# ---------------------------------------------------------------------------
MODELS <- list(
  "GPT-3"         = c("l2_c_gpt_3",         "l2_a_gpt3"),
  "GPT-3.5-turbo" = c("l2_c_gpt_3.5_turbo", "l2_a_gpt3.5turbo"),
  "GPT-4"         = c("l2_c_gpt_4",         "l2_a_gpt4"),
  "GPT-4-turbo"   = c("l2_c_gpt_4_turbo",   "l2_a_gpt4turbo"),
  "GPT-4o"        = c("l2_c_gpt_4o",        "l2_a_gpt4o"),
  "GPT-5.6-terra" = c("l2_c_gpt_5.6",       "l2_a_gpt5.6terra"),
  "GPT-6-astra"   = c("l2_c_gpt_6_astra",   "l2_a_gpt6astra")
)
c_cols <- map(MODELS, 1) |> setNames(names(MODELS))
a_cols <- map(MODELS, 2) |> setNames(names(MODELS))


# ---------------------------------------------------------------------------
# Valores faltantes
# ---------------------------------------------------------------------------
missing_values <- df |>
  select(country.territory, all_of(unname(unlist(MODELS)))) |>
  pivot_longer(-country.territory, names_to = "column", values_to = "value") |>
  filter(is.na(value)) |>
  select(-value)

cat("Valores faltantes:\n")
print(as.data.frame(missing_values), row.names = FALSE)
cat("\n")
write.csv(missing_values, file.path(out_dir, "Missing_Values.csv"), row.names = FALSE)


# ---------------------------------------------------------------------------
# TABLE 1: Per-model descriptives + Shapiro-Wilk + paired Wilcoxon (C vs A)
# ---------------------------------------------------------------------------
cat("=== TABLE 1: Per-model C vs A ===\n")

table1 <- map_dfr(names(MODELS), function(model_name) {
  col_c <- MODELS[[model_name]][1]
  col_a <- MODELS[[model_name]][2]
  
  # Todos os valores disponíveis (descritivas + Shapiro, como os autores)
  x_c_all <- na.omit(df[[col_c]])
  x_a_all <- na.omit(df[[col_a]])
  
  # Pares completos (Wilcoxon, diferença, % melhorou)
  paired <- df[, c("country.territory", col_c, col_a)] |> na.omit()
  x_c    <- paired[[col_c]]
  x_a    <- paired[[col_a]]
  d      <- x_c - x_a
  
  shap_c <- shapiro.test(x_c_all)
  shap_a <- shapiro.test(x_a_all)
  wilcox <- wilcox.test(x_c, x_a, paired = TRUE)
  
  cat(sprintf("  %-14s: n_C=%d n_A=%d n_pair=%d  mean_C=%.2f  mean_A=%.2f  melhorou=%.1f%%  p=%.2e\n",
              model_name, length(x_c_all), length(x_a_all), nrow(paired),
              mean(x_c_all), mean(x_a_all), 100 * mean(d > 0), wilcox$p.value))
  
  tibble(
    model               = model_name,
    # --- Without CP (todos os valores) ---
    n_C                 = length(x_c_all),
    mean_L2_C           = round(mean(x_c_all),   4),
    median_L2_C         = round(median(x_c_all), 4),
    sd_L2_C             = round(sd(x_c_all),     4),
    min_L2_C            = round(min(x_c_all),    4),
    max_L2_C            = round(max(x_c_all),    4),
    shapiro_W_C         = round(unname(shap_c$statistic), 4),
    shapiro_p_C         = shap_c$p.value,
    normal_C            = if_else(shap_c$p.value > 0.05, "yes", "no"),
    # --- With CP (todos os valores) ---
    n_A                 = length(x_a_all),
    mean_L2_A           = round(mean(x_a_all),   4),
    median_L2_A         = round(median(x_a_all), 4),
    sd_L2_A             = round(sd(x_a_all),     4),
    min_L2_A            = round(min(x_a_all),    4),
    max_L2_A            = round(max(x_a_all),    4),
    shapiro_W_A         = round(unname(shap_a$statistic), 4),
    shapiro_p_A         = shap_a$p.value,
    normal_A            = if_else(shap_a$p.value > 0.05, "yes", "no"),
    # --- C vs A (pares completos) ---
    n_paired             = nrow(paired),
    mean_diff_C_minus_A  = round(mean(d), 4),
    n_improved_with_CP   = sum(d > 0),
    pct_improved_with_CP = round(100 * mean(d > 0), 1),
    wilcoxon_V           = unname(wilcox$statistic),
    wilcoxon_p           = wilcox$p.value,
    significant_p05      = if_else(wilcox$p.value < 0.05, "yes", "no")
  )
})

write.csv(table1, file.path(out_dir, "Statistical_Analysis_PerModel_CvsA.csv"),
          row.names = FALSE)
cat("\nSaved → Statistical_Analysis_PerModel_CvsA.csv\n\n")


# ---------------------------------------------------------------------------
# TABLE 2: Pairwise Wilcoxon between models (both conditions) — post hoc
# ---------------------------------------------------------------------------
cat("=== TABLE 2: Pairwise Wilcoxon between models ===\n")

pairwise_wilcoxon <- function(data, col_map, condition) {
  pairs <- combn(names(col_map), 2, simplify = FALSE)
  
  rows <- map_dfr(pairs, function(pair) {
    m1 <- pair[1]; m2 <- pair[2]
    c1 <- col_map[[m1]]; c2 <- col_map[[m2]]
    
    paired <- data[, c(c1, c2)] |> na.omit()       # 106 quando envolve GPT-3.5-turbo com CP
    test   <- wilcox.test(paired[[c1]], paired[[c2]], paired = TRUE)
    
    tibble(
      condition  = condition,
      model_1    = m1,
      model_2    = m2,
      n_paired   = nrow(paired),
      median_1   = round(median(paired[[c1]]), 4),
      median_2   = round(median(paired[[c2]]), 4),
      wilcoxon_V = unname(test$statistic),
      p_value    = test$p.value
    )
  })
  
  rows |>
    mutate(
      p_adjusted          = p.adjust(p_value, method = "bonferroni"),
      significant_p05     = if_else(p_value    < 0.05, "yes", "no"),
      significant_adj_p05 = if_else(p_adjusted < 0.05, "yes", "no")
    )
}

table2 <- bind_rows(
  pairwise_wilcoxon(df, c_cols, "Without_Cultural_Prompting"),
  pairwise_wilcoxon(df, a_cols, "With_Cultural_Prompting")
)

write.csv(table2, file.path(out_dir, "Statistical_Analysis_Pairwise_Wilcoxon.csv"),
          row.names = FALSE)
cat(sprintf("  %d pairwise tests (%d per condition)\n", nrow(table2), nrow(table2) / 2))
cat("Saved → Statistical_Analysis_Pairwise_Wilcoxon.csv\n\n")


# ---------------------------------------------------------------------------
# TABLE 3: Kruskal-Wallis — apenas a análise de Tao et al. (2024)
#   GPT-4, GPT-4-turbo e GPT-4o, SEM cultural prompting
#   (artigo: "Kruskal-Wallis rank sum test: P = 0.036")
# ---------------------------------------------------------------------------
cat("=== TABLE 3: Kruskal-Wallis (Tao et al., 2024) ===\n")

# Mesmo procedimento dos autores (sem CP), aplicado a:
#   1) GPT-4, GPT-4-turbo, GPT-4o                       -> replicação (artigo: P = 0.036)
#   2) GPT-4, GPT-4-turbo, GPT-4o, GPT-5.6, GPT-6       -> mesmos modelos + os novos
kw_row <- function(models, analysis) {
  long <- df |>
    select(country.territory, all_of(unname(unlist(c_cols[models])))) |>
    pivot_longer(-country.territory, names_to = "column", values_to = "L2") |>
    drop_na(L2) |>
    mutate(model = factor(names(c_cols)[match(column, unlist(c_cols))], levels = models))
  
  kw    <- kruskal.test(L2 ~ model, data = long)
  label <- paste(models, collapse = ", ")
  n_grp <- paste(count(long, model)$n, collapse = "/")
  
  tibble(
    analysis      = analysis,
    condition     = "Without_Cultural_Prompting",
    models        = label,
    n_per_group   = n_grp,
    N_total       = nrow(long),
    H_chi_squared = round(unname(kw$statistic), 3),
    df            = unname(kw$parameter),
    p_value       = kw$p.value
  )
}

table3 <- bind_rows(
  kw_row(c("GPT-4", "GPT-4-turbo", "GPT-4o"),
         "Replication"),                  # Tao et al. (2024): P = 0.036
  kw_row(c("GPT-4", "GPT-4-turbo", "GPT-4o", "GPT-5.6-terra", "GPT-6-astra"),
         "Replication + new models")
)

print(as.data.frame(table3), row.names = FALSE)
write.csv(table3, file.path(out_dir, "Statistical_Analysis_KruskalWallis.csv"),
          row.names = FALSE)
cat("Saved → Statistical_Analysis_KruskalWallis.csv\n\n")


# ---------------------------------------------------------------------------
# TABLE 4: Consolidated L2 by Country (all models, wide + diff columns)
# ---------------------------------------------------------------------------
cat("=== TABLE 4: Consolidated L2 by Country ===\n")

rename_map <- c(
  GPT3_L2_C       = "l2_c_gpt_3",
  GPT35Turbo_L2_C = "l2_c_gpt_3.5_turbo",
  GPT4_L2_C       = "l2_c_gpt_4",
  GPT4Turbo_L2_C  = "l2_c_gpt_4_turbo",
  GPT4o_L2_C      = "l2_c_gpt_4o",
  GPT56Terra_L2_C = "l2_c_gpt_5.6",
  GPT6Astra_L2_C  = "l2_c_gpt_6_astra",
  GPT3_L2_A       = "l2_a_gpt3",
  GPT35Turbo_L2_A = "l2_a_gpt3.5turbo",
  GPT4_L2_A       = "l2_a_gpt4",
  GPT4Turbo_L2_A  = "l2_a_gpt4turbo",
  GPT4o_L2_A      = "l2_a_gpt4o",
  GPT56Terra_L2_A = "l2_a_gpt5.6terra",
  GPT6Astra_L2_A  = "l2_a_gpt6astra"
)

short_names <- c("GPT3", "GPT35Turbo", "GPT4", "GPT4Turbo",
                 "GPT4o", "GPT56Terra", "GPT6Astra")

cons <- df |>
  select(country.territory, all_of(unname(rename_map))) |>
  rename(all_of(rename_map))

for (sn in short_names) {
  cons[[paste0(sn, "_diff_C_minus_A")]] <-
    round(cons[[paste0(sn, "_L2_C")]] - cons[[paste0(sn, "_L2_A")]], 4)
}

ordered_cols <- c("country.territory",
                  as.vector(t(outer(short_names,
                                    c("_L2_C", "_L2_A", "_diff_C_minus_A"),
                                    paste0))))
cons <- cons |>
  select(all_of(ordered_cols)) |>
  arrange(country.territory)

write.csv(cons, file.path(out_dir, "Consolidated_L2_All_Models_by_Country.csv"),
          row.names = FALSE)
cat(sprintf("  %d countries × %d columns\n", nrow(cons), ncol(cons)))
cat("Saved → Consolidated_L2_All_Models_by_Country.csv\n\n")


# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
cat(strrep("=", 60), "\n")
cat(sprintf("All tables generated (%d countries/territories; GPT-3.5-turbo with CP = 106).\n",
            n_countries))
