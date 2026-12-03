Scripts

generate_statistical_tables.R

O que faz: Gera as tabelas estatísticas da replicação (e da extensão com GPT-5.6-terra e GPT-6-astra) a partir das distâncias L2. Usa tidyverse.
- Statistical_Analysis_PerModel_CvsA.csv: descritivas, Shapiro-Wilk, Wilcoxon pareado sem vs. com prompting e % de países que melhoraram, por modelo
- Statistical_Analysis_Pairwise_Wilcoxon.csv: Wilcoxon par a par entre modelos, com Bonferroni (extensão)
- Statistical_Analysis_KruskalWallis.csv: Kruskal-Wallis sem prompting; linha 1 = replicação de Tao et al. (GPT-4, GPT-4-turbo, GPT-4o), linha 2 = extensão (+ GPT-5.6-terra e GPT-6-astra)
- Consolidated_L2_All_Models_by_Country.csv: L2 por país, sem e com prompting, e a diferença
- Missing_Values.csv: valores faltantes (Líbia sem GPT-3.5-turbo com prompting)

Como usar no RStudio: abrir o arquivo dentro do repositório clonado e clicar em Source (ou Ctrl+Shift+S). O script encontra a pasta do repositório sozinho; se não encontrar, defina REPO_DIR no início do script.

Como usar no terminal (se R estiver no PATH), de qualquer pasta dentro do repositório:
Rscript 03_Coding/Guilherme_Result_Analysis/generate_statistical_tables.R

Depende de: 05_Replication_Results/Statistical_Analysis_Replication/RQ2_CP_Responses_L2_Results.csv
Gera: os 5 CSVs acima, na mesma pasta (05_Replication_Results/Statistical_Analysis_Replication/). O README dessa pasta explica o que é replicação e o que é extensão, e os detalhes de cada teste.


identify_outliers.R

O que faz: Detecta países outliers usando dois métodos (IQR de Tukey e z-score > 2), para cada modelo e cada métrica (L2_C, L2_A, diff). Identifica também falhas de prompting (diff < 0) e outliers sistemáticos.

Como usar no RStudio: Abrir e clicar em Source.

Depende de: Results/Consolidated_L2_All_Models_by_Country.csv (dentro desta pasta). Atenção: a pasta Results/ foi removida e o Consolidated agora fica em 05_Replication_Results/Statistical_Analysis_Replication/; o caminho de leitura do script precisa ser ajustado antes de rodar.
Gera: os 4 CSVs em Results/Outliers/.

generate_prompt_wording_variance.R

O que faz: Análise de variância por formulação do prompt (Fig. S1–S5 do material suplementar de Tao et al., 2024), para GPT-3.5-turbo a GPT-6-astra. Para cada modelo, mede a distância média de cada uma das 10 variantes do prompt até a posição média do modelo no mapa, sem e com prompting cultural.
Como usar no RStudio: Abrir e clicar em Source. Se o generate_results_L2_coordinates.R já foi rodado na mesma sessão, usa os objetos da memória; se não, roda o script principal antes (precisa dos mesmos arquivos de entrada em PASTA_DADOS).

Depende de: objetos criados por generate_results_L2_coordinates.R (PCA, coordenadas dos modelos, PASTA_DADOS, OUT_DIR, RC1_SHIFT/RC2_SHIFT).
Gera em OUT_DIR: RQ1_<modelo>_variance_on_map.png (6 mapas), Variance_due_to_prompt_wording.csv e Variance_Boxplot.png. Os resultados conferidos estão em 05_Replication_Results/Statistical_Analysis_Replication/Prompt_Wording_Variance/.
