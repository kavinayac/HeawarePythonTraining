-- 1. Check version and active SQL mode
SELECT VERSION() AS mysql_version;
SELECT @@SESSION.sql_mode AS sql_mode;
SELECT @@SESSION.foreign_key_checks AS fk_enabled;

-- 2. Create and select a dedicated database
CREATE DATABASE IF NOT EXISTS ConstraintsTrainingDB;
USE ConstraintsTrainingDB;
SELECT DATABASE() AS active_database;
SHOW TABLES;

-- 3. Create a simple trial table
CREATE TABLE TrialLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
DESC TrialLab;
SHOW CREATE TABLE TrialLab;

-- 4. Create a primary key in a table
CREATE TABLE PrimaryKeyLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100)
) ENGINE=InnoDB;
INSERT INTO PrimaryKeyLab VALUES (1,'Rahul'),(2,'Priya');
SELECT * FROM PrimaryKeyLab ORDER BY eid;

-- 5. Attempt duplicate and NULL keys
INSERT INTO PrimaryKeyLab VALUES (1,'Kiran');
INSERT INTO PrimaryKeyLab VALUES (NULL,'Sneha');

-- 6. Use the key for CRUD
SELECT * FROM PrimaryKeyLab WHERE eid=1;
UPDATE PrimaryKeyLab SET name='Rahul Kumar' WHERE eid=1;
SELECT * FROM PrimaryKeyLab WHERE eid=1;

-- 7. Define two unique constraints
CREATE TABLE UniqueLab (
    eid INT PRIMARY KEY,
    employee_code VARCHAR(10) NOT NULL,
    email VARCHAR(100),
    UNIQUE KEY uq_ul_code (employee_code),
    UNIQUE KEY uq_ul_email (email)
) ENGINE=InnoDB;
INSERT INTO UniqueLab VALUES
(1,'E001','rahul@lab.test'),(2,'E002','priya@lab.test');

-- 8. Duplicate email or employee code
INSERT INTO UniqueLab VALUES (3,'E003','rahul@lab.test');
INSERT INTO UniqueLab VALUES (4,'E002','neha@lab.test');

-- 9. Multiple NULLs are allowed on nullable UNIQUE
INSERT INTO UniqueLab VALUES
(5,'E005',NULL),(6,'E006',NULL);
SELECT eid,employee_code,email FROM UniqueLab ORDER BY eid;

-- 10. Define required and optional columns
CREATE TABLE NotNullLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    phone VARCHAR(20) NULL
) ENGINE=InnoDB;
INSERT INTO NotNullLab VALUES (1,'Rahul',35000,NULL);

-- 11. Try NULL and omitted required data
INSERT INTO NotNullLab VALUES (2,NULL,40000,'9876500000');
INSERT INTO NotNullLab (id,name) VALUES (3,'Priya');

-- 12. Empty string is not NULL
INSERT INTO NotNullLab VALUES (4,'',0,NULL);
SELECT id, name, salary FROM NotNullLab ORDER BY id;

-- 13. Enforce age and salary limits
CREATE TABLE CheckLab (
    eid INT PRIMARY KEY,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_cl_age CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_cl_salary CHECK (salary >= 25000)
) ENGINE=InnoDB;
INSERT INTO CheckLab VALUES (1,25,35000);

-- 14. Reject age and salary violations
INSERT INTO CheckLab VALUES (2,17,35000);
INSERT INTO CheckLab VALUES (3,30,20000);
UPDATE CheckLab SET salary=10000 WHERE eid=1;

-- 15. CHECK with a nullable value
CREATE TABLE CheckNullLab (
    id INT PRIMARY KEY,
    age INT CHECK (age >= 18)
) ENGINE=InnoDB;
INSERT INTO CheckNullLab VALUES (1,NULL);
SELECT * FROM CheckNullLab;

-- 16. Define defaults for employee fields
CREATE TABLE DefaultLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    designation VARCHAR(30) NOT NULL DEFAULT 'Trainee',
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    city VARCHAR(50) DEFAULT 'Bengaluru'
) ENGINE=InnoDB;

-- 17. Insert using omitted columns or DEFAULT keyword
INSERT INTO DefaultLab(eid,name) VALUES (1,'Rahul');
INSERT INTO DefaultLab(eid,name,designation,salary,city)
VALUES (2,'Priya',DEFAULT,45000,NULL);
SELECT * FROM DefaultLab ORDER BY eid;

-- 18. Default does not relax other constraints
INSERT INTO DefaultLab(eid,name,designation)
VALUES (3,'Kiran',NULL);
UPDATE DefaultLab SET salary=DEFAULT WHERE eid=2;
SELECT salary FROM DefaultLab WHERE eid=2;

-- 19. Create an automatic employee ID
CREATE TABLE AutoIdLab (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
INSERT INTO AutoIdLab(name) VALUES ('Rahul'),('Priya');
SELECT * FROM AutoIdLab ORDER BY eid;
SELECT LAST_INSERT_ID() AS first_generated_id;

-- 20. Deleting an ID does not reset the counter
DELETE FROM AutoIdLab WHERE eid=2;
INSERT INTO AutoIdLab(name) VALUES ('Sneha');
SELECT * FROM AutoIdLab ORDER BY eid;

-- 21. Create a parent and child with restrictive action
CREATE TABLE DeptRestrict (
    dept_id INT PRIMARY KEY, dept_name VARCHAR(50) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE EmpRestrict (
    eid INT PRIMARY KEY, name VARCHAR(100), dept_id INT,
    CONSTRAINT fk_er_dept FOREIGN KEY (dept_id)
        REFERENCES DeptRestrict(dept_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;
INSERT INTO DeptRestrict VALUES (10,'Engineering'),(20,'QA');
INSERT INTO EmpRestrict VALUES
    (1,'Rahul',10),(2,'Priya',20),(3,'Meera',NULL);

-- 22. Attempt invalid child and parent operations
INSERT INTO EmpRestrict VALUES (4,'Kiran',99);
UPDATE EmpRestrict SET dept_id=99 WHERE eid=1;
DELETE FROM DeptRestrict WHERE dept_id=10;

-- 23. Reassign then remove the old department
START TRANSACTION;
UPDATE EmpRestrict SET dept_id=20 WHERE eid=1;
DELETE FROM DeptRestrict WHERE dept_id=10;
ROLLBACK;

-- 24. Create parent and child with cascade rules
CREATE TABLE DeptCascade (
    dept_id INT PRIMARY KEY
) ENGINE=InnoDB;
CREATE TABLE EmpCascade (
    eid INT PRIMARY KEY, dept_id INT NOT NULL,
    CONSTRAINT fk_ec_dept FOREIGN KEY (dept_id)
    REFERENCES DeptCascade(dept_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;
INSERT INTO DeptCascade VALUES (10),(20);
INSERT INTO EmpCascade VALUES (1,10),(2,10),(3,20);

-- 25. Observe update and delete propagation
START TRANSACTION;
UPDATE DeptCascade SET dept_id=30 WHERE dept_id=10;
SELECT * FROM EmpCascade ORDER BY eid;
DELETE FROM DeptCascade WHERE dept_id=30;
SELECT * FROM EmpCascade ORDER BY eid;
ROLLBACK;

-- 26. Demonstrate SET NULL
CREATE TABLE DeptNull (
    dept_id INT PRIMARY KEY
) ENGINE=InnoDB;
CREATE TABLE EmpNull (
    eid INT PRIMARY KEY, dept_id INT NULL,
    CONSTRAINT fk_en_dept FOREIGN KEY (dept_id)
      REFERENCES DeptNull(dept_id)
      ON DELETE SET NULL ON UPDATE SET NULL
) ENGINE=InnoDB;
INSERT INTO DeptNull VALUES(10),(20);
INSERT INTO EmpNull VALUES(1,10),(2,10),(3,20);
START TRANSACTION;
DELETE FROM DeptNull WHERE dept_id=10;
SELECT * FROM EmpNull ORDER BY eid;
ROLLBACK;

-- 27. Composite PRIMARY KEY
CREATE TABLE EnrollmentLab (
    student_id INT,
    course_id INT,
    enrolled_date DATE NOT NULL,
    PRIMARY KEY (student_id,course_id)
) ENGINE=InnoDB;
INSERT INTO EnrollmentLab VALUES
(1,101,'2026-01-10'),(1,102,'2026-01-10'),
(2,101,'2026-01-11');
INSERT INTO EnrollmentLab VALUES (1,101,'2026-02-01');
USE ConstraintsTrainingDB;
-- 28. Composite UNIQUE with a separate PRIMARY KEY
CREATE TABLE BookingLab (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    room_no INT NOT NULL,
    booking_date DATE NOT NULL,
    UNIQUE KEY uq_bl_room_date (room_no,booking_date)
) ENGINE=InnoDB;
INSERT INTO BookingLab(room_no,booking_date)
VALUES (101,'2026-01-10'),(101,'2026-01-11');

-- Employee Management Schema
CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_dept_name (dept_name)
) ENGINE=InnoDB;
CREATE TABLE Employee (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    designation VARCHAR(50) NOT NULL DEFAULT 'Trainee',
    dept_id INT NULL,
    UNIQUE KEY uq_emp_email (email),
    CONSTRAINT ck_emp_name
        CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT ck_emp_age CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_emp_salary CHECK (salary >= 25000),
    CONSTRAINT fk_emp_department FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 29. Insert departments and employees
INSERT INTO Department VALUES
(10,'Engineering'),(20,'QA'),(30,'Operations'),(40,'Finance');
INSERT INTO Employee(name,email,age,salary,designation,dept_id)
VALUES
('Rahul','rahul@lab.test',25,35000,'Developer',10),
('Priya','priya@lab.test',28,45000,'Tester',20),
('Kiran','kiran@lab.test',30,60000,'Manager',10);
INSERT INTO Employee(name,email,age,dept_id)
VALUES ('Sneha','sneha@lab.test',24,NULL);
SELECT eid,name,age,salary,designation,dept_id
FROM Employee ORDER BY eid;

-- 30. Display department names using LEFT JOIN
SELECT e.name,e.designation,d.dept_name
FROM Employee e LEFT JOIN Department d
ON e.dept_id=d.dept_id
ORDER BY e.eid;

-- 31. PRIMARY KEY, UNIQUE, NOT NULL
INSERT INTO Employee(eid,name,email,age)
VALUES (1,'Duplicate','x@lab.test',25);
INSERT INTO Employee(name,email,age)
VALUES ('Other','rahul@lab.test',25);
INSERT INTO Employee(name,email,age)
VALUES (NULL,'blank@lab.test',25);

-- 32. CHECK: invalid values
INSERT INTO Employee(name,email,age)
VALUES ('  ','space@lab.test',25);
INSERT INTO Employee(name,email,age)
VALUES ('Minor','minor@lab.test',17);
UPDATE Employee SET salary=10000 WHERE eid=1;

-- 33. FOREIGN KEY: invalid parent
INSERT INTO Employee(name,email,age,dept_id)
VALUES ('Unknown dept','unknown@lab.test',25,99);
DELETE FROM Department WHERE dept_id=10;
SELECT COUNT(*) AS employees FROM Employee;

-- 34. Add named constraints to an existing table
CREATE TABLE AlterLab (
    id INT NOT NULL,
    name VARCHAR(80),
    email VARCHAR(120),
    age INT,
    salary DECIMAL(10,2)
) ENGINE=InnoDB;
INSERT INTO AlterLab VALUES(1,'Rahul','r@lab.test',25,35000);
ALTER TABLE AlterLab ADD PRIMARY KEY (id);
ALTER TABLE AlterLab ADD UNIQUE INDEX uq_al_email (email);
ALTER TABLE AlterLab ADD CONSTRAINT ck_al_age CHECK(age>=18);
ALTER TABLE AlterLab MODIFY name VARCHAR(80) NOT NULL;
ALTER TABLE AlterLab ALTER COLUMN salary SET DEFAULT 25000;

-- 35. Remove the rules from the same lab
ALTER TABLE AlterLab DROP INDEX uq_al_email;
ALTER TABLE AlterLab DROP CHECK ck_al_age;
ALTER TABLE AlterLab MODIFY name VARCHAR(80) NULL;
ALTER TABLE AlterLab ALTER COLUMN salary DROP DEFAULT;
ALTER TABLE AlterLab DROP PRIMARY KEY;
SHOW CREATE TABLE AlterLab;

-- Drop and re-add a foreign key in the earlier lab
ALTER TABLE EmpRestrict DROP FOREIGN KEY fk_er_dept;
ALTER TABLE EmpRestrict ADD CONSTRAINT fk_er_dept
FOREIGN KEY(dept_id) REFERENCES DeptRestrict(dept_id)
ON DELETE RESTRICT ON UPDATE RESTRICT;

-- 36. Show table structure, constraints and indexes
DESC Employee;
SHOW CREATE TABLE Employee;
SHOW INDEX FROM Employee;

-- 37. Query the information schema
SELECT constraint_name,constraint_type
FROM information_schema.table_constraints
WHERE table_schema=DATABASE() AND table_name='Employee';
SELECT constraint_name,column_name,referenced_table_name,
       referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema=DATABASE() AND table_name='Employee';

-- 38. Data quality checks before adding constraints
SELECT email,COUNT(*) AS total FROM Employee
GROUP BY email HAVING COUNT(*)>1;
SELECT * FROM Employee WHERE name IS NULL OR age<18;
SELECT e.eid,e.dept_id FROM Employee e
LEFT JOIN Department d ON e.dept_id=d.dept_id
WHERE e.dept_id IS NOT NULL AND d.dept_id IS NULL;

-- STUDENT AND COURSE TABLES
-- 1-4. Student table with all main column rules
CREATE TABLE StudentPractice (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT ck_sp_age CHECK (age BETWEEN 18 AND 30)
) ENGINE=InnoDB;
INSERT INTO StudentPractice(id,name,age,email)
VALUES (1,'Asha',22,'asha@lab.test');-- Expected duplicate email error:
INSERT INTO StudentPractice(id,name,age,email)
VALUES (2,'Other',23,'asha@lab.test');-- Expected age CHECK error:
INSERT INTO StudentPractice(id,name,age,email)
VALUES (2,'Other',15,'other@lab.test');
SELECT id,name,status FROM StudentPractice;

-- 5-6. Course and course enrollment
CREATE TABLE CoursePractice (
 course_id INT PRIMARY KEY, title VARCHAR(80) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE EnrollmentPractice (
 student_id INT, course_id INT,
 PRIMARY KEY(student_id,course_id),
 FOREIGN KEY(student_id) REFERENCES StudentPractice(id),
 FOREIGN KEY(course_id) REFERENCES CoursePractice(course_id)
) ENGINE=InnoDB;
INSERT INTO StudentPractice(id,name,age,email)
VALUES(2,'Ravi',21,'ravi@lab.test');
INSERT INTO CoursePractice VALUES(101,'MySQL');
INSERT INTO EnrollmentPractice VALUES(1,101),(2,101);
INSERT INTO EnrollmentPractice VALUES(1,101);

-- 9-10. Inspect; add and drop a named CHECK
SHOW CREATE TABLE StudentPractice;
SELECT constraint_name,constraint_type
FROM information_schema.table_constraints
WHERE table_schema=DATABASE()
  AND table_name='StudentPractice';
ALTER TABLE StudentPractice
ADD CONSTRAINT ck_sp_status
CHECK (status IN ('Active','Inactive'));
ALTER TABLE StudentPractice DROP CHECK ck_sp_status;