# Data dictionary

## Source fields

| Field | Source file | Meaning |
|---|---|---|
| `state` | Cost and frequency CSVs | State/territory abbreviation |
| `year` | Frequency CSV | Calendar year associated with annual event counts |
| `drought` | Both | Drought cost or frequency |
| `flooding` | Both | Flooding cost or frequency |
| `freeze` | Both | Freeze cost or frequency |
| `severe storm` | Both | Severe-storm cost or frequency |
| `tropical cyclone` | Both | Tropical-cyclone cost or frequency |
| `wildfire` | Both | Wildfire cost or frequency |
| `winter storm` | Both | Winter-storm cost or frequency |

## Derived fields

| Field | Output | Definition |
|---|---|---|
| `total_cost` | Cost summary | Sum of the seven peril-specific cost values for a state |
| `total_frequency` | Frequency summary | Sum of the seven peril-specific frequency values for a state |
| `event_type` | Long outputs | Peril name after pivoting from wide to long |
| `cost_millions` | Cost long | Cost value for a state/event-type pair, in source-reported USD millions |
| `frequency` | Frequency long | Event count for a state/event-type pair |

## Important distinction

The cost CSV is cumulative state-by-peril data. The frequency CSV is annual state-by-peril data. Consequently, the frequency workflow aggregates across years, while the cost workflow does not need to aggregate across years.
