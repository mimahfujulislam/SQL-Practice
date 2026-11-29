-- =============================================================================
-- I34 · Top 3 Best-Selling Products per Category (by Units)
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 18. Window Functions
-- Concepts   : ROW_NUMBER in a CTE, filtering on the window result (Top-N per group)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each category, return the top 3 products by units sold in 2024.
--
-- Expected output
--   Columns: category_name, position, product_name, units_sold. Up to 3
--   rows per category; sort by category_name, position.
-- =============================================================================

-- Approach
--   You cannot filter on a window function in WHERE (WHERE runs before windows).
--   So: compute ROW_NUMBER in a CTE, then filter WHERE position <= 3 outside it.
--   ROW_NUMBER guarantees exactly 3 rows; use RANK if tied products should all appear.

WITH product_units AS (
    SELECT
        c.category_name,
        p.product_name,
        SUM(oi.quantity) AS units_sold
    FROM order_items AS oi
    JOIN orders      AS o ON o.order_id    = oi.order_id
    JOIN products    AS p ON p.product_id  = oi.product_id
    JOIN categories  AS c ON c.category_id = p.category_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
      AND o.order_date >= '2024-01-01'
      AND o.order_date <  '2025-01-01'
    GROUP BY c.category_name, p.product_name
),
ranked AS (
    SELECT
        category_name,
        product_name,
        units_sold,
        ROW_NUMBER() OVER (PARTITION BY category_name
                           ORDER BY units_sold DESC, product_name) AS position
    FROM product_units
)
SELECT
    category_name,
    position,
    product_name,
    units_sold
FROM ranked
WHERE position <= 3
ORDER BY category_name, position;
