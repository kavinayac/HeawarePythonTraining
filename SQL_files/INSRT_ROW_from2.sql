CREATE TEMPORARY TABLE ManagerNames (name VARCHAR(100));
INSERT INTO ManagerNames (name)
SELECT name FROM Employee WHERE designation='Manager';
SELECT * FROM ManagerNames;
DROP TEMPORARY TABLE ManagerNames;