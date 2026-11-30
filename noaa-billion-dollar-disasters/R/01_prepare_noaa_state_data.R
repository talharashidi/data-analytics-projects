# NOAA U.S. Billion-Dollar Disasters: state-level cost and frequency preparation
# Source: NOAA/NCEI state-level CSV downloads
# Purpose: reproduce the upstream state-by-peril aggregation used by the Excel workbook.
# Note: Excel ranking, percentage contribution calculations, dashboard formatting,
# and charts remain downstream Excel tasks; this script does not rank jurisdictions.

# Packages --------------------------------------------------------------------
required_packages <- c("readr", "dplyr", "tidyr")

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]

if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

library(readr)
library(dplyr)
library(tidyr)

# 1. Source URLs ---------------------------------------------------------------
cost_url <- "https://www.ncei.noaa.gov/access/billions/state-cost-data.csv"
freq_url <- "https://www.ncei.noaa.gov/access/billions/state-freq-data.csv"

# NOAA CSVs contain a descriptive first row; row 2 contains the column headers.
cost_raw <- read_csv(cost_url, skip = 1, show_col_types = FALSE)
freq_raw <- read_csv(freq_url, skip = 1, show_col_types = FALSE)

# 2. Define and validate the seven peril columns -------------------------------
event_types <- c(
  "drought",
  "flooding",
  "freeze",
  "severe storm",
  "tropical cyclone",
  "wildfire",
  "winter storm"
)

required_cost_cols <- c("state", event_types)
required_freq_cols <- c("year", "state", event_types)

missing_cost <- setdiff(required_cost_cols, names(cost_raw))
missing_freq <- setdiff(required_freq_cols, names(freq_raw))

if (length(missing_cost) > 0) {
  stop("Cost source is missing expected columns: ",
       paste(missing_cost, collapse = ", "))
}

if (length(missing_freq) > 0) {
  stop("Frequency source is missing expected columns: ",
       paste(missing_freq, collapse = ", "))
}

# 3. Cost preparation ----------------------------------------------------------
# The NOAA cost file already reports cumulative 1980-2024 cost by state and peril.
# Values are retained in the source's reported units ($ millions, CPI-adjusted).
# No year aggregation is required for this file.

cost_summary <- cost_raw %>%
  select(state, all_of(event_types)) %>%
  mutate(
    state = as.character(state),
    across(all_of(event_types), as.numeric)
  ) %>%
  group_by(state) %>%
  summarise(
    across(all_of(event_types), ~ sum(.x, na.rm = TRUE)),
    .groups = "drop"
  ) %>%
  mutate(
    total_cost = rowSums(across(all_of(event_types)), na.rm = TRUE)
  ) %>%
  arrange(state)

# 4. Frequency preparation -----------------------------------------------------
# Frequency is supplied as annual state-by-peril records.
# Sum across years within each state; do not include `year` in the sum.

freq_summary <- freq_raw %>%
  select(state, all_of(event_types)) %>%
  mutate(
    state = as.character(state),
    across(all_of(event_types), as.numeric)
  ) %>%
  group_by(state) %>%
  summarise(
    across(all_of(event_types), ~ sum(.x, na.rm = TRUE)),
    .groups = "drop"
  ) %>%
  mutate(
    total_frequency = rowSums(across(all_of(event_types)), na.rm = TRUE)
  ) %>%
  arrange(state)

# 5. Long-format tables --------------------------------------------------------
# These tables are useful for pivot tables, charting, and further Excel analysis.

cost_long <- cost_summary %>%
  select(state, all_of(event_types)) %>%
  pivot_longer(
    cols = all_of(event_types),
    names_to = "event_type",
    values_to = "cost_millions"
  )

freq_long <- freq_summary %>%
  select(state, all_of(event_types)) %>%
  pivot_longer(
    cols = all_of(event_types),
    names_to = "event_type",
    values_to = "frequency"
  )

# 6. Combined state-by-peril table ---------------------------------------------
# Join cost and frequency summaries by state. Cost and frequency remain separate
# measures and retain their original units.

combined_summary <- cost_summary %>%
  full_join(freq_summary, by = "state", suffix = c("_cost", "_frequency")) %>%
  arrange(state)

# 7. Export prepared data for the Excel analysis ------------------------------
output_dir <- file.path("data", "processed")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

write_csv(cost_summary, file.path(output_dir, "NOAA_State_Cost_Summary.csv"))
write_csv(freq_summary, file.path(output_dir, "NOAA_State_Frequency_Summary.csv"))
write_csv(cost_long, file.path(output_dir, "NOAA_State_Cost_Long.csv"))
write_csv(freq_long, file.path(output_dir, "NOAA_State_Frequency_Long.csv"))
write_csv(combined_summary, file.path(output_dir, "NOAA_State_Cost_Frequency_Combined.csv"))


# 8. Basic validation output ---------------------------------------------------
message("Cost source rows: ", nrow(cost_raw))
message("Frequency source rows: ", nrow(freq_raw))
message("Cost jurisdictions: ", nrow(cost_summary))
message("Frequency jurisdictions: ", nrow(freq_summary))
message("Event types: ", length(event_types))
message(
  "Frequency years: ",
  paste(range(freq_raw$year, na.rm = TRUE), collapse = " to ")
)
message("Prepared CSV inputs for the final Excel workbook. No ranking was performed.")
