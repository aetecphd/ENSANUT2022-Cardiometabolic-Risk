# ENSANUT 2022: Cardiometabolic Risk Profiles and Obesity in Mexican Adults

**AP6001 Probability and Statistics --- Final Project**\
**Author:** Amado Espinosa\
**Report date:** November 25, 2026

## Project overview

This project examines the cross-sectional association between
hypertension and the joint profile of severe obesity and abdominal
obesity among Mexican adults, using data derived from Mexico's 2022
National Health and Nutrition Survey (ENSANUT 2022).

The principal comparison is between:

-   **Comparison group:** adults with Obesity II/III and abdominal
    obesity.
-   **Reference group:** adults with normal BMI and no abdominal
    obesity.

The analysis uses a survey-weighted linear probability model and adjusts
for age, age squared, sex, and the locality adjustment category
(`estrato`).

## Main finding

The primary model estimates a conditional survey-weighted best linear
projection (BLP) coefficient of **25.35 percentage points** for the
comparison group relative to the reference group.

-   **95% confidence interval:** 19.45 to 31.26 percentage points
-   **Design-based standard error:** 3.00 percentage points
-   **Analytical sample:** 8,044 adults

The alternative specification using the adult survey weight
(`ponde_f_adult`) produces an adjusted estimate of 25.59 percentage
points (95% CI: 20.07 to 31.11).

These estimates describe adjusted associations. Because the analysis is
cross-sectional and observational, they do not establish a causal
effect.

## Data and survey design

The report uses the prepared analytical dataset:

`ENSANUT2022_cleaned_analytical.csv.gz`

The primary analysis uses the anthropometry-related survey weight
(`ponde_f_anthro`). The sensitivity analysis uses the adult survey
weight (`ponde_f_adult`).

The survey design is specified with:

-   **Sampling stratum:** `est_sel`
-   **Primary sampling unit:** `upm`
-   **Primary analysis weight:** `ponde_f_anthro`
-   **Variance estimation:** Taylor linearization

The analytical sample identifies 94 sampling strata, 432 distinct
PSU-within-stratum combinations, and 338 design degrees of freedom.

The report defines hypertension using prior affirmative diagnosis and
measured blood pressure, and defines obesity profiles using BMI and
sex-specific waist-circumference thresholds. Full operational
definitions and sample restrictions are documented in the report.

## Repository contents

The reproducible project should contain the following files in the
repository root:

``` text
ENSANUT2022_AP6001/
├── README.md
├── ENSANUT2022_AP6001_final_report.qmd
├── ENSANUT2022_AP6001_final_report.pdf
└── ENSANUT2022_cleaned_analytical.csv.gz
```

-   `ENSANUT2022_AP6001_final_report.qmd` --- Quarto source for the
    analysis and report.
-   `ENSANUT2022_AP6001_final_report.pdf` --- rendered final report.
-   `ENSANUT2022_cleaned_analytical.csv.gz` --- prepared analytical
    dataset used by the QMD.
-   `README.md` --- project description and reproduction instructions.

The QMD looks for the analytical CSV in the repository root or in a
`processed_data/` subdirectory. Keeping the QMD and compressed CSV
together in the repository root is the simplest arrangement.

## Reproducing the report

### Requirements

-   R
-   [Quarto](https://quarto.org/)
-   A working LaTeX installation for PDF rendering
-   R packages: `survey`, `knitr`, and `ggplot2`

Install the required R packages, if needed:

``` r
install.packages(c("survey", "knitr", "ggplot2"))
```

From the repository root, render the PDF with:

``` bash
quarto render ENSANUT2022_AP6001_final_report.qmd --to pdf
```

The QMD also declares a Word output format. To render a Word document
instead, use:

``` bash
quarto render ENSANUT2022_AP6001_final_report.qmd --to docx
```

## Scope and limitations

-   The study is observational and cross-sectional; the results should
    not be interpreted causally.
-   The primary estimate is a conditional BLP coefficient, not a risk
    ratio, odds ratio, or standardized marginal prevalence difference.
-   The primary model is a complete-case analysis of 8,044 adults.
-   The composite cardiometabolic outcome considered during the
    project's initial motivation was not analyzed; no estimate is
    reported for it.
-   The waist circumference--systolic blood pressure analysis is
    exploratory and is identified as such in the report.
-   The planned design-respecting bootstrap was not completed. Primary
    confidence intervals use Taylor linearization under the specified
    survey design.

For the full methods, results, references, and limitations, consult the
final PDF report.

## Citation

If referencing this project, cite the report:

Espinosa, A. (2026). *Cardiometabolic Risk Profiles and Obesity in
Mexican Adults: An Exploratory Analysis of ENSANUT 2022*. AP6001
Probability and Statistics final project.

The report's reference list includes the ENSANUT 2022 survey methodology
publication and other methodological sources.
