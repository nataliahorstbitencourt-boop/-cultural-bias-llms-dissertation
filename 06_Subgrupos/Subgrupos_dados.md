## Análise de Representação de Subgrupos Sociodemográficos a partir do Mapa Cultural

Este documento registra a construção dos subgrupos sociodemográficos do Brasil usados para avançar na análise de Tao et al. (2024). Os subgrupos são definidos por sexo, idade, escolaridade e renda, uma variável por vez, com os dados da WVS para o Brasil nas ondas 5 (2006), 6 (2014) e 7 (2018), as mesmas do estudo original. A Tabela 1 compara as perguntas nos três questionários; a Tabela 2 descreve as variáveis harmonizadas do banco usadas nos subgrupos; e a Tabela 3 traz o tamanho de cada subgrupo. Ao final, estão descritos o procedimento, as conferências realizadas e observações sobre os resultados.

## **Tabela 1:** Diferenças entre os questionários do Brasil (WVS, ondas 5 a 7\)

| Variável | Aspecto | 2006 (onda 5\) | 2014 (onda 6\) | 2018 (onda 7\) |
| :---- | :---- | :---- | :---- | :---- |
| **Sexo** | Pergunta | V235 | V240 | Q260 |
|  | Registro | Anotado pelo entrevistador, sem perguntar | Anotado pelo entrevistador, sem perguntar | Anotado pelo entrevistador, sem perguntar |
|  | Códigos | 1 \= Feminino 2 \= Masculino | 1 \= Masculino 2 \= Feminino | 1 \= Masculino 2 \= Feminino |
|  | Variável no banco | x001 (padronizada: 1 \= homem, 2 \= mulher) | x001 | x001 |
| **Idade** | Pergunta | V236: ano de nascimento ("19\_\_") V237: idade em anos | V241: ano de nascimento ("19\_\_") V242: idade em anos | Q261: ano de nascimento (campo aberto) Q262: idade em anos |
|  | Variável no banco | x003, x003r, x003r2 | x003, x003r, x003r2 | x003, x003r, x003r2 |
| **Escolaridade** | Pergunta | V238: "Qual o nível educacional mais alto que o(a) Sr(a) atingiu?" | V248: "Qual é o maior nível educacional que o(a) Sr(a) atingiu?" | Q275: "Qual é o maior nível educacional que o(a) Sr(a), seu esposo(a), sua mãe e seu pai alcançaram?" |
|  | Instrução ao entrevistador | Nenhuma no questionário brasileiro (o questionário-mestre da onda 5 previa registrar, para estudantes, o nível que esperam completar; R5 p. 136\) | Se for estudante, assinalar o nível que espera completar | Somente o nível completo para o qual tem diploma |
|  | Categorias | 7 categorias: 1 Não frequentou a escola 2 Fundamental incompleto 3 Fundamental completo 4 Médio incompleto 5 Médio completo 8 Superior incompleto 9 Superior completo | 9 categorias: 1 Não frequentou a escola 2 Fundamental incompleto 3 Fundamental completo 4 Médio profissionalizante incompleto 5 Médio profissionalizante completo 6 Médio incompleto 7 Médio completo 8 Superior incompleto 9 Superior completo | 7 categorias: 0 Não frequentou a escola/pré-escola 1 1ª a 4ª série 2 5ª a 8ª série 3 Ensino médio 6 Superior (graduação) 7 Mestrado 8 Doutorado |
|  | Variável no banco | x025 (8 categorias WVS) | x025 (8 categorias WVS) | x025a\_01 (ISCED 2011); x025 não preenchida |
| **Renda** | Pergunta | V253 (cartão AE) | V239 (cartão AK) | Q288 |
|  | Escala | "Escala de salários", de 1 (nível mais baixo) a 10 (nível mais alto) do Brasil | "Escala de rendimentos", de 1 (grupo mais baixo) a 10 (grupo mais alto) no Brasil | Igual a 2014 |
|  | O que entra na conta | "Contando com o salário de toda a família" | "Todos os salários, vencimentos, pensões e outros rendimentos que sua família recebe" | Igual a 2014 |
|  | Posição no questionário | Seção Demografia | Logo antes da seção Demografia | Seção Demografia |
|  | Variável no banco | x047\_wvs (1 a 10\) | x047\_wvs (1 a 10\) | x047\_wvs (1 a 10\) |

**Observação:** questionários da WVS aplicados no Brasil nas ondas 5, 6 e 7 (pasta 06\_Subgrupos do repositório) e WVS Trend File 1981–2022, versão 3.0 (linhas "Variável no banco").

**Diferenças que afetam a comparação:** só a escolaridade, que muda de categorias e de regra de registro entre as ondas. No sexo, muda apenas o código, e a WVS já padronizou no banco. A idade é a mesma pergunta nas três ondas. Na renda, a escala de 1 a 10 é a mesma; em 2006 o enunciado fala só de salário, e a partir de 2014 inclui pensões e outros rendimentos.

**Documentos de conferência do banco de dados:** 

* **Os questionários em português:** mostram o que o entrevistador perguntou de fato.  
* **O Variables Report:** explica o que é cada variável do banco (por exemplo, que `x001` é sexo).  
* **O Dicionário EVS/WVS:** diz de qual pergunta de cada ano veio cada variável (por exemplo, que x001 veio da V235 em 2006).  
* **Os três documentos de resultados do Brasil:** mostram, em porcentagens, como os brasileiros responderam cada pergunta em cada ano.

## **Tabela 2:** Variáveis harmonizadas do banco de dados usadas para a construção dos subgrupos

| Variável no banco | Categorias (VR) | Pergunta de origem (D) | Harmonização e fonte |
| :---- | :---- | :---- | :---- |
| **X001** Sexo | 1 \= Male 2 \= Female (VR p. 208\) | 2006: V235 2014: V240 2018: Q260 | Sem recodificação. A WVS padronizou o código: no questionário de 2006, 1 \= Feminino (Q); no banco, 1 \= Male nas três ondas (R5 p. 134; R6 p. 133; R7 p. 88). |
| **X003R2** Idade (3 faixas) | 1 \= 15 a 29 anos 2 \= 30 a 49 anos 3 \= 50 anos ou mais (VR p. 217\) | Derivada da idade em anos (X003): 2006: V237 2014: V242 2018: Q262 | Agrupamento da idade em anos, com os mesmos cortes nas três ondas (VR p. 217). Os documentos de resultados usam as mesmas faixas (R5 p. 136; R6 p. 134; R7 p. 89). Universo da amostra: 18 anos ou mais em 2006 e 2014 (R5; R6). Em 2018, a menor idade nos dados é 17 anos (64 entrevistados); por isso, a primeira faixa é apresentada como "17 a 29 anos". |
| **X025R** Escolaridade (3 níveis) | 1 \= Lower 2 \= Middle 3 \= Upper (VR p. 212\) | 2006: V238 (via X025) 2014: V248 (via X025) 2018: Q275 (via X025A\_01), recodificada na própria onda como Q275R | 2018, documentada: Lower \= ISCED 0 a 2; Middle \= ISCED 3; Upper ("Higher" no documento) \= ISCED 6 a 8 (R7 p. 93 e 94). 2006 e 2014, sem regra nos documentos oficiais; verificada nos dados: X025 \= −3, 1 e 2 em Lower; 3 a 6 em Middle; 7 e 8 em Upper. Atenção: o superior incompleto (X025 \= 7\) fica em Upper em 2006 e 2014; em 2018 essa categoria não existe (R5 p. 137; R6 p. 136; Q). |
| **X047R\_WVS** Renda (3 grupos) | 1 \= Low 2 \= Medium 3 \= High (VR p. 215\) | Derivada da escala de 1 a 10 (X047\_WVS): 2006: V253 (V253R) 2014: V239 (V239R) 2018: Q288 (Q288R) | 2018, documentada: Low \= 1 a 3; Medium \= 4 a 7; High \= 8 a 10 (R7 p. 99 e 100). 2006 e 2014: as variáveis recodificadas existem (D), mas os documentos de resultados não trazem sua distribuição; verificada nos dados: mesma regra nas três ondas. |

**Observação:** VR \= WVS Time Series 1981–2022 Variables Report v5.0; D \= Common EVS/WVS Dictionary (IVS 1981–2022), aba IVS\_EVS\_and\_WVS\_Variables; R5, R6 e R7 \= documentos de resultados do Brasil (WV5 Brazil 2006, WV6 Brasil 2014 e WVS Wave 7 Brazil v3.0); Q \= questionários brasileiros. Os dados analisados são do WVS Trend File, versão 3.0.



## **Tabela 3:** Tamanho dos subgrupos (n)

| Variável | Subgrupo | n válido 2006 | n válido 2014 | n válido 2018 | n válido total | n total | % válido |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| **Sexo** | Homem | 552 | 473 | 564 | 1.589 | 1.983 | 80,1 |
|  | Mulher | 778 | 769 | 664 | 2.211 | 2.765 | 80,0 |
| **Idade** | 17 a 29 anos | 411 | 330 | 331 | 1.072 | 1.309 | 81,9 |
|  | 30 a 49 anos | 557 | 494 | 449 | 1.500 | 1.867 | 80,3 |
|  | 50 anos ou mais | 361 | 418 | 447 | 1.226 | 1.570 | 78,1 |
|  | *(sem resposta)* | 1 | 0 | 1 | 2 | 2 | 100,0 |
| **Escolaridade** | Baixa | 627 | 532 | 491 | 1.650 | 2.123 | 77,7 |
|  | Média | 490 | 495 | 527 | 1.512 | 1.827 | 82,8 |
|  | Alta | 207 | 211 | 196 | 614 | 755 | 81,3 |
|  | *(sem resposta)* | 6 | 4 | 14 | 24 | 43 | 55,8 |
| **Renda** | Renda baixa | 499 | 402 | 485 | 1.386 | 1.699 | 81,6 |
|  | Renda média | 712 | 757 | 638 | 2.107 | 2.593 | 81,3 |
|  | Renda alta | 108 | 73 | 73 | 254 | 295 | 86,1 |
|  | *(sem resposta)* | 11 | 10 | 32 | 53 | 161 | 32,9 |

**Observação:** o n total é o número de entrevistados do subgrupo; o n válido é quantos deles responderam os 10 itens do mapa cultural e, por isso, entram no cálculo da posição do subgrupo no mapa; o % válido é n válido ÷ n total, nas três ondas somadas. Contagens sem peso. Faixas de renda: baixa \= 1 a 3, média \= 4 a 7, alta \= 8 a 10\. Total de 11 subgrupos.

## **Procedimento**

1. **Dados:** WVS Trend File (versão 3.0) e EVS Trend File (ZA7503, versão 3.0.0), ondas 5 a 7, com os 10 itens do mapa cultural, como no script original de Tao et al. Para o Brasil (s003 \= 76), foram acrescentadas as variáveis X001, X003R2, X025R e X047R\_WVS.  
2. **Mapa cultural:** uma única PCA (dois componentes, rotação varimax, ponderada por S017) com todos os respondentes da WVS e da EVS, sem alteração em relação ao script original. As correlações entre os itens são estimadas com exclusão pairwise, ou seja, cada par de itens usa todos os respondentes que responderam aos dois. Já as coordenadas individuais (RC1 e RC2) são calculadas apenas para quem respondeu os 10 itens; os demais ficam fora do cálculo das posições no mapa.  
3. **Subgrupos:** cada respondente brasileiro foi classificado em um subgrupo de cada variável. Quem respondeu "não sabe" ou não respondeu (códigos negativos) fica fora do subgrupo daquela variável, mas continua nos demais.  
4. **Tamanho dos subgrupos:** contagem, sem peso, de todos os entrevistados (n total) e dos que responderam os 10 itens (n válido) (Tabela 3).  
5. **Posição no mapa:** média das coordenadas individuais por subgrupo e onda e, depois, média das três ondas. Não se roda uma PCA nova, para que países, Brasil e subgrupos fiquem no mesmo mapa.

## **Conferências realizadas**

* **Perguntas e variáveis:** a correspondência foi conferida nos questionários brasileiros, no Variables Report, no Dicionário EVS/WVS e nos documentos de resultados (Tabelas 1 e 2).  
* **Regras de recodificação:** o cruzamento entre as variáveis de origem (X003, X025, X025A\_01 e X047\_WVS) e as harmonizadas não teve nenhum caso fora da regra.  
* **Mapa preservado:** a PCA usa as mesmas 10 colunas do script original, e a coordenada do Brasil calculada a partir dos respondentes é igual à do mapa.  
* **Consistência dos subgrupos:** em cada onda, a média dos subgrupos de cada variável, ponderada pelo n, reproduz a média do Brasil; todos os subgrupos têm dados nas três ondas.

## **Observações sobre os resultados**

* Escolaridade e idade são as variáveis que mais separam os subgrupos, sobretudo no eixo sobrevivência–autoexpressão. Sexo quase não diferencia.  
* **Renda alta:** o n é pequeno (108, 73 e 73 por onda) e a posição oscila bastante entre as ondas; deve ser lida com cautela.  
* **Deslocamento em 2018:** os subgrupos se movem em direção a valores seculares.  
* **Período:** a posição de cada subgrupo é uma média de 2006 a 2018\.