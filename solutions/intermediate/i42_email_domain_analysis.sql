-- =============================================================================
-- I42 · Email Domain Breakdown
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 19. Date and String Functions
-- Concepts   : SPLIT_PART, POSITION, SUBSTRING
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Extract the domain (the part after @) from each customer email and
--   count customers per domain.
--
-- Expected output
--   Columns: email_domain, customers. Sort by customers descending, then
--   domain.
-- =============================================================================

-- Approach
--   SPLIT_PART(text, delimiter, n) returns the n-th piece.
--   SPLIT_PART('ann.lee@example.org', '@', 2) → 'example.org'.

SELECT
    SPLIT_PART(email, '@', 2) AS email_domain,
    COUNT(*)                  AS customers
FROM customers
GROUP BY 1
ORDER BY customers DESC, email_domain;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Portable version with POSITION + SUBSTRING (works in MySQL with
--   LOCATE/SUBSTRING too).
-- -----------------------------------------------------------------------------
SELECT SUBSTRING(email FROM POSITION('@' IN email) + 1) AS email_domain,
       COUNT(*) AS customers
FROM customers
GROUP BY 1
ORDER BY customers DESC, email_domain;
