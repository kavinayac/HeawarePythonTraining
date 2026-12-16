-- 28. Sort by one column
SELECT name, salary FROM Employee
ORDER BY salary DESC;

-- 29. Sort by multiple columns
SELECT name, designation, salary FROM Employee
ORDER BY designation ASC, salary DESC, eid ASC;

-- 30. Get the top three salaries
SELECT name, salary FROM Employee
ORDER BY salary DESC, eid ASC LIMIT 3;

-- 31. Pagination with LIMIT and OFFSET
SELECT eid, name FROM Employee
ORDER BY eid LIMIT 2 OFFSET 2;

-- 32. Unique values
SELECT DISTINCT designation FROM Employee
ORDER BY designation;

-- 33. Update one employee by ID
START TRANSACTION;
SELECT eid,name,salary FROM Employee WHERE eid=3;
UPDATE Employee SET salary=50000 WHERE eid=3;
SELECT eid,name,salary FROM Employee WHERE eid=3;
ROLLBACK;

-- 34. Update multiple columns
START TRANSACTION;
UPDATE Employee
SET age=29, salary=55000, designation='Senior Tester'
WHERE eid=4;
SELECT * FROM Employee WHERE eid=4;
ROLLBACK;

-- 35. Increase salary for a group
START TRANSACTION;
UPDATE Employee SET salary=salary+5000
WHERE designation='Developer';
SELECT name,salary FROM Employee
WHERE designation='Developer';
ROLLBACK;

-- 36. Delete a single employee
START TRANSACTION;
SELECT * FROM Employee WHERE eid=5;
DELETE FROM Employee WHERE eid=5;
SELECT COUNT(*) FROM Employee;
ROLLBACK;

-- 37. Delete by condition
START TRANSACTION;
SELECT eid,name FROM Employee WHERE salary < 40000;
DELETE FROM Employee WHERE eid IN (3,5);
SELECT COUNT(*) FROM Employee;
ROLLBACK;

-- 38. Delete all records in a disposable table
CREATE TABLE Employee_DeleteLab (eid INT PRIMARY KEY);
INSERT INTO Employee_DeleteLab SELECT eid FROM Employee;
START TRANSACTION;
DELETE FROM Employee_DeleteLab WHERE eid IN (1,2,3,4,5,6);
SELECT COUNT(*) FROM Employee_DeleteLab;
ROLLBACK;
DROP TABLE Employee_DeleteLab;