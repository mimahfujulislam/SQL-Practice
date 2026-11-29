-- =============================================================================
-- Meridian Market — Load data from the CSV files (alternative setup)
-- Dialect : PostgreSQL 13+ (psql client required for \copy)
--
-- Use this if you prefer loading the raw CSV files instead of running
-- setup/database_setup.sql. Both produce exactly the same database.
--
-- IMPORTANT: run it from the REPOSITORY ROOT so the relative paths resolve:
--
--   cd sql-practice-lab
--   psql -d meridian_market -f setup/load_from_csv.sql
--
-- \copy reads files on YOUR machine (client side), so no superuser rights
-- are needed. Empty CSV fields are loaded as NULL.
-- =============================================================================

\set ON_ERROR_STOP on
SET client_min_messages = WARNING;

-- 1. Create (or re-create) the empty tables
\i dataset/schema.sql

-- 2. Load parents before children so foreign keys are satisfied
\copy categories  FROM 'dataset/csv/categories.csv'  WITH (FORMAT csv, HEADER true)
\copy suppliers   FROM 'dataset/csv/suppliers.csv'   WITH (FORMAT csv, HEADER true)
\copy products    FROM 'dataset/csv/products.csv'    WITH (FORMAT csv, HEADER true)
\copy customers   FROM 'dataset/csv/customers.csv'   WITH (FORMAT csv, HEADER true)
\copy employees   FROM 'dataset/csv/employees.csv'   WITH (FORMAT csv, HEADER true)
\copy orders      FROM 'dataset/csv/orders.csv'      WITH (FORMAT csv, HEADER true)
\copy order_items FROM 'dataset/csv/order_items.csv' WITH (FORMAT csv, HEADER true)
\copy payments    FROM 'dataset/csv/payments.csv'    WITH (FORMAT csv, HEADER true)
\copy reviews     FROM 'dataset/csv/reviews.csv'     WITH (FORMAT csv, HEADER true)

ANALYZE;

-- 3. Verify: expected counts are 8, 12, 60, 260, 18, 1697, 3444, 1719, 585
SELECT 'categories'  AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL SELECT 'suppliers',   COUNT(*) FROM suppliers
UNION ALL SELECT 'products',    COUNT(*) FROM products
UNION ALL SELECT 'customers',   COUNT(*) FROM customers
UNION ALL SELECT 'employees',   COUNT(*) FROM employees
UNION ALL SELECT 'orders',      COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments',    COUNT(*) FROM payments
UNION ALL SELECT 'reviews',     COUNT(*) FROM reviews;
