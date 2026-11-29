-- =============================================================================
-- B21 · Product Price Statistics
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 6. Aggregate Functions
-- Concepts   : COUNT, MIN, MAX, AVG
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Give a one-row summary of the product catalog: number of products,
--   cheapest price, most expensive price, and average price (rounded to 2
--   decimals).
--
-- Expected output
--   Columns: product_count, min_price, max_price, avg_price. One row.
-- =============================================================================

-- Approach
--   Aggregate functions collapse many rows into a single value.
--   With no GROUP BY, the whole table is one group → one result row.

SELECT
    COUNT(*)                  AS product_count,
    MIN(unit_price)           AS min_price,
    MAX(unit_price)           AS max_price,
    ROUND(AVG(unit_price), 2) AS avg_price
FROM products;
