-- =============================================================================
-- I36 · Month-over-Month Revenue Growth
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 18. Window Functions
-- Concepts   : LAG, percentage change
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For every month in the dataset, show net revenue, the previous
--   month's revenue, the change, and the % change. Also show revenue for
--   the same month a year earlier where available.
--
-- Expected output
--   Columns: month, net_revenue, prev_month_revenue, mom_change, mom_pct,
--   same_month_last_year. 24 rows, chronological.
-- =============================================================================

-- Approach
--   LAG(x, n) looks n rows back within the window order.
--   LAG(x, 1)  → previous month.  LAG(x, 12) → same month last year.
--   The first row has no previous row, so LAG returns NULL there.
--   Monthly totals are rounded in the CTE so the change column matches the displayed values.

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS month_start,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT
    TO_CHAR(month_start, 'YYYY-MM')                         AS month,
    net_revenue,
    LAG(net_revenue) OVER (ORDER BY month_start)               AS prev_month_revenue,
    net_revenue - LAG(net_revenue) OVER (ORDER BY month_start) AS mom_change,
    ROUND((net_revenue - LAG(net_revenue) OVER (ORDER BY month_start)) * 100
          / LAG(net_revenue) OVER (ORDER BY month_start), 1)             AS mom_pct,
    LAG(net_revenue, 12) OVER (ORDER BY month_start)                     AS same_month_last_year
FROM monthly
ORDER BY month_start;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   A named WINDOW clause avoids repeating OVER (ORDER BY month_start).
-- -----------------------------------------------------------------------------
WITH monthly AS (
    SELECT DATE_TRUNC('month', o.order_date)::date AS month_start,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS rev
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY 1
)
SELECT month_start, ROUND(rev, 2) AS net_revenue,
       ROUND((rev - LAG(rev) OVER w) * 100 / LAG(rev) OVER w, 1) AS mom_pct
FROM monthly
WINDOW w AS (ORDER BY month_start)
ORDER BY month_start;
