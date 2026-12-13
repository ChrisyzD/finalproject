# Count firearm law provisions in effect by state and year

A provision is counted for a year if it took effect on or before the
reference date in that year and had not been superseded by that date.
The reference date defaults to July 1, the middle of the calendar year
over which CDC reports mortality.

## Usage

``` r
law_counts(
  laws,
  years,
  by_class = FALSE,
  drop_repeals = TRUE,
  drop_approx = FALSE,
  month = 7,
  day = 1
)
```

## Arguments

- laws:

  A data frame with the columns of
  [gunleg](https://chrisyzd.github.io/finalproject/reference/gunleg.md).

- years:

  Integer vector of calendar years.

- by_class:

  If `TRUE`, return one row per state, year and law class.

- drop_repeals:

  If `TRUE` (the default), records whose `Type.of.Change` is `"Repeal"`
  or `"See note"` are not counted. A repeal record marks the end of an
  earlier provision and is not itself a provision in force. The earlier
  provision already carries a supersession date, so it stops being
  counted either way.

- drop_approx:

  If `TRUE`, records with an approximate effective date (see
  [`law_dates()`](https://chrisyzd.github.io/finalproject/reference/law_dates.md))
  are not counted.

- month, day:

  Reference date within each year.

## Value

A data frame with one row per state and year (and law class if
`by_class = TRUE`), including combinations with no provisions. Columns:
`State`, `year`, `Law.Class` (if requested), `restrictive`, `permissive`
and `net` (restrictive minus permissive).

## Examples

``` r
data("gunleg", package = "finalproject")
counts <- law_counts(gunleg, years = c(2005, 2014, 2024))
subset(counts, State == "Massachusetts")
#>            State year restrictive permissive net
#> 64 Massachusetts 2005          36          2  34
#> 65 Massachusetts 2014          36          2  34
#> 66 Massachusetts 2024          39          3  36
```
