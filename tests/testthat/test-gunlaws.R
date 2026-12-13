toy <- data.frame(
  State = c("A", "A", "A", "B"),
  Law.Class = c("x", "x", "y", "x"),
  Effect = c("Restrictive", "Permissive", "Restrictive", "Restrictive"),
  Type.of.Change = c("Implement", "Repeal", "Implement", "Implement"),
  Effective.Date.Note = c("", "", "Not sure about year, so using 1/1/1900.", ""),
  Effective.Date.Year = c(2000L, 2010L, 1900L, 2015L),
  Effective.Date.Month = c(1L, 7L, 1L, 8L),
  Effective.Date.Day = c(1L, 1L, 1L, 1L),
  Supersession.Date.Year = c(2010L, NA, NA, NA),
  Supersession.Date.Month = c(7L, NA, NA, NA),
  Supersession.Date.Day = c(1L, NA, NA, NA)
)

test_that("law_dates builds dates and flags approximate records", {
  d <- law_dates(toy)
  expect_equal(d$effective[1], as.Date("2000-01-01"))
  expect_true(is.na(d$superseded[2]))
  expect_equal(d$date_approx, c(FALSE, FALSE, TRUE, FALSE))
})

test_that("a provision counts until the day it is superseded", {
  n <- law_counts(toy, 2009:2010)
  expect_equal(n$restrictive[n$State == "A"], c(2, 1))
  expect_equal(n$permissive[n$State == "A"], c(0, 0))
})

test_that("a law effective after the reference date waits a year", {
  n <- law_counts(toy, 2015:2016)
  expect_equal(n$restrictive[n$State == "B"], c(0, 1))
})

test_that("options change which records are counted", {
  expect_equal(law_counts(toy, 2012, drop_repeals = FALSE)$permissive, c(1, 0))
  expect_equal(law_counts(toy, 2012, drop_approx = TRUE)$restrictive, c(0, 0))
  by <- law_counts(toy, 2012, by_class = TRUE)
  expect_equal(nrow(by), 4)
  expect_equal(sum(by$restrictive), 1)
})

test_that("state_regions covers 51 jurisdictions", {
  r <- state_regions()
  expect_equal(nrow(r), 51)
  expect_equal(r$region[r$abb == "DC"], "South")
})

test_that("firearm_panel matches D.C. in the homicide data", {
  counts <- data.frame(State = c("Alabama", "District of Columbia"), year = 2020,
                       restrictive = 1:2, permissive = 0, net = 1:2)
  fm <- data.frame(YEAR = 2020, Location = counts$State,
                   Death.Rate = c(10, 20), Deaths. = c(100, 200))
  hm <- data.frame(YEAR = 2020, Location = c("AL", "District of Columbia"),
                   Death.Rate = c(5, NA))
  p <- firearm_panel(counts, fm, hm)
  expect_equal(p$homicide_rate, c(5, NA))
  expect_equal(p$abb, c("AL", "DC"))
  expect_equal(p$firearm_deaths, c(100, 200))
})
