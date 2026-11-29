-- =============================================================================
-- I19 · Last Order of Each Platinum Customer
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 14. Correlated Subqueries
-- Concepts   : Correlated scalar subquery in SELECT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For every Platinum customer, show their name, the date of their most
--   recent order and how many days before 31 Dec 2024 that was. Customers
--   with no orders should show NULL.
--
-- Expected output
--   Columns: customer_id, customer_name, last_order_date,
--   days_since_last_order. Sort by last_order_date (NULLs last).
-- =============================================================================

-- Approach
--   The subquery in SELECT runs once per customer and returns that customer's MAX date.
--   Subtracting two DATEs in PostgreSQL gives an integer number of days.
--   We use 2024-12-31 (end of the dataset) instead of CURRENT_DATE so results are stable.

SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    (SELECT MAX(o.order_date)
     FROM orders AS o
     WHERE o.customer_id = c.customer_id)                     AS last_order_date,
    DATE '2024-12-31' - (SELECT MAX(o.order_date)
                         FROM orders AS o
                         WHERE o.customer_id = c.customer_id) AS days_since_last_order
FROM customers AS c
WHERE c.loyalty_tier = 'Platinum'
ORDER BY last_order_date NULLS LAST, c.customer_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   LEFT JOIN + GROUP BY computes the max once per customer, avoiding the
--   duplicate subquery.
-- -----------------------------------------------------------------------------
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name,
       MAX(o.order_date) AS last_order_date,
       DATE '2024-12-31' - MAX(o.order_date) AS days_since_last_order
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE c.loyalty_tier = 'Platinum'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY last_order_date NULLS LAST, c.customer_id;
