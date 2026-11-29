-- =============================================================================
-- B32 · Fill In Missing Values
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 9. NULL Handling
-- Concepts   : COALESCE
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Produce a customer list where missing values are replaced with
--   readable text: phone → 'Not provided', loyalty_tier → 'Not enrolled',
--   state → 'N/A'. Only include customers from Germany.
--
-- Expected output
--   Columns: customer_id, full_name, phone, state, loyalty_tier. Sort by
--   customer_id.
-- =============================================================================

-- Approach
--   COALESCE(a, b, c) returns the first argument that is not NULL.

SELECT
    customer_id,
    first_name || ' ' || last_name         AS full_name,
    COALESCE(phone, 'Not provided')        AS phone,
    COALESCE(state, 'N/A')                 AS state,
    COALESCE(loyalty_tier, 'Not enrolled') AS loyalty_tier
FROM customers
WHERE country = 'Germany'
ORDER BY customer_id;
