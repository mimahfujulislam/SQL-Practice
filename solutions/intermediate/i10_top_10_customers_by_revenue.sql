-- =============================================================================
-- I10 · Top 10 Customers by Lifetime Spend
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 12. Multiple-Table JOINs
-- Concepts   : Multi-table join, GROUP BY, ORDER BY + LIMIT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Find the 10 customers with the highest net revenue (merchandise
--   only). Show their name, country, loyalty tier, number of orders and
--   net revenue.
--
-- Expected output
--   Columns: customer_id, customer_name, country, loyalty_tier, orders,
--   net_revenue. 10 rows, highest revenue first.
-- =============================================================================

-- Approach
--   Revenue lives in order_items; customer details live in customers;
--   orders connects them and tells us which orders count.

SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.country,
    c.loyalty_tier,
    COUNT(DISTINCT o.order_id)         AS orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue
FROM customers   AS c
JOIN orders      AS o  ON o.customer_id = c.customer_id
JOIN order_items AS oi ON oi.order_id   = o.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.customer_id, c.first_name, c.last_name, c.country, c.loyalty_tier
ORDER BY net_revenue DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   In PostgreSQL you may group by the primary key only; other columns of
--   that table are then allowed in SELECT because they depend on it.
-- -----------------------------------------------------------------------------
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name,
       c.country, c.loyalty_tier, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.customer_id
ORDER BY net_revenue DESC
LIMIT 10;
