# Census region and division for the 50 states and D.C.

Wraps [`datasets::state.region`](https://rdrr.io/r/datasets/state.html)
and [`datasets::state.division`](https://rdrr.io/r/datasets/state.html),
and adds the District of Columbia, which the Census Bureau places in the
South region and South Atlantic division.

## Usage

``` r
state_regions()
```

## Value

A data frame with 51 rows and columns `State`, `abb`, `region` and
`division`.

## Examples

``` r
table(state_regions()$region)
#> 
#> North Central     Northeast         South          West 
#>            12             9            17            13 
```
