-- =============================================================================
-- I03 · Order Summary with Customer Names
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 10. INNER JOIN
-- Concepts   : Joining three tables + GROUP BY
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For every order placed on 24 December 2024, show the order id, the
--   customer's full name, the number of line items and the order's
--   merchandise total (sum of line totals, 2 decimals; shipping
--   excluded).
--
-- Expected output
--   Columns: order_id, customer_name, line_items, order_total. Sort by
--   order_total descending.
-- =============================================================================

-- Approach
--   orders → customers gives the name; orders → order_items gives the lines.
--   Grouping by order collapses the lines back to one row per order.

SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(*)                           AS line_items,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS order_total
FROM orders      AS o
JOIN customers   AS c  ON c.customer_id = o.customer_id
JOIN order_items AS oi ON oi.order_id   = o.order_id
WHERE o.order_date = '2024-12-24'
GROUP BY o.order_id, c.first_name, c.last_name
ORDER BY order_total DESC, o.order_id;
