-- =============================================================================
-- I46 · Year-over-Year Revenue by Category
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 20. Conditional Aggregation
-- Concepts   : SUM(...) FILTER for year columns, growth calculation
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each category show 2023 revenue, 2024 revenue, the absolute
--   change and the growth % (1 decimal), in a single query without joins
--   between years.
--
-- Expected output
--   Columns: category_name, revenue_2023, revenue_2024, change,
--   growth_pct. Sort by growth_pct descending.
-- =============================================================================

-- Approach
--   Each FILTER restricts the SUM to one year, giving side-by-side year columns.
--   The CTE avoids repeating the long expressions in the growth formula.
--   NULLIF guards against division by zero for a category with no 2023 sales.

WITH yearly AS (
    SELECT
        c.category_name,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) FILTER (WHERE o.order_date <  '2024-01-01') AS rev_2023,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) FILTER (WHERE o.order_date >= '2024-01-01') AS rev_2024
    FROM order_items AS oi
    JOIN orders      AS o ON o.order_id    = oi.order_id
    JOIN products    AS p ON p.product_id  = oi.product_id
    JOIN categories  AS c ON c.category_id = p.category_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY c.category_name
)
SELECT
    category_name,
    ROUND(rev_2023, 2)                                         AS revenue_2023,
    ROUND(rev_2024, 2)                                         AS revenue_2024,
    ROUND(rev_2024 - rev_2023, 2)                              AS change,
    ROUND((rev_2024 - rev_2023) * 100 / NULLIF(rev_2023, 0), 1) AS growth_pct
FROM yearly
ORDER BY growth_pct DESC;
