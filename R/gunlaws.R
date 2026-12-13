#' Add effective and supersession dates to the RAND firearm law records
#'
#' The RAND State Firearm Law Database stores each date as three integer
#' columns (year, month, day). This function turns them into `Date` columns
#' and flags the records whose effective date RAND marks as approximate.
#'
#' @param laws A data frame with the columns of [gunleg].
#' @return `laws` with four added columns:
#'   \describe{
#'     \item{effective}{`Date` the provision took effect.}
#'     \item{superseded}{`Date` the provision was superseded, `NA` if it is
#'       still in force.}
#'     \item{year_unknown}{`TRUE` if RAND did not know the year and entered
#'       1900.}
#'     \item{date_approx}{`TRUE` if `Effective.Date.Note` says the year, month
#'       or day is uncertain. Includes all `year_unknown` records.}
#'   }
#' @examples
#' data("gunleg", package = "finalproject")
#' laws <- law_dates(gunleg)
#' table(approximate = laws$date_approx, year_unknown = laws$year_unknown)
#' @export
law_dates <- function(laws) {
  make_date <- function(y, m, d) {
    out <- rep(as.Date(NA), length(y))
    ok <- !is.na(y)
    out[ok] <- as.Date(sprintf("%04d-%02d-%02d", y[ok], m[ok], d[ok]))
    out
  }
  laws$effective <- make_date(laws$Effective.Date.Year,
                              laws$Effective.Date.Month,
                              laws$Effective.Date.Day)
  laws$superseded <- make_date(laws$Supersession.Date.Year,
                               laws$Supersession.Date.Month,
                               laws$Supersession.Date.Day)
  laws$year_unknown <- laws$Effective.Date.Year == 1900
  uncertain <- "not sure|unknown|do not know|not certain|unclear|unsure"
  laws$date_approx <- laws$year_unknown |
    grepl(uncertain, laws$Effective.Date.Note, ignore.case = TRUE)
  laws
}

#' Count firearm law provisions in effect by state and year
#'
#' A provision is counted for a year if it took effect on or before the
#' reference date in that year and had not been superseded by that date. The
#' reference date defaults to July 1, the middle of the calendar year over
#' which CDC reports mortality.
#'
#' @param laws A data frame with the columns of [gunleg].
#' @param years Integer vector of calendar years.
#' @param by_class If `TRUE`, return one row per state, year and law class.
#' @param drop_repeals If `TRUE` (the default), records whose
#'   `Type.of.Change` is `"Repeal"` or `"See note"` are not counted. A repeal
#'   record marks the end of an earlier provision and is not itself a
#'   provision in force. The earlier provision already carries a supersession
#'   date, so it stops being counted either way.
#' @param drop_approx If `TRUE`, records with an approximate effective date
#'   (see [law_dates()]) are not counted.
#' @param month,day Reference date within each year.
#' @return A data frame with one row per state and year (and law class if
#'   `by_class = TRUE`), including combinations with no provisions. Columns:
#'   `State`, `year`, `Law.Class` (if requested), `restrictive`, `permissive`
#'   and `net` (restrictive minus permissive).
#' @examples
#' data("gunleg", package = "finalproject")
#' counts <- law_counts(gunleg, years = c(2005, 2014, 2024))
#' subset(counts, State == "Massachusetts")
#' @export
law_counts <- function(laws, years, by_class = FALSE, drop_repeals = TRUE,
                       drop_approx = FALSE, month = 7, day = 1) {
  if (!"effective" %in% names(laws)) laws <- law_dates(laws)
  states <- sort(unique(laws$State))
  classes <- sort(unique(laws$Law.Class))
  if (drop_repeals) {
    laws <- laws[!laws$Type.of.Change %in% c("Repeal", "See note"), ]
  }
  if (drop_approx) laws <- laws[!laws$date_approx, ]

  key <- list(State = factor(laws$State, levels = states))
  if (by_class) key$Law.Class <- factor(laws$Law.Class, levels = classes)

  one_year <- function(y) {
    on <- as.Date(sprintf("%04d-%02d-%02d", y, month, day))
    active <- laws$effective <= on &
      (is.na(laws$superseded) | laws$superseded > on)
    count <- function(effect) {
      as.data.frame(
        table(lapply(key, function(k) k[active & laws$Effect == effect])),
        responseName = tolower(effect), stringsAsFactors = FALSE
      )
    }
    out <- count("Restrictive")
    out$permissive <- count("Permissive")$permissive
    out$year <- y
    out
  }
  out <- do.call(rbind, lapply(years, one_year))
  out$net <- out$restrictive - out$permissive
  id_cols <- c("State", "year", if (by_class) "Law.Class")
  out <- out[do.call(order, out[id_cols]),
             c(id_cols, "restrictive", "permissive", "net")]
  rownames(out) <- NULL
  out
}

#' Census region and division for the 50 states and D.C.
#'
#' Wraps `datasets::state.region` and `datasets::state.division`, and adds
#' the District of Columbia, which the Census Bureau places in the South
#' region and South Atlantic division.
#'
#' @return A data frame with 51 rows and columns `State`, `abb`, `region`
#'   and `division`.
#' @examples
#' table(state_regions()$region)
#' @export
state_regions <- function() {
  out <- data.frame(
    State = c(datasets::state.name, "District of Columbia"),
    abb = c(datasets::state.abb, "DC"),
    region = c(as.character(datasets::state.region), "South"),
    division = c(as.character(datasets::state.division), "South Atlantic"),
    stringsAsFactors = FALSE
  )
  out[order(out$State), ]
}

#' Build the state-year analysis table for firearm laws and mortality
#'
#' Joins law counts from [law_counts()] to the CDC firearm death rate and,
#' optionally, the CDC homicide rate.
#'
#' @param counts Output of [law_counts()] with `by_class = FALSE`.
#' @param firemort A data frame with the columns of [cdcfiremort].
#' @param murd Optional data frame with the columns of [cdcmurd].
#' @return `counts` with added columns `abb`, `region`, `division`,
#'   `firearm_rate` and `firearm_deaths`, and `homicide_rate` if `murd` is
#'   given. Rates are deaths per 100,000 population. Suppressed homicide
#'   rates are `NA`.
#' @examples
#' data("gunleg", package = "finalproject")
#' data("cdcfiremort", package = "finalproject")
#' panel <- firearm_panel(law_counts(gunleg, unique(cdcfiremort$YEAR)),
#'                        cdcfiremort)
#' head(panel)
#' @export
firearm_panel <- function(counts, firemort, murd = NULL) {
  out <- merge(counts, state_regions(), by = "State")
  fm <- data.frame(State = firemort$Location, year = firemort$YEAR,
                   firearm_rate = firemort$Death.Rate,
                   firearm_deaths = firemort[[grep("^Deaths", names(firemort))]])
  out <- merge(out, fm, by = c("State", "year"))
  if (!is.null(murd)) {
    # cdcmurd uses postal codes, except that D.C. is spelled out
    regions <- state_regions()
    full <- match(murd$Location, regions$State)
    abb <- ifelse(is.na(full), murd$Location, regions$abb[full])
    hm <- data.frame(abb = abb, year = murd$YEAR,
                     homicide_rate = murd$Death.Rate)
    out <- merge(out, hm, by = c("abb", "year"), all.x = TRUE)
  }
  first <- c("State", "abb", "year", "region", "division")
  out <- out[order(out$State, out$year), c(first, setdiff(names(out), first))]
  rownames(out) <- NULL
  out
}
