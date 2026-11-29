# ============================================================
# ENSANUT 2022 — AP6001 final project
# Supplementary R analysis script
#
# Purpose:
#   Reproduce the primary survey-weighted linear probability
#   model and the alternative-weight sensitivity analysis
#   reported in the final Quarto report.
#
# Input:
#   ENSANUT2022_cleaned_analytical.csv.gz
#   (repository root or processed_data/ directory)
#
# Run from the repository root:
#   source("Ensanut_AP6001_clean.R")
#
# Required packages:
#   survey
#
# Install once, if needed:
#   install.packages("survey")
#
# This script does not modify the input dataset.
# ============================================================


# 1. SETUP -----------------------------------------------------

required_packages <- c("survey")

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]

if (length(missing_packages) > 0) {
  stop(
    "Missing R package(s): ",
    paste(missing_packages, collapse = ", "),
    "\nInstall once with: install.packages(c(",
    paste(sprintf('"%s"', missing_packages), collapse = ", "),
    "))"
  )
}

suppressPackageStartupMessages(library(survey))

# The script expects to be run from the repository root.
project_dir <- getwd()

candidate_files <- c(
  file.path(project_dir, "ENSANUT2022_cleaned_analytical.csv.gz"),
  file.path(project_dir, "processed_data",
            "ENSANUT2022_cleaned_analytical.csv.gz")
)

input_file <- candidate_files[file.exists(candidate_files)][1]

if (is.na(input_file)) {
  stop(
    "Could not find ENSANUT2022_cleaned_analytical.csv.gz.\n",
    "Run this script from the repository root, and keep the data file ",
    "in the root or in processed_data/."
  )
}

cat("Input file:", normalizePath(input_file), "\n")


# 2. IMPORT AND VALIDATE DATA ----------------------------------

ensanut <- read.csv(
  input_file,
  stringsAsFactors = FALSE,
  na.strings = c("", "NA", "NaN")
)

required_variables <- c(
  "hypertension",
  "model_category",
  "edad",
  "sexo",
  "estrato",
  "est_sel",
  "upm",
  "ponde_f_anthro",
  "ponde_f_adult"
)

missing_variables <- setdiff(required_variables, names(ensanut))

if (length(missing_variables) > 0) {
  stop(
    "The analytical dataset is missing required variable(s): ",
    paste(missing_variables, collapse = ", ")
  )
}

cat("\nImported dataset:", nrow(ensanut), "rows and",
    ncol(ensanut), "columns\n")


# 3. RECONSTRUCT THE PRIMARY COMPLETE-CASE SAMPLE --------------

model_data <- ensanut[
  complete.cases(
    ensanut[, c(
      "hypertension", "model_category", "edad", "sexo",
      "estrato", "est_sel", "upm", "ponde_f_anthro"
    )]
  ) &
    !is.na(ensanut$ponde_f_anthro) &
    ensanut$ponde_f_anthro > 0,
  ,
  drop = FALSE
]

model_data$model_category <- factor(model_data$model_category)
model_data$sexo <- factor(model_data$sexo)
model_data$estrato <- factor(model_data$estrato)

reference_category <- "Normal | No abdominal obesity"
comparison_category <- "Obesity II/III | Abdominal obesity"

if (!reference_category %in% levels(model_data$model_category)) {
  stop("Reference category not found: ", reference_category)
}

if (!comparison_category %in% levels(model_data$model_category)) {
  stop("Comparison category not found: ", comparison_category)
}

model_data$model_category <- relevel(
  model_data$model_category,
  ref = reference_category
)

if (!all(na.omit(unique(model_data$hypertension)) %in% c(0, 1))) {
  stop("hypertension must be coded 0/1.")
}

cat("\nPRIMARY ANALYTICAL SAMPLE\n")
cat("Observations:", nrow(model_data), "\n")
cat("Reference group (unweighted n):",
    sum(model_data$model_category == reference_category), "\n")
cat("Comparison group (unweighted n):",
    sum(model_data$model_category == comparison_category), "\n")


# 4. DECLARE THE COMPLEX SURVEY DESIGN -------------------------

# The adjustment below is the singleton-PSU handling used in
# the final analysis. It is not a claim that singleton PSUs are
# certainty PSUs.
options(survey.lonely.psu = "adjust")

design_anthro <- svydesign(
  ids = ~upm,
  strata = ~est_sel,
  weights = ~ponde_f_anthro,
  data = model_data,
  nest = TRUE
)

n_strata <- length(unique(model_data$est_sel))
n_psus <- nrow(unique(model_data[, c("est_sel", "upm")] ))
design_df <- degf(design_anthro)

cat("\nSURVEY DESIGN\n")
cat("Sampling strata:", n_strata, "\n")
cat("PSUs (within strata):", n_psus, "\n")
cat("Design degrees of freedom:", design_df, "\n")

if (nrow(model_data) != 8044L ||
    n_strata != 94L ||
    n_psus != 432L ||
    design_df != 338) {
  warning(
    "The reconstructed sample/design counts differ from the ",
    "final report (8,044 observations, 94 strata, 432 PSUs, ",
    "338 design df). Review the input data and sample construction."
  )
}


# 5. PRIMARY SURVEY-WEIGHTED LINEAR PROBABILITY MODEL -----------

fit_primary <- svyglm(
  hypertension ~ model_category + edad + I(edad^2) +
    sexo + estrato,
  design = design_anthro,
  family = gaussian()
)

target_coefficient <- paste0(
  "model_category", comparison_category
)

if (!target_coefficient %in% names(coef(fit_primary))) {
  stop(
    "Could not identify the comparison coefficient: ",
    target_coefficient,
    "\nAvailable coefficients: ",
    paste(names(coef(fit_primary)), collapse = ", ")
  )
}

primary_estimate <- unname(coef(fit_primary)[target_coefficient])
primary_se <- sqrt(vcov(fit_primary)[target_coefficient, target_coefficient])
primary_ci <- confint(fit_primary, parm = target_coefficient)

primary_results <- data.frame(
  outcome = "hypertension",
  reference_group = reference_category,
  comparison_group = comparison_category,
  estimate = primary_estimate,
  standard_error = primary_se,
  ci_lower = unname(primary_ci[1]),
  ci_upper = unname(primary_ci[2]),
  estimate_percentage_points = 100 * primary_estimate,
  se_percentage_points = 100 * primary_se,
  ci_lower_percentage_points = 100 * unname(primary_ci[1]),
  ci_upper_percentage_points = 100 * unname(primary_ci[2]),
  sample_size = nrow(model_data),
  strata = n_strata,
  psus = n_psus,
  design_df = design_df
)

cat("\nPRIMARY MODEL — PRINCIPAL CONTRAST\n")
cat("Adjusted coefficient:",
    round(100 * primary_estimate, 2), "percentage points\n")
cat("Design-based standard error:",
    round(100 * primary_se, 2), "percentage points\n")
cat("95% confidence interval:",
    paste0(
      "[", round(100 * primary_ci[1], 2), ", ",
      round(100 * primary_ci[2], 2), "] percentage points\n"
    ))


# 6. SENSITIVITY ANALYSIS: ADULT WEIGHT ------------------------

# Use the same primary analytical observations where the
# alternative adult weight is observed and positive.
adult_data <- model_data[
  !is.na(model_data$ponde_f_adult) &
    model_data$ponde_f_adult > 0,
  ,
  drop = FALSE
]

if (nrow(adult_data) != nrow(model_data)) {
  warning(
    "The adult-weight sensitivity sample differs in size from ",
    "the primary sample. Its sample size is reported separately."
  )
}

design_adult <- svydesign(
  ids = ~upm,
  strata = ~est_sel,
  weights = ~ponde_f_adult,
  data = adult_data,
  nest = TRUE
)

fit_adult <- svyglm(
  hypertension ~ model_category + edad + I(edad^2) +
    sexo + estrato,
  design = design_adult,
  family = gaussian()
)

adult_estimate <- unname(coef(fit_adult)[target_coefficient])
adult_se <- sqrt(vcov(fit_adult)[target_coefficient, target_coefficient])
adult_ci <- confint(fit_adult, parm = target_coefficient)

adult_results <- data.frame(
  outcome = "hypertension",
  reference_group = reference_category,
  comparison_group = comparison_category,
  estimate = adult_estimate,
  standard_error = adult_se,
  ci_lower = unname(adult_ci[1]),
  ci_upper = unname(adult_ci[2]),
  estimate_percentage_points = 100 * adult_estimate,
  se_percentage_points = 100 * adult_se,
  ci_lower_percentage_points = 100 * unname(adult_ci[1]),
  ci_upper_percentage_points = 100 * unname(adult_ci[2]),
  sample_size = nrow(adult_data),
  strata = length(unique(adult_data$est_sel)),
  psus = nrow(unique(adult_data[, c("est_sel", "upm")])),
  design_df = degf(design_adult)
)

cat("\nSENSITIVITY MODEL — ADULT WEIGHT\n")
cat("Adjusted coefficient:",
    round(100 * adult_estimate, 2), "percentage points\n")
cat("Design-based standard error:",
    round(100 * adult_se, 2), "percentage points\n")
cat("95% confidence interval:",
    paste0(
      "[", round(100 * adult_ci[1], 2), ", ",
      round(100 * adult_ci[2], 2), "] percentage points\n"
    ))
cat("Sensitivity sample size:", nrow(adult_data), "\n")


# 7. SAVE REPRODUCIBILITY OUTPUTS ------------------------------

output_dir <- file.path(project_dir, "outputs")
if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

all_results <- rbind(
  transform(primary_results, weight = "ponde_f_anthro"),
  transform(adult_results, weight = "ponde_f_adult")
)

write.csv(
  all_results,
  file.path(output_dir, "ENSANUT_AP6001_model_results.csv"),
  row.names = FALSE
)

saveRDS(
  fit_primary,
  file.path(output_dir, "ENSANUT_AP6001_primary_model.rds")
)

writeLines(
  capture.output(sessionInfo()),
  file.path(output_dir, "ENSANUT_AP6001_R_sessionInfo.txt")
)

cat("\nOUTPUTS SAVED IN:", normalizePath(output_dir), "\n")
cat("- ENSANUT_AP6001_model_results.csv\n")
cat("- ENSANUT_AP6001_primary_model.rds\n")
cat("- ENSANUT_AP6001_R_sessionInfo.txt\n")

cat("\nAnalysis script completed.\n")
