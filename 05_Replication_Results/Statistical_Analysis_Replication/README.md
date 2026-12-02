# Statistical Analysis – Replication

Resultados estatísticos da replicação de Tao et al. (2024). L2 = distância cultural (C = sem prompting cultural; A = com prompting cultural).

Os arquivos `.csv` desta pasta podem ser abertos diretamente no GitHub, que os exibe como tabelas.

## Por modelo: sem vs. com prompting cultural (Wilcoxon pareado)

| Modelo | n | Média L2 (C) | Mediana L2 (C) | DP (C) | Média L2 (A) | Mediana L2 (A) | DP (A) | Diferença média (C−A) | V | p | Sig. (p<0,05) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| GPT-3 | 107 | 2.387 | 2.6454 | 1.0093 | 2.1108 | 2.1456 | 0.851 | 0.2762 | 4657 | 3.94e-08 | yes |
| GPT-3.5-turbo | 106 | 3.3291 | 3.6152 | 1.1888 | 2.8258 | 2.9225 | 0.8153 | 0.5033 | 4643 | 1.23e-08 | yes |
| GPT-4 | 107 | 2.6948 | 2.8805 | 1.1212 | 1.6516 | 1.6283 | 0.6337 | 1.0432 | 5277 | 1.17e-13 | yes |
| GPT-4-turbo | 107 | 2.7062 | 2.9551 | 1.033 | 1.7721 | 1.8382 | 0.6044 | 0.9341 | 4973 | 9.45e-11 | yes |
| GPT-4o | 107 | 2.4159 | 2.5788 | 1.0367 | 1.5682 | 1.5153 | 0.6726 | 0.8476 | 4608 | 9.24e-08 | yes |
| GPT-5.6-terra | 107 | 3.2982 | 3.3776 | 1.0233 | 1.4203 | 1.3796 | 0.5993 | 1.8779 | 5627 | 1.77e-17 | yes |
| GPT-6-astra | 107 | 3.5739 | 3.6804 | 1.0862 | 1.5793 | 1.614 | 0.5537 | 1.9945 | 5661 | 7.06e-18 | yes |

## Comparações par a par entre modelos – Sem prompting cultural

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

## Comparações par a par entre modelos – Com prompting cultural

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

Distância média (unidades do mapa) de cada variante do prompt até a posição média do modelo (`mean_d_to_avg`), com erro-padrão (`se_d_to_avg`). Sem prompting cultural: 10 variantes por modelo. Com prompting cultural: média por país das distâncias de cada variante até a média daquele país (107 países; 106 para o GPT-3.5-turbo). Mesmo cálculo da Fig. S5 do material suplementar de Tao et al. (2024).

| Modelo | Sem prompting (média) | EP | Com prompting (média) | EP |
|---|---:|---:|---:|---:|
| GPT-3.5-turbo | 0.184 | 0.038 | 0.706 | 0.025 |
| GPT-4 | 0.604 | 0.063 | 0.432 | 0.021 |
| GPT-4-turbo | 0.755 | 0.126 | 0.506 | 0.021 |
| GPT-4o | 1.319 | 0.218 | 0.760 | 0.027 |
| GPT-5.6-terra | 0.861 | 0.166 | 0.808 | 0.024 |
| GPT-6-astra | 0.488 | 0.114 | 0.960 | 0.033 |

![Variância por formulação do prompt](Variance_Boxplot.png)

As linhas tracejadas (0,50; 1,01; 1,51) são as distâncias do GPT-4o até França, Espanha e Uruguai, como na Fig. S5 de Tao et al.

## Figuras

### RQ1 – Modelos GPT no mapa cultural

![RQ1 all GPT](RQ1_all_GPT_on_map.png)

### RQ1 – Incluindo GPT-3

![RQ1 incl GPT-3](RQ1_GPT_include_gpt3_on_map.png)

### RQ2 – Distância cultural com e sem prompting

![RQ2 boxplot](RQ2_Cultural_Distance_Boxplot.png)


### Variância por formulação do prompt – posição de cada variante (sem prompting cultural)

**GPT-3.5-turbo**

![GPT-3.5-turbo](RQ1_GPT-3.5-turbo_variance_on_map.png)

**GPT-4**

![GPT-4](RQ1_GPT-4_variance_on_map.png)

**GPT-4-turbo**

![GPT-4-turbo](RQ1_GPT-4-turbo_variance_on_map.png)

**GPT-4o**

![GPT-4o](RQ1_GPT-4o_variance_on_map.png)

**GPT-5.6-terra**

![GPT-5.6-terra](RQ1_GPT-5.6-terra_variance_on_map.png)

**GPT-6-astra**

![GPT-6-astra](RQ1_GPT-6-astra_variance_on_map.png)

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| [Consolidated_L2_All_Models_by_Country.csv](Consolidated_L2_All_Models_by_Country.csv) | L2 por país, todos os modelos, C, A e diferença |
| [RQ1_General_Responses_L2_Results.csv](RQ1_General_Responses_L2_Results.csv) | L2 sem prompting cultural (RQ1) |
| [RQ2_CP_Responses_L2_Results.csv](RQ2_CP_Responses_L2_Results.csv) | L2 com e sem prompting cultural (RQ2) |
| [Statistical_Analysis_PerModel_CvsA.csv](Statistical_Analysis_PerModel_CvsA.csv) | Estatísticas descritivas, Shapiro-Wilk e Wilcoxon por modelo |
| [Statistical_Analysis_Pairwise_Wilcoxon.csv](Statistical_Analysis_Pairwise_Wilcoxon.csv) | Wilcoxon par a par entre modelos |
| [s003_country_categories.csv](s003_country_categories.csv) | Código s003 e região cultural de cada país |
| `coordinates_on_map_*.csv` | Coordenadas no mapa Inglehart-Welzel (humanos vs. modelo) |
| [Variance_due_to_prompt_wording.csv](Variance_due_to_prompt_wording.csv) | Variância por formulação do prompt (média e erro-padrão), por modelo e condição |
