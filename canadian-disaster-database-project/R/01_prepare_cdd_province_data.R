# Canadian Disaster Database (CDD): province-level cost and frequency preparation
# Source: Public Safety Canada CDD search results page (all provinces, all event types, 1900-2026;
#   workbook query date 2026-02-16)
#   https://cdd.publicsafety.gc.ca/rslts-eng.aspx
# Purpose: reproduce the upstream jurisdiction-by-event-type aggregation used by the Excel workbook.
# Jurisdiction rule: the CDD results page reports a free-text "Place", not province codes.
#   Province codes are derived from Place. Single-province events keep their code (e.g. "ON");
#   multi-province events keep a combined code (e.g. "ON;QC") so cost is never double-counted
#   or split. Places that name no province (e.g. "Across Canada") are excluded and exported
#   for review. Optional manual overrides can be supplied by event_id.
# Note: Excel ranking, percentage contribution calculations, dashboard formatting,
# and charts remain downstream Excel tasks; this script does not rank jurisdictions.

# Packages --------------------------------------------------------------------
required_packages <- c("rvest", "readr", "dplyr", "tidyr", "stringr", "purrr")

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]

if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

library(rvest)
library(readr)
library(dplyr)
library(tidyr)
library(stringr)
library(purrr)

# 1. Source -------------------------------------------------------------------
cdd_url <- paste0(
  "https://cdd.publicsafety.gc.ca/rslts-eng.aspx?cultureCode=en-Ca&boundingBox=",
  "&provinces=1,2,3,4,5,6,7,8,9,10,11,12,13",
  "&eventTypes=%27EP%27,%27IN%27,%27PA%27,%27AV%27,%27CE%27,%27DR%27,%27FL%27,",
  "%27GS%27,%27HE%27,%27HU%27,%27SO%27,%27SS%27,%27ST%27,%27TO%27,%27WF%27,",
  "%27SW%27,%27EQ%27,%27LS%27,%27TS%27,%27VO%27",
  "&eventStartDate=%2719000101%27,%2720261231%27",
  "&injured=&evacuated=&totalCost=&dead=&normalizedCostYear=1&dynamic=false"
)

# Saved copy of the results page (File > Save Page As, "Webpage, HTML only").
local_file <- file.path("data", "raw", "Canadian_Disaster_Database.htm")

# Manual province codes: CSV with columns event_id, province_codes (e.g. "ON;QC"), note.
# Ships with the National Capital Region tornado (2018), added manually in the workbook.
override_file <- file.path("data", "raw", "cdd_province_overrides.csv")

page <- tryCatch(
  read_html(cdd_url),
  error = function(e) {
    message("Live CDD page unavailable (", conditionMessage(e), "); using local copy.")
    if (!file.exists(local_file)) stop("Local copy not found at ", local_file)
    read_html(local_file, encoding = "UTF-8")
  }
)

results_table <- html_element(page, "table#gvResults")
if (is.na(results_table)) stop("Results table (#gvResults) not found on the CDD page.")

rows <- html_elements(results_table, "tbody tr")

# 2. Extract event records ----------------------------------------------------
cell_text <- function(row, i) html_text2(html_elements(row, "td")[[i]])

cdd_raw <- map_dfr(rows, function(row) {
  tds  <- html_elements(row, "td")
  href <- html_attr(html_element(tds[[3]], "a"), "href")
  tibble(
    event_id        = str_match(href, "eventId=(\\d+)")[, 2],
    event_type_full = str_squish(html_text2(tds[[2]])),
    place           = str_squish(html_text2(tds[[3]])),
    event_start     = str_squish(html_text2(tds[[4]])),
    fatalities      = str_squish(html_text2(tds[[5]])),
    injured         = str_squish(html_text2(tds[[6]])),
    evacuated       = str_squish(html_text2(tds[[7]])),
    cost_text       = str_squish(html_text2(tds[[8]]))
  )
})

required_cols <- c("event_id", "event_type_full", "place", "event_start", "cost_text")
missing_cols  <- required_cols[colSums(is.na(cdd_raw[required_cols])) == nrow(cdd_raw)]
if (length(missing_cols) > 0) {
  stop("CDD extract has no values for: ", paste(missing_cols, collapse = ", "))
}

# 3. Derive province codes from Place -----------------------------------------
# Rule used by the Excel workbook: a province/territory is assigned only when Place
# names it explicitly (full name or code). Regional terms (Prairies, Maritimes,
# Atlantic Canada) are ignored; places that name no province are excluded.
# Set use_place_fallback = TRUE to also match cities (Winnipeg -> MB) when no
# province is named, or map_regions = TRUE to expand regional terms.
use_place_fallback <- FALSE
map_regions        <- FALSE

# Event groups outside the workbook's 16 natural hazards.
exclude_event_groups <- c("Biological")

# Source typos and river/reserve names that contain a province name.
place_fixes <- c(
  "Prince Eward Island" = "Prince Edward Island",
  "Nove Scotia"         = "Nova Scotia",
  "Martime"             = "Maritime",
  "(Little|North|South) Saskatchewan" = "\\1 Sask-river"
)

province_names <- list(
  AB = "alberta",                BC = "british columbia",
  MB = "manitoba",               NB = "new brunswick",
  NL = "newfoundland|labrador",  NS = "nova scotia",
  NT = "northwest territories|n\\.w\\.t\\.", NU = "nunavut",
  ON = "ontario",                PE = "prince edward island|p\\.e\\.i\\.?",
  QC = "qu[eé]bec",              SK = "saskatchewan",
  YT = "yukon"
)

# Fallback only: used when Place names no province or code.
place_names <- list(
  AB = "calgary|edmonton|red deer|lethbridge|fort mcmurray|wood buffalo|medicine hat",
  BC = "vancouver|kelowna|kamloops|fraser valley|lower mainland|prince george",
  MB = "winnipeg|brandon",
  NB = "fredericton|moncton|miramichi",
  NL = "st\\.? john's",
  NS = "halifax|cape breton",
  NT = "yellowknife",
  NU = "iqaluit",
  ON = "toronto|ottawa|national capital region|hamilton|sudbury|thunder bay|kitchener|fort albany|kashechewan|kashcewan|pikangikum",
  PE = "charlottetown",
  QC = "montr[eé]al|saguenay|gatineau|national capital region|sherbrooke|trois-rivi[eè]res",
  SK = "regina|saskatoon",
  YT = "whitehorse"
)

region_patterns <- list(
  "AB;MB;SK"    = "\\bprairies? provinces?\\b|^(the )?prairies\\b|canadian prairies",
  "NB;NS;PE"    = "\\bmaritimes?\\b",
  "NB;NL;NS;PE" = "\\batlantic (canada|provinces)\\b"
)

broad_places <- "across canada|eastern canada|western canada|central canada|^canada$|nationwide"

code_regex <- "\\b(AB|BC|MB|NB|NL|NS|NT|NU|ON|PE|QC|SK|YT|PEI|NWT|NFLD|QUE|ONT|ALTA|SASK|MAN)\\b"
code_alias <- c(PEI = "PE", NWT = "NT", NFLD = "NL", QUE = "QC", ONT = "ON",
                ALTA = "AB", SASK = "SK", MAN = "MB")

match_list <- function(lower, patterns) {
  names(patterns)[map_lgl(patterns, ~ str_detect(lower, .x))]
}

derive_codes <- function(place) {
  if (is.na(place)) return(NA_character_)
  for (f in names(place_fixes)) place <- str_replace_all(place, f, place_fixes[[f]])
  lower <- str_to_lower(place)

  regions <- match_list(lower, region_patterns)

  abbr <- str_match_all(place, code_regex)[[1]][, 2]
  abbr <- ifelse(abbr %in% names(code_alias), code_alias[abbr], abbr)
  hits <- c(match_list(lower, province_names), abbr)
  if (map_regions) hits <- c(hits, unlist(str_split(regions, ";")))
  if (length(hits) == 0 && use_place_fallback && !str_detect(lower, broad_places)) {
    hits <- match_list(lower, place_names)
  }

  codes <- sort(unique(hits))
  if (length(codes) == 0) NA_character_ else paste(codes, collapse = ";")
}

cdd <- cdd_raw %>%
  mutate(
    event_type     = str_squish(str_remove(event_type_full, "^.*:")),
    event_group    = str_squish(str_extract(event_type_full, "^[^:]+")),
    event_date     = as.Date(event_start, format = "%B %d, %Y"),
    year           = as.integer(format(event_date, "%Y")),
    cost           = suppressWarnings(parse_number(na_if(cost_text, "Unknown"))),
    province_codes = map_chr(place, derive_codes)
  )

if (file.exists(override_file)) {
  overrides <- read_csv(override_file, col_types = cols(.default = col_character())) %>%
    select(event_id, province_codes)
  cdd <- cdd %>%
    left_join(overrides %>% rename(override_codes = province_codes), by = "event_id") %>%
    mutate(province_codes = coalesce(override_codes, province_codes)) %>%
    select(-override_codes)
  message("Applied province overrides: ", nrow(overrides))
}

cdd <- cdd %>%
  mutate(
    jurisdiction      = province_codes,
    jurisdiction_type = if_else(str_detect(jurisdiction, ";"),
                                "Multi-province", "Single province")
  )

# Excluded: no identifiable province/territory. Review and add to the override file if needed.
excluded <- cdd %>% filter(is.na(jurisdiction))
cdd_in   <- cdd %>%
  filter(!is.na(jurisdiction), !event_group %in% exclude_event_groups)

# Event types come from the data (16 natural hazards), not hard-coded.
event_types <- sort(unique(cdd_in$event_type))

# 4. Long-format tables -------------------------------------------------------
# Cost (workbook sheets "1. Provinces" and "2. Multi-Province"): each event's cost sits in
#   exactly one jurisdiction, single province (AB) or multi-province combination (AB;SK).
#   Reported in $ millions. Events with "Unknown" cost contribute 0.
# Frequency (workbook "1. Provinces" frequency columns): each event is counted once in
#   every province it names. Summed provincial
#   frequency can therefore exceed the number of distinct events.

cost_long <- cdd_in %>%
  group_by(jurisdiction, jurisdiction_type, event_type) %>%
  summarise(
    cost_millions    = sum(cost, na.rm = TRUE) / 1e6,
    events_with_cost = sum(!is.na(cost)),
    .groups = "drop"
  ) %>%
  complete(nesting(jurisdiction, jurisdiction_type), event_type = event_types,
           fill = list(cost_millions = 0, events_with_cost = 0L)) %>%
  arrange(jurisdiction, event_type)

freq_long <- cdd_in %>%
  separate_rows(jurisdiction, sep = ";") %>%
  count(jurisdiction, event_type, name = "frequency") %>%
  complete(jurisdiction, event_type = event_types, fill = list(frequency = 0L)) %>%
  arrange(jurisdiction, event_type)

# Attributed cost (workbook "3.Cost-Rank" Total Loss): each province receives its
# single-province cost plus the full cost of every multi-province event it is named in.
# Multi-province costs are therefore counted once per affected province; do not sum
# attributed cost across provinces as a national total.
cost_attributed_long <- cdd_in %>%
  separate_rows(jurisdiction, sep = ";") %>%
  group_by(jurisdiction, event_type) %>%
  summarise(cost_millions = sum(cost, na.rm = TRUE) / 1e6, .groups = "drop") %>%
  complete(jurisdiction, event_type = event_types, fill = list(cost_millions = 0)) %>%
  arrange(jurisdiction, event_type)

cost_attributed_summary <- cost_attributed_long %>%
  pivot_wider(names_from = event_type, values_from = cost_millions, values_fill = 0) %>%
  mutate(total_cost = rowSums(across(all_of(event_types)), na.rm = TRUE)) %>%
  arrange(jurisdiction)

# 5. Cost summary (wide) ------------------------------------------------------
cost_summary <- cost_long %>%
  select(jurisdiction, jurisdiction_type, event_type, cost_millions) %>%
  pivot_wider(names_from = event_type, values_from = cost_millions, values_fill = 0) %>%
  mutate(total_cost = rowSums(across(all_of(event_types)), na.rm = TRUE)) %>%
  arrange(jurisdiction_type, jurisdiction)

# 6. Frequency summary (wide) -------------------------------------------------
freq_summary <- freq_long %>%
  pivot_wider(names_from = event_type, values_from = frequency, values_fill = 0) %>%
  mutate(total_frequency = rowSums(across(all_of(event_types)), na.rm = TRUE)) %>%
  arrange(jurisdiction)

# 7. Combined province-by-event-type table (workbook "1. Provinces" layout) ----
combined_summary <- cost_summary %>%
  filter(jurisdiction_type == "Single province") %>%
  select(-jurisdiction_type) %>%
  full_join(freq_summary, by = "jurisdiction", suffix = c("_cost", "_frequency")) %>%
  arrange(jurisdiction)

# 8. Export prepared data for the Excel analysis ------------------------------
output_dir <- file.path("data", "processed")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

event_level <- cdd %>%
  select(event_id, event_group, event_type, place, province_codes, jurisdiction_type,
         event_date, year, fatalities, injured, evacuated, cost) %>%
  arrange(event_date)

write_csv(event_level,      file.path(output_dir, "CDD_Event_Level.csv"))
write_csv(cost_summary,     file.path(output_dir, "CDD_Province_Cost_Summary.csv"))
write_csv(freq_summary,     file.path(output_dir, "CDD_Province_Frequency_Summary.csv"))
write_csv(cost_long,        file.path(output_dir, "CDD_Province_Cost_Long.csv"))
write_csv(cost_attributed_summary,
          file.path(output_dir, "CDD_Province_Cost_Attributed_Summary.csv"))
write_csv(cost_attributed_long,
          file.path(output_dir, "CDD_Province_Cost_Attributed_Long.csv"))
write_csv(freq_long,        file.path(output_dir, "CDD_Province_Frequency_Long.csv"))
write_csv(combined_summary, file.path(output_dir, "CDD_Province_Cost_Frequency_Combined.csv"))
write_csv(excluded %>% select(event_id, event_type, place, event_date, cost),
          file.path(output_dir, "CDD_Excluded_Records.csv"))

# 9. Basic validation output --------------------------------------------------
message("Source rows: ", nrow(cdd_raw), " | Unique event IDs: ", n_distinct(cdd_raw$event_id))
message("Included rows: ", nrow(cdd_in), " | Excluded rows: ", nrow(excluded) + sum(cdd$event_group %in% exclude_event_groups & !is.na(cdd$jurisdiction)),
        " (excluded cost $M: ", round(sum(excluded$cost, na.rm = TRUE) / 1e6, 2), ")")
message("Single-province jurisdictions: ",
        sum(cost_summary$jurisdiction_type == "Single province"))
message("Multi-province jurisdictions: ",
        sum(cost_summary$jurisdiction_type == "Multi-province"))
message("Event types: ", length(event_types))
message("Total cost ($M): ", round(sum(cost_summary$total_cost), 2))
message("Distinct events: ", nrow(cdd_in),
        " | Summed provincial frequency: ", sum(freq_summary$total_frequency))
message("Events with cost: ", sum(!is.na(cdd_in$cost)))
message("Event years: ", paste(range(cdd$year, na.rm = TRUE), collapse = " to "))
message("Prepared CSV inputs for the final Excel workbook. No ranking was performed.")
