# Methodology

## Analysis modules and periods

| Module | Comparison period | Method |
|---|---|---|
| Age/sex admission counts | March–December 2019 vs March–December 2020 | Sum monthly admission counts across included age groups; compare same calendar months. |
| Age-group changes | March–December 2019 vs March–December 2020 | Percentage change in summed counts for each age group and sex. |
| Length of stay | March–December 2019 vs March–December 2020 | Average of monthly average-LOS values within each matched 10-month window, by discharge destination. |
| Income quintile distribution | January–December 2019 vs March 2020–February 2021 | Period totals by quintile divided by total admissions represented across quintiles in that period. The pandemic-period values are stored Jan/Feb 2021 followed by Mar–Dec 2020; calendar-month alignment is used for the chart. |
| Urban/rural counts | March–December 2019 vs March–December 2020 | Monthly source counts, matched by month. |
| Admission source and discharge destination | Source-provided period summaries | Plot reported values; metric units/aggregation require verification. |


## Source table handling

The CSVs have inconsistent structures, including month labels embedded in data rows and pandemic-month columns ordered January/February 2021 before March–December 2020 in some files. The script uses positional extraction only where the source files' current structure is known and tests assert the expected shapes. A future version should parse source labels into explicit dates and validate that each selected column maps to its intended month before analysis.

## Limitations

- Counts are not rates and have no population denominator.
- Data are aggregated; no individual-level analysis is possible.
- Period differences are descriptive and do not imply causality.
- Monthly matching reduces one source of seasonal mismatch but does not adjust for other changes.
- Source-summary units are not fully verified.
- Mortality trends are omitted pending correction of original month-label alignment.
