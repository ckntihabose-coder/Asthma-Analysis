# Asthma-Analysis
Sleep duration, asthma and all-cause mortality in US adults (NHANES 2005–2018)

- Analysis code for the study "Role of sleep duration in modifying the association between asthma and all-cause mortality", using the National Health and Nutrition Examination Survey (NHANES) 2005–2018 linked to the National Death Index through 31 December 2019.

**Research Team**:
Corneille Killy Ntihabose, MD, MPHa,b†,*, Hayley Lawrence, MSC, LLMa,c†, Marnie Yimeng Wang, MPHa,d 

Authors’ names and affiliations:

- Corneille Killy Ntihabose, MD, MPH
- a School of Population and Public Health, University of British Columbia, 2206 East Mall, Vancouver, BC V6T 1Z3, Canada
- b Centre for Health Services and Policy Research, University of British Columbia, 2206 East Mall, Vancouver, BC V6T 1Z3, Canada
- Email: nckilly@student.ubc.ca, ckntihabose@gmail.com

*Hayley Lawrence, MSC, LLM
*a School of Population and Public Health, University of British Columbia, 2206 East Mall, Vancouver, BC V6T 1Z3, Canada
*c Centre for Clinical Epidemiology & Evaluation, 828 W 10th Ave, Vancouver, BC V5Z 1N1, Canada
*Email: hayleyl1@student.ubc.ca

*Marnie Yimeng Wang, MPH
*a School of Population and Public Health, University of British Columbia, 2206 East Mall, Vancouver, BC V6T 1Z3, Canada
*d BC Centre for Disease Control, 655 W 12th Ave, Vancouver, BC V5Z 4R4, Canada
*Email: marnie.wang@bccdc.ca


**Overview**

The analysis estimates the association between active asthma and all-cause mortality among US adults aged 20–79 years, and examines whether sleep duration (short, normal, long) modifies this association on the multiplicative and additive scales. All estimates account for the NHANES complex survey design, and missing covariate data are handled by multiple imputation.

**Item**	**Value**

*Data: NHANES cycles 2005–2006 to 2017–2018 (7 cycles), public-use files
*Outcome:	All-cause mortality (NCHS public-use linked mortality files, follow-up to 31 December 2019)
*Exposure: Active asthma (MCQ010 and MCQ035)
*Effect: modifier	Sleep duration: short (< 7 h), normal (7–8 h), long (≥ 9 h)
*Participants:	70,190 in all cycles; 36,973 aged 20–79; primary analytic cohort 35,569 (2,809 deaths)
*Missing data : 29.1% of the cohort missing ≥ 1 covariate; 30 imputed datasets

**Repository contents**
**File**	       **Description**
1.CodeBeaver_16122026.Rmd:	Full analysis: data download, harmonization, cohort derivation, imputation, models and figures
2.CodeBeaver_16122026.html:	Rendered report with all code and output
3.README.md	: This file

**Requirements**
R ≥ [version] (developed with R [version]; see sessionInfo() at the end of the report)
Internet access: NHANES files and linked mortality files are downloaded directly from the CDC during the run

**R packages**:
install.packages(c(
  "NHANES", "readr", "dplyr", "purrr", "forcats", "tidyr", "tibble",
  "survey", "srvyr", "survival", "mice", "mitools", "naniar",
  "gtsummary", "flextable", "kableExtra", "ggplot2", "patchwork",
  "car", "Matrix", "DiagrammeR", "DiagrammeRsvg", "rsvg"
))

*How to run*
1. Clone or download this repository.
2. Open CodeBeaver_16122026.Rmd in RStudio.
3. Install the packages listed above.
4. Knit the document, or run the chunks in order. Data are downloaded automatically; no files need to be placed in the project beforehand.

*Multiple imputation (30 datasets) and the pooled survey-weighted Cox models take [approximate run time] on a standard laptop. Random seeds are set (seed = 123) so results are reproducible.

**Analysis pipeline**
1.**Data download and harmonization**. For each cycle, demographic, questionnaire and examination files are downloaded with nhanes() and merged with the public-use linked mortality file. Variables are harmonized across cycles (for example, sleep duration from SLD010H in 2005–2014 and SLD012 in 2015–2018; alcohol use from ALQ101/ALQ110/ALQ120Q/ALQ120U/ALQ130 in 2005–2016 and ALQ111/ALQ121/ALQ130 in 2017–2018). MEC examination weights are divided by the number of cycles.

2.**Analytic cohort**. Adults aged 20–79 years, excluding participants ineligible for mortality linkage (n = 115), with zero follow-up (n = 3) or without a MEC examination (n = 1,286). The participant flowchart is produced as Figure1_flowchart.pdf.

3.**Missing data**. Missingness is described, tested for MCAR (naniar::mcar_test()), and handled by multiple imputation with chained equations (mice, predictive mean matching, 30 imputations, 10 iterations). The imputation model includes all analysis variables, the Nelson–Aalen cumulative hazard, the event indicator and survey design variables. The number of imputations equals the percentage of participants with at least one missing covariate (29.1%, rounded up). Convergence is checked with trace plots.

4.**Survey design**. The design (SDMVPSU, SDMVSTRA, combined-cycle MEC weights, nest = TRUE) is specified for each imputed dataset, and analyses are restricted to the analytic cohort with subset().

5.**Proportional hazards**. Schoenfeld residual tests and plots for all model terms, run in each imputed dataset (Supp_Fig_Schoenfeld.png).

6.**Descriptive statistics**. Survey-weighted Table 1 by asthma status (table_one11.docx).
Primary analysis. Survey-weighted Cox models (svycoxph) for active asthma, unadjusted and adjusted, pooled with Rubin's rules.

7.**Effect modification**. Models with an asthma × sleep duration interaction; stratum-specific hazard ratios; additive interaction (RERI, attributable proportion, synergy index) estimated with svycontrast() and pooled across imputations; weighted mortality rates per 1,000 person-years by group; forest plot and survey-weighted Kaplan–Meier curves (Figure3_KM_asthma.png / .pdf).

8.**Sensitivity and secondary analyses**.
*Ever asthma as the exposure
*Emergency department or urgent care visit for asthma in the past 12 months as the exposure
*Restriction to ages 20–65 years
*Complete-case analysis (n = 25,208)
*Exclusion of the first 24 months of follow-up
*Exclusion of participants with COPD, cardiovascular disease or depressive symptoms (PHQ-9 ≥ 10) at baseline
*Secondary analysis additionally adjusting for COPD, cardiovascular disease and PHQ-9 (a different estimand: the association not explained by these conditions)

**Adjustment variables**
Adjusted models include age, sex, race and ethnicity, education, income-to-poverty ratio, marital status, employment, smoking (ever smoked ≥ 100 cigarettes), self-rated diet quality, vigorous work-related physical activity, alcohol use, history of cancer and survey cycle. Sleep duration is treated as a potential mediator and enters only the interaction models. Full variable definitions, NHANES item codes and coding are given in Supplementary Table S1 of the manuscript.

**Outputs**
*Figure1_flowchart.pdf, .png : Participant flowchart
*table_one11.docx: Table 1, survey-weighted characteristics
*Supp_Fig_Schoenfeld.png: Proportional hazards diagnostics
*Figure3_KM_asthma.png, .pdf: Survey-weighted Kaplan–Meier curves by active asthma

**Data availability**
All data are public. NHANES files are available from the CDC/NCHS NHANES website, and the public-use linked mortality files from the NCHS Data Linkage program. No restricted-use data were used.

**Citation**
Pending

**Contact**
Corneille Killy Ntihabose, MD, MPH
Email:ckntihabose@gmail.com

