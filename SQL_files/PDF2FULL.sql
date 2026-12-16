-- DDL
CREATE TABLE emp_schema (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    age INT CHECK (age >= 18),
    salary DECIMAL(10,2) DEFAULT 30000.00,
    city VARCHAR(40) DEFAULT 'Bangalore'
) ENGINE=InnoDB;
SHOW TABLES;
DESCRIBE emp_schema;
SHOW CREATE TABLE emp_schema;

-- Add, change and rename columns

ALTER TABLE emp_schema ADD phone VARCHAR(15);
ALTER TABLE emp_schema MODIFY phone VARCHAR(20);
ALTER TABLE emp_schema RENAME COLUMN phone TO mobile;
DESCRIBE emp_schema;
-- ADD creates a new column; MODIFY changes its definition; RENAME COLUMN changes the name.

ALTER TABLE emp_schema ALTER COLUMN city SET DEFAULT 'Pune';
ALTER TABLE emp_schema ALTER COLUMN city DROP DEFAULT;
ALTER TABLE emp_schema
    ADD CONSTRAINT chk_salary CHECK (salary >= 0);
ALTER TABLE emp_schema DROP CHECK chk_salary;

-- Remove a column; rename the entire table

ALTER TABLE emp_schema DROP COLUMN mobile;
RENAME TABLE emp_schema TO emp_schema_v2;
SHOW TABLES;
RENAME TABLE emp_schema_v2 TO emp_schema;

-- TRUNCATE: empty the entire table
INSERT INTO emp_schema (name, age) VALUES ('Demo', 25);
SELECT COUNT(*) FROM emp_schema;
TRUNCATE TABLE emp_schema;
SELECT COUNT(*) FROM emp_schema;


-- DROP: remove an object
DROP TABLE emp_schema;
SHOW TABLES;-- Only if you intentionally want to remove a practice database:-- DROP DATABASE sql_training;

-- CREATE VIEW and CREATE INDEX
CREATE VIEW high_earners AS
SELECT emp_id, emp_name, salary
FROM employees WHERE salary >= 60000;
SELECT * FROM high_earners ORDER BY emp_id;
DROP VIEW high_earners;
CREATE INDEX idx_emp_salary ON employees(salary);
SHOW INDEX FROM employees;
DROP INDEX idx_emp_salary ON employees;

-- Delete one employee only (preview first):
SELECT * FROM employees WHERE emp_id = 106;
START TRANSACTION;
DELETE FROM employees WHERE emp_id = 106;
ROLLBACK;-- Examples only: never run on your practice core tables.-- TRUNCATE TABLE employees;-- DROP TABLE employees;

-- Insert one row and multiple rows
START TRANSACTION;
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (107, 'Vijay', 1, 48000, 'Bangalore');
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city) VALUES
(108, 'Divya', 2, 52000, 'Mysore'),
(109, 'Suman', NULL, 42000, NULL);
SELECT emp_id, emp_name, salary
FROM employees WHERE emp_id >= 107
ORDER BY emp_id;
ROLLBACK;

-- UPDATE table_name SET column = value WHERE condition;
SELECT * FROM employees WHERE emp_id = 101;
START TRANSACTION;
UPDATE employees SET salary = 65000 WHERE emp_id = 101;
UPDATE employees SET city = 'Mysore', dept_id = 2
WHERE emp_id = 101;
SELECT * FROM employees WHERE emp_id = 101;
ROLLBACK;

-- DELETE FROM table_name WHERE condition;
START TRANSACTION;
DELETE FROM employees WHERE emp_id = 106;
SELECT COUNT(*) AS remaining FROM employees;
ROLLBACK;
SELECT COUNT(*) AS restored FROM employees;

CREATE TABLE employee_archive LIKE employees;
INSERT INTO employee_archive
SELECT * FROM employees WHERE salary >= 60000;
SELECT emp_id, emp_name FROM employee_archive
ORDER BY emp_id;

-- INSERT ... ON DUPLICATE KEY UPDATE: insert or update
START TRANSACTION;
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (101, 'Asha', 1, 62000, 'Bangalore')
ON DUPLICATE KEY UPDATE salary = 62000;
SELECT salary FROM employees WHERE emp_id = 101;
ROLLBACK;

-- REPLACE: replace a conflicting row
REPLACE INTO employee_archive
(emp_id, emp_name, dept_id, salary, city)
VALUES (101, 'Asha', 1, 63000, 'Bangalore');
SELECT salary FROM employee_archive WHERE emp_id = 101;
DROP TABLE employee_archive;

-- Read all columns, specific columns and aliases
SELECT * FROM employees ORDER BY emp_id;
SELECT emp_name, salary FROM employees
ORDER BY emp_id;
SELECT emp_name AS employee,
       salary AS monthly_salary
FROM employees ORDER BY emp_id;
SELECT DISTINCT dept_id FROM employees
ORDER BY dept_id;

-- Salary filter
SELECT emp_name FROM employees WHERE salary >= 55000;-- Multiple conditions
SELECT emp_name FROM employees
WHERE city = 'Bangalore' AND salary > 55000;
SELECT emp_name FROM employees
WHERE city = 'Pune' OR city = 'Mysore';
SELECT emp_name FROM employees
WHERE salary BETWEEN 45000 AND 55000;
SELECT emp_name FROM employees WHERE dept_id IN (1, 3);
SELECT emp_name FROM employees WHERE emp_name LIKE 'A%';
SELECT emp_name FROM employees WHERE dept_id IS NULL;

-- Sorting and pagination
SELECT emp_name, salary FROM employees
ORDER BY salary DESC, emp_id ASC LIMIT 3;
SELECT emp_name FROM employees
ORDER BY emp_id LIMIT 2 OFFSET 2;

-- Useful built-in functions
SELECT UPPER(emp_name), LOWER(city),
       CHAR_LENGTH(emp_name), ROUND(salary, 0)
FROM employees WHERE emp_id = 101;
SELECT NOW() AS current_datetime, CURDATE() AS today;
SELECT emp_name, COALESCE(city, 'Unknown') AS city_name
FROM employees WHERE emp_id = 106;


-- 76. AGGREGATE FUNCTIONS, GROUP BY AND HAVING

USE EmployeeDB;

SELECT COUNT(*) AS total,
       COUNT(dept_id) AS assigned,
       SUM(salary) AS total_salary,
       ROUND(AVG(salary), 2) AS avg_salary,
       MIN(salary) AS min_salary,
       MAX(salary) AS max_salary
FROM Employee;

-- GROUP BY DEPARTMENT

SELECT dept_id,
       COUNT(*) AS employee_count,
       ROUND(AVG(salary), 2) AS avg_salary
FROM Employee
WHERE dept_id IS NOT NULL
GROUP BY dept_id
HAVING COUNT(*) >= 2
ORDER BY dept_id;


-- 77. INNER JOIN, LEFT JOIN AND RIGHT JOIN

USE EmployeeDB;

-- INNER JOIN

SELECT e.name, d.dept_name
FROM Employee e
INNER JOIN Department d
ON e.dept_id = d.dept_id
ORDER BY e.eid;

-- LEFT JOIN

SELECT e.name, d.dept_name
FROM Employee e
LEFT JOIN Department d
ON e.dept_id = d.dept_id
ORDER BY e.eid;

-- RIGHT JOIN

SELECT e.name, d.dept_name
FROM Employee e
RIGHT JOIN Department d
ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.eid;


-- 78. CROSS JOIN AND SUBQUERIES

USE EmployeeDB;

-- CROSS JOIN

SELECT COUNT(*) AS pairs
FROM Employee
CROSS JOIN Department;

-- DISPLAY DEPARTMENTS WITHOUT EMPLOYEES

SELECT d.dept_name
FROM Department d
LEFT JOIN Employee e
ON e.dept_id = d.dept_id
WHERE e.eid IS NULL;


-- SUBQUERY: EMPLOYEES EARNING ABOVE AVERAGE

SELECT name, salary
FROM Employee
WHERE salary > (
    SELECT AVG(salary)
    FROM Employee
)
ORDER BY salary DESC;


-- IN SUBQUERY

SELECT name
FROM Employee
WHERE dept_id IN (
    SELECT dept_id
    FROM Department
    WHERE dept_name = 'IT'
);


-- EXISTS SUBQUERY

SELECT d.dept_name
FROM Department d
WHERE EXISTS (
    SELECT 1
    FROM Employee e
    WHERE e.dept_id = d.dept_id
);


-- 79. UNION AND UNION ALL

USE EmployeeDB;

-- UNION

SELECT dept_id FROM Employee
WHERE dept_id IS NOT NULL
UNION
SELECT dept_id FROM Department
ORDER BY dept_id;

-- UNION ALL

SELECT dept_id FROM Employee
WHERE dept_id IS NOT NULL
UNION ALL
SELECT dept_id FROM Department
ORDER BY dept_id;


-- FULL OUTER JOIN EQUIVALENT IN MYSQL

SELECT e.name, d.dept_name
FROM Employee e
LEFT JOIN Department d
ON e.dept_id = d.dept_id

UNION ALL

SELECT e.name, d.dept_name
FROM Department d
LEFT JOIN Employee e
ON e.dept_id = d.dept_id
WHERE e.eid IS NULL;


-- 80. CTE AND WINDOW FUNCTION

-- CTE

WITH avg_pay AS (
    SELECT AVG(salary) AS av
    FROM Employee
)
SELECT e.name
FROM Employee e
CROSS JOIN avg_pay
WHERE e.salary > avg_pay.av;


-- WINDOW FUNCTION

SELECT name, salary,
       RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM Employee
ORDER BY salary_rank;


-- 81. TRANSACTIONS, COMMIT AND ROLLBACK

USE EmployeeDB;

-- STEP 1: CREATE BANK ACCOUNT TABLE

CREATE TABLE bank_accounts (
    account_id INT PRIMARY KEY,
    holder VARCHAR(40) NOT NULL,
    balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0)
) ENGINE=InnoDB;

-- INSERT BANK ACCOUNT RECORDS

INSERT INTO bank_accounts VALUES
(1, 'Asha', 10000),
(2, 'Ravi', 5000);


-- STEP 2: TRANSFER 2000 AS A SINGLE TRANSACTION

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance - 2000
WHERE account_id = 1;

UPDATE bank_accounts
SET balance = balance + 2000
WHERE account_id = 2;

SELECT * FROM bank_accounts
ORDER BY account_id;

-- COMMIT CHANGES

COMMIT;


-- 82. ROLLBACK, SAVEPOINT AND AUTOCOMMIT

USE EmployeeDB;

-- ROLLBACK

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance - 1000
WHERE account_id = 1;

ROLLBACK;

SELECT * FROM bank_accounts
ORDER BY account_id;


-- SAVEPOINT

START TRANSACTION;

UPDATE bank_accounts
SET balance = balance + 500
WHERE account_id = 1;

SAVEPOINT after_deposit;

UPDATE bank_accounts
SET balance = balance - 1000
WHERE account_id = 2;

ROLLBACK TO SAVEPOINT after_deposit;

RELEASE SAVEPOINT after_deposit;

COMMIT;

SELECT * FROM bank_accounts
ORDER BY account_id;


-- AUTOCOMMIT

SELECT @@autocommit;

SET autocommit = 0;

UPDATE bank_accounts
SET balance = balance + 100
WHERE account_id = 1;

ROLLBACK;

SET autocommit = 1;

-- Set an isolation level for the next transaction
SELECT @@transaction_isolation;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT * FROM bank_accounts WHERE account_id = 1
FOR UPDATE;
ROLLBACK;


-- 83. CREATE USER, GRANT AND REVOKE

USE EmployeeDB;

-- CREATE USER

CREATE USER 'sql_student_demo'@'localhost'
IDENTIFIED BY 'Replace_With_Strong_Password123!';

-- GRANT SELECT PERMISSION

GRANT SELECT ON EmployeeDB.Employee
TO 'sql_student_demo'@'localhost';

-- DISPLAY USER PRIVILEGES

SHOW GRANTS FOR 'sql_student_demo'@'localhost';


-- TEST USER ACCESS (RUN IN A SEPARATE CONNECTION)

-- SELECT COMMAND

SELECT name, salary
FROM Employee;

-- UPDATE COMMAND

UPDATE Employee
SET salary = 80000
WHERE eid = 1;


-- GRANT UPDATE PERMISSION

GRANT UPDATE ON EmployeeDB.Employee
TO 'sql_student_demo'@'localhost';


-- REVOKE UPDATE PERMISSION

REVOKE UPDATE ON EmployeeDB.Employee
FROM 'sql_student_demo'@'localhost';

-- DISPLAY FINAL PRIVILEGES

SHOW GRANTS FOR 'sql_student_demo'@'localhost';

Role: reusable collection of privileges
SQL
CREATE ROLE 'sql_readers_demo';
GRANT SELECT ON sql_training.departments
TO 'sql_readers_demo';
GRANT 'sql_readers_demo' TO 'sql_student_demo'@'localhost';
SET DEFAULT ROLE 'sql_readers_demo'
TO 'sql_student_demo'@'localhost';

REVOKE 'sql_readers_demo'
FROM 'sql_student_demo'@'localhost';
REVOKE SELECT ON sql_training.employees
FROM 'sql_student_demo'@'localhost';
ALTER USER 'sql_student_demo'@'localhost'
IDENTIFIED BY 'REPLACE_WITH_A_NEW_STRONG_PASSWORD';
DROP USER 'sql_student_demo'@'localhost';
DROP ROLE 'sql_readers_demo';

-- A complete CRUD transaction

START TRANSACTION;-- Create
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (110, 'Priya', 1, 58000, 'Bangalore');-- Read
SELECT * FROM employees WHERE emp_id = 110;-- Update
UPDATE employees SET salary = 61000 WHERE emp_id = 110;
SELECT emp_name, salary FROM employees WHERE emp_id = 110;-- Delete
DELETE FROM employees WHERE emp_id = 110;
SELECT COUNT(*) AS found FROM employees WHERE emp_id = 110;
COMMIT;

EXPLAIN SELECT emp_id, emp_name
FROM employees WHERE emp_id = 101;

