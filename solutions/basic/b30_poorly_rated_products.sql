-- =============================================================================
-- B30 · Poorly Rated Products
-- -----------------------------------------------------------------------------
-- Level      : Basic (Medium)
-- Topic      : 8. HAVING
-- Concepts   : WHERE + GROUP BY + HAVING with two conditions
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Quality control wants products with an average rating below 3.5, but
--   only if the product has at least 5 reviews (so one bad review doesn't
--   flag it). Only consider reviews written in 2024.
--
-- Expected output
--   Columns: product_id, review_count, avg_rating (2 decimals). Sort by
--   avg_rating.
-- =============================================================================

-- Approach
--   Order of evaluation: FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY.
--   The 2024 filter is a row filter → WHERE. The count/average filters are group filters → HAVING.

SELECT
    product_id,
    COUNT(*)              AS review_count,
    ROUND(AVG(rating), 2) AS avg_rating
FROM reviews
WHERE review_date >= '2024-01-01'
  AND review_date <  '2025-01-01'
GROUP BY product_id
HAVING COUNT(*) >= 5
   AND AVG(rating) < 3.5
ORDER BY avg_rating, product_id;
