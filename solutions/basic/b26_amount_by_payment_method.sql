-- =============================================================================
-- B26 · Collections by Payment Method
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 7. GROUP BY
-- Concepts   : GROUP BY, SUM, AVG
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   For each payment method, show the number of payments, total amount
--   and average amount (2 decimals).
--
-- Expected output
--   Columns: payment_method, payments, total_amount, avg_amount. Sort by
--   total_amount descending.
-- =============================================================================

-- Approach
--   Several aggregates can be computed per group in one pass over the data.

SELECT
    payment_method,
    COUNT(*)              AS payments,
    SUM(amount)           AS total_amount,
    ROUND(AVG(amount), 2) AS avg_amount
FROM payments
GROUP BY payment_method
ORDER BY total_amount DESC;
