# Shared helpers for the MSA pipeline: column map, ExtractTable export reader, PDF parser, DB connect.
invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))

# Columns in every MSA year-end table, left to right after Company / Group.
msa_cols <- c("dpw", "dpw_yoy", "npw", "npw_yoy", "net_claims", "net_claims_yoy",
              "uw_income", "uw_income_yoy", "nii", "nii_yoy", "net_income", "net_income_yoy",
              "comp_income", "comp_income_yoy",
              "loss_ratio", "loss_ratio_prior", "combined_ratio", "combined_ratio_prior")
money_cols <- msa_cols[c(1, 3, 5, 7, 9, 11, 13)]
yoy_cols   <- paste0(money_cols, "_yoy")
ratio_cols <- msa_cols[15:18]
code_re    <- "^(?:PC[A-Z]|GRP)\\d{3}$"

msa_labels <- c(msa_code = "MSA Code", year = "Year", company = "Company", msa_group = "Group",
  dpw = "DPW", dpw_share = "DPW market share", dpw_yoy = "DPW YoY", npw = "NPW", npw_yoy = "NPW YoY",
  net_claims = "Net Claims Incurred", net_claims_yoy = "Net Claims YoY",
  uw_income = "U/W Income", uw_income_yoy = "U/W Income YoY",
  nii = "Net Investment Income", nii_yoy = "NII YoY", net_income = "Net Income", net_income_yoy = "Net Income YoY",
  comp_income = "Comp. Income", comp_income_yoy = "Comp. Income YoY",
  loss_ratio = "Net Loss Ratio", loss_ratio_prior = "Loss Ratio Prior Yr",
  combined_ratio = "Combined Ratio", combined_ratio_prior = "Combined Ratio Prior Yr", notes = "Notes")

# ---- ExtractTable export (tab-separated, Excel-formatted: "$1,234.00", "-$5.00", "$-", "14%") ----
clean_cell <- function(x) {
  x <- trimws(gsub("[$,]", "", x))
  x[x %in% c("-", "--")] <- "0"                    # Excel accounting zero ("$-")
  x[x %in% c("", "#DIV/0!", "n/a", "N/A")] <- NA
  suppressWarnings(as.numeric(sub("%$", "", x)))
}

read_extracttable_export <- function(path) {
  lines <- readLines(path, encoding = "UTF-8", warn = FALSE)
  h     <- grep("MSA Code", lines)[1]
  if (is.na(h)) stop("No 'MSA Code' header in ", path)
  lines[h] <- sub("^.*?(MSA Code)", "\\1", lines[h], perl = TRUE)
  lines <- lines[h:length(lines)]
  lines <- lines[nzchar(trimws(lines))]
  cells <- strsplit(lines[-1], "\t", fixed = TRUE)
  cells <- lapply(cells, function(r) c(r, rep("", 22 - length(r)))[1:22])
  m     <- do.call(rbind, cells)
  df    <- data.frame(msa_code = trimws(m[, 1]), year = as.integer(m[, 2]),
                      company = trimws(m[, 3]), msa_group = trimws(m[, 4]))
  for (i in seq_along(msa_cols)) df[[msa_cols[i]]] <- clean_cell(m[, 4 + i])
  df[money_cols] <- lapply(df[money_cols], `*`, 1000)          # $000s -> $
  df[yoy_cols]   <- lapply(df[yoy_cols], `/`, 100)             # 14 -> 0.14
  df$msa_code[df$msa_code == ""]   <- NA
  df$msa_group[df$msa_group == ""] <- NA
  df$company <- iconv(df$company, "UTF-8", "UTF-8", sub = "")
  df$company <- gsub("Ã©", "é", df$company, fixed = TRUE)   # "CrÃ©dito" -> "Crédito"
  df$company <- gsub("Ã¼", "ü", df$company, fixed = TRUE)   # "RÃ¼ck"    -> "Rück"
  df$is_total <- df$company == "Industry Total"
  df
}

# ---- PDF parser (cross-check only) ----
# Numbers are right-aligned and some cells are blank, so tokens are placed by x-position:
# on each page, rows with all 18 cells filled give each column's right edge; every other
# row's tokens go to the nearest edge.
minus  <- function(x) { for (ch in c("‐", "‑", "‒", "–", "−")) x <- gsub(ch, "-", x, fixed = TRUE); x }
num_re <- "^-?[0-9][0-9,]*(\\.[0-9]+)?%?$"

parse_msa_pdf <- function(f) {
  txt  <- minus(paste(pdftools::pdf_text(f), collapse = "\n"))
  year <- as.integer(regmatches(txt, regexpr("(?<=Year-End )20\\d{2}", txt, perl = TRUE)))
  if (!length(year)) stop("No 'Year-End YYYY' found in ", f)

  lines <- strsplit(txt, "\n")[[1]]
  hit   <- regmatches(lines, regexec("^\\s*((?:PC[A-Z]|GRP)\\d{3})\\s+(.+?)\\s{2,}-?[0-9]", lines, perl = TRUE))
  hit   <- do.call(rbind, hit[lengths(hit) == 3])
  hit   <- hit[!duplicated(hit[, 2]), , drop = FALSE]
  nm    <- strsplit(hit[, 3], "\\s{2,}")
  names_df <- data.frame(msa_code  = hit[, 2],
                         company   = trimws(vapply(nm, `[`, "", 1)),
                         msa_group = vapply(nm, function(p) if (length(p) > 1) trimws(p[2]) else NA_character_, ""))

  out <- list()
  for (pg in pdftools::pdf_data(f)) {
    if (!nrow(pg)) next
    pg$text <- minus(pg$text); pg$r <- pg$x + pg$width
    starts <- pg[grepl(code_re, pg$text, perl = TRUE) | pg$text == "Industry", ]
    if (!nrow(starts)) next
    rows <- lapply(seq_len(nrow(starts)), function(i) {
      w <- pg[abs(pg$y - starts$y[i]) <= 2 & pg$x > starts$x[i], ]
      if (starts$text[i] == "Industry" && !any(w$text == "Total")) return(NULL)
      w <- w[grepl(num_re, w$text), ]
      list(key = if (starts$text[i] == "Industry") "TOTAL" else starts$text[i], w = w[order(w$x), ])
    })
    rows <- Filter(Negate(is.null), rows)
    full <- Filter(function(r) nrow(r$w) == 18, rows)
    if (!length(full)) next
    edges <- apply(do.call(rbind, lapply(full, function(r) r$w$r)), 2, median)
    for (r in rows) {
      v <- setNames(rep(NA_character_, 18), msa_cols)
      for (k in seq_len(nrow(r$w))) v[which.min(abs(edges - r$w$r[k]))] <- r$w$text[k]
      out[[length(out) + 1]] <- data.frame(msa_code = r$key, t(v), check.names = FALSE)
    }
  }
  vals <- do.call(rbind, out)
  vals <- vals[!duplicated(vals$msa_code), ]
  vals[msa_cols]   <- lapply(vals[msa_cols], function(x) as.numeric(gsub("[,%]", "", x)))
  vals[money_cols] <- lapply(vals[money_cols], `*`, 1000)
  vals[yoy_cols]   <- lapply(vals[yoy_cols], `/`, 100)

  df  <- merge(names_df, vals, by = "msa_code", all.y = TRUE)
  tot <- df$msa_code == "TOTAL"
  df$company[tot] <- "Industry Total"; df$msa_code[tot] <- NA
  df$is_total <- tot
  df$year <- year
  df[, c("year", "msa_code", "company", "msa_group", msa_cols, "is_total")]
}

# ---- DB ----
msa_connect <- function() {
  if (file.exists(".Renviron")) readRenviron(".Renviron")
  drv <- if (requireNamespace("RPostgres", quietly = TRUE)) RPostgres::Postgres() else RPostgreSQL::PostgreSQL()
  DBI::dbConnect(drv,
    host     = Sys.getenv("PGHOST", "localhost"),
    port     = as.integer(Sys.getenv("PGPORT", "5432")),
    dbname   = Sys.getenv("PGDATABASE", "postgres"),
    user     = Sys.getenv("PGUSER", "postgres"),
    password = Sys.getenv("PGPASSWORD", ""))
}

run_sql_file <- function(con, f) {
  sql   <- gsub("--[^\n]*", "", paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n"))
  stmts <- trimws(strsplit(sql, ";\\s*(\n|$)")[[1]])
  for (s in stmts[nzchar(stmts)]) DBI::dbExecute(con, s)
}
