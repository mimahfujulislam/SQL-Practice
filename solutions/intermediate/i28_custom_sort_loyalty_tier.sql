-- =============================================================================
-- I28 · Custom Sort Order for Loyalty Tiers
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 16. CASE Expressions
-- Concepts   : CASE in ORDER BY
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   List customers from Australia ordered by loyalty tier from most to
--   least valuable: Platinum, Gold, Silver, Bronze, then not enrolled
--   (NULL). Within a tier, sort by last name.
--
-- Expected output
--   Columns: customer_id, first_name, last_name, loyalty_tier. Custom
--   tier order.
-- =============================================================================

-- Approach
--   Alphabetical order (Bronze, Gold, Platinum, Silver) is meaningless for tiers.
--   A CASE expression in ORDER BY maps each value to a rank.

SELECT
    customer_id,
    first_name,
    last_name,
    loyalty_tier
FROM customers
WHERE country = 'Australia'
ORDER BY
    CASE loyalty_tier
        WHEN 'Platinum' THEN 1
        WHEN 'Gold'     THEN 2
        WHEN 'Silver'   THEN 3
        WHEN 'Bronze'   THEN 4
        ELSE 5
    END,
    last_name,
    customer_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   PostgreSQL array_position(): look up the tier's position in an
--   ordered array (NULL tiers sort last by default).
-- -----------------------------------------------------------------------------
SELECT customer_id, first_name, last_name, loyalty_tier
FROM customers
WHERE country = 'Australia'
ORDER BY array_position(ARRAY['Platinum','Gold','Silver','Bronze']::varchar[], loyalty_tier),
         last_name, customer_id;
