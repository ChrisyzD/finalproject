#' Code usual sleep duration into three categories
#'
#' @param hours Numeric vector of self-reported hours of sleep per night.
#' @return A factor with levels `"7-8 h"` (the reference), `"<7 h"` and
#'   `">=9 h"`.
#' @examples
#' sleep_category(c(4, 6, 7, 8, 9, 12, NA))
#' @export
sleep_category <- function(hours) {
  out <- cut(hours, breaks = c(-Inf, 6, 8, Inf),
             labels = c("<7 h", "7-8 h", ">=9 h"))
  stats::relevel(out, ref = "7-8 h")
}

#' Derive the analysis variables for the sleep and depression analysis
#'
#' Adds the exposure, outcome and recoded confounders to the `NHANESraw`
#' data frame of the NHANES package. No rows are removed, so the result can
#' be passed to `survey::svydesign()` and restricted to a subpopulation
#' afterwards, which is what correct variance estimation requires.
#'
#' @param raw The `NHANESraw` data frame. The resampled `NHANES` data frame
#'   is also accepted; it has no weights, so `wt` is then not added.
#' @return `raw` with these added columns:
#'   \describe{
#'     \item{sleep_cat}{[sleep_category()] of `SleepHrsNight`.}
#'     \item{any_dep}{1 if `Depressed` is `"Several"` or `"Most"`, 0 if
#'       `"None"`.}
#'     \item{smoking}{`"Never"`, `"Former"` or `"Current"`, from `Smoke100`
#'       and `SmokeNow`.}
#'     \item{income}{Household income in four groups, from `HHIncomeMid`.}
#'     \item{wt}{Examination weight for the combined cycles: `WTMEC2YR`
#'       divided by the number of survey cycles present in `raw`. Pass all
#'       rows of `NHANESraw` so that the cycles are counted correctly.}
#'   }
#' @examples
#' if (requireNamespace("NHANES", quietly = TRUE)) {
#'   d <- nhanes_prepare(NHANES::NHANESraw)
#'   table(d$sleep_cat, d$any_dep)
#' }
#' @export
nhanes_prepare <- function(raw) {
  raw <- as.data.frame(raw)
  raw$sleep_cat <- sleep_category(raw$SleepHrsNight)
  raw$any_dep <- as.integer(raw$Depressed != "None")
  smoking <- ifelse(raw$Smoke100 == "No", "Never",
                    ifelse(raw$SmokeNow == "Yes", "Current", "Former"))
  raw$smoking <- factor(smoking, levels = c("Never", "Former", "Current"))
  raw$income <- cut(raw$HHIncomeMid, breaks = c(0, 25000, 55000, 99999, Inf),
                    labels = c("<$25k", "$25k-<55k", "$55k-<100k", ">=$100k"))
  if ("WTMEC2YR" %in% names(raw)) {
    raw$wt <- raw$WTMEC2YR / length(unique(raw$SurveyYr))
  }
  raw
}

#' Tabulate model coefficients with confidence intervals
#'
#' Works with any fitted object that has `coef()` and `vcov()` methods, so
#' the same call formats a `glm`, a `survey::svyglm`, a pooled
#' multiple-imputation result from `mitools::MIcombine()`, or an `lm` with a
#' cluster-robust covariance matrix supplied through `vcov.`.
#'
#' @param fit A fitted model.
#' @param pattern Optional regular expression. Only coefficients whose names
#'   match are returned.
#' @param exponentiate If `TRUE`, report `exp()` of the estimate and of the
#'   interval limits (odds ratios for a logistic model).
#' @param vcov. Optional covariance matrix to use in place of `vcov(fit)`.
#' @param df Degrees of freedom for the t reference distribution. The
#'   default, `Inf`, gives normal-theory intervals.
#' @param level Confidence level.
#' @return A data frame with columns `term`, `estimate`, `lower`, `upper`
#'   and `p`.
#' @examples
#' fit <- glm(am ~ wt + hp, data = mtcars, family = binomial)
#' coef_table(fit, exponentiate = TRUE)
#' @export
coef_table <- function(fit, pattern = NULL, exponentiate = FALSE,
                       vcov. = NULL, df = Inf, level = 0.95) {
  est <- stats::coef(fit)
  v <- if (is.null(vcov.)) stats::vcov(fit) else vcov.
  se <- sqrt(diag(as.matrix(v)))[names(est)]
  crit <- stats::qt(1 - (1 - level) / 2, df)
  out <- data.frame(term = names(est), estimate = est,
                    lower = est - crit * se, upper = est + crit * se,
                    p = 2 * stats::pt(-abs(est / se), df),
                    row.names = NULL, stringsAsFactors = FALSE)
  if (exponentiate) {
    out[c("estimate", "lower", "upper")] <-
      exp(out[c("estimate", "lower", "upper")])
  }
  if (!is.null(pattern)) out <- out[grepl(pattern, out$term), ]
  rownames(out) <- NULL
  out
}
