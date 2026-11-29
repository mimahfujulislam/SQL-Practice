-- =============================================================================
-- I31 · Channel Revenue Report with a Total Row
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 17. UNION and UNION ALL
-- Concepts   : UNION ALL to append a summary row
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Show 2024 net revenue per sales channel, followed by a final 'TOTAL'
--   row with the overall figure.
--
-- Expected output
--   Columns: channel, orders, net_revenue. Channels by revenue
--   descending, TOTAL last.
-- =============================================================================

-- Approach
--   The CTE computes per-channel numbers once; the second SELECT sums them for the total.
--   A hidden sort_key column forces the TOTAL row to the bottom.
--   I48 shows the built-in way to do this: GROUP BY ROLLUP.

WITH channel_rev AS (
    SELECT
        o.channel,
        COUNT(DISTINCT o.order_id)        AS orders,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS net_revenue
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
      AND o.order_date >= '2024-01-01'
      AND o.order_date <  '2025-01-01'
    GROUP BY o.channel
)
SELECT channel, orders, net_revenue
FROM (
    SELECT channel, orders, ROUND(net_revenue, 2) AS net_revenue, 1 AS sort_key
    FROM channel_rev

    UNION ALL

    SELECT 'TOTAL', SUM(orders), ROUND(SUM(net_revenue), 2), 2
    FROM channel_rev
) AS report
ORDER BY sort_key, net_revenue DESC;
