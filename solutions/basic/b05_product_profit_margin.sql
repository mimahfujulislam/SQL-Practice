-- =============================================================================
-- B05 · Product Profit Margins
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 1. SELECT and DISTINCT
-- Concepts   : Arithmetic expressions, ROUND
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Finance wants to see how much profit each product makes per unit. For
--   every product return product_name, unit_price, cost_price,
--   profit_per_unit (unit_price - cost_price) and margin_pct (profit as a
--   percentage of unit_price, rounded to 1 decimal place).
--
-- Expected output
--   Columns: product_name, unit_price, cost_price, profit_per_unit,
--   margin_pct. Sort by margin_pct descending, then product_name.
-- =============================================================================

-- Approach
--   You can compute new columns from existing ones in the SELECT list.
--   Multiply by 100.0 (not 100) so the division is never done as integer math.
--   ORDER BY can refer to a column alias defined in SELECT.

SELECT
    product_name,
    unit_price,
    cost_price,
    unit_price - cost_price                                   AS profit_per_unit,
    ROUND((unit_price - cost_price) * 100.0 / unit_price, 1)  AS margin_pct
FROM products
ORDER BY margin_pct DESC, product_name;
