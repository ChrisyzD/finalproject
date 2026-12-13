# finalproject

Final project for HSPH BST260 (Introduction to Data Science), Fall 2026, by Yizhe Dai.

This R package and its pkgdown site present analyses of two public health datasets.

**NHANES**: sleep duration and depressive symptoms among US adults aged 20 and over.

**RAND State Firearm Law Database and CDC firearm mortality**: restrictiveness of state firearm legislation and state firearm death rates.

See the [proposal](https://chrisyzd.github.io/finalproject/articles/proposal.html) for the research questions and analysis plan.

## Installation

```r
devtools::install_github("ChrisyzD/finalproject")
library(finalproject)
data("gunleg", package = "finalproject")       # RAND state firearm law data
data("cdcfiremort", package = "finalproject")  # CDC firearm mortality by state
```
