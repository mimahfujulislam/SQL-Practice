-- =============================================================================
-- I23 · Customer Spend Segments
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 15. Common Table Expressions (CTEs)
-- Concepts   : CTE + CASE + aggregation over the CTE
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Segment customers by lifetime net revenue: High value (≥ 3,000),
--   Medium value (1,000 – 2,999.99), Low value (> 0 and < 1,000) and No
--   purchases (0 or never ordered). Report how many customers fall in
--   each segment and their combined revenue.
--
-- Expected output
--   Columns: segment, customers, segment_revenue. Sort from High to No
--   purchases.
-- =============================================================================

-- Approach
--   CTE 1 (customer_revenue): lifetime revenue for EVERY customer (LEFT JOIN keeps
--   non-buyers; COALESCE turns their NULL sum into 0).
--   CTE 2 (segmented): label each customer with CASE.
--   Final query: count and sum per label, sorted with a CASE-based sort key.

WITH customer_revenue AS (
    SELECT
        c.customer_id,
        COALESCE(SUM(oi.quantity * oi.unit_price * (1 - oi.discount)), 0) AS revenue
    FROM customers AS c
    LEFT JOIN orders AS o
           ON o.customer_id = c.customer_id
          AND o.status NOT IN ('Cancelled', 'Returned')
    LEFT JOIN order_items AS oi
           ON oi.order_id = o.order_id
    GROUP BY c.customer_id
),
segmented AS (
    SELECT
        customer_id,
        revenue,
        CASE
            WHEN revenue >= 3000 THEN 'High value'
            WHEN revenue >= 1000 THEN 'Medium value'
            WHEN revenue >  0    THEN 'Low value'
            ELSE 'No purchases'
        END AS segment
    FROM customer_revenue
)
SELECT
    segment,
    COUNT(*)              AS customers,
    ROUND(SUM(revenue), 2) AS segment_revenue
FROM segmented
GROUP BY segment
ORDER BY CASE segment
             WHEN 'High value'   THEN 1
             WHEN 'Medium value' THEN 2
             WHEN 'Low value'    THEN 3
             ELSE 4
         END;


-- -----------------------------------------------------------------------------
-- Note
--   Note the status filter is in the LEFT JOIN's ON clause, not in WHERE.
--   Putting it in WHERE would remove customers whose only orders were
--   cancelled — and NULL-status rows for non-buyers — turning the LEFT
--   JOIN back into an INNER JOIN.
-- -----------------------------------------------------------------------------
