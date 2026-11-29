-- =============================================================================
-- B12 · Paginate the Product Catalog
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 3. ORDER BY and LIMIT
-- Concepts   : LIMIT + OFFSET (pagination)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   The website shows products alphabetically, 10 per page. Return the
--   products shown on page 3.
--
-- Expected output
--   Columns: product_id, product_name, unit_price. 10 rows, sorted by
--   product_name.
-- =============================================================================

-- Approach
--   Page n with page size s:  LIMIT s OFFSET (n - 1) * s.
--   Page 3 → skip 20 rows, take the next 10.
--   Large OFFSETs get slow on big tables; keyset pagination (alternative) scales better.

SELECT
    product_id,
    product_name,
    unit_price
FROM products
ORDER BY product_name
LIMIT 10 OFFSET 20;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Keyset pagination: remember the last name shown on page 2 and
--   continue after it. Replace the literal with the last product_name of
--   the previous page.
-- -----------------------------------------------------------------------------
SELECT product_id, product_name, unit_price
FROM products
WHERE product_name > 'Extra Virgin Olive Oil 1L'
ORDER BY product_name
LIMIT 10;
