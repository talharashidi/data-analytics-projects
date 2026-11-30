# Refactor review notes

## Improvements made

- Consolidated the reproducible figure generation into `src/analyze.py`.
- Standardized output paths with `pathlib`.
- Reworked the figures for consistent labels, matched month windows, and easier reading.
- Added a matched March–December age/sex trend chart and age-group percent-change chart.
- Rebuilt LOS comparison using matched March–December values and all six discharge destinations.
- Rebuilt urban/rural monthly comparisons using matched March–December months.
- Simplified income quintile chart to a period-share comparison instead of a crowded 10-series monthly stacked plot.
- Added quantified findings and interpretive caveats.
- Excluded source CSVs from the public package pending redistribution permission.

## Issues identified in the original project

- The original monthly mortality plotting code labeled the January–December 2019 source series as March 2020–February 2021, misaligning the months. The mortality figure is withheld until corrected and validated.
- Original LOS/income source tables contain unusual ordering of January/February 2021 before March–December 2020 in the pandemic blocks.
- The earlier refactor's LOS chart used all twelve calendar-month positions, including January/February 2021 in the pandemic period. This portfolio version restricts the comparison to March–December 2019 versus March–December 2020 to match the original project plan.
- Some period-summary values have unclear units/aggregation and are labeled accordingly.
- Source CSVs have structure-sensitive extraction and are guarded by expected-shape tests, but semantic date checks should be added.

## Verify before release

- Verify the original source citation and redistribution/access terms.
- Confirm the exact definitions and units for admission-source and discharge-destination summaries.
- Validate the monthly mortality table structure and correct month alignment.
- Add semantic validation that every source month is mapped correctly.
- Reconcile all outputs against the source documentation.
