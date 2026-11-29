-- =============================================================================
-- I02 · Line Items of a Single Order
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 10. INNER JOIN
-- Concepts   : INNER JOIN, calculated columns
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   A customer calls about order 1170. Show every line of that order:
--   product name, quantity, unit price paid, discount and the line total
--   (quantity × unit_price × (1 − discount), rounded to 2 decimals).
--
-- Expected output
--   Columns: order_item_id, product_name, quantity, unit_price, discount,
--   line_total. Sort by order_item_id.
-- =============================================================================

-- Approach
--   order_items.unit_price is the price actually charged at the time of sale, which
--   can differ from the current list price in products.unit_price.

SELECT
    oi.order_item_id,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.discount,
    ROUND(oi.quantity * oi.unit_price * (1 - oi.discount), 2) AS line_total
FROM order_items AS oi
JOIN products    AS p ON p.product_id = oi.product_id
WHERE oi.order_id = 1170
ORDER BY oi.order_item_id;
