# Canadian P&C Insurance Market: Revenue, Claims & Written Premium Analysis

Primary deliverable: `deliverables/` (PDF summary report + `market_share_atlis.xlsx`)

This project measures the market presence of P&C insurers in Canada using public data: OSFI PC3 annual filings (fiscal 2025) and MSA Research year-end reports (2017–2022). The PDF summary and the Excel workbook are the finished analytical product; all charts were built in Excel. The PostgreSQL + R pipelines are the reproducible data-preparation workflow behind them.

Prepared by Talha Rashidi for Atlis AI (Sukhvinder Sudan et al.), August 2026.

## Key findings

Highlights below come from the pipeline outputs (all figures in CAD). Figure-by-figure sources are in `docs/figures.md`.

- **Top Canadian players:** Intact, Security National, Aviva and Co-operators are consistently top 5 for revenue, DPW, NPW and market share.
- **MSA 2022 DPW market share:** Intact 11.98%, Lloyd's 6.56%, Security National 5.32%, Co-operators 5.16% and Aviva 5.07%, out of an industry total DPW of $85.4B.
- **Largest foreign players (OSFI 2025 revenue):** Swiss Reinsurance ($43.1B), Hannover SE ($23.3B), Endurance Specialty ($14.9B), Factory Mutual ($7.8B) and Lloyd's ($7.5B). Foreign filings cover Canadian branch operations only.
- **Claims paid (OSFI 2025, gross):** Intact ($7.1B), Security National ($4.5B), Definity ($4.0B) and Co-operators ($3.4B) paid the most out of an industry total of $37.4B.
- **Aviva's claims figures are negative** (−$3.7B and −$0.8B across its two entities). That's likely a large rebalance from subrogation, recoveries or accounting cancellations.
- **Complaints (GIO):** claim delays fell from 18% of complaints in 2022 to 9% in 2025. ALE, complaint ratios and NPS were not publicly available.

**Important counting distinction:** the MSA table includes `GRPxxx` group consolidations, and MSA excludes some subsidiaries from its Industry Total to avoid double counting. Summing company rows will not equal the industry total, so use the Industry Total row for shares.

## Project objective

Collect, document and analyze market share, claims volume, claims pay-out, ALE breakdowns, complaint ratios and net promoter scores for Canadian P&C insurers to support Atlis AI business decisions. Results are descriptive and preliminary, with no hypothesis testing.

## Deliverable and supporting workflow

### Final deliverable: PDF + Excel

The PDF summary report and `market_share_atlis.xlsx` hold the analysis and presentation:

- Figures 1–2: companies with more than $1bn revenue in 2025, and their market share (OSFI)
- Figures 3–4: 2022 DPW and market share for Canadian and foreign insurers (MSA)
- Figure 5: top 15 by claims and adjustments paid in 2025 (OSFI)
- Figure 6: GIO claim delay complaints, 2020–2025

### Supporting preparation: PostgreSQL + R

- `R/run_pc3.R` loads the OSFI PC3 CSV into Postgres and runs the SQL in `sql/01–03`. The SQL filters and maps the data; R writes the revenue table to Excel and checks the totals.
- `R/run_msa.R` loads the ExtractTable export of the MSA PDFs into Postgres (`sql/10–11`), computes DPW market share and writes all metrics per company per year to Excel.
- `R/check_msa_pdf.R` (optional) re-parses the MSA PDFs and diffs every cell against the ExtractTable export.

The pipelines don't build charts. Charts and final formatting are done at the Excel stage.

## Repository structure

```
atlis-pc-market/
├── deliverables/                      # PDF summary + market_share_atlis.xlsx (add here)
├── R/
│   ├── run_pc3.R                      # OSFI PC3 -> Postgres -> revenue xlsx
│   ├── run_msa.R                      # MSA ExtractTable export -> Postgres -> xlsx
│   ├── msa_common.R                   # column map, export reader, PDF parser, DB helpers
│   └── check_msa_pdf.R                # optional PDF vs export cell check
├── sql/
│   ├── 01_schema.sql                  # osfi tables, params (year + datapoints), exclusions
│   ├── 02_group_map_seed.sql          # OSFI name -> display name -> parent group
│   ├── 03_report_views.sql            # v_pc3_company_rev, v_pc3_report
│   ├── 10_msa_schema.sql              # msa.pc_year_end (all 18 metrics)
│   └── 11_msa_views.sql               # msa.v_dpw_share (share, rank)
├── data/                              # inputs; not committed
│   └── msa/                           # MSA PDFs + msa_extracttable_export.tsv
├── output/                            # generated xlsx/csv; not committed
├── docs/
│   └── figures.md                     # Figures 1–6: captions, sources, datapoints
├── .Renviron.example                  # DB connection template
├── .gitignore
└── README.md
```

## Data sources

| Dataset | Source | Notes |
|---|---|---|
| OSFI PC3 – P&C Supervisory Annual Return | OSFI financial data (`property_and_casualty_companies_quarterly_pc3.csv`) | FY2023–2025, $000s |
| PC3 return template | https://www.osfi-bsif.gc.ca/sites/default/files/documents/pc3-2024-en.xlsx | Datapoint definitions |
| MSA Research Summarized Year-End P&C | MSA Research annual PDFs, 2017–2022 | Extracted with [ExtractTable](https://extracttable.com/), $000s |
| GIO Industry Trends Bulletin | https://giocanada.org/gio-industry-trends-bulletin-july-2026/ | Complaint themes; Figure 6 entered by hand |

### OSFI datapoints used

| Measure | Datapoint | Definition |
|---|---|---|
| Revenue | `P10600705` + `P10607505` | Insurance Revenue, Current Year (all filers; foreign insurers only). Total operations revenue, with PAA, GMM and VFA summed |
| Claims paid | `P603559902` | Total Claims and Adjustment Expenses Paid – Current year, Insurance Contracts Issued (gross) |

## Reproduce the preparation stage

1. Install PostgreSQL (pgAdmin 4 optional) and R, then run `install.packages(c("DBI", "RPostgres", "openxlsx", "pdftools"))`.
2. Copy `.Renviron.example` to `.Renviron` and fill in your DB connection (the same one pgAdmin uses).
3. Put the inputs in `data/`: the OSFI PC3 CSV, plus the MSA PDFs and the ExtractTable export in `data/msa/`.
4. From the repo root, run:

```
Rscript R/run_pc3.R
Rscript R/run_msa.R
Rscript R/check_msa_pdf.R   # optional
```

| Output | Purpose |
|---|---|
| `output/pc3_insurance_revenue_2025.xlsx` | Company, parent group and 2025 revenue, with foreign/Canadian totals |
| `output/msa_pc_by_year.xlsx` | All 18 MSA metrics + DPW share: an "All years" sheet plus one sheet per year |
| `output/msa_pdf_check.csv` | Cells where the ExtractTable export differs from the PDFs |

### pgAdmin 4 alternative (OSFI)

1. In the Query Tool, run `sql/01_schema.sql`, then `sql/02_group_map_seed.sql`.
2. Right-click `osfi.pc3_raw` → Import/Export Data → Import (csv, Header ON, UTF8).
3. Run `DELETE FROM osfi.pc3_raw WHERE fiscal_year IS NULL;`
4. Run `sql/03_report_views.sql`, then `SELECT company, parent_group, value FROM osfi.v_pc3_report;`

## MSA extraction (ExtractTable)

1. Upload each MSA Year-End P&C PDF to [extracttable.com](https://extracttable.com/) and export the company table.
2. Combine the years into one sheet with the columns `MSA Code, Year, Company, Group`, followed by DPW, YoY %, NPW, YoY %, Net Claims Incurred, YoY %, U/W Income, YoY %, Net Investment Income, YoY %, Net Income, YoY %, Comp. Income, YoY %, Net Loss Ratio, Prior Yr, Combined Ratio, Prior Yr.
3. Save it as `data/msa/msa_extracttable_export.tsv` (tab-separated). `R/msa_common.R` cleans the Excel formatting (`$1,234.00`, `-$5.00`, `$-`, `14%`).

Export issues that `R/run_msa.R` handles:

- **2018 Combined Ratio Prior Yr** wasn't captured by ExtractTable. It's filled from each company's 2017 combined ratio, which matches the PDF for all 183 rows that have a value.
- **2016** has no source PDF. Its rows were back-calculated from 2017 YoY %, so they're flagged `is_derived` (sheet "2016 (derived)") and should be treated as estimates.
- Encoding glitches (`CrÃ©dito`, `RÃ¼ck`) are fixed.

`R/check_msa_pdf.R` confirms that 2017–2022 match the PDFs cell for cell, apart from the 2018 column above.

## Interpretation and limitations

- OSFI and MSA report in $000s; the pipelines convert to dollars (×1000). MSA YoY is stored as a fraction and ratios in points.
- "Canadian companies" in Figures 1, 2 and 5 means all P&C filers operating in Canada, including foreign branches.
- OSFI revenue is total operating revenue, not property-only revenue; that split wasn't available.
- OSFI claims are **paid**, not incurred, and gross. An incurred claim can be paid out over several later years.
- In `v_pc3_report`, the "Total Foreign P&C" header row is the sum of all company rows (same logic as the original Excel). Sompo's foreign-only value (2.56T, likely JPY) is excluded via `osfi.report_exclusions`.
- New filers missing from `osfi.group_map` default to `Independent / Other`, and R prints a warning.
- MSA has no foreign-company flag. `PCB` codes appear to mark branches, but this is unconfirmed. MSA cuts company names at 25 characters.
- MSA data ends at 2022 and OSFI at 2025, and fiscal-year definitions vary between filers, so cross-source comparisons are approximate.
- Most proposed metrics (ALE, complaint ratios, NPS, claims volume) are paywalled and are not covered here.
- Results are descriptive, not forecasts.

## Reproducibility

OSFI updates its financial data releases, so a later download can produce different values from the current deliverable. For a fully reproducible refresh, archive dated copies of the PC3 CSV and the ExtractTable export, and record the retrieval date before updating the workbook.

## Attribution

Data sources: Office of the Superintendent of Financial Institutions (OSFI) PC3 filings; MSA Research Inc. Summarized Year-End P&C Results; General Insurance OmbudService (GIO). MSA reports are proprietary, so review MSA's terms before redistributing the extracted data. The PDF summary and Excel workbook are the project's primary deliverables.
