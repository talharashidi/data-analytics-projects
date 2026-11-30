-- 10: MSA Research Summarized Year-End P&C tables. Safe to re-run.
-- Source: MSA PDFs, extracted to a table with ExtractTable (https://extracttable.com/).
CREATE SCHEMA IF NOT EXISTS msa;

-- One row per company (or Industry Total) per year.
-- Money in dollars (MSA $000s x 1000). YoY as fraction (0.14 = 14%). Ratios in points (54.06).
DROP TABLE IF EXISTS msa.pc_year_end CASCADE;
CREATE TABLE msa.pc_year_end (
    year                  integer NOT NULL,
    msa_code              text,             -- NULL for Industry Total; GRPxxx = group consolidation
    company               text    NOT NULL, -- MSA truncates names at 25 chars
    msa_group             text,
    dpw                   numeric,          -- Direct Premiums Written
    dpw_yoy               numeric,
    npw                   numeric,          -- Net Premiums Written
    npw_yoy               numeric,
    net_claims            numeric,          -- Net Claims Incurred
    net_claims_yoy        numeric,
    uw_income             numeric,          -- Underwriting Income
    uw_income_yoy         numeric,
    nii                   numeric,          -- Net Investment Income
    nii_yoy               numeric,
    net_income            numeric,
    net_income_yoy        numeric,
    comp_income           numeric,          -- Comprehensive Income
    comp_income_yoy       numeric,
    loss_ratio            numeric,
    loss_ratio_prior      numeric,
    combined_ratio        numeric,
    combined_ratio_prior  numeric,
    is_total              boolean NOT NULL DEFAULT false,
    is_derived            boolean NOT NULL DEFAULT false, -- no source PDF (2016: back-calculated from 2017 YoY)
    notes                 text
);
CREATE UNIQUE INDEX pc_year_end_uq ON msa.pc_year_end (year, COALESCE(msa_code, 'TOTAL'));
