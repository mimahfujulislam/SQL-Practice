-- =============================================================================
-- I47 · Cancellation and Return Rates
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 20. Conditional Aggregation
-- Concepts   : AVG(CASE ...) for rates, conditional sums of money
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each channel, calculate the cancellation rate and return rate (as
--   % of orders, 1 decimal), and the merchandise value lost to returns.
--
-- Expected output
--   Columns: channel, orders, cancel_rate_pct, return_rate_pct,
--   returned_value. Sort by return_rate_pct descending.
-- =============================================================================

-- Approach
--   AVG(CASE WHEN cond THEN 1.0 ELSE 0 END) = share of rows meeting cond.
--   Order-level rates must be computed on ONE row per order, so the order
--   values are pre-aggregated in a CTE before the channel-level aggregation.

WITH order_values AS (
    SELECT
        o.order_id,
        o.channel,
        o.status,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_value
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    GROUP BY o.order_id, o.channel, o.status
)
SELECT
    channel,
    COUNT(*)                                                               AS orders,
    ROUND(AVG(CASE WHEN status = 'Cancelled' THEN 1.0 ELSE 0 END) * 100, 1) AS cancel_rate_pct,
    ROUND(AVG(CASE WHEN status = 'Returned'  THEN 1.0 ELSE 0 END) * 100, 1) AS return_rate_pct,
    ROUND(SUM(CASE WHEN status = 'Returned' THEN order_value ELSE 0 END), 2) AS returned_value
FROM order_values
GROUP BY channel
ORDER BY return_rate_pct DESC;
