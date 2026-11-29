-- =============================================================================
-- I25 · Average Order Value by Loyalty Tier vs Overall
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 15. Common Table Expressions (CTEs)
-- Concepts   : Multiple CTEs referencing each other
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Does the loyalty program bring bigger baskets? For each loyalty tier
--   ('Not enrolled' for NULL), show the number of valid orders, average
--   order value, and how that compares to the overall average order value
--   as a difference and as a percentage.
--
-- Expected output
--   Columns: loyalty_tier, orders, avg_order_value, overall_aov,
--   diff_vs_overall, pct_vs_overall. Sort by avg_order_value descending.
-- =============================================================================

-- Approach
--   CTE order_totals → one row per order (with tier attached).
--   CTE tier_stats   → aggregates order_totals per tier.
--   CTE overall      → a single-row CTE with the global average.
--   CROSS JOIN with a one-row CTE attaches that value to every row.

WITH order_totals AS (
    SELECT
        o.order_id,
        COALESCE(c.loyalty_tier, 'Not enrolled') AS loyalty_tier,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_total
    FROM orders      AS o
    JOIN customers   AS c  ON c.customer_id = o.customer_id
    JOIN order_items AS oi ON oi.order_id   = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.order_id, c.loyalty_tier
),
tier_stats AS (
    SELECT
        loyalty_tier,
        COUNT(*)         AS orders,
        AVG(order_total) AS avg_order_value
    FROM order_totals
    GROUP BY loyalty_tier
),
overall AS (
    SELECT AVG(order_total) AS overall_aov
    FROM order_totals
)
SELECT
    t.loyalty_tier,
    t.orders,
    ROUND(t.avg_order_value, 2)                                        AS avg_order_value,
    ROUND(ov.overall_aov, 2)                                           AS overall_aov,
    ROUND(t.avg_order_value - ov.overall_aov, 2)                       AS diff_vs_overall,
    ROUND((t.avg_order_value - ov.overall_aov) * 100 / ov.overall_aov, 1) AS pct_vs_overall
FROM tier_stats AS t
CROSS JOIN overall AS ov
ORDER BY t.avg_order_value DESC;
