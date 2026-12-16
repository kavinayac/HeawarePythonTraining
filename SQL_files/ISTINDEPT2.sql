INSERT INTO departments (dept_id, dept_name) VALUES
(1, 'IT'), (2, 'HR'), (3, 'Finance'), (4, 'Sales');
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city) VALUES
(101, 'Asha',  1,    60000, 'Bangalore'),
(102, 'Ravi',  2,    45000, 'Mysore'),
(103, 'Neha',  1,    75000, 'Bangalore'),
(104, 'Kiran', 3,    50000, 'Pune'),
(105, 'Meera', 2,    55000, 'Bangalore'),
(106, 'Arjun', NULL, 40000, NULL);
SELECT * FROM employees ORDER BY emp_id;


