-- =============================================================================
-- B14 · Problem Online Orders in 2024
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 4. AND, OR, NOT
-- Concepts   : Combining AND / OR with date ranges
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Customer experience is investigating online issues. Return orders
--   placed in 2024 through the Web or Mobile channel whose status is
--   Cancelled or Returned.
--
-- Expected output
--   Columns: order_id, order_date, channel, status. Sort by order_date,
--   then order_id.
-- =============================================================================

-- Approach
--   Each OR group gets its own parentheses; the groups are joined with AND.
--   A half-open range (>= start AND < next start) is the safest way to filter a year.

SELECT
    order_id,
    order_date,
    channel,
    status
FROM orders
WHERE order_date >= '2024-01-01'
  AND order_date <  '2025-01-01'
  AND (channel = 'Web' OR channel = 'Mobile')
  AND (status = 'Cancelled' OR status = 'Returned')
ORDER BY order_date, order_id;
