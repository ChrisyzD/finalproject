# finalproject

Final project for HSPH BST260 (Introduction to Data Science), Fall 2026, by Yizhe Dai.

This R package and its pkgdown site present analyses of two public health datasets.

**NHANES**: sleep duration and depressive symptoms among US adults aged 20 and over.

**RAND State Firearm Law Database and CDC firearm mortality**: restrictiveness of state firearm legislation and state firearm death rates.

See the [proposal](https://chrisyzd.github.io/finalproject/articles/proposal.html) for the research questions and analysis plan.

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
