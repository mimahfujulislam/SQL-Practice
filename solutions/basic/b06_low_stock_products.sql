-- =============================================================================
-- B06 · Low Stock Alert
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 2. WHERE and Filtering Conditions
-- Concepts   : WHERE, comparison operators
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   The warehouse needs to reorder anything that is running low. Return
--   products with fewer than 20 units in stock.
--
-- Expected output
--   Columns: product_id, product_name, stock_quantity. Sort by
--   stock_quantity ascending, then product_id.
-- =============================================================================

-- Approach
--   WHERE keeps only the rows for which the condition is TRUE.
--   Note: discontinued products (stock 0) also appear here; B15 shows how to exclude them.

SELECT
    product_id,
    product_name,
    stock_quantity
FROM products
WHERE stock_quantity < 20
ORDER BY stock_quantity, product_id;
