############################################################
# Exporting results for the knowledge-translation (Quarto) page
#
#  We will paste this as the LAST chunk of Analysis_Asthma_Mortality.Rmd
# (or run it right after knitting, in the same R session).
# It saves every number the Quarto page needs into one file,
# so the public page always matches the final analysis.
#
# We will Need these objects from the analysis (names as in the Rmd):
#   counts, cc, cohort            (Step 2: flowchart numbers)
#   hr_data                       (Step 6g: forest-plot table)
#   res_main                      (Step 6e: main RERI/AP/S; make sure it was
#                                  NOT overwritten by a later section)
#   pooled_results1             (Step 6f: interaction model, Normal sleep ref)
#   ph_summary                    (Step 4: PH tests)
#   rates, des_abs                (Step 6j: weighted mortality rates)
#   pooled                        (Standardized-risk analysis: 10-year risks)
#   adj.comorb  (or adj.active from Step 11, if not renamed)
#   adj.nocomorb                  (Step 13)
############################################################

library(dplyr)
library(mice)

dir.create("kt", showWarnings = FALSE)
dir.create("kt/figures", showWarnings = FALSE)

# ---- helper: HR row for active asthma from a pooled mice model ----
asthma_hr <- function(pooled_obj, term = "active_asthma") {
  s  <- summary(pooled_obj, conf.int = TRUE, exponentiate = TRUE)
  ci <- grep("%", names(s), value = TRUE)
  s  <- s[s$term == term, ]
  c(hr = s$estimate, lo = s[[ci[1]]], hi = s[[ci[2]]], p = s$p.value)
}

# ---- 1. Cohort ----
cohort_n <- list(
  aged_20_79     = counts$primary_cohort + counts$total_excluded,
  excl_mort      = counts$a_mortality_ineligible,
  excl_fu0       = counts$b_followup_zero,
  excl_mec       = counts$c_no_MEC_exam,
  n              = counts$primary_cohort,
  deaths         = counts$deaths_in_cohort,
  n_asthma       = sum(cohort$active_asthma == 1, na.rm = TRUE),
  n_cc           = nrow(cc),
  deaths_cc      = sum(cc$death == 1)
)

# ---- 2. Main hazard ratios (forest plot table) ----
main_hr <- hr_data |>
  mutate(Model = as.character(Model)) |>
  select(Model, HR, Conf_low, Conf_high)

# ---- 3. Interaction ----
int_sum <- summary(pooled_results1, conf.int = TRUE)
int_p <- c(
  short = int_sum$p.value[grepl("active_asthma:.*Short", int_sum$term)],
  long  = int_sum$p.value[grepl("active_asthma:.*Long",  int_sum$term)]
)

rr <- as.data.frame(res_main)
additive <- data.frame(
  term = rownames(rr),
  est  = rr$results,
  lo   = rr[["(lower"]],
  hi   = rr[["upper)"]],
  row.names = NULL
)

# ---- 4. Proportional hazards ----
ph <- ph_summary |> select(term, p_pooled)

# ---- 5. Weighted mortality rates per 1,000 person-years ----
rates_df <- data.frame(grp = sub(":.*", "", rownames(rates)), rates, row.names = NULL)
rate_counts <- des_abs$designs[[1]]$variables |>
  filter(ineligible == 0, survey.weight > 0, followup > 0) |>
  group_by(active_asthma, duration) |>
  summarise(n = n(), deaths = sum(death),
            person_years = round(sum(followup) / 12), .groups = "drop") |>
  mutate(grp = paste(active_asthma, duration, sep = "_")) |>
  left_join(rates_df, by = "grp")

# ---- 6. Standardized 10-year risks and absolute-scale interaction ----
risk10 <- pooled            # columns: term, est, lo, hi

# ---- 7. Comorbidity analyses ----
comorb_obj <- if (exists("adj.comorb")) adj.comorb else adj.active   # Step 11 model
hr_comorb   <- asthma_hr(pool(comorb_obj))
hr_nocomorb <- asthma_hr(pool(adj.nocomorb))

# ---- Save ----
kt <- list(
  cohort      = cohort_n,
  main_hr     = main_hr,
  int_p       = int_p,
  additive    = additive,
  ph          = ph,
  rates       = rate_counts,
  risk10      = risk10,
  hr_comorb   = hr_comorb,
  hr_nocomorb = hr_nocomorb,
  created     = Sys.time()
)
saveRDS(kt, "kt/kt_results.rds")

# ---- Copy figures saved by the analysis ----
figs <- c("Figure1_flowchart.png", "Figure_forest_active_asthma.png",
          "Figure3_KM_asthma.png", "Supp_Fig_Schoenfeld.png")
for (f in figs) {
  if (file.exists(f)) file.copy(f, file.path("kt/figures", f), overwrite = TRUE)
  else message("Figure not found (run its chunk first): ", f)
}

message("Saved kt/kt_results.rds and figures in kt/figures/")
str(kt, max.level = 1)
