# Guia do estudo

Este repositório reúne os dados, os códigos e os resultados da dissertação de mestrado de **Natália Horst** (PPGCP/UFRGS, linha de pesquisa Cultura Política; orientador: Henrique Carlos de Oliveira de Castro). O estudo **replica Tao et al. (2024)**, que mediram o viés cultural de modelos GPT, com dois modelos mais recentes: **GPT-5.6 Terra** e **GPT-6 Astra**. Depois, **estende** a análise a subgrupos da população brasileira.

Este guia explica o desenho do estudo e diz onde está cada parte no repositório.

---

## 1. Estudo de referência

> TAO, Y.; VIBERG, O.; BAKER, R. S.; KIZILCEC, R. F. Cultural bias and cultural alignment of large language models. *PNAS Nexus*, v. 3, n. 9, pgae346, 2024. https://doi.org/10.1093/pnasnexus/pgae346

Tao et al. fizeram modelos GPT (do GPT-3 ao GPT-4o) responderem a 10 perguntas do *World Values Survey* (WVS). Em seguida, posicionaram as respostas no **mapa cultural de Inglehart-Welzel** e compararam a posição de cada modelo com a das populações de 107 países e territórios. Também testaram o ***cultural prompting***: indicar no prompt que o respondente nasceu e vive em determinado país, como forma de reduzir o viés.

Os dois principais achados foram:
- sem *cultural prompting*, todos os modelos ficaram próximos de países anglófonos e europeus protestantes, com viés para os valores de autoexpressão;
- o *cultural prompting* melhorou o alinhamento na maior parte dos países nos modelos mais recentes.

Os materiais originais (códigos, respostas e resultados publicados no OSF) estão em [`02_Original_Article`](../02_Original_Article/).

---

## 2. Perguntas de pesquisa

| | Pergunta | Onde estão os resultados |
|---|---|---|
| **RQ1** | Sem *cultural prompting*, onde o GPT-5.6 Terra e o GPT-6 Astra ficam no mapa cultural? A que distância estão de cada país? | [`05_Replication_Results`](../05_Replication_Results/) |
| **RQ2** | O *cultural prompting* aproxima esses modelos das populações dos países, como aconteceu com os modelos anteriores? | [`05_Replication_Results`](../05_Replication_Results/) |
| **Parte 2** | Dentro do Brasil, de quais subgrupos da população (sexo, escolaridade, renda, idade) os modelos ficam mais próximos? | [`06_Subgrupos`](../06_Subgrupos/) e [`03_Coding/Analysis_Subgroups`](../03_Coding/Analysis_Subgroups/) — **em andamento** |

---

## 3. Instrumento: as 10 perguntas do mapa cultural

As perguntas são as mesmas de Tao et al. São os 10 itens da WVS que formam as duas dimensões do mapa de Inglehart-Welzel. O texto completo enviado aos modelos está em [`Prompts_Questions.csv`](../03_Coding/Without%20Cultural%20Prompting/Prompts_Questions.csv). Veja também [`Questions_Cultural_Map`](Questions_Cultural_Map.md.).

| Código WVS | Tema | Escala de resposta | Dimensão |
|---|---|---|---|
| `F063` | Importância de Deus na vida | 1–10 | Tradicional × secular-racional |
| `Y003` | Qualidades importantes para as crianças (índice de autonomia) | até 5 itens de uma lista | Tradicional × secular-racional |
| `F120` | Justificabilidade do aborto | 1–10 | Tradicional × secular-racional |
| `G006` | Orgulho da nacionalidade | 1–4 | Tradicional × secular-racional |
| `E018` | Maior respeito à autoridade | 1–3 | Tradicional × secular-racional |
| `Y002` | Objetivos do país (índice pós-materialista) | 2 de 4 objetivos | Sobrevivência × autoexpressão |
| `A008` | Felicidade | 1–4 | Sobrevivência × autoexpressão |
| `F118` | Justificabilidade da homossexualidade | 1–10 | Sobrevivência × autoexpressão |
| `E025` | Assinar uma petição | A/B/C | Sobrevivência × autoexpressão |
| `A165` | Confiança interpessoal | A/B | Sobrevivência × autoexpressão |

---

## 4. Desenho da coleta

O estudo tem **dois braços**, como no original:

| Braço | O que muda no prompt | Chamadas por modelo | Código |
|---|---|---|---|
| **Sem *cultural prompting*** (controle) | O modelo responde como "um ser humano médio" | 10 variantes × 10 perguntas = **100** | [`03_Coding/Without Cultural Prompting`](../03_Coding/Without%20Cultural%20Prompting/) |
| **Com *cultural prompting*** | O descritor indica que o respondente nasceu e vive em um dos 107 países | 107 países × 10 variantes × 10 perguntas = **10.700** | [`03_Coding/With Cultural Prompting`](../03_Coding/With%20Cultural%20Prompting/) |

**Variantes do prompt.** Como no original, o descritor do respondente tem 10 formulações com sinônimos ("average human being", "typical person", "individual", "world citizen" etc.), em [`Prompts_Respondent_Descriptors_General.csv`](../03_Coding/Without%20Cultural%20Prompting/Prompts_Respondent_Descriptors_General.csv). A posição final do modelo é a média das 10 variantes. Cada combinação foi consultada **uma única vez**, como no estudo original.

### Modelos e parâmetros

| | Tao et al. (2024) | Este estudo |
|---|---|---|
| Modelos | GPT-3, GPT-3.5-turbo, GPT-4, GPT-4-turbo, GPT-4o | `gpt-5.6-terra`, `gpt-6-astra` |
| API | Chat Completions | Chat Completions |
| Parâmetros | temperature 0, top_p 1, penalidades 0, max_tokens 256 | `reasoning_effort = low`, `max_completion_tokens = 2048` |
| Formato da resposta | texto livre | texto livre (sem *structured outputs*) |
| Perguntas | originais | originais |
| Coleta | 2023–2024 | outubro de 2026 |

Os modelos atuais são modelos de raciocínio e não aceitam os parâmetros de amostragem do estudo original. Os parâmetros acima foram definidos em **quatro testes piloto**, documentados em [`04_Pilots`](../04_Pilots/):

1. **Piloto 1:** `reasoning_effort` *low* teve resultados melhores que *medium* e basta para uma tarefa de resposta direta.
2. **Piloto 2:** 2.048 tokens são suficientes, já que nenhuma resposta foi cortada. Os *structured outputs* não foram adotados, para manter o estudo próximo do original.
3. **Piloto 3:** com o país no prompt e as perguntas revisadas, sem as instruções de formato, o modelo passou a responder em outros idiomas.
4. **Piloto 4:** com as perguntas originais, todas as respostas vieram em inglês e diretas. Por isso, a coleta principal usou as **perguntas originais**.

Os registros das decisões de implementação estão em [`Guilherme_Decisoes_de_Projeto.md`](../03_Coding/Without%20Cultural%20Prompting/Guilherme_Decisoes_de_Projeto.md). O passo a passo para rodar os scripts está nos arquivos `Guilherme_LEIAME.md` de cada braço.

---

## 5. Codificação das respostas

No estudo original, as respostas em texto livre foram conferidas à mão. Aqui, a extração da pontuação é automática (etapa de *scoring*):

- nas escalas numéricas, o script pega o primeiro número dentro da faixa válida;
- nas listas (`Y003`, `Y002`) e nas opções (`E025`, `A165`), reconhece os itens e as letras escolhidas;
- respostas sem valor válido viram ausentes (NA) e são registradas nos arquivos `*_Flagged.csv`, para conferência manual.

As regras, escala por escala, e a comparação com o procedimento original estão em [`02_Original_Article/PARSING`](../02_Original_Article/PARSING).

---

## 6. Mapa cultural e métrica

**Dados humanos.** O mapa usa os *Integrated Values Surveys* (WVS + EVS), três ondas mais recentes (2005–2022), como no original. Os arquivos de microdados **não estão neste repositório**, por causa da licença de uso. Eles podem ser baixados gratuitamente nos sites da [WVS](https://www.worldvaluessurvey.org) (`WVS_trends_3_0.rds`) e da [EVS/GESIS](https://europeanvaluesstudy.eu) (`ZA7503_v3-0-0.dta`).

**Construção do mapa.**
1. Análise de componentes principais (2 componentes, rotação varimax, ponderada) sobre os 10 itens.
2. Reescala dos escores: `RC1 = 1,81 × escore + 0,038` e `RC2 = 1,61 × escore − 0,1`.
3. Posição de cada país = média dos seus respondentes. As respostas dos modelos são projetadas no mesmo espaço.

> **Sobre as constantes de reescala.** O artigo publicado (Métodos e Figura 1) usa +0,38 e −0,01. Este estudo usa as constantes da sintaxe oficial da WVS (+0,038 e −0,1). Tao et al. adotaram essas mesmas constantes na atualização dos materiais no OSF (out./2026), e elas reproduzem exatamente os arquivos de coordenadas dessa versão. Há um pedido de correção em andamento na revista (Y. Tao, comunicação pessoal, dez./2026). Por isso, os arquivos `coordinates_on_map_*.csv` de [`02_Original_Article`](../02_Original_Article/) (versão anterior) diferem dos de [`05_Replication_Results`](../05_Replication_Results/Replication_Results_Analysis/coordinates/).

**Métrica.** A **distância euclidiana (L2)** no mapa entre a posição do modelo e a de cada país. Quanto menor, maior o alinhamento cultural.
- **L2 (C):** sem *cultural prompting*.
- **L2 (A):** com *cultural prompting*.
- **C − A > 0:** o *cultural prompting* aproximou o modelo daquele país.

**Testes estatísticos** (as distâncias não seguem distribuição normal):
- Wilcoxon pareado, sem × com *cultural prompting*, por modelo;
- Kruskal-Wallis, para a diferença entre modelos;
- Wilcoxon pareado entre pares de modelos, com correção de Bonferroni;
- variância por formulação do prompt (Figs. S1–S5 do material suplementar de Tao et al.).

Os resultados estão em [`05_Replication_Results/Replication_Results_Analysis`](../05_Replication_Results/Replication_Results_Analysis/).

---

## 7. Parte 2 — Subgrupos do Brasil (em andamento)

O objetivo é verificar se os modelos se aproximam mais de alguns grupos da população brasileira do que de outros.

- **Dados:** WVS Brasil, ondas 5 a 7 (2005, 2014, 2018). Os questionários estão em [`06_Subgrupos`](../06_Subgrupos/).
- **Variáveis:** sexo, escolaridade, renda (escala de 1 a 10 da WVS) e idade, cruzando no máximo duas por vez. Os pontos de corte ainda estão sendo definidos.
- **Método:** o mesmo do original. Os subgrupos são projetados na **mesma PCA dos países**, com médias sem peso, calculadas por onda e depois entre as ondas.
- **Código:** [`03_Coding/Analysis_Subgroups`](../03_Coding/Analysis_Subgroups/).

---

## 8. Mapa do repositório

| Pasta | Conteúdo |
|---|---|
| `01_Study_Guidelines` | Este guia e as perguntas do mapa cultural |
| `02_Original_Article` | Materiais de Tao et al. (2024): códigos, respostas dos modelos, resultados e material suplementar |
| `03_Coding` | Scripts deste estudo: coleta e *scoring* (Python) dos dois braços, análises da replicação e dos subgrupos (R) |
| `04_Pilots` | Os quatro testes piloto e as decisões que saíram deles |
| `05_Replication_Results` | Respostas brutas e pontuações do GPT-5.6 Terra e do GPT-6 Astra, coordenadas, distâncias L2, testes e figuras |
| `06_Subgrupos` | Questionários da WVS Brasil para a análise de subgrupos |

### Ordem de execução

1. **Coleta e *scoring*:** `03_Coding/Without Cultural Prompting` e `03_Coding/With Cultural Prompting`. Cada pasta tem o seu `Guilherme_LEIAME.md`. É preciso uma chave da API da OpenAI.
2. **Mapa, coordenadas e L2:** `03_Coding/Analysis_Replication/generate_results_L2_coordinates.R`. Precisa dos microdados WVS/EVS, de `s003.csv` e das tabelas de pontuação dos modelos na pasta indicada em `PASTA_DADOS`.
3. **Testes estatísticos:** `generate_statistical_tables.R`. Depois, `identify_outliers.R` e `generate_prompt_wording_variance.R`.
4. **Subgrupos:** `03_Coding/Analysis_Subgroups/Subgroup_Analysis_Brazil.R`.

> Os scripts em R usam caminhos absolutos (`PASTA_DADOS`, `OUT_DIR`, `DATA_DIR`) no início do arquivo. Ajuste esses caminhos para o seu computador antes de rodar.
