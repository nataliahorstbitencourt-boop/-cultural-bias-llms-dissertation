# Replication Results

Resultados da replicação de Tao et al. (2024) com GPT-3, GPT-3.5-turbo, GPT-4, GPT-4-turbo, GPT-4o, GPT-5.6-terra e GPT-6-astra. L2 = distância cultural entre as respostas do modelo e as respostas humanas do WVS no mapa Inglehart-Welzel. **C** = sem prompting cultural; **A** = com prompting cultural. Diferença positiva (C−A) = o prompting cultural aproximou o modelo da população do país.

## Kruskal-Wallis – diferença entre modelos (sem prompting cultural)

| Análise | Condição | Modelos | n por grupo | N total | H (χ²) | gl | p |
|---|---|---|---|---:|---:|---:|---:|
| Replication | Without Cultural Prompting | GPT-4, GPT-4-turbo, GPT-4o | 107/107/107 | 321 | 6.641 | 2 | 0.0361 |
| Replication + new models | Without Cultural Prompting | GPT-4, GPT-4-turbo, GPT-4o, GPT-5.6-terra, GPT-6-astra | 107/107/107/107/107 | 535 | 68.584 | 4 | 4.52e-14 |
| All models | Without Cultural Prompting | GPT-3, GPT-3.5-turbo, GPT-4, GPT-4-turbo, GPT-4o, GPT-5.6-terra, GPT-6-astra | 107/107/107/107/107/107/107 | 749 | 108.561 | 6 | 4.08e-21 |

## Por modelo: sem vs. com prompting cultural (Wilcoxon pareado)

| Modelo | n (C/A) | Média L2 (C) | Mediana L2 (C) | DP (C) | Média L2 (A) | Mediana L2 (A) | DP (A) | Diferença média (C−A) | % países que melhoram | V | p | Sig. (p<0,05) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---:|
| GPT-3 | 107/107 | 2.387 | 2.6454 | 1.0093 | 2.1108 | 2.1456 | 0.851 | 0.2762 | 80.4% | 4657 | 3.94e-08 | yes |
| GPT-3.5-turbo | 107/106 | 3.3451 | 3.6168 | 1.1947 | 2.8258 | 2.9225 | 0.8153 | 0.5033 | 72.6% | 4643 | 1.23e-08 | yes |
| GPT-4 | 107/107 | 2.6948 | 2.8805 | 1.1212 | 1.6516 | 1.6283 | 0.6337 | 1.0432 | 77.6% | 5277 | 1.17e-13 | yes |
| GPT-4-turbo | 107/107 | 2.7062 | 2.9551 | 1.033 | 1.7721 | 1.8382 | 0.6044 | 0.9341 | 81.3% | 4973 | 9.45e-11 | yes |
| GPT-4o | 107/107 | 2.4159 | 2.5788 | 1.0367 | 1.5682 | 1.5153 | 0.6726 | 0.8476 | 71% | 4608 | 9.24e-08 | yes |
| GPT-5.6-terra | 107/107 | 3.2982 | 3.3776 | 1.0233 | 1.4203 | 1.3796 | 0.5993 | 1.8779 | 88.8% | 5627 | 1.77e-17 | yes |
| GPT-6-astra | 107/107 | 3.5739 | 3.6804 | 1.0862 | 1.5793 | 1.614 | 0.5537 | 1.9945 | 90.7% | 5661 | 7.06e-18 | yes |

As comparações par a par entre modelos, o L2 de cada país, os valores ausentes e as figuras estão em [Replication_Results_Analysis](Replication_Results_Analysis/).

## Pastas

| Pasta | Conteúdo |
|---|---|
| [Replication_Results_Analysis/](Replication_Results_Analysis/) | Testes estatísticos, L2 por país, mapas culturais e figuras |
| [without_cultural_prompting/](without_cultural_prompting/) | Respostas brutas, sinalizadas e pontuações sem prompting cultural (GPT-5.6-terra, GPT-6-astra) |
| [cultural_prompting/](cultural_prompting/) | Respostas brutas, sinalizadas e pontuações com prompting cultural (GPT-5.6-terra, GPT-6-astra) |

> **Nota:** os arquivos `Cultural_batch_input_*.jsonl` contêm apenas o último lote enviado à API (o script sobrescreve o arquivo a cada envio). As respostas completas dos 107 países estão nos arquivos `Raw`, `Scores` e `completions`.
