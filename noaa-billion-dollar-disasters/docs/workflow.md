# Project workflow

The Excel workbook is the final deliverable. R is the upstream preparation stage.

```text
NOAA/NCEI source CSVs
        |
        v
R/01_prepare_noaa_state_data.R
        |
        v
Prepared state-by-peril CSVs
        |
        v
Excel analysis and presentation
        |
        v
 deliverables/NOAA_Billion_Dollar_Disaster_Analysis.xlsx
```

## Responsibilities

**R**
- Retrieves the state cost and annual frequency CSVs.
- Validates the expected seven peril fields.
- Aggregates cumulative cost and annual frequency by state and peril.
- Exports prepared CSV tables.
- Does not calculate rankings or create the final workbook.

**Excel**
- Organizes the state-by-peril analysis.
- Calculates totals and within-state peril shares.
- Calculates rankings.
- Presents comparisons, charts, notes, and conclusions.
- Is the final user-facing deliverable.

## Refreshing the workbook

After rerunning the R script, review the generated CSVs in `data/processed/` before updating the relevant data ranges in the Excel workbook. Check that the workbook's formulas, chart ranges, and jurisdiction coverage remain valid after any refresh. Save the reviewed workbook back to `deliverables/NOAA_Billion_Dollar_Disaster_Analysis.xlsx`.
