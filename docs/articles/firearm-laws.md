# State firearm legislation and firearm mortality

## Abstract

This analysis combines RAND state firearm law records and CDC firearm mortality data for the 50 states and D.C. in 2005 and 2014–2024. States with more restrictive provisions had lower firearm death rates; within the same Census region, each additional provision was associated with about 0.27 fewer deaths per 100,000 people. There was little change in provision counts within states, so the analysis does not establish whether the laws caused the difference.

## Objective

Do US states with more restrictive firearm legislation have lower
firearm death rates?

This vignette describes how the firearm death rate differs between
states that have more and fewer firearm law provisions in force. It is
an ecological description of 50 states and D.C. It does not estimate
what would happen to mortality if a state passed a law. A model with
state and year fixed effects is included as a robustness check and not
as the main result, for a reason shown in the descriptive statistics:
the number of provisions changes very little within a state over the
years for which mortality is available.

Earlier work motivates the question. States with stronger firearm
legislation had lower firearm fatality rates in 2007-2010 ([Fleegler et
al. 2013](#ref-Fleegler2013)). The direction of association differed
from law to law in a study of 25 laws ([Kalesan et al.
2016](#ref-Kalesan2016)), and in a 1991-2016 panel only a few specific
laws were associated with lower homicide rates ([Siegel et al.
2019](#ref-Siegel2019)). For that reason the analysis looks at counts
within law classes as well as the overall count.

## Data provenance

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`finalproject`](https://github.com/ChrisyzD/finalproject)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`dplyr`](https://dplyr.tidyverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`tidyr`](https://tidyr.tidyverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`sandwich`](https://sandwich.R-Forge.R-project.org/)`)`\
\
[`data`](https://rdrr.io/r/utils/data.html)`(``"gunleg"``, package ``=`` ``"finalproject"``)`\
[`data`](https://rdrr.io/r/utils/data.html)`(``"cdcfiremort"``, package ``=`` ``"finalproject"``)`\
[`data`](https://rdrr.io/r/utils/data.html)`(``"cdcmurd"``, package ``=`` ``"finalproject"``)`

Three data frames are used. All three ship with this package and were
inherited from the course template (`vjcitn/bst260project-template`); I
did not download or alter them.

| Data frame | Source | Unit | Rows |
|----|----|----|----|
| `gunleg` | RAND State Firearm Law Database ([Hoch et al. 2026](#ref-Hoch2026)), retrieved by the course instructor from <https://www.rand.org/pubs/tools/TLA243-2-v4.html> | one law provision | 1902 |
| `cdcfiremort` | CDC National Center for Health Statistics, <https://www.cdc.gov/nchs/state-stats/deaths/firearms.html> | state-year | 612 |
| `cdcmurd` | CDC National Center for Health Statistics, <https://www.cdc.gov/nchs/state-stats/deaths/homicide.html> | state-year | 612 |

**RAND legislation records.** Each row of `gunleg` is one provision of
state law. RAND assigns it to one of 20 law classes (for example
background checks or minimum age), labels its `Effect` as restrictive or
permissive, and records the date it took effect and, if it has been
replaced or repealed, the date it was superseded. The records cover 51
jurisdictions (50 states and D.C.).

**CDC mortality.** `cdcfiremort` gives the number of firearm deaths and
the firearm death rate per 100,000 population for each jurisdiction in
12 years: 2005 and 2014-2024. The years 2006-2013 are not in the data.
Firearm deaths include suicides, homicides and unintentional deaths.
`cdcmurd` has the same layout for homicide by any means; 28 of its
state-years have a suppressed rate, all in states with small
populations. NCHS publishes these state rates as age-adjusted rates. The
data frames do not record this themselves, so I rely on the source pages
for it.

## From provision records to a state-year table

The legislation data are a list of events and the mortality data are a
state-year table, so the first step is to count, for each state and
year, the provisions in force. Three functions in this package do this.

- [`law_dates()`](https://chrisyzd.github.io/finalproject/reference/law_dates.md)
  converts the year, month and day columns into `Date` columns and flags
  records whose effective date RAND marks as approximate.
- [`law_counts()`](https://chrisyzd.github.io/finalproject/reference/law_counts.md)
  counts the restrictive and permissive provisions in force on July 1 of
  each year. A provision counts from its effective date until its
  supersession date.
- [`firearm_panel()`](https://chrisyzd.github.io/finalproject/reference/firearm_panel.md)
  joins the counts to the mortality data and adds census region and
  division.

\
`laws`` ``<-`` `[`law_dates`](https://chrisyzd.github.io/finalproject/reference/law_dates.md)`(``gunleg``)`\
`years`` ``<-`` `[`sort`](https://rdrr.io/r/base/sort.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``cdcfiremort``$``YEAR``)``)`\
`panel`` ``<-`` `[`firearm_panel`](https://chrisyzd.github.io/finalproject/reference/firearm_panel.md)`(`[`law_counts`](https://chrisyzd.github.io/finalproject/reference/law_counts.md)`(``laws``, ``years``)``, ``cdcfiremort``, ``cdcmurd``)`\
`panel``$``year_f`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``panel``$``year``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``panel``, ``3``)`

        State abb year region           division restrictive permissive net
    1 Alabama  AL 2005  South East South Central           8          2   6
    2 Alabama  AL 2014  South East South Central           8          3   5
    3 Alabama  AL 2015  South East South Central           9          3   6
      firearm_rate firearm_deaths homicide_rate year_f
    1         16.0            736           9.6   2005
    2         16.9            815           8.1   2014
    3         19.6            958          10.2   2015

The table has 612 rows: 51 jurisdictions in 12 years.

Two choices in the counting need stating.

**Repeal records are not counted.** 67 records have `Type.of.Change`
equal to “Repeal” or “See note”. Most are labelled permissive and have
no supersession date. A repeal record marks the end of an earlier
provision. If it were counted from its effective date onward it would
add a permanent “permissive provision” to the state, although nothing is
in force. The repealed provision has its own supersession date, so it
stops being counted either way. This departs from the proposal, which
did not distinguish repeals. The sensitivity analysis below repeats the
main model with repeals counted.

**Approximate dates.** 159 records (8%) have an effective date that RAND
describes as uncertain. For 50 of them the year is unknown and entered
as 1900; for most of the rest the month and day are unknown and entered
as January 1. A provision with an unknown year is treated as in force
for the whole study period. The sensitivity analysis repeats the main
model without these records.

## Descriptive statistics

### Legislation counts and death rates by year

\
`by_year`` ``<-`` ``panel`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``year``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`[`across`](https://dplyr.tidyverse.org/reference/across.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``restrictive``, ``permissive``, ``firearm_rate``)``,`\
`                   `[`list`](https://rdrr.io/r/base/list.html)`(``mean ``=`` ``mean``, sd ``=`` ``sd``, min ``=`` ``min``, max ``=`` ``max``)``)``)`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(`\
`  ``by_year``, digits ``=`` ``1``,`\
`  col.names ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Year"``, `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"Mean"``, ``"SD"``, ``"Min"``, ``"Max"``)``, ``3``)``)``,`\
`  caption ``=`` ``"Provisions in force on July 1 and firearm deaths per 100,000, across 51 jurisdictions."`\
`)`` ``|>`\
`  ``kableExtra``::`[`add_header_above`](https://rdrr.io/pkg/kableExtra/man/add_header_above.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``" "`` ``=`` ``1``, ``"Restrictive provisions"`` ``=`` ``4``,`\
`                                 ``"Permissive provisions"`` ``=`` ``4``,`\
`                                 ``"Firearm deaths per 100,000"`` ``=`` ``4``)``)`

[TABLE]

Table 1: Provisions in force on July 1 and firearm deaths per 100,000,
across 51 jurisdictions.

\
`region_means`` ``<-`` ``panel`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``region``, ``year``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`[`across`](https://dplyr.tidyverse.org/reference/across.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``restrictive``, ``permissive``, ``firearm_rate``)``, ``mean``)``,`\
`            .groups ``=`` ``"drop"``)`` ``|>`\
`  `[`pivot_longer`](https://tidyr.tidyverse.org/reference/pivot_longer.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``restrictive``, ``permissive``, ``firearm_rate``)``)`\
`labels`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``restrictive ``=`` ``"Restrictive provisions"``,`\
`            permissive ``=`` ``"Permissive provisions"``,`\
`            firearm_rate ``=`` ``"Firearm deaths per 100,000"``)`\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``region_means``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``year``, ``value``, colour ``=`` ``region``)``)`` ``+`\
`  `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``data ``=`` `[`pivot_longer`](https://tidyr.tidyverse.org/reference/pivot_longer.html)`(``panel``, `[`c`](https://rdrr.io/r/base/c.html)`(``restrictive``, ``permissive``, ``firearm_rate``)``)``,`\
`            `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``group ``=`` ``State``)``, alpha ``=`` ``0.15``, linewidth ``=`` ``0.3``)`` ``+`\
`  `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``0.9``)`` ``+`\
`  `[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(``size ``=`` ``1``)`` ``+`\
`  `[`facet_wrap`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)`(``~`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``name``, `[`names`](https://rdrr.io/r/base/names.html)`(``labels``)``, ``labels``)``, scales ``=`` ``"free_y"``)`` ``+`\
`  `[`scale_x_continuous`](https://ggplot2.tidyverse.org/reference/scale_continuous.html)`(``breaks ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2005``, ``2014``, ``2019``, ``2024``)``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``NULL``, colour ``=`` ``"Region"``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``11``)`` ``+`\
`  `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(``legend.position ``=`` ``"bottom"``)`

![](firearm-laws_files/figure-html/fig-trend-1.png)

Figure 1: Mean number of provisions in force and mean firearm death rate
by census region. Thin lines are individual states. No mortality data
are available for 2006-2013.

The mean number of restrictive provisions rose from 16.0 in 2005 to 20.4
in 2024, and the spread between states widened (SD 8.7 to 12.0).
Permissive provisions are far fewer, with a mean of 4.4 in 2024. The
mean firearm death rate rose from 11.1 per 100,000 in 2005 to a peak of
16.5 in 2021, and was 14.6 in 2024. The rise after 2019 appears in every
region.

### Geography in 2024

\
`state_map`` ``<-`` ``function``(``data``, ``variable``, ``title``, ``palette``)`` ``{`\
`  ``shapes`` ``<-`` `[`map_data`](https://ggplot2.tidyverse.org/reference/map_data.html)`(``"state"``)`\
`  ``data``$``region_lower`` ``<-`` `[`tolower`](https://rdrr.io/r/base/chartr.html)`(``data``$``State``)`\
`  ``shapes`` ``|>`\
`    `[`left_join`](https://dplyr.tidyverse.org/reference/mutate-joins.html)`(``data``, by ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"region"`` ``=`` ``"region_lower"``)``)`` ``|>`\
`    `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``long``, ``lat``, group ``=`` ``group``, fill ``=`` ``.data``[[``variable``]``]``)``)`` ``+`\
`    `[`geom_polygon`](https://ggplot2.tidyverse.org/reference/geom_polygon.html)`(``colour ``=`` ``"white"``, linewidth ``=`` ``0.2``)`` ``+`\
`    `[`coord_quickmap`](https://ggplot2.tidyverse.org/reference/coord_map.html)`(``)`` ``+`\
`    `[`scale_fill_distiller`](https://ggplot2.tidyverse.org/reference/scale_brewer.html)`(``palette ``=`` ``palette``, direction ``=`` ``1``)`` ``+`\
`    `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``title ``=`` ``title``, fill ``=`` ``NULL``)`` ``+`\
`    `[`theme_void`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``11``)`` ``+`\
`    `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(``legend.position ``=`` ``"bottom"``, legend.key.width ``=`` `[`unit`](https://rdrr.io/r/grid/unit.html)`(``1.2``, ``"cm"``)``)`\
`}`\
`maps`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  ``state_map``(``y24``, ``"restrictive"``, ``"Restrictive provisions"``, ``"Blues"``)``,`\
`  ``state_map``(``y24``, ``"firearm_rate"``, ``"Firearm deaths per 100,000"``, ``"Oranges"``)`\
`)`\
`gridExtra``::`[`grid.arrange`](https://rdrr.io/pkg/gridExtra/man/arrangeGrob.html)`(``grobs ``=`` ``maps``, ncol ``=`` ``2``)`

![](firearm-laws_files/figure-html/fig-map-1.png)

Figure 2: Restrictive provisions in force and firearm death rate in
2024. Alaska and Hawaii are not drawn.

\
`y24`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``Region ``=`` ``region``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(``Jurisdictions ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
``             `Restrictive provisions`  ```=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``restrictive``)``,`\
``             `Permissive provisions`  ```=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``permissive``)``,`\
``             `Firearm deaths per 100,000`  ```=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``firearm_rate``)``)`` ``|>`\
`  ``knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``digits ``=`` ``1``, caption ``=`` ``"Means by census region, 2024."``)`

| Region | Jurisdictions | Restrictive provisions | Permissive provisions | Firearm deaths per 100,000 |
|:---|---:|---:|---:|---:|
| North Central | 12 | 16.2 | 4.2 | 13.8 |
| Northeast | 9 | 29.6 | 3.8 | 7.5 |
| South | 17 | 17.2 | 5.0 | 17.9 |
| West | 13 | 22.1 | 4.0 | 16.1 |

Table 2: Means by census region, 2024.

The Northeast has the most restrictive provisions and the lowest death
rates. The South has the highest death rates. Region is therefore
related to both the exposure and the outcome, which is why the main
model adjusts for it.

\
`y24`` ``|>`\
`  `[`arrange`](https://dplyr.tidyverse.org/reference/arrange.html)`(`[`desc`](https://dplyr.tidyverse.org/reference/desc.html)`(``restrictive``)``)`` ``|>`\
`  `[`slice`](https://dplyr.tidyverse.org/reference/slice.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``:``5``, ``(`[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)`` ``-`` ``4``)``:`[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``)``)`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``State``, Region ``=`` ``region``, Restrictive ``=`` ``restrictive``,`\
`         Permissive ``=`` ``permissive``` , `Firearm deaths per 100,000`  ```=`` ``firearm_rate``)`` ``|>`\
`  ``knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``caption ``=`` ``"The five jurisdictions with the most and the fewest restrictive provisions, 2024."``)`

| State | Region | Restrictive | Permissive | Firearm deaths per 100,000 |
|:---|:---|---:|---:|---:|
| California | West | 51 | 4 | 7.0 |
| New Jersey | Northeast | 46 | 4 | 4.0 |
| New York | Northeast | 43 | 2 | 4.4 |
| Connecticut | Northeast | 41 | 4 | 5.8 |
| District of Columbia | South | 41 | 3 | 19.7 |
| Georgia | South | 8 | 7 | 17.6 |
| Kansas | North Central | 8 | 4 | 15.2 |
| South Dakota | North Central | 8 | 5 | 17.3 |
| Kentucky | South | 7 | 5 | 18.5 |
| Montana | West | 7 | 3 | 20.2 |

Table 3: The five jurisdictions with the most and the fewest restrictive
provisions, 2024.

### How much do the counts change within a state?

\
`change`` ``<-`` ``panel`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(``year`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``2014``, ``2024``)``)`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``State``, ``abb``, ``region``, ``year``, ``restrictive``, ``permissive``, ``firearm_rate``)`` ``|>`\
`  `[`pivot_wider`](https://tidyr.tidyverse.org/reference/pivot_wider.html)`(``names_from ``=`` ``year``,`\
`              values_from ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``restrictive``, ``permissive``, ``firearm_rate``)``)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``d_restrictive ``=`` ``restrictive_2024`` ``-`` ``restrictive_2014``,`\
`         d_permissive ``=`` ``permissive_2024`` ``-`` ``permissive_2014``,`\
`         d_rate ``=`` ``firearm_rate_2024`` ``-`` ``firearm_rate_2014``)`\
\
`within_share`` ``<-`` ``function``(``x``, ``group``)`` ``1`` ``-`` `[`var`](https://rdrr.io/r/stats/cor.html)`(`[`ave`](https://rdrr.io/r/stats/ave.html)`(``x``, ``group``)``)`` ``/`` `[`var`](https://rdrr.io/r/stats/cor.html)`(``x``)`\
`shares`` ``<-`` `[`sapply`](https://rdrr.io/r/base/lapply.html)`(``panel``[`[`c`](https://rdrr.io/r/base/c.html)`(``"restrictive"``, ``"permissive"``, ``"firearm_rate"``)``]``,`\
`                 ``within_share``, group ``=`` ``panel``$``State``)`

Between 2014 and 2024 the restrictive count did not change at all in 16
of the 51 jurisdictions and changed by at most one provision in 25. The
largest increases were in Washington, Colorado, Vermont (17, 13, 13
provisions). Across all 612 state-years, 4% of the variance in the
restrictive count is within states; the rest is between states. For the
permissive count the within-state share is 12%, and for the death rate
15%.

A model with state fixed effects uses only the within-state part. It
therefore has little information here, and what it has comes from the
minority of states that legislated actively. This is the reason for
treating it as a robustness check.

## Findings

### Association between states

\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``y24``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``restrictive``, ``firearm_rate``)``)`` ``+`\
`  `[`geom_smooth`](https://ggplot2.tidyverse.org/reference/geom_smooth.html)`(``method ``=`` ``"lm"``, se ``=`` ``TRUE``, colour ``=`` ``"grey40"``, linewidth ``=`` ``0.6``)`` ``+`\
`  `[`geom_text`](https://ggplot2.tidyverse.org/reference/geom_text.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``label ``=`` ``abb``, colour ``=`` ``region``)``, size ``=`` ``3``, fontface ``=`` ``"bold"``,`\
`            key_glyph ``=`` ``"point"``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``x ``=`` ``"Restrictive provisions in force, July 1 2024"``,`\
`       y ``=`` ``"Firearm deaths per 100,000, 2024"``, colour ``=`` ``"Region"``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``11``)`` ``+`\
`  `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(``legend.position ``=`` ``"bottom"``)`

![](firearm-laws_files/figure-html/fig-scatter-1.png)

Figure 3: Firearm death rate against restrictive provisions in force,
2024. The line is a least-squares fit.

In 2024 the correlation between the restrictive count and the firearm
death rate was -0.67 (Spearman -0.65). D.C. is the clear exception: it
has one of the highest counts and one of the highest death rates.

The main model uses all 612 state-years and regresses the death rate on
the restrictive and permissive counts, with indicators for year and for
census region. Observations from the same state are not independent, so
standard errors are clustered by state.

\
`fit_models`` ``<-`` ``function``(``data``, ``outcome`` ``=`` ``"firearm_rate"``)`` ``{`\
`  ``rhs`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"restrictive"``, ``"permissive"``, ``"year_f"``)`\
`  `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    ``"Year only"`` ``=`` `[`lm`](https://rdrr.io/r/stats/lm.html)`(`[`reformulate`](https://rdrr.io/r/stats/delete.response.html)`(``rhs``, ``outcome``)``, ``data``)``,`\
`    ``"Year and region (main)"`` ``=`` `[`lm`](https://rdrr.io/r/stats/lm.html)`(`[`reformulate`](https://rdrr.io/r/stats/delete.response.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``rhs``, ``"region"``)``, ``outcome``)``, ``data``)``,`\
`    ``"Year and state fixed effects"`` ``=`` `[`lm`](https://rdrr.io/r/stats/lm.html)`(`[`reformulate`](https://rdrr.io/r/stats/delete.response.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``rhs``, ``"State"``)``, ``outcome``)``, ``data``)`\
`  ``)`\
`}`\
\
`# Coefficients for the two counts, with standard errors clustered by state.`\
`` # `data` must be the data frame the models were fitted to. ``\
`law_coefs`` ``<-`` ``function``(``models``, ``data``)`` ``{`\
`  `[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``models``, ``function``(``fit``)`` ``{`\
`    ``state`` ``<-`` ``data``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``fit``$``model``)``, ``"State"``]`\
`    `[`coef_table`](https://chrisyzd.github.io/finalproject/reference/coef_table.md)`(``fit``, pattern ``=`` ``"^(restrictive|permissive)$"``,`\
`               vcov. ``=`` `[`vcovCL`](https://sandwich.R-Forge.R-project.org/reference/vcovCL.html)`(``fit``, cluster ``=`` ``state``)``,`\
`               df ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``state``)``)`` ``-`` ``1``)`\
`  ``}``)``, .id ``=`` ``"Model"``)`\
`}`\
\
`show_coefs`` ``<-`` ``function``(``tab``, ``caption``)`` ``{`\
`  ``tab`` ``|>`\
`    `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``term ``=`` ``tools``::`[`toTitleCase`](https://rdrr.io/r/tools/toTitleCase.html)`(``term``)``,`\
``            `95% CI`  ```=`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%.2f to %.2f"``, ``lower``, ``upper``)``,`\
`           p ``=`` `[`format.pval`](https://rdrr.io/r/base/format.pval.html)`(``p``, digits ``=`` ``2``, eps ``=`` ``0.001``)``)`` ``|>`\
`    `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``Model``, Provision ``=`` ``term``, Estimate ``=`` ``estimate``, ``` `95% CI` ```, ``p``)`` ``|>`\
`    ``knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``digits ``=`` ``2``, caption ``=`` ``caption``)`\
`}`\
\
`main`` ``<-`` ``fit_models``(``panel``)`\
`main_tab`` ``<-`` ``law_coefs``(``main``, ``panel``)`\
`show_coefs``(``main_tab``, ``"Difference in firearm deaths per 100,000 associated with one more provision in force. Standard errors clustered by state."``)`

| Model                        | Provision   | Estimate | 95% CI         | p       |
|:-----------------------------|:------------|---------:|:---------------|:--------|
| Year only                    | Restrictive |    -0.32 | -0.44 to -0.20 | \<0.001 |
| Year only                    | Permissive  |    -0.01 | -0.84 to 0.82  | 0.9732  |
| Year and region (main)       | Restrictive |    -0.27 | -0.37 to -0.17 | \<0.001 |
| Year and region (main)       | Permissive  |    -0.45 | -1.20 to 0.29  | 0.2259  |
| Year and state fixed effects | Restrictive |    -0.16 | -0.27 to -0.05 | 0.0059  |
| Year and state fixed effects | Permissive  |     0.27 | -0.33 to 0.86  | 0.3766  |

Difference in firearm deaths per 100,000 associated with one more
provision in force. Standard errors clustered by state. {.table
.caption-top}

In the main model, one more restrictive provision is associated with
0.27 fewer firearm deaths per 100,000 (95% CI 0.17 to 0.37), comparing
states in the same region and year. The interquartile range of the
restrictive count in 2024 is 14.5 provisions, so a state at the upper
quartile has about 3.9 fewer deaths per 100,000 than a state at the
lower quartile in the same region. That is a large difference against a
2024 mean of 14.6. Adjusting for region reduces the coefficient only a
little, so the association is not just the contrast between the
Northeast and the South.

The coefficient for permissive provisions is -0.45 with a confidence
interval from -1.20 to 0.29. The data do not determine its sign. States
differ much less in this count than in the restrictive count.

### Robustness check: state and year fixed effects

The third row of the table adds an indicator for every state. This
removes every difference between states that is constant over the
period, such as rurality or long-standing gun ownership, and asks
whether the death rate moved, relative to other states in the same year,
when a state’s own count changed.

The coefficient for restrictive provisions keeps its sign and is
smaller: -0.16 (95% CI -0.27 to -0.05). It depends on the one early
year, however.

\
`panel_recent`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``panel``, ``year`` ``>=`` ``2014``)`\
`recent`` ``<-`` ``law_coefs``(``fit_models``(``panel_recent``)``[``3``]``, ``panel_recent``)`\
`recent``$``Model`` ``<-`` ``"Year and state fixed effects, 2014-2024 only"`\
`show_coefs``(``recent``, ``"Fixed-effects model without 2005."``)`

| Model | Provision | Estimate | 95% CI | p |
|:---|:---|---:|:---|:---|
| Year and state fixed effects, 2014-2024 only | Restrictive | -0.09 | -0.22 to 0.05 | 0.21 |
| Year and state fixed effects, 2014-2024 only | Permissive | 0.38 | -0.29 to 1.06 | 0.26 |

Fixed-effects model without 2005. {.table .caption-top}

\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``change``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``d_restrictive``, ``d_rate``)``)`` ``+`\
`  `[`geom_hline`](https://ggplot2.tidyverse.org/reference/geom_abline.html)`(``yintercept ``=`` ``0``, colour ``=`` ``"grey70"``)`` ``+`\
`  `[`geom_smooth`](https://ggplot2.tidyverse.org/reference/geom_smooth.html)`(``method ``=`` ``"lm"``, se ``=`` ``TRUE``, colour ``=`` ``"grey40"``, linewidth ``=`` ``0.6``)`` ``+`\
`  `[`geom_text`](https://ggplot2.tidyverse.org/reference/geom_text.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``label ``=`` ``abb``, colour ``=`` ``region``)``, size ``=`` ``3``, fontface ``=`` ``"bold"``,`\
`            position ``=`` `[`position_jitter`](https://ggplot2.tidyverse.org/reference/position_jitter.html)`(``width ``=`` ``0.25``, height ``=`` ``0``, seed ``=`` ``1``)``,`\
`            key_glyph ``=`` ``"point"``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``x ``=`` ``"Change in restrictive provisions, 2014 to 2024"``,`\
`       y ``=`` ``"Change in firearm deaths per 100,000"``, colour ``=`` ``"Region"``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``11``)`` ``+`\
`  `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(``legend.position ``=`` ``"bottom"``)`

![](firearm-laws_files/figure-html/fig-change-1.png)

Figure 4: Change in firearm death rate against change in restrictive
provisions, 2014 to 2024.

Without 2005 the estimate is -0.09 (95% CI -0.22 to 0.05), and the
interval includes zero. The plot of 2014-2024 changes shows the same
thing. Death rates rose in almost every state (median change 3.2 per
100,000). They rose somewhat less in the states that added many
provisions (correlation -0.30), and that pattern rests on the 16 states
that added five or more.

The fixed-effects result is consistent in direction with the
between-state association and too imprecise to add much to it. It does
not show that the between-state association is produced by the laws.

### Law classes

A total count treats every provision as equal. As a first look at
whether some classes matter more, the main model was refitted with the
restrictive count from a single law class in place of the total. This
was done for each class in which at least five jurisdictions had a
restrictive provision in force in 2024.

\
`by_class`` ``<-`` `[`law_counts`](https://chrisyzd.github.io/finalproject/reference/law_counts.md)`(``laws``, ``years``, by_class ``=`` ``TRUE``)`` ``|>`\
`  `[`inner_join`](https://dplyr.tidyverse.org/reference/mutate-joins.html)`(`[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``panel``, ``State``, ``year``, ``year_f``, ``region``, ``firearm_rate``)``,`\
`             by ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"State"``, ``"year"``)``)`\
\
`class_fit`` ``<-`` ``function``(``data``)`` ``{`\
`  ``fit`` ``<-`` `[`lm`](https://rdrr.io/r/stats/lm.html)`(``firearm_rate`` ``~`` ``restrictive`` ``+`` ``year_f`` ``+`` ``region``, ``data``)`\
`  `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`coef_table`](https://chrisyzd.github.io/finalproject/reference/coef_table.md)`(``fit``, pattern ``=`` ``"^restrictive$"``,`\
`                   vcov. ``=`` `[`vcovCL`](https://sandwich.R-Forge.R-project.org/reference/vcovCL.html)`(``fit``, cluster ``=`` ``data``$``State``)``,`\
`                   df ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``data``$``State``)``)`` ``-`` ``1``)``,`\
`        mean_2024 ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``data``$``restrictive``[``data``$``year`` ``==`` ``2024``]``)``)`\
`}`\
`class_tab`` ``<-`` ``by_class`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``Law.Class``)`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``restrictive``[``year`` ``==`` ``2024``]`` ``>`` ``0``)`` ``>=`` ``5``)`` ``|>`\
`  `[`group_modify`](https://dplyr.tidyverse.org/reference/group_map.html)`(``~`` ``class_fit``(``.x``)``)`` ``|>`\
`  `[`ungroup`](https://dplyr.tidyverse.org/reference/group_by.html)`(``)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``label ``=`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%s (%.1f)"``, ``Law.Class``, ``mean_2024``)``)`\
\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``class_tab``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``estimate``, `[`reorder`](https://rdrr.io/r/stats/reorder.factor.html)`(``label``, ``-``estimate``)``)``)`` ``+`\
`  `[`geom_vline`](https://ggplot2.tidyverse.org/reference/geom_abline.html)`(``xintercept ``=`` ``0``, colour ``=`` ``"grey60"``)`` ``+`\
`  `[`geom_pointrange`](https://ggplot2.tidyverse.org/reference/geom_linerange.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``xmin ``=`` ``lower``, xmax ``=`` ``upper``)``, size ``=`` ``0.3``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``x ``=`` ``"Deaths per 100,000 per additional provision"``, y ``=`` ``NULL``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``base_size ``=`` ``11``)`

![](firearm-laws_files/figure-html/fig-class-1.png)

Figure 5: Difference in firearm deaths per 100,000 associated with one
more restrictive provision in a law class, from separate models adjusted
for year and region. Bars are 95% confidence intervals with standard
errors clustered by state. The number after each label is the mean count
per state in 2024.

16 of the 20 classes met that condition. In 14 of them the interval lies
below zero; the exceptions are firearms in college/university and open
carry. The estimates per provision are larger for classes with few
provisions per state, which is expected: one provision is a bigger step
in a class where most states have none. These models should not be read
as a ranking of laws. The class counts are strongly correlated with each
other, because states that legislate in one class tend to legislate in
others, so each model largely picks up the same contrast between
high-legislation and low-legislation states. The intervals are also not
adjusted for multiple comparisons.

### Sensitivity analyses

\
`variants`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  ``"Main analysis"`` ``=`` ``panel``,`\
`  ``"Records with approximate dates removed"`` ``=`\
`    `[`firearm_panel`](https://chrisyzd.github.io/finalproject/reference/firearm_panel.md)`(`[`law_counts`](https://chrisyzd.github.io/finalproject/reference/law_counts.md)`(``laws``, ``years``, drop_approx ``=`` ``TRUE``)``, ``cdcfiremort``)``,`\
`  ``"Repeal records counted"`` ``=`\
`    `[`firearm_panel`](https://chrisyzd.github.io/finalproject/reference/firearm_panel.md)`(`[`law_counts`](https://chrisyzd.github.io/finalproject/reference/law_counts.md)`(``laws``, ``years``, drop_repeals ``=`` ``FALSE``)``, ``cdcfiremort``)``,`\
`  ``"D.C. removed"`` ``=`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``panel``, ``State`` ``!=`` ``"District of Columbia"``)`\
`)`\
`sens`` ``<-`` `[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``variants``, ``function``(``data``)`` ``{`\
`  ``data``$``year_f`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``data``$``year``)`\
`  ``law_coefs``(``fit_models``(``data``)``[``2``]``, ``data``)`\
`}``)``, .id ``=`` ``"Analysis"``)`\
`sens`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``Model ``=`` ``Analysis``)`` ``|>`\
`  ``show_coefs``(``"Main model (year and region) under different counting choices."``)`

| Model | Provision | Estimate | 95% CI | p |
|:---|:---|---:|:---|:---|
| Main analysis | Restrictive | -0.27 | -0.37 to -0.17 | \<0.001 |
| Main analysis | Permissive | -0.45 | -1.20 to 0.29 | 0.23 |
| Records with approximate dates removed | Restrictive | -0.28 | -0.38 to -0.17 | \<0.001 |
| Records with approximate dates removed | Permissive | -0.34 | -1.05 to 0.37 | 0.34 |
| Repeal records counted | Restrictive | -0.25 | -0.36 to -0.14 | \<0.001 |
| Repeal records counted | Permissive | 0.13 | -0.42 to 0.68 | 0.65 |
| D.C. removed | Restrictive | -0.31 | -0.40 to -0.21 | \<0.001 |
| D.C. removed | Permissive | -0.27 | -0.96 to 0.42 | 0.44 |

Main model (year and region) under different counting choices. {.table
.caption-top}

The coefficient for restrictive provisions is stable across these
choices. The coefficient for permissive provisions changes sign
depending on whether repeals are counted, and its interval includes zero
every time, so nothing is concluded about permissive provisions.

### Secondary outcome: homicide

\
`homicide`` ``<-`` ``law_coefs``(``fit_models``(``panel``, outcome ``=`` ``"homicide_rate"``)``[``2``:``3``]``, ``panel``)`\
`show_coefs``(``homicide``, ``"Difference in homicides per 100,000 associated with one more provision in force."``)`

| Model                        | Provision   | Estimate | 95% CI        | p    |
|:-----------------------------|:------------|---------:|:--------------|:-----|
| Year and region (main)       | Restrictive |     0.04 | -0.08 to 0.16 | 0.55 |
| Year and region (main)       | Permissive  |    -0.40 | -1.15 to 0.35 | 0.29 |
| Year and state fixed effects | Restrictive |    -0.05 | -0.15 to 0.04 | 0.27 |
| Year and state fixed effects | Permissive  |     0.29 | -0.18 to 0.76 | 0.23 |

Difference in homicides per 100,000 associated with one more provision
in force. {.table .caption-top}

The homicide rate is available for 584 state-years; 28 are suppressed.
Unlike the firearm death rate, it shows no association with the
restrictive count: 0.04 per provision (95% CI -0.08 to 0.16). The two
outcomes are correlated (0.71), but they measure different things.
Firearm deaths include suicides, which are the majority of firearm
deaths nationally, and homicide here includes deaths by any means. One
reading is that the between-state association for firearm deaths owes
more to firearm suicide than to homicide. These data cannot test that,
because `cdcfiremort` does not separate deaths by intent.

## Limitations

- **Ecological and observational.** States with many restrictive
  provisions differ from other states in urbanisation, income, politics
  and household gun ownership. None of these is in the data. Adjusting
  for region removes only the broadest geographic differences. The
  between-state association should not be read as the effect of
  legislation.
- **Little within-state change.** Only 4% of the variance in the
  restrictive count is within states, and mortality is missing for
  2006-2013. The fixed-effects check is therefore weak, and its result
  changes when the single early year is removed.
- **Reverse causation.** States may legislate in response to rising
  mortality or to a mass shooting. This would bias a within-state
  estimate toward zero or beyond.
- **A count is a crude exposure.** It weights a minimum-age provision
  the same as a universal background check, and it depends on how RAND
  divides statutes into provisions. It does not capture enforcement.
- **Date uncertainty.** 8% of records have approximate effective dates.
  Removing them did not change the main result.
- **Outcome.** The firearm death rate combines suicide, homicide and
  unintentional deaths, which probably respond to different laws.
- **Spillover.** Firearms move across state lines, so a state’s death
  rate may depend on its neighbours’ laws. The analysis treats states as
  separate.

## Conclusion

Across the 50 states and D.C. in 2005 and 2014-2024, states with more
restrictive firearm provisions in force had lower firearm death rates.
The difference is about 0.27 deaths per 100,000 per provision among
states in the same census region, and it is not sensitive to how repeals
and approximate dates are handled. The data cannot say whether the laws
are the reason. The provisions a state has in force changed too little
over these years for a within-state comparison to be informative, and
the fixed-effects estimate, while in the same direction, is not
distinguishable from zero once 2005 is left out.

A stronger analysis would need mortality for every year since the 1990s,
deaths separated by intent, and state-level covariates such as household
gun ownership.

## AI use disclosure

- **Model:** Claude Fable 5.2, used through Claude Code.
- **Where AI was used:** The AI wrote the data preparation functions
  ([`law_dates()`](https://chrisyzd.github.io/finalproject/reference/law_dates.md),
  [`law_counts()`](https://chrisyzd.github.io/finalproject/reference/law_counts.md),
  [`firearm_panel()`](https://chrisyzd.github.io/finalproject/reference/firearm_panel.md),
  [`coef_table()`](https://chrisyzd.github.io/finalproject/reference/coef_table.md)),
  their tests, the analysis code in this vignette and the first draft of
  the text. It also proposed excluding repeal records from the counts
  and making the between-state description the primary analysis.
- **What I did:** I chose the question, data and scope in the proposal,
  and approved the change of primary analysis.

- **Final site polish:** ChatGPT helped summarize the existing findings for the abstract and make the code easier to navigate. It did not change the analyses or results during this pass.

## References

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

Siegel, Michael, Molly Pahn, Ziming Xuan, Eric Fleegler, and David
Hemenway. 2019. “The Impact of State Firearm Laws on Homicide and
Suicide Deaths in the USA, 1991–2016: A Panel Study.” *Journal of
General Internal Medicine* 34 (10): 2021–28.
<https://doi.org/10.1007/s11606-019-04922-x>.
