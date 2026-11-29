-- =============================================================================
-- I17 · Each Category's Share of Revenue
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 13. Subqueries
-- Concepts   : Scalar subquery in SELECT for percentage of total
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Show each category's net revenue and its percentage of total net
--   revenue (1 decimal).
--
-- Expected output
--   Columns: category_name, net_revenue, pct_of_total. Sort by
--   net_revenue descending.
-- =============================================================================

-- Approach
--   The scalar subquery computes the grand total once; every group divides by it.
--   The alternative below shows the window-function version: SUM(...) OVER ().

SELECT
    c.category_name,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) * 100.0 /
        (SELECT SUM(oi.quantity * oi.unit_price * (1 - oi.discount))
         FROM order_items AS oi
         JOIN orders      AS o ON o.order_id = oi.order_id
         WHERE o.status NOT IN ('Cancelled', 'Returned')),
        1) AS pct_of_total
FROM categories  AS c
JOIN products    AS p  ON p.category_id = c.category_id
JOIN order_items AS oi ON oi.product_id = p.product_id
JOIN orders      AS o  ON o.order_id    = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.category_name
ORDER BY net_revenue DESC;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Window function over the grouped result (no second scan of the
--   tables).
-- -----------------------------------------------------------------------------
SELECT c.category_name,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) * 100.0
             / SUM(SUM(oi.quantity * oi.unit_price * (1 - oi.discount))) OVER (), 1) AS pct_of_total
FROM categories c
JOIN products p     ON p.category_id = c.category_id
JOIN order_items oi ON oi.product_id = p.product_id
JOIN orders o       ON o.order_id    = oi.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.category_name
ORDER BY net_revenue DESC;
