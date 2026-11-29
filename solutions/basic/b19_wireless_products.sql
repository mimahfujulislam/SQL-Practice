-- =============================================================================
-- B19 · Find Wireless Products
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 5. IN, BETWEEN, LIKE
-- Concepts   : LIKE, ILIKE, % wildcard
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   A customer searches the site for "wireless". Return every product
--   whose name contains that word, regardless of upper/lower case.
--
-- Expected output
--   Columns: product_id, product_name. Sort by product_id.
-- =============================================================================

-- Approach
--   % matches any sequence of characters (including none); _ matches exactly one.
--   LIKE is case-sensitive in PostgreSQL. ILIKE is the case-insensitive version.

SELECT
    product_id,
    product_name
FROM products
WHERE product_name ILIKE '%wireless%'
ORDER BY product_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Portable version (works in MySQL and others): lower-case both sides,
--   then LIKE.
-- -----------------------------------------------------------------------------
SELECT product_id, product_name
FROM products
WHERE LOWER(product_name) LIKE '%wireless%'
ORDER BY product_id;
