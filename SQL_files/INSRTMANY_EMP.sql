START TRANSACTION;
INSERT INTO Employee
(name,age,salary,designation,joining_date)
VALUES
('Varun',25,32000,'Developer','2025-02-01'),
('Neha',27,42000,'Tester','2025-02-02');
SELECT ROW_COUNT() AS inserted_rows;
ROLLBACK;