-- =============================================================================
-- I33 · Rank Products by Revenue Within Each Category
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 18. Window Functions
-- Concepts   : RANK() OVER (PARTITION BY ... ORDER BY ...) on aggregated data
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Rank products by net revenue within their category (1 = best seller).
--   Also show each product's rank across the whole store.
--
-- Expected output
--   Columns: category_name, product_name, net_revenue, rank_in_category,
--   overall_rank. Sort by category_name, rank_in_category.
-- =============================================================================

-- Approach
--   Window functions run AFTER GROUP BY, so they can rank aggregated values.
--   Two windows in one query: one partitioned by category, one over all rows.

SELECT
    c.category_name,
    p.product_name,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue,
    RANK() OVER (PARTITION BY c.category_name
                 ORDER BY SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) DESC) AS rank_in_category,
    RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price * (1 - oi.discount)) DESC) AS overall_rank
FROM order_items AS oi
JOIN orders      AS o ON o.order_id    = oi.order_id
JOIN products    AS p ON p.product_id  = oi.product_id
JOIN categories  AS c ON c.category_id = p.category_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.category_name, p.product_id, p.product_name
ORDER BY c.category_name, rank_in_category;
