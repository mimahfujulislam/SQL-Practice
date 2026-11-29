-- =============================================================================
-- B18 · Holiday Quarter Orders
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 5. IN, BETWEEN, LIKE
-- Concepts   : BETWEEN (dates)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   How many orders were placed in Q4 2024 (1 October – 31 December
--   2024)?
--
-- Expected output
--   One row, one column: q4_orders.
-- =============================================================================

-- Approach
--   BETWEEN works for dates too. Safe here because order_date is a DATE.
--   With TIMESTAMP columns, BETWEEN '2024-10-01' AND '2024-12-31' would miss
--   everything after midnight on 31 Dec, so prefer a half-open range there.

SELECT COUNT(*) AS q4_orders
FROM orders
WHERE order_date BETWEEN '2024-10-01' AND '2024-12-31';


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Half-open range: works for DATE and TIMESTAMP columns alike.
-- -----------------------------------------------------------------------------
SELECT COUNT(*) AS q4_orders
FROM orders
WHERE order_date >= '2024-10-01'
  AND order_date <  '2025-01-01';
