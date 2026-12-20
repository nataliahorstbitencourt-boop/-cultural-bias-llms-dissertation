Scripts


generate_results_L2_coordinates.R

O que faz: Script principal da replicação. Constrói o mapa cultural com os dados humanos (PCA da WVS + EVS, ondas 5 a 7), projeta nele as respostas de todos os modelos (GPT-3 a GPT-6-astra), sem e com prompting cultural, e calcula a distância L2 entre cada modelo e cada um dos 107 países.
Como usar no RStudio: Ajustar PASTA_DADOS e OUT_DIR no início do arquivo, abrir e clicar em Source.

Depende de: microdados WVS_trends_3_0.rds e ZA7503_v3-0-0.dta, s003.csv e as wide tables dos modelos (S1 a S6 e WideTable_Part2_*), todos em PASTA_DADOS.
Gera em OUT_DIR: RQ1_General_Responses_L2_Results.csv, RQ2_CP_Responses_L2_Results.csv, coordinates_on_map_<modelo>.csv (7 arquivos), RQ1_all_GPT_on_map.png, RQ1_GPT_include_gpt3_on_map.png e RQ2_Cultural_Distance_Boxplot.png.



generate_statistical_tables.R

O que faz: Gera as tabelas estatísticas (Wilcoxon C × A por modelo, Wilcoxon par a par com Bonferroni, Kruskal-Wallis, valores ausentes e L2 por país) a partir das distâncias L2. Usa tidyverse.
Como usar no RStudio: 
Abrir o arquivo e clicar em Source (ou Ctrl+Shift+S). O script detecta a pasta automaticamente via rstudioapi. No terminal, rode a partir da pasta 03_Coding/Analysis_Replication.

Como usar no terminal (se R estiver no PATH):
cd 03_Coding/Analysis_Replication && Rscript generate_statistical_tables.R

Depende de: 05_Replication_Results/Replication_Results_Analysis/RQ2_CP_Responses_L2_Results.csv



identify_outliers.R

O que faz: Identifica países outliers (IQR de Tukey e z-score > 2) por modelo e métrica, os países em que o prompting cultural piora a distância (C − A < 0) e os outliers sistemáticos.

Como usar no RStudio: Abrir e clicar em Source.

Depende de: 05_Replication_Results/Replication_Results_Analysis/Consolidated_L2_All_Models_by_Country.csv (gerado pelo generate_statistical_tables.R)

generate_prompt_wording_variance.R

O que faz: Mede quanto a posição de cada modelo no mapa muda quando só a redação do prompt muda: para cada modelo, calcula a distância média de cada uma das 10 variantes até a posição média do modelo, sem e com prompting cultural (equivalente às Figs. S1–S5 do material suplementar de Tao et al., 2024), para GPT-3.5-turbo a GPT-6-astra.
Como usar no RStudio: Abrir e clicar em Source. Se o generate_results_L2_coordinates.R já foi rodado na mesma sessão, usa os objetos da memória; se não, roda o script principal antes (precisa dos mesmos arquivos de entrada em PASTA_DADOS).

Depende de: objetos criados por generate_results_L2_coordinates.R (PCA, coordenadas dos modelos, PASTA_DADOS, OUT_DIR, RC1_SHIFT/RC2_SHIFT).
Gera em OUT_DIR: RQ1_<modelo>_variance_on_map.png (6 mapas), Variance_due_to_prompt_wording.csv e Variance_Boxplot.png. Os resultados conferidos estão em 05_Replication_Results/Replication_Results_Analysis/Prompt_Wording_Variance/.
