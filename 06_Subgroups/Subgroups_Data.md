## Analysis of Sociodemographic Subgroup Representation on the Cultural Map

This document records how the Brazilian sociodemographic subgroups used to extend the analysis of Tao et al. (2024) were built. The subgroups are defined by sex, age, education and income, one variable at a time, using WVS data for Brazil in waves 5 (2006), 6 (2014) and 7 (2018), the same waves as the original study. Table 1 compares the questions across the three questionnaires; Table 2 describes the harmonized dataset variables used for the subgroups; and Table 3 gives the size of each subgroup. The procedure, the checks performed and notes on the results are described at the end.

## **Table 1:** Differences between the Brazilian questionnaires (WVS, waves 5 to 7)

| Variable | Aspect | 2006 (wave 5) | 2014 (wave 6) | 2018 (wave 7) |
| :---- | :---- | :---- | :---- | :---- |
| **Sex** | Question | V235 | V240 | Q260 |
|  | Recording | Coded by the interviewer, without asking | Coded by the interviewer, without asking | Coded by the interviewer, without asking |
|  | Codes | 1 \= Female 2 \= Male | 1 \= Male 2 \= Female | 1 \= Male 2 \= Female |
|  | Dataset variable | x001 (standardized: 1 \= male, 2 \= female) | x001 | x001 |
| **Age** | Question | V236: year of birth ("19\_\_") V237: age in years | V241: year of birth ("19\_\_") V242: age in years | Q261: year of birth (open field) Q262: age in years |
|  | Dataset variable | x003, x003r, x003r2 | x003, x003r, x003r2 | x003, x003r, x003r2 |
| **Education** | Question | V238: "What is the highest educational level you have attained?" | V248: "What is the highest educational level you have attained?" | Q275: "What is the highest educational level that you, your spouse, your mother and your father have attained?" |
|  | Interviewer instruction | None in the Brazilian questionnaire (the wave 5 master questionnaire asked interviewers to record, for students, the level they expect to complete; R5 p. 136) | If a student, record the level the respondent expects to complete | Only the completed level for which the respondent holds a diploma |
|  | Categories | 7 categories: 1 Never attended school 2 Incomplete primary (fundamental) 3 Complete primary (fundamental) 4 Incomplete secondary 5 Complete secondary 8 Incomplete higher education 9 Complete higher education | 9 categories: 1 Never attended school 2 Incomplete primary (fundamental) 3 Complete primary (fundamental) 4 Incomplete vocational secondary 5 Complete vocational secondary 6 Incomplete secondary 7 Complete secondary 8 Incomplete higher education 9 Complete higher education | 7 categories: 0 Never attended school/pre-school 1 Grades 1 to 4 2 Grades 5 to 8 3 Secondary school 6 Higher education (undergraduate) 7 Master's 8 Doctorate |
|  | Dataset variable | x025 (8 WVS categories) | x025 (8 WVS categories) | x025a\_01 (ISCED 2011); x025 not filled in |
| **Income** | Question | V253 (card AE) | V239 (card AK) | Q288 |
|  | Scale | "Wage scale", from 1 (lowest level) to 10 (highest level) in Brazil | "Income scale", from 1 (lowest group) to 10 (highest group) in Brazil | Same as 2014 |
|  | What is counted | "Counting the wages of the whole family" | "All wages, salaries, pensions and other income that your family receives" | Same as 2014 |
|  | Position in the questionnaire | Demographics section | Just before the Demographics section | Demographics section |
|  | Dataset variable | x047\_wvs (1 to 10) | x047\_wvs (1 to 10) | x047\_wvs (1 to 10) |

**Note:** WVS questionnaires fielded in Brazil in waves 5, 6 and 7 (folder 06\_Subgroups of the repository) and WVS Trend File 1981–2022, version 3.0 ("Dataset variable" rows). Question wordings are translated from the Portuguese questionnaires.

**Differences that affect comparability:** only education, whose categories and recording rule change across waves. For sex, only the code changes, and the WVS has already standardized it in the dataset. Age is the same question in all three waves. For income, the 1-to-10 scale is the same; in 2006 the wording mentions only wages, and from 2014 on it includes pensions and other income.

**Documents used to check the dataset:**

* **The Portuguese questionnaires:** show what the interviewer actually asked.  
* **The Variables Report:** explains what each dataset variable is (for example, that `x001` is sex).  
* **The EVS/WVS Dictionary:** states which question in each year each variable came from (for example, that x001 came from V235 in 2006).  
* **The three Brazil results documents:** show, in percentages, how Brazilians answered each question in each year.

## **Table 2:** Harmonized dataset variables used to build the subgroups

| Dataset variable | Categories (VR) | Source question (D) | Harmonization and source |
| :---- | :---- | :---- | :---- |
| **X001** Sex | 1 \= Male 2 \= Female (VR p. 208) | 2006: V235 2014: V240 2018: Q260 | No recoding. The WVS standardized the code: in the 2006 questionnaire, 1 \= Female (Q); in the dataset, 1 \= Male in all three waves (R5 p. 134; R6 p. 133; R7 p. 88). |
| **X003R2** Age (3 bands) | 1 \= 15 to 29 years 2 \= 30 to 49 years 3 \= 50 years or older (VR p. 217) | Derived from age in years (X003): 2006: V237 2014: V242 2018: Q262 | Grouping of age in years, with the same cut-offs in all three waves (VR p. 217). The results documents use the same bands (R5 p. 136; R6 p. 134; R7 p. 89). Sample universe: 18 years or older in 2006 and 2014 (R5; R6). In 2018, the lowest age in the data is 17 years (64 respondents); the first band is therefore presented as "17 to 29 years". |
| **X025R** Education (3 levels) | 1 \= Lower 2 \= Middle 3 \= Upper (VR p. 212) | 2006: V238 (via X025) 2014: V248 (via X025) 2018: Q275 (via X025A\_01), recoded within the wave as Q275R | 2018, documented: Lower \= ISCED 0 to 2; Middle \= ISCED 3; Upper ("Higher" in the document) \= ISCED 6 to 8 (R7 pp. 93–94). 2006 and 2014, no rule in the official documents; checked in the data: X025 \= −3, 1 and 2 in Lower; 3 to 6 in Middle; 7 and 8 in Upper. Caution: incomplete higher education (X025 \= 7) falls in Upper in 2006 and 2014; in 2018 this category does not exist (R5 p. 137; R6 p. 136; Q). |
| **X047R\_WVS** Income (3 groups) | 1 \= Low 2 \= Medium 3 \= High (VR p. 215) | Derived from the 1-to-10 scale (X047\_WVS): 2006: V253 (V253R) 2014: V239 (V239R) 2018: Q288 (Q288R) | 2018, documented: Low \= 1 to 3; Medium \= 4 to 7; High \= 8 to 10 (R7 pp. 99–100). 2006 and 2014: the recoded variables exist (D), but the results documents do not report their distribution; checked in the data: same rule in all three waves. |

**Note:** VR \= WVS Time Series 1981–2022 Variables Report v5.0; D \= Common EVS/WVS Dictionary (IVS 1981–2022), sheet IVS\_EVS\_and\_WVS\_Variables; R5, R6 and R7 \= Brazil results documents (WV5 Brazil 2006, WV6 Brasil 2014 and WVS Wave 7 Brazil v3.0); Q \= Brazilian questionnaires. The data analyzed come from the WVS Trend File, version 3.0.

## **Table 3:** Subgroup size (n)

| Variable | Subgroup | Valid n 2006 | Valid n 2014 | Valid n 2018 | Total valid n | Total n | % valid |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| **Sex** | Male | 552 | 473 | 564 | 1,589 | 1,983 | 80.1 |
|  | Female | 778 | 769 | 664 | 2,211 | 2,765 | 80.0 |
| **Age** | 17 to 29 years | 411 | 330 | 331 | 1,072 | 1,309 | 81.9 |
|  | 30 to 49 years | 557 | 494 | 449 | 1,500 | 1,867 | 80.3 |
|  | 50 years or older | 361 | 418 | 447 | 1,226 | 1,570 | 78.1 |
|  | *(no answer)* | 1 | 0 | 1 | 2 | 2 | 100.0 |
| **Education** | Low | 627 | 532 | 491 | 1,650 | 2,123 | 77.7 |
|  | Medium | 490 | 495 | 527 | 1,512 | 1,827 | 82.8 |
|  | High | 207 | 211 | 196 | 614 | 755 | 81.3 |
|  | *(no answer)* | 6 | 4 | 14 | 24 | 43 | 55.8 |
| **Income** | Low income | 499 | 402 | 485 | 1,386 | 1,699 | 81.6 |
|  | Medium income | 712 | 757 | 638 | 2,107 | 2,593 | 81.3 |
|  | High income | 108 | 73 | 73 | 254 | 295 | 86.1 |
|  | *(no answer)* | 11 | 10 | 32 | 53 | 161 | 32.9 |

**Note:** total n is the number of respondents in the subgroup; valid n is how many of them answered all 10 cultural map items and therefore enter the calculation of the subgroup's position on the map; % valid is valid n ÷ total n, pooling the three waves. Unweighted counts. Income bands: low \= 1 to 3, medium \= 4 to 7, high \= 8 to 10. Total of 11 subgroups.

## **Procedure**

1. **Data:** WVS Trend File (version 3.0) and EVS Trend File (ZA7503, version 3.0.0), waves 5 to 7, with the 10 cultural map items, as in the original script by Tao et al. For Brazil (s003 \= 76), the variables X001, X003R2, X025R and X047R\_WVS were added.  
2. **Cultural map:** a single PCA (two components, varimax rotation, weighted by S017) with all WVS and EVS respondents, unchanged from the original script. Correlations between items are estimated with pairwise deletion, i.e. each pair of items uses all respondents who answered both. Individual coordinates (RC1 and RC2), however, are computed only for those who answered all 10 items; the others are left out of the map positions.  
3. **Subgroups:** each Brazilian respondent was assigned to one subgroup of each variable. Respondents who answered "don't know" or gave no answer (negative codes) are left out of the subgroup for that variable but remain in the others.  
4. **Subgroup size:** unweighted count of all respondents (total n) and of those who answered the 10 items (valid n) (Table 3).  
5. **Position on the map:** mean of the individual coordinates by subgroup and wave, then the mean of the three waves. No new PCA is run, so that countries, Brazil and subgroups lie on the same map.

## **Checks performed**

* **Questions and variables:** the correspondence was checked against the Brazilian questionnaires, the Variables Report, the EVS/WVS Dictionary and the results documents (Tables 1 and 2).  
* **Recoding rules:** cross-tabulating the source variables (X003, X025, X025A\_01 and X047\_WVS) against the harmonized ones found no case outside the rule.  
* **Map preserved:** the PCA uses the same 10 columns as the original script, and the Brazil coordinate computed from the respondents equals the one on the map.  
* **Subgroup consistency:** in each wave, the n-weighted mean of the subgroups of each variable reproduces the Brazil mean; all subgroups have data in all three waves.

## **Notes on the results**

* Education and age are the variables that most separate the subgroups, especially on the survival–self-expression axis. Sex barely differentiates them.  
* **High income:** n is small (108, 73 and 73 per wave) and its position varies considerably across waves; it should be read with caution.  
* **Shift in 2018:** the subgroups move toward secular values.  
* **Period:** each subgroup's position is an average over 2006 to 2018.
