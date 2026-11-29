-- =============================================================================
-- I15 · Orders Larger Than the Average Order
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 13. Subqueries
-- Concepts   : Derived table (subquery in FROM)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Compute each order's merchandise total, then return the orders from
--   November 2024 whose total is more than twice the average order total
--   of all valid orders (not Cancelled/Returned).
--
-- Expected output
--   Columns: order_id, order_date, order_total. Sort by order_total
--   descending.
-- =============================================================================

-- Approach
--   Step 1 (derived table t): one row per order with its total.
--   Step 2: compare each total to the average of the same derived table.
--   A subquery in FROM must be given an alias.

SELECT
    t.order_id,
    t.order_date,
    t.order_total
FROM (
    SELECT
        o.order_id,
        o.order_date,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS order_total
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.order_id, o.order_date
) AS t
WHERE t.order_date >= '2024-11-01'
  AND t.order_date <  '2024-12-01'
  AND t.order_total > 2 * (
        SELECT AVG(order_total)
        FROM (
            SELECT SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_total
            FROM orders      AS o
            JOIN order_items AS oi ON oi.order_id = o.order_id
            WHERE o.status NOT IN ('Cancelled', 'Returned')
            GROUP BY o.order_id
        ) AS all_orders
      )
ORDER BY t.order_total DESC;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   The repeated subquery is a sign a CTE would help (section 15). Same
--   result, written once:
-- -----------------------------------------------------------------------------
WITH order_totals AS (
    SELECT o.order_id, o.order_date,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.order_id, o.order_date
)
SELECT order_id, order_date, ROUND(order_total, 2) AS order_total
FROM order_totals
WHERE order_date >= '2024-11-01' AND order_date < '2024-12-01'
  AND order_total > 2 * (SELECT AVG(order_total) FROM order_totals)
ORDER BY order_total DESC;
