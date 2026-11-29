-- =============================================================================
-- B16 · Customers in Commonwealth Markets
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 5. IN, BETWEEN, LIKE
-- Concepts   : IN
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   A partnership offer is launching in Canada, the UK and Australia.
--   Return all customers in those countries.
--
-- Expected output
--   Columns: customer_id, first_name, last_name, country. Sort by
--   country, then customer_id.
-- =============================================================================

-- Approach
--   col IN (a, b, c) is shorthand for col = a OR col = b OR col = c.

SELECT
    customer_id,
    first_name,
    last_name,
    country
FROM customers
WHERE country IN ('Canada', 'UK', 'Australia')
ORDER BY country, customer_id;
