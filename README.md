# Data Analytics Projects

![R](https://img.shields.io/badge/R-276DC3?style=flat&logo=r&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)
![Excel](https://img.shields.io/badge/Excel-217346?style=flat&logo=microsoftexcel&logoColor=white)

Welcome to my data project portfolio. Each project takes public data from raw source to a finished analytical product, using R, SQL, Python, and Excel. Together they show ingestion and cleaning, analysis, visualization, and communication, informed by my background in scientific and epidemiological health research.

## Projects

| # | Project | Description | Tools | Deliverable |
|---|---|---|---|---|
| 1 | [Canadian P&C Insurance Market](Canadian_Insurance_market_share_project) | Revenue, claims, and written-premium market share of Canadian P&C insurers from OSFI PC3 filings (2025) and MSA Research year-end reports (2017–2022). | PostgreSQL, R, Excel | PDF report, Excel workbook, PowerPoint |
| 2 | [NOAA Billion-Dollar Disasters](noaa-billion-dollar-disasters) | State-level cost and frequency of U.S. billion-dollar disasters across seven perils, 1980–2024, with cost, frequency, and overall rankings. | R, Excel | Excel workbook |
| 3 | [Canadian Hospital Utilization: COVID-19](covid-hosp-util-canada-project) | Matched-month comparison of pre-pandemic and pandemic Canadian hospital use: admissions by age and sex, patient flow, length of stay, and income/geographic distributions. | Python, Pandas, Matplotlib, Jupyter | Jupyter notebook, figures |
| 4 | [Canadian Disaster Database](canadian-disaster-database-project) | Provincial/territorial peril risk profiles across 16 natural hazards from the CDD, with cost, frequency, ranking, and GDP-adjusted risk scores. | R, Excel | Excel workbook |

## Project highlights

**Canadian P&C Insurance Market**
- Intact, Security National, Aviva, and Co-operators rank consistently top 5 for revenue, premiums, and market share.
- Built reproducible PostgreSQL + R pipelines from OSFI filings and PDF reports, with cell-level PDF validation.

**NOAA Billion-Dollar Disasters**
- Tropical cyclones make up 52.9% of cumulative cost; severe storms make up 49.3% of state-level event counts.
- Florida ranks first in cost but 19th in frequency, which shows why the two measures need to be kept separate.

**Canadian Hospital Utilization: COVID-19**
- Inpatient admissions were 10.7% lower in March–December 2020 than the same months of 2019, with the steepest drop in April (29.0%).
- The 5–19 age group saw the largest decrease for both sexes; income-quintile shares stayed nearly unchanged.

**Canadian Disaster Database**
- Floods and wildfires account for 69% of single-province disaster cost; wildfires cost about $50.6M per event.
- New Brunswick winter storms score highest on the risk profile once losses are measured against provincial GDP.

## How the projects are built

Every project follows the same layout:

```text
project-name/
├── deliverables/   # finished product (Excel, PDF, slides)
├── R/ or src/      # reproducible preparation and analysis scripts
├── sql/            # schema and views, where used
├── notebooks/      # guided analysis, where used
├── tests/          # source-data checks, where used
├── data/           # raw sources; processed outputs are generated
├── docs/           # data dictionary, workflow, findings, method notes
└── README.md       # objective, findings, reproduction steps, limitations
```

- **Prepare in code:** R, SQL, or Python retrieves, validates, cleans, and aggregates the source data.
- **Analyze and present:** rankings, shares, charts, and dashboards are built in Excel or, for Python projects, in notebooks and Matplotlib figures.
- **Document everything:** each project records its sources, counting rules, and limitations so results can be checked and reproduced.

## Skills demonstrated

| Area | Examples |
|---|---|
| Data ingestion | Live CSV/HTML retrieval, PDF table extraction, database loading |
| Data cleaning | Field validation, free-text parsing, entity mapping, de-duplication |
| Analysis | Aggregation, market share, rankings, matched-period comparisons, annualized loss, exposure-adjusted risk scores |
| Visualization | Excel charts and dashboards, Matplotlib figures, presentation slides |
| Communication | Written reports, key findings, data dictionaries, limitations |

## Contact

**Talha Rashidi** · [GitHub](https://github.com/talharashidi)

Feedback and questions are welcome. Feel free to open an issue.
