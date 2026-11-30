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
| `jurisdiction` | Cost summary/long | Same as `province_codes`; e.g. `ON` or `ON;QC` |
| `jurisdiction` | Frequency and attributed cost | Single province code; multi-province events split into each named province |
| `jurisdiction_type` | Summaries | "Single province" or "Multi-province" |
| `total_cost` | Cost summary | Sum of event-type cost values for a jurisdiction (CAD millions) |
| `total_frequency` | Frequency summary | Sum of event-type counts for a jurisdiction |
| `cost_millions` | Cost long | Cost for a jurisdiction/event-type pair, CAD millions |
| `cost_millions` | Attributed cost long | Province's single-province cost plus full cost of multi-province events it is named in |
| `events_with_cost` | Cost long | Events in that pair with a reported cost |
| `frequency` | Frequency long | Event count for a jurisdiction/event-type pair |

## Province and territory codes

AB Alberta · BC British Columbia · MB Manitoba · NB New Brunswick · NL Newfoundland and Labrador · NS Nova Scotia · NT Northwest Territories · NU Nunavut · ON Ontario · PE Prince Edward Island · QC Quebec · SK Saskatchewan · YT Yukon

Workbook column headers use `PEI` for Prince Edward Island; the R outputs use `PE`.

## Scope

16 natural hazards: Earthquake, Landslide, Tsunami, Avalanche, Cold Event, Drought, Flood, Geomagnetic Storm, Heat Event, Hurricane / Typhoon / Tropical Storm, Storm - Unspecified / Other, Storm Surge, Storms and Severe Thunderstorms, Tornado, Wildfire, Winter Storm. Biological events are excluded.

## Important distinction

The CDD is event-level data. Two counting bases are used:

- **De-duplicated cost** (`CDD_Province_Cost_*`): each event's cost sits in one jurisdiction, a single province or a multi-province combination. Summing all rows gives the national total.
- **Per-province counts** (`CDD_Province_Frequency_*`, `CDD_Province_Cost_Attributed_*`): a multi-province event is counted in every province it names. Summing across provinces overstates the national total.
