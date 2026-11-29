-- =============================================================================
-- I52 · Frequently Bought Together
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 22. Capstone Challenges
-- Concepts   : Self join on order_items, pair counting
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Find the 10 product pairs that appear together in the same order most
--   often (market-basket analysis). Each pair should be listed once (A+B,
--   not also B+A).
--
-- Expected output
--   Columns: product_a, product_b, orders_together. 10 rows, most
--   frequent first.
-- =============================================================================

-- Approach
--   Join order_items to itself on the same order_id to produce every pair of lines.
--   a.product_id < b.product_id keeps each pair once and drops product-with-itself pairs.

SELECT
    pa.product_name AS product_a,
    pb.product_name AS product_b,
    COUNT(*)        AS orders_together
FROM order_items AS a
JOIN order_items AS b
  ON b.order_id   = a.order_id
 AND a.product_id < b.product_id
JOIN products AS pa ON pa.product_id = a.product_id
JOIN products AS pb ON pb.product_id = b.product_id
JOIN orders   AS o  ON o.order_id    = a.order_id
WHERE o.status <> 'Cancelled'
GROUP BY pa.product_name, pb.product_name
ORDER BY orders_together DESC, product_a, product_b
LIMIT 10;
