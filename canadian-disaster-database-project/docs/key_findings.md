# Key findings

Figures are taken from `deliverables/CDD_Disaster_Cost_Frequency_Analysis.xlsx` (CDD query 1900–2026, run 2026-02-16; cost in CAD, CPI-adjusted; 16 natural hazards).

## 1. Floods and wildfires dominate single-province cost

From `1. Provinces` (events assigned to one province; total $21,987M):

| Peril | Cost ($M) | Share of cost | Frequency | Share of frequency | Cost / event ($M) |
|---|---:|---:|---:|---:|---:|
| Flood | 9,502.8 | 43.2% | 343 | 36.5% | 27.7 |
| Wildfire | 5,767.7 | 26.2% | 114 | 12.1% | 50.6 |
| Storms and Severe Thunderstorms | 2,859.9 | 13.0% | 145 | 15.4% | 19.7 |
| Storm - Unspecified / Other | 1,205.9 | 5.5% | 37 | 3.9% | 32.6 |
| Winter Storm | 1,203.4 | 5.5% | 90 | 9.6% | 13.4 |
| Tornado | 1,174.3 | 5.3% | 51 | 5.4% | 23.0 |

Wildfires are less frequent than severe storms but cost about 2.5 times as much per event.

## 2. Alberta leads total loss

From `3.Cost-Rank` (single-province cost plus full cost of each multi-province event the province is named in):

| Rank | Province | Total loss ($M) |
|---:|---|---:|
| 1 | AB | 12,141 |
| 2 | ON | 9,194 |
| 3 | QC | 6,471 |
| 4 | NB | 5,245 |
| 5 | MB | 3,241 |
| 6 | SK | 1,711 |
| 7 | BC | 1,693 |

New Brunswick's rank is driven by the 1998 ice storm, which is attributed in full to NB, ON, and QC.

## 3. Ontario leads frequency

From `4. Freq-Rank`: Ontario (189), British Columbia (140), Quebec (129), Alberta (120), Manitoba (75), New Brunswick (67). British Columbia ranks 2nd in frequency but 7th in total loss: many events, comparatively low cost per event.

## 4. Province peril profiles are concentrated

Largest single-peril share of each province's total loss (`3.Cost-Rank`):

- **New Brunswick:** winter storm 92.5%
- **Manitoba:** flood 90.7%
- **Prince Edward Island:** hurricane / tropical storm 81.5%
- **Quebec:** winter storm 77.2%
- **Saskatchewan:** flood 76.9%
- **Ontario:** winter storm 61.1%
- **British Columbia:** wildfire 57.2%
- **Alberta:** wildfire 39.7% (flood is a close second)

## 5. Multi-province events are concentrated in one event

From `2. Multi-Province` (total $7,002M): winter storm $4,850M (69%, the 1998 ice storm), flood $1,191M, and tornado $334M (National Capital Region, added manually). Eastern Canada combinations carry most multi-province cost.

## 6. Risk-profile scores highlight a few province-peril pairs

From `5. Risk Profle` (0–100 weighted score of EAL, annualized frequency, and economic shock):

| Province | Peril | Score | Band |
|---|---|---:|---|
| NB | Winter Storm | 68.5 | High |
| AB | Flood | 49.3 | Moderate |
| MB | Flood | 42.4 | Moderate |
| ON | Winter Storm | 41.9 | Moderate |
| ON | Flood | 38.3 | Low |
| QC | Winter Storm | 37.0 | Low |
| AB | Wildfire | 36.6 | Low |

No province-peril pair reaches Extreme (81–100). New Brunswick winter storm is the only High score: large relative to New Brunswick's GDP, which is the workbook's "hidden priority" case.

## Interpretation notes

- Only 342 records report a cost; totals understate actual losses.
- Frequency and attributed total loss count multi-province events in each affected province, so they should not be summed into national totals.
- `1. Provinces` ($21,987M) plus `2. Multi-Province` ($7,002M) gives the de-duplicated total of $28,989M.
- Annualized metrics divide by 126 years, although early decades are sparsely recorded.
- Results are descriptive and do not predict future losses.
