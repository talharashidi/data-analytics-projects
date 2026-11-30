# Canadian Disaster Database: Province-Level Cost & Frequency Analysis

**Primary deliverable:** [`deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx`](deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx)

This project examines province- and territory-level cost and frequency patterns across Canadian Disaster Database (CDD) natural-hazard event types, 1900–2020. The Excel workbook is the finished analytical product. The R script is the reproducible data-preparation workflow that supports the workbook.

It is the Canadian companion to the [`noaa-billion-dollar-disasters`](../noaa-billion-dollar-disasters) project and follows the same R-prepares / Excel-analyzes split.

## Key findings

The following highlights are taken from the R-prepared outputs (1900–2020; CDD estimated total cost in CAD millions; 921 events with an identifiable province or territory). More detail and interpretation notes are in [`docs/key_findings.md`](docs/key_findings.md).

- **Floods dominate both cost and frequency:** $10.8B, or **36.9%** of the summed jurisdiction-level cost total, and 333 events (**36.2%** of 921). Winter storms (20.8%) and wildfires (20.4%) follow on cost.
- **Highest cumulative cost jurisdictions:** Alberta (**$10.8B**), the Ontario–Quebec–New Brunswick combined jurisdiction (**$4.9B**, almost entirely the 1998 ice storm), and Ontario (**$4.3B**).
- **Highest frequency jurisdictions:** Ontario (**178**), British Columbia (**140**), and Quebec (**116**).
- **A few events drive the totals:** the 1998 ice storm ($4.6B) and the 2016 Fort McMurray wildfire ($4.1B) together make up about 30% of the summed cost.
- **Peril profiles vary:** floods account for 91.5% of Manitoba's cost; wildfires account for 53.6% of British Columbia's and 43.3% of Alberta's.

**Important cost-coverage caveat:** only 348 of the 1,006 CDD records report a cost. Events with "Unknown" cost count toward frequency but add $0 to cost.

## Project objective

Prepare and analyze province-by-event-type disaster cost and frequency data from the CDD, then present the comparisons, calculations, rankings, and visual summaries in a single Excel workbook.

## Deliverable and supporting workflow

### Final deliverable — Excel

Open [`CDD_Disaster_Cost_Frequency_Analysis.xlsx`](deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx) in the `deliverables/` folder. It contains the analysis and presentation layer, including:

- Summary layout and charts
- Province-level cost and frequency comparisons
- Multi-province event cost table
- Event-type contribution percentages
- Cost, frequency, and overall rankings
- Notes on data interpretation and limitations

### Supporting preparation — R

`R/01_prepare_cdd_province_data.R` reads the CDD results page, extracts event records, derives province codes from the free-text `Place` field, aggregates by jurisdiction and event type, and exports clean CSV tables to `data/processed/`.

R deliberately does **not** calculate rankings, build the dashboard, or create the final Excel workbook. Those are part of the Excel analysis and presentation stage.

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
│   │   └── cdd_province_overrides.csv              # optional manual province codes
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
| CDD search results (all provinces, all event types, 1900–2026) | https://cdd.publicsafety.gc.ca/rslts-eng.aspx |
| Canadian Disaster Database | https://www.publicsafety.gc.ca/cnt/rsrcs/cndn-dsstr-dtbs/index-en.aspx |

The CDD has no direct CSV download like NOAA's. The script reads the live results page with `rvest` and falls back to the saved snapshot in `data/raw/` if the site is unreachable.

### Jurisdiction rule

The CDD reports a free-text `Place` (e.g. "Calgary, Alberta", "Ontario, Quebec and New Brunswick"), not province codes. The script derives codes:

1. Province/territory names and abbreviations in `Place` (e.g. `ON`, `Quebec`).
2. Only if none are found, known cities and places (e.g. Winnipeg → `MB`, National Capital Region → `ON;QC`).
3. Broad or regional places (Across Canada, Prairie Provinces, Maritimes, Atlantic Canada, Great Lakes) are **excluded** and written to `CDD_Excluded_Records.csv` for review.

Single-province events keep their code (`AB`). Multi-province events keep a combined code (`ON;QC`) as their own jurisdiction, so an event's cost is never double-counted or split across provinces.

### Event types

Event types come from the data (18 among included records), e.g. Flood, Wildfire, Winter Storm, Storms and Severe Thunderstorms, Tornado, Hurricane / Typhoon / Tropical Storm, Drought, Epidemic, Landslide.

## Reproduce the preparation stage

1. Install R and RStudio.
2. Open this folder as an RStudio project (or set the working directory to this folder).
3. Run:

```r
source("R/01_prepare_cdd_province_data.R")
```

The script installs any missing packages (`rvest`, `readr`, `dplyr`, `tidyr`, `stringr`, `purrr`), reads the CDD page, validates the extract, and writes seven CSVs to `data/processed/`.

| Prepared CSV | Purpose |
|---|---|
| `CDD_Province_Cost_Summary.csv` | One row per jurisdiction, event-type cost columns, and total cost |
| `CDD_Province_Frequency_Summary.csv` | One row per jurisdiction, event-type frequency columns, and total frequency |
| `CDD_Province_Cost_Long.csv` | Long-format jurisdiction × event-type cost table |
| `CDD_Province_Frequency_Long.csv` | Long-format jurisdiction × event-type frequency table |
| `CDD_Province_Cost_Frequency_Combined.csv` | Cost and frequency summaries joined by jurisdiction |
| `CDD_Event_Level.csv` | One row per CDD event with derived province codes, for validation |
| `CDD_Excluded_Records.csv` | Events with no identifiable province or territory |

## Excel analysis

The workbook's worksheet-level calculations are documented in [`docs/excel_workbook_transformations.md`](docs/excel_workbook_transformations.md). The R script does not reproduce these Excel ranking and presentation operations.

## Interpretation and limitations

- Cost is the CDD's estimated total cost in CAD millions. The source URL sets `normalizedCostYear=1`; confirm whether the displayed values are nominal or CPI-normalized before comparing across decades.
- About two-thirds of records have no cost estimate, so cost totals understate actual losses, especially for older events.
- CDD cost estimates come from heterogeneous sources, may be revised, and are not necessarily comparable across jurisdictions.
- Province codes are derived from free text. Review `CDD_Event_Level.csv` and `CDD_Excluded_Records.csv`, and use the override file to correct edge cases.
- Multi-province jurisdictions are separate rows. Do not add them to single-province rows without an allocation rule.
- Frequency is a count of recorded events; it is not a probability or exposure-adjusted risk rate.
- The saved snapshot covers events from 1900 to 2020.
- Results are descriptive, not forecasts of future disaster losses.

## Reproducibility

The R script reads the live CDD page first. Public Safety Canada may update the database, so a later run may produce different values from those in the current Excel deliverable. The dated snapshot in `data/raw/` makes the current figures reproducible.

## Attribution

Data source: Public Safety Canada, Canadian Disaster Database. Contains information licensed under the Open Government Licence – Canada. The Excel workbook is the project's primary deliverable.
