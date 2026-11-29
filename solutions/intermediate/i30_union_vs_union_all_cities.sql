-- =============================================================================
-- I30 · Cities with Customers or Suppliers
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 17. UNION and UNION ALL
-- Concepts   : UNION vs UNION ALL, INTERSECT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return each distinct city (with country) where Meridian Market has
--   customers or suppliers. Then, as a second query, list the cities
--   where it has both.
--
-- Expected output
--   Query 1 columns: city, country. Sort by country, city. Query 2
--   (alternative section) shows the overlap.
-- =============================================================================

-- Approach
--   UNION removes duplicates, so a city with 20 customers and 1 supplier appears once.
--   With UNION ALL the same city would appear once per row in each input.

SELECT city, country FROM customers
UNION
SELECT city, country FROM suppliers
ORDER BY country, city;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   INTERSECT returns only rows present in both queries: cities with
--   customers AND suppliers.
-- -----------------------------------------------------------------------------
SELECT city, country FROM customers
INTERSECT
SELECT city, country FROM suppliers
ORDER BY country, city;


-- -----------------------------------------------------------------------------
-- Alternative 2
--   See the difference: UNION ALL row count vs UNION row count.
-- -----------------------------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM (SELECT city, country FROM customers
                           UNION ALL
                           SELECT city, country FROM suppliers) a) AS union_all_rows,
    (SELECT COUNT(*) FROM (SELECT city, country FROM customers
                           UNION
                           SELECT city, country FROM suppliers) u) AS union_rows;
