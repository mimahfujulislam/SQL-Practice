-- =============================================================================
-- I45 · Pivot: Order Status by Channel
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 20. Conditional Aggregation
-- Concepts   : COUNT(*) FILTER, SUM(CASE WHEN ...) pivoting
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Turn the channel/status breakdown from B25 into a pivot table: one
--   row per channel, one column per status, plus a total column.
--
-- Expected output
--   Columns: channel, delivered, shipped, processing, returned,
--   cancelled, total. Sort by total descending.
-- =============================================================================

-- Approach
--   Conditional aggregation computes several filtered aggregates in ONE pass.
--   PostgreSQL: COUNT(*) FILTER (WHERE condition).
--   Portable (MySQL, SQL Server...): SUM(CASE WHEN condition THEN 1 ELSE 0 END).

SELECT
    channel,
    COUNT(*) FILTER (WHERE status = 'Delivered')  AS delivered,
    COUNT(*) FILTER (WHERE status = 'Shipped')    AS shipped,
    COUNT(*) FILTER (WHERE status = 'Processing') AS processing,
    COUNT(*) FILTER (WHERE status = 'Returned')   AS returned,
    COUNT(*) FILTER (WHERE status = 'Cancelled')  AS cancelled,
    COUNT(*)                                      AS total
FROM orders
GROUP BY channel
ORDER BY total DESC;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Portable CASE version.
-- -----------------------------------------------------------------------------
SELECT channel,
       SUM(CASE WHEN status = 'Delivered'  THEN 1 ELSE 0 END) AS delivered,
       SUM(CASE WHEN status = 'Shipped'    THEN 1 ELSE 0 END) AS shipped,
       SUM(CASE WHEN status = 'Processing' THEN 1 ELSE 0 END) AS processing,
       SUM(CASE WHEN status = 'Returned'   THEN 1 ELSE 0 END) AS returned,
       SUM(CASE WHEN status = 'Cancelled'  THEN 1 ELSE 0 END) AS cancelled,
       COUNT(*) AS total
FROM orders
GROUP BY channel
ORDER BY total DESC;
