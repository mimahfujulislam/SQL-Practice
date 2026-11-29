-- =============================================================================
-- I53 · Quarterly Cohort Repeat-Purchase Rate
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 22. Capstone Challenges
-- Concepts   : Cohorts, CTE chains, conditional aggregation, date intervals
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Group customers into cohorts by the quarter of their first order
--   (2023 Q1 – 2024 Q3). For each cohort, report its size and the
--   percentage of customers who placed another order within 90 days of
--   their first order and within 180 days.
--
-- Expected output
--   Columns: cohort, cohort_size, repeat_90d_pct, repeat_180d_pct.
--   Chronological.
-- =============================================================================

-- Approach
--   1. first_orders: each customer's first order date and cohort quarter.
--   2. next_order: the customer's earliest order AFTER that first order.
--   3. Conditional aggregation computes both repeat rates per cohort.
--   Cohorts after 2024 Q3 are excluded because they haven't had 90 days to repeat yet.

WITH valid_orders AS (
    SELECT order_id, customer_id, order_date
    FROM orders
    WHERE status <> 'Cancelled'
),
first_orders AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_date
    FROM valid_orders
    GROUP BY customer_id
),
next_order AS (
    SELECT
        f.customer_id,
        f.first_date,
        MIN(v.order_date) AS second_date
    FROM first_orders AS f
    LEFT JOIN valid_orders AS v
           ON v.customer_id = f.customer_id
          AND v.order_date  > f.first_date
    GROUP BY f.customer_id, f.first_date
)
SELECT
    TO_CHAR(DATE_TRUNC('quarter', first_date), 'YYYY-"Q"Q') AS cohort,
    COUNT(*)                                                AS cohort_size,
    ROUND(AVG(CASE WHEN second_date <= first_date + 90  THEN 1.0 ELSE 0 END) * 100, 1) AS repeat_90d_pct,
    ROUND(AVG(CASE WHEN second_date <= first_date + 180 THEN 1.0 ELSE 0 END) * 100, 1) AS repeat_180d_pct
FROM next_order
WHERE first_date < '2024-10-01'
GROUP BY DATE_TRUNC('quarter', first_date)
ORDER BY DATE_TRUNC('quarter', first_date);
