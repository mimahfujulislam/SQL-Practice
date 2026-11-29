-- =============================================================================
-- B29 · Frequent Buyers
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 8. HAVING
-- Concepts   : GROUP BY + HAVING on the orders table
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Find customers who have placed at least 20 orders (any status). Show
--   their id, number of orders, and the date of their first and last
--   order.
--
-- Expected output
--   Columns: customer_id, order_count, first_order, last_order. Sort by
--   order_count descending, then customer_id.
-- =============================================================================

-- Approach
--   MIN and MAX work on dates: MIN = earliest, MAX = latest.

SELECT
    customer_id,
    COUNT(*)        AS order_count,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 20
ORDER BY order_count DESC, customer_id;
