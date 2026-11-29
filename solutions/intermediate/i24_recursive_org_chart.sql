-- =============================================================================
-- I24 · Company Org Chart (Recursive CTE)
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Hard)
-- Topic      : 15. Common Table Expressions (CTEs)
-- Concepts   : WITH RECURSIVE, hierarchy traversal
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Build the reporting hierarchy starting from the CEO. For each
--   employee show their level (CEO = 1), and the full reporting path from
--   the CEO down to them, e.g. Olivia Bennett > Marcus Hale > Sophie
--   Laurent.
--
-- Expected output
--   Columns: level, employee_id, employee_name, job_title,
--   reporting_path. Sort by reporting_path.
-- =============================================================================

-- Approach
--   A recursive CTE has two parts joined by UNION ALL:
--     1. Anchor member   — the starting row(s): the CEO (manager_id IS NULL).
--     2. Recursive member — joins the CTE to employees to find the next level down.
--   PostgreSQL repeats step 2 until it returns no new rows.
--   Sorting by the path string displays the tree in a readable, nested order.

WITH RECURSIVE org AS (
    -- anchor: the top of the tree
    SELECT
        employee_id,
        first_name || ' ' || last_name                 AS employee_name,
        job_title,
        1                                              AS level,
        CAST(first_name || ' ' || last_name AS TEXT)   AS reporting_path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- recursive step: direct reports of the rows found so far
    SELECT
        e.employee_id,
        e.first_name || ' ' || e.last_name,
        e.job_title,
        org.level + 1,
        org.reporting_path || ' > ' || e.first_name || ' ' || e.last_name
    FROM employees AS e
    JOIN org ON e.manager_id = org.employee_id
)
SELECT
    level,
    employee_id,
    employee_name,
    job_title,
    reporting_path
FROM org
ORDER BY reporting_path;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Indented view: REPEAT() adds two spaces per level for a tree-like
--   display.
-- -----------------------------------------------------------------------------
WITH RECURSIVE org AS (
    SELECT employee_id, first_name || ' ' || last_name AS name,
           1 AS level, ARRAY[employee_id] AS path
    FROM employees WHERE manager_id IS NULL
    UNION ALL
    SELECT e.employee_id, e.first_name || ' ' || e.last_name,
           org.level + 1, org.path || e.employee_id
    FROM employees e
    JOIN org ON e.manager_id = org.employee_id
)
SELECT REPEAT('  ', level - 1) || name AS org_chart
FROM org
ORDER BY path;
