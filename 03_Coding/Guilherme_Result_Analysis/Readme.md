Scripts

generate_statistical_tables.py

O que faz: Gera as 3 tabelas estatísticas principais a partir do arquivo de distâncias L2 já existente.
Como usar:
python3 03_Coding/Guilherme_Result_Analysis/generate_statistical_tables.py

Depende de: 05_Replication_Results/Statistical_Analysis_Replication/RQ2_CP_Responses_L2_Results.csv
Gera: os 3 CSVs em Results/ descritos abaixo.


generate_statistical_tables.R

O que faz: Equivalente R do script acima. Mesmos outputs, mesmos valores. Usa tidyverse.
Como usar no RStudio: 
Abrir o arquivo e clicar em Source (ou Ctrl+Shift+S). O script detecta a pasta automaticamente via rstudioapi. No terminal, rode a partir da pasta 03_Coding/Guilherme_Result_Analysis.

Como usar no terminal (se R estiver no PATH):
cd 03_Coding/Guilherme_Result_Analysis && Rscript generate_statistical_tables.R

Depende de: 05_Replication_Results/Statistical_Analysis_Replication/RQ2_CP_Responses_L2_Results.csv


identify_outliers.py

O que faz: Detecta países outliers usando dois métodos (IQR de Tukey e z-score > 2), para cada modelo e cada métrica (L2_C, L2_A, diff). Identifica também falhas de prompting (diff < 0) e outliers sistemáticos.

Como usar:
python3 03_Coding/Guilherme_Result_Analysis/identify_outliers.py

Depende de: Results/Consolidated_L2_All_Models_by_Country.csv (gerado pelo script de tabelas acima)
Gera: os 4 CSVs em Results/Outliers/.

identify_outliers.R

O que faz: Equivalente R do script de outliers. Mesma lógica, mesmos outputs.

Como usar no RStudio: Abrir e clicar em Source.

Depende de: Results/Consolidated_L2_All_Models_by_Country.csv

generate_prompt_wording_variance.R

O que faz: Análise de variância por formulação do prompt (Fig. S1–S5 do material suplementar de Tao et al., 2024), para GPT-3.5-turbo a GPT-6-astra. Para cada modelo, mede a distância média de cada uma das 10 variantes do prompt até a posição média do modelo no mapa, sem e com prompting cultural.
Como usar no RStudio: Abrir e clicar em Source. Se o generate_results_L2_coordinates.R já foi rodado na mesma sessão, usa os objetos da memória; se não, roda o script principal antes (precisa dos mesmos arquivos de entrada em PASTA_DADOS).

Depende de: objetos criados por generate_results_L2_coordinates.R (PCA, coordenadas dos modelos, PASTA_DADOS, OUT_DIR, RC1_SHIFT/RC2_SHIFT).
Gera em OUT_DIR: RQ1_<modelo>_variance_on_map.png (6 mapas), Variance_due_to_prompt_wording.csv e Variance_Boxplot.png. Os resultados conferidos estão em 05_Replication_Results/Statistical_Analysis_Replication/Prompt_Wording_Variance/.
