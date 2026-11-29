-- =============================================================================
-- B23 · COUNT(*) vs COUNT(column) vs COUNT(DISTINCT)
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 6. Aggregate Functions
-- Concepts   : COUNT(*), COUNT(col), COUNT(DISTINCT col)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   In a single query, return: the total number of customers, how many
--   have a phone number on file, how many have a loyalty tier, and how
--   many distinct countries they come from.
--
-- Expected output
--   Columns: total_customers, with_phone, with_loyalty_tier,
--   distinct_countries. One row.
-- =============================================================================

-- Approach
--   COUNT(*)            counts rows.
--   COUNT(col)          counts rows where col IS NOT NULL.
--   COUNT(DISTINCT col) counts unique non-NULL values.

SELECT
    COUNT(*)                AS total_customers,
    COUNT(phone)            AS with_phone,
    COUNT(loyalty_tier)     AS with_loyalty_tier,
    COUNT(DISTINCT country) AS distinct_countries
FROM customers;
