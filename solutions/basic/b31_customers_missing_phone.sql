-- =============================================================================
-- B31 · Customers Without a Phone Number
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 9. NULL Handling
-- Concepts   : IS NULL
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Support wants to collect missing phone numbers. Return customers
--   whose phone is missing.
--
-- Expected output
--   Columns: customer_id, first_name, last_name, email. Sort by
--   customer_id.
-- =============================================================================

-- Approach
--   NULL means 'unknown'. Any comparison with NULL (= NULL, <> NULL) is UNKNOWN, never TRUE,
--   so  WHERE phone = NULL  returns nothing. Always use IS NULL / IS NOT NULL.

SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE phone IS NULL
ORDER BY customer_id;
