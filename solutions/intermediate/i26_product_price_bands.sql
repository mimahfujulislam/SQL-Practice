-- =============================================================================
-- I26 · Price Band Distribution
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 16. CASE Expressions
-- Concepts   : CASE in SELECT and GROUP BY
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Classify products into price bands — Budget (< 25), Standard (25 –
--   99.99), Premium (100 – 249.99), Luxury (≥ 250) — and count products
--   and average stock per band.
--
-- Expected output
--   Columns: price_band, products, avg_stock. Sort from Budget to Luxury.
-- =============================================================================

-- Approach
--   CASE checks the WHEN conditions top to bottom and returns the first match,
--   so each condition only needs the upper bound.
--   MIN(unit_price) gives a natural sort key for the bands.

SELECT
    CASE
        WHEN unit_price < 25  THEN 'Budget'
        WHEN unit_price < 100 THEN 'Standard'
        WHEN unit_price < 250 THEN 'Premium'
        ELSE 'Luxury'
    END                          AS price_band,
    COUNT(*)                     AS products,
    ROUND(AVG(stock_quantity))   AS avg_stock
FROM products
GROUP BY 1
ORDER BY MIN(unit_price);
