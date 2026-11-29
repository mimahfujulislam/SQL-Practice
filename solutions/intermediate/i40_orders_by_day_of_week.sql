-- =============================================================================
-- I40 · Busiest Days of the Week
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 19. Date and String Functions
-- Concepts   : EXTRACT(ISODOW), TO_CHAR
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Which days of the week get the most orders? Show the day name, number
--   of orders and the average orders per occurrence of that weekday in
--   the dataset.
--
-- Expected output
--   Columns: day_of_week, orders, avg_orders_per_day. Sort Monday →
--   Sunday.
-- =============================================================================

-- Approach
--   EXTRACT(ISODOW FROM d) → 1 = Monday ... 7 = Sunday (ISO standard).
--   TO_CHAR(d, 'FMDay') → 'Monday' (FM removes padding spaces).
--   Dividing by the number of distinct dates for that weekday gives a fair daily average.

SELECT
    TO_CHAR(order_date, 'FMDay')                               AS day_of_week,
    COUNT(*)                                                   AS orders,
    ROUND(COUNT(*)::numeric / COUNT(DISTINCT order_date), 2)   AS avg_orders_per_day
FROM orders
GROUP BY EXTRACT(ISODOW FROM order_date), TO_CHAR(order_date, 'FMDay')
ORDER BY EXTRACT(ISODOW FROM order_date);
