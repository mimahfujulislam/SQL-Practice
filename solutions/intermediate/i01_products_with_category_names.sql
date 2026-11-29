-- =============================================================================
-- I01 · Products with Category Names
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 10. INNER JOIN
-- Concepts   : INNER JOIN, table aliases
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   The products table only stores category_id. Return each product's
--   name, its category name and its price.
--
-- Expected output
--   Columns: product_name, category_name, unit_price. Sort by
--   category_name, then product_name.
-- =============================================================================

-- Approach
--   INNER JOIN keeps only rows that have a match in both tables.
--   Short aliases (p, c) keep the query readable; prefix columns with the alias
--   so it is always clear which table they come from.

SELECT
    p.product_name,
    c.category_name,
    p.unit_price
FROM products   AS p
INNER JOIN categories AS c
        ON c.category_id = p.category_id
ORDER BY c.category_name, p.product_name;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   USING() is shorthand when the join columns have the same name. JOIN
--   alone means INNER JOIN.
-- -----------------------------------------------------------------------------
SELECT p.product_name, c.category_name, p.unit_price
FROM products p
JOIN categories c USING (category_id)
ORDER BY c.category_name, p.product_name;
