-- =============================================================================
-- B17 · Mid-Range Products
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 5. IN, BETWEEN, LIKE
-- Concepts   : BETWEEN (numbers)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return products priced from 25 to 50 (inclusive).
--
-- Expected output
--   Columns: product_name, unit_price. Sort by unit_price, then
--   product_name.
-- =============================================================================

-- Approach
--   BETWEEN is inclusive on both ends: x BETWEEN 25 AND 50 means x >= 25 AND x <= 50.

SELECT
    product_name,
    unit_price
FROM products
WHERE unit_price BETWEEN 25 AND 50
ORDER BY unit_price, product_name;
