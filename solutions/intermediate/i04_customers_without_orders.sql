-- =============================================================================
-- I04 · Customers Who Never Ordered
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 11. LEFT JOIN, RIGHT JOIN and Self Joins
-- Concepts   : LEFT JOIN + IS NULL (anti-join)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Marketing wants to re-engage people who signed up but never placed an
--   order. Return those customers.
--
-- Expected output
--   Columns: customer_id, first_name, last_name, signup_date. Sort by
--   signup_date, then customer_id.
-- =============================================================================

-- Approach
--   LEFT JOIN keeps every customer; when there is no matching order the order columns
--   are NULL. Filtering on o.order_id IS NULL keeps only those unmatched customers.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.signup_date
FROM customers AS c
LEFT JOIN orders AS o
       ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.signup_date, c.customer_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   NOT EXISTS expresses the same idea directly and is usually just as
--   fast (see I16).
-- -----------------------------------------------------------------------------
SELECT c.customer_id, c.first_name, c.last_name, c.signup_date
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id
)
ORDER BY c.signup_date, c.customer_id;
