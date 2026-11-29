-- =============================================================================
-- I09 · Net Revenue by Category
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 12. Multiple-Table JOINs
-- Concepts   : Joining 4 tables, filtering, aggregation
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Calculate net revenue per category for the whole dataset. Show the
--   category name, number of orders that included the category, units
--   sold and net revenue (2 decimals).
--
-- Expected output
--   Columns: category_name, orders, units_sold, net_revenue. Sort by
--   net_revenue descending.
-- =============================================================================

-- Approach
--   Path: categories → products → order_items → orders.
--   orders is needed only to exclude Cancelled/Returned orders.
--   COUNT(DISTINCT o.order_id): an order with two books counts once for Books.

SELECT
    c.category_name,
    COUNT(DISTINCT o.order_id)        AS orders,
    SUM(oi.quantity)                  AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue
FROM categories  AS c
JOIN products    AS p  ON p.category_id = c.category_id
JOIN order_items AS oi ON oi.product_id = p.product_id
JOIN orders      AS o  ON o.order_id    = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.category_name
ORDER BY net_revenue DESC;
