# ENSANUT 2022: Cardiometabolic Risk Profiles and Obesity in Mexican Adults

**AP6001 Probability and Statistics — Final Project**  
**Author:** Amado Espinosa  
**Report date:** November 25, 2026

## Project overview

This project examines the cross-sectional association between hypertension and the joint profile of severe obesity and abdominal obesity among Mexican adults, using data derived from Mexico's 2022 National Health and Nutrition Survey (ENSANUT 2022).

The principal comparison is between adults with Obesity II/III and abdominal obesity and adults with normal BMI and no abdominal obesity. The primary model is a survey-weighted linear probability model adjusted for age, age squared, sex, and the locality adjustment category (`estrato`).

## Main finding

The primary model estimates a conditional survey-weighted best linear projection coefficient of **25.35 percentage points** for the comparison group relative to the reference group.

- **95% confidence interval:** 19.45 to 31.26 percentage points
- **Design-based standard error:** 3.00 percentage points
- **Analytical sample:** 8,044 adults

The sensitivity model using the alternative adult survey weight (`ponde_f_adult`) estimates 25.59 percentage points (95% CI: 20.07 to 31.11).

These are adjusted associations, not causal effects or standardized marginal prevalence differences.

## Repository contents

The repository contains the final report, its Quarto source, the R analysis script, and the prepared analytical dataset:

| File | Purpose |
|---|---|
| `ENSANUT2022_AP6001_final_report.pdf` | Final report for evaluation |
| `ENSANUT2022_AP6001_final.qmd` | Quarto source used to render the report |
| `Ensanut_AP6001.R` | Reproducible R script for the primary model and alternative-weight sensitivity analysis |
| `ENSANUT2022_cleaned_analytical.csv.gz` | Prepared analytical dataset |
| `README.md` | Project overview and reproduction instructions |

The Quarto source and compressed CSV are located in the repository root. The QMD also accepts the CSV in a `processed_data/` subdirectory.

## Reproducing the analysis

### Requirements

- R
- [Quarto](https://quarto.org/)
- A working LaTeX installation for PDF rendering
- R packages: `survey`, `knitr`, and `ggplot2`

Install the required packages, if needed:

```r
install.packages(c("survey", "knitr", "ggplot2"))
```

### Run the R analysis script

From the repository root, run:

```r
source("Ensanut_AP6001.R")
```

The script reconstructs the analytical sample, declares the stratified and clustered survey design, fits the primary model and the alternative-weight sensitivity model, and saves model results and session information in an `outputs/` directory.

### Render the report

From the repository root, run:

```bash
quarto render ENSANUT2022_AP6001_final.qmd --to pdf
```

The QMD also declares a Word output format. To render a Word document instead:

```bash
quarto render ENSANUT2022_AP6001_final.qmd --to docx
```

## Survey design

The primary analysis uses the anthropometry-related weight (`ponde_f_anthro`). The sensitivity analysis uses the adult weight (`ponde_f_adult`). The survey design is specified using:

- **Sampling stratum:** `est_sel`
- **Primary sampling unit:** `upm`
- **Variance estimation:** Taylor linearization with the R `survey` package

The analytical sample contains 94 sampling strata, 432 PSUs nested within strata, and 338 design degrees of freedom. The variable `estrato` is included as an adjustment covariate and is distinct from the sampling-stratum identifier `est_sel`.

## Scope and limitations

- The study is observational and cross-sectional; results should not be interpreted causally.
- The primary estimate is a conditional best linear projection coefficient, not a risk ratio, odds ratio, or standardized marginal prevalence difference.
- The analysis is based on 8,044 complete cases.
- The composite cardiometabolic outcome was part of the project's original motivation but was not analyzed; no estimate or complete-case sample size is reported for it.
- The waist circumference–systolic blood pressure analysis is exploratory.
- The planned design-respecting bootstrap was not completed. The primary confidence interval uses Taylor linearization under the specified survey design.

For the complete methods, results, references, and limitations, consult the final PDF report.

## Citation

Espinosa, A. (2026). *Cardiometabolic Risk Profiles and Obesity in Mexican Adults: An Exploratory Analysis of ENSANUT 2022*. AP6001 Probability and Statistics final project.
