-- 11: MSA report view. Share = company DPW / Industry Total DPW for that year.
CREATE OR REPLACE VIEW msa.v_dpw_share AS
SELECT
    c.*,
    ROUND(c.dpw / NULLIF(t.dpw, 0), 6) AS dpw_share,
    CASE WHEN c.is_total THEN 0
         ELSE ROW_NUMBER() OVER (PARTITION BY c.year, c.is_total ORDER BY c.dpw DESC NULLS LAST)
    END::int AS dpw_rank
FROM msa.pc_year_end c
JOIN msa.pc_year_end t
  ON t.year = c.year AND t.is_total;
