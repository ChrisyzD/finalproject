# Code usual sleep duration into three categories

Code usual sleep duration into three categories

## Usage

``` r
sleep_category(hours)
```

## Arguments

- hours:

  Numeric vector of self-reported hours of sleep per night.

## Value

A factor with levels `"7-8 h"` (the reference), `"<7 h"` and `">=9 h"`.

## Examples

``` r
sleep_category(c(4, 6, 7, 8, 9, 12, NA))
#> [1] <7 h  <7 h  7-8 h 7-8 h >=9 h >=9 h <NA> 
#> Levels: 7-8 h <7 h >=9 h
```
