-- =============================================================================
-- I32 · ROW_NUMBER vs RANK vs DENSE_RANK
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 18. Window Functions
-- Concepts   : ROW_NUMBER, RANK, DENSE_RANK, PARTITION BY
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Within each department, rank employees by hire year (earliest first)
--   using ROW_NUMBER, RANK and DENSE_RANK side by side, so the difference
--   in how they treat ties is visible.
--
-- Expected output
--   Columns: department, employee_name, hire_year, row_num, rnk,
--   dense_rnk. Sort by department, row_num.
-- =============================================================================

-- Approach
--   For tied values:
--     ROW_NUMBER → 1, 2, 3, 4  (always unique, ties broken arbitrarily unless ordered)
--     RANK       → 1, 2, 2, 4  (ties share a rank, then a gap)
--     DENSE_RANK → 1, 2, 2, 3  (ties share a rank, no gap)
--   PARTITION BY restarts the numbering for each department.
--   Window functions do NOT collapse rows like GROUP BY does.

SELECT
    department,
    first_name || ' ' || last_name           AS employee_name,
    EXTRACT(YEAR FROM hire_date)::int        AS hire_year,
    ROW_NUMBER() OVER w                      AS row_num,
    RANK()       OVER w                      AS rnk,
    DENSE_RANK() OVER w                      AS dense_rnk
FROM employees
WINDOW w AS (PARTITION BY department ORDER BY EXTRACT(YEAR FROM hire_date))
ORDER BY department, row_num;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   Salary ranking of Sales Associates (no ties, so all three functions
--   agree here).
-- -----------------------------------------------------------------------------
SELECT first_name || ' ' || last_name AS employee_name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num,
       RANK()       OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rnk
FROM employees
WHERE job_title = 'Sales Associate'
ORDER BY salary DESC;
