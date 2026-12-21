# cultural-bias-llms-dissertation

Dados, códigos e resultados da dissertação de mestrado de Natália Horst (PPGCP/UFRGS), que replica Tao et al. (2024, *PNAS Nexus*) com o GPT-5.6 Terra e o GPT-6 Astra e estende a análise a subgrupos da população brasileira. O desenho do estudo, os métodos e os resultados estão no [guia do estudo](01_Study_Guidelines/README.md).

## Organização do repositório

```mermaid
flowchart LR
    R["cultural-bias-llms-dissertation"]

    R --> G["01_Study_Guidelines<br/><i>guia do estudo e perguntas do mapa</i>"]
    R --> O["02_Original_Article<br/><i>materiais de Tao et al. (2024)</i>"]
    R --> C["03_Coding<br/><i>códigos de coleta e de análise</i>"]
    R --> P["04_Pilots<br/><i>testes piloto</i>"]
    R --> RR["05_Replication_Results<br/><i>resultados da replicação</i>"]
    R --> S["06_Subgroups<br/><i>subgrupos do Brasil</i>"]

    O --> O1["original_codes<br/><i>códigos Python e R do OSF</i>"]
    O --> O2["Original_Results_Study<br/><i>respostas, coordenadas e material suplementar</i>"]

    C --> C1["Coding_Replication<br/><i>coleta e scoring: sem e com cultural prompting</i>"]
    C --> C2["Coding_Subgroups<br/><i>coleta e scoring dos subgrupos</i>"]
    C --> C3["Analysis_Replication<br/><i>mapa, L2 e testes em R</i>"]
    C --> C4["Analysis_Subgroups<br/><i>posições e L2 dos subgrupos em R</i>"]
    C --> C5["coding_pilot_01<br/><i>código do Teste Piloto 1</i>"]

    P --> P1["Pilot_test_1 a Pilot_test_4"]

    RR --> RR1["without_cultural_prompting<br/><i>respostas sem cultural prompting</i>"]
    RR --> RR2["cultural_prompting<br/><i>respostas com cultural prompting</i>"]
    RR --> RR3["Replication_Results_Analysis<br/><i>coordenadas, L2, testes e figuras</i>"]

    S --> S1["Documents WVS-EVS<br/><i>questionários e Variables Report</i>"]
    S --> S2["Subgroup_Results<br/><i>respostas e pontuações dos modelos</i>"]
    S --> S3["Results_Analysis<br/><i>posições no mapa e L2 por subgrupo</i>"]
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
