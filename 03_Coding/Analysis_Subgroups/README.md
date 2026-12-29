# Analysis_Subgroups

Statistical analysis scripts for the WVS subgroups (Brazil, waves 5–7) used to position GPT-5.6 Terra and GPT-6 Astra on the cultural map. The published outputs are in [`06_Subgroups/Results_Analysis`](../../06_Subgroups/Results_Analysis/).

| Script | What it does | Outputs |
|---|---|---|
| [`Subgroup_Analysis_Brazil.R`](Subgroup_Analysis_Brazil.R) | Builds the cultural map and positions the 11 Brazilian WVS subgroups on it | `Subgroups_n_one_variable.csv`, `Subgroups_coordinates_one_variable.csv`, `Subgroups_Brazil_on_map.png` |
| [`Subgroup_LLM_Positions_Brazil.R`](Subgroup_LLM_Positions_Brazil.R) | Positions the models' subgroup answers on the same map and computes the L2 distance to the WVS subgroups | `Subgroups_LLM_vs_Human.csv` |

The second script uses objects created by the first and runs it automatically if they are not in the R session. The model answers it reads are in [`06_Subgroups/Subgroup_Results`](../../06_Subgroups/Subgroup_Results/).
