
/* ==================================
   3) ANALYTICS / REPORTING QUERIES
   ================================== */

USE babysitting_dw;

-- Quick checks
SELECT * FROM customer_dim;
SELECT * FROM club_dim;
SELECT * FROM employee_dim;
SELECT * FROM date_dim;
SELECT * FROM babysitting_fact;

-- a) Monthly revenue by club
SELECT
    d.month_name,
    c.club_name,
    SUM(f.amount_paid) AS monthly_revenue
FROM babysitting_fact f
JOIN club_dim c ON f.club_key = c.club_key
JOIN date_dim d ON f.date_key = d.date_key
GROUP BY d.month_name, c.club_name
ORDER BY d.month_name, monthly_revenue DESC;

-- b) Top 5 employees by revenue
SELECT 
    e.employee_name,
    SUM(f.amount_paid) AS total_earned
FROM babysitting_fact f
JOIN employee_dim e ON f.employee_key = e.employee_key
GROUP BY e.employee_name
ORDER BY total_earned DESC
LIMIT 5;

-- 1) Employees with most weekend jobs (Top 5)
SELECT 
    e.employee_name,
    COUNT(*) AS weekend_jobs
FROM babysitting_fact f
JOIN date_dim d ON f.date_key = d.date_key
JOIN employee_dim e ON f.employee_key = e.employee_key
WHERE d.is_weekend = 'Y'
GROUP BY e.employee_name
ORDER BY weekend_jobs DESC
LIMIT 5;

-- 2) Q1 2024 revenue by club
SELECT
    c.club_name,
    SUM(f.amount_paid) AS q1_revenue
FROM babysitting_fact f
JOIN club_dim c ON f.club_key = c.club_key
JOIN date_dim d ON f.date_key = d.date_key
WHERE d.year = 2024 AND d.quarter = 1
GROUP BY c.club_name
ORDER BY q1_revenue DESC;

-- 3) Club with most distinct customers
SELECT 
    c.club_name,
    COUNT(DISTINCT f.customer_key) AS total_customers
FROM babysitting_fact f
JOIN club_dim c ON f.club_key = c.club_key
GROUP BY c.club_name
ORDER BY total_customers DESC
LIMIT 1;
