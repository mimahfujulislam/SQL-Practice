-- =============================================================================
-- I11 · Sales Staff Performance in 2024
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 12. Multiple-Table JOINs
-- Concepts   : Multi-table join with date filter, COUNT DISTINCT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each employee who handled orders in 2024, show their name,
--   manager's name, number of orders, number of distinct customers
--   served, and net revenue.
--
-- Expected output
--   Columns: employee_name, manager_name, orders, customers_served,
--   net_revenue. Sort by net_revenue descending.
-- =============================================================================

-- Approach
--   employees appears twice: once as the salesperson (e), once as the manager (m).
--   Self join + join to orders + join to order_items in a single query.

SELECT
    e.first_name || ' ' || e.last_name AS employee_name,
    m.first_name || ' ' || m.last_name AS manager_name,
    COUNT(DISTINCT o.order_id)         AS orders,
    COUNT(DISTINCT o.customer_id)      AS customers_served,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue
FROM orders      AS o
JOIN employees   AS e  ON e.employee_id = o.employee_id
LEFT JOIN employees AS m ON m.employee_id = e.manager_id
JOIN order_items AS oi ON oi.order_id   = o.order_id
WHERE o.order_date >= '2024-01-01'
  AND o.order_date <  '2025-01-01'
  AND o.status NOT IN ('Cancelled', 'Returned')
GROUP BY e.employee_id, e.first_name, e.last_name, m.first_name, m.last_name
ORDER BY net_revenue DESC;
