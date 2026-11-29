-- =============================================================================
-- B27 · Orders per Month
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 7. GROUP BY
-- Concepts   : GROUP BY an expression, EXTRACT
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Count orders per calendar month across the whole dataset.
--
-- Expected output
--   Columns: order_year, order_month, order_count. Sort chronologically.
-- =============================================================================

-- Approach
--   You can GROUP BY expressions, not just plain columns.
--   EXTRACT(part FROM date) pulls out the year, month, day, etc. as a number.

SELECT
    EXTRACT(YEAR  FROM order_date) AS order_year,
    EXTRACT(MONTH FROM order_date) AS order_month,
    COUNT(*)                       AS order_count
FROM orders
GROUP BY EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date)
ORDER BY order_year, order_month;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   PostgreSQL lets you GROUP BY output column positions or aliases.
-- -----------------------------------------------------------------------------
SELECT
    EXTRACT(YEAR  FROM order_date) AS order_year,
    EXTRACT(MONTH FROM order_date) AS order_month,
    COUNT(*) AS order_count
FROM orders
GROUP BY 1, 2
ORDER BY 1, 2;


-- -----------------------------------------------------------------------------
-- Alternative 2
--   DATE_TRUNC keeps it as a single date value (first day of the month).
-- -----------------------------------------------------------------------------
SELECT
    DATE_TRUNC('month', order_date)::date AS month_start,
    COUNT(*) AS order_count
FROM orders
GROUP BY month_start
ORDER BY month_start;
