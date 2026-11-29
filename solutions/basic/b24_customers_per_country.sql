-- =============================================================================
-- B24 · Customers per Country
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 7. GROUP BY
-- Concepts   : GROUP BY, COUNT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   How many customers are there in each country?
--
-- Expected output
--   Columns: country, customer_count. Sort by customer_count descending,
--   then country.
-- =============================================================================

-- Approach
--   GROUP BY splits rows into groups; aggregates are then computed per group.
--   Every non-aggregated column in SELECT must appear in GROUP BY.

SELECT
    country,
    COUNT(*) AS customer_count
FROM customers
GROUP BY country
ORDER BY customer_count DESC, country;
