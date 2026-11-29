-- =============================================================================
-- I35 · Each Customer's First Order
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 18. Window Functions
-- Concepts   : ROW_NUMBER to pick one row per group
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each customer who has ordered, return the details of their first
--   ever order: date, channel and whether they used a discount code. Then
--   summarise: how many customers made their first purchase through each
--   channel?
--
-- Expected output
--   Main query columns: first_channel, customers, used_code_pct. Sort by
--   customers descending.
-- =============================================================================

-- Approach
--   ROW_NUMBER() ... ORDER BY order_date, order_id = 1 marks each customer's first order.
--   order_id is a tie-breaker in case of two orders on the same day.
--   AVG of a boolean-as-integer gives the fraction of TRUE values.

WITH numbered AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        channel,
        discount_code,
        ROW_NUMBER() OVER (PARTITION BY customer_id
                           ORDER BY order_date, order_id) AS order_seq
    FROM orders
),
first_orders AS (
    SELECT *
    FROM numbered
    WHERE order_seq = 1
)
SELECT
    channel AS first_channel,
    COUNT(*) AS customers,
    ROUND(AVG(CASE WHEN discount_code IS NOT NULL THEN 1 ELSE 0 END) * 100, 1) AS used_code_pct
FROM first_orders
GROUP BY channel
ORDER BY customers DESC;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Row-level version: one row per customer with their first order.
-- -----------------------------------------------------------------------------
SELECT customer_id, order_id, order_date, channel, discount_code
FROM (
    SELECT o.*, ROW_NUMBER() OVER (PARTITION BY customer_id
                                   ORDER BY order_date, order_id) AS order_seq
    FROM orders o
) t
WHERE order_seq = 1
ORDER BY customer_id
LIMIT 20;
