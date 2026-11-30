# Canadian Disaster Database: Provincial/Territorial Peril Risk Profiles

**Primary deliverable:** [`deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx`](deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx)

This project builds cost, frequency, and risk profiles for Canada's 13 provinces and territories across 16 natural hazards in the Canadian Disaster Database (CDD), 1900–2026 query range. The Excel workbook is the finished analytical product, prepared as a strategic-planning and growth evaluation for Atlis. The R script is the reproducible data-preparation workflow that supports the workbook.

## Key findings

The following highlights are taken from the Excel workbook (cost in CAD, CPI-adjusted). More detail and interpretation notes are in [`docs/key_findings.md`](docs/key_findings.md).

- **Floods and wildfires dominate single-province cost:** floods $9.50B (**43.2%**) and wildfires $5.77B (**26.2%**) of the $21.99B single-province total. Severe storms add 13.0%.
- **Floods dominate frequency:** 343 of 939 province-level event counts (**36.5%**), followed by severe storms (15.4%) and wildfires (12.1%).
- **Wildfires are the costliest per event:** about **$50.6M** per wildfire, versus $27.7M per flood.
- **Highest total loss (incl. multi-province events):** Alberta (**$12.14B**), Ontario (**$9.19B**), Quebec (**$6.47B**), and New Brunswick (**$5.24B**).
- **Highest frequency:** Ontario (**189**), British Columbia (**140**), Quebec (**129**), and Alberta (**120**).
- **Cost and frequency diverge:** New Brunswick ranks 4th in total loss but 6th in frequency; British Columbia ranks 2nd in frequency but 7th in total loss.
- **One event dominates multi-province cost:** the 1998 ice storm (NB;ON;QC, $4.85B) is **69%** of the $7.00B multi-province total.
- **Highest risk-profile score:** New Brunswick winter storms (**68.5, High**), then Alberta floods (49.3), Manitoba floods (42.4), and Ontario winter storms (41.9).

**Important counting distinction:** frequency counts an event once in every province it names, so the 939 province-level counts exceed the number of distinct events. The same applies to `3.Cost-Rank` Total Loss, where a multi-province event's full cost is attributed to each affected province.

## Project objective

Prepare and analyze province-by-peril disaster cost and frequency data from the CDD, then rank provinces, profile each one's peril mix, and score peril risk relative to provincial GDP and population in a single Excel workbook.

## Deliverable and supporting workflow

### Final deliverable — Excel

Open [`CDD_Disaster_Cost_Frequency_Analysis.xlsx`](deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx). It contains:

| Sheet | Contents |
|---|---|
| `Intro` | Purpose, scope, and worksheet guide |
| `1. Provinces` | Cost and frequency by peril for each province/territory; peril totals, cost per event, charts |
| `2. Multi-Province` | Cost by peril for multi-province events, grouped into Western, National, and Eastern regions; charts |
| `3.Cost-Rank` | Total loss, peril percent contributions, `RANK.EQ` ranks, criteria range |
| `4. Freq-Rank` | Total frequency, peril percent contributions, ranks, criteria range |
| `Risk Profile` | Working calculations: EAL, annualized frequency, economic shock (StatCan GDP and population) |
| `5. Risk Profle` | 0–100 weighted risk scores by province and peril, risk bands, metric dictionary |
| `Notes` | Source query, query date, cost-coverage caveat |

### Supporting preparation — R

`R/01_prepare_cdd_province_data.R` reads the CDD results page, extracts event records, derives province codes from the free-text `Place` field, aggregates cost and frequency by jurisdiction and peril, and exports clean CSV tables to `data/processed/`.

R deliberately does **not** calculate rankings, risk scores, or build the workbook. Those are part of the Excel analysis stage.

## Repository structure

```text
canadian-disaster-database/
├── deliverables/
│   └── CDD_Disaster_Cost_Frequency_Analysis.xlsx   # final product
├── R/
│   └── 01_prepare_cdd_province_data.R              # source-to-analysis preparation
├── data/
│   ├── raw/
│   │   ├── Canadian_Disaster_Database.htm          # saved CDD results page (snapshot)
│   │   └── cdd_province_overrides.csv              # manual province codes
│   └── processed/                                  # generated CSV inputs; not committed
├── docs/
│   ├── data_dictionary.md
│   ├── excel_workbook_transformations.md
│   ├── key_findings.md
│   └── workflow.md
├── .gitignore
├── LICENSE
└── README.md
```

## Data sources

| Dataset | Direct source |
|---|---|
| CDD search results (all provinces, all event types, 1900–2026; queried 2026-02-16) | https://cdd.publicsafety.gc.ca/rslts-eng.aspx |
| Canadian Disaster Database | https://www.publicsafety.gc.ca/cnt/rsrcs/cndn-dsstr-dtbs/index-en.aspx |
| Population estimates, Q4 2025 (Statistics Canada 17-10-0009-01) | https://www150.statcan.gc.ca/t1/tbl1/en/tv.action?pid=1710000901 |
| Provincial GDP (Statistics Canada 36-10-0222-01) | https://www150.statcan.gc.ca/t1/tbl1/en/cv.action?pid=3610022201 |

The CDD has no direct CSV download. The script reads the live results page with `rvest` and falls back to the saved snapshot in `data/raw/` when the site is unreachable. StatCan figures are entered directly in the workbook's `Risk Profile` sheet.

### Jurisdiction rule

The CDD reports a free-text `Place`, not province codes. Following the workbook:

1. A province/territory is assigned only when `Place` names it (e.g. "Calgary, Alberta" → `AB`; "Ontario, Quebec and New Brunswick" → `NB;ON;QC`).
2. Regional terms (Prairies, Maritimes, Atlantic Canada) are ignored; places naming no province ("Across Canada", "Saskatoon") are excluded.
3. One manual override: the 2018 National Capital Region tornado → `ON;QC` (`data/raw/cdd_province_overrides.csv`).
4. Biological events (epidemics, infestations, pandemic) are excluded, leaving 16 natural hazards.

Cost sits in exactly one jurisdiction: a single province (`AB`) or a multi-province combination (`AB;SK`). Frequency counts the event in each named province.

## Reproduce the preparation stage

1. Install R and RStudio.
2. Open this folder as an RStudio project (or set the working directory to this folder).
3. Run:

```r
source("R/01_prepare_cdd_province_data.R")
```

The script installs any missing packages (`rvest`, `readr`, `dplyr`, `tidyr`, `stringr`, `purrr`) and writes nine CSVs to `data/processed/`.

| Prepared CSV | Workbook use |
|---|---|
| `CDD_Province_Cost_Summary.csv` | Cost by jurisdiction × peril; single-province rows feed `1. Provinces`, multi-province rows feed `2. Multi-Province` |
| `CDD_Province_Cost_Long.csv` | Long format of the above |
| `CDD_Province_Cost_Attributed_Summary.csv` | Single-province cost plus full cost of each multi-province event a province is named in; feeds `3.Cost-Rank` |
| `CDD_Province_Cost_Attributed_Long.csv` | Long format of the above |
| `CDD_Province_Frequency_Summary.csv` | Province × peril event counts; feeds `1. Provinces` and `4. Freq-Rank` |
| `CDD_Province_Frequency_Long.csv` | Long format of the above |
| `CDD_Province_Cost_Frequency_Combined.csv` | Single-province cost and frequency joined by province |
| `CDD_Event_Level.csv` | One row per CDD event with derived province codes, for validation |
| `CDD_Excluded_Records.csv` | Events with no identifiable province or territory |

### Reconciliation with the workbook

Run against the snapshot, the R outputs match the workbook's `1. Provinces` cost, `2. Multi-Province` cost, and `3.Cost-Rank` Total Loss to the dollar, with two exceptions:

- `3.Cost-Rank` omits the manually added NCR tornado ($334M) from Ontario and Quebec; the R attributed table includes it.
- Frequency differs by one count in four cells (Ontario/Quebec tornado, Ontario/Newfoundland winter storm).

## Excel analysis

Worksheet calculations are documented in [`docs/excel_workbook_transformations.md`](docs/excel_workbook_transformations.md). At a high level:

- `1. Provinces` and `2. Multi-Province` organize cost and frequency by peril and calculate totals and cost per event.
- `3.Cost-Rank` and `4. Freq-Rank` calculate within-province peril shares and `RANK.EQ` ranks.
- `Risk Profile` computes expected annual loss (cost / 126 years), annualized frequency (events / 126 years), and economic shock (EAL / provincial GDP).
- `5. Risk Profle` combines these into a 0–100 weighted score per province and peril, banded Negligible to Extreme.

## Interpretation and limitations

- Cost is the CDD estimated total cost, CPI-adjusted per the workbook. Only 342 records report a cost, so totals understate actual losses, especially for older events.
- CDD cost estimates come from heterogeneous sources, may be revised, and are not necessarily comparable across jurisdictions.
- Province codes are derived from free text. Review `CDD_Event_Level.csv` and `CDD_Excluded_Records.csv`, and add corrections to the override file.
- Attributed cost and province-level frequency count multi-province events in each affected province; do not sum them as national totals.
- Annualization divides by the full 126-year window, although recorded events and cost coverage are sparse in early decades.
- Frequency is not a probability or exposure-adjusted rate. Risk scores are relative to this dataset and descriptive, not forecasts.

## Reproducibility

The R script reads the live CDD page first. Public Safety Canada may update the database, so a later run may differ from the workbook (queried 2026-02-16). The saved snapshot in `data/raw/` reproduces the current figures.

## Attribution

Data sources: Public Safety Canada, Canadian Disaster Database; Statistics Canada. Contains information licensed under the Open Government Licence – Canada. The Excel workbook is the project's primary deliverable. By Talha Rashidi.
