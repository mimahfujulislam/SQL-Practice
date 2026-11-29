-- =============================================================================
-- I20 · Customers Who Bought in Both 2023 and 2024
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 14. Correlated Subqueries
-- Concepts   : EXISTS with correlated subqueries
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Find retained customers: those with at least one non-cancelled order
--   in 2023 *and* at least one in 2024. Return the count by country.
--
-- Expected output
--   Columns: country, retained_customers. Sort by retained_customers
--   descending, then country.
-- =============================================================================

-- Approach
--   EXISTS returns TRUE as soon as one matching row is found (it can stop early).
--   Two independent EXISTS checks combined with AND.

SELECT
    c.country,
    COUNT(*) AS retained_customers
FROM customers AS c
WHERE EXISTS (
        SELECT 1 FROM orders AS o
        WHERE o.customer_id = c.customer_id
          AND o.status <> 'Cancelled'
          AND o.order_date >= '2023-01-01' AND o.order_date < '2024-01-01')
  AND EXISTS (
        SELECT 1 FROM orders AS o
        WHERE o.customer_id = c.customer_id
          AND o.status <> 'Cancelled'
          AND o.order_date >= '2024-01-01' AND o.order_date < '2025-01-01')
GROUP BY c.country
ORDER BY retained_customers DESC, c.country;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   INTERSECT returns ids present in both sets (shown here as an overall
--   count).
-- -----------------------------------------------------------------------------
SELECT COUNT(*) AS retained_customers
FROM (
    SELECT customer_id FROM orders
    WHERE status <> 'Cancelled' AND EXTRACT(YEAR FROM order_date) = 2023
    INTERSECT
    SELECT customer_id FROM orders
    WHERE status <> 'Cancelled' AND EXTRACT(YEAR FROM order_date) = 2024
) AS both_years;
