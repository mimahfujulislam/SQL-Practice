-- =============================================================================
-- I06 · Orders Handled by Every Employee
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 11. LEFT JOIN, RIGHT JOIN and Self Joins
-- Concepts   : RIGHT JOIN
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Show every employee and how many orders they handled
--   (orders.employee_id). Employees who handled no orders must appear
--   with 0. Write it with a RIGHT JOIN.
--
-- Expected output
--   Columns: employee_id, employee_name, job_title, orders_handled. Sort
--   by orders_handled descending, then employee_id.
-- =============================================================================

-- Approach
--   A RIGHT JOIN keeps every row of the table on the RIGHT (employees).
--   Any RIGHT JOIN can be rewritten as a LEFT JOIN by swapping the tables;
--   most teams prefer LEFT JOIN for consistency (see the alternative).

SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.job_title,
    COUNT(o.order_id)                  AS orders_handled
FROM orders AS o
RIGHT JOIN employees AS e
        ON e.employee_id = o.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name, e.job_title
ORDER BY orders_handled DESC, e.employee_id;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Equivalent LEFT JOIN with the tables swapped.
-- -----------------------------------------------------------------------------
SELECT e.employee_id, e.first_name || ' ' || e.last_name AS employee_name,
       e.job_title, COUNT(o.order_id) AS orders_handled
FROM employees e
LEFT JOIN orders o ON o.employee_id = e.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name, e.job_title
ORDER BY orders_handled DESC, e.employee_id;
