# Build the state-year analysis table for firearm laws and mortality

Joins law counts from
[`law_counts()`](https://chrisyzd.github.io/finalproject/reference/law_counts.md)
to the CDC firearm death rate and, optionally, the CDC homicide rate.

## Usage

``` r
firearm_panel(counts, firemort, murd = NULL)
```

## Arguments

- counts:

  Output of
  [`law_counts()`](https://chrisyzd.github.io/finalproject/reference/law_counts.md)
  with `by_class = FALSE`.

- firemort:

  A data frame with the columns of
  [cdcfiremort](https://chrisyzd.github.io/finalproject/reference/cdcfiremort.md).

- murd:

  Optional data frame with the columns of
  [cdcmurd](https://chrisyzd.github.io/finalproject/reference/cdcmurd.md).

## Value

`counts` with added columns `abb`, `region`, `division`, `firearm_rate`
and `firearm_deaths`, and `homicide_rate` if `murd` is given. Rates are
deaths per 100,000 population. Suppressed homicide rates are `NA`.

## Examples

``` r
data("gunleg", package = "finalproject")
data("cdcfiremort", package = "finalproject")
panel <- firearm_panel(law_counts(gunleg, unique(cdcfiremort$YEAR)),
                       cdcfiremort)
head(panel)
#>     State abb year region           division restrictive permissive net
#> 1 Alabama  AL 2005  South East South Central           8          2   6
#> 2 Alabama  AL 2014  South East South Central           8          3   5
#> 3 Alabama  AL 2015  South East South Central           9          3   6
#> 4 Alabama  AL 2016  South East South Central          11          3   8
#> 5 Alabama  AL 2017  South East South Central          11          3   8
#> 6 Alabama  AL 2018  South East South Central          11          3   8
#>   firearm_rate firearm_deaths
#> 1         16.0            736
#> 2         16.9            815
#> 3         19.6            958
#> 4         21.5           1046
#> 5         22.9           1124
#> 6         21.8           1064
```
