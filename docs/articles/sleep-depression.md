# Sleep duration and depressive symptoms in NHANES

## Abstract

Using the 2009–2012 NHANES survey data, this analysis examines the association between usual weeknight sleep and self-reported depressed mood among US adults aged 20 and older. In the adjusted analysis, adults who reported less than 7 hours of sleep had 1.55 times the odds of reporting depressed mood compared with those who reported 7–8 hours. The fitted probability was lowest near 7.75 hours. The data are cross-sectional, so the analysis cannot tell whether sleep affects mood or mood affects sleep.

## Objective

Among US adults, how does usual sleep duration relate to the frequency
of depressive symptoms?

The exposure is self-reported hours of sleep on a usual weeknight. The
outcome is how often the participant felt down, depressed or hopeless.
Both short and long sleep have been linked to depression: in a
meta-analysis of prospective studies ([Zhai et al.
2015](#ref-Zhai2015)), in NHANES 2009-2016 with a questionnaire-score
definition of depression ([Dong et al. 2022](#ref-Dong2022)), and in a
quantile regression analysis of NHANES and its Korean counterpart ([Pan
et al. 2024](#ref-Pan2024)). The analysis therefore does not assume a
straight-line relation. Sleep is coded in three categories and is also
modelled with a spline.

The data are cross-sectional, and disturbed sleep is itself a symptom of
depression. The results describe an association in the US adult
population. They do not show that changing sleep would change mood.

## Data provenance

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`finalproject`](https://github.com/ChrisyzD/finalproject)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(``NHANES``)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`survey`](http://r-survey.r-forge.r-project.org/survey/)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(``splines``)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`dplyr`](https://dplyr.tidyverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`tidyr`](https://tidyr.tidyverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
\
`raw`` ``<-`` `[`nhanes_prepare`](https://chrisyzd.github.io/finalproject/reference/nhanes_prepare.md)`(``NHANESraw``)`

The data come from the US National Health and Nutrition Examination
Survey (NHANES), run by the CDC National Center for Health Statistics.
NHANES selects a probability sample of the civilian
non-institutionalised US population, interviews participants at home,
and examines them in a mobile examination centre (MEC). I use the copy
distributed in the `NHANES` R package from CRAN (version 2.1.4), which
covers the 2009-2010 and 2011-2012 survey cycles. The package was built
for teaching and its documentation says it is not suitable for research;
the original files are at <https://www.cdc.gov/nchs/nhanes/>.

The package contains two data frames.

- `NHANESraw` has one row for each of the 20,293 participants in the two
  cycles, with the survey weights and design variables.
- `NHANES` has 10,000 rows resampled from `NHANESraw` to undo the
  oversampling in the survey design, so that it can be treated, for
  teaching, as a simple random sample of the US population. It has no
  weights.

\
[`c`](https://rdrr.io/r/base/c.html)`(``rows ``=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``NHANES``)``, distinct_participants ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``NHANES``$``ID``)``)``)`

                     rows distinct_participants
                    10000                  6779 

The same participant can appear several times in `NHANES`. A model
fitted to it as if the rows were independent reports standard errors
that are too small. The primary analysis therefore uses `NHANESraw` with
its weights and design variables, and `NHANES` is used only for a
comparison at the end. This is a change from the first version of the
proposal.

| Role | Variable | Definition in the NHANES package |
|----|----|----|
| Exposure | `SleepHrsNight` | Self-reported hours of sleep usually obtained at night on weekdays or workdays. Ages 16 and over. |
| Secondary exposure | `SleepTrouble` | Participant has told a doctor or other health professional that they had trouble sleeping. |
| Outcome | `Depressed` | Self-reported number of days the participant felt down, depressed or hopeless: None, Several, or Most. Ages 18 and over. |
| Confounders | `Age`, `Gender`, `Race1`, `Education`, `HHIncomeMid`, `MaritalStatus`, `BMI`, `PhysActive`, `Smoke100`, `SmokeNow` | Chosen in the proposal before looking at the data. |
| Design | `WTMEC2YR`, `SDMVSTRA`, `SDMVPSU` | Examination weight, stratum and primary sampling unit. |

[`nhanes_prepare()`](https://chrisyzd.github.io/finalproject/reference/nhanes_prepare.md)
in this package derives the analysis variables.

- `sleep_cat`: under 7 hours, 7 to 8 hours (the reference), or 9 hours
  and over.
- `any_dep`: 1 if `Depressed` is Several or Most, 0 if None. This is the
  primary outcome.
- `smoking`: never, former or current, combining `Smoke100` and
  `SmokeNow`.
- `income`: `HHIncomeMid` in four groups.
- `wt`: `WTMEC2YR` divided by two, because two two-year cycles are
  combined.

The depression question is asked in the MEC, so the examination weight
is the appropriate one.

## Study population

The population is adults aged 20 and over. Age 20 is the cutoff because
education and marital status are recorded only from that age.

\
`confounders`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Age"``, ``"Gender"``, ``"Race1"``, ``"Education"``, ``"income"``,`\
`                 ``"MaritalStatus"``, ``"BMI"``, ``"PhysActive"``, ``"smoking"``)`\
\
`raw``$``adult`` ``<-`` ``raw``$``Age`` ``>=`` ``20`` ``&`` ``raw``$``WTMEC2YR`` ``>`` ``0`\
`raw``$``has_outcome`` ``<-`` ``raw``$``adult`` ``&`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``raw``$``any_dep``)`\
`raw``$``has_exposure`` ``<-`` ``raw``$``has_outcome`` ``&`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``raw``$``SleepHrsNight``)`\
`raw``$``complete`` ``<-`` ``raw``$``has_exposure`` ``&`` `[`complete.cases`](https://rdrr.io/r/stats/complete.cases.html)`(``raw``[``confounders``]``)`\
\
`flow`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`  ``"All participants, 2009-2012"`` ``=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``raw``)``,`\
`  ``"Aged 20 and over"`` ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``raw``$``Age`` ``>=`` ``20``)``,`\
`  ``"Examined in the MEC"`` ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``raw``$``adult``)``,`\
`  ``"Depression item answered"`` ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``raw``$``has_outcome``)``,`\
`  ``"Sleep duration reported"`` ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``raw``$``has_exposure``)``,`\
`  ``"All confounders observed (analysis sample)"`` ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``raw``$``complete``)`\
`)`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``Step ``=`` `[`names`](https://rdrr.io/r/base/names.html)`(``flow``)``, Participants ``=`` ``big``(``flow``)``)``,`\
`             row.names ``=`` ``FALSE``, align ``=`` ``"lr"``, caption ``=`` ``"Selection of the analysis sample."``)`

| Step                                       | Participants |
|:-------------------------------------------|-------------:|
| All participants, 2009-2012                |       20,293 |
| Aged 20 and over                           |       11,778 |
| Examined in the MEC                        |       11,378 |
| Depression item answered                   |        9,962 |
| Sleep duration reported                    |        9,946 |
| All confounders observed (analysis sample) |        8,894 |

Selection of the analysis sample. {.table .caption-top}

The survey design is declared on all rows and then restricted to the
subpopulation. Restricting the data frame first would give wrong
standard errors, because the variance calculation needs every sampled
unit in each stratum.

\
`design`` ``<-`` `[`svydesign`](https://rdrr.io/pkg/survey/man/svydesign.html)`(``id ``=`` ``~``SDMVPSU``, strata ``=`` ``~``SDMVSTRA``, weights ``=`` ``~``wt``,`\
`                    nest ``=`` ``TRUE``, data ``=`` ``raw``)`\
`adults`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``design``, ``adult``)`\
`analysis`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``design``, ``complete``)`\
`df_design`` ``<-`` `[`degf`](https://rdrr.io/pkg/survey/man/svychisq.html)`(``analysis``)`

The design has 33 degrees of freedom (primary sampling units minus
strata). Confidence intervals use a t distribution with that many
degrees of freedom.

### Missing data

\
`adult_rows`` ``<-`` ``raw``[``raw``$``adult``, ``]`\
`adult_rows``$``age_group`` ``<-`` `[`cut`](https://rdrr.io/r/base/cut.html)`(``adult_rows``$``Age``, `[`c`](https://rdrr.io/r/base/c.html)`(``19``, ``39``, ``59``, ``80``)``,`\
`                            labels ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"20-39"``, ``"40-59"``, ``"60 and over"``)``)`\
`miss_vars`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``Depressed ``=`` ``"Depressed"``` , `Sleep duration`  ```=`` ``"SleepHrsNight"``,`\
``                `Household income`  ```=`` ``"income"``, BMI ``=`` ``"BMI"``,`\
`               Education ``=`` ``"Education"``` , `Marital status`  ```=`` ``"MaritalStatus"``,`\
`               Smoking ``=`` ``"smoking"``)`\
`miss`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``miss_vars``, ``function``(``v``)`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``adult_rows``[[``v``]``]``)``)``)`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(`\
`  `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``Variable ``=`` `[`names`](https://rdrr.io/r/base/names.html)`(``miss``)``, Missing ``=`` ``miss``,`\
`             Percent ``=`` ``n1``(``100`` ``*`` ``miss`` ``/`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``adult_rows``)``)``)``,`\
`  row.names ``=`` ``FALSE``, align ``=`` ``"lrr"``,`\
`  caption ``=`` ``"Missing values among examined adults aged 20 and over."`\
`)`

| Variable         | Missing | Percent |
|:-----------------|--------:|--------:|
| Depressed        |    1416 |    12.4 |
| Sleep duration   |      23 |     0.2 |
| Household income |    1197 |    10.5 |
| BMI              |     147 |     1.3 |
| Education        |      18 |     0.2 |
| Marital status   |       8 |     0.1 |
| Smoking          |       7 |     0.1 |

Missing values among examined adults aged 20 and over. {.table
.caption-top}

\
`missing_by`` ``<-`` ``function``(``group``)`` ``{`\
`  ``adult_rows`` ``|>`\
`    `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``Characteristic ``=`` ``group``, Level ``=`` `[`as.character`](https://rdrr.io/r/base/character.html)`(``.data``[[``group``]``]``)``)`` ``|>`\
`    `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(``Participants ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
``               `Depression item missing (%)`  ```=`` ``100`` ``*`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``Depressed``)``)``,`\
``               `Any analysis variable missing (%)`  ```=`` ``100`` ``*`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``!``complete``)``,`\
`              .groups ``=`` ``"drop"``)`\
`}`\
[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"age_group"``, ``"Gender"``, ``"Race1"``)``, ``missing_by``)``)`` ``|>`\
`  ``knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``digits ``=`` ``1``, caption ``=`` ``"Unweighted proportion missing, by age, sex and race."``)`

| Characteristic | Level | Participants | Depression item missing (%) | Any analysis variable missing (%) |
|:---|:---|---:|---:|---:|
| age_group | 20-39 | 3911 | 14.2 | 22.3 |
| age_group | 40-59 | 3775 | 13.0 | 22.5 |
| age_group | 60 and over | 3692 | 10.0 | 20.7 |
| Gender | female | 5829 | 14.3 | 23.3 |
| Gender | male | 5549 | 10.5 | 20.3 |
| Race1 | Black | 2500 | 13.8 | 24.9 |
| Race1 | Hispanic | 1155 | 12.2 | 27.0 |
| Race1 | Mexican | 1622 | 13.3 | 26.0 |
| Race1 | Other | 1242 | 19.2 | 29.1 |
| Race1 | White | 4859 | 9.8 | 15.8 |

Unweighted proportion missing, by age, sex and race. {.table
.caption-top}

Only 23 examined adults did not report sleep duration. The two variables
that cost the most observations are the depression item (12.4% missing)
and household income (10.5%). Missingness is not even across groups. It
is higher among women than men, and highest in the “Other” race group.
The complete-case analysis is valid only if, given the variables in the
model, missingness is unrelated to the outcome. A multiple-imputation
analysis below checks how much the result depends on this.

## Descriptive statistics

All estimates in this section are weighted and refer to US adults aged
20 and over in 2009-2012.

\
`with_outcome`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``design``, ``has_exposure``)`\
`with_outcome`` ``<-`` `[`update`](https://rdrr.io/r/stats/update.html)`(``with_outcome``,`\
`                       hours ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`pmin`](https://rdrr.io/r/base/Extremes.html)`(`[`pmax`](https://rdrr.io/r/base/Extremes.html)`(``SleepHrsNight``, ``3``)``, ``11``)``)``)`\
`dist`` ``<-`` `[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(`[`svymean`](https://rdrr.io/pkg/survey/man/surveysummary.html)`(``~``hours``, ``with_outcome``)``)`\
`dist``$``hours`` ``<-`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"hours"``, ``""``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``dist``)``)`\
`dist``$``panel`` ``<-`` ``"Share of adults (%)"`\
[`names`](https://rdrr.io/r/base/names.html)`(``dist``)``[``1``:``2``]`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"est"``, ``"se"``)`\
`by_hours`` ``<-`` `[`svyby`](https://rdrr.io/pkg/survey/man/svyby.html)`(``~``any_dep``, ``~``hours``, ``with_outcome``, ``svymean``)`\
`by_hours`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``hours ``=`` `[`as.character`](https://rdrr.io/r/base/character.html)`(``by_hours``$``hours``)``,`\
`                       est ``=`` ``by_hours``$``any_dep``, se ``=`` ``by_hours``$``se``,`\
`                       panel ``=`` ``"Depressed mood on several or more days (%)"``)`\
[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(``dist``, ``by_hours``)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``hours ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``hours``, levels ``=`` ``3``:``11``,`\
`                        labels ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"3 or less"``, ``4``:``10``, ``"11+"``)``)``,`\
`         panel ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``panel``, levels ``=`` `[`unique`](https://rdrr.io/r/base/unique.html)`(``panel``)``)``)`` ``|>`\
`  `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``hours``, ``100`` ``*`` ``est``)``)`` ``+`\
`  `[`geom_col`](https://ggplot2.tidyverse.org/reference/geom_bar.html)`(``data ``=`` ``~`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``.x``, ``panel`` ``==`` `[`levels`](https://rdrr.io/r/base/levels.html)`(``panel``)``[``1``]``)``, fill ``=`` ``"grey75"``)`` ``+`\
`  `[`geom_pointrange`](https://ggplot2.tidyverse.org/reference/geom_linerange.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``ymin ``=`` ``100`` ``*`` ``(``est`` ``-`` ``1.96`` ``*`` ``se``)``,`\
`                      ymax ``=`` ``100`` ``*`` ``(``est`` ``+`` ``1.96`` ``*`` ``se``)``)``, size ``=`` ``0.3``)`` ``+`\
`  `[`facet_wrap`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)`(``~``panel``, scales ``=`` ``"free_y"``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``x ``=`` ``"Usual hours of sleep on a weeknight"``, y ``=`` ``NULL``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``11``)`

![](sleep-depression_files/figure-html/fig-sleep-1.png)

Figure 1: Weighted distribution of usual sleep duration (left) and
weighted percentage reporting depressed mood on several or more days, by
sleep duration (right). Bars and vertical lines are 95% confidence
intervals. Durations of 3 hours or less and 11 hours or more are
grouped.

Mean sleep duration was 6.89 hours. 36.6% of adults reported under 7
hours and 6.9% reported 9 hours or more. 22.2% reported feeling down,
depressed or hopeless on several or more days, and 6.2% on most days.
The right panel shows the U shape reported in the literature: depressed
mood is least common at 7 to 8 hours and more common in both directions,
most of all among the few people sleeping 4 hours or less.

\
`# Weighted mean (numeric) or percentage (factor level) within each sleep group`\
`describe`` ``<-`` ``function``(``variable``, ``design``)`` ``{`\
`  ``f`` ``<-`` `[`as.formula`](https://rdrr.io/r/stats/formula.html)`(`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"~"``, ``variable``)``)`\
`  ``est`` ``<-`` `[`svyby`](https://rdrr.io/pkg/survey/man/svyby.html)`(``f``, ``~``sleep_cat``, ``design``, ``svymean``, na.rm ``=`` ``TRUE``)`\
`  ``values`` ``<-`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``est``[``, `[`seq`](https://rdrr.io/r/base/seq.html)`(``2``, ``(`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``est``)`` ``+`` ``1``)`` ``/`` ``2``)``, drop ``=`` ``FALSE``]``)``)`\
`  ``is_factor`` ``<-`` `[`is.factor`](https://rdrr.io/r/base/factor.html)`(``design``$``variables``[[``variable``]``]``)`\
`  `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`    Characteristic ``=`` ``if`` ``(``is_factor``)`` ``{`\
`      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``variable``, ``": "``, `[`sub`](https://rdrr.io/r/base/grep.html)`(``variable``, ``""``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``values``)``, fixed ``=`` ``TRUE``)``, ``" (%)"``)`\
`    ``}`` ``else`` ``{`\
`      `[`paste0`](https://rdrr.io/r/base/paste.html)`(``variable``, ``" (mean)"``)`\
`    ``}``,`\
`    ``values`` ``*`` ``if`` ``(``is_factor``)`` ``100`` ``else`` ``1``,`\
`    check.names ``=`` ``FALSE``, row.names ``=`` ``NULL`\
`  ``)`\
`}`\
`table_one`` ``<-`` `[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(`\
`  `[`c`](https://rdrr.io/r/base/c.html)`(``"Depressed"``, ``"SleepTrouble"``, ``confounders``)``, ``describe``, design ``=`` ``analysis`\
`)``)`\
`sizes`` ``<-`` `[`table`](https://rdrr.io/r/base/table.html)`(``analysis``$``variables``$``sleep_cat``)`\
[`names`](https://rdrr.io/r/base/names.html)`(``table_one``)``[``-``1``]`` ``<-`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%s (n = %s)"``, `[`names`](https://rdrr.io/r/base/names.html)`(``sizes``)``, ``big``(``sizes``)``)`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``table_one``, digits ``=`` ``1``,`\
`             caption ``=`` ``"Weighted characteristics of the analysis sample by sleep duration. n is the unweighted number of participants."``)`

| Characteristic | 7-8 h (n = 4,705) | \<7 h (n = 3,510) | \>=9 h (n = 679) |
|:---|---:|---:|---:|
| Depressed: None (%) | 82.2 | 72.2 | 74.5 |
| Depressed: Several (%) | 13.9 | 18.8 | 16.5 |
| Depressed: Most (%) | 3.8 | 9.1 | 9.1 |
| SleepTrouble: No (%) | 78.2 | 64.0 | 79.2 |
| SleepTrouble: Yes (%) | 21.8 | 36.0 | 20.8 |
| Age (mean) | 47.5 | 46.5 | 49.5 |
| Gender: female (%) | 51.5 | 48.3 | 59.6 |
| Gender: male (%) | 48.5 | 51.7 | 40.4 |
| Race1: Black (%) | 7.5 | 15.3 | 9.2 |
| Race1: Hispanic (%) | 4.8 | 6.1 | 4.9 |
| Race1: Mexican (%) | 7.3 | 7.2 | 9.4 |
| Race1: White (%) | 74.0 | 64.4 | 70.8 |
| Race1: Other (%) | 6.4 | 7.0 | 5.6 |
| Education: 8th Grade (%) | 4.5 | 5.1 | 7.2 |
| Education: 9 - 11th Grade (%) | 10.1 | 12.6 | 12.7 |
| Education: High School (%) | 19.6 | 24.3 | 23.6 |
| Education: Some College (%) | 30.6 | 34.0 | 30.4 |
| Education: College Grad (%) | 35.3 | 24.0 | 26.1 |
| income: \<\$25k (%) | 18.4 | 24.3 | 28.5 |
| income: \$25k-\<55k (%) | 28.4 | 29.9 | 29.6 |
| income: \$55k-\<100k (%) | 26.1 | 25.0 | 24.3 |
| income: \>=\$100k (%) | 27.2 | 20.7 | 17.5 |
| MaritalStatus: Divorced (%) | 9.9 | 11.9 | 9.4 |
| MaritalStatus: LivePartner (%) | 6.9 | 9.0 | 8.6 |
| MaritalStatus: Married (%) | 58.2 | 51.6 | 50.2 |
| MaritalStatus: NeverMarried (%) | 18.2 | 18.9 | 20.5 |
| MaritalStatus: Separated (%) | 1.7 | 3.0 | 2.4 |
| MaritalStatus: Widowed (%) | 5.1 | 5.7 | 9.0 |
| BMI (mean) | 28.5 | 29.5 | 28.5 |
| PhysActive: No (%) | 40.5 | 50.3 | 54.6 |
| PhysActive: Yes (%) | 59.5 | 49.7 | 45.4 |
| smoking: Never (%) | 58.1 | 51.3 | 53.7 |
| smoking: Former (%) | 26.1 | 22.9 | 23.9 |
| smoking: Current (%) | 15.8 | 25.8 | 22.4 |

Table 1: Weighted characteristics of the analysis sample by sleep
duration. n is the unweighted number of participants.

Short sleepers differ from the reference group in ways that also relate
to depression: they are more often Black, have lower income, are less
often married, and smoke more. Long sleepers are older and less
physically active. These differences are the reason for adjusting.

## Findings

### Primary analysis: any depressed days by sleep category

\
`logit`` ``<-`` ``function``(``terms``, ``design``, ``outcome`` ``=`` ``"any_dep"``)`` ``{`\
`  `[`svyglm`](https://rdrr.io/pkg/survey/man/svyglm.html)`(`[`reformulate`](https://rdrr.io/r/stats/delete.response.html)`(``terms``, ``outcome``)``, design ``=`` ``design``, family ``=`` ``quasibinomial``)`\
`}`\
\
`# Odds ratios for the sleep terms of one or more models`\
`sleep_or`` ``<-`` ``function``(``models``, ``df`` ``=`` ``df_design``)`` ``{`\
`  `[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``models``, ``coef_table``, pattern ``=`` ``"^sleep_cat|^SleepTrouble"``,`\
`                   exponentiate ``=`` ``TRUE``, df ``=`` ``df``)``, .id ``=`` ``"Model"``)`\
`}`\
\
`show_or`` ``<-`` ``function``(``tab``, ``caption``)`` ``{`\
`  ``tab`` ``|>`\
`    `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``term ``=`` `[`recode`](https://dplyr.tidyverse.org/reference/recode.html)`(``term``, ``"sleep_cat<7 h"`` ``=`` ``"Under 7 h vs 7-8 h"``,`\
`                         ``"sleep_cat>=9 h"`` ``=`` ``"9 h or more vs 7-8 h"``,`\
`                         ``"SleepTroubleYes"`` ``=`` ``"Sleep trouble, yes vs no"``)``,`\
``            `95% CI`  ```=`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.2f to %.2f"``, ``lower``, ``upper``)``,`\
`           p ``=`` `[`format.pval`](https://rdrr.io/r/base/format.pval.html)`(``p``, digits ``=`` ``2``, eps ``=`` ``0.001``)``)`` ``|>`\
`    `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``Model``, Comparison ``=`` ``term``` , `Odds ratio`  ```=`` ``estimate``, ``` `95% CI` ```, ``p``)`` ``|>`\
`    ``knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``digits ``=`` ``2``, caption ``=`` ``caption``)`\
`}`\
\
`fit_crude`` ``<-`` ``logit``(``"sleep_cat"``, ``analysis``)`\
`fit_main`` ``<-`` ``logit``(`[`c`](https://rdrr.io/r/base/c.html)`(``"sleep_cat"``, ``confounders``)``, ``analysis``)`\
`main_tab`` ``<-`` ``sleep_or``(`[`list`](https://rdrr.io/r/base/list.html)`(``"Unadjusted"`` ``=`` ``fit_crude``, ``"Adjusted (primary)"`` ``=`` ``fit_main``)``)`\
`show_or``(``main_tab``, ``"Survey-weighted logistic regression of any depressed days on sleep category."``)`

| Model              | Comparison           | Odds ratio | 95% CI       | p       |
|:-------------------|:---------------------|-----------:|:-------------|:--------|
| Unadjusted         | Under 7 h vs 7-8 h   |       1.79 | 1.54 to 2.07 | \<0.001 |
| Unadjusted         | 9 h or more vs 7-8 h |       1.59 | 1.18 to 2.14 | 0.0035  |
| Adjusted (primary) | Under 7 h vs 7-8 h   |       1.55 | 1.35 to 1.79 | \<0.001 |
| Adjusted (primary) | 9 h or more vs 7-8 h |       1.32 | 0.97 to 1.79 | 0.0792  |

Survey-weighted logistic regression of any depressed days on sleep
category. {.table .caption-top style="width:100%;"}

17.8% of adults sleeping 7 to 8 hours reported any depressed days,
against 28.3% of those sleeping under 7 hours and 26.0% of those
sleeping 9 hours or more.

After adjustment for age, sex, race, education, income, marital status,
BMI, physical activity and smoking, the odds of reporting any depressed
days were 1.55 times as high for short sleepers as for the reference
group (95% CI 1.35 to 1.79). For long sleepers the odds ratio was 1.32
(95% CI 0.97 to 1.79). Adjustment moved both odds ratios toward 1, from
1.79 and 1.59. The association with short sleep is clearly present after
adjustment. The estimate for long sleep is in the same direction, and
its interval includes 1: only 6.9% of adults are long sleepers, so it is
estimated with less precision.

\
[`coef_table`](https://chrisyzd.github.io/finalproject/reference/coef_table.md)`(``fit_main``, exponentiate ``=`` ``TRUE``, df ``=`` ``df_design``)`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(``term`` ``!=`` ``"(Intercept)"``)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``` `95% CI`  ```=`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.2f to %.2f"``, ``lower``, ``upper``)``)`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``Term ``=`` ``term``` , `Odds ratio`  ```=`` ``estimate``, ``` `95% CI` ```)`` ``|>`\
`  ``knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``digits ``=`` ``2``, caption ``=`` ``"All coefficients of the primary model. Reference levels: 7-8 h, female, Black, 8th grade, income under $25k, divorced, not physically active, never smoker."``)`

| Term                      | Odds ratio | 95% CI       |
|:--------------------------|-----------:|:-------------|
| sleep_cat\<7 h            |       1.55 | 1.35 to 1.79 |
| sleep_cat\>=9 h           |       1.32 | 0.97 to 1.79 |
| Age                       |       1.00 | 0.99 to 1.00 |
| Gendermale                |       0.64 | 0.55 to 0.74 |
| Race1Hispanic             |       1.59 | 1.26 to 2.01 |
| Race1Mexican              |       1.31 | 1.02 to 1.69 |
| Race1White                |       1.11 | 0.92 to 1.35 |
| Race1Other                |       1.14 | 0.90 to 1.44 |
| Education9 - 11th Grade   |       1.08 | 0.81 to 1.44 |
| EducationHigh School      |       1.11 | 0.79 to 1.57 |
| EducationSome College     |       0.94 | 0.63 to 1.39 |
| EducationCollege Grad     |       0.95 | 0.62 to 1.45 |
| income\$25k-\<55k         |       0.72 | 0.62 to 0.84 |
| income\$55k-\<100k        |       0.65 | 0.53 to 0.79 |
| income\>=\$100k           |       0.60 | 0.48 to 0.74 |
| MaritalStatusLivePartner  |       0.94 | 0.79 to 1.12 |
| MaritalStatusMarried      |       0.63 | 0.51 to 0.78 |
| MaritalStatusNeverMarried |       1.01 | 0.81 to 1.25 |
| MaritalStatusSeparated    |       1.25 | 0.87 to 1.81 |
| MaritalStatusWidowed      |       0.86 | 0.62 to 1.18 |
| BMI                       |       1.02 | 1.01 to 1.03 |
| PhysActiveYes             |       0.73 | 0.63 to 0.85 |
| smokingFormer             |       1.34 | 1.14 to 1.57 |
| smokingCurrent            |       1.91 | 1.56 to 2.33 |

Table 2: All coefficients of the primary model. Reference levels: 7-8 h,
female, Black, 8th grade, income under \$25k, divorced, not physically
active, never smoker.

Among the confounders, current smoking, low household income and female
sex are associated with higher odds of depressed mood, and being married
and being physically active with lower odds.

### Shape of the relation

\
`fit_spline`` ``<-`` ``logit``(`[`c`](https://rdrr.io/r/base/c.html)`(``"ns(SleepHrsNight, 3)"``, ``confounders``)``, ``analysis``)`\
`fit_linear`` ``<-`` ``logit``(`[`c`](https://rdrr.io/r/base/c.html)`(``"SleepHrsNight"``, ``confounders``)``, ``analysis``)`\
\
`template`` ``<-`` ``analysis``$``variables``[``1``, ``confounders``]`\
`template``[``]`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``45``, ``"female"``, ``"White"``, ``"Some College"``, ``"$55k-<100k"``,`\
`                   ``"Married"``, ``28``, ``"Yes"``, ``"Never"``)`\
`grid`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``SleepHrsNight ``=`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``4``, ``10``, by ``=`` ``0.25``)``, ``template``,`\
`                   row.names ``=`` ``NULL``)`\
`for`` ``(``v`` ``in`` ``confounders``)`` ``{`\
`  ``if`` ``(`[`is.factor`](https://rdrr.io/r/base/factor.html)`(``raw``[[``v``]``]``)``)`` ``grid``[[``v``]``]`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``grid``[[``v``]``]``, `[`levels`](https://rdrr.io/r/base/levels.html)`(``raw``[[``v``]``]``)``)`\
`}`\
`pred`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``fit_spline``, newdata ``=`` ``grid``, type ``=`` ``"link"``)`\
`crit`` ``<-`` `[`qt`](https://rdrr.io/r/stats/TDist.html)`(``0.975``, ``df_design``)`\
`grid``$``fit`` ``<-`` `[`plogis`](https://rdrr.io/r/stats/Logistic.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``pred``)``)`\
`grid``$``lower`` ``<-`` `[`plogis`](https://rdrr.io/r/stats/Logistic.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``pred``)`` ``-`` ``crit`` ``*`` `[`SE`](https://rdrr.io/pkg/survey/man/SE.html)`(``pred``)``)`\
`grid``$``upper`` ``<-`` `[`plogis`](https://rdrr.io/r/stats/Logistic.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``pred``)`` ``+`` ``crit`` ``*`` `[`SE`](https://rdrr.io/pkg/survey/man/SE.html)`(``pred``)``)`\
\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``grid``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``SleepHrsNight``, ``100`` ``*`` ``fit``)``)`` ``+`\
`  `[`geom_ribbon`](https://ggplot2.tidyverse.org/reference/geom_ribbon.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``ymin ``=`` ``100`` ``*`` ``lower``, ymax ``=`` ``100`` ``*`` ``upper``)``, fill ``=`` ``"grey80"``)`` ``+`\
`  `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``0.9``)`` ``+`\
`  `[`scale_x_continuous`](https://ggplot2.tidyverse.org/reference/scale_continuous.html)`(``breaks ``=`` ``4``:``10``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``x ``=`` ``"Usual hours of sleep on a weeknight"``,`\
`       y ``=`` ``"Any depressed days (%)"``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``11``)`

![](sleep-depression_files/figure-html/fig-spline-1.png)

Figure 2: Adjusted probability of reporting any depressed days by usual
sleep duration, from a model with a natural cubic spline (3 degrees of
freedom). The curve is for a 45-year-old white married woman with some
college education, household income of \$55,000 to \$100,000, BMI 28,
physically active, never smoker. The band is a pointwise 95% confidence
interval.

With sleep duration entered as a spline, the adjusted probability of
depressed mood is lowest at about 7.75 hours and rises on both sides.
The rise is steeper toward short sleep. The spline fits better than a
straight line (Rao-Scott test, p = 0.0072), so a single slope per hour
of sleep would misdescribe the relation. The interval is wide above 9
hours, where there are few participants.

### Secondary analyses

\
`fit_ordinal`` ``<-`` `[`svyolr`](https://rdrr.io/pkg/survey/man/svyolr.html)`(`[`reformulate`](https://rdrr.io/r/stats/delete.response.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"sleep_cat"``, ``confounders``)``, ``"Depressed"``)``,`\
`                      design ``=`` ``analysis``)`\
`fit_trouble`` ``<-`` ``logit``(`[`c`](https://rdrr.io/r/base/c.html)`(``"sleep_cat"``, ``"SleepTrouble"``, ``confounders``)``, ``analysis``)`\
`by_sex`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``Women ``=`` ``"female"``, Men ``=`` ``"male"``)``, ``function``(``g``)`` ``{`\
`  ``logit``(`[`c`](https://rdrr.io/r/base/c.html)`(``"sleep_cat"``, `[`setdiff`](https://generics.r-lib.org/reference/setops.html)`(``confounders``, ``"Gender"``)``)``,`\
`        `[`subset`](https://rdrr.io/r/base/subset.html)`(``analysis``, ``Gender`` ``==`` ``g``)``)`\
`}``)`\
`fit_interaction`` ``<-`` ``logit``(`[`c`](https://rdrr.io/r/base/c.html)`(``"sleep_cat * Gender"``, ``confounders``)``, ``analysis``)`\
`test_sex`` ``<-`` `[`regTermTest`](https://rdrr.io/pkg/survey/man/regTermTest.html)`(``fit_interaction``, ``~``sleep_cat``:``Gender``)`\
\
`secondary_tab`` ``<-`` ``sleep_or``(`[`c`](https://rdrr.io/r/base/c.html)`(`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(``"Ordinal outcome (None / Several / Most)"`` ``=`` ``fit_ordinal``,`\
`       ``"Adding sleep trouble"`` ``=`` ``fit_trouble``)``,`\
`  `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``by_sex``, `[`paste`](https://rdrr.io/r/base/paste.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``by_sex``)``, ``"only"``)``)`\
`)``)`\
`show_or``(``secondary_tab``, ``"Secondary analyses. All models are adjusted for the confounders of the primary model."``)`

| Model | Comparison | Odds ratio | 95% CI | p |
|:---|:---|---:|:---|:---|
| Ordinal outcome (None / Several / Most) | Under 7 h vs 7-8 h | 1.58 | 1.38 to 1.81 | \<0.001 |
| Ordinal outcome (None / Several / Most) | 9 h or more vs 7-8 h | 1.36 | 1.01 to 1.83 | 0.041 |
| Adding sleep trouble | Under 7 h vs 7-8 h | 1.36 | 1.17 to 1.57 | \<0.001 |
| Adding sleep trouble | 9 h or more vs 7-8 h | 1.35 | 1.00 to 1.82 | 0.050 |
| Adding sleep trouble | Sleep trouble, yes vs no | 2.59 | 2.16 to 3.12 | \<0.001 |
| Women only | Under 7 h vs 7-8 h | 1.59 | 1.32 to 1.92 | \<0.001 |
| Women only | 9 h or more vs 7-8 h | 1.30 | 0.89 to 1.91 | 0.174 |
| Men only | Under 7 h vs 7-8 h | 1.54 | 1.22 to 1.93 | \<0.001 |
| Men only | 9 h or more vs 7-8 h | 1.38 | 0.95 to 2.01 | 0.084 |

Secondary analyses. All models are adjusted for the confounders of the
primary model. {.table .caption-top}

**Ordinal outcome.** A proportional-odds model uses all three levels of
`Depressed`. Its odds ratios, 1.58 for short sleep and 1.36 for long
sleep, are close to those of the binary model, and with the extra
information the interval for long sleep (1.01 to 1.83) no longer
includes 1. Collapsing the outcome to two levels did not create the main
result.

**Sleep trouble.** Having told a health professional about trouble
sleeping is strongly associated with depressed mood (odds ratio 2.59,
95% CI 2.16 to 3.12). With it in the model the odds ratio for short
sleep falls to 1.36. Part of the association between short sleep and
depressed mood is therefore shared with sleep complaints, and part
remains.

**Sex.** The odds ratios are similar in women and men, and the test of
interaction between sleep category and sex gives p = 0.87. There is no
evidence that the association differs by sex.

### Multiple imputation

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`mice`](https://github.com/amices/mice)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(``mitools``)`\
\
`impute_vars`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"SleepHrsNight"``, ``"Depressed"``, ``"SleepTrouble"``, ``"Age"``, ``"Gender"``,`\
`                 ``"Race1"``, ``"Education"``, ``"HHIncomeMid"``, ``"MaritalStatus"``, ``"BMI"``,`\
`                 ``"PhysActive"``, ``"smoking"``, ``"wt"``)`\
`to_impute`` ``<-`` ``raw``[``raw``$``adult``, ``impute_vars``]`\
`n_imputations`` ``<-`` ``5`\
`imputed`` ``<-`` `[`mice`](https://amices.org/mice/reference/mice.html)`(``to_impute``, m ``=`` ``n_imputations``, seed ``=`` ``260``, printFlag ``=`` ``FALSE``)`\
\
`fit_imputed`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n_imputations``)``, ``function``(``i``)`` ``{`\
`  ``filled`` ``<-`` ``raw`\
`  ``filled``[``filled``$``adult``, ``impute_vars``]`` ``<-`` `[`complete`](https://tidyr.tidyverse.org/reference/complete.html)`(``imputed``, ``i``)`\
`  ``smoking`` ``<-`` ``filled``$``smoking`\
`  ``filled`` ``<-`` `[`nhanes_prepare`](https://chrisyzd.github.io/finalproject/reference/nhanes_prepare.md)`(``filled``)``  ``# recodes sleep, outcome and income`\
`  ``filled``$``smoking`` ``<-`` ``smoking``         ``# keep the imputed value`\
`  ``filled_design`` ``<-`` `[`svydesign`](https://rdrr.io/pkg/survey/man/svydesign.html)`(``id ``=`` ``~``SDMVPSU``, strata ``=`` ``~``SDMVSTRA``, weights ``=`` ``~``wt``,`\
`                             nest ``=`` ``TRUE``, data ``=`` ``filled``)`\
`  ``logit``(`[`c`](https://rdrr.io/r/base/c.html)`(``"sleep_cat"``, ``confounders``)``, `[`subset`](https://rdrr.io/r/base/subset.html)`(``filled_design``, ``adult``)``)`\
`}``)`\
`pooled`` ``<-`` `[`MIcombine`](https://rdrr.io/pkg/mitools/man/MIcombine.html)`(``fit_imputed``)`\
\
`mi_tab`` ``<-`` ``sleep_or``(`[`list`](https://rdrr.io/r/base/list.html)`(``"Complete cases"`` ``=`` ``fit_main``,`\
`                        ``"Multiple imputation"`` ``=`` ``pooled``)``)`\
`mi_tab``$``Model`` ``<-`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%s (n = %s)"``, ``mi_tab``$``Model``,`\
`                        `[`rep`](https://rdrr.io/r/base/rep.html)`(``big``(`[`c`](https://rdrr.io/r/base/c.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``raw``$``complete``)``, `[`sum`](https://rdrr.io/r/base/sum.html)`(``raw``$``adult``)``)``)``, each ``=`` ``2``)``)`\
`show_or``(``mi_tab``, ``"Primary model on complete cases and after multiple imputation."``)`

| Model | Comparison | Odds ratio | 95% CI | p |
|:---|:---|---:|:---|:---|
| Complete cases (n = 8,894) | Under 7 h vs 7-8 h | 1.55 | 1.35 to 1.79 | \<0.001 |
| Complete cases (n = 8,894) | 9 h or more vs 7-8 h | 1.32 | 0.97 to 1.79 | 0.079 |
| Multiple imputation (n = 11,378) | Under 7 h vs 7-8 h | 1.60 | 1.40 to 1.82 | \<0.001 |
| Multiple imputation (n = 11,378) | 9 h or more vs 7-8 h | 1.32 | 0.97 to 1.78 | 0.073 |

Primary model on complete cases and after multiple imputation. {.table
.caption-top}

Missing values of the exposure, outcome and confounders were imputed 5
times by chained equations with the `mice` package, among all 11,378
examined adults. The imputation model included every analysis variable
and the survey weight. The primary model was fitted to each completed
data set with the survey design, and the results were pooled with
Rubin’s rules. The odds ratios are close to the complete-case estimates.
The conclusion does not depend on restricting to complete cases,
provided the data are missing at random given the variables used.

### Comparison with the resampled `NHANES` data frame

\
`resampled`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(`[`nhanes_prepare`](https://chrisyzd.github.io/finalproject/reference/nhanes_prepare.md)`(``NHANES``)``, ``Age`` ``>=`` ``20``)`\
`fit_resampled`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(`[`reformulate`](https://rdrr.io/r/stats/delete.response.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"sleep_cat"``, ``confounders``)``, ``"any_dep"``)``,`\
`                     data ``=`` ``resampled``, family ``=`` ``binomial``)`\
`used`` ``<-`` ``resampled``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(`[`model.frame`](https://rdrr.io/r/stats/model.frame.html)`(``fit_resampled``)``)``, ``]`\
\
`cmp`` ``<-`` `[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(`\
`  ``sleep_or``(`[`list`](https://rdrr.io/r/base/list.html)`(``"NHANESraw, survey-weighted"`` ``=`` ``fit_main``)``)``,`\
`  ``sleep_or``(`[`list`](https://rdrr.io/r/base/list.html)`(``"NHANES, unweighted, rows treated as independent"`` ``=`` ``fit_resampled``)``,`\
`           df ``=`` ``Inf``)`\
`)`\
`cmp``$``` `Width of CI on log scale` ``` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``cmp``$``upper``)`` ``-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``cmp``$``lower``)`\
`cmp`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``Comparison ``=`` `[`recode`](https://dplyr.tidyverse.org/reference/recode.html)`(``term``, ``"sleep_cat<7 h"`` ``=`` ``"Under 7 h vs 7-8 h"``,`\
`                             ``"sleep_cat>=9 h"`` ``=`` ``"9 h or more vs 7-8 h"``)``,`\
``          `95% CI`  ```=`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.2f to %.2f"``, ``lower``, ``upper``)``)`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``Model``, ``Comparison``` , `Odds ratio`  ```=`` ``estimate``, ``` `95% CI` ```,`\
`         ``` `Width of CI on log scale` ```)`` ``|>`\
`  ``knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``digits ``=`` ``2``, caption ``=`` ``"The primary model fitted to the two data frames."``)`

| Model | Comparison | Odds ratio | 95% CI | Width of CI on log scale |
|:---|:---|---:|:---|---:|
| NHANESraw, survey-weighted | Under 7 h vs 7-8 h | 1.55 | 1.35 to 1.79 | 0.28 |
| NHANESraw, survey-weighted | 9 h or more vs 7-8 h | 1.32 | 0.97 to 1.79 | 0.62 |
| NHANES, unweighted, rows treated as independent | Under 7 h vs 7-8 h | 1.69 | 1.47 to 1.95 | 0.28 |
| NHANES, unweighted, rows treated as independent | 9 h or more vs 7-8 h | 1.34 | 1.04 to 1.72 | 0.50 |

The primary model fitted to the two data frames. {.table .caption-top}

The model fitted to `NHANES` uses 5,905 rows, which are 3,732 distinct
participants. That is fewer distinct participants than the primary
analysis has, yet its intervals are as narrow or narrower, and for long
sleep the interval excludes 1. The precision is overstated: the model
counts some participants more than once and ignores the clustering in
the survey design. This is the reason the primary analysis uses
`NHANESraw`.

## Limitations

- **Direction.** The data are cross-sectional. Insomnia and hypersomnia
  are diagnostic symptoms of depression, so depression may shorten or
  lengthen sleep as much as sleep affects mood. The estimates are
  associations.
- **Outcome.** `Depressed` is a single question about the past two
  weeks. It is not a diagnosis and is not the full depression
  questionnaire used by Dong et al. ([2022](#ref-Dong2022)).
- **Exposure.** Sleep duration is self-reported in whole hours for
  weeknights only. People with depressed mood may report their sleep
  differently.
- **Unmeasured confounding.** This extract has no information on
  antidepressants or sleep medication, chronic pain, shift work or sleep
  apnoea. Each could relate to both sleep and mood.
- **Missing data.** 21.8% of examined adults lack at least one analysis
  variable. Multiple imputation gave the same answer, and it would not
  correct for missingness that depends on unobserved depression itself.
- **Imputation and the survey design.** The imputation model includes
  the weight and ignores strata and clusters. This is a simplification.
- **Teaching data.** The `NHANES` package is a convenience copy of the
  2009-2012 files. Findings should be confirmed on the original NCHS
  files before any substantive use, and they describe 2009-2012.

## Conclusion

Among US adults in 2009-2012, those who usually slept under 7 hours on
weeknights had 1.55 times the odds of reporting depressed mood on
several or more days in the past two weeks, compared with those who
slept 7 to 8 hours, after adjustment for demographic, socioeconomic and
behavioural characteristics. The relation is U-shaped, with the lowest
adjusted probability near 7.75 hours. The excess among long sleepers is
smaller and less precisely estimated. The association is similar in
women and men, appears with a binary and with an ordinal outcome, and is
unchanged by multiple imputation. Because disturbed sleep is a symptom
of depression and the data are cross-sectional, these results do not
show the direction of the relation.

## AI use disclosure

- **Model:** Claude Fable 5.2, used through Claude Code.
- **Where AI was used:** The AI wrote the helper functions
  ([`sleep_category()`](https://chrisyzd.github.io/finalproject/reference/sleep_category.md),
  [`nhanes_prepare()`](https://chrisyzd.github.io/finalproject/reference/nhanes_prepare.md),
  [`coef_table()`](https://chrisyzd.github.io/finalproject/reference/coef_table.md)),
  their tests, the analysis code in this vignette and the first draft of
  the text. It also pointed out that `NHANES` contains repeated
  participants and proposed using `NHANESraw` with the survey design as
  the primary analysis.
- **What I did:** I chose the question, variables and confounders in the
  proposal, and approved the change of primary data.

- **Final site polish:** ChatGPT helped summarize the existing findings for the abstract and make the code easier to navigate. It did not change the analyses or results during this pass.

## References

Dong, Lu, Yongwei Xie, and Xiaohua Zou. 2022. “Association Between Sleep
Duration and Depression in US Adults: A Cross-Sectional Study.” *Journal
of Affective Disorders* 296: 183–88.
<https://doi.org/10.1016/j.jad.2021.09.075>.

Pan, Lulu, Chen Huang, Yahang Liu, et al. 2024. “Quantile Regression to
Explore Association of Sleep Duration with Depression Among Adults in
NHANES and KNHANES.” *Journal of Affective Disorders* 345: 244–51.
<https://doi.org/10.1016/j.jad.2023.10.126>.

Zhai, Long, Hua Zhang, and Dongfeng Zhang. 2015. “Sleep Duration and
Depression Among Adults: A Meta-Analysis of Prospective Studies.”
*Depression and Anxiety* 32 (9): 664–70.
<https://doi.org/10.1002/da.22386>.
