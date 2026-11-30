# Data dictionary

## Source fields (CDD results page, `table#gvResults`)

| Field | Script name | Meaning |
|---|---|---|
| Event Type | `event_type_full` | CDD group and type, e.g. "Meteorological - Hydrological: Flood" |
| Place | `place` | Free-text location of the event |
| Event Start Date | `event_start` | Start date, e.g. "November 15, 2020" |
| Fatalities | `fatalities` | Reported deaths ("Unknown" if not reported) |
| Injured / Infected | `injured` | Reported injured or infected |
| Evacuated | `evacuated` | Reported evacuated |
| Estimated Total Cost | `cost_text` | Estimated total cost in CAD ("Unknown" if not reported) |
| `eventId` in Place link | `event_id` | CDD event identifier |

## Derived fields

| Field | Output | Definition |
|---|---|---|
| `event_group` | Event level | Text before the colon in Event Type, e.g. "Meteorological - Hydrological" |
| `event_type` | All outputs | Text after the colon in Event Type, e.g. "Flood" |
| `event_date`, `year` | Event level | Parsed start date and year |
| `cost` | Event level | Numeric estimated total cost in CAD; `NA` when "Unknown" |
| `province_codes` | Event level | Sorted, `;`-separated province/territory codes derived from Place |
| `jurisdiction` | Summaries | Same as `province_codes`; e.g. `ON` or `ON;QC` |
| `jurisdiction_type` | Summaries | "Single province" or "Multi-province" |
| `total_cost` | Cost summary | Sum of event-type cost values for a jurisdiction (CAD millions) |
| `total_frequency` | Frequency summary | Sum of event-type counts for a jurisdiction |
| `cost_millions` | Cost long | Cost for a jurisdiction/event-type pair, CAD millions |
| `events_with_cost` | Cost long | Events in that pair with a reported cost |
| `frequency` | Frequency long | Event count for a jurisdiction/event-type pair |

## Province and territory codes

AB Alberta · BC British Columbia · MB Manitoba · NB New Brunswick · NL Newfoundland and Labrador · NS Nova Scotia · NT Northwest Territories · NU Nunavut · ON Ontario · PE Prince Edward Island · QC Quebec · SK Saskatchewan · YT Yukon

## Important distinction

Unlike NOAA, the CDD is event-level data. Each event is counted once, in exactly one jurisdiction (a single province or a multi-province combination), so summed jurisdiction frequency equals the number of included events.
