-- =============================================================================
-- I44 · Time from Sign-up to First Purchase
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 19. Date and String Functions
-- Concepts   : Date subtraction, EXTRACT, aggregation of date differences
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For customers who signed up in 2023 or 2024 and have ordered, compute
--   the days between signup_date and their first order. Report the number
--   of customers, average and maximum days, and how many bought within 7
--   days, by sign-up year.
--
-- Expected output
--   Columns: signup_year, customers, avg_days_to_first_order, max_days,
--   bought_within_7_days. Sort by signup_year.
-- =============================================================================

-- Approach
--   MIN(order_date) per customer = first order date.
--   DATE - DATE = integer days in PostgreSQL. (MySQL: DATEDIFF(a, b).)
--   COUNT(*) FILTER (WHERE ...) counts only rows meeting a condition (see section 20).

WITH first_orders AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT
    EXTRACT(YEAR FROM c.signup_date)::int                       AS signup_year,
    COUNT(*)                                                    AS customers,
    ROUND(AVG(f.first_order_date - c.signup_date), 1)           AS avg_days_to_first_order,
    MAX(f.first_order_date - c.signup_date)                     AS max_days,
    COUNT(*) FILTER (WHERE f.first_order_date - c.signup_date <= 7) AS bought_within_7_days
FROM customers    AS c
JOIN first_orders AS f ON f.customer_id = c.customer_id
WHERE c.signup_date >= '2023-01-01'
GROUP BY EXTRACT(YEAR FROM c.signup_date)
ORDER BY signup_year;
