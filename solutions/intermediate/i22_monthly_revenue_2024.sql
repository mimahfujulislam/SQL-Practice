-- =============================================================================
-- I22 · Monthly Net Revenue for 2024
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 15. Common Table Expressions (CTEs)
-- Concepts   : WITH (CTE), DATE_TRUNC
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Using a CTE, produce a monthly report for 2024: month, number of
--   valid orders, net revenue, and average order value (2 decimals).
--
-- Expected output
--   Columns: month, orders, net_revenue, avg_order_value. 12 rows,
--   chronological.
-- =============================================================================

-- Approach
--   The CTE builds one row per order with its total (a named, reusable step).
--   The main query then aggregates orders by month.
--   Breaking a problem into named steps is the main benefit of CTEs: readability.

WITH order_totals AS (
    SELECT
        o.order_id,
        o.order_date,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_total
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
      AND o.order_date >= '2024-01-01'
      AND o.order_date <  '2025-01-01'
    GROUP BY o.order_id, o.order_date
)
SELECT
    TO_CHAR(DATE_TRUNC('month', order_date), 'YYYY-MM') AS month,
    COUNT(*)                     AS orders,
    ROUND(SUM(order_total), 2)   AS net_revenue,
    ROUND(AVG(order_total), 2)   AS avg_order_value
FROM order_totals
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY DATE_TRUNC('month', order_date);
