-- =============================================================================
-- B34 · Promo Code Usage Rate
-- -----------------------------------------------------------------------------
-- Level      : Basic (Medium)
-- Topic      : 9. NULL Handling
-- Concepts   : NULLs in aggregates, NULLIF, safe division
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each channel, report the total number of orders, the number that
--   used a discount code, and the percentage that used one (1 decimal).
--
-- Expected output
--   Columns: channel, total_orders, orders_with_code, pct_with_code. Sort
--   by pct_with_code descending.
-- =============================================================================

-- Approach
--   COUNT(discount_code) skips NULLs, so it counts only orders that used a code.
--   NULLIF(x, 0) turns 0 into NULL; dividing by NULL gives NULL instead of a
--   'division by zero' error. Good habit for any ratio.

SELECT
    channel,
    COUNT(*)             AS total_orders,
    COUNT(discount_code) AS orders_with_code,
    ROUND(COUNT(discount_code) * 100.0 / NULLIF(COUNT(*), 0), 1) AS pct_with_code
FROM orders
GROUP BY channel
ORDER BY pct_with_code DESC;
