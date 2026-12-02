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
