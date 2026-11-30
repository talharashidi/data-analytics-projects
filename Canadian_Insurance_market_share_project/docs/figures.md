# Figures

All charts were built in Excel from the outputs below and appear in the PDF summary. This file records where each figure's data came from.

## The Canadian Market

| # | Figure | Source | Data / method |
|---|--------|--------|---------------|
| 1 | Canadian companies exceeding revenue of $CAD 1bn, 2025 | OSFI PC3 | `R/run_pc3.R` → `output/pc3_insurance_revenue_2025.xlsx`; companies with value ≥ $1bn. Insurance Revenue, Current Year (`P10600705` all filers + `P10607505` foreign insurers only), ×1000. Total operating revenue, not property-claims revenue only (that split wasn't available). |
| 2 | Canadian companies exceeding $CAD 1bn revenue, 2025: market share | OSFI PC3 | Same rows as Fig 1. Share = company operating revenue ÷ overall national operating revenue. |
| 3 | Direct premiums written, Canadian and foreign P&C companies, 2022 ($CAD millions) | MSA Research year-end report | `R/run_msa.R` → `output/msa_pc_by_year.xlsx`, sheet `2022`, column DPW ÷ 1,000,000. |
| 4 | Market share, Canadian and foreign P&C companies, 2022 | MSA Research year-end report | Same sheet, `DPW market share` = company DPW ÷ Industry Total DPW, 2022. |
| 5 | Top 15 Canadian companies by claims and adjustments paid, 2025: market share | OSFI PC3 | `P603559902`, Total Claims and Adjustment Expenses Paid – Current year, Insurance Contracts Issued (gross), ×1000. Top 15 filers; share = company ÷ total of all filers. Not built by the pipeline; pull it from `osfi.pc3_raw` by changing `dp_address` in `osfi.report_params`. |

Scope for Figs 1, 2 and 5: "Canadian companies" means all P&C filers operating in Canada, both Canadian-incorporated and foreign branches (e.g. Swiss Re, Hannover Rück, Lloyd's).

## The GIO report

| # | Figure | Source | Data / method |
|---|--------|--------|---------------|
| 6 | GIO claim delay complaint data, 2020–2025 | [GIO Industry Trends Bulletin, July 2026](https://giocanada.org/gio-industry-trends-bulletin-july-2026/) | Entered by hand in Excel from GIO. Claim delays were the most frequent complaint. Their share fell from a peak of 18% (2022) to 9% (2025). Not part of the pipeline. |

GIO also reported these common complaint themes for Canadian P&C insurers, with data up to 2025:
- Incorrect AutoPlus/Dash reports: accidents recorded as at-fault without notice or a chance to review.
- Long claims leading to requests for extra-contractual compensation.
- Repairs limited to damaged parts, without matching adjacent materials, which hurts appearance and value.
- Misrepresentation findings, part of a recent rise in claim denials.
- ACV disputes: poor comparables, and customer-provided comparables dismissed.
- Cancellation for non-payment without prior notice.
