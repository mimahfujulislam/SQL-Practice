-- =============================================================================
-- I37 · Time Between Consecutive Orders
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 18. Window Functions
-- Concepts   : LEAD, LAG, aggregating window results
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each customer's orders (excluding cancelled), use LEAD to find
--   the date of their next order and the gap in days. Then report, per
--   loyalty tier, the average and median number of days between
--   consecutive orders.
--
-- Expected output
--   Columns: loyalty_tier, repeat_gaps, avg_days_between,
--   median_days_between. Sort by avg_days_between.
-- =============================================================================

-- Approach
--   LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date)
--     = the date of the same customer's next order (NULL on their last order).
--   PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY x) is the median.

WITH gaps AS (
    SELECT
        o.customer_id,
        o.order_date,
        LEAD(o.order_date) OVER (PARTITION BY o.customer_id
                                 ORDER BY o.order_date, o.order_id) AS next_order_date
    FROM orders AS o
    WHERE o.status <> 'Cancelled'
)
SELECT
    COALESCE(c.loyalty_tier, 'Not enrolled')                    AS loyalty_tier,
    COUNT(*)                                                    AS repeat_gaps,
    ROUND(AVG(g.next_order_date - g.order_date), 1)             AS avg_days_between,
    PERCENTILE_CONT(0.5) WITHIN GROUP
        (ORDER BY g.next_order_date - g.order_date)             AS median_days_between
FROM gaps AS g
JOIN customers AS c ON c.customer_id = g.customer_id
WHERE g.next_order_date IS NOT NULL
GROUP BY COALESCE(c.loyalty_tier, 'Not enrolled')
ORDER BY avg_days_between;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Row-level view for a single customer: previous and next order side by
--   side.
-- -----------------------------------------------------------------------------
SELECT order_id, order_date,
       LAG(order_date)  OVER w AS prev_order,
       LEAD(order_date) OVER w AS next_order,
       LEAD(order_date) OVER w - order_date AS days_to_next
FROM orders
WHERE customer_id = 1 AND status <> 'Cancelled'
WINDOW w AS (ORDER BY order_date, order_id)
ORDER BY order_date;
