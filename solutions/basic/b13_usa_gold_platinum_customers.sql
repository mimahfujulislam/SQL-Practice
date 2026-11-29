-- =============================================================================
-- B13 · Top-Tier Customers in the USA
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 4. AND, OR, NOT
-- Concepts   : AND, OR, parentheses / operator precedence
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Find customers who live in the USA and are in the Gold or Platinum
--   loyalty tier.
--
-- Expected output
--   Columns: customer_id, first_name, last_name, city, loyalty_tier. Sort
--   by loyalty_tier, then customer_id.
-- =============================================================================

-- Approach
--   AND is evaluated before OR. Without parentheses,
--      country = 'USA' AND loyalty_tier = 'Gold' OR loyalty_tier = 'Platinum'
--   would also return Platinum customers from every other country.

SELECT
    customer_id,
    first_name,
    last_name,
    city,
    loyalty_tier
FROM customers
WHERE country = 'USA'
  AND (loyalty_tier = 'Gold' OR loyalty_tier = 'Platinum')
ORDER BY loyalty_tier, customer_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   IN is a shorter way to write several OR conditions on one column (see
--   B16).
-- -----------------------------------------------------------------------------
SELECT customer_id, first_name, last_name, city, loyalty_tier
FROM customers
WHERE country = 'USA'
  AND loyalty_tier IN ('Gold', 'Platinum')
ORDER BY loyalty_tier, customer_id;
