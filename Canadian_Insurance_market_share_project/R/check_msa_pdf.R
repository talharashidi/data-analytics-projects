# Cross-check the ExtractTable export against the MSA PDFs themselves.
# Parses every PDF in data/msa/ (pdftools), matches rows by year + MSA code, and lists every cell that differs.
# Run from repo root:  Rscript R/check_msa_pdf.R [data/msa] [data/msa/msa_extracttable_export.tsv]

suppressPackageStartupMessages(library(pdftools))
source("R/msa_common.R")

args    <- commandArgs(trailingOnly = TRUE)
pdf_dir <- if (length(args) >= 1) args[1] else "data/msa"
exp_path <- if (length(args) >= 2) args[2] else "data/msa/msa_extracttable_export.tsv"
pdfs    <- list.files(pdf_dir, pattern = "\\.pdf$", full.names = TRUE, ignore.case = TRUE)
if (!length(pdfs)) stop("No PDFs in ", pdf_dir)

pdf <- do.call(rbind, lapply(pdfs, function(f) { d <- parse_msa_pdf(f); message(basename(f), ": ", d$year[1], " (", nrow(d) - 1, " companies)"); d }))
ext <- read_extracttable_export(exp_path)
ext <- ext[ext$year %in% pdf$year, ]

k <- function(d) paste(d$year, ifelse(d$is_total, "TOTAL", d$msa_code))
m <- merge(transform(ext, key = k(ext)), transform(pdf, key = k(pdf)), by = "key", suffixes = c("_export", "_pdf"), all = TRUE)

tol <- setNames(ifelse(msa_cols %in% money_cols, 1, ifelse(msa_cols %in% yoy_cols, 0.006, 0.06)), msa_cols)
diffs <- do.call(rbind, lapply(msa_cols, function(c) {
  a <- m[[paste0(c, "_export")]]; b <- m[[paste0(c, "_pdf")]]
  bad <- xor(is.na(a), is.na(b)) | (!is.na(a) & !is.na(b) & abs(a - b) > tol[[c]])
  if (!any(bad)) return(NULL)
  data.frame(key = m$key[bad], column = c, export = a[bad], pdf = b[bad])
}))
only <- m$key[is.na(m$company_export) | is.na(m$company_pdf)]

dir.create("output", showWarnings = FALSE)
write.csv(if (is.null(diffs)) data.frame() else diffs, "output/msa_pdf_check.csv", row.names = FALSE)
cat(sprintf("rows: export %d, pdf %d, unmatched %d\n", nrow(ext), nrow(pdf), length(only)))
if (length(only)) cat("unmatched:", head(only, 20), "\n")
if (is.null(diffs)) cat("All cells match.\n") else print(table(diffs$column, substr(diffs$key, 1, 4)))
cat("details: output/msa_pdf_check.csv\n")
