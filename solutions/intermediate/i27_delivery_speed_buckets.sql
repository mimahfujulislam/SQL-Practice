-- =============================================================================
-- I27 · Shipping Speed Analysis
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 16. CASE Expressions
-- Concepts   : CASE with date arithmetic
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For online orders (Web and Mobile) that have shipped, measure days
--   from order to shipment and bucket them: Next day (≤ 1), 2–3 days, 4–5
--   days, Over 5 days. Show the number of orders and percentage per
--   bucket.
--
-- Expected output
--   Columns: shipping_speed, orders, pct_of_orders. Sort from fastest to
--   slowest.
-- =============================================================================

-- Approach
--   shipped_date - order_date returns an integer (days) for DATE columns.
--   The bucket label and a numeric sort key are computed side by side in a CTE.
--   SUM(COUNT(*)) OVER () = grand total across all buckets (window over groups).

WITH shipped AS (
    SELECT
        shipped_date - order_date AS days_to_ship
    FROM orders
    WHERE channel IN ('Web', 'Mobile')
      AND shipped_date IS NOT NULL
),
bucketed AS (
    SELECT
        CASE
            WHEN days_to_ship <= 1 THEN 'Next day'
            WHEN days_to_ship <= 3 THEN '2-3 days'
            WHEN days_to_ship <= 5 THEN '4-5 days'
            ELSE 'Over 5 days'
        END AS shipping_speed,
        CASE
            WHEN days_to_ship <= 1 THEN 1
            WHEN days_to_ship <= 3 THEN 2
            WHEN days_to_ship <= 5 THEN 3
            ELSE 4
        END AS sort_key
    FROM shipped
)
SELECT
    shipping_speed,
    COUNT(*)                                             AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)  AS pct_of_orders
FROM bucketed
GROUP BY shipping_speed, sort_key
ORDER BY sort_key;
