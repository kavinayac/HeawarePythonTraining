CREATE TABLE Employee (
    eid INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL CHECK (age BETWEEN 18 AND 65),
    salary DECIMAL(10,2) NOT NULL CHECK (salary >= 0),
    designation VARCHAR(50) NOT NULL,
    dept_id INT,
    manager_id INT,
    joining_date DATE NOT NULL,
    email VARCHAR(100) UNIQUE,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id),
    FOREIGN KEY (manager_id) REFERENCES Employee(eid)
) ENGINE=InnoDB;
SHOW TABLES;
DESC Employee;