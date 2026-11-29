-- =============================================================================
-- B28 · Cities with More Than 10 Customers
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 8. HAVING
-- Concepts   : HAVING
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return the cities (with their country) that have more than 10
--   customers.
--
-- Expected output
--   Columns: country, city, customer_count. Sort by customer_count
--   descending, then city.
-- =============================================================================

-- Approach
--   WHERE filters rows BEFORE grouping; HAVING filters groups AFTER aggregation.
--   You cannot use COUNT(*) in WHERE, but you can in HAVING.

SELECT
    country,
    city,
    COUNT(*) AS customer_count
FROM customers
GROUP BY country, city
HAVING COUNT(*) > 10
ORDER BY customer_count DESC, city;
