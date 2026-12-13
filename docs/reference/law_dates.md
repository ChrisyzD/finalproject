# Add effective and supersession dates to the RAND firearm law records

The RAND State Firearm Law Database stores each date as three integer
columns (year, month, day). This function turns them into `Date` columns
and flags the records whose effective date RAND marks as approximate.

## Usage

``` r
law_dates(laws)
```

## Arguments

- laws:

  A data frame with the columns of
  [gunleg](https://chrisyzd.github.io/finalproject/reference/gunleg.md).

## Value

`laws` with four added columns:

- effective:

  `Date` the provision took effect.

- superseded:

  `Date` the provision was superseded, `NA` if it is still in force.

- year_unknown:

  `TRUE` if RAND did not know the year and entered 1900.

- date_approx:

  `TRUE` if `Effective.Date.Note` says the year, month or day is
  uncertain. Includes all `year_unknown` records.

## Examples

``` r
data("gunleg", package = "finalproject")
laws <- law_dates(gunleg)
table(approximate = laws$date_approx, year_unknown = laws$year_unknown)
#>            year_unknown
#> approximate FALSE TRUE
#>       FALSE  1743    0
#>       TRUE    109   50
```
