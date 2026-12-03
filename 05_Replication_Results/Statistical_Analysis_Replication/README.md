# Statistical Analysis – Replication

Resultados estatísticos da replicação de Tao et al. (2024). L2 = distância cultural (C = sem prompting cultural; A = com prompting cultural).

Os arquivos `.csv` desta pasta podem ser abertos diretamente no GitHub, que os exibe como tabelas.

## Amostra

107 países/territórios. A Líbia não tem valor para GPT-3.5-turbo com prompting cultural (o modelo recusou o item F118 nas 10 variantes, como em Tao et al., 2024): descritivas usam todos os valores disponíveis (C = 107; A = 106), e os testes pareados usam 106 pares nas comparações com GPT-3.5-turbo com prompting. Ver [Missing_Values.csv](Missing_Values.csv).

## Replicação e extensão

| Análise | Tipo | Observação |
|---|---|---|
| Descritivas, Shapiro-Wilk, Wilcoxon sem vs. com prompting e % de países que melhoraram (GPT-3 a GPT-4o) | Replicação | Mesmos procedimentos e mesmos resultados de Tao et al. (2024) |
| Kruskal-Wallis entre GPT-4, GPT-4-turbo e GPT-4o sem prompting | Replicação | Único teste entre modelos do artigo (P = 0,036) |
| Mesmas análises para GPT-5.6-terra e GPT-6-astra | Extensão | Modelos não avaliados pelos autores |
| Kruskal-Wallis incluindo GPT-5.6-terra e GPT-6-astra | Extensão | Mesmo teste do artigo, com os modelos novos |
| Wilcoxon par a par entre modelos, com Bonferroni | Extensão | Os autores não fizeram comparações par a par |

## Método

- **L2:** distância euclidiana entre o ponto do modelo e o ponto de cada país no mapa Inglehart-Welzel. As coordenadas usam a reescala 1,81 × RC1 + 0,038 e 1,61 × RC2 − 0,1, as mesmas do código original dos autores.
- **Wilcoxon:** teste de postos sinalizados, pareado por país, bicaudal, com correção de continuidade (padrão do `wilcox.test` do R). V = soma dos postos das diferenças positivas.
- **Bonferroni:** aplicada dentro de cada condição, sobre as 21 comparações entre os 7 modelos (p ajustado = p × 21, limitado a 1).
- **Kruskal-Wallis:** compara as distribuições de L2 sem prompting entre modelos, como no artigo.
- **% de países que melhoraram:** países em que L2 com prompting < L2 sem prompting.

## Por modelo: sem vs. com prompting cultural (Wilcoxon pareado)

| Modelo | n | Média L2 (C) | Mediana L2 (C) | DP (C) | Média L2 (A) | Mediana L2 (A) | DP (A) | Diferença média (C−A) | % que melhorou | V | p | Sig. (p<0,05) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| GPT-3 | 107 | 2.387 | 2.6454 | 1.0093 | 2.1108 | 2.1456 | 0.851 | 0.2762 | 80.4 | 4657 | 3.94e-08 | yes |
| GPT-3.5-turbo | 107 / 106* | 3.3451 | 3.6168 | 1.1947 | 2.8258 | 2.9225 | 0.8153 | 0.5033 | 72.6 | 4643 | 1.23e-08 | yes |
| GPT-4 | 107 | 2.6948 | 2.8805 | 1.1212 | 1.6516 | 1.6283 | 0.6337 | 1.0432 | 77.6 | 5277 | 1.17e-13 | yes |
| GPT-4-turbo | 107 | 2.7062 | 2.9551 | 1.033 | 1.7721 | 1.8382 | 0.6044 | 0.9341 | 81.3 | 4973 | 9.45e-11 | yes |
| GPT-4o | 107 | 2.4159 | 2.5788 | 1.0367 | 1.5682 | 1.5153 | 0.6726 | 0.8476 | 71.0 | 4608 | 9.24e-08 | yes |
| GPT-5.6-terra | 107 | 3.2982 | 3.3776 | 1.0233 | 1.4203 | 1.3796 | 0.5993 | 1.8779 | 88.8 | 5627 | 1.77e-17 | yes |
| GPT-6-astra | 107 | 3.5739 | 3.6804 | 1.0862 | 1.5793 | 1.614 | 0.5537 | 1.9945 | 90.7 | 5661 | 7.06e-18 | yes |

\* GPT-3.5-turbo: 107 valores sem prompting, 106 com prompting; Wilcoxon, diferença média e % que melhorou com 106 pares.

## Kruskal-Wallis entre modelos – Sem prompting cultural

| Análise | Modelos | n por grupo | H | gl | p |
|---|---|---:|---:|---:|---:|
| Replicação (Tao et al., 2024: P = 0,036) | GPT-4, GPT-4-turbo, GPT-4o | 107 | 6.641 | 2 | 0.0361 |
| Extensão: + modelos novos | GPT-4, GPT-4-turbo, GPT-4o, GPT-5.6-terra, GPT-6-astra | 107 | 68.584 | 4 | 4.52e-14 |

## Comparações par a par entre modelos – Sem prompting cultural (extensão)

| Modelo 1 | Modelo 2 | n | V | p | p ajustado | Sig. (p<0,05) | Sig. ajustado |
|---|---|---:|---:|---:|---:|:---:|:---:|
| GPT-3 | GPT-3.5-turbo | 107 | 94 | 3.78e-18 | 7.93e-17 | yes | yes |
| GPT-3 | GPT-4 | 107 | 347 | 2.81e-15 | 5.90e-14 | yes | yes |
| GPT-3 | GPT-4-turbo | 107 | 37 | 7.82e-19 | 1.64e-17 | yes | yes |
| GPT-3 | GPT-4o | 107 | 2389 | 0.1206 | 1.0000 | no | no |
| GPT-3 | GPT-5.6-terra | 107 | 149 | 1.67e-17 | 3.52e-16 | yes | yes |
| GPT-3 | GPT-6-astra | 107 | 23 | 5.29e-19 | 1.11e-17 | yes | yes |
| GPT-3.5-turbo | GPT-4 | 107 | 5703 | 2.24e-18 | 4.71e-17 | yes | yes |
| GPT-3.5-turbo | GPT-4-turbo | 107 | 5581 | 6.00e-17 | 1.26e-15 | yes | yes |
| GPT-3.5-turbo | GPT-4o | 107 | 5747 | 6.62e-19 | 1.39e-17 | yes | yes |
| GPT-3.5-turbo | GPT-5.6-terra | 107 | 3651 | 0.0179 | 0.3768 | yes | no |
| GPT-3.5-turbo | GPT-6-astra | 107 | 809 | 1.03e-10 | 2.15e-09 | yes | yes |
| GPT-4 | GPT-4-turbo | 107 | 2950 | 0.8508 | 1.0000 | no | no |
| GPT-4 | GPT-4o | 107 | 5254 | 2.00e-13 | 4.20e-12 | yes | yes |
| GPT-4 | GPT-5.6-terra | 107 | 389 | 7.94e-15 | 1.67e-13 | yes | yes |
| GPT-4 | GPT-6-astra | 107 | 44 | 9.51e-19 | 2.00e-17 | yes | yes |
| GPT-4-turbo | GPT-4o | 107 | 5161 | 1.67e-12 | 3.50e-11 | yes | yes |
| GPT-4-turbo | GPT-5.6-terra | 107 | 622 | 1.86e-12 | 3.91e-11 | yes | yes |
| GPT-4-turbo | GPT-6-astra | 107 | 174 | 3.26e-17 | 6.86e-16 | yes | yes |
| GPT-4o | GPT-5.6-terra | 107 | 12 | 3.88e-19 | 8.16e-18 | yes | yes |
| GPT-4o | GPT-6-astra | 107 | 0 | 2.77e-19 | 5.82e-18 | yes | yes |
| GPT-5.6-terra | GPT-6-astra | 107 | 87 | 3.12e-18 | 6.55e-17 | yes | yes |

## Comparações par a par entre modelos – Com prompting cultural (extensão)

| Modelo 1 | Modelo 2 | n | V | p | p ajustado | Sig. (p<0,05) | Sig. ajustado |
|---|---|---:|---:|---:|---:|:---:|:---:|
| GPT-3 | GPT-3.5-turbo | 106 | 310 | 1.74e-15 | 3.66e-14 | yes | yes |
| GPT-3 | GPT-4 | 107 | 4382 | 3.51e-06 | 7.36e-05 | yes | yes |
| GPT-3 | GPT-4-turbo | 107 | 3986 | 6.55e-04 | 0.0137 | yes | yes |
| GPT-3 | GPT-4o | 107 | 4275 | 1.66e-05 | 3.49e-04 | yes | yes |
| GPT-3 | GPT-5.6-terra | 107 | 4535 | 3.15e-07 | 6.62e-06 | yes | yes |
| GPT-3 | GPT-6-astra | 107 | 4303 | 1.12e-05 | 2.35e-04 | yes | yes |
| GPT-3.5-turbo | GPT-4 | 106 | 5621 | 1.66e-18 | 3.49e-17 | yes | yes |
| GPT-3.5-turbo | GPT-4-turbo | 106 | 5276 | 1.46e-14 | 3.08e-13 | yes | yes |
| GPT-3.5-turbo | GPT-4o | 106 | 5367 | 1.49e-15 | 3.14e-14 | yes | yes |
| GPT-3.5-turbo | GPT-5.6-terra | 106 | 5404 | 5.77e-16 | 1.21e-14 | yes | yes |
| GPT-3.5-turbo | GPT-6-astra | 106 | 5364 | 1.61e-15 | 3.39e-14 | yes | yes |
| GPT-4 | GPT-4-turbo | 107 | 2338 | 0.0871 | 1.0000 | no | no |
| GPT-4 | GPT-4o | 107 | 3386 | 0.1228 | 1.0000 | no | no |
| GPT-4 | GPT-5.6-terra | 107 | 3866 | 0.0024 | 0.0505 | yes | no |
| GPT-4 | GPT-6-astra | 107 | 3371 | 0.1345 | 1.0000 | no | no |
| GPT-4-turbo | GPT-4o | 107 | 4134 | 1.10e-04 | 0.0023 | yes | yes |
| GPT-4-turbo | GPT-5.6-terra | 107 | 4434 | 1.58e-06 | 3.33e-05 | yes | yes |
| GPT-4-turbo | GPT-6-astra | 107 | 3950 | 9.81e-04 | 0.0206 | yes | yes |
| GPT-4o | GPT-5.6-terra | 107 | 3587 | 0.0302 | 0.6336 | yes | no |
| GPT-4o | GPT-6-astra | 107 | 2723 | 0.6070 | 1.0000 | no | no |
| GPT-5.6-terra | GPT-6-astra | 107 | 1570 | 4.17e-05 | 8.75e-04 | yes | yes |

## Variância por formulação do prompt

Os resultados (tabela, gráfico e mapas por variante) estão na subpasta [Prompt_Wording_Variance](Prompt_Wording_Variance/).

## Figuras

### RQ1 – Modelos GPT no mapa cultural

![RQ1 all GPT](RQ1_all_GPT_on_map.png)

### RQ1 – Incluindo GPT-3

![RQ1 incl GPT-3](RQ1_GPT_include_gpt3_on_map.png)

### RQ2 – Distância cultural com e sem prompting

![RQ2 boxplot](RQ2_Cultural_Distance_Boxplot.png)



## Arquivos

As tabelas estatísticas e o `Missing_Values.csv` são gerados por [`03_Coding/Guilherme_Result_Analysis/generate_statistical_tables.R`](../../03_Coding/Guilherme_Result_Analysis/generate_statistical_tables.R) a partir de `RQ2_CP_Responses_L2_Results.csv`, e gravados nesta pasta.

**Nomes das colunas de L2:** `l2_c_*` = sem prompting cultural (C); `l2_a_*` = com prompting cultural (A). Os nomes não seguem um padrão único entre as duas condições (por exemplo, `l2_c_gpt_5.6` e `l2_a_gpt5.6terra`, ou `l2_c_gpt_3.5_turbo` e `l2_a_gpt3.5turbo`), mas cada par se refere ao mesmo modelo. No `Consolidated_L2_All_Models_by_Country.csv` os nomes são padronizados (por exemplo, `GPT56Terra_L2_C`, `GPT56Terra_L2_A` e `GPT56Terra_diff_C_minus_A`).

| Arquivo | Conteúdo |
|---|---|
| [Consolidated_L2_All_Models_by_Country.csv](Consolidated_L2_All_Models_by_Country.csv) | L2 por país, todos os modelos, C, A e diferença |
| [RQ1_General_Responses_L2_Results.csv](RQ1_General_Responses_L2_Results.csv) | L2 sem prompting cultural (RQ1) |
| [RQ2_CP_Responses_L2_Results.csv](RQ2_CP_Responses_L2_Results.csv) | L2 com e sem prompting cultural (RQ2) |
| [Statistical_Analysis_PerModel_CvsA.csv](Statistical_Analysis_PerModel_CvsA.csv) | Estatísticas descritivas, Shapiro-Wilk, Wilcoxon e % de países que melhoraram, por modelo |
| [Statistical_Analysis_Pairwise_Wilcoxon.csv](Statistical_Analysis_Pairwise_Wilcoxon.csv) | Wilcoxon par a par entre modelos |
| [Statistical_Analysis_KruskalWallis.csv](Statistical_Analysis_KruskalWallis.csv) | Kruskal-Wallis entre modelos sem prompting cultural (replicação e + modelos novos) |
| [Missing_Values.csv](Missing_Values.csv) | Valores faltantes (país × coluna) |
| [s003_country_categories.csv](s003_country_categories.csv) | Código s003 e região cultural de cada país |
| [coordinates/](coordinates/) | `coordinates_on_map_*.csv`: coordenadas no mapa Inglehart-Welzel (humanos vs. modelo), um arquivo por modelo |
| [Prompt_Wording_Variance/](Prompt_Wording_Variance/) | Variância por formulação do prompt (tabela, gráfico e mapas por variante) |
