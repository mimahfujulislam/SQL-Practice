-- =============================================================================
-- B04 · Unique City and Country Combinations
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 1. SELECT and DISTINCT
-- Concepts   : DISTINCT on multiple columns
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   The logistics team is planning delivery zones. List every unique
--   combination of country and city where customers live.
--
-- Expected output
--   Columns: country, city. Sort by country, then city.
-- =============================================================================

-- Approach
--   DISTINCT applies to the whole row, not just the first column:
--   a (country, city) pair appears once no matter how many customers share it.

SELECT DISTINCT
    country,
    city
FROM customers
ORDER BY country, city;
