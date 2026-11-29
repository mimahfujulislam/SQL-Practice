-- =============================================================================
-- I12 · Revenue by Supplier Country
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 12. Multiple-Table JOINs
-- Concepts   : Join chain across 4 tables with LEFT JOIN
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Procurement wants to know how dependent the business is on each
--   sourcing country. Calculate net revenue and units sold grouped by
--   supplier country (use 'House brand' for products without a supplier).
--
-- Expected output
--   Columns: supplier_country, products_sold, units_sold, net_revenue.
--   Sort by net_revenue descending.
-- =============================================================================

-- Approach
--   LEFT JOIN suppliers so house-brand products are not lost.
--   COALESCE inside GROUP BY turns their NULL country into a labelled group.

SELECT
    COALESCE(s.country, 'House brand') AS supplier_country,
    COUNT(DISTINCT p.product_id)       AS products_sold,
    SUM(oi.quantity)                   AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 2) AS net_revenue
FROM order_items AS oi
JOIN orders      AS o ON o.order_id   = oi.order_id
JOIN products    AS p ON p.product_id = oi.product_id
LEFT JOIN suppliers AS s ON s.supplier_id = p.supplier_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY COALESCE(s.country, 'House brand')
ORDER BY net_revenue DESC;
