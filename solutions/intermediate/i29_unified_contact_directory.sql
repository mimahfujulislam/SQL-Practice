-- =============================================================================
-- I29 · Unified Contact Directory
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Easy)
-- Topic      : 17. UNION and UNION ALL
-- Concepts   : UNION ALL, literal columns
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Build one contact list containing employees and suppliers, with a
--   column saying which kind of contact each row is.
--
-- Expected output
--   Columns: contact_type, name, email. Sort by contact_type, then name.
-- =============================================================================

-- Approach
--   Each SELECT in a UNION must return the same number of columns with compatible types.
--   Column names come from the FIRST select.
--   UNION ALL keeps every row (fast); UNION also removes duplicates (extra sort/hash step).
--   ORDER BY at the end applies to the combined result.

SELECT
    'Employee'                     AS contact_type,
    first_name || ' ' || last_name AS name,
    email
FROM employees

UNION ALL

SELECT
    'Supplier',
    supplier_name,
    contact_email
FROM suppliers

ORDER BY contact_type, name;
