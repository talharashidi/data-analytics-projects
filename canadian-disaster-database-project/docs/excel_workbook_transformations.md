# Excel workbook transformations

This document describes the downstream Excel operations in `deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx`. It distinguishes the workbook's Excel calculations from the upstream R preparation script.

## 1. `Intro`

States the purpose (provincial/territorial peril risk profiles for Atlis strategic planning and growth evaluation), the 16 natural hazards in scope, and the worksheet guide.

## 2. `1. Provinces`

- Rows: 16 perils. Columns: paired `<PROV>_frequency` and `<PROV>_cost` for 13 provinces/territories.
- `Totals`: `SUM()` of the 13 cost columns per peril.
- Total Province Frequency and Total Province Cost rows summarize each province.
- A peril table gives Total Peril Frequency, Total Peril Cost, and Cost/Event (cost / frequency), in dollars and $ millions.
- Charts: Peril Total ($M), Frequency Total, Cost/Event ($M).
- Cost here is single-province events only. Multi-province costs are on `2. Multi-Province`.

Input: `CDD_Province_Cost_Summary.csv` (single-province rows) and `CDD_Province_Frequency_Summary.csv`.

## 3. `2. Multi-Province`

- Rows: perils with multi-province cost. Columns: `Province_Codes` combinations (e.g. `AB;SK`, `NB;ON;QC`).
- `Total`: `SUM()` across combinations / 1,000,000 ($M).
- Regional sub-tables with their own totals and charts:
  - **Western Canada:** AB;BC, AB;SK, BC;NT;YT
  - **National:** AB;MB;ON;SK, BC;ON
  - **Eastern Canada:** NB;NL;NS;PE;QC, NB;NS, NB;NS;PE;QC, NB;ON;QC, NB;QC, NL;NS;PE
- The National Capital Region tornado ($334M, `ON;QC`) is added manually.

Input: `CDD_Province_Cost_Summary.csv` (multi-province rows).

## 4. `3.Cost-Rank`

Province, 13 peril costs (Tsunami, Heat Event, and Geomagnetic Storm excluded: no cost data), and `Total Loss`.

- **Total loss:** `SUM()` across peril costs. Includes the full cost of each multi-province event the province is named in.
- **Peril contribution (`*pct`):** peril cost / that province's total loss.
- **Ranks (`*rank`, `totrank`):** `RANK.EQ(value, column, 0)` across the 13 provinces.
- **Share ranks (`*pctrank`):** `RANK.EQ` on contribution percentages.
- **Criteria range:** supports filtering provinces by cost or share criteria (e.g. drought share > 90%) to form regional clusters.

Input: `CDD_Province_Cost_Attributed_Summary.csv`. The R table includes the NCR tornado in ON and QC; the workbook sheet does not.

## 5. `4. Freq-Rank`

Province, 16 peril counts, and `total`.

- **Total:** `SUM()` across the 16 perils.
- **Peril contribution:** peril count / province total.
- **Ranks and share ranks:** `RANK.EQ` as in `3.Cost-Rank`.
- **Criteria range:** as in `3.Cost-Rank`.

Input: `CDD_Province_Frequency_Summary.csv`.

## 6. `Risk Profile` (working sheet)

Risk = Hazard × Exposure × Vulnerability.

- **Exposure inputs:** Statistics Canada population (Q4 2025) and GDP ($M CAD, converted to $ by `×1,000,000`) per province.
- **EAL (Expected Annual Loss):** province peril cost / 126 years.
- **AF (Annualized Frequency):** province peril frequency / 126 years.
- **SHK (Economic Shock):** EAL / provincial GDP.
- Totals by province and peril for each metric.

## 7. `5. Risk Profle`

- **Table 1:** robust risk score (0–100) per province and peril: a weighted average of the EAL, AF, and SHK scores.
- **Risk bands:** 81–100 Extreme, 61–80 High, 41–60 Moderate, 21–40 Low, 0–20 Negligible.
- **Table 2:** EAL, AF, and SHK scores by peril for each province.
- **Dictionary:** AF = likelihood ("chronic" perils); EAL = absolute severity (skewed toward large economies); SHK = cost relative to GDP (resilience); Robust = strategic priority. A high Robust score with a low EAL flags a "hidden" priority.

## 8. `Notes`

- Cost data limited to 342 reported records.
- Source query URL and query date (2026-02-16).
- Severe storm includes hail, heavy rainfall, and wind/thunderstorm events.

## Other sheets

`Summary` duplicates the `1. Provinces` layout; `Sheet8` is a working copy of the multi-province table.

## R versus Excel responsibilities

| Task | R script | Excel workbook |
|---|---:|---:|
| Read CDD results page | Yes | No |
| Derive province codes from Place | Yes | No |
| Aggregate cost and frequency by jurisdiction and peril | Yes | No |
| Attribute multi-province cost to affected provinces | Yes | No |
| Export prepared CSVs | Yes | No |
| Totals, cost per event, peril shares | No | Yes |
| Rankings | No | Yes |
| Regional multi-province groupings | No | Yes |
| EAL, AF, SHK, and risk scores | No | Yes |
| StatCan GDP and population inputs | No | Yes |
| Charts, notes, conclusions | No | Yes |
