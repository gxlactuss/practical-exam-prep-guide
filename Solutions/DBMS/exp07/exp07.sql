-- Experiment 7: Nested queries and complex queries.
-- Tables from the lab manual: Employee(EmpID, EmpName, Department, Salary, Age), Employee_BKP, Department(DeptName).
-- Finance has no employees, so NOT EXISTS finds it.
-- Run as a normal script too:  mysql -u root < exp07.sql

DROP DATABASE IF EXISTS lab7_company;
CREATE DATABASE lab7_company;
USE lab7_company;

CREATE TABLE Department (
  DeptName VARCHAR(30) PRIMARY KEY
);
CREATE TABLE Employee (
  EmpID      INT PRIMARY KEY,
  EmpName    VARCHAR(30) NOT NULL,
  Department VARCHAR(30),
  Salary     DECIMAL(10,2),
  Age        INT
);
CREATE TABLE Employee_BKP LIKE Employee;
INSERT INTO Department VALUES ('IT'), ('HR'), ('Sales'), ('Finance');
INSERT INTO Employee VALUES
  (1, 'Amit Sharma',  'IT',    75000, 34),
  (2, 'Neha Joshi',   'IT',    62000, 29),
  (3, 'Rahul Verma',  'HR',    45000, 41),
  (4, 'Priya Nair',   'HR',    38000, 27),
  (5, 'Sandeep Rao',  'Sales', 52000, 33),
  (6, 'Kavita Patil', 'Sales', 58000, 38),
  (7, 'Rohan Mehta',  'IT',    48000, 25),
  (8, 'Anita Desai',  'HR',    51000, 36);

-- @shot 1-tables
SELECT * FROM Employee;
SELECT * FROM Department;

-- @shot 2-single-row
SELECT EmpName, Salary
FROM Employee
WHERE Salary > (SELECT Salary FROM Employee WHERE EmpName = 'Amit Sharma');

SELECT EmpName, Salary
FROM Employee
WHERE Salary > (SELECT Salary FROM Employee WHERE EmpName = 'Neha Joshi');

SELECT EmpName, Salary
FROM Employee
WHERE Salary > (SELECT Salary FROM Employee WHERE Department = 'HR');

-- @shot 3-in-not-in
SELECT EmpName, Department, Salary
FROM Employee
WHERE Department IN (SELECT Department FROM Employee WHERE Salary > 60000);

SELECT EmpName, Department, Salary
FROM Employee
WHERE Department NOT IN (SELECT Department FROM Employee WHERE Salary > 60000);

-- @shot 4-exists
SELECT COUNT(*) AS rows_returned
FROM Employee E
WHERE EXISTS (SELECT * FROM Employee WHERE Department = 'IT');

SELECT COUNT(*) AS rows_returned
FROM Employee E
WHERE EXISTS (SELECT * FROM Employee WHERE Department = 'Legal');

SELECT D.DeptName
FROM Department D
WHERE EXISTS (SELECT * FROM Employee E WHERE E.Department = D.DeptName);

SELECT D.DeptName
FROM Department D
WHERE NOT EXISTS (SELECT * FROM Employee E WHERE E.Department = D.DeptName);

-- @shot 5-any-all
SELECT EmpName, Salary FROM Employee
WHERE Salary > ANY (SELECT Salary FROM Employee WHERE Department = 'HR');

SELECT EmpName, Salary FROM Employee
WHERE Salary > ALL (SELECT Salary FROM Employee WHERE Department = 'HR');

SELECT EmpName, Department FROM Employee
WHERE Department = ANY (SELECT Department FROM Employee WHERE Salary > 60000);

-- @shot 6-correlated
SELECT E1.EmpID, E1.EmpName, E1.Department, E1.Salary
FROM Employee E1
WHERE E1.Salary > (SELECT AVG(E2.Salary)
                   FROM Employee E2
                   WHERE E2.Department = E1.Department);

SELECT Department, ROUND(AVG(Salary), 2) AS dept_avg
FROM Employee GROUP BY Department;

-- @shot 7-not-in-null
CREATE TABLE Trainee (
  TraineeName VARCHAR(30),
  Department  VARCHAR(30)
);
INSERT INTO Trainee VALUES ('Isha Kulkarni', 'IT'), ('Varun Gupta', NULL);
SELECT * FROM Trainee;

SELECT DeptName FROM Department
WHERE DeptName NOT IN (SELECT Department FROM Trainee);

SELECT DeptName FROM Department
WHERE DeptName NOT IN (SELECT Department FROM Trainee WHERE Department IS NOT NULL);

SELECT DeptName FROM Department D
WHERE NOT EXISTS (SELECT * FROM Trainee T WHERE T.Department = D.DeptName);

-- @shot 8-subquery-vs-join
SELECT EmpName FROM Employee
WHERE Department IN (SELECT DeptName FROM Department);

SELECT E.EmpName
FROM Employee E JOIN Department D ON E.Department = D.DeptName;

-- @shot 9-insert-subquery
INSERT INTO Employee_BKP
SELECT * FROM Employee WHERE Salary > 60000;
SELECT * FROM Employee_BKP;

INSERT INTO Employee_BKP
SELECT * FROM Employee WHERE EmpID NOT IN (SELECT EmpID FROM Employee_BKP);
SELECT COUNT(*) AS rows_in_backup FROM Employee_BKP;

-- @shot 10-update-subquery
UPDATE Employee
SET Salary = Salary * 1.10
WHERE Department IN (SELECT Department FROM Employee WHERE Department = 'IT');

UPDATE Employee
SET Salary = Salary * 1.10
WHERE Department IN
  (SELECT Department
   FROM (SELECT Department FROM Employee WHERE Department = 'IT') AS Temp);
SELECT EmpName, Department, Salary FROM Employee;

-- @shot 11-delete-error
DELETE FROM Employee
WHERE Department IN (SELECT Department FROM Employee WHERE Department = 'Sales');

-- @shot 12-delete-fix
DELETE FROM Employee
WHERE Department IN
  (SELECT Department
   FROM (SELECT Department FROM Employee WHERE Department = 'Sales') AS Temp);
SELECT EmpName, Department FROM Employee;
