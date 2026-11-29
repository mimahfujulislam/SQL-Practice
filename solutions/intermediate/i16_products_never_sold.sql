-- =============================================================================
-- I16 · Products That Have Never Sold
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 13. Subqueries
-- Concepts   : NOT IN vs NOT EXISTS, the NULL trap
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return products that do not appear in any order line.
--
-- Expected output
--   Columns: product_id, product_name, launch_date. Sort by product_id.
-- =============================================================================

-- Approach
--   NOT EXISTS is the safest anti-join.
--   NOT IN (subquery) returns NO rows at all if the subquery contains even one NULL,
--   because  x NOT IN (1, NULL)  evaluates to UNKNOWN. order_items.product_id is
--   NOT NULL so NOT IN works here, but NOT EXISTS is the habit to build.

SELECT
    p.product_id,
    p.product_name,
    p.launch_date
FROM products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items AS oi
    WHERE oi.product_id = p.product_id
)
ORDER BY p.product_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   NOT IN: correct here only because product_id in order_items can never
--   be NULL.
-- -----------------------------------------------------------------------------
SELECT product_id, product_name, launch_date
FROM products
WHERE product_id NOT IN (SELECT product_id FROM order_items)
ORDER BY product_id;


-- -----------------------------------------------------------------------------
-- Alternative 2
--   The NULL trap demonstrated: this returns 0 rows even though products
--   52 and 59 were never sold.
-- -----------------------------------------------------------------------------
SELECT product_id
FROM products
WHERE product_id NOT IN (SELECT product_id FROM order_items
                         UNION ALL SELECT NULL);
