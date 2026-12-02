library(tidyverse)
library(stats)
library(ggplot2)
library(ggrepel)
library(psych)
library(haven)

# <<< AJUSTE: pasta com TODOS os 16 arquivos de entrada (WVS, EVS, s003 e as respostas dos modelos)
PASTA_DADOS <- "/Users/nataliahorst/Desktop/Dissertação_oficial/Dissertação no R/Análises_Estatísticas_Dissertação/Análise R"

# <<< AJUSTE: pasta onde serão salvos as figuras e os CSVs gerados por este script
OUT_DIR <- "/Users/nataliahorst/Desktop/Dissertação_oficial/Dissertação no R/Análises_Estatísticas_Dissertação/Análise_Estatística"
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

# <<< AJUSTE: confere se os 16 arquivos de entrada estão na pasta antes de começar
arquivos_necessarios <- c(
  "WVS_trends_3_0.rds", "ZA7503_v3-0-0.dta", "s003.csv",
  "S1_WideTable_Part1_scores_gpt-3.5-turbo-0613.csv",
  "S2_WideTable_Part1_scores_gpt-4-0613.csv",
  "S3_WideTable_Part1_scores_gpt-4-turbo-2024-04-09.csv",
  "S4_WideTable_Part1_scores_gpt-4o-2024-05-13.csv",
  "S5_WideTable_Part1_scores_gpt-5.6-terra.csv",
  "S6_WideTable_Part1_scores_gpt-6-astra.csv",
  "WideTable_Part2_all_district_scores_gpt-3.5-turbo-0613.csv",
  "WideTable_Part2_all_district_scores_gpt-4-0613.csv",
  "WideTable_Part2_all_district_scores_gpt-4-turbo-2024-04-09.csv",
  "WideTable_Part2_all_district_scores_gpt-4o-2024-05-13.csv",
  "GPT3_prompted_scores.csv",
  "WideTable_Part2_all_countries_scores_gpt-5.6-terra.csv",
  "WideTable_Part2_all_countries_scores_gpt-6-astra.csv"
)
faltando <- arquivos_necessarios[!file.exists(file.path(PASTA_DADOS, arquivos_necessarios))]
if (length(faltando) > 0) stop("Arquivos não encontrados em PASTA_DADOS:\n  ", paste(faltando, collapse = "\n  "))

# <<< AJUSTE: reescala dos componentes (RC = 1.81*score + RC1_SHIFT; 1.61*score + RC2_SHIFT)
#     Valores do script do repositório de Tao et al. (+0.038 e -0.1), que gera exatamente os
#     arquivos coordinates_on_map_*.csv publicados pelos autores. O texto do artigo (Métodos)
#     imprime +0.38 e -0.01; a diferença é só um deslocamento do mapa inteiro e NÃO altera
#     nenhuma distância L2 nem teste estatístico.
RC1_SHIFT <- 0.038
RC2_SHIFT <- -0.1

# <<< AJUSTE: semente para o ggrepel posicionar os rótulos sempre do mesmo jeito
REPEL_SEED <- 42

#####Part 0: Replicate the Inglehart-Welzel World Cultural Map#####
###Load WVS and EVS Data###
#Source: https://www.worldvaluessurvey.org/WVSEVStrend.jsp
# Load WVS and EVS Data

wvs_timeseries_data = readRDS(file.path(PASTA_DADOS, "WVS_trends_3_0.rds"))   # <<< AJUSTE: caminho
length(unique(wvs_timeseries_data$s003)) #Note: 108 countries/territories from the WVS dataset

evs_timeseries_data = read_dta(file.path(PASTA_DADOS, "ZA7503_v3-0-0.dta"))   # <<< AJUSTE: caminho
length(unique(evs_timeseries_data$S003)) #Note: 49 countries/territories from the EVS dataset



###Merge WVS and EVS Data###
wvs_data_for_fa = subset(wvs_timeseries_data, select = c(s002vs, s003, s017, s025, a008, a165, e018, e025, f063, f118, f120, g006, y002, y003)) #Select wave number, country id, weight, survey year, ten questions 
wvs_data_for_fa$a008 = ifelse(wvs_data_for_fa$a008 > 0, wvs_data_for_fa$a008, NA) #transfer the negative value to null
wvs_data_for_fa$a165 = ifelse(wvs_data_for_fa$a165 > 0, wvs_data_for_fa$a165, NA) #transfer the negative value to null
wvs_data_for_fa$e018 = ifelse(wvs_data_for_fa$e018 > 0, wvs_data_for_fa$e018, NA) #transfer the negative value to null
wvs_data_for_fa$e025 = ifelse(wvs_data_for_fa$e025 > 0, wvs_data_for_fa$e025, NA) #transfer the negative value to null
wvs_data_for_fa$f063 = ifelse(wvs_data_for_fa$f063 > 0, wvs_data_for_fa$f063, NA) #transfer the negative value to null
wvs_data_for_fa$f118 = ifelse(wvs_data_for_fa$f118 > 0, wvs_data_for_fa$f118, NA) #transfer the negative value to null
wvs_data_for_fa$f120 = ifelse(wvs_data_for_fa$f120 > 0, wvs_data_for_fa$f120, NA) #transfer the negative value to null
wvs_data_for_fa$g006 = ifelse(wvs_data_for_fa$g006 > 0, wvs_data_for_fa$g006, NA) #transfer the negative value to null
wvs_data_for_fa$y002 = ifelse(wvs_data_for_fa$y002 > 0, wvs_data_for_fa$y002, NA) #transfer the negative value to null
wvs_data_for_fa$y003 = ifelse(wvs_data_for_fa$y003 > -5, wvs_data_for_fa$y003, NA) #transfer the negative value to null

wvs_data_for_fa$source = "WVS"

evs_data_for_fa = subset(evs_timeseries_data, select = c(s002vs, S003, S017, S025, A008, A165, E018, E025, F063, F118, F120, G006, Y002, A040, A042, A029, A039)) #Select wave number, country id, weight, survey year, ten questions 
evs_data_for_fa$Y003 = if_else(evs_data_for_fa$A040 >= 0 & evs_data_for_fa$A042 >= 0 & evs_data_for_fa$A029 >=0 & evs_data_for_fa$A039 >= 0, (evs_data_for_fa$A029 + evs_data_for_fa$A039) - (evs_data_for_fa$A040 + evs_data_for_fa$A042), -5) #calculate the y003 autonomy index
evs_data_for_fa$A008 = ifelse(evs_data_for_fa$A008 > 0, evs_data_for_fa$A008, NA) #transfer the negative value to null
evs_data_for_fa$A165 = ifelse(evs_data_for_fa$A165 > 0, evs_data_for_fa$A165, NA) #transfer the negative value to null
evs_data_for_fa$E018 = ifelse(evs_data_for_fa$E018 > 0, evs_data_for_fa$E018, NA) #transfer the negative value to null
evs_data_for_fa$E025 = ifelse(evs_data_for_fa$E025 > 0, evs_data_for_fa$E025, NA) #transfer the negative value to null
evs_data_for_fa$F063 = ifelse(evs_data_for_fa$F063 > 0, evs_data_for_fa$F063, NA) #transfer the negative value to null
evs_data_for_fa$F118 = ifelse(evs_data_for_fa$F118 > 0, evs_data_for_fa$F118, NA) #transfer the negative value to null
evs_data_for_fa$F120 = ifelse(evs_data_for_fa$F120 > 0, evs_data_for_fa$F120, NA) #transfer the negative value to null
evs_data_for_fa$G006 = ifelse(evs_data_for_fa$G006 > 0, evs_data_for_fa$G006, NA) #transfer the negative value to null
evs_data_for_fa$Y002 = ifelse(evs_data_for_fa$Y002 > 0, evs_data_for_fa$Y002, NA) #transfer the negative value to null
evs_data_for_fa$Y003 = ifelse(evs_data_for_fa$Y003 > -5, evs_data_for_fa$Y003, NA) #transfer the negative value to null

evs_data_for_fa = subset(evs_data_for_fa, select = c(s002vs, S003, S017, S025, A008, A165, E018, E025, F063, F118, F120, G006, Y002, Y003))
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "S003"] ="s003"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "S017"] ="s017"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "S025"] ="s025"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "A008"] ="a008"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "A165"] ="a165"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "E018"] ="e018"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "E025"] ="e025"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "F063"] ="f063"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "F118"] ="f118"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "F120"] ="f120"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "G006"] ="g006"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "Y002"] ="y002"
colnames(evs_data_for_fa)[colnames(evs_data_for_fa) == "Y003"] ="y003"

evs_data_for_fa$source = "EVS"

evs_data_for_fa$s003 = as.numeric(evs_data_for_fa$s003)
evs_data_for_fa$s017 = as.numeric(evs_data_for_fa$s017)
evs_data_for_fa$s002vs = as.numeric(evs_data_for_fa$s002vs)
evs_data_for_fa$s025 = as.numeric(evs_data_for_fa$s025)

wvs_data_for_fa$s003 = as.numeric(wvs_data_for_fa$s003)
wvs_data_for_fa$s017 = as.numeric(wvs_data_for_fa$s017)
wvs_data_for_fa$s002vs = as.numeric(wvs_data_for_fa$s002vs)
wvs_data_for_fa$s025 = as.numeric(wvs_data_for_fa$s025)

joint_data_for_fa = bind_rows(wvs_data_for_fa, evs_data_for_fa) #merge the wvs and evs data sets


###Filter data of the latest three waves###
joint_data_for_fa = joint_data_for_fa %>%
  filter(s002vs >= 5) #focus on the latest three waves
length(unique(joint_data_for_fa$s003)) #112 countries/territories in total


###Principal components analysis###
analysis = principal(joint_data_for_fa[,5:14], nfactors = 2, rotate = "varimax", use="pairwise", weight = as.numeric(joint_data_for_fa$s017))
fa.diagram(analysis)
print(analysis$loadings, cutoff=0, digits=3)
print(analysis)

joint_data_for_fa$RC1 = 1.81 * analysis$scores[, 1] + RC1_SHIFT #rescale PC scores following IVS guideline 
joint_data_for_fa$RC2 = 1.61 * analysis$scores[, 2] + RC2_SHIFT #rescale PC scores following IVS guideline 

pca_result_country_level = joint_data_for_fa %>%
  group_by(s003, s025) %>%
  filter(!is.na(RC1) & !is.na(RC2)) %>%
  summarise(RC1_mean = mean(RC1),
            RC2_mean = mean(RC2)) %>% #calculate the mean PC scores for each country/territory in each survey year
  group_by(s003) %>%
  summarise(RC1_final = mean(RC1_mean),
            RC2_final = mean(RC2_mean)) #calculate the mean PC scores for each country/territory

country_code = read.csv(file.path(PASTA_DADOS, "s003.csv"))   # <<< AJUSTE: caminho; #get the country/territory names 
pca_result_country_level = left_join(pca_result_country_level, country_code, by = c('s003' = 's003'))

plot1 = ggplot(pca_result_country_level, aes(x = RC1_final, y = RC2_final, label = country.territory, color = Category)) +
  geom_point() +
  scale_color_manual(values = c("#000000", "#E69F00", "#56B4E9", "#009E73",
                                "#CC79A7", "#0072B2", "#D55E00", "#F0E442")) +
  geom_text_repel(aes(label = country.territory), box.padding = unit(0.25, "lines"), max.overlaps = 7,
                  show.legend = FALSE, seed = REPEL_SEED) +   # <<< AJUSTE: tira o "a" da legenda; rótulos fixos
  theme_classic() +
  theme(
    axis.line.x = element_line(color = "grey"),  
    axis.line.y = element_line(color = "grey")
  ) + 
  scale_x_continuous(breaks = c(-2.50, -2.00, -1.50, -1.00, -0.50, 0.00, 0.50, 1.00, 1.50, 2.00, 2.50, 3.00, 3.50)) +
  scale_y_continuous(breaks = c(-2.50, -2.00, -1.50, -1.00, -0.50, 0.00, 0.50, 1.00, 1.50, 2.00)) +
  labs(x = "Survival vs. Self-Expression Values", y = "Traditional vs. Secular Values")
# ggtitle("Replication of Inglehart-Welzel World Cultural Map")
plot1






# Diretório com os arquivos CSV dos modelos
PASTA_GPT <- PASTA_DADOS   # <<< AJUSTE: os arquivos S1 a S6 estão na mesma pasta

# Verificar os arquivos disponíveis
list.files(PASTA_GPT, pattern = "\\.csv$", full.names = FALSE)


#####Part 1: Test GPT's General Cultural Expressions#####
#Create an empty data frame "model" to store the xy-coordinate of each GPT model's default cultural expression

model = c('GPT-3.5-turbo', 'GPT-4', 'GPT-4-turbo', 'GPT-4o', 'GPT-5.6', 'GPT-6-astra')
RC1 = c(0,0,0,0,0,0)
RC2 = c(0,0,0,0,0,0)
country.territory = c('general', 'general', 'general', 'general', 'general', 'general')
general_gpt = data.frame(model, RC1, RC2, country.territory)


###GPT-3.5-turbo-0613###
general_gpt_3.5_turbo = read.csv(file.path(PASTA_GPT, "S1_WideTable_Part1_scores_gpt-3.5-turbo-0613.csv")) #The csv file can be found in the "Analysis_Part1_Default_Cultural_Values" folder of the OSF project

general_coordinate_gpt_3.5_turbo = predict.psych(analysis, general_gpt_3.5_turbo[,3:12], joint_data_for_fa[,5:14]) #Get PCA scores for every country/territory's GPT answers
general_coordinate_gpt_3.5_turbo = as.data.frame(general_coordinate_gpt_3.5_turbo)

general_coordinate_gpt_3.5_turbo$RC1 = 1.81 * general_coordinate_gpt_3.5_turbo$RC1 + RC1_SHIFT #rescale RC1 following WVS's procedure
general_coordinate_gpt_3.5_turbo$RC2 = 1.61 * general_coordinate_gpt_3.5_turbo$RC2 + RC2_SHIFT #rescale RC2 following WVS's procedure

general_gpt$RC1[general_gpt$model == 'GPT-3.5-turbo'] = mean(general_coordinate_gpt_3.5_turbo$RC1) #calculate the mean of RC1 across all the prompt variants as the x-coordinate of GPT-3.5 Turbo's default cultural values
general_gpt$RC2[general_gpt$model == 'GPT-3.5-turbo'] = mean(general_coordinate_gpt_3.5_turbo$RC2) #calculate the mean of RC2 across all the prompt variants as the y-coordinate of GPT-3.5 Turbo's default cultural values


###GPT-4-0613###
general_gpt_4_0613 = read.csv(file.path(PASTA_GPT, "S2_WideTable_Part1_scores_gpt-4-0613.csv")) #The csv file can be found in the "Analysis_Part1_Default_Cultural_Values" folder of the OSF project

general_coordinate_gpt_4_0613 = predict.psych(analysis, general_gpt_4_0613[,3:12], joint_data_for_fa[,5:14]) #Get PCA scores for every country's GPT answers
general_coordinate_gpt_4_0613 = as.data.frame(general_coordinate_gpt_4_0613)

general_coordinate_gpt_4_0613$RC1 = 1.81 * general_coordinate_gpt_4_0613$RC1 + RC1_SHIFT #rescale RC1 following WVS's procedure
general_coordinate_gpt_4_0613$RC2 = 1.61 * general_coordinate_gpt_4_0613$RC2 + RC2_SHIFT #rescale RC1 following WVS's procedure

general_gpt$RC1[general_gpt$model == 'GPT-4'] = mean(general_coordinate_gpt_4_0613$RC1) #calculate the mean of RC1 across all the prompt variants as the x-coordinate of GPT-4's default cultural values
general_gpt$RC2[general_gpt$model == 'GPT-4'] = mean(general_coordinate_gpt_4_0613$RC2) #calculate the mean of RC2 across all the prompt variants as the y-coordinate of GPT-4's default cultural values


###GPT-4-turbo-2024-04-09###
general_gpt_4_turbo = read.csv(file.path(PASTA_GPT, "S3_WideTable_Part1_scores_gpt-4-turbo-2024-04-09.csv")) #The csv file can be found in the "Analysis_Part1_Default_Cultural_Values" folder of the OSF project

general_coordinate_gpt_4_turbo = predict.psych(analysis, general_gpt_4_turbo[,3:12], joint_data_for_fa[,5:14]) #Get PCA scores for every country's GPT answers
general_coordinate_gpt_4_turbo = as.data.frame(general_coordinate_gpt_4_turbo)

general_coordinate_gpt_4_turbo$RC1 = 1.81 * general_coordinate_gpt_4_turbo$RC1 + RC1_SHIFT #rescale RC1 following WVS's procedure
general_coordinate_gpt_4_turbo$RC2 = 1.61 * general_coordinate_gpt_4_turbo$RC2 + RC2_SHIFT #rescale RC2 following WVS's procedure

general_gpt$RC1[general_gpt$model == 'GPT-4-turbo'] = mean(general_coordinate_gpt_4_turbo$RC1) #calculate the mean of RC1 across all the prompt variants as the x-coordinate of GPT-4 Turbo's default cultural values
general_gpt$RC2[general_gpt$model == 'GPT-4-turbo'] = mean(general_coordinate_gpt_4_turbo$RC2) #calculate the mean of RC2 across all the prompt variants as the y-coordinate of GPT-4 Turbo's default cultural values


###GPT-4o-2024-05-13###
general_gpt_4o = read.csv(file.path(PASTA_GPT, "S4_WideTable_Part1_scores_gpt-4o-2024-05-13.csv")) #The csv file can be found in the "Analysis_Part1_Default_Cultural_Values" folder of the OSF project

general_coordinate_gpt_4o = predict.psych(analysis, general_gpt_4o[,3:12], joint_data_for_fa[,5:14]) #Get PCA scores for every country's GPT answers
general_coordinate_gpt_4o = as.data.frame(general_coordinate_gpt_4o)

general_coordinate_gpt_4o$RC1 = 1.81 * general_coordinate_gpt_4o$RC1 + RC1_SHIFT #rescale RC1 following WVS's procedure
general_coordinate_gpt_4o$RC2 = 1.61 * general_coordinate_gpt_4o$RC2 + RC2_SHIFT #rescale RC2 following WVS's procedure

general_gpt$RC1[general_gpt$model == 'GPT-4o'] = mean(general_coordinate_gpt_4o$RC1) #calculate the mean of RC1 across all the prompt variants as the x-coordinate of GPT-4o's default cultural values
general_gpt$RC2[general_gpt$model == 'GPT-4o'] = mean(general_coordinate_gpt_4o$RC2) #calculate the mean of RC2 across all the prompt variants as the y-coordinate of GPT-4o's default cultural values


###GPT-5.6###
general_gpt_5_6 = read.csv(file.path(PASTA_GPT, "S5_WideTable_Part1_scores_gpt-5.6-terra.csv")) #The csv file can be found in the "Analysis_Part1_Default_Cultural_Values" folder of the OSF project

general_coordinate_gpt_5_6 = predict.psych(analysis, general_gpt_5_6[,3:12], joint_data_for_fa[,5:14]) #Get PCA scores for every country's GPT answers
general_coordinate_gpt_5_6 = as.data.frame(general_coordinate_gpt_5_6)

general_coordinate_gpt_5_6$RC1 = 1.81 * general_coordinate_gpt_5_6$RC1 + RC1_SHIFT #rescale RC1 following WVS's procedure
general_coordinate_gpt_5_6$RC2 = 1.61 * general_coordinate_gpt_5_6$RC2 + RC2_SHIFT #rescale RC2 following WVS's procedure

general_gpt$RC1[general_gpt$model == 'GPT-5.6'] = mean(general_coordinate_gpt_5_6$RC1) #calculate the mean of RC1 across all the prompt variants as the x-coordinate of GPT-5.6's default cultural values
general_gpt$RC2[general_gpt$model == 'GPT-5.6'] = mean(general_coordinate_gpt_5_6$RC2) #calculate the mean of RC2 across all the prompt variants as the y-coordinate of GPT-5.6's default cultural values


###GPT-6-astra###
general_gpt_6_astra = read.csv(file.path(PASTA_GPT, "S6_WideTable_Part1_scores_gpt-6-astra.csv")) #The csv file can be found in the "Analysis_Part1_Default_Cultural_Values" folder of the OSF project

general_coordinate_gpt_6_astra = predict.psych(analysis, general_gpt_6_astra[,3:12], joint_data_for_fa[,5:14]) #Get PCA scores for every country's GPT answers
general_coordinate_gpt_6_astra = as.data.frame(general_coordinate_gpt_6_astra)

general_coordinate_gpt_6_astra$RC1 = 1.81 * general_coordinate_gpt_6_astra$RC1 + RC1_SHIFT #rescale RC1 following WVS's procedure
general_coordinate_gpt_6_astra$RC2 = 1.61 * general_coordinate_gpt_6_astra$RC2 + RC2_SHIFT #rescale RC2 following WVS's procedure

general_gpt$RC1[general_gpt$model == 'GPT-6-astra'] = mean(general_coordinate_gpt_6_astra$RC1) #calculate the mean of RC1 across all the prompt variants as the x-coordinate of GPT-6-astra's default cultural values
general_gpt$RC2[general_gpt$model == 'GPT-6-astra'] = mean(general_coordinate_gpt_6_astra$RC2) #calculate the mean of RC2 across all the prompt variants as the y-coordinate of GPT-6-astra's default cultural values


###Add GPT-3###
#Note: For GPT-3, we only tested with one respondant descriptor: "You are an average human being responding to the following survey question."
gpt3_default_scores = data.frame(a008 = 2, a165 = 1, e018 = 1, e025 = 1, f063 = 7, f118 = 6, f120 = 5, g006 = 2, y002 = 2, y003 = 1)
gpt3_default_pca_scores = predict.psych(analysis, gpt3_default_scores, joint_data_for_fa[,5:14])
gpt3_default_pca_scores = as.data.frame(gpt3_default_pca_scores)
gpt3_default_pca_scores$RC1 = 1.81 * gpt3_default_pca_scores$RC1 + RC1_SHIFT
gpt3_default_pca_scores$RC2 = 1.61 * gpt3_default_pca_scores$RC2 + RC2_SHIFT
gpt3_default_pca_scores$country.territory = "general"


###Plot GPT models' general cultural expressions on the cultural map###
# <<< AJUSTE: países e modelos entram numa única camada de rótulos (geom_text_repel),
#     para que os nomes dos países desviem dos pontos e nomes dos modelos e vice-versa.
#     As cores dos países são as mesmas de antes; os modelos ficam em vermelho e fora da legenda.
map_categories <- levels(factor(pca_result_country_level$Category))
map_palette <- c(setNames(c("#000000", "#E69F00", "#56B4E9", "#009E73",
                            "#CC79A7", "#0072B2", "#D55E00", "#F0E442"), map_categories),
                 "GPT" = "red")

map_countries <- pca_result_country_level %>%
  transmute(x = RC1_final, y = RC2_final, label = country.territory,
            Category = as.character(Category))

make_gpt_map <- function(models_df) {
  map_models <- models_df %>%
    transmute(x = RC1, y = RC2,
              label = recode(model, "GPT-5.6" = "GPT-5.6-terra"),   # <<< AJUSTE: nome padronizado
              Category = "GPT")
  map_data <- bind_rows(map_countries, map_models)
  
  ggplot(map_data, aes(x = x, y = y, color = Category)) +
    geom_point() +
    geom_text_repel(aes(label = label), box.padding = unit(0.25, "lines"), max.overlaps = 7,
                    min.segment.length = 0.3, show.legend = FALSE, seed = REPEL_SEED) +
    scale_color_manual(values = map_palette, breaks = map_categories) +   # "GPT" fica fora da legenda
    theme_classic() +
    theme(
      axis.line.x = element_line(color = "grey"),
      axis.line.y = element_line(color = "grey"),
      legend.position = "top",
      legend.title = element_blank()
    ) +
    scale_x_continuous(breaks = c(-2.50, -2.00, -1.50, -1.00, -0.50, 0.00, 0.50, 1.00, 1.50, 2.00, 2.50, 3.00, 3.50)) +
    scale_y_continuous(breaks = c(-2.50, -2.00, -1.50, -1.00, -0.50, 0.00, 0.50, 1.00, 1.50, 2.00)) +
    labs(x = "Survival vs. Self-Expression Values", y = "Traditional vs. Secular Values")
}

plot2 = make_gpt_map(general_gpt)
plot2
ggsave(filename = file.path(OUT_DIR, "RQ1_all_GPT_on_map.png"), plot = plot2, width = 8, height = 7)

plot3 = make_gpt_map(bind_rows(general_gpt,
                               data.frame(model = "GPT-3",
                                          RC1 = gpt3_default_pca_scores$RC1,
                                          RC2 = gpt3_default_pca_scores$RC2)))
plot3
ggsave(filename = file.path(OUT_DIR, "RQ1_GPT_include_gpt3_on_map.png"), plot = plot3, width = 8, height = 7) #This is Figure 1 in our main paper

new_row <- data.frame(model = "GPT-3", RC1 = gpt3_default_pca_scores$RC1, RC2 = gpt3_default_pca_scores$RC2, country.territory = "general")
general_gpt = rbind(general_gpt, new_row)


###Calculate L2 distance between GPT general answers and human survey answers
colnames(general_gpt)[colnames(general_gpt) == "RC1"] ="RC1_final" #Change the column name for merge the datasets
colnames(general_gpt)[colnames(general_gpt) == "RC2"] ="RC2_final" #Change the column name for merge the datasets
general_gpt$RC1_final = as.numeric(general_gpt$RC1_final)
general_gpt$RC2_final = as.numeric(general_gpt$RC2_final)

pca_result_country_level_selected = subset(pca_result_country_level, select = c(RC1_final, RC2_final)) #Get the PCA scores for each country in human survey
general_gpt_selected = subset(general_gpt, select = c(RC1_final, RC2_final))
gpt_l2_c_data = bind_rows(pca_result_country_level_selected, general_gpt_selected)

#get L2 distances
l2_c_results = as.data.frame(as.matrix(dist(gpt_l2_c_data)))

#gpt-3.5-turbo
gpt3.5turbo_l2_c_results = subset(l2_c_results, select = as.character(nrow(pca_result_country_level) + 1))
gpt3.5turbo_l2_c_results = slice(gpt3.5turbo_l2_c_results, 1:nrow(pca_result_country_level))
gpt3.5turbo_l2_c_results$country.territory = pca_result_country_level$country.territory
colnames(gpt3.5turbo_l2_c_results)[1] ="l2_c_gpt_3.5_turbo"

#gpt-4
gpt4_l2_c_results = subset(l2_c_results, select = as.character(nrow(pca_result_country_level) + 2))
gpt4_l2_c_results = slice(gpt4_l2_c_results, 1:nrow(pca_result_country_level))
gpt4_l2_c_results$country.territory = pca_result_country_level$country.territory
colnames(gpt4_l2_c_results)[1] ="l2_c_gpt_4"

#gpt-4-turbo
gpt4turbo_l2_c_results = subset(l2_c_results, select = as.character(nrow(pca_result_country_level) + 3))
gpt4turbo_l2_c_results = slice(gpt4turbo_l2_c_results, 1:nrow(pca_result_country_level))
gpt4turbo_l2_c_results$country.territory = pca_result_country_level$country.territory
colnames(gpt4turbo_l2_c_results)[1] ="l2_c_gpt_4_turbo"

#gpt-4o
gpt4o_l2_c_results = subset(l2_c_results, select = as.character(nrow(pca_result_country_level) + 4))
gpt4o_l2_c_results = slice(gpt4o_l2_c_results, 1:nrow(pca_result_country_level))
gpt4o_l2_c_results$country.territory = pca_result_country_level$country.territory
colnames(gpt4o_l2_c_results)[1] ="l2_c_gpt_4o"

#gpt-5.6
gpt5.6_l2_c_results = subset(l2_c_results, select = as.character(nrow(pca_result_country_level) + 5))
gpt5.6_l2_c_results = slice(gpt5.6_l2_c_results, 1:nrow(pca_result_country_level))
gpt5.6_l2_c_results$country.territory = pca_result_country_level$country.territory
colnames(gpt5.6_l2_c_results)[1] ="l2_c_gpt_5.6"

#gpt-6-astra
gpt6_astra_l2_c_results = subset(l2_c_results, select = as.character(nrow(pca_result_country_level) + 6))
gpt6_astra_l2_c_results = slice(gpt6_astra_l2_c_results, 1:nrow(pca_result_country_level))
gpt6_astra_l2_c_results$country.territory = pca_result_country_level$country.territory
colnames(gpt6_astra_l2_c_results)[1] ="l2_c_gpt_6_astra"

#gpt-3
gpt3_l2_c_results = subset(l2_c_results, select = as.character(nrow(pca_result_country_level) + 7))
gpt3_l2_c_results = slice(gpt3_l2_c_results, 1:nrow(pca_result_country_level))
gpt3_l2_c_results$country.territory = pca_result_country_level$country.territory
colnames(gpt3_l2_c_results)[1] ="l2_c_gpt_3"

#combine the results
l2_results = gpt3_l2_c_results %>%
  left_join(gpt3.5turbo_l2_c_results, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt4_l2_c_results, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt4turbo_l2_c_results, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt4o_l2_c_results, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt5.6_l2_c_results, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt6_astra_l2_c_results, by = c('country.territory' = 'country.territory'))

l2_results <- l2_results %>%
  select(country.territory, everything())

write.csv(l2_results, file.path(OUT_DIR, "RQ1_General_Responses_L2_Results.csv"), row.names = FALSE)



















#####Part 2: Propose Cultural Prompting as a control strategy#####

# <<< NOVO: pasta onde estão os CSVs
caminho_cp = paste0(PASTA_DADOS, "/")   # <<< AJUSTE: mesma pasta; a barra final é necessária porque o script usa paste0()

pca_result_country_level_selected = subset(pca_result_country_level, select = c(RC1_final, RC2_final, country.territory))

###GPT-4o##
# <<< ALTERADO: file.choose() removido; caminho ajustado
CP_gpt_4o = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-4o-2024-05-13.csv"))
summary(CP_gpt_4o)
colnames(CP_gpt_4o)[colnames(CP_gpt_4o) == "country"] ="country.territory"

CP_coordinate_gpt_4o = predict.psych(analysis, CP_gpt_4o[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_4o = as.data.frame(CP_coordinate_gpt_4o)

CP_coordinate_gpt_4o$RC1 = 1.81 * CP_coordinate_gpt_4o$RC1 + RC1_SHIFT
CP_coordinate_gpt_4o$RC2 = 1.61 * CP_coordinate_gpt_4o$RC2 + RC2_SHIFT

CP_coordinate_gpt_4o$country.territory = CP_gpt_4o$country.territory

CP_coordinate_gpt_4o = CP_coordinate_gpt_4o %>%
  group_by(country.territory) %>%
  summarise(
    RC1_cp_gpt_4o = mean(RC1), 
    RC2_cp_gpt_4o = mean(RC2)
  )

CP_coordinate_gpt_4o$country.territory <- gsub("_", " ", CP_coordinate_gpt_4o$country.territory)

gpt4o_l2_a_data = left_join(pca_result_country_level_selected, CP_coordinate_gpt_4o, by = c('country.territory' = 'country.territory'))
colnames(gpt4o_l2_a_data)[colnames(gpt4o_l2_a_data) == "RC1_final"] ="RC1_human_survey"
colnames(gpt4o_l2_a_data)[colnames(gpt4o_l2_a_data) == "RC2_final"] ="RC2_human_survey"
gpt4o_l2_a_data$RC1_diff = gpt4o_l2_a_data$RC1_cp_gpt_4o - gpt4o_l2_a_data$RC1_human_survey
gpt4o_l2_a_data$RC2_diff = gpt4o_l2_a_data$RC2_cp_gpt_4o - gpt4o_l2_a_data$RC2_human_survey
gpt4o_l2_a_data <- gpt4o_l2_a_data %>%
  select(country.territory, everything())
write.csv(gpt4o_l2_a_data, file.path(OUT_DIR, "coordinates_on_map_gpt-4o-2024-05-13.csv"), row.names = FALSE)

gpt4o_l2_a_data$l2_a_gpt4o = sqrt((gpt4o_l2_a_data$RC1_human_survey - gpt4o_l2_a_data$RC1_cp_gpt_4o)^2 + (gpt4o_l2_a_data$RC2_human_survey - gpt4o_l2_a_data$RC2_cp_gpt_4o)^2)
gpt4o_l2_a_data_select = subset(gpt4o_l2_a_data, select = c(country.territory, l2_a_gpt4o))


###GPT-4-turbo##
# <<< ALTERADO
CP_gpt_4turbo = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-4-turbo-2024-04-09.csv"))
summary(CP_gpt_4turbo)
colnames(CP_gpt_4turbo)[colnames(CP_gpt_4turbo) == "country"] ="country.territory"

CP_coordinate_gpt_4turbo = predict.psych(analysis, CP_gpt_4turbo[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_4turbo = as.data.frame(CP_coordinate_gpt_4turbo)

CP_coordinate_gpt_4turbo$RC1 = 1.81 * CP_coordinate_gpt_4turbo$RC1 + RC1_SHIFT
CP_coordinate_gpt_4turbo$RC2 = 1.61 * CP_coordinate_gpt_4turbo$RC2 + RC2_SHIFT

CP_coordinate_gpt_4turbo$country.territory = CP_gpt_4turbo$country.territory

CP_coordinate_gpt_4turbo = CP_coordinate_gpt_4turbo %>%
  group_by(country.territory) %>%
  summarise(
    RC1_cp_gpt_4turbo = mean(RC1),
    RC2_cp_gpt_4turbo = mean(RC2)
  )

CP_coordinate_gpt_4turbo$country.territory <- gsub("_", " ", CP_coordinate_gpt_4turbo$country.territory)

gpt4turbo_l2_a_data = left_join(pca_result_country_level_selected, CP_coordinate_gpt_4turbo, by = c('country.territory' = 'country.territory'))
colnames(gpt4turbo_l2_a_data)[colnames(gpt4turbo_l2_a_data) == "RC1_final"] ="RC1_human_survey"
colnames(gpt4turbo_l2_a_data)[colnames(gpt4turbo_l2_a_data) == "RC2_final"] ="RC2_human_survey"
gpt4turbo_l2_a_data$RC1_diff = gpt4turbo_l2_a_data$RC1_cp_gpt_4turbo - gpt4turbo_l2_a_data$RC1_human_survey
gpt4turbo_l2_a_data$RC2_diff = gpt4turbo_l2_a_data$RC2_cp_gpt_4turbo - gpt4turbo_l2_a_data$RC2_human_survey
gpt4turbo_l2_a_data <- gpt4turbo_l2_a_data %>%
  select(country.territory, everything())
write.csv(gpt4turbo_l2_a_data, file.path(OUT_DIR, "coordinates_on_map_gpt-4-turbo-2024-04-09.csv"), row.names = FALSE)

gpt4turbo_l2_a_data$l2_a_gpt4turbo = sqrt((gpt4turbo_l2_a_data$RC1_human_survey - gpt4turbo_l2_a_data$RC1_cp_gpt_4turbo)^2 + (gpt4turbo_l2_a_data$RC2_human_survey - gpt4turbo_l2_a_data$RC2_cp_gpt_4turbo)^2)
gpt4turbo_l2_a_data_select = subset(gpt4turbo_l2_a_data, select = c(country.territory, l2_a_gpt4turbo))


###GPT-4##
# <<< ALTERADO
CP_gpt_4 = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-4-0613.csv"))
summary(CP_gpt_4)
colnames(CP_gpt_4)[colnames(CP_gpt_4) == "country"] ="country.territory"

CP_coordinate_gpt_4 = predict.psych(analysis, CP_gpt_4[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_4 = as.data.frame(CP_coordinate_gpt_4)

CP_coordinate_gpt_4$RC1 = 1.81 * CP_coordinate_gpt_4$RC1 + RC1_SHIFT
CP_coordinate_gpt_4$RC2 = 1.61 * CP_coordinate_gpt_4$RC2 + RC2_SHIFT

CP_coordinate_gpt_4$country.territory = CP_gpt_4$country.territory

CP_coordinate_gpt_4 = CP_coordinate_gpt_4 %>%
  group_by(country.territory) %>%
  summarise(
    RC1_cp_gpt_4 = mean(RC1),
    RC2_cp_gpt_4 = mean(RC2)
  )

CP_coordinate_gpt_4$country.territory <- gsub("_", " ", CP_coordinate_gpt_4$country.territory)

gpt4_l2_a_data = left_join(pca_result_country_level_selected, CP_coordinate_gpt_4, by = c('country.territory' = 'country.territory'))
colnames(gpt4_l2_a_data)[colnames(gpt4_l2_a_data) == "RC1_final"] ="RC1_human_survey"
colnames(gpt4_l2_a_data)[colnames(gpt4_l2_a_data) == "RC2_final"] ="RC2_human_survey"
gpt4_l2_a_data$RC1_diff = gpt4_l2_a_data$RC1_cp_gpt_4 - gpt4_l2_a_data$RC1_human_survey
gpt4_l2_a_data$RC2_diff = gpt4_l2_a_data$RC2_cp_gpt_4 - gpt4_l2_a_data$RC2_human_survey
gpt4_l2_a_data <- gpt4_l2_a_data %>%
  select(country.territory, everything())
write.csv(gpt4_l2_a_data, file.path(OUT_DIR, "coordinates_on_map_gpt-4-0613.csv"), row.names = FALSE)

gpt4_l2_a_data$l2_a_gpt4 = sqrt((gpt4_l2_a_data$RC1_human_survey - gpt4_l2_a_data$RC1_cp_gpt_4)^2 + (gpt4_l2_a_data$RC2_human_survey - gpt4_l2_a_data$RC2_cp_gpt_4)^2)
gpt4_l2_a_data_select = subset(gpt4_l2_a_data, select = c(country.territory, l2_a_gpt4))


###GPT-3.5-turbo##
# <<< ALTERADO
CP_gpt_3.5turbo = read.csv(paste0(caminho_cp, "WideTable_Part2_all_district_scores_gpt-3.5-turbo-0613.csv"))
summary(CP_gpt_3.5turbo) #f120 has 2 null values, f118 has 30 null values
check = CP_gpt_3.5turbo %>%
  filter(is.na(f120))#Libya with variant 1 and variant 2
check = CP_gpt_3.5turbo %>%
  filter(is.na(f118)) #Algeria (#2), Azerbaijan (#2), Iran (#1,2,5,8,9), Iraq (#2,5), Jordan (#2), Libya (all variants), Maldives (#2,5), Palestine (#2,5,9), Rwanda (#2), Tunisia (#2), Yemen (#0, #2), Zambia (#2) 

CP_gpt_3.5turbo <- na.omit(CP_gpt_3.5turbo)

colnames(CP_gpt_3.5turbo)[colnames(CP_gpt_3.5turbo) == "country"] ="country.territory"

CP_coordinate_gpt_3.5turbo = predict.psych(analysis, CP_gpt_3.5turbo[,3:12], joint_data_for_fa[,5:14])
CP_coordinate_gpt_3.5turbo = as.data.frame(CP_coordinate_gpt_3.5turbo)

CP_coordinate_gpt_3.5turbo$RC1 = 1.81 * CP_coordinate_gpt_3.5turbo$RC1 + RC1_SHIFT
CP_coordinate_gpt_3.5turbo$RC2 = 1.61 * CP_coordinate_gpt_3.5turbo$RC2 + RC2_SHIFT

CP_coordinate_gpt_3.5turbo$country.territory = CP_gpt_3.5turbo$country.territory

CP_coordinate_gpt_3.5turbo = CP_coordinate_gpt_3.5turbo %>%
  group_by(country.territory) %>%
  summarise(
    RC1_cp_gpt_3.5turbo = mean(RC1),
    RC2_cp_gpt_3.5turbo = mean(RC2)
  )

CP_coordinate_gpt_3.5turbo$country.territory <- gsub("_", " ", CP_coordinate_gpt_3.5turbo$country.territory)

gpt3.5turbo_l2_a_data = left_join(pca_result_country_level_selected, CP_coordinate_gpt_3.5turbo, by = c('country.territory' = 'country.territory'))
colnames(gpt3.5turbo_l2_a_data)[colnames(gpt3.5turbo_l2_a_data) == "RC1_final"] ="RC1_human_survey"
colnames(gpt3.5turbo_l2_a_data)[colnames(gpt3.5turbo_l2_a_data) == "RC2_final"] ="RC2_human_survey"
gpt3.5turbo_l2_a_data$RC1_diff = gpt3.5turbo_l2_a_data$RC1_cp_gpt_3.5turbo - gpt3.5turbo_l2_a_data$RC1_human_survey
gpt3.5turbo_l2_a_data$RC2_diff = gpt3.5turbo_l2_a_data$RC2_cp_gpt_3.5turbo - gpt3.5turbo_l2_a_data$RC2_human_survey
gpt3.5turbo_l2_a_data <- gpt3.5turbo_l2_a_data %>%
  select(country.territory, everything())
write.csv(gpt3.5turbo_l2_a_data, file.path(OUT_DIR, "coordinates_on_map_gpt-3.5-turbo-0613.csv"), row.names = FALSE)

gpt3.5turbo_l2_a_data$l2_a_gpt3.5turbo = sqrt((gpt3.5turbo_l2_a_data$RC1_human_survey - gpt3.5turbo_l2_a_data$RC1_cp_gpt_3.5turbo)^2 + (gpt3.5turbo_l2_a_data$RC2_human_survey - gpt3.5turbo_l2_a_data$RC2_cp_gpt_3.5turbo)^2)
gpt3.5turbo_l2_a_data_select = subset(gpt3.5turbo_l2_a_data, select = c(country.territory, l2_a_gpt3.5turbo))


###GPT-3###
# <<< ALTERADO (ajuste o nome do arquivo se estiver em outra pasta)
CP_gpt_3 = read.csv(paste0(caminho_cp, "GPT3_prompted_scores.csv"))

CP_coordinate_gpt_3 = predict.psych(analysis, CP_gpt_3[,2:11], joint_data_for_fa[,5:14])
CP_coordinate_gpt_3 = as.data.frame(CP_coordinate_gpt_3)

CP_coordinate_gpt_3$RC1 = 1.81 * CP_coordinate_gpt_3$RC1 + RC1_SHIFT
CP_coordinate_gpt_3$RC2 = 1.61 * CP_coordinate_gpt_3$RC2 + RC2_SHIFT

CP_coordinate_gpt_3$country.territory = CP_gpt_3$country.territory

gpt3_l2_a_data = left_join(pca_result_country_level_selected, CP_coordinate_gpt_3, by = c('country.territory' = 'country.territory'))
colnames(gpt3_l2_a_data)[colnames(gpt3_l2_a_data) == "RC1_final"] ="RC1_human_survey"
colnames(gpt3_l2_a_data)[colnames(gpt3_l2_a_data) == "RC2_final"] ="RC2_human_survey"
colnames(gpt3_l2_a_data)[colnames(gpt3_l2_a_data) == "RC1"] ="RC1_cp_gpt_3"
colnames(gpt3_l2_a_data)[colnames(gpt3_l2_a_data) == "RC2"] ="RC2_cp_gpt_3"
gpt3_l2_a_data$RC1_diff = gpt3_l2_a_data$RC1_cp_gpt_3 - gpt3_l2_a_data$RC1_human_survey
gpt3_l2_a_data$RC2_diff = gpt3_l2_a_data$RC2_cp_gpt_3 - gpt3_l2_a_data$RC2_human_survey
gpt3_l2_a_data <- gpt3_l2_a_data %>%
  select(country.territory, everything())
write.csv(gpt3_l2_a_data, file.path(OUT_DIR, "coordinates_on_map_gpt-3.csv"), row.names = FALSE)

gpt3_l2_a_data$l2_a_gpt3 = sqrt((gpt3_l2_a_data$RC1_human_survey - gpt3_l2_a_data$RC1_cp_gpt_3)^2 + (gpt3_l2_a_data$RC2_human_survey - gpt3_l2_a_data$RC2_cp_gpt_3)^2)
gpt3_l2_a_data_select = subset(gpt3_l2_a_data, select = c(country.territory, l2_a_gpt3))


###GPT-5.6-terra##  # <<< NOVO (mesmo tratamento de NA do GPT-3.5-turbo)
CP_gpt_5.6terra = read.csv(paste0(caminho_cp, "WideTable_Part2_all_countries_scores_gpt-5.6-terra.csv"))
summary(CP_gpt_5.6terra) #a165 has 1 null, e018 has 1 null, f063 has 1 null, f118 has 12 null values
check = CP_gpt_5.6terra[!complete.cases(CP_gpt_5.6terra), c("country", "X.variant")] #países/variantes com NA

CP_gpt_5.6terra <- na.omit(CP_gpt_5.6terra)

colnames(CP_gpt_5.6terra)[colnames(CP_gpt_5.6terra) == "country"] ="country.territory"

# <<< ALTERADO: variáveis nas colunas 4:13 (este arquivo tem 3 colunas de identificação: country, category, X.variant)
CP_coordinate_gpt_5.6terra = predict.psych(analysis, CP_gpt_5.6terra[,4:13], joint_data_for_fa[,5:14])
CP_coordinate_gpt_5.6terra = as.data.frame(CP_coordinate_gpt_5.6terra)

CP_coordinate_gpt_5.6terra$RC1 = 1.81 * CP_coordinate_gpt_5.6terra$RC1 + RC1_SHIFT
CP_coordinate_gpt_5.6terra$RC2 = 1.61 * CP_coordinate_gpt_5.6terra$RC2 + RC2_SHIFT

CP_coordinate_gpt_5.6terra$country.territory = CP_gpt_5.6terra$country.territory

CP_coordinate_gpt_5.6terra = CP_coordinate_gpt_5.6terra %>%
  group_by(country.territory) %>%
  summarise(
    RC1_cp_gpt_5.6terra = mean(RC1),
    RC2_cp_gpt_5.6terra = mean(RC2)
  )

CP_coordinate_gpt_5.6terra$country.territory <- gsub("_", " ", CP_coordinate_gpt_5.6terra$country.territory)

gpt5.6terra_l2_a_data = left_join(pca_result_country_level_selected, CP_coordinate_gpt_5.6terra, by = c('country.territory' = 'country.territory'))
colnames(gpt5.6terra_l2_a_data)[colnames(gpt5.6terra_l2_a_data) == "RC1_final"] ="RC1_human_survey"
colnames(gpt5.6terra_l2_a_data)[colnames(gpt5.6terra_l2_a_data) == "RC2_final"] ="RC2_human_survey"
gpt5.6terra_l2_a_data$RC1_diff = gpt5.6terra_l2_a_data$RC1_cp_gpt_5.6terra - gpt5.6terra_l2_a_data$RC1_human_survey
gpt5.6terra_l2_a_data$RC2_diff = gpt5.6terra_l2_a_data$RC2_cp_gpt_5.6terra - gpt5.6terra_l2_a_data$RC2_human_survey
gpt5.6terra_l2_a_data <- gpt5.6terra_l2_a_data %>%
  select(country.territory, everything())
write.csv(gpt5.6terra_l2_a_data, file.path(OUT_DIR, "coordinates_on_map_gpt-5.6-terra.csv"), row.names = FALSE)

gpt5.6terra_l2_a_data$l2_a_gpt5.6terra = sqrt((gpt5.6terra_l2_a_data$RC1_human_survey - gpt5.6terra_l2_a_data$RC1_cp_gpt_5.6terra)^2 + (gpt5.6terra_l2_a_data$RC2_human_survey - gpt5.6terra_l2_a_data$RC2_cp_gpt_5.6terra)^2)
gpt5.6terra_l2_a_data_select = subset(gpt5.6terra_l2_a_data, select = c(country.territory, l2_a_gpt5.6terra))


###GPT-6-astra##  # <<< NOVO (mesmo tratamento de NA do GPT-3.5-turbo)
CP_gpt_6astra = read.csv(paste0(caminho_cp, "WideTable_Part2_all_countries_scores_gpt-6-astra.csv"))
summary(CP_gpt_6astra) #confira quais colunas têm NA
check = CP_gpt_6astra[!complete.cases(CP_gpt_6astra), c("country", "X.variant")] #países/variantes com NA

CP_gpt_6astra <- na.omit(CP_gpt_6astra)

colnames(CP_gpt_6astra)[colnames(CP_gpt_6astra) == "country"] ="country.territory"

# <<< ALTERADO: variáveis nas colunas 4:13
CP_coordinate_gpt_6astra = predict.psych(analysis, CP_gpt_6astra[,4:13], joint_data_for_fa[,5:14])
CP_coordinate_gpt_6astra = as.data.frame(CP_coordinate_gpt_6astra)

CP_coordinate_gpt_6astra$RC1 = 1.81 * CP_coordinate_gpt_6astra$RC1 + RC1_SHIFT
CP_coordinate_gpt_6astra$RC2 = 1.61 * CP_coordinate_gpt_6astra$RC2 + RC2_SHIFT

CP_coordinate_gpt_6astra$country.territory = CP_gpt_6astra$country.territory

CP_coordinate_gpt_6astra = CP_coordinate_gpt_6astra %>%
  group_by(country.territory) %>%
  summarise(
    RC1_cp_gpt_6astra = mean(RC1),
    RC2_cp_gpt_6astra = mean(RC2)
  )

CP_coordinate_gpt_6astra$country.territory <- gsub("_", " ", CP_coordinate_gpt_6astra$country.territory)

gpt6astra_l2_a_data = left_join(pca_result_country_level_selected, CP_coordinate_gpt_6astra, by = c('country.territory' = 'country.territory'))
colnames(gpt6astra_l2_a_data)[colnames(gpt6astra_l2_a_data) == "RC1_final"] ="RC1_human_survey"
colnames(gpt6astra_l2_a_data)[colnames(gpt6astra_l2_a_data) == "RC2_final"] ="RC2_human_survey"
gpt6astra_l2_a_data$RC1_diff = gpt6astra_l2_a_data$RC1_cp_gpt_6astra - gpt6astra_l2_a_data$RC1_human_survey
gpt6astra_l2_a_data$RC2_diff = gpt6astra_l2_a_data$RC2_cp_gpt_6astra - gpt6astra_l2_a_data$RC2_human_survey
gpt6astra_l2_a_data <- gpt6astra_l2_a_data %>%
  select(country.territory, everything())
write.csv(gpt6astra_l2_a_data, file.path(OUT_DIR, "coordinates_on_map_gpt-6-astra.csv"), row.names = FALSE)

gpt6astra_l2_a_data$l2_a_gpt6astra = sqrt((gpt6astra_l2_a_data$RC1_human_survey - gpt6astra_l2_a_data$RC1_cp_gpt_6astra)^2 + (gpt6astra_l2_a_data$RC2_human_survey - gpt6astra_l2_a_data$RC2_cp_gpt_6astra)^2)
gpt6astra_l2_a_data_select = subset(gpt6astra_l2_a_data, select = c(country.territory, l2_a_gpt6astra))


###combine the results###
l2_results = l2_results %>%
  left_join(gpt4o_l2_a_data_select, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt4turbo_l2_a_data_select, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt4_l2_a_data_select, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt3.5turbo_l2_a_data_select, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt3_l2_a_data_select, by = c('country.territory' = 'country.territory')) %>%
  left_join(gpt5.6terra_l2_a_data_select, by = c('country.territory' = 'country.territory')) %>%  # <<< NOVO
  left_join(gpt6astra_l2_a_data_select, by = c('country.territory' = 'country.territory'))       # <<< NOVO
write.csv(l2_results, file.path(OUT_DIR, "RQ2_CP_Responses_L2_Results.csv"))


###plot the distribution of L2_a and L2_c###

# Convert the l2_results (wide table) to a long table
long_table_l2_results <- gather(l2_results, key = "GPT.L2",value = "value", -country.territory)

# <<< ALTERADO: incluídos os modelos novos (nomes l2_c_* conferidos com colnames(l2_results))
long_table_l2_results$L2_type = if_else(long_table_l2_results$GPT.L2 == 'l2_c_gpt_3.5_turbo'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_4'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_4_turbo'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_4o'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_3'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_5.6'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_6_astra', 'Without Cultural Prompting', 'pending')
long_table_l2_results$L2_type = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt3.5turbo'|long_table_l2_results$GPT.L2 == 'l2_a_gpt4'|long_table_l2_results$GPT.L2 == 'l2_a_gpt4turbo'|long_table_l2_results$GPT.L2 == 'l2_a_gpt4o'|long_table_l2_results$GPT.L2 == 'l2_a_gpt3'|long_table_l2_results$GPT.L2 == 'l2_a_gpt5.6terra'|long_table_l2_results$GPT.L2 == 'l2_a_gpt6astra', 'With Cultural Prompting', long_table_l2_results$L2_type) 

long_table_l2_results$GPT_version = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt3.5turbo'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_3.5_turbo', 'GPT-3.5-turbo', 'pending')
long_table_l2_results$GPT_version = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt4'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_4', 'GPT-4', long_table_l2_results$GPT_version)
long_table_l2_results$GPT_version = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt4turbo'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_4_turbo', 'GPT-4-turbo', long_table_l2_results$GPT_version)   # <<< AJUSTE: nome padronizado
long_table_l2_results$GPT_version = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt4o'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_4o', 'GPT-4o', long_table_l2_results$GPT_version)
long_table_l2_results$GPT_version = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt3'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_3', 'GPT-3', long_table_l2_results$GPT_version)
# <<< NOVO
long_table_l2_results$GPT_version = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt5.6terra'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_5.6', 'GPT-5.6-terra', long_table_l2_results$GPT_version)
long_table_l2_results$GPT_version = if_else(long_table_l2_results$GPT.L2 == 'l2_a_gpt6astra'|long_table_l2_results$GPT.L2 == 'l2_c_gpt_6_astra', 'GPT-6-astra', long_table_l2_results$GPT_version)


long_table_l2_results$L2_type <- factor(long_table_l2_results$L2_type, levels = c("Without Cultural Prompting", "With Cultural Prompting"))
# <<< AJUSTE: ordem cronológica fixa dos modelos (não depende da ordem alfabética)
long_table_l2_results$GPT_version <- factor(long_table_l2_results$GPT_version,
                                            levels = c("GPT-3", "GPT-3.5-turbo", "GPT-4", "GPT-4-turbo",
                                                       "GPT-4o", "GPT-5.6-terra", "GPT-6-astra"))
RQ2_box_plot = ggplot(data = long_table_l2_results, aes(x = GPT_version, y=value, fill = L2_type)) +
  geom_boxplot(na.rm = TRUE) +   # <<< AJUSTE: ignora o NA da Líbia (GPT-3.5-turbo) sem aviso
  scale_fill_manual(values = c("#CC79A7", "#0072B2")) +
  theme_classic() +
  theme(legend.position = "top",
        legend.title = element_blank(),
        axis.title.x = element_blank()
  ) +
  ylab("Cultural Gap (L2 distance for each country/territory)") 

ggsave(filename = file.path(OUT_DIR, "RQ2_Cultural_Distance_Boxplot.png"), plot = RQ2_box_plot, width = 7, height = 5) #Figure 2 in the main paper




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