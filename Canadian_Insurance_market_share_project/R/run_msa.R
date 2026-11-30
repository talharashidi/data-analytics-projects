# MSA Year-End P&C -> Postgres -> Excel (all columns, per year)
# Input: ExtractTable export of the MSA PDFs (tab-separated). See README "MSA extraction".
# Run from repo root:  Rscript R/run_msa.R [data/msa/msa_extracttable_export.tsv] [output/msa_pc_by_year.xlsx]

suppressPackageStartupMessages({
  library(DBI)
  library(openxlsx)
})
if (!dir.exists("sql")) stop("Run from repo root (folder containing sql/ and R/).")
source("R/msa_common.R")

args     <- commandArgs(trailingOnly = TRUE)
in_path  <- if (length(args) >= 1) args[1] else "data/msa/msa_extracttable_export.tsv"
out_path <- if (length(args) >= 2) args[2] else "output/msa_pc_by_year.xlsx"
if (!file.exists(in_path)) stop("Export not found: ", in_path)
dir.create(dirname(out_path), showWarnings = FALSE, recursive = TRUE)

# ---- 1. read + clean ----
msa <- read_extracttable_export(in_path)
msa <- msa[!duplicated(paste(msa$year, ifelse(msa$is_total, "TOTAL", msa$msa_code))), ]

# 2016 has no MSA PDF; those rows were back-calculated from 2017 YoY % (e.g. NPW = 2017 NPW / 100%).
msa$is_derived <- msa$year == 2016
msa$notes <- ifelse(msa$is_derived, "Derived from 2017 YoY; no 2016 source PDF", NA_character_)

# ExtractTable dropped the 2018 'Combined Ratio Prior Yr' column. Prior yr = 2017 combined ratio, same code.
prev <- msa[, c("year", "msa_code", "combined_ratio")]; prev$year <- prev$year + 1
key  <- function(d) paste(d$year, ifelse(is.na(d$msa_code), "TOTAL", d$msa_code))
fill <- is.na(msa$combined_ratio_prior) & msa$year == 2018
msa$combined_ratio_prior[fill] <- prev$combined_ratio[match(key(msa[fill, ]), key(prev))]
msa$notes[fill & !is.na(msa$combined_ratio_prior)] <- "Combined ratio prior yr filled from 2017"

msa <- msa[, c("year", "msa_code", "company", "msa_group", msa_cols, "is_total", "is_derived", "notes")]

# ---- 2. load ----
con <- msa_connect()
on.exit(dbDisconnect(con), add = TRUE)
run_sql_file(con, "sql/10_msa_schema.sql")
dbWriteTable(con, c("msa", "pc_year_end"), msa, append = TRUE, row.names = FALSE)
run_sql_file(con, "sql/11_msa_views.sql")

# ---- 3. pull + checks ----
out_cols <- c("msa_code", "year", "company", "msa_group", "dpw", "dpw_share", msa_cols[-1], "notes")
rep <- dbGetQuery(con, paste0("SELECT ", paste(out_cols, collapse = ", "), " FROM msa.v_dpw_share
                               ORDER BY year DESC, dpw_rank"))
num <- setdiff(out_cols, c("msa_code", "year", "company", "msa_group", "notes"))
rep[num] <- lapply(rep[num], as.numeric)
print(dbGetQuery(con, "SELECT year, COUNT(*) - 1 AS companies, BOOL_OR(is_derived) AS derived
                       FROM msa.pc_year_end GROUP BY year ORDER BY year"))

# ---- 4. Excel: 'All years' + one sheet per year ----
names(rep) <- msa_labels[out_cols]
money <- createStyle(numFmt = "$#,##0;-$#,##0")
pct   <- createStyle(numFmt = "0.00%")
yoy   <- createStyle(numFmt = "0%")
dec   <- createStyle(numFmt = "0.0")
bold  <- createStyle(textDecoration = "bold")
idx   <- function(keys) match(msa_labels[keys], names(rep))
add_sheet <- function(wb, name, df) {
  addWorksheet(wb, name)
  writeData(wb, name, df)
  r <- 2:(nrow(df) + 1)
  addStyle(wb, name, money, rows = r, cols = idx(money_cols), gridExpand = TRUE)
  addStyle(wb, name, pct,   rows = r, cols = idx("dpw_share"))
  addStyle(wb, name, yoy,   rows = r, cols = idx(yoy_cols), gridExpand = TRUE)
  addStyle(wb, name, dec,   rows = r, cols = idx(ratio_cols), gridExpand = TRUE)
  addStyle(wb, name, bold,  rows = c(1, 1 + which(df$Company == "Industry Total")), cols = seq_along(df), gridExpand = TRUE)
  setColWidths(wb, name, cols = seq_along(df), widths = c(10, 6, 28, 16, rep(16, length(df) - 5), 40))
  freezePane(wb, name, firstActiveRow = 2, firstActiveCol = 4)
}
wb <- createWorkbook()
add_sheet(wb, "All years", rep)
for (y in sort(unique(rep$Year), decreasing = TRUE))
  add_sheet(wb, if (y == 2016) "2016 (derived)" else as.character(y), rep[rep$Year == y, ])
saveWorkbook(wb, out_path, overwrite = TRUE)
message("wrote ", out_path)
