-- =============================================================================
-- B20 · Name and Email Patterns
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 5. IN, BETWEEN, LIKE
-- Concepts   : LIKE with prefix and suffix patterns
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return customers whose last name starts with "M" and whose email ends
--   with "@example.org".
--
-- Expected output
--   Columns: customer_id, first_name, last_name, email. Sort by
--   last_name, then customer_id.
-- =============================================================================

-- Approach
--   'M%'            → starts with M
--   '%@example.org' → ends with @example.org

SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE last_name LIKE 'M%'
  AND email LIKE '%@example.org'
ORDER BY last_name, customer_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   PostgreSQL also has starts_with() and the regex operator ~.
-- -----------------------------------------------------------------------------
SELECT customer_id, first_name, last_name, email
FROM customers
WHERE starts_with(last_name, 'M')
  AND email ~ '@example\.org$'
ORDER BY last_name, customer_id;
