-- =============================================================================
-- B07 · Black Friday 2024 Orders
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 2. WHERE and Filtering Conditions
-- Concepts   : Filtering on a DATE column
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Black Friday 2024 was on 29 November 2024. Return every order placed
--   on that day.
--
-- Expected output
--   Columns: order_id, customer_id, channel, status, discount_code. Sort
--   by order_id.
-- =============================================================================

-- Approach
--   Write date literals in ISO format 'YYYY-MM-DD'; PostgreSQL converts them to DATE.
--   order_date is a DATE (no time part), so equality works. For TIMESTAMP columns
--   you would use a range: >= '2024-11-29' AND < '2024-11-30'.

SELECT
    order_id,
    customer_id,
    channel,
    status,
    discount_code
FROM orders
WHERE order_date = '2024-11-29'
ORDER BY order_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Explicit cast with the DATE keyword; same result.
-- -----------------------------------------------------------------------------
SELECT order_id, customer_id, channel, status, discount_code
FROM orders
WHERE order_date = DATE '2024-11-29'
ORDER BY order_id;
