-- =============================================================================
-- I18 · Most Expensive Product in Each Category
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 14. Correlated Subqueries
-- Concepts   : Correlated subquery in WHERE
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each category, return the product(s) with the highest price in
--   that category.
--
-- Expected output
--   Columns: category_id, product_name, unit_price. Sort by category_id.
-- =============================================================================

-- Approach
--   The inner query references p.category_id from the outer query, so it is
--   re-evaluated for every outer row: 'the max price in THIS product's category'.
--   If two products tie for the top price, both are returned.

SELECT
    p.category_id,
    p.product_name,
    p.unit_price
FROM products AS p
WHERE p.unit_price = (
    SELECT MAX(p2.unit_price)
    FROM products AS p2
    WHERE p2.category_id = p.category_id
)
ORDER BY p.category_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   PostgreSQL-specific DISTINCT ON: keeps the first row per category
--   after sorting (exactly one row per category, ties broken by name).
-- -----------------------------------------------------------------------------
SELECT DISTINCT ON (category_id)
       category_id, product_name, unit_price
FROM products
ORDER BY category_id, unit_price DESC, product_name;


-- -----------------------------------------------------------------------------
-- Note
--   Window-function version: see I34.
-- -----------------------------------------------------------------------------
