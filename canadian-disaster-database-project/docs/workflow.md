# Project workflow

The Excel workbook is the final deliverable. R is the upstream preparation stage.

```text
CDD results page (live, or data/raw/ snapshot)
        |
        v
R/01_prepare_cdd_province_data.R
        |
        v
Prepared province-by-peril CSVs
        |
        v
Excel analysis  <--  Statistics Canada GDP and population
        |
        v
 deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx
```

## Responsibilities

**R**
- Reads the CDD results table (live page, falling back to the saved snapshot).
- Extracts event ID, peril, place, date, impacts, and estimated cost.
- Derives province codes from explicit province names in Place; excludes places naming no province.
- Applies manual overrides from `data/raw/cdd_province_overrides.csv` (NCR tornado).
- Excludes biological events, leaving 16 natural hazards.
- Aggregates single/multi-province cost, attributed cost, and province-level frequency.
- Exports prepared CSV tables, an event-level file, and an exclusions file.
- Does not calculate rankings, risk scores, or create the workbook.

**Excel**
- Organizes province and multi-province cost and frequency by peril.
- Calculates totals, cost per event, and within-province peril shares.
- Calculates rankings.
- Adds StatCan exposure data and computes EAL, AF, SHK, and weighted risk scores.
- Presents comparisons, charts, notes, and conclusions.
- Is the final user-facing deliverable.

## Refreshing the workbook

1. Rerun the R script.
2. Review `CDD_Excluded_Records.csv` and `CDD_Event_Level.csv`. Add corrections to `data/raw/cdd_province_overrides.csv` (`event_id`, `province_codes`, `note`) and rerun.
3. Update data ranges:
   - `1. Provinces` ← `CDD_Province_Cost_Summary.csv` (single province) + `CDD_Province_Frequency_Summary.csv`
   - `2. Multi-Province` ← `CDD_Province_Cost_Summary.csv` (multi-province)
   - `3.Cost-Rank` ← `CDD_Province_Cost_Attributed_Summary.csv`
   - `4. Freq-Rank` ← `CDD_Province_Frequency_Summary.csv`
4. Update StatCan GDP and population in `Risk Profile` if refreshing exposure.
5. Check formulas, chart ranges, regional groupings, and the 126-year annualization window.
6. Save the reviewed workbook back to `deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx` and update the query date in `Notes`.
