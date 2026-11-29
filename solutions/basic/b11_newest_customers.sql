-- =============================================================================
-- B11 · 10 Most Recent Sign-ups
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 3. ORDER BY and LIMIT
-- Concepts   : ORDER BY date DESC, LIMIT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Marketing wants to send a welcome offer to the 10 most recently
--   signed-up customers.
--
-- Expected output
--   Columns: customer_id, first_name, last_name, signup_date. Newest
--   first; break ties by customer_id.
-- =============================================================================

-- Approach
--   Sorting a date column DESC puts the latest dates first.
--   A tie-breaker (customer_id) makes the result deterministic.

SELECT
    customer_id,
    first_name,
    last_name,
    signup_date
FROM customers
ORDER BY signup_date DESC, customer_id
LIMIT 10;
