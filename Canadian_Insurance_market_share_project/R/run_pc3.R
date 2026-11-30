# PC3 -> Postgres -> Excel
# Run from repo root:  Rscript R/run_pc3.R [data/file.csv] [output/file.xlsx]
# DB creds: copy .Renviron.example -> .Renviron and fill in (same as pgAdmin connection)

suppressPackageStartupMessages({
  library(DBI)
  library(openxlsx)
})

if (file.exists(".Renviron")) readRenviron(".Renviron")
if (!dir.exists("sql")) stop("Run from repo root (folder containing sql/ and R/).")

args     <- commandArgs(trailingOnly = TRUE)
csv_path <- if (length(args) >= 1) args[1] else "data/property_and_casualty_companies_quarterly_pc3.csv"
out_path <- if (length(args) >= 2) args[2] else "output/pc3_insurance_revenue_2025.xlsx"
sql_dir  <- "sql"
if (!file.exists(csv_path)) stop("CSV not found: ", csv_path, " (put OSFI PC3 export in data/)")
dir.create(dirname(out_path), showWarnings = FALSE, recursive = TRUE)

# ---- connect (RPostgres preferred, RPostgreSQL fallback) ----
drv <- if (requireNamespace("RPostgres", quietly = TRUE)) RPostgres::Postgres() else RPostgreSQL::PostgreSQL()
con <- dbConnect(drv,
  host     = Sys.getenv("PGHOST", "localhost"),
  port     = as.integer(Sys.getenv("PGPORT", "5432")),
  dbname   = Sys.getenv("PGDATABASE", "postgres"),
  user     = Sys.getenv("PGUSER", "postgres"),
  password = Sys.getenv("PGPASSWORD", ""))
on.exit(dbDisconnect(con), add = TRUE)

run_sql_file <- function(f) {
  sql   <- paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  sql   <- gsub("--[^\n]*", "", sql)                       # strip comments
  stmts <- trimws(strsplit(sql, ";\\s*(\n|$)")[[1]])
  for (s in stmts[nzchar(stmts)]) dbExecute(con, s)
  message("ran ", basename(f))
}

# ---- 1. schema + mapping ----
run_sql_file(file.path(sql_dir, "01_schema.sql"))
run_sql_file(file.path(sql_dir, "02_group_map_seed.sql"))

# ---- 2. load raw CSV ----
raw <- read.csv(csv_path, check.names = FALSE, encoding = "UTF-8",
                colClasses = c("integer", "character", "integer", rep("character", 6), "numeric"))
names(raw) <- c("fiscal_year", "fiscal_quarter", "fi_id", "company", "industry_group",
                "return_code", "return_title", "dp_address", "dp_label", "measure_value")
raw <- raw[!is.na(raw$fiscal_year), ]                      # drop OSFI's blank label-only rows
dbWriteTable(con, c("osfi", "pc3_raw"), raw, append = TRUE, row.names = FALSE)
message("loaded ", nrow(raw), " rows")

# ---- 3. views + pull report ----
run_sql_file(file.path(sql_dir, "03_report_views.sql"))
rep <- dbGetQuery(con, "SELECT company AS \"Company\", parent_group AS \"Group\", value
                        FROM osfi.v_pc3_report")
rep$value <- as.numeric(rep$value)

# ---- 4. checks ----
co_rows <- rep[!is.na(rep$Company) & !grepl("^Total", rep$Company), ]
stopifnot(abs(sum(co_rows$value) - rep$value[1]) < 1)
unmapped <- dbGetQuery(con, "SELECT DISTINCT company FROM osfi.v_pc3_company_rev c
                             WHERE NOT EXISTS (SELECT 1 FROM osfi.group_map g WHERE g.display_name = c.company)")
if (nrow(unmapped)) warning("Unmapped companies (defaulted to Independent / Other): ",
                            paste(unmapped$company, collapse = "; "))
message(sprintf("%d company rows | grand total $%s", nrow(co_rows),
                format(rep$value[nrow(rep)], big.mark = ",", nsmall = 2)))

# ---- 5. Excel ----
wb <- createWorkbook()
addWorksheet(wb, "PC3 Ins Revenue")
writeData(wb, 1, rep)
addStyle(wb, 1, createStyle(numFmt = "$#,##0.00;-$#,##0.00"), rows = 2:(nrow(rep) + 1), cols = 3)
addStyle(wb, 1, createStyle(textDecoration = "bold"), rows = c(1, nrow(rep) + 1), cols = 1:3, gridExpand = TRUE)
setColWidths(wb, 1, cols = 1:3, widths = c(55, 45, 22))
saveWorkbook(wb, out_path, overwrite = TRUE)
message("wrote ", out_path)
