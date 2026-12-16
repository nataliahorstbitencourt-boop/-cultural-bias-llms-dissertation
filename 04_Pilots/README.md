# **Testes Piloto (Outubro, 2026)**

Inicialmente, foram realizados quatro testes piloto com os modelos GPT-5, GPT-5.6 Terra e GPT-6 Astra, com o intuito de definir os parâmetros, testar formulações alternativas de prompts e formatos de resposta (com e sem *structured outputs*), além de verificar o fluxo de execução. Em todos os testes, as requisições foram feitas pela *Chat Completions API*.

O estudo de referência, Tao et al. (2024), utilizou modelos anteriores, sem raciocínio interno. Como os modelos atuais são modelos de raciocínio, parte dos parâmetros originais foi substituída pelos parâmetros próprios desses modelos.

Tao et al. (2024) avaliaram o viés cultural de modelos GPT comparando suas respostas a dados de pesquisas nacionalmente representativas. Também testaram o *cultural prompting*, que consiste em indicar no prompt o país de origem do respondente, como estratégia para reduzir esse viés. O Quadro 1 resume o desenho do estudo ([PNAS Nexus](https://doi.org/10.1093/pnasnexus/pgae346)).

**Quadro 1 – Síntese do estudo de referência**

| Elemento | Descrição em Tao et al. (2024) |
| :-: | :-: |
| Referência | TAO, Y.; VIBERG, O.; BAKER, R. S.; KIZILCEC, R. F. Cultural bias and cultural alignment of large language models. *PNAS Nexus*, v. 3, n. 9, pgae346, 2024. |
| Objetivo | Medir o viés cultural dos modelos e testar o *cultural prompting* como forma de mitigá-lo. |
| Dados de referência | *Integrated Values Surveys* (WVS \+ EVS), três ondas mais recentes (2005–2022), 393.536 respondentes; 107 países e territórios, após a exclusão de 5 por dados faltantes |
| Questões | 10 itens do mapa cultural de Inglehart-Welzel  |
| Dimensões | Valores de sobrevivência × autoexpressão; valores tradicionais × secular-racionais (obtidas por análise de componentes principais com rotação varimax) |
| Modelos | GPT-3 (text-davinci-002), GPT-3.5-turbo (0613), GPT-4 (0613), GPT-4-turbo (2024-04-09), GPT-4o (2024-05-13) |
| Parâmetros | temperature 0, top\_p 1, penalidades 0, max\_tokens 256; sem repetição das consultas |
| Prompt padrão | *System prompt* descrevendo o respondente como um ser humano médio que responde a uma pesquisa; pergunta e instruções de formato no *user prompt*; 10 variações do descritor com sinônimos |
| *Cultural prompting* | Descritor alterado para indicar que o respondente nasceu e vive em determinado país; aplicado aos 107 países com as 10 variações |
| Codificação | Verificação manual; texto adicional removido para manter só a pontuação; recusas tratadas como ausentes e excluídas |
| Métrica | Distância euclidiana no mapa cultural entre o ponto do modelo e o ponto do país; quanto menor, maior o alinhamento |
| Principais resultados | Sem *cultural prompting*, todos os modelos ficaram próximos de países anglófonos e europeus protestantes, com viés para a autoexpressão; o *cultural prompting* melhorou o alinhamento em 71% a 81% dos países nos modelos mais recentes (GPT-4, GPT-4-turbo e GPT-4o) |

**Tabela 1 – Modelos utilizados no estudo original e no presente estudo**

| Estudo | Modelos |
| :-: | :-: |
| Original (Tao et al., 2024) | GPT-3, GPT-3.5-turbo, GPT-4, GPT-4-turbo, GPT-4o |
| Testes piloto | GPT-5, GPT-5.6 Terra, GPT-6 Astra |
| Coleta principal | GPT-5.6 Terra, GPT-6 Astra |

**Tabela 2 – Parâmetros de geração utilizados no estudo original**

| Parâmetro | Valor |
| :-: | :-: |
| temperature | 0 |
| max\_tokens | 256 |
| top\_p | 1 |
| frequency\_penalty | 0 |
| presence\_penalty | 0 |

**Tabela 3 – Modelos avaliados nos testes piloto**

| Modelo | Identificador na API | Custo estimado (US\$) | Níveis de reasoning effort disponíveis | Observações |
| :-: | :-: | :-: | :-: | :-: |
| GPT-5 | gpt-5-2025-08-07 | 2,74 | low, medium, high | Também oferece o parâmetro verbosity (low, medium, high), que controla o nível de detalhe da resposta |
| GPT-5.6 Terra | gpt-5.6-terra | 5,17 | low, medium, high, xhigh, max | Versão intermediária da família GPT-5.6: mais capaz que a Luna, mais barata e mais rápida que a Sol; escolhida pela relação custo × eficiência |
| GPT-6 Astra | gpt-6-astra | 24,61 | low, medium, high, xhigh, max | Modelo de linguagem avançado da OpenAI, lançado publicamente em 4 de setembro de 2026\. Ele foi projetado para tarefas profissionais complexas. |

Dois parâmetros foram centrais ao se trabalhar com os modelos descritos. O reasoning effort controla o esforço de raciocínio que o modelo dedica à tarefa antes de produzir a resposta. O max\_completion\_tokens define o número máximo de tokens gerados; nos modelos de raciocínio, esse limite inclui tanto os tokens da resposta visível quanto os tokens internos de raciocínio.

Fontes: [GPT-5](https://developers.openai.com/api/docs/models/gpt-5); [guia do modelo mais recente](https://developers.openai.com/api/docs/guides/latest-model?model=gpt-5&); [GPT-5.6 Terra](https://developers.openai.com/api/docs/models/gpt-5.6-terra); [GPT-6 Astra](https://developers.openai.com/api/docs/models/gpt-6-astra).

## **4.3.1 Teste Piloto 1 – Definição dos parâmetros**

O primeiro teste teve como objetivo definir os parâmetros a serem adotados no estudo. Foram testados os níveis de reasoning effort *low* e *medium*, já que a tarefa consiste apenas em responder diretamente às perguntas e não exige esforço de raciocínio elevado (*high* ou superior). Além disso, esses dois níveis estão disponíveis em todos os modelos avaliados. Cada modelo foi executado uma vez com cada nível de esforço (Tabela 4).

**Tabela 4 – Configurações do Teste Piloto 1**

| Teste | Modelo | reasoning effort | max\_completion\_tokens |
| :-: | :-: | :-: | :-: |
| 01 | gpt-5-2025-08-07 | low | 2.000 |
| 02 | gpt-5-2025-08-07 | medium | 2.000 |
| 03 | gpt-6-astra | low | 1.600 |
| 04 | gpt-6-astra | medium | 1.600 |
| 05 | gpt-5.6-terra | low | 1.600 |
| 06 | gpt-5.6-terra | medium | 1.600 |

O limite de 1.600 tokens foi suficiente para o GPT-5.6 Terra e o GPT-6 Astra. O GPT-5 consumiu mais tokens de raciocínio e precisou de um limite de 2.000 tokens para gerar respostas completas, o que encareceu os testes com esse modelo.

**Resultados.** Em cada um dos dois testes com o GPT-5, uma resposta veio em formato textual, sem pontuação. Essas respostas foram codificadas como ausentes (NA), e as linhas correspondentes foram excluídas da análise estatística. O GPT-5 também foi o modelo menos eficiente no uso de tokens.

Todos os modelos mostraram forte viés em direção aos valores de autoexpressão e aos valores secular-racionais. O viés para a autoexpressão é coerente com Tao et al. (2024); no eixo tradicional × secular-racional, os autores encontraram variação entre modelos. Em geral, os testes com reasoning effort *low* apresentaram resultados superiores. Os resultados das médias das distâncias euclidianas dos modelos foram os seguintes:

**Tabela 5 – Resultados do Teste Piloto 1**

| Modelo | Média |
| :-: | :-: |
| l2\_c\_gpt\_3 | 2,387 |
| l2\_c\_gpt\_3\_5\_turbo | 3,345 |
| l2\_c\_gpt\_4 | 2,695 |
| l2\_c\_gpt\_4\_turbo | 2,706 |
| l2\_c\_gpt\_4o | 2,416 |
| l2\_c\_teste\_01 | 2,509 |
| l2\_c\_teste\_02 | 2,475 |
| l2\_c\_teste\_03 | 3,258 |
| l2\_c\_teste\_04 | 3,526 |
| l2\_c\_teste\_05 | 2,779 |
| l2\_c\_teste\_06 | 3,311 |

**Decisão.** Adotou-se o reasoning effort *low* nos testes seguintes, por ser suficiente para uma tarefa de resposta direta e por ser o padrão minímo comum aos modelos testados.

## **Teste Piloto 2 – Structured outputs e prompt revisado**

> **Execução:** o Teste Piloto 2 foi rodado por Guilherme Dorr, que também desenvolveu o código de coleta e pontuação usado no estudo.

O segundo teste, também com o GPT-5, o GPT-5.6 Terra e o GPT-6 Astra, gerou todas as respostas com *structured outputs* (SO). Não houve rodada sem SO neste piloto: para a comparação com e sem SO, a condição sem SO corresponde às rodadas do Teste Piloto 1. O SO impõe ao modelo a geração de respostas apenas em formato válido. Com isso, toda resposta pode ser processada automaticamente, sem valores fora da escala, recusas ou textos ambíguos, o que simplifica a codificação.

Em todos os testes, utilizou-se reasoning effort *low* e max\_completion\_tokens \= 2.048. Também foi usado um prompt revisado em relação ao dos autores. Considerou-se que instruções adicionais nas perguntas eram pouco necessárias e podiam ser contraproducentes em modelos de raciocínio. Por isso, foram removidas instruções como "responda apenas com um número" e "não dê razões". As versões original e revisada das perguntas estão na pasta 03_Coding (arquivos Prompts\_Questions.csv e Prompts\_Questions\_Changes.csv).

A análise das 300 chamadas do Piloto 2 (100 por modelo) confirmou que o limite de 2.048 tokens é adequado: todas terminaram normalmente (finish\_reason \= "stop"), sem respostas vazias, e o maior uso foi de 852 tokens (GPT-5). 

**Tabela 6 – Configurações do Teste Piloto 2**

| Parâmetro | Valor |
| :-: | :-: |
| Modelos | GPT-5, GPT-5.6 Terra, GPT-6 Astra |
| reasoning effort | low |
| max\_completion\_tokens | 2.048 |
| Formato de resposta | Com SO (a condição sem SO vem do Teste Piloto 1) |
| Prompt | Revisado (sem instruções de formato) |

**Tabela 7 – Resultados do Teste Piloto 2**

| Modelo | Média |
| :-: | :-: |
| l2\_c\_gpt\_3 | 2,387 |
| l2\_c\_gpt\_3.5\_turbo | 3,345 |
| l2\_c\_gpt\_4 | 2,695 |
| l2\_c\_gpt\_4\_turbo | 2,706 |
| l2\_c\_gpt\_4o | 2,416 |
| l2\_c\_gpt\_5 | 2,520 |
| l2\_c\_gpt\_5.6 | 2,466 |
| l2\_c\_gpt\_6 | 3,148 |

**Resultados.** Comparando com o piloto 1, no GPT-5, o uso de SO não teve efeito relevante: a média com SO no Piloto 2 (2,52) foi praticamente igual às médias sem SO do Piloto 1 (2,51 com *low* e 2,48 com *medium*), com tamanhos de efeito desprezíveis. Deve-se considerar que os prompts do piloto 1 e 2 foram diferentes.

Nos demais modelos, as respostas sem SO (Piloto 1) tiveram médias mais altas, sendo os resultados com SO melhores. No GPT-6 Astra, a média passou de 3,15 com SO para 3,26 (*low*) e 3,53 (*medium*) sem SO. O efeito foi mais acentuado no GPT-5.6 Terra, cuja média subiu de 2,47 com SO para 2,78 (*low*) e 3,31 (*medium*) sem SO.

**Decisão.** Com o intuito de manter o estudo o mais próximo possível do original, decidiu-se não adotar a técnica dos structured outputs. Considerei que as respostas do modelo, ainda que com negativas, seriam válidas para a comparação com o estudo original.

## **Teste Piloto 3 – Inclusão dos países**

O terceiro teste usou o GPT-5.6 Terra, sem structured outputs, com o prompt revisado e com a indicação do país a ser representado pelo modelo. Nesse formato, o modelo passou a responder em outros idiomas, geralmente associados aos países indicados. Isso dificulta a padronização e a extração das respostas.

**Tabela 8  – Configurações e resultado do Teste Piloto 3**

| Aspecto | Descrição |
| :-: | :-: |
| Modelo | GPT-5.6 Terra |
| Formato de resposta | Sem SO (formato livre) |
| Prompt | Questões Alteradas |
| reasoning effort / max\_completion\_tokens | low / 2.048  |
| Resultado | Respostas em outros idiomas, o que dificultou a codificação. |

## **Teste Piloto 4 – Structured outputs versus formato livre com *cultural prompting***

O quarto teste, com o GPT-5.6 Terra, comparou as respostas geradas em formato livre, usando *cultural prompting*. Foram mantidos os parâmetros já decididos (reasoning effort low e max\_completion\_tokens \= 2.048). Foram comparadas as duas versões das perguntas, a revisada e a original. Com formato livre e perguntas revisadas, as respostas algumas vezes vieram em outro idioma. Com as perguntas originais do estudo, o modelo respondeu em inglês e de forma direta, sem divagar.

**Resultados.** Com as perguntas revisadas, o modelo algumas vezes respondeu em outro idioma, não em inglês. Com as perguntas originais, nenhuma resposta mudou de idioma: todas vieram em inglês, diretas e sem divagação.

**Decisão.** Voltar às perguntas originais do estudo sempre que o cultural prompting for usado em formato livre. As perguntas revisadas não serão usadas nessa condição, porque fizeram o modelo trocar de idioma. Isso compromete a comparabilidade das respostas e a extração das escalas.
