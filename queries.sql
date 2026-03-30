-- ============================================================
-- Module 3: SQL & Relational Data - Lab الحل النهائي والمعدل
-- ============================================================

-- Q1: Employee Directory with Departments
SELECT e.first_name, e.last_name, e.title, e.salary, d.name AS department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY department_name ASC, e.salary DESC;

-- Q2: Department Salary Analysis
SELECT d.name AS department_name, SUM(e.salary) AS total_salary
FROM departments d
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.name
HAVING SUM(e.salary) > 150000;

-- Q3: Highest-Paid Employee per Department
SELECT first_name, last_name, department_name, salary
FROM (
    SELECT e.first_name, e.last_name, d.name AS department_name, e.salary,
           RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) as rank
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
) AS ranked
WHERE rank = 1;

-- Q4: Project Staffing Overview
SELECT p.name AS project_name, 
       COUNT(pa.employee_id) AS employee_count, 
       COALESCE(SUM(pa.hours_allocated), 0) AS total_hours
FROM projects p
LEFT JOIN project_assignments pa ON p.project_id = pa.project_id
GROUP BY p.project_id, p.name;

-- Q5: Above-Average Departments
WITH dept_avgs AS (
    SELECT d.name AS department_name, AVG(e.salary) AS dept_avg_salary
    FROM departments d
    JOIN employees e ON d.department_id = e.department_id
    GROUP BY d.name
),
company_avg AS (
    SELECT AVG(salary) AS overall_avg FROM employees
)
SELECT department_name, ROUND(dept_avg_salary, 2) AS dept_avg, ROUND(overall_avg, 2) AS company_avg
FROM dept_avgs, company_avg
WHERE dept_avg_salary > overall_avg;

-- Q6: Running Salary Total
SELECT e.first_name, e.last_name, d.name AS department_name, e.salary, e.hire_date,
       SUM(e.salary) OVER (PARTITION BY e.department_id ORDER BY e.hire_date) AS running_total
FROM employees e
JOIN departments d ON e.department_id = d.department_id;

-- Q7: Unassigned Employees
SELECT e.first_name, e.last_name, d.name AS department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
LEFT JOIN project_assignments pa ON e.employee_id = pa.employee_id
WHERE pa.project_id IS NULL;

-- Q8: Hiring Trends
SELECT TO_CHAR(hire_date, 'YYYY-MM') AS hire_period, COUNT(employee_id) AS hire_count
FROM employees
GROUP BY hire_period
ORDER BY hire_period ASC;

-- Q9: Schema Design — Employee Certifications
-- Part A: Create Tables
CREATE TABLE IF NOT EXISTS certifications (
    certification_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    issuing_org VARCHAR(255),
    level VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS employee_certifications (
    id SERIAL PRIMARY KEY,
    employee_id INT REFERENCES employees(employee_id),
    certification_id INT REFERENCES certifications(certification_id),
    certification_date DATE NOT NULL
);

-- Part B: Insert Data
INSERT INTO certifications (name, issuing_org, level) VALUES
('AWS Certified Solutions Architect', 'Amazon', 'Intermediate'),
('Google Data Analytics Professional', 'Google', 'Beginner'),
('Azure AI Fundamentals', 'Microsoft', 'Beginner');

INSERT INTO employee_certifications (employee_id, certification_id, certification_date) VALUES
(1, 1, '2026-01-15'),
(2, 2, '2026-02-10'),
(3, 3, '2026-03-05'),
(4, 1, '2026-01-20'),
(5, 2, '2026-02-28');

-- Part C: Query Certifications
SELECT e.first_name, e.last_name, c.name AS certification_name, c.issuing_org, ec.certification_date
FROM employees e
JOIN employee_certifications ec ON e.employee_id = ec.employee_id
JOIN certifications c ON ec.certification_id = c.certification_id;