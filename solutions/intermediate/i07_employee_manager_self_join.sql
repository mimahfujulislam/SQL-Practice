-- =============================================================================
-- I07 · Employees and Their Managers
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 11. LEFT JOIN, RIGHT JOIN and Self Joins
-- Concepts   : Self join, LEFT JOIN
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Show each employee's name and job title alongside their manager's
--   name. The CEO has no manager; show '(none)' for them.
--
-- Expected output
--   Columns: employee_id, employee_name, job_title, manager_name. Sort by
--   employee_id.
-- =============================================================================

-- Approach
--   A self join joins a table to itself using two different aliases.
--   e = the employee, m = the manager row that e.manager_id points to.
--   LEFT JOIN keeps the CEO, whose manager_id is NULL.

SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name               AS employee_name,
    e.job_title,
    COALESCE(m.first_name || ' ' || m.last_name, '(none)') AS manager_name
FROM employees AS e
LEFT JOIN employees AS m
       ON m.employee_id = e.manager_id
ORDER BY e.employee_id;
