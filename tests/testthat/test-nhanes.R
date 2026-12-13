test_that("sleep_category uses 7-8 hours as the reference", {
  x <- sleep_category(c(2, 6, 7, 8, 9, NA))
  expect_equal(levels(x)[1], "7-8 h")
  expect_equal(as.character(x), c("<7 h", "<7 h", "7-8 h", "7-8 h", ">=9 h", NA))
})

test_that("coef_table matches confint.default", {
  fit <- glm(am ~ wt, data = mtcars, family = binomial)
  tab <- coef_table(fit, pattern = "wt", exponentiate = TRUE)
  expect_equal(tab$estimate, unname(exp(coef(fit)["wt"])))
  expect_equal(c(tab$lower, tab$upper),
               unname(exp(confint.default(fit)["wt", ])))
})
