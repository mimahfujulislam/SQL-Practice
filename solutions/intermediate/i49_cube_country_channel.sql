-- =============================================================================
-- I49 · Revenue Cube: Country × Channel
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 21. Advanced GROUP BY (ROLLUP, CUBE, GROUPING SETS)
-- Concepts   : GROUP BY CUBE
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Using CUBE, produce 2024 net revenue for every combination of
--   shipping country and channel, plus totals per country, totals per
--   channel and a grand total.
--
-- Expected output
--   Columns: country, channel, net_revenue. Use 'All countries' / 'All
--   channels' labels.
-- =============================================================================

-- Approach
--   CUBE(a, b) = every combination: (a, b), (a), (b), ().
--   With 6 countries and 3 channels that is 18 + 6 + 3 + 1 = 28 rows.
--   ROLLUP is hierarchical (subtotals for a only); CUBE gives subtotals for both.

SELECT
    CASE WHEN GROUPING(o.shipping_country) = 1 THEN 'All countries' ELSE o.shipping_country END AS country,
    CASE WHEN GROUPING(o.channel)          = 1 THEN 'All channels'  ELSE o.channel          END AS channel,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue
FROM orders      AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
  AND o.order_date >= '2024-01-01'
  AND o.order_date <  '2025-01-01'
GROUP BY CUBE (o.shipping_country, o.channel)
ORDER BY GROUPING(o.shipping_country), o.shipping_country,
         GROUPING(o.channel), o.channel;
