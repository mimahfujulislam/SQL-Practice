-- =============================================================================
-- I38 · Running Total and 3-Month Moving Average
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 18. Window Functions
-- Concepts   : SUM() OVER (ORDER BY ...), window frames (ROWS BETWEEN)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For 2024, show each month's net revenue, the year-to-date running
--   total, and a 3-month moving average (current month and the two before
--   it).
--
-- Expected output
--   Columns: month, net_revenue, ytd_revenue, moving_avg_3m. 12 rows.
-- =============================================================================

-- Approach
--   SUM(x) OVER (ORDER BY month) → running total (default frame: start .. current row).
--   ROWS BETWEEN 2 PRECEDING AND CURRENT ROW → a sliding window of 3 rows.
--   January and February average over fewer than 3 months (only what exists).

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS month_start,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount))  AS net_revenue
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
      AND o.order_date >= '2024-01-01'
      AND o.order_date <  '2025-01-01'
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT
    TO_CHAR(month_start, 'Mon YYYY')                              AS month,
    ROUND(net_revenue, 2)                                         AS net_revenue,
    ROUND(SUM(net_revenue) OVER (ORDER BY month_start), 2)        AS ytd_revenue,
    ROUND(AVG(net_revenue) OVER (ORDER BY month_start
                                 ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3m
FROM monthly
ORDER BY month_start;
