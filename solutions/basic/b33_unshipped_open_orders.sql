-- =============================================================================
-- B33 · Open Orders Not Yet Shipped
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 9. NULL Handling
-- Concepts   : IS NULL combined with other filters
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return orders that have not been shipped yet and were not cancelled.
--
-- Expected output
--   Columns: order_id, order_date, channel, status. Sort by order_date,
--   then order_id.
-- =============================================================================

-- Approach
--   shipped_date is NULL both for open orders AND for cancelled ones,
--   so we also have to exclude the cancelled status.

SELECT
    order_id,
    order_date,
    channel,
    status
FROM orders
WHERE shipped_date IS NULL
  AND status <> 'Cancelled'
ORDER BY order_date, order_id;
