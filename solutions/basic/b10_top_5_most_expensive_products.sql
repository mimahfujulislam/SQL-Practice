-- =============================================================================
-- B10 · Top 5 Most Expensive Products
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 3. ORDER BY and LIMIT
-- Concepts   : ORDER BY + LIMIT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return the five products with the highest unit_price.
--
-- Expected output
--   Columns: product_name, unit_price. 5 rows, most expensive first.
-- =============================================================================

-- Approach
--   Sort first, then LIMIT takes the first N rows of the sorted result.
--   LIMIT without ORDER BY returns an arbitrary set of rows.

SELECT
    product_name,
    unit_price
FROM products
ORDER BY unit_price DESC, product_name
LIMIT 5;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   SQL-standard syntax, also supported by PostgreSQL, SQL Server and
--   Oracle.
-- -----------------------------------------------------------------------------
SELECT product_name, unit_price
FROM products
ORDER BY unit_price DESC, product_name
FETCH FIRST 5 ROWS ONLY;


-- -----------------------------------------------------------------------------
-- Alternative 2
--   FETCH ... WITH TIES also keeps rows tied with the 5th row's price.
-- -----------------------------------------------------------------------------
SELECT product_name, unit_price
FROM products
ORDER BY unit_price DESC
FETCH FIRST 5 ROWS WITH TIES;
