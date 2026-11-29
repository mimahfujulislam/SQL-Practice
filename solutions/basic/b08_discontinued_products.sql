-- =============================================================================
-- B08 · Discontinued Products
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 2. WHERE and Filtering Conditions
-- Concepts   : Filtering on a BOOLEAN column
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   List all products that have been discontinued, with their category
--   and launch date.
--
-- Expected output
--   Columns: product_id, product_name, category_id, launch_date. Sort by
--   product_id.
-- =============================================================================

-- Approach
--   A BOOLEAN column can be used directly as a condition.
--   WHERE is_discontinued  is the same as  WHERE is_discontinued = TRUE.

SELECT
    product_id,
    product_name,
    category_id,
    launch_date
FROM products
WHERE is_discontinued
ORDER BY product_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Explicit comparison (more readable for beginners, and portable to
--   MySQL).
-- -----------------------------------------------------------------------------
SELECT product_id, product_name, category_id, launch_date
FROM products
WHERE is_discontinued = TRUE
ORDER BY product_id;
