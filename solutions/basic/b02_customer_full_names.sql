-- =============================================================================
-- B02 · Customer Directory with Full Names
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 1. SELECT and DISTINCT
-- Concepts   : Column aliases, string concatenation (||)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Customer support needs a directory. Return each customer's
--   customer_id, a single full_name column (first name, a space, last
--   name), their email and country.
--
-- Expected output
--   Columns: customer_id, full_name, email, country. Sort by customer_id.
-- =============================================================================

-- Approach
--   || is the standard SQL string concatenation operator.
--   AS gives the computed column a readable name (an alias).

SELECT
    customer_id,
    first_name || ' ' || last_name AS full_name,
    email,
    country
FROM customers
ORDER BY customer_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   CONCAT() does the same and treats NULL as an empty string (|| returns
--   NULL if any part is NULL).
-- -----------------------------------------------------------------------------
SELECT
    customer_id,
    CONCAT(first_name, ' ', last_name) AS full_name,
    email,
    country
FROM customers
ORDER BY customer_id;
