# Excel workbook transformations

This document describes the downstream Excel operations in `deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx`, mirroring the NOAA workbook. It distinguishes Excel calculations from the upstream R preparation script.

> Update sheet names and formulas here to match the final workbook.

## 1. Introduction

Describes the province/territory comparison of CDD natural-hazard events (1900–2020), the jurisdiction rule, and the worksheets.

## 2. `1. Summary`

- Arranges event types as rows.
- Lays out jurisdictions in paired cost and `Frequency` columns.
- Uses `SUM()` across event-type rows for total cost and total frequency per jurisdiction.
- Includes charts comparing cost and frequency by event type and jurisdiction.

## 3. `2. Cost-Rank`

Jurisdiction, event-type cost values, and `Total Loss`.

- **Total loss:** `SUM()` across event-type cost columns.
- **Event-type contribution:** each event type's cost / that jurisdiction's total loss.
- **Rankings:** `RANK.EQ()` on event-type costs, total loss, and contribution shares.

Contribution is within-jurisdiction composition, not a share of national losses.

## 4. `3. Freq-Rank`

- **Total frequency:** `SUM()` across event-type counts.
- **Event-type contribution:** each count / that jurisdiction's total frequency.
- **Rankings:** `RANK.EQ()` on counts, total frequency, and shares.

## 5. `4. Multi-Province`

- Event types as rows, multi-province jurisdictions (e.g. `AB;SK`, `ON;QC`) as columns.
- Total column in CAD millions (`SUM()/1e6`).
- Kept separate from single-province rankings so no event is double-counted.

## 6. `Overall Rank`

- Consolidates single-province cost and frequency values and rankings.

## 7. `Notes`

- Cost coverage (348 of 1,006 records report a cost).
- Jurisdiction derivation and exclusions.
- Cost basis (nominal vs. normalized) and source caveats.

## R versus Excel responsibilities

| Task | R script | Excel workbook |
|---|---:|---:|
| Read CDD results page | Yes | No |
| Derive province codes from Place | Yes | No |
| Validate extract | Yes | No |
| Aggregate cost and frequency by jurisdiction and event type | Yes | No |
| Export prepared CSVs | Yes | No |
| Calculate totals and contribution shares | No | Yes |
| Calculate rankings | No | Yes |
| Build charts and dashboard | No | Yes |
| Write notes and conclusions | No | Yes |
