###############################################################################
# MAPA CULTURAL + SUBGRUPOS DO BRASIL — script único
#
# PARTE A: mapa cultural (Parte 0 do script original de Tao et al.), com UMA alteração:
#          as variáveis sociodemográficas entram no fim da seleção da WVS.
# PARTE B: conhecer o banco do Brasil (amostra, categorias, regras de recodificação,
#          idades, quem responde os 10 itens do mapa).
# PARTE C: subgrupos do Brasil (n, posição no mapa e gráfico), uma variável por vez.
#
# Rode o arquivo inteiro, de cima para baixo, numa sessão do R.
# Se alguma conferência falhar, o script para com erro naquele ponto.
###############################################################################

#################### PARTE A — MAPA CULTURAL (script original) ####################

library(tidyverse)
library(stats)
library(ggplot2)
library(ggrepel)
library(psych)
library(haven)

# <<< AJUSTE: pasta com TODOS os 16 arquivos de entrada (WVS, EVS, s003 e as respostas dos modelos)
PASTA_DADOS <- "/Users/nataliahorst/Desktop/Dissertação_oficial/Dissertação no R/Análises_Estatísticas_Dissertação/Documentos para análise estatística"

# <<< AJUSTE: pasta onde serão salvos as figuras e os CSVs gerados por este script
OUT_DIR <- "/Users/nataliahorst/Desktop/Dissertação_oficial/Dissertação no R/Análises_Estatísticas_Dissertação/Análise_Estatística"
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

# <<< AJUSTE: confere se os 3 arquivos de dados humanos estão na pasta
#     (este script só monta o mapa humano e os subgrupos; não precisa dos arquivos dos modelos)
arquivos_necessarios <- c("WVS_trends_3_0.rds", "ZA7503_v3-0-0.dta", "s003.csv")
faltando <- arquivos_necessarios[!file.exists(file.path(PASTA_DADOS, arquivos_necessarios))]
if (length(faltando) > 0) stop("Arquivos não encontrados em PASTA_DADOS:\n  ", paste(faltando, collapse = "\n  "))

# <<< AJUSTE: reescala dos componentes (RC = 1.81*score + RC1_SHIFT; 1.61*score + RC2_SHIFT)
#     Constantes da sintaxe oficial da WVS (+0.038 e -0.1), adotadas por Tao et al. na
#     atualização dos materiais no OSF (out/2026); reproduzem exatamente os arquivos
#     coordinates_on_map_*.csv dessa versão. O artigo publicado (texto dos Métodos e Figura 1)
#     usa +0.38 e -0.01; correção em andamento (Y. Tao, comunicação pessoal, dez/2026).
#     A diferença é uma translação uniforme do mapa inteiro e NÃO altera nenhuma distância L2
#     nem teste estatístico.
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
# <<< ALTERADO: as variáveis sociodemográficas entram NO FIM, depois de y003,
#     para que as colunas 5 a 14 continuem sendo os 10 itens usados na PCA ([,5:14]).
#     Usadas nos subgrupos: x001 = sexo; x003r2 = idade em 3 faixas; x025r = escolaridade
#     em 3 níveis; x047r_wvs = renda em 3 grupos.
#     De origem (só para conferir): x003 = idade em anos; x025 = escolaridade (2006 e 2014);
#     x025a_01 = escolaridade ISCED (2018); x047_wvs = escala de renda de 1 a 10.
wvs_data_for_fa = subset(wvs_timeseries_data, select = c(s002vs, s003, s017, s025, a008, a165, e018, e025, f063, f118, f120, g006, y002, y003,
                                                         x001, x003r2, x025r, x047r_wvs,
                                                         x003, x025, x025a_01, x047_wvs)) #Select wave number, country id, weight, survey year, ten questions + sociodemográficas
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


#################### PARTE B — CONHECER O BANCO (BRASIL) ####################

itens <- c("a008", "a165", "e018", "e025", "f063", "f118", "f120", "g006", "y002", "y003")

# As colunas 5 a 14 (usadas na PCA) continuam sendo os 10 itens do mapa?
stopifnot(identical(names(joint_data_for_fa)[5:14], itens))

# Brasil (s003 = 76) com os códigos originais das sociodemográficas
brasil <- joint_data_for_fa %>%
  filter(s003 == 76) %>%
  mutate(across(c(x001, x003r2, x025r, x047r_wvs, x003, x025, x025a_01, x047_wvs), as.numeric))

# --- B1. Tamanho da amostra por onda (esperado: 1500, 1486, 1762) -------------
count(brasil, s002vs, s025)

# --- B2. Categorias de cada variável: rótulos oficiais e distribuição por onda -
# Códigos negativos = sem resposta (-1 não sabe; -2 não respondeu; -4 não perguntado)
for (v in c("x001", "x003r2", "x025r", "x047r_wvs")) {
  cat("\n==========", v, "—", attr(wvs_timeseries_data[[v]], "label"), "==========\n")
  print(attr(wvs_timeseries_data[[v]], "labels"))
  print(table(codigo = brasil[[v]], onda = brasil$s002vs, useNA = "ifany"))
}

# --- B3. Regras de recodificação (variável de origem x variável usada) --------
# Escolaridade 2006 e 2014: x025 (8 categorias WVS) -> x025r
print(table(x025 = brasil$x025, x025r = brasil$x025r, onda = brasil$s002vs)[, , c("5", "6")])
# Escolaridade 2018: x025a_01 (ISCED 2011) -> x025r
with(filter(brasil, s002vs == 7), print(table(x025a_01, x025r)))
# Renda: escala de 1 a 10 -> 3 grupos (todas as ondas)
print(table(x047_wvs = brasil$x047_wvs, x047r_wvs = brasil$x047r_wvs))
# Idade em anos -> faixas
print(tapply(brasil$x003[brasil$x003 > 0], brasil$x003r2[brasil$x003 > 0], range))

# --- B4. Idade mínima e máxima por onda ---------------------------------------
idades <- brasil %>%
  filter(x003 > 0) %>%
  group_by(s002vs) %>%
  summarise(idade_min = min(x003), idade_max = max(x003))
print(idades)
idade_min <- min(idades$idade_min)   # menor idade das três ondas: entra no nome da 1ª faixa

# --- B5. Quem responde os 10 itens do mapa (só esses têm RC1/RC2) -------------
brasil %>%
  group_by(s002vs) %>%
  summarise(n_total = n(),
            n_10_itens = sum(complete.cases(across(all_of(itens)))),
            n_com_coordenada = sum(!is.na(RC1) & !is.na(RC2)))
# Faltantes por item e onda
brasil %>% group_by(s002vs) %>% summarise(across(all_of(itens), ~ sum(is.na(.x))))


#################### PARTE C — SUBGRUPOS DO BRASIL ####################

# --- C1. Uma linha por pessoa, com os subgrupos nomeados ----------------------
# RC1 e RC2 = coordenadas da pessoa no mapa (Parte A). Sem os 10 itens -> NA.
# Códigos negativos (sem resposta) viram NA.
brasil_mapa <- brasil %>%
  mutate(across(c(x001, x003r2, x025r, x047r_wvs), ~ if_else(.x > 0, .x, NA_real_)),
         onda         = case_when(s002vs == 5 ~ "2006", s002vs == 6 ~ "2014", s002vs == 7 ~ "2018"),
         valido       = !is.na(RC1) & !is.na(RC2),
         sexo         = factor(x001,      1:2, c("Homem", "Mulher")),
         idade        = factor(x003r2,    1:3, c(paste(idade_min, "a 29 anos"), "30 a 49 anos", "50 anos ou mais")),
         escolaridade = factor(x025r,     1:3, c("Baixa", "Média", "Alta")),
         renda        = factor(x047r_wvs, 1:3, c("Renda baixa", "Renda média", "Renda alta"))) %>%   # baixa = 1 a 3; média = 4 a 7; alta = 8 a 10
  select(onda, s025, sexo, idade, escolaridade, renda, valido, RC1, RC2)

# Conferência 1: n válido por onda (esperado: 1330, 1242, 1228)
stopifnot(identical(as.integer(table(brasil_mapa$onda[brasil_mapa$valido])), c(1330L, 1242L, 1228L)))

# Conferência 2: as pessoas recompõem a coordenada do Brasil da Parte A
# (média das pessoas em cada ano, depois média dos três anos, como no script original)
brasil_ano <- brasil_mapa %>%
  filter(valido) %>%
  group_by(onda) %>%
  summarise(n_valido = n(), RC1 = mean(RC1), RC2 = mean(RC2))
stopifnot(isTRUE(all.equal(
  c(mean(brasil_ano$RC1), mean(brasil_ano$RC2)),
  unlist(pca_result_country_level[pca_result_country_level$s003 == 76, c("RC1_final", "RC2_final")]),
  check.attributes = FALSE)))
cat("OK: banco e coordenadas conferidos.\n")

variaveis <- c("sexo", "idade", "escolaridade", "renda")
ordem_categorias <- unique(c(unlist(lapply(brasil_mapa[variaveis], levels)), "(sem resposta)"))

# Formato longo: uma linha por pessoa e variável (quem não informou fica em "(sem resposta)")
brasil_longo <- brasil_mapa %>%
  mutate(across(all_of(variaveis), ~ replace_na(as.character(.x), "(sem resposta)"))) %>%
  pivot_longer(all_of(variaveis), names_to = "variavel", values_to = "categoria")

# --- C2. Tabela de n dos subgrupos ---------------------------------------------
# n_valido = respondeu os 10 itens (entra no mapa); n_total = todos do subgrupo
n_subgrupos <- brasil_longo %>%
  group_by(variavel, categoria) %>%
  summarise(n_valido_2006  = sum(valido & onda == "2006"),
            n_valido_2014  = sum(valido & onda == "2014"),
            n_valido_2018  = sum(valido & onda == "2018"),
            n_valido_total = sum(valido),
            n_total        = n(), .groups = "drop") %>%
  mutate(perc_valido = round(100 * n_valido_total / n_total, 1),
         variavel    = factor(variavel, levels = variaveis),
         categoria   = factor(categoria, levels = ordem_categorias)) %>%
  arrange(variavel, categoria)

print(n_subgrupos, n = Inf, width = Inf)
write.csv(n_subgrupos, file.path(OUT_DIR, "Subgrupos_n_uma_variavel.csv"), row.names = FALSE)

# --- C3. Posição de cada subgrupo no mapa ---------------------------------------
# Mesmo método dos países na Parte A: média por ano, depois média dos três anos.
# Sem peso, como no original. Mesma PCA da Parte A (não se roda PCA nova).
subgrupos_ano <- brasil_longo %>%
  filter(valido) %>%
  group_by(variavel, categoria, onda) %>%
  summarise(n_valido = n(), RC1 = mean(RC1), RC2 = mean(RC2), .groups = "drop")

# Conferência 3: em cada ano, a média dos subgrupos (ponderada pelo n, incluindo
# "sem resposta") é igual à média do Brasil naquele ano
conferencia3 <- subgrupos_ano %>%
  group_by(variavel, onda) %>%
  summarise(RC1 = weighted.mean(RC1, n_valido), RC2 = weighted.mean(RC2, n_valido), .groups = "drop") %>%
  left_join(brasil_ano, by = "onda", suffix = c("_subgrupos", "_brasil"))
stopifnot(isTRUE(all.equal(conferencia3$RC1_subgrupos, conferencia3$RC1_brasil)),
          isTRUE(all.equal(conferencia3$RC2_subgrupos, conferencia3$RC2_brasil)))

coord_subgrupos <- subgrupos_ano %>%
  filter(categoria != "(sem resposta)") %>%
  bind_rows(mutate(brasil_ano, variavel = "brasil", categoria = "Brasil")) %>%
  group_by(variavel, categoria) %>%
  mutate(n_ondas = n(), RC1_final = mean(RC1), RC2_final = mean(RC2)) %>%
  ungroup() %>%
  pivot_wider(names_from = onda, values_from = c(n_valido, RC1, RC2), names_glue = "{.value}_{onda}") %>%
  mutate(variavel  = factor(variavel, levels = c("brasil", variaveis)),
         categoria = factor(categoria, levels = c("Brasil", ordem_categorias))) %>%
  arrange(variavel, categoria)

# Conferência 4: todo subgrupo tem dados nas três ondas
stopifnot(all(coord_subgrupos$n_ondas == 3))
cat("OK: posição dos subgrupos conferida.\n")

coord_subgrupos <- coord_subgrupos %>%
  select(variavel, categoria, n_valido_2006, n_valido_2014, n_valido_2018,
         RC1_2006, RC2_2006, RC1_2014, RC2_2014, RC1_2018, RC2_2018, RC1_final, RC2_final)
print(coord_subgrupos %>% mutate(across(starts_with("RC"), ~ round(.x, 3))), n = Inf, width = Inf)
write.csv(coord_subgrupos, file.path(OUT_DIR, "Subgrupos_coordenadas_uma_variavel.csv"), row.names = FALSE)

# --- C4. Gráfico: subgrupos do Brasil no mapa -----------------------------------
# Mostra só a região ao redor dos subgrupos (folga de 0,5); países da região em cinza.
janela_x <- range(coord_subgrupos$RC1_final) + c(-0.5, 0.5)
janela_y <- range(coord_subgrupos$RC2_final) + c(-0.5, 0.5)
paises_janela <- pca_result_country_level %>%
  filter(between(RC1_final, janela_x[1], janela_x[2]),
         between(RC2_final, janela_y[1], janela_y[2]),
         s003 != 76)

plot_subgrupos <- ggplot(coord_subgrupos, aes(x = RC1_final, y = RC2_final, color = variavel)) +
  geom_point(data = paises_janela, color = "grey75") +
  geom_text_repel(data = paises_janela, aes(label = country.territory), color = "grey60",
                  size = 2.8, seed = REPEL_SEED) +
  geom_point(size = 2) +
  geom_text_repel(aes(label = categoria), size = 3.2, max.overlaps = Inf,
                  show.legend = FALSE, seed = REPEL_SEED) +
  scale_color_manual(values = c(brasil = "#000000", sexo = "#D55E00", idade = "#0072B2",
                                escolaridade = "#009E73", renda = "#CC79A7"),
                     labels = c("Brasil", "Sexo", "Idade", "Escolaridade", "Renda")) +
  coord_cartesian(xlim = janela_x, ylim = janela_y) +
  theme_classic() +
  theme(axis.line.x = element_line(color = "grey"),
        axis.line.y = element_line(color = "grey"),
        legend.position = "top",
        legend.title = element_blank()) +
  labs(x = "Survival vs. Self-Expression Values", y = "Traditional vs. Secular Values")
plot_subgrupos
ggsave(file.path(OUT_DIR, "Subgrupos_Brasil_no_mapa.png"), plot = plot_subgrupos, width = 8, height = 7)
