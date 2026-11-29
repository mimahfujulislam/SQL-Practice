-- =============================================================================
-- I08 · Products and Their Suppliers
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 11. LEFT JOIN, RIGHT JOIN and Self Joins
-- Concepts   : LEFT JOIN on a nullable foreign key
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   List all products with their supplier name and supplier country. Some
--   products are Meridian Market's own house brand (supplier_id is NULL):
--   show 'House brand' as the supplier name and '-' as the country.
--
-- Expected output
--   Columns: product_name, supplier_name, supplier_country. Sort by
--   supplier_name, then product_name.
-- =============================================================================

-- Approach
--   An INNER JOIN would silently drop the house-brand products.
--   LEFT JOIN keeps them; COALESCE replaces the resulting NULLs.

SELECT
    p.product_name,
    COALESCE(s.supplier_name, 'House brand') AS supplier_name,
    COALESCE(s.country, '-')                 AS supplier_country
FROM products AS p
LEFT JOIN suppliers AS s
       ON s.supplier_id = p.supplier_id
ORDER BY supplier_name, p.product_name;
