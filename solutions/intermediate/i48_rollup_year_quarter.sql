-- =============================================================================
-- I48 · Revenue by Year and Quarter with Subtotals
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 21. Advanced GROUP BY (ROLLUP, CUBE, GROUPING SETS)
-- Concepts   : GROUP BY ROLLUP, GROUPING()
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Report net revenue by year and quarter, with a subtotal per year and
--   a grand total, using ROLLUP. Label subtotal rows clearly.
--
-- Expected output
--   Columns: year, quarter, net_revenue. Quarters, then the year
--   subtotal, then the grand total.
-- =============================================================================

-- Approach
--   ROLLUP(a, b) produces groups: (a, b), (a), and () — i.e. detail, subtotal, total.
--   In subtotal rows the rolled-up column is NULL. GROUPING(col) returns 1 for those
--   rows, which lets us label them reliably (a real NULL value would return 0).

WITH lines AS (
    SELECT
        EXTRACT(YEAR    FROM o.order_date)::int AS yr,
        EXTRACT(QUARTER FROM o.order_date)::int AS qtr,
        oi.quantity * oi.unit_price * (1 - oi.discount) AS line_revenue
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
)
SELECT
    CASE WHEN GROUPING(yr)  = 1 THEN 'All years'   ELSE yr::text        END AS year,
    CASE WHEN GROUPING(qtr) = 1 THEN 'Year total'  ELSE 'Q' || qtr      END AS quarter,
    ROUND(SUM(line_revenue), 2) AS net_revenue
FROM lines
GROUP BY ROLLUP (yr, qtr)
ORDER BY GROUPING(yr), yr, GROUPING(qtr), qtr;
