-- =============================================================================
-- B25 · Orders by Channel and Status
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 7. GROUP BY
-- Concepts   : GROUP BY multiple columns
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Count orders for every combination of channel and status.
--
-- Expected output
--   Columns: channel, status, order_count. Sort by channel, then
--   order_count descending.
-- =============================================================================

-- Approach
--   Grouping by two columns creates one group per unique (channel, status) pair.

SELECT
    channel,
    status,
    COUNT(*) AS order_count
FROM orders
GROUP BY channel, status
ORDER BY channel, order_count DESC;


-- -----------------------------------------------------------------------------
-- Note
--   See I45 for a pivoted version of this report using conditional
--   aggregation.
-- -----------------------------------------------------------------------------
