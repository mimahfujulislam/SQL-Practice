-- =============================================================================
-- I41 · Customer Age Groups
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 19. Date and String Functions
-- Concepts   : AGE(), DATE_PART, CASE on derived values
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Calculate each customer's age as of 31 Dec 2024 and group them into
--   18–24, 25–34, 35–44, 45–54, 55+ and Unknown (no birth date). Count
--   customers per group.
--
-- Expected output
--   Columns: age_group, customers. Sort by age group, Unknown last.
-- =============================================================================

-- Approach
--   AGE(later, earlier) returns an INTERVAL like '34 years 2 mons 5 days'.
--   DATE_PART('year', interval) extracts the whole years → the person's age.
--   Customers with NULL date_of_birth get NULL age → fall to the ELSE branch.

WITH ages AS (
    SELECT
        customer_id,
        DATE_PART('year', AGE(DATE '2024-12-31', date_of_birth)) AS age
    FROM customers
)
SELECT
    CASE
        WHEN age IS NULL THEN 'Unknown'
        WHEN age < 25    THEN '18-24'
        WHEN age < 35    THEN '25-34'
        WHEN age < 45    THEN '35-44'
        WHEN age < 55    THEN '45-54'
        ELSE '55+'
    END      AS age_group,
    COUNT(*) AS customers
FROM ages
GROUP BY 1
ORDER BY CASE WHEN MIN(age) IS NULL THEN 1 ELSE 0 END, MIN(age);
