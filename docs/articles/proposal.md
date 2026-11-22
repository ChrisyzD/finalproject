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

**Unit of analysis and population.** The unit is the individual survey
participant. The population is adults aged 20 and over in the `NHANES`
data frame of the NHANES R package (2009-2012 cycles). Age 20 is the
cutoff because education and marital status are only recorded from that
age. For population-level statements I will use `NHANESraw` with its
survey weights and design variables.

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

**Methods.** Descriptive tables and plots, logistic regression adjusted
for the confounders above, and survey-weighted estimates for comparison.
The main limitation is direction: the data are cross-sectional and
disturbed sleep is itself a symptom of depression, so the results
describe an association and not an effect of sleep. Others are
self-reported sleep, a single-item outcome that is not a clinical
diagnosis, and no information on antidepressant or sleep medication in
this extract.

## Analysis 2: State firearm legislation and firearm mortality

**Research question.** Do US states with more restrictive firearm
legislation have lower firearm death rates?

**Unit of analysis and population.** The unit is the state-year: the 50
states and D.C. in the 12 years available in `cdcfiremort` (2005 and
2014-2024), 612 observations in total.

**Exposure.** From `gunleg` (RAND State Firearm Law Database) I will
build, for each state and year, the number of restrictive provisions in
effect and the number of permissive provisions in effect. A provision
counts from its effective date until its supersession date, using the
`Effect` field for the restrictive/permissive label, so that repealed or
replaced provisions are not counted twice. Every record has an effective
date, but some are approximate (January 1 used when the month is
unknown, 1900 when the year is unknown). These are flagged in
`Effective.Date.Note`; I will report how many there are and repeat the
analysis without them. I will also look at counts within law classes
(for example background checks and concealed carry) and not only the
overall total.

**Outcome.** The firearm death rate per 100,000 population from
`cdcfiremort` (CDC NCHS). It is continuous. Homicide rates from
`cdcmurd` are a secondary outcome; 28 of its state-years have a
suppressed rate and will be treated as missing.

**Confounders.** Calendar year and census region and division (from
[`datasets::state.region`](https://rdrr.io/r/datasets/state.html) and
`state.division`). A model with state fixed effects will account for
differences between states that do not change over time, such as
rurality and gun ownership culture.

**Methods.** I will write R functions that turn the legislation records
into a tidy state-year table, then use time-series plots, maps, and
regression of the death rate on the legislation counts with state and
year effects. Limitations: the design is ecological; a count treats all
provisions as equally important; states may legislate in response to
rising mortality; and the mortality series has a gap between 2005 and
2014, so there is limited within-state change to learn from.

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
  selected the topics and the scope, and I reviewed the draft.
- **What I learned:** What a proposal needs to specify (question, unit,
  exposure, outcome, confounders)
