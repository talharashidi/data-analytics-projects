-- 01: schema + tables. Run once (safe to re-run).
CREATE SCHEMA IF NOT EXISTS osfi;

DROP TABLE IF EXISTS osfi.pc3_raw CASCADE;
CREATE TABLE osfi.pc3_raw (
    fiscal_year     integer,
    fiscal_quarter  text,
    fi_id           integer,
    company         text,      -- "Total P&C Companies/FIs"
    industry_group  text,      -- Canadian / Foreign Property & Casualty
    return_code     text,      -- PC3
    return_title    text,
    dp_address      text,      -- e.g. P10600705
    dp_label        text,
    measure_value   numeric    -- OSFI reports in $000s
);

CREATE TABLE IF NOT EXISTS osfi.group_map (
    osfi_name     text PRIMARY KEY,
    display_name  text NOT NULL,
    parent_group  text NOT NULL
);

-- Params: change year / datapoints here, not in the view.
DROP TABLE IF EXISTS osfi.report_params CASCADE;
CREATE TABLE osfi.report_params (
    fiscal_year  integer NOT NULL,
    dp_address   text    NOT NULL,
    note         text
);
INSERT INTO osfi.report_params VALUES
  (2025, 'P10600705', 'OPERATIONS: Insurance Revenue, Current Year (all filers)'),
  (2025, 'P10607505', 'FOREIGN INSURERS ONLY: Insurance Revenue, Current Year');

-- Rows to drop (bad units etc.). Sompo foreign-only = 2.56T, looks like yen not CAD $000.
DROP TABLE IF EXISTS osfi.report_exclusions CASCADE;
CREATE TABLE osfi.report_exclusions (
    osfi_name   text,
    dp_address  text,
    reason      text
);
INSERT INTO osfi.report_exclusions VALUES
  ('Sompo Japan Insurance Inc.', 'P10607505', 'Value 2.56T - unit error (likely JPY)');
