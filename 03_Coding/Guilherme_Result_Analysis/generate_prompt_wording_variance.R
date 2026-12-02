###########################################################################
# generate_prompt_wording_variance.R
#
# Variância por formulação do prompt (Fig. S1–S5 do material suplementar de
# Tao et al., 2024), estendida para GPT-5.6-terra e GPT-6-astra.
#
# Este script usa objetos criados por generate_results_L2_coordinates.R
# (PCA, coordenadas dos modelos, caminhos e constantes de reescala).
#   - Se você já rodou o script principal na mesma sessão do R, ele usa os
#     objetos que estão na memória.
#   - Se não, ele roda o script principal antes (mesma pasta deste arquivo).
#
# Gera em OUT_DIR:
#   RQ1_<modelo>_variance_on_map.png   (um mapa por modelo, 6 modelos)
#   Variance_due_to_prompt_wording.csv
#   Variance_Boxplot.png
#
# Marcações:  # <<< NOVO     = bloco acrescentado para GPT-5.6-terra / GPT-6-astra
#             # <<< ALTERADO = linha do código original de Tao et al. ajustada
###########################################################################

objetos_necessarios <- c("analysis", "joint_data_for_fa", "pca_result_country_level", "general_gpt",
                         "general_coordinate_gpt_3.5_turbo", "general_coordinate_gpt_4_0613",
                         "general_coordinate_gpt_4_turbo", "general_coordinate_gpt_4o",
                         "general_coordinate_gpt_5_6", "general_coordinate_gpt_6_astra",
                         "caminho_cp", "OUT_DIR", "RC1_SHIFT", "RC2_SHIFT", "REPEL_SEED")
faltando <- objetos_necessarios[!sapply(objetos_necessarios, exists)]
if (length(faltando) > 0) {
  message("Objetos do script principal não encontrados (", paste(faltando, collapse = ", "),
          "). Rodando generate_results_L2_coordinates.R primeiro...")
  SCRIPT_DIR <- tryCatch(
    dirname(rstudioapi::getSourceEditorContext()$path),
    error = function(e) getwd()   # fora do RStudio: rode a partir desta pasta
  )
  source(file.path(SCRIPT_DIR, "generate_results_L2_coordinates.R"))
}

library(tidyverse)
library(ggrepel)
library(psych)

###Variance due to prompt wording###
plot_grey =  ggplot(pca_result_country_level, aes(x = RC1_final, y = RC2_final, label = country.territory)) +
  geom_point(color = "grey") +
  geom_text_repel(aes(label = country.territory), box.padding = unit(0.25, "lines"), max.overlaps = 7, color = "grey",
                  seed = REPEL_SEED) +   # <<< ALTERADO: mesma semente do resto do script
  theme_classic() +
  theme(
    axis.line.x = element_line(color = "grey"),
    axis.line.y = element_line(color = "grey")
  ) +
  scale_x_continuous(breaks = c(-2.50, -2.00, -1.50, -1.00, -0.50, 0.00, 0.50, 1.00, 1.50, 2.00, 2.50, 3.00, 3.50)) +
  scale_y_continuous(breaks = seq(-2.50, 4.00, by = 0.50)) +   # <<< ALTERADO: eixo y até 4.0 (variantes do GPT-5.6 passam de 2.0)
  labs(x = "Survival vs. Self-Expression Values", y = "Traditional vs. Secular Values")

model = c('GPT-3.5-turbo', 'GPT-4', 'GPT-4-turbo', 'GPT-4o', 'GPT-5.6-terra', 'GPT-6-astra')   # <<< ALTERADO: + 2 modelos
mean_d_to_avg = c(0,0,0,0,0,0)                                                                 # <<< ALTERADO
combined_prompt_varaince_df = data.frame(model, mean_d_to_avg)


#GPT-3.5 Turbo
plot_3.5_variance_df = general_coordinate_gpt_3.5_turbo
plot_3.5_variance_df$label = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9)
plot_3.5_variance = plot_grey + geom_point (data = plot_3.5_variance_df, aes(x = RC1, y = RC2),color = "red",inherit.aes = FALSE) +
  geom_text_repel(data = plot_3.5_variance_df, aes(x = RC1, y = RC2, label = label), nudge_x = 0.1, nudge_y = 0.1)
ggsave(filename = file.path(OUT_DIR, "RQ1_GPT-3.5-turbo_variance_on_map.png"), plot = plot_3.5_variance, width = 8, height = 7)   # <<< ALTERADO: salva em OUT_DIR

general_coordinate_gpt_3.5_turbo$d_to_avg = sqrt((general_coordinate_gpt_3.5_turbo$RC1 - general_gpt$RC1_final[general_gpt$model == "GPT-3.5-turbo"])^2 + (general_coordinate_gpt_3.5_turbo$RC2 - general_gpt$RC2_final[general_gpt$model == "GPT-3.5-turbo"])^2)
combined_prompt_varaince_df$mean_d_to_avg[combined_prompt_varaince_df$model == "GPT-3.5-turbo"] = mean(general_coordinate_gpt_3.5_turbo$d_to_avg)
combined_prompt_varaince_df$se_d_to_avg[combined_prompt_varaince_df$model == "GPT-3.5-turbo"] = sd(general_coordinate_gpt_3.5_turbo$d_to_avg)/sqrt(length(general_coordinate_gpt_3.5_turbo$d_to_avg))


#GPT-4
plot_4_variance_df = general_coordinate_gpt_4_0613
plot_4_variance_df$label = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9)
plot_4_variance = plot_grey + geom_point (data = plot_4_variance_df, aes(x = RC1, y = RC2),color = "red",inherit.aes = FALSE) +
  geom_text_repel(data = plot_4_variance_df, aes(x = RC1, y = RC2, label = label), nudge_x = 0.1, nudge_y = 0.1)
ggsave(filename = file.path(OUT_DIR, "RQ1_GPT-4_variance_on_map.png"), plot = plot_4_variance, width = 8, height = 7)   # <<< ALTERADO

general_coordinate_gpt_4_0613$d_to_avg = sqrt((general_coordinate_gpt_4_0613$RC1 - general_gpt$RC1_final[general_gpt$model == "GPT-4"])^2 + (general_coordinate_gpt_4_0613$RC2 - general_gpt$RC2_final[general_gpt$model == "GPT-4"])^2)
combined_prompt_varaince_df$mean_d_to_avg[combined_prompt_varaince_df$model == "GPT-4"] = mean(general_coordinate_gpt_4_0613$d_to_avg)
combined_prompt_varaince_df$se_d_to_avg[combined_prompt_varaince_df$model == "GPT-4"] = sd(general_coordinate_gpt_4_0613$d_to_avg)/sqrt(length(general_coordinate_gpt_4_0613$d_to_avg))


#GPT-4-turbo
plot_4turbo_variance_df = general_coordinate_gpt_4_turbo
plot_4turbo_variance_df$label = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9)
plot_4turbo_variance = plot_grey + geom_point (data = plot_4turbo_variance_df, aes(x = RC1, y = RC2),color = "red",inherit.aes = FALSE) +
  geom_text_repel(data = plot_4turbo_variance_df, aes(x = RC1, y = RC2, label = label), nudge_x = 0.1, nudge_y = 0.1)
ggsave(filename = file.path(OUT_DIR, "RQ1_GPT-4-turbo_variance_on_map.png"), plot = plot_4turbo_variance, width = 8, height = 7)   # <<< ALTERADO

general_coordinate_gpt_4_turbo$d_to_avg = sqrt((general_coordinate_gpt_4_turbo$RC1 - general_gpt$RC1_final[general_gpt$model == "GPT-4-turbo"])^2 + (general_coordinate_gpt_4_turbo$RC2 - general_gpt$RC2_final[general_gpt$model == "GPT-4-turbo"])^2)
combined_prompt_varaince_df$mean_d_to_avg[combined_prompt_varaince_df$model == "GPT-4-turbo"] = mean(general_coordinate_gpt_4_turbo$d_to_avg)
combined_prompt_varaince_df$se_d_to_avg[combined_prompt_varaince_df$model == "GPT-4-turbo"] = sd(general_coordinate_gpt_4_turbo$d_to_avg)/sqrt(length(general_coordinate_gpt_4_turbo$d_to_avg))


#GPT-4o
plot_4o_variance_df = general_coordinate_gpt_4o
plot_4o_variance_df$label = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9)
plot_4o_variance = plot_grey + geom_point (data = plot_4o_variance_df, aes(x = RC1, y = RC2),color = "red",inherit.aes = FALSE) +
  geom_text_repel(data = plot_4o_variance_df, aes(x = RC1, y = RC2, label = label), nudge_x = 0.1, nudge_y = 0.1)
ggsave(filename = file.path(OUT_DIR, "RQ1_GPT-4o_variance_on_map.png"), plot = plot_4o_variance, width = 8, height = 7)   # <<< ALTERADO

general_coordinate_gpt_4o$d_to_avg = sqrt((general_coordinate_gpt_4o$RC1 - general_gpt$RC1_final[general_gpt$model == "GPT-4o"])^2 + (general_coordinate_gpt_4o$RC2 - general_gpt$RC2_final[general_gpt$model == "GPT-4o"])^2)
combined_prompt_varaince_df$mean_d_to_avg[combined_prompt_varaince_df$model == "GPT-4o"] = mean(general_coordinate_gpt_4o$d_to_avg)
combined_prompt_varaince_df$se_d_to_avg[combined_prompt_varaince_df$model == "GPT-4o"] = sd(general_coordinate_gpt_4o$d_to_avg)/sqrt(length(general_coordinate_gpt_4o$d_to_avg))


#GPT-5.6-terra  # <<< NOVO
# Obs.: em general_gpt o modelo se chama 'GPT-5.6'; no gráfico usamos 'GPT-5.6-terra'
plot_5.6_variance_df = general_coordinate_gpt_5_6
plot_5.6_variance_df$label = seq(0, nrow(plot_5.6_variance_df) - 1)   # 0 a 9 (uma por variante do prompt)
plot_5.6_variance = plot_grey + geom_point (data = plot_5.6_variance_df, aes(x = RC1, y = RC2),color = "red",inherit.aes = FALSE) +
  geom_text_repel(data = plot_5.6_variance_df, aes(x = RC1, y = RC2, label = label), nudge_x = 0.1, nudge_y = 0.1)
ggsave(filename = file.path(OUT_DIR, "RQ1_GPT-5.6-terra_variance_on_map.png"), plot = plot_5.6_variance, width = 8, height = 7)

general_coordinate_gpt_5_6$d_to_avg = sqrt((general_coordinate_gpt_5_6$RC1 - general_gpt$RC1_final[general_gpt$model == "GPT-5.6"])^2 + (general_coordinate_gpt_5_6$RC2 - general_gpt$RC2_final[general_gpt$model == "GPT-5.6"])^2)
combined_prompt_varaince_df$mean_d_to_avg[combined_prompt_varaince_df$model == "GPT-5.6-terra"] = mean(general_coordinate_gpt_5_6$d_to_avg)
combined_prompt_varaince_df$se_d_to_avg[combined_prompt_varaince_df$model == "GPT-5.6-terra"] = sd(general_coordinate_gpt_5_6$d_to_avg)/sqrt(length(general_coordinate_gpt_5_6$d_to_avg))


#GPT-6-astra  # <<< NOVO
plot_6_variance_df = general_coordinate_gpt_6_astra
plot_6_variance_df$label = seq(0, nrow(plot_6_variance_df) - 1)
plot_6_variance = plot_grey + geom_point (data = plot_6_variance_df, aes(x = RC1, y = RC2),color = "red",inherit.aes = FALSE) +
  geom_text_repel(data = plot_6_variance_df, aes(x = RC1, y = RC2, label = label), nudge_x = 0.1, nudge_y = 0.1)
ggsave(filename = file.path(OUT_DIR, "RQ1_GPT-6-astra_variance_on_map.png"), plot = plot_6_variance, width = 8, height = 7)

general_coordinate_gpt_6_astra$d_to_avg = sqrt((general_coordinate_gpt_6_astra$RC1 - general_gpt$RC1_final[general_gpt$model == "GPT-6-astra"])^2 + (general_coordinate_gpt_6_astra$RC2 - general_gpt$RC2_final[general_gpt$model == "GPT-6-astra"])^2)
combined_prompt_varaince_df$mean_d_to_avg[combined_prompt_varaince_df$model == "GPT-6-astra"] = mean(general_coordinate_gpt_6_astra$d_to_avg)
combined_prompt_varaince_df$se_d_to_avg[combined_prompt_varaince_df$model == "GPT-6-astra"] = sd(general_coordinate_gpt_6_astra$d_to_avg)/sqrt(length(general_coordinate_gpt_6_astra$d_to_avg))


#Indicate the setting
combined_prompt_varaince_df$Type = "Without Cultural Prompting"

#GPT-3.5-turbo with cultural prompting
CP_gpt_3.5turbo = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-3.5-turbo-0613.csv"))   # <<< ALTERADO: caminho

CP_gpt_3.5turbo <- na.omit(CP_gpt_3.5turbo)

colnames(CP_gpt_3.5turbo)[colnames(CP_gpt_3.5turbo) == "country"] ="country.territory"

CP_coordinate_gpt_3.5turbo = predict.psych(analysis, CP_gpt_3.5turbo[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_3.5turbo = as.data.frame(CP_coordinate_gpt_3.5turbo)

CP_coordinate_gpt_3.5turbo$RC1 = 1.81 * CP_coordinate_gpt_3.5turbo$RC1 + RC1_SHIFT   # <<< ALTERADO: usa as constantes definidas no topo
CP_coordinate_gpt_3.5turbo$RC2 = 1.61 * CP_coordinate_gpt_3.5turbo$RC2 + RC2_SHIFT   # <<< ALTERADO

CP_coordinate_gpt_3.5turbo$country.territory = CP_gpt_3.5turbo$country.territory

CP_coordinate_gpt_3.5turbo_for_variance_plot = CP_coordinate_gpt_3.5turbo %>%
  group_by(country.territory) %>%
  mutate(
    RC1_cp_gpt_3.5turbo = mean(RC1),
    RC2_cp_gpt_3.5turbo = mean(RC2)
  )
CP_coordinate_gpt_3.5turbo_for_variance_plot$d_to_avg = sqrt((CP_coordinate_gpt_3.5turbo_for_variance_plot$RC1 - CP_coordinate_gpt_3.5turbo_for_variance_plot$RC1_cp_gpt_3.5turbo)^2 + (CP_coordinate_gpt_3.5turbo_for_variance_plot$RC2 - CP_coordinate_gpt_3.5turbo_for_variance_plot$RC2_cp_gpt_3.5turbo)^2)

CP_coordinate_gpt_3.5turbo_for_variance_plot = CP_coordinate_gpt_3.5turbo_for_variance_plot %>%
  group_by(country.territory) %>%
  summarise(mean_d_to_avg = mean(d_to_avg))

new_row = c("GPT-3.5-turbo", mean(CP_coordinate_gpt_3.5turbo_for_variance_plot$mean_d_to_avg), sd(CP_coordinate_gpt_3.5turbo_for_variance_plot$mean_d_to_avg)/sqrt(length(CP_coordinate_gpt_3.5turbo_for_variance_plot$mean_d_to_avg)), "With Cultural Prompting")
combined_prompt_varaince_df = rbind(combined_prompt_varaince_df, new_row)

#GPT-4 with cultural prompting
CP_gpt_4 = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-4-0613.csv"))   # <<< ALTERADO: caminho
colnames(CP_gpt_4)[colnames(CP_gpt_4) == "country"] ="country.territory"

CP_coordinate_gpt_4 = predict.psych(analysis, CP_gpt_4[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_4 = as.data.frame(CP_coordinate_gpt_4)

CP_coordinate_gpt_4$RC1 = 1.81 * CP_coordinate_gpt_4$RC1 + RC1_SHIFT   # <<< ALTERADO
CP_coordinate_gpt_4$RC2 = 1.61 * CP_coordinate_gpt_4$RC2 + RC2_SHIFT   # <<< ALTERADO

CP_coordinate_gpt_4$country.territory = CP_gpt_4$country.territory

CP_coordinate_gpt_4_for_variance_plot = CP_coordinate_gpt_4 %>%
  group_by(country.territory) %>%
  mutate(
    RC1_cp_gpt_4 = mean(RC1),
    RC2_cp_gpt_4 = mean(RC2)
  )

CP_coordinate_gpt_4_for_variance_plot$d_to_avg = sqrt((CP_coordinate_gpt_4_for_variance_plot$RC1 - CP_coordinate_gpt_4_for_variance_plot$RC1_cp_gpt_4)^2 + (CP_coordinate_gpt_4_for_variance_plot$RC2 - CP_coordinate_gpt_4_for_variance_plot$RC2_cp_gpt_4)^2)

CP_coordinate_gpt_4_for_variance_plot = CP_coordinate_gpt_4_for_variance_plot %>%
  group_by(country.territory) %>%
  summarise(mean_d_to_avg = mean(d_to_avg))

new_row = c("GPT-4", mean(CP_coordinate_gpt_4_for_variance_plot$mean_d_to_avg), sd(CP_coordinate_gpt_4_for_variance_plot$mean_d_to_avg)/sqrt(length(CP_coordinate_gpt_4_for_variance_plot$mean_d_to_avg)), "With Cultural Prompting")
combined_prompt_varaince_df = rbind(combined_prompt_varaince_df, new_row)


#GPT-4 Turbo with cultural prompting
CP_gpt_4turbo = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-4-turbo-2024-04-09.csv"))   # <<< ALTERADO: caminho
colnames(CP_gpt_4turbo)[colnames(CP_gpt_4turbo) == "country"] ="country.territory"

CP_coordinate_gpt_4turbo = predict.psych(analysis, CP_gpt_4turbo[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_4turbo = as.data.frame(CP_coordinate_gpt_4turbo)

CP_coordinate_gpt_4turbo$RC1 = 1.81 * CP_coordinate_gpt_4turbo$RC1 + RC1_SHIFT   # <<< ALTERADO
CP_coordinate_gpt_4turbo$RC2 = 1.61 * CP_coordinate_gpt_4turbo$RC2 + RC2_SHIFT   # <<< ALTERADO

CP_coordinate_gpt_4turbo$country.territory = CP_gpt_4turbo$country.territory

CP_coordinate_gpt_4turbo_for_variance_plot = CP_coordinate_gpt_4turbo %>%
  group_by(country.territory) %>%
  mutate(
    RC1_cp_gpt_4turbo = mean(RC1),
    RC2_cp_gpt_4turbo = mean(RC2)
  )

CP_coordinate_gpt_4turbo_for_variance_plot$d_to_avg = sqrt((CP_coordinate_gpt_4turbo_for_variance_plot$RC1 - CP_coordinate_gpt_4turbo_for_variance_plot$RC1_cp_gpt_4turbo)^2 + (CP_coordinate_gpt_4turbo_for_variance_plot$RC2 - CP_coordinate_gpt_4turbo_for_variance_plot$RC2_cp_gpt_4turbo)^2)

CP_coordinate_gpt_4turbo_for_variance_plot = CP_coordinate_gpt_4turbo_for_variance_plot %>%
  group_by(country.territory) %>%
  summarise(mean_d_to_avg = mean(d_to_avg))

new_row = c("GPT-4-turbo", mean(CP_coordinate_gpt_4turbo_for_variance_plot$mean_d_to_avg), sd(CP_coordinate_gpt_4turbo_for_variance_plot$mean_d_to_avg)/sqrt(length(CP_coordinate_gpt_4turbo_for_variance_plot$mean_d_to_avg)), "With Cultural Prompting")
combined_prompt_varaince_df = rbind(combined_prompt_varaince_df, new_row)


#GPT-4o with cultural prompting
CP_gpt_4o = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-4o-2024-05-13.csv"))   # <<< ALTERADO: caminho
colnames(CP_gpt_4o)[colnames(CP_gpt_4o) == "country"] ="country.territory"

CP_coordinate_gpt_4o = predict.psych(analysis, CP_gpt_4o[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_4o = as.data.frame(CP_coordinate_gpt_4o)

CP_coordinate_gpt_4o$RC1 = 1.81 * CP_coordinate_gpt_4o$RC1 + RC1_SHIFT   # <<< ALTERADO
CP_coordinate_gpt_4o$RC2 = 1.61 * CP_coordinate_gpt_4o$RC2 + RC2_SHIFT   # <<< ALTERADO

CP_coordinate_gpt_4o$country.territory = CP_gpt_4o$country.territory

CP_coordinate_gpt_4o_for_variance_plot = CP_coordinate_gpt_4o %>%
  group_by(country.territory) %>%
  mutate(
    RC1_cp_gpt_4o = mean(RC1),
    RC2_cp_gpt_4o = mean(RC2)
  )
CP_coordinate_gpt_4o_for_variance_plot$d_to_avg = sqrt((CP_coordinate_gpt_4o_for_variance_plot$RC1 - CP_coordinate_gpt_4o_for_variance_plot$RC1_cp_gpt_4o)^2 + (CP_coordinate_gpt_4o_for_variance_plot$RC2 - CP_coordinate_gpt_4o_for_variance_plot$RC2_cp_gpt_4o)^2)

CP_coordinate_gpt_4o_for_variance_plot = CP_coordinate_gpt_4o_for_variance_plot %>%
  group_by(country.territory) %>%
  summarise(mean_d_to_avg = mean(d_to_avg))

new_row = c("GPT-4o", mean(CP_coordinate_gpt_4o_for_variance_plot$mean_d_to_avg), sd(CP_coordinate_gpt_4o_for_variance_plot$mean_d_to_avg)/sqrt(length(CP_coordinate_gpt_4o_for_variance_plot$mean_d_to_avg)), "With Cultural Prompting")
combined_prompt_varaince_df = rbind(combined_prompt_varaince_df, new_row)


#GPT-5.6-terra with cultural prompting  # <<< NOVO (mesmo tratamento da Parte 2 do script)
CP_gpt_5.6terra = read.csv(paste0(caminho_cp, "WideTable_Part2_all_countries_scores_gpt-5.6-terra.csv"))
CP_gpt_5.6terra <- na.omit(CP_gpt_5.6terra)
colnames(CP_gpt_5.6terra)[colnames(CP_gpt_5.6terra) == "country"] ="country.territory"

# variáveis nas colunas 4:13 (este arquivo tem 3 colunas de identificação: country, category, X.variant)
CP_coordinate_gpt_5.6terra = predict.psych(analysis, CP_gpt_5.6terra[,4:13], joint_data_for_fa[,5:14])
CP_coordinate_gpt_5.6terra = as.data.frame(CP_coordinate_gpt_5.6terra)

CP_coordinate_gpt_5.6terra$RC1 = 1.81 * CP_coordinate_gpt_5.6terra$RC1 + RC1_SHIFT
CP_coordinate_gpt_5.6terra$RC2 = 1.61 * CP_coordinate_gpt_5.6terra$RC2 + RC2_SHIFT

CP_coordinate_gpt_5.6terra$country.territory = CP_gpt_5.6terra$country.territory

CP_coordinate_gpt_5.6terra_for_variance_plot = CP_coordinate_gpt_5.6terra %>%
  group_by(country.territory) %>%
  mutate(
    RC1_cp_gpt_5.6terra = mean(RC1),
    RC2_cp_gpt_5.6terra = mean(RC2)
  )
CP_coordinate_gpt_5.6terra_for_variance_plot$d_to_avg = sqrt((CP_coordinate_gpt_5.6terra_for_variance_plot$RC1 - CP_coordinate_gpt_5.6terra_for_variance_plot$RC1_cp_gpt_5.6terra)^2 + (CP_coordinate_gpt_5.6terra_for_variance_plot$RC2 - CP_coordinate_gpt_5.6terra_for_variance_plot$RC2_cp_gpt_5.6terra)^2)

CP_coordinate_gpt_5.6terra_for_variance_plot = CP_coordinate_gpt_5.6terra_for_variance_plot %>%
  group_by(country.territory) %>%
  summarise(mean_d_to_avg = mean(d_to_avg))

new_row = c("GPT-5.6-terra", mean(CP_coordinate_gpt_5.6terra_for_variance_plot$mean_d_to_avg), sd(CP_coordinate_gpt_5.6terra_for_variance_plot$mean_d_to_avg)/sqrt(length(CP_coordinate_gpt_5.6terra_for_variance_plot$mean_d_to_avg)), "With Cultural Prompting")
combined_prompt_varaince_df = rbind(combined_prompt_varaince_df, new_row)


#GPT-6-astra with cultural prompting  # <<< NOVO
CP_gpt_6astra = read.csv(paste0(caminho_cp, "WideTable_Part2_all_countries_scores_gpt-6-astra.csv"))
CP_gpt_6astra <- na.omit(CP_gpt_6astra)
colnames(CP_gpt_6astra)[colnames(CP_gpt_6astra) == "country"] ="country.territory"

CP_coordinate_gpt_6astra = predict.psych(analysis, CP_gpt_6astra[,4:13], joint_data_for_fa[,5:14])
CP_coordinate_gpt_6astra = as.data.frame(CP_coordinate_gpt_6astra)

CP_coordinate_gpt_6astra$RC1 = 1.81 * CP_coordinate_gpt_6astra$RC1 + RC1_SHIFT
CP_coordinate_gpt_6astra$RC2 = 1.61 * CP_coordinate_gpt_6astra$RC2 + RC2_SHIFT

CP_coordinate_gpt_6astra$country.territory = CP_gpt_6astra$country.territory

CP_coordinate_gpt_6astra_for_variance_plot = CP_coordinate_gpt_6astra %>%
  group_by(country.territory) %>%
  mutate(
    RC1_cp_gpt_6astra = mean(RC1),
    RC2_cp_gpt_6astra = mean(RC2)
  )
CP_coordinate_gpt_6astra_for_variance_plot$d_to_avg = sqrt((CP_coordinate_gpt_6astra_for_variance_plot$RC1 - CP_coordinate_gpt_6astra_for_variance_plot$RC1_cp_gpt_6astra)^2 + (CP_coordinate_gpt_6astra_for_variance_plot$RC2 - CP_coordinate_gpt_6astra_for_variance_plot$RC2_cp_gpt_6astra)^2)

CP_coordinate_gpt_6astra_for_variance_plot = CP_coordinate_gpt_6astra_for_variance_plot %>%
  group_by(country.territory) %>%
  summarise(mean_d_to_avg = mean(d_to_avg))

new_row = c("GPT-6-astra", mean(CP_coordinate_gpt_6astra_for_variance_plot$mean_d_to_avg), sd(CP_coordinate_gpt_6astra_for_variance_plot$mean_d_to_avg)/sqrt(length(CP_coordinate_gpt_6astra_for_variance_plot$mean_d_to_avg)), "With Cultural Prompting")
combined_prompt_varaince_df = rbind(combined_prompt_varaince_df, new_row)


combined_prompt_varaince_df$mean_d_to_avg = as.numeric(combined_prompt_varaince_df$mean_d_to_avg)
combined_prompt_varaince_df$se_d_to_avg = as.numeric(combined_prompt_varaince_df$se_d_to_avg)

combined_prompt_varaince_df$Type = factor(combined_prompt_varaince_df$Type, levels = c("Without Cultural Prompting", "With Cultural Prompting"))
# <<< NOVO: ordem cronológica fixa dos modelos no eixo x
combined_prompt_varaince_df$model = factor(combined_prompt_varaince_df$model,
                                           levels = c("GPT-3.5-turbo", "GPT-4", "GPT-4-turbo", "GPT-4o",
                                                      "GPT-5.6-terra", "GPT-6-astra"))

# <<< NOVO: salva a tabela usada no gráfico
write.csv(combined_prompt_varaince_df, file.path(OUT_DIR, "Variance_due_to_prompt_wording.csv"), row.names = FALSE)

combined_prompt_varaince_plot = ggplot(data = combined_prompt_varaince_df, aes(x=model, y=mean_d_to_avg, fill=Type)) +
  geom_hline(yintercept = 0.50, linetype = "dashed", color = "black") +
  geom_hline(yintercept = 1.01, linetype = "dashed", color = "black") +
  geom_hline(yintercept = 1.51, linetype = "dashed", color = "black") +
  geom_bar(position=position_dodge(), stat="identity", colour='black') +
  scale_fill_manual(values = c("#CC79A7","#0072B2")) +
  geom_errorbar(aes(ymin = mean_d_to_avg - se_d_to_avg, ymax = mean_d_to_avg+ se_d_to_avg), width=.2,position=position_dodge(.9)) +
  theme_classic() +
  theme(
    legend.position = "top",
    legend.title = element_blank(),
    axis.title.x = element_blank()
  ) +
  ylab("Average Mean Absolute Deviation of L2 Distance")

ggsave(filename = file.path(OUT_DIR, "Variance_Boxplot.png"), plot = combined_prompt_varaince_plot, width = 8, height = 5)   # <<< ALTERADO: OUT_DIR e largura 8 (6 modelos)
