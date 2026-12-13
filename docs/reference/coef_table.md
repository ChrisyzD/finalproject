# Tabulate model coefficients with confidence intervals

Works with any fitted object that has
[`coef()`](https://rdrr.io/r/stats/coef.html) and
[`vcov()`](https://rdrr.io/r/stats/vcov.html) methods, so the same call
formats a `glm`, a
[`survey::svyglm`](https://rdrr.io/pkg/survey/man/svyglm.html), a pooled
multiple-imputation result from
[`mitools::MIcombine()`](https://rdrr.io/pkg/mitools/man/MIcombine.html),
or an `lm` with a cluster-robust covariance matrix supplied through
`vcov.`.

## Usage

``` r
coef_table(
  fit,
  pattern = NULL,
  exponentiate = FALSE,
  vcov. = NULL,
  df = Inf,
  level = 0.95
)
```

## Arguments

- fit:

  A fitted model.

- pattern:

  Optional regular expression. Only coefficients whose names match are
  returned.

- exponentiate:

  If `TRUE`, report [`exp()`](https://rdrr.io/r/base/Log.html) of the
  estimate and of the interval limits (odds ratios for a logistic
  model).

- vcov.:

  Optional covariance matrix to use in place of `vcov(fit)`.

- df:

  Degrees of freedom for the t reference distribution. The default,
  `Inf`, gives normal-theory intervals.

- level:

  Confidence level.

## Value

A data frame with columns `term`, `estimate`, `lower`, `upper` and `p`.

## Examples

``` r
fit <- glm(am ~ wt + hp, data = mtcars, family = binomial)
coef_table(fit, exponentiate = TRUE)
#>          term     estimate        lower        upper           p
#> 1 (Intercept) 1.561455e+08 7.203795e+01 3.384524e+14 0.011258199
#> 2          wt 3.085967e-04 7.539288e-07 1.263142e-01 0.008433813
#> 3          hp 1.036921e+00 1.001498e+00 1.073596e+00 0.040914646
```
