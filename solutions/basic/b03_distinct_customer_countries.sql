-- =============================================================================
-- B03 · Countries We Sell To
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 1. SELECT and DISTINCT
-- Concepts   : DISTINCT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Management wants to know which countries Meridian Market has
--   customers in. Return each country once.
--
-- Expected output
--   One column: country. Sort alphabetically.
-- =============================================================================

-- Approach
--   DISTINCT removes duplicate rows from the result.
--   Without it you would get one row per customer (260 rows).

SELECT DISTINCT country
FROM customers
ORDER BY country;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   GROUP BY on the same column also returns unique values.
-- -----------------------------------------------------------------------------
SELECT country
FROM customers
GROUP BY country
ORDER BY country;
