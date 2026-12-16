INSERT INTO Department VALUES
(10,'Engineering'), (20,'Quality Assurance'),
(30,'Operations'), (40,'Finance');
INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,
 joining_date,email)
VALUES
(1,'Kiran',30,60000,'Manager',10,NULL,
 '2021-01-10','kiran@example.com'),
(2,'Arjun',35,75000,'Manager',30,NULL,
 '2020-03-15','arjun@example.com');
INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,
 joining_date,email)
VALUES
(3,'Rahul',25,35000,'Developer',10,1,
 '2023-06-01','rahul@example.com'),
(4,'Priya',28,45000,'Tester',20,1,
 '2022-08-12','priya@example.com'),
(5,'Sneha',24,30000,'Developer',10,1,
 '2024-01-08',NULL),
(6,'Meera',29,50000,'Analyst',NULL,2,
 '2022-11-05','meera@example.com');
