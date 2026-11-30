-- 03: report logic. Run after raw data is loaded.

-- Company-level rows, in dollars (x1000).
CREATE OR REPLACE VIEW osfi.v_pc3_company_rev AS
SELECT
    COALESCE(g.display_name, r.company)             AS company,
    COALESCE(g.parent_group, 'Independent / Other') AS parent_group,
    r.industry_group,
    r.dp_address,
    r.fiscal_year,
    r.measure_value * 1000                          AS value
FROM osfi.pc3_raw r
JOIN osfi.report_params p
  ON p.fiscal_year = r.fiscal_year AND p.dp_address = r.dp_address
LEFT JOIN osfi.group_map g
  ON g.osfi_name = r.company
WHERE r.company NOT LIKE 'Total %'
  AND NOT EXISTS (SELECT 1 FROM osfi.report_exclusions x
                  WHERE x.osfi_name = r.company AND x.dp_address = r.dp_address);

-- Final Excel layout: 2 header totals, blank, companies desc, grand total.
-- NOTE: "Total Foreign" here = sum of all company rows (matches your sheet's logic);
--       "Total Canadian" = OSFI's own Total Canadian row for P10600705.
CREATE OR REPLACE VIEW osfi.v_pc3_report AS
WITH yr AS (SELECT MIN(fiscal_year) AS y FROM osfi.report_params),
co AS (SELECT * FROM osfi.v_pc3_company_rev),
hdr AS (
    SELECT 1 AS sort_block, 1 AS sort_n,
           'Total Foreign Property & Casualty ' || (SELECT y FROM yr) AS company,
           'Independent / Other' AS parent_group,
           (SELECT SUM(value) FROM co) AS value
    UNION ALL
    SELECT 1, 2,
           'Total Canadian Property & Casualty ' || (SELECT y FROM yr),
           'Independent / Other',
           (SELECT measure_value * 1000 FROM osfi.pc3_raw
             WHERE company = 'Total Canadian Property & Casualty'
               AND dp_address = 'P10600705'
               AND fiscal_year = (SELECT y FROM yr))
)
SELECT sort_block, sort_n, company, parent_group, value FROM hdr
UNION ALL
SELECT 2, 0, NULL, NULL, NULL                                  -- blank spacer row
UNION ALL
SELECT 3, ROW_NUMBER() OVER (ORDER BY value DESC)::int, company, parent_group, value FROM co
UNION ALL
SELECT 4, 0, 'Total', NULL, (SELECT SUM(value) FROM hdr)
ORDER BY sort_block, sort_n;
