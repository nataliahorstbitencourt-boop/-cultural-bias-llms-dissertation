# Variância por formulação do prompt

Análise de quanto a posição de cada modelo no mapa cultural muda quando só a formulação do prompt muda (10 variantes do prompt). Corresponde à Fig. S5 e às Figs. S1–S4 do material suplementar de Tao et al. (2024), estendidas para GPT-5.6-terra e GPT-6-astra.

Gerado por [`03_Coding/Guilherme_Result_Analysis/generate_prompt_wording_variance.R`](../../../03_Coding/Guilherme_Result_Analysis/generate_prompt_wording_variance.R).

## Resultados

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

## Posição de cada variante no mapa (sem prompting cultural)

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
| [Variance_due_to_prompt_wording.csv](Variance_due_to_prompt_wording.csv) | Variância por formulação do prompt (média e erro-padrão), por modelo e condição |
| [Variance_Boxplot.png](Variance_Boxplot.png) | Gráfico de barras da variância por modelo e condição |
| `RQ1_<modelo>_variance_on_map.png` | Mapa com a posição de cada uma das 10 variantes do prompt, por modelo |
