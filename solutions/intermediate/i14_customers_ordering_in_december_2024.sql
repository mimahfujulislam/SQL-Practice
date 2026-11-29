-- =============================================================================
-- I14 · Customers Active in December 2024
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 13. Subqueries
-- Concepts   : IN with a subquery
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Return customers who placed at least one order in December 2024. Each
--   customer should appear once.
--
-- Expected output
--   Columns: customer_id, first_name, last_name, loyalty_tier. Sort by
--   customer_id.
-- =============================================================================

-- Approach
--   The subquery returns a list of customer_ids; IN checks membership.
--   Unlike a JOIN, IN never duplicates customers who ordered several times.

SELECT
    customer_id,
    first_name,
    last_name,
    loyalty_tier
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2024-12-01'
      AND order_date <  '2025-01-01'
)
ORDER BY customer_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   EXISTS version (correlated subquery, see section 14).
-- -----------------------------------------------------------------------------
SELECT c.customer_id, c.first_name, c.last_name, c.loyalty_tier
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.order_date >= '2024-12-01' AND o.order_date < '2025-01-01'
)
ORDER BY c.customer_id;
