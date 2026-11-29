-- =============================================================================
-- B15 · Active Products Outside Electronics
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 4. AND, OR, NOT
-- Concepts   : NOT, <>
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return products that are not discontinued and are not in the
--   Electronics category (category_id = 1).
--
-- Expected output
--   Columns: product_id, product_name, category_id. Sort by category_id,
--   then product_id.
-- =============================================================================

-- Approach
--   NOT negates a condition. <> (or !=) means 'not equal'.

SELECT
    product_id,
    product_name,
    category_id
FROM products
WHERE NOT is_discontinued
  AND category_id <> 1
ORDER BY category_id, product_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Same logic written with NOT around a combined condition (De Morgan's
--   law).
-- -----------------------------------------------------------------------------
SELECT product_id, product_name, category_id
FROM products
WHERE NOT (is_discontinued OR category_id = 1)
ORDER BY category_id, product_id;
