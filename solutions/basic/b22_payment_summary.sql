-- =============================================================================
-- B22 · Payment Totals
-- -----------------------------------------------------------------------------
-- Level      : Basic (Easy)
-- Topic      : 6. Aggregate Functions
-- Concepts   : SUM, COUNT, AVG
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Using the payments table, report the number of payments, the total
--   amount collected, and the average payment amount (2 decimals).
--
-- Expected output
--   Columns: payment_count, total_collected, avg_payment. One row.
-- =============================================================================

-- Approach
--   SUM adds up a numeric column; AVG = SUM / COUNT of non-NULL values.

SELECT
    COUNT(*)              AS payment_count,
    SUM(amount)           AS total_collected,
    ROUND(AVG(amount), 2) AS avg_payment
FROM payments;
