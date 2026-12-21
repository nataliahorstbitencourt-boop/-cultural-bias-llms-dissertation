# cultural-bias-llms-dissertation

Dados, códigos e resultados da dissertação de mestrado de Natália Horst (PPGCP/UFRGS), que replica Tao et al. (2024, *PNAS Nexus*) com o GPT-5.6 Terra e o GPT-6 Astra e estende a análise a subgrupos da população brasileira. O desenho do estudo, os métodos e os resultados estão no [guia do estudo](01_Study_Guidelines/README.md).

## Organização do repositório

```
cultural-bias-llms-dissertation/
├── 01_Study_Guidelines/                  guia do estudo e perguntas do mapa cultural
├── 02_Original_Article/                  materiais de Tao et al. (2024)
│   ├── original_codes/                   códigos Python e R do OSF
│   └── Original_Results_Study/           respostas, coordenadas e material suplementar
├── 03_Coding/                            códigos de coleta e de análise
│   ├── Coding_Replication/               coleta e scoring, sem e com cultural prompting
│   ├── Coding_Subgroups/                 coleta e scoring dos subgrupos
│   ├── Analysis_Replication/             mapa, L2 e testes estatísticos (R)
│   ├── Analysis_Subgroups/               posições e L2 dos subgrupos (R)
│   └── coding_pilot_01/                  código do Teste Piloto 1
├── 04_Pilots/                            testes piloto
│   └── Pilot_test_1/ … Pilot_test_4/
├── 05_Replication_Results/               resultados da replicação
│   ├── without_cultural_prompting/       respostas sem cultural prompting
│   ├── cultural_prompting/               respostas com cultural prompting
│   └── Replication_Results_Analysis/     coordenadas, L2, testes e figuras
└── 06_Subgroups/                         subgrupos do Brasil
    ├── Documents WVS-EVS/                questionários e Variables Report
    ├── Subgroup_Results/                 respostas e pontuações dos modelos
    └── Results_Analysis/                 posições no mapa e L2 por subgrupo
```

| Pasta | Conteúdo | Seção da dissertação |
|---|---|---|
| [`01_Study_Guidelines`](01_Study_Guidelines/) | Guia do estudo e as perguntas do mapa cultural | — |
| [`02_Original_Article`](02_Original_Article/) | Materiais de Tao et al. (2024): códigos, respostas, coordenadas (OSF, versão de out./2026, baixadas em 3/12/2026), material suplementar e as regras de *parsing* | 3.1 |
| [`03_Coding`](03_Coding/) | Coleta e *scoring* em Python (replicação e subgrupos); análises da replicação e dos subgrupos em R | 5.1–5.7 |
| [`04_Pilots`](04_Pilots/) | Os quatro testes piloto e as decisões que saíram deles | 5.4, Apêndice A |
| [`05_Replication_Results`](05_Replication_Results/) | Respostas brutas, sinalizadas e pontuadas dos modelos novos; coordenadas; L2; testes e figuras | 6 |
| [`06_Subgroups`](06_Subgroups/) | Questionários da WVS Brasil (ondas 5 a 7), respostas dos modelos para os 11 subgrupos, posições no mapa e L2 | 5.7, 6 |

## Ordem de execução

1. **Coleta e *scoring*:** `03_Coding/Coding_Replication/Without Cultural Prompting` e `03_Coding/Coding_Replication/With Cultural Prompting`, seguindo o `LEIAME.md` de cada pasta. É preciso uma chave da API da OpenAI e escolher o modelo em `Config.py`.
2. **Mapa, coordenadas e L2:** `03_Coding/Analysis_Replication/generate_results_L2_coordinates.R`. Os microdados, o `s003.csv` e as tabelas `S1` a `S6` precisam estar na pasta `PASTA_DADOS`.
3. **Testes estatísticos:** `generate_statistical_tables.R`; depois `identify_outliers.R` e `generate_prompt_wording_variance.R`.
4. **Subgrupos:** coleta e *scoring* em `03_Coding/Coding_Subgroups`; depois `03_Coding/Analysis_Subgroups/Subgroup_Analysis_Brazil.R` e `Subgroup_LLM_Positions_Brazil.R`.

> Os scripts em R usam caminhos absolutos (`PASTA_DADOS`, `OUT_DIR`, `LLM_DIR`) no início do arquivo. Ajuste esses caminhos para o seu computador antes de rodar. Os microdados da WVS e da EVS não estão no repositório e precisam ser baixados nos sites das pesquisas.

## Créditos

O código de coleta e pontuação das respostas dos modelos (pastas `03_Coding/Coding_Replication` e `03_Coding/Coding_Subgroups`) foi desenvolvido por **Guilherme Dorr**, que também rodou o Teste Piloto 2 (`04_Pilots/Pilot_test_2`).
