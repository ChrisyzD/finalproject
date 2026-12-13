# Project proposal

To: BST260 Teaching Team, Fall 2026

## Overview

I propose two analyses, each written up as a vignette in this package.
The first uses NHANES; the second combines the RAND State Firearm Law
Database with the CDC firearm mortality data. Each vignette will
document where the data come from, give descriptive statistics for the
variables of interest, state the objective, and report findings and
limitations.

## Analysis 1: Sleep duration and depressive symptoms in NHANES

**Research question.** Among US adults, how does usual sleep duration
relate to the frequency of depressive symptoms?

**Motivation.** A meta-analysis of seven prospective studies found that
both short and long sleep duration were associated with a higher risk of
depression in adults, compared with normal sleep duration ([Zhai et al.
2015](#ref-Zhai2015)). In NHANES 2009-2016, short and long sleep were
each associated with depression defined by a questionnaire score, and
the relation was U-shaped ([Dong et al. 2022](#ref-Dong2022)). A
quantile regression analysis of NHANES and its Korean counterpart
reported that the differences in depression score between sleep groups
were larger at the upper quantiles of the score ([Pan et al.
2024](#ref-Pan2024)). These results are why I code sleep duration in
three categories and also fit a spline, so that the model does not force
a straight-line relation.

**Unit of analysis and population.** The unit is the individual survey
participant. The population is adults aged 20 and over in the 2009-2012
cycles, taken from the `NHANESraw` data frame of the NHANES R package
(11,778 participants). Age 20 is the cutoff because education and
marital status are only recorded from that age. The primary analysis
uses `NHANESraw` with its examination weights (`WTMEC2YR`, halved
because two cycles are combined) and design variables (`SDMVSTRA`,
`SDMVPSU`). The `NHANES` data frame is a resample of `NHANESraw` to
10,000 rows in which the same participant can appear more than once
(6,779 distinct participants), so a model fitted to it as if the rows
were independent would report standard errors that are too small. I will
use it only for comparison.

**Exposure.** `SleepHrsNight`, self-reported hours of sleep on a usual
weeknight. Because both short and long sleep are plausibly linked to
depression, I will code it as three categories (short: under 7 hours;
recommended: 7 to 8; long: 9 or more) and also model it as a continuous
variable with a spline. `SleepTrouble` (ever told a doctor about trouble
sleeping) is a secondary exposure. Participants missing `SleepHrsNight`
are excluded from the primary analysis. I will tabulate missingness by
age, sex and race, and compare the complete-case result with a
multiple-imputation analysis.

**Outcome.** `Depressed`, the self-reported number of days the
participant felt down, depressed or hopeless, recorded as None, Several
or Most. It is an ordered categorical variable. The primary analysis
treats it as binary (any days versus none); an ordinal model using all
three levels is a secondary analysis.

**Confounders.** Chosen before looking at the data: age, sex (`Gender`),
race (`Race1`), education, household income, marital status, BMI,
physical activity (`PhysActive`) and smoking. I will also check whether
the association differs by sex.

**Methods.** Survey-weighted descriptive tables and plots, and
survey-weighted logistic regression adjusted for the confounders above,
fitted with the `survey` package. An unweighted fit to the `NHANES` data
frame is shown for comparison. The main limitation is direction: the
data are cross-sectional and disturbed sleep is itself a symptom of
depression, so the results describe an association and not an effect of
sleep. Others are self-reported sleep, a single-item outcome that is not
a clinical diagnosis, and no information on antidepressant or sleep
medication in this extract.

## Analysis 2: State firearm legislation and firearm mortality

**Research question.** Do US states with more restrictive firearm
legislation have lower firearm death rates?

**Motivation.** In a study of the 50 states in 2007-2010, states in the
highest quartile of a legislative strength score had lower firearm
fatality rates than states in the lowest quartile, although the authors
note that the design could not establish cause and effect ([Fleegler et
al. 2013](#ref-Fleegler2013)). A state-level study of 25 firearm laws
and 2010 firearm mortality found that the direction of association
differed by law: nine were associated with lower mortality, nine with
higher mortality, and seven were inconclusive ([Kalesan et al.
2016](#ref-Kalesan2016)). A panel study of the 50 states over 1991-2016
with fixed effects found that a few specific laws, such as universal
background checks, were associated with lower homicide rates, while most
of the laws examined showed no consistent relation ([Siegel et al.
2019](#ref-Siegel2019)). Because the association appears to depend on
the type of law, I will examine counts within law classes as well as the
overall count. I will build a state-year panel, describe the association
between states, and use state and year effects as a robustness check.

**Unit of analysis and population.** The unit is the state-year: the 50
states and D.C. in the 12 years available in `cdcfiremort` (2005 and
2014-2024), 612 observations in total.

**Exposure.** From `gunleg` (RAND State Firearm Law Database, documented
in Hoch et al. ([2026](#ref-Hoch2026))) I will build, for each state and
year, the number of restrictive provisions in effect and the number of
permissive provisions in effect. A provision counts from its effective
date until its supersession date, using the `Effect` field for the
restrictive/permissive label, so that repealed or replaced provisions
are not counted twice. Records that only mark a repeal are not counted
as provisions. Every record has an effective date, but some are
approximate (January 1 used when the month is unknown, 1900 when the
year is unknown). These are flagged in `Effective.Date.Note`; I will
report how many there are and repeat the analysis without them. I will
also look at counts within law classes (for example background checks
and concealed carry) and not only the overall total.

**Outcome.** The firearm death rate per 100,000 population from
`cdcfiremort` (CDC NCHS). It is continuous. Homicide rates from
`cdcmurd` are a secondary outcome; 28 of its state-years have a
suppressed rate and will be treated as missing.

**Confounders.** Calendar year and census region and division (from
[`datasets::state.region`](https://rdrr.io/r/datasets/state.html) and
`state.division`).

**Methods.** I will write R functions that turn the legislation records
into a tidy state-year table. The primary analysis is descriptive:
time-series plots, maps, and regression of the death rate on the
legislation counts adjusted for year and region, with standard errors
clustered by state. It describes how mortality differs between states
with more and fewer provisions and does not estimate the effect of
passing a law. As a robustness check I will fit the same model with
state and year fixed effects, which removes differences between states
that do not change over time, such as rurality and gun ownership
culture. I expect that estimate to be imprecise, because the counts
change little within a state over these years: the restrictive count
changed by at most one provision between 2014 and 2024 in 25 of the 51
jurisdictions, and about 4% of its variance across state-years is within
state. Limitations: the design is ecological; a count treats all
provisions as equally important; states may legislate in response to
rising mortality; and the mortality series has a gap between 2005 and
2014.

## Changes since the submitted proposal

Revised on 2026-12-10. Two things changed. In Analysis 1 the primary
analysis now uses `NHANESraw` with survey weights, and `NHANES` is used
only for comparison. In Analysis 2 the between-state description is the
primary analysis, and the model with state and year fixed effects is a
robustness check. Repeal records are no longer counted as permissive
provisions.

## Deliverables

A valid R package named `finalproject` with a pkgdown site at
<https://chrisyzd.github.io/finalproject>, containing the two analysis
vignettes and documented functions for the data preparation steps.

## AI use disclosure

I used an AI tool in planning and writing this proposal.

- **Model:** Claude Fable 5.2.
- **Prompts:** I shared my own project ideas with AI and asked it to
  evaluate their feasibility, including whether the proposed research
  questions were appropriate for the available datasets and course
  requirements. After reviewing its feedback, I asked AI to rephrase and
  refine my ideas to make them clearer, more structured, and better
  aligned with the expectations of the final project proposal.
- **Where AI was used:** The AI proposed the candidate research
  questions I chose from, and it drafted the text of both analysis
  sections, including the variable coding, the confounder lists and the
  limitations. It also inspected `gunleg`, `cdcfiremort` and `cdcmurd`
  to check the years covered and how effective dates are recorded. I
  selected the topics and the scope, and I reviewed the draft. For the
  revision that added bibliographic references, the AI searched for the
  motivating papers, checked each one against its PubMed and Crossref
  records (and the RAND website for the database documentation), and
  drafted the Motivation paragraphs and `refs.bib`. For the December
  revision, the AI pointed out that the `NHANES` data frame contains
  repeated participants and that the legislation counts change little
  within a state, tabulated both in R, and redrafted the affected
  paragraphs. I decided to make `NHANESraw` the primary data and to
  treat the fixed-effects model as a robustness check.
- **What I learned:** What a proposal needs to specify (question, unit,
  exposure, outcome, confounders).

## References

Dong, Lu, Yongwei Xie, and Xiaohua Zou. 2022. “Association Between Sleep
Duration and Depression in US Adults: A Cross-Sectional Study.” *Journal
of Affective Disorders* 296: 183–88.
<https://doi.org/10.1016/j.jad.2021.09.075>.

Fleegler, Eric W., Lois K. Lee, Michael C. Monuteaux, David Hemenway,
and Rebekah Mannix. 2013. “Firearm Legislation and Firearm-Related
Fatalities in the United States.” *JAMA Internal Medicine* 173 (9):
732–40. <https://doi.org/10.1001/jamainternmed.2013.1286>.

Hoch, Emily, Amy Nabel, Gregory Weider Fauerbach, Andrew R. Morral,
Terry L. Schell, and Sierra Smucker. 2026. *Development of the RAND
State Firearm Law Database and Supporting Materials*. Tool TL-A243-2-v4.
RAND Corporation. <https://doi.org/10.7249/TLA243-2-v4>.

Kalesan, Bindu, Matthew E. Mobily, Olivia Keiser, Jeffrey A. Fagan, and
Sandro Galea. 2016. “Firearm Legislation and Firearm Mortality in the
USA: A Cross-Sectional, State-Level Study.” *The Lancet* 387 (10030):
1847–55. <https://doi.org/10.1016/S0140-6736(15)01026-0>.

Pan, Lulu, Chen Huang, Yahang Liu, et al. 2024. “Quantile Regression to
Explore Association of Sleep Duration with Depression Among Adults in
NHANES and KNHANES.” *Journal of Affective Disorders* 345: 244–51.
<https://doi.org/10.1016/j.jad.2023.10.126>.

Siegel, Michael, Molly Pahn, Ziming Xuan, Eric Fleegler, and David
Hemenway. 2019. “The Impact of State Firearm Laws on Homicide and
Suicide Deaths in the USA, 1991–2016: A Panel Study.” *Journal of
General Internal Medicine* 34 (10): 2021–28.
<https://doi.org/10.1007/s11606-019-04922-x>.

Zhai, Long, Hua Zhang, and Dongfeng Zhang. 2015. “Sleep Duration and
Depression Among Adults: A Meta-Analysis of Prospective Studies.”
*Depression and Anxiety* 32 (9): 664–70.
<https://doi.org/10.1002/da.22386>.
