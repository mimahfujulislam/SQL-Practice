-- =============================================================================
-- I51 · RFM Customer Scoring
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 22. Capstone Challenges
-- Concepts   : CTEs + NTILE window function + CASE
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Score customers on Recency (days since last order as of 2024-12-31),
--   Frequency (number of valid orders) and Monetary value (net revenue),
--   each from 1 (worst) to 4 (best) using quartiles. Label: Champions (R
--   ≥ 3 and F ≥ 3 and M ≥ 3), At risk (R = 1 and F ≥ 3), New / promising
--   (R = 4 and F ≤ 2), otherwise Regular. Count customers and average
--   revenue per label.
--
-- Expected output
--   Columns: rfm_segment, customers, avg_revenue, avg_orders,
--   avg_recency_days. Sort by avg_revenue descending.
-- =============================================================================

-- Approach
--   NTILE(4) OVER (ORDER BY x) splits rows into 4 equally sized buckets.
--   For recency, FEWER days is better, so we order DESC to give recent buyers bucket 4.
--   This is a classic marketing analysis built entirely from earlier concepts.

WITH customer_metrics AS (
    SELECT
        o.customer_id,
        DATE '2024-12-31' - MAX(o.order_date) AS recency_days,
        COUNT(DISTINCT o.order_id)            AS frequency,
        SUM(oi.quantity * oi.unit_price * (1 - oi.discount))       AS monetary
    FROM orders      AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY o.customer_id
),
scored AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency)         AS f_score,
        NTILE(4) OVER (ORDER BY monetary)          AS m_score
    FROM customer_metrics
),
labelled AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
            WHEN r_score = 1  AND f_score >= 3                  THEN 'At risk'
            WHEN r_score = 4  AND f_score <= 2                  THEN 'New / promising'
            ELSE 'Regular'
        END AS rfm_segment
    FROM scored
)
SELECT
    rfm_segment,
    COUNT(*)                     AS customers,
    ROUND(AVG(monetary), 2)      AS avg_revenue,
    ROUND(AVG(frequency), 1)     AS avg_orders,
    ROUND(AVG(recency_days))     AS avg_recency_days
FROM labelled
GROUP BY rfm_segment
ORDER BY avg_revenue DESC;
