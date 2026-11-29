-- =============================================================================
-- B09 · Products Sorted by Category and Price
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 3. ORDER BY and LIMIT
-- Concepts   : ORDER BY multiple columns, ASC/DESC
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return all products ordered by category_id (ascending) and, within
--   each category, from the most expensive to the cheapest.
--
-- Expected output
--   Columns: category_id, product_name, unit_price. Sort by category_id
--   ASC, unit_price DESC, then product_name.
-- =============================================================================

-- Approach
--   Each ORDER BY column has its own direction. ASC is the default.
--   Rows are sorted by the first column; ties are broken by the next one.

SELECT
    category_id,
    product_name,
    unit_price
FROM products
ORDER BY category_id ASC, unit_price DESC, product_name;
