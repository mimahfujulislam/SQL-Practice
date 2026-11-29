-- =============================================================================
-- I39 · Salary Compared to Department Average
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 18. Window Functions
-- Concepts   : Aggregate window functions (AVG/SUM/COUNT OVER PARTITION BY)
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Show every employee with their salary, their department's average
--   salary, the difference, and what share of the department's payroll
--   they represent.
--
-- Expected output
--   Columns: department, employee_name, salary, dept_avg_salary,
--   diff_from_avg, pct_of_dept_payroll, dept_headcount. Sort by
--   department, salary descending.
-- =============================================================================

-- Approach
--   AVG(salary) OVER (PARTITION BY department) attaches the department average to every
--   row without collapsing them, so detail and summary sit side by side.
--   Doing this with GROUP BY would need a join back to the employees table.

SELECT
    department,
    first_name || ' ' || last_name                                     AS employee_name,
    salary,
    ROUND(AVG(salary) OVER (PARTITION BY department), 2)               AS dept_avg_salary,
    ROUND(salary - AVG(salary) OVER (PARTITION BY department), 2)      AS diff_from_avg,
    ROUND(salary * 100 / SUM(salary) OVER (PARTITION BY department), 1) AS pct_of_dept_payroll,
    COUNT(*) OVER (PARTITION BY department)                            AS dept_headcount
FROM employees
ORDER BY department, salary DESC;
