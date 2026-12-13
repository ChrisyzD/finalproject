# Derive the analysis variables for the sleep and depression analysis

Adds the exposure, outcome and recoded confounders to the `NHANESraw`
data frame of the NHANES package. No rows are removed, so the result can
be passed to
[`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html)
and restricted to a subpopulation afterwards, which is what correct
variance estimation requires.

## Usage

``` r
nhanes_prepare(raw)
```

## Arguments

- raw:

  The `NHANESraw` data frame. The resampled `NHANES` data frame is also
  accepted; it has no weights, so `wt` is then not added.

## Value

`raw` with these added columns:

- sleep_cat:

  [`sleep_category()`](https://chrisyzd.github.io/finalproject/reference/sleep_category.md)
  of `SleepHrsNight`.

- any_dep:

  1 if `Depressed` is `"Several"` or `"Most"`, 0 if `"None"`.

- smoking:

  `"Never"`, `"Former"` or `"Current"`, from `Smoke100` and `SmokeNow`.

- income:

  Household income in four groups, from `HHIncomeMid`.

- wt:

  Examination weight for the combined cycles: `WTMEC2YR` divided by the
  number of survey cycles present in `raw`. Pass all rows of `NHANESraw`
  so that the cycles are counted correctly.

## Examples

``` r
if (requireNamespace("NHANES", quietly = TRUE)) {
  d <- nhanes_prepare(NHANES::NHANESraw)
  table(d$sleep_cat, d$any_dep)
}
#>        
#>            0    1
#>   7-8 h 4455 1108
#>   <7 h  2842 1247
#>   >=9 h  619  226
```
