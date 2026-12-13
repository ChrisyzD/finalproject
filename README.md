# finalproject

Final project for HSPH BST260 (Introduction to Data Science), Fall 2026, by Yizhe Dai.

This R package and its pkgdown site present analyses of two public health datasets.

**NHANES**: sleep duration and depressive symptoms among US adults aged 20 and over.

**RAND State Firearm Law Database and CDC firearm mortality**: restrictiveness of state firearm legislation and state firearm death rates.

## Analyses

- [Sleep duration and depressive symptoms in NHANES](https://chrisyzd.github.io/finalproject/articles/sleep-depression.html). Among US adults in 2009-2012, those sleeping under 7 hours on weeknights had higher odds of reporting depressed mood than those sleeping 7 to 8 hours, and the relation is U-shaped. The analysis uses `NHANESraw` with the survey design.
- [State firearm legislation and firearm mortality](https://chrisyzd.github.io/finalproject/articles/firearm-laws.html). States with more restrictive provisions in force had lower firearm death rates in 2005 and 2014-2024. The provisions changed too little within states for these data to say whether the laws are the reason.

See the [proposal](https://chrisyzd.github.io/finalproject/articles/proposal.html) for the research questions and analysis plan.

## Functions

The data preparation steps are documented functions: `law_dates()`, `law_counts()` and `firearm_panel()` turn the RAND law records into a state-year table; `nhanes_prepare()` and `sleep_category()` derive the NHANES analysis variables; `coef_table()` formats model coefficients with confidence intervals. See the [reference](https://chrisyzd.github.io/finalproject/reference/index.html).

## Installation and data

```r
devtools::install_github("ChrisyzD/finalproject")

# Analysis 1: NHANES data come from the NHANES package on CRAN
install.packages("NHANES")
data("NHANES", package = "NHANES")
data("NHANESraw", package = "NHANES")

# Analysis 2: RAND firearm law records and CDC mortality ship with this package
data("gunleg", package = "finalproject")
data("cdcfiremort", package = "finalproject")
data("cdcmurd", package = "finalproject")
```
