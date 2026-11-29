-- =============================================================================
-- I21 · Products Priced Above Their Category Average
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 14. Correlated Subqueries
-- Concepts   : Correlated subquery comparing to a group average
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return products that are more expensive than the average price of
--   their own category, with that category average and how far above it
--   the product is.
--
-- Expected output
--   Columns: product_name, category_id, unit_price, category_avg,
--   above_avg_by. Sort by category_id, then above_avg_by descending.
-- =============================================================================

-- Approach
--   Compare to I13: there the benchmark was the global average; here it is
--   recalculated per category for each outer row.

SELECT
    p.product_name,
    p.category_id,
    p.unit_price,
    ROUND(cat.avg_price, 2)                AS category_avg,
    ROUND(p.unit_price - cat.avg_price, 2) AS above_avg_by
FROM products AS p
CROSS JOIN LATERAL (
    SELECT AVG(p2.unit_price) AS avg_price
    FROM products AS p2
    WHERE p2.category_id = p.category_id
) AS cat
WHERE p.unit_price > cat.avg_price
ORDER BY p.category_id, above_avg_by DESC;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Classic correlated subquery in WHERE (what most textbooks show). It
--   cannot return the average as a column without repeating the subquery,
--   which is why the main solution uses LATERAL.
-- -----------------------------------------------------------------------------
SELECT p.product_name, p.category_id, p.unit_price
FROM products p
WHERE p.unit_price > (
    SELECT AVG(p2.unit_price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY p.category_id, p.unit_price DESC;


-- -----------------------------------------------------------------------------
-- Alternative 2
--   Window function: AVG(...) OVER (PARTITION BY category_id).
-- -----------------------------------------------------------------------------
SELECT product_name, category_id, unit_price, ROUND(category_avg, 2) AS category_avg,
       ROUND(unit_price - category_avg, 2) AS above_avg_by
FROM (
    SELECT p.*, AVG(unit_price) OVER (PARTITION BY category_id) AS category_avg
    FROM products p
) t
WHERE unit_price > category_avg
ORDER BY category_id, above_avg_by DESC;
