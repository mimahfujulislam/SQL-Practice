-- =============================================================================
-- I05 · Review Count for Every Product
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 11. LEFT JOIN, RIGHT JOIN and Self Joins
-- Concepts   : LEFT JOIN + COUNT(column), keeping zero counts
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   List every product with its number of reviews and average rating (2
--   decimals), including products that have no reviews (they should show
--   0 reviews).
--
-- Expected output
--   Columns: product_id, product_name, review_count, avg_rating. Sort by
--   review_count, then product_id.
-- =============================================================================

-- Approach
--   COUNT(r.review_id) counts only matched reviews, so unreviewed products get 0.
--   COUNT(*) would wrongly return 1 for them (the LEFT JOIN row itself).
--   AVG over no rows is NULL, which correctly signals 'no rating yet'.

SELECT
    p.product_id,
    p.product_name,
    COUNT(r.review_id)      AS review_count,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM products AS p
LEFT JOIN reviews AS r
       ON r.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY review_count, p.product_id;
