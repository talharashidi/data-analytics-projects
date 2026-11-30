# NOAA U.S. Billion-Dollar Disasters: State-Level Cost & Frequency Analysis

**Primary deliverable:** [`deliverables/NOAA_Billion_Dollar_Disaster_Analysis.xlsx`](deliverables/NOAA_Billion_Dollar_Disaster_Analysis.xlsx)

This project examines state-level cost and frequency patterns across seven NOAA/NCEI billion-dollar disaster categories from 1980–2024. The Excel workbook is the finished analytical product. The R script is the reproducible data-preparation workflow that supports the workbook.

## Project objective

Prepare and analyze state-by-peril disaster cost and frequency data, then present the comparisons, calculations, rankings, and visual summaries in a single Excel workbook.

## Deliverable and supporting workflow

### Final deliverable — Excel

Open [`NOAA_Billion_Dollar_Disaster_Analysis.xlsx`](deliverables/NOAA_Billion_Dollar_Disaster_Analysis.xlsx) in the `deliverables/` folder. It contains the analysis and presentation layer, including:

- Summary layout and charts
- State-level cost and frequency comparisons
- Peril contribution percentages
- Cost, frequency, and overall rankings
- Selected-jurisdiction cost/frequency comparisons
- Notes on data interpretation and limitations

### Supporting preparation — R

`R/01_prepare_noaa_state_data.R` retrieves the NOAA source CSVs, validates their expected fields, aggregates the data by state and peril, and exports clean CSV tables to `data/processed/`.

R deliberately does **not** calculate rankings, build the dashboard, or create the final Excel workbook. Those are part of the Excel analysis and presentation stage.

## Repository structure

```text
noaa-billion-dollar-disasters/
├── deliverables/
│   └── NOAA_Billion_Dollar_Disaster_Analysis.xlsx  # final product
├── R/
│   └── 01_prepare_noaa_state_data.R                # source-to-analysis preparation
├── data/
│   └── processed/                                  # generated CSV inputs; not committed
├── docs/
│   ├── data_dictionary.md
│   └── excel_workbook_transformations.md
├── .gitignore
├── LICENSE
└── README.md
```

## Data sources

| Dataset | Direct source |
|---|---|
| State cost | https://www.ncei.noaa.gov/access/billions/state-cost-data.csv |
| State frequency | https://www.ncei.noaa.gov/access/billions/state-freq-data.csv |
| NOAA Billion-Dollar Disasters | https://www.ncei.noaa.gov/access/billions/ |

The source CSVs contain a descriptive first row followed by the column header row. The R script uses `read_csv(..., skip = 1)`.

### Seven event types

- Drought
- Flooding
- Freeze
- Severe storm
- Tropical cyclone
- Wildfire
- Winter storm

The frequency source includes a `year` field. R sums annual event counts across years for each state and peril; it does not include `year` in the aggregation.

## Reproduce the preparation stage

1. Install R and RStudio.
2. Open the repository as an RStudio project (or set the working directory to the repository root).
3. Run:

```r
source("R/01_prepare_noaa_state_data.R")
```

The script installs any missing packages (`readr`, `dplyr`, `tidyr`), reads the current NOAA source files directly, validates the expected columns, and writes five CSVs to `data/processed/`.

| Prepared CSV | Purpose |
|---|---|
| `NOAA_State_Cost_Summary.csv` | One row per state, seven peril cost columns, and total cost |
| `NOAA_State_Frequency_Summary.csv` | One row per state, seven peril frequency columns, and total frequency |
| `NOAA_State_Cost_Long.csv` | Long-format state × peril cost table |
| `NOAA_State_Frequency_Long.csv` | Long-format state × peril frequency table |
| `NOAA_State_Cost_Frequency_Combined.csv` | Cost and frequency summaries joined by state |

These files are supporting inputs for downstream review or workbook refreshes. The final deliverable remains the Excel workbook in `deliverables/`.

## Excel analysis

The workbook's worksheet-level calculations and transformations are documented in [`docs/excel_workbook_transformations.md`](docs/excel_workbook_transformations.md). At a high level:

- `1. Summary` organizes state-by-peril cost and frequency values, calculates totals, and presents charts.
- `2. Cost-Rank` calculates total loss, within-state peril shares, and rankings using `RANK.EQ`.
- `3. Freq-Rank` calculates total frequency, within-state peril shares, and frequency/share rankings.
- `4. Freq-Cost` compares selected jurisdictions across the seven perils.
- `Overall Rank` consolidates cost and frequency values and rankings.
- `Introduction` and `Notes` provide context and interpretation caveats.

The R script does not reproduce these Excel ranking and presentation operations.

## Interpretation and limitations

- Cost is reported in USD millions and is CPI-adjusted to 2024 dollars according to the workbook's Notes sheet.
- Frequency is a count of billion-dollar disaster events represented in the source data; it is not a probability or exposure-adjusted risk rate.
- Cost and frequency are distinct measures and should not be conflated.
- One event can affect multiple states. Summing state-level values may therefore not equal a unique national event total.
- The workbook describes 56 states and territories, while worksheet coverage is not fully consistent. Confirm the jurisdiction universe before publishing comparisons.
- The workbook is the supplied analysis artifact; its numerical results have not been independently reconstructed from NOAA event-level records in this repository.
- Results are descriptive, not forecasts of future disaster losses.

## Reproducibility

The R script reads live NOAA source URLs. NOAA may update these files, so a later run may produce different values from those in the current Excel deliverable. For a fully reproducible refresh, archive dated copies of the downloaded source CSVs and record the retrieval date before updating the workbook.

## Attribution

Data source: NOAA National Centers for Environmental Information (NCEI), U.S. Billion-Dollar Weather and Climate Disasters. Review NOAA's terms and attribution guidance before redistribution. The Excel workbook is the project's primary deliverable.
