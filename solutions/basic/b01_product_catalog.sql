-- =============================================================================
-- B01 · Product Catalog
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 1. SELECT and DISTINCT
-- Concepts   : SELECT, column list
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   The merchandising team wants a simple product catalog. Return every
--   product's product_id, product_name, unit_price and stock_quantity.
--
-- Expected output
--   Columns: product_id, product_name, unit_price, stock_quantity. Sort
--   by product_id.
-- =============================================================================

-- Approach
--   Name the columns you need instead of using SELECT *.
--   Listing columns explicitly makes the query self-documenting and keeps it
--   working if new columns are added to the table later.

SELECT
    product_id,
    product_name,
    unit_price,
    stock_quantity
FROM products
ORDER BY product_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   SELECT * returns every column. Handy for exploring a table, but avoid
--   it in production queries and reports.
-- -----------------------------------------------------------------------------
SELECT *
FROM products
ORDER BY product_id;
