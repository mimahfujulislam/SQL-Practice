-- =============================================================================
-- I13 · Products Priced Above Average
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 13. Subqueries
-- Concepts   : Scalar subquery in WHERE
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return products whose price is above the average price of all
--   products, and show the average next to each row for comparison.
--
-- Expected output
--   Columns: product_name, unit_price, avg_price (2 decimals). Sort by
--   unit_price descending.
-- =============================================================================

-- Approach
--   A scalar subquery returns exactly one value and can be used anywhere a value can.
--   You cannot write WHERE unit_price > AVG(unit_price) directly: aggregates are not
--   allowed in WHERE.

SELECT
    product_name,
    unit_price,
    (SELECT ROUND(AVG(unit_price), 2) FROM products) AS avg_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;
