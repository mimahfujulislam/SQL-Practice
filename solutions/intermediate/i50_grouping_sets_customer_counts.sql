-- =============================================================================
-- I50 · Customer Counts with GROUPING SETS
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 21. Advanced GROUP BY (ROLLUP, CUBE, GROUPING SETS)
-- Concepts   : GROUPING SETS, GROUPING()
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   In a single query, count customers by country, by loyalty tier, by
--   gender and overall — four independent breakdowns stacked in one
--   result with a column identifying the breakdown.
--
-- Expected output
--   Columns: breakdown, value, customers. Sort by breakdown, then
--   customers descending.
-- =============================================================================

-- Approach
--   GROUPING SETS ((a), (b), (c), ()) runs several GROUP BYs and UNIONs them —
--   but in a single scan of the table.
--   GROUPING() tells us which set each row belongs to.
--   loyalty_tier and gender contain real NULLs; COALESCE labels them, while GROUPING()
--   still correctly distinguishes them from subtotal NULLs.

SELECT
    CASE
        WHEN GROUPING(country)      = 0 THEN 'Country'
        WHEN GROUPING(loyalty_tier) = 0 THEN 'Loyalty tier'
        WHEN GROUPING(gender)       = 0 THEN 'Gender'
        ELSE 'Overall'
    END AS breakdown,
    CASE
        WHEN GROUPING(country)      = 0 THEN country
        WHEN GROUPING(loyalty_tier) = 0 THEN COALESCE(loyalty_tier, 'Not enrolled')
        WHEN GROUPING(gender)       = 0 THEN COALESCE(gender, 'Not disclosed')
        ELSE 'All customers'
    END AS value,
    COUNT(*) AS customers
FROM customers
GROUP BY GROUPING SETS ((country), (loyalty_tier), (gender), ())
ORDER BY breakdown, customers DESC, value;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   The UNION ALL equivalent (longer, and scans the table four times).
-- -----------------------------------------------------------------------------
SELECT 'Country' AS breakdown, country AS value, COUNT(*) AS customers
FROM customers GROUP BY country
UNION ALL
SELECT 'Loyalty tier', COALESCE(loyalty_tier, 'Not enrolled'), COUNT(*)
FROM customers GROUP BY loyalty_tier
UNION ALL
SELECT 'Gender', COALESCE(gender, 'Not disclosed'), COUNT(*)
FROM customers GROUP BY gender
UNION ALL
SELECT 'Overall', 'All customers', COUNT(*) FROM customers
ORDER BY breakdown, customers DESC, value;
