# Analytical findings and interpretation

This document summarizes calculations from the CSV extracts provided with the working project. It is intended as a transparent, descriptive review—not a causal analysis.


## 1. Inpatient admission counts: matched March–December periods

The age/sex files contain monthly counts for January–December 2019 and March 2020–February 2021. For a year-over-year comparison, March–December 2019 was compared with March–December 2020.

| Group | March–December 2019 | March–December 2020 | Change |
|---|---:|---:|---:|
| Female (all included age groups) | 1,193,125 | 1,060,949 | −11.1% |
| Male (all included age groups) | 954,188 | 856,650 | −10.2% |
| Combined | 2,147,313 | 1,917,599 | −10.7% |

The combined monthly admission counts were below the 2019 comparison months throughout March–December 2020. The largest decline was in April (−29.0%); the gap narrowed through summer and widened somewhat again in the fall and December. This is a pattern in the supplied counts, not evidence that the pandemic alone caused the changes.

### Age group patterns

Across the matched March–December periods, every included age group had lower counts in 2020. The largest decrease was among people aged 5–19 years for both sexes:

| Age group | Female change | Male change |
|---|---:|---:|
| 0–4 | −9.7% | −10.3% |
| 5–19 | −17.6% | −22.8% |
| 20–64 | −9.3% | −8.4% |
| 65–84 | −12.8% | −10.3% |
| 85+ | −14.4% | −11.3% |

**Interpretation:** The relative reduction was more pronounced for the 5–19 age group than for most other age groups in these aggregated counts. These are admission counts, not rates of hospitalization; age-specific population denominators are not included.


## 2. Length of stay: matched March–December

For each discharge destination, the monthly average LOS values for March–December 2019 were compared with March–December 2020. Values were averaged over the ten included months.

| Discharge destination | 2019 average (days) | 2020 average (days) | Relative change |
|---|---:|---:|---:|
| Home with/without support or referral | 5.27 | 5.31 | +0.7% |
| Inpatient/ambulatory care | 19.89 | 20.33 | +2.2% |
| Residential care/group/supportive living | 23.37 | 26.40 | +13.0% |
| Left against medical advice | 4.82 | 4.50 | −6.6% |
| Died in facility | 17.94 | 16.43 | −8.4% |
| Other | 12.28 | 11.91 | −3.0% |

**Interpretation:** The largest increase in average LOS among the listed categories was for the residential-care/group/supportive-living destination. This should be treated as a descriptive signal to investigate further. The supplied aggregates do not establish why LOS changed, whether case mix differed, or whether categories are mutually exclusive and comparable.


## 3. Income quintile composition: month-aligned 12-month periods

The income-geography source compares January–December 2019 with March 2020–February 2021. The pandemic-period source values are stored with January and February 2021 first, followed by March–December 2020; they were aligned by calendar month for this figure. Quintile shares were calculated as each quintile's summed admission count divided by the total across quintiles in the corresponding period.

| Income quintile | Share 2019 | Share pandemic period | Difference (percentage points) |
|---|---:|---:|---:|
| Q1 (lowest) | 24.70% | 24.99% | +0.29 pp |
| Q2 | 20.82% | 20.86% | +0.05 pp |
| Q3 | 19.64% | 19.50% | −0.14 pp |
| Q4 | 18.35% | 18.24% | −0.11 pp |
| Q5 (highest) | 16.50% | 16.40% | −0.10 pp |

**Interpretation:** The distribution of admissions across quintiles was very similar in these two periods. This does **not** demonstrate equitable access, unchanged unmet need, or unchanged utilization rates. The denominator is the admissions represented in the supplied quintile table, not the population in each quintile.


## 4. Urban and rural counts: matched March–December periods

| Category | 2019 count | 2020 count | Change |
|---|---:|---:|---:|
| Urban | 1,689,159 | 1,516,930 | −10.2% |
| Rural | 431,291 | 382,714 | −11.3% |

**Interpretation:** Both urban and rural counts declined. The percentage decrease was slightly larger in the rural category (difference of about 1.1 percentage points). These counts cannot establish whether rural residents experienced a greater change in admission rates or access, because population denominators and other contextual factors are not included.


## 5. Admission source and discharge destination summary tables

The source summary values show the following arithmetic percentage changes between their columns:

### Admission source

| Category | Change in reported summary value |
|---|---:|
| Clinic | −7.4% |
| Direct | −16.2% |
| Emergency | −10.7% |
| Newborn | −4.2% |
| Day procedure | −11.3% |

### Discharge destination

| Category | Change in reported summary value |
|---|---:|
| Home with/without support/referral | −11.1% |
| Inpatient/ambulatory care | −2.7% |
| Residential care/group/supportive living | −16.5% |
| Left against medical advice | +23.0% |
| Died in facility | −2.5% |
| Other | −16.0% |

The summary CSV columns are labeled only as period summaries; their precise units and calculation (total, monthly average, or other summary) are not confirmed from the source documentation available with this project. These values are therefore presented as **reported summary values**, and the percentage-change arithmetic should not be promoted as a substantive finding until the metric definitions are confirmed.


## 6. Mortality figure: held back for data validation

The original mortality plot is not included in the refactored figure set. The original code takes the January–December 2019 values and labels them March 2020–February 2021, so the pre-pandemic series' x-axis labels do not match its actual source months. This is a month-labeling error that could invalidate interpretation. The source table also contains additional month columns beyond the initial twelve-month block, requiring a careful review of its layout before rebuilding the figure.


## Portfolio-ready narrative (safe version)

> In a descriptive analysis of aggregated Canadian hospital data, inpatient admission counts across the included age and sex categories were 10.7% lower in March–December 2020 than in the same months of 2019. The decline was largest in April and was more pronounced among ages 5–19 than other included age groups. Average length of stay increased most in the residential-care/group/supportive-living discharge category, while the admission distribution across income quintiles remained broadly similar between the month-aligned periods. Urban and rural admission counts both declined. These patterns describe the supplied data and do not establish causal pandemic effects or population-level changes in access to care.

## Source and verification caveats

- The original project cites CIHI (2023), but the exact publication/table reference was not available for verification during this review.
- Period-summary units for admission source and discharge destination require source confirmation.
- No population denominators, risk adjustment, uncertainty intervals, or causal models are included.
- The source extracts are aggregated. They do not support patient-level inference.
