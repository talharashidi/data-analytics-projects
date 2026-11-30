# Project workflow

The Excel workbook is the final deliverable. R is the upstream preparation stage.

```text
CDD results page (live, or data/raw/ snapshot)
        |
        v
R/01_prepare_cdd_province_data.R
        |
        v
Prepared jurisdiction-by-event-type CSVs
        |
        v
Excel analysis and presentation
        |
        v
 deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx
```

## Responsibilities

**R**
- Reads the CDD results table (live page, falling back to the saved snapshot).
- Extracts event ID, type, place, date, impacts, and estimated cost.
- Derives province codes from Place; excludes broad/regional places.
- Applies optional manual overrides from `data/raw/cdd_province_overrides.csv`.
- Aggregates cost and frequency by jurisdiction and event type.
- Exports prepared CSV tables, an event-level file, and an exclusions file.
- Does not calculate rankings or create the final workbook.

**Excel**
- Organizes the jurisdiction-by-event-type analysis.
- Calculates totals and within-jurisdiction event-type shares.
- Calculates rankings.
- Presents comparisons, charts, notes, and conclusions.
- Is the final user-facing deliverable.

## Refreshing the workbook

1. Rerun the R script.
2. Review `CDD_Excluded_Records.csv` and `CDD_Event_Level.csv`. Add any corrections to `data/raw/cdd_province_overrides.csv` (columns `event_id`, `province_codes`) and rerun.
3. Update the workbook's data ranges from `data/processed/`.
4. Check that formulas, chart ranges, and jurisdiction coverage remain valid.
5. Save the reviewed workbook back to `deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx`.
