-- Experiment 6: Join operations in SQL.
-- Tables from the lab manual: Employee(EmpID, EmpName, DeptID, ...) and Department(DeptID, DeptName, ...).
-- Sandeep has no department (NULL) and Finance (40) has no employees, so outer joins show NULLs.
-- Run as a normal script too:  mysql -u root < exp06.sql

DROP DATABASE IF EXISTS lab6_company;
CREATE DATABASE lab6_company;
USE lab6_company;

CREATE TABLE Department (
  DeptID   INT PRIMARY KEY,
  DeptName VARCHAR(30) NOT NULL,
  Location VARCHAR(30)
);
CREATE TABLE Employee (
  EmpID     INT PRIMARY KEY,
  EmpName   VARCHAR(30) NOT NULL,
  DeptID    INT,
  Salary    DECIMAL(10,2),
  ManagerID INT,
  City      VARCHAR(30),
  FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);
INSERT INTO Department VALUES
  (10, 'Computer', 'Mumbai'),
  (20, 'Mechanical', 'Pune'),
  (30, 'HR', 'Mumbai'),
  (40, 'Finance', 'Nashik');
INSERT INTO Employee VALUES
  (1, 'Amit Sharma',  10, 62000, NULL, 'Mumbai'),
  (2, 'Neha Joshi',   10, 48000, 1,    'Thane'),
  (3, 'Rahul Verma',  20, 55000, 1,    'Pune'),
  (4, 'Priya Nair',   30, 41000, 3,    'Mumbai'),
  (5, 'Sandeep Rao',  NULL, 36000, 3,  'Nashik'),
  (6, 'Kavita Patil', 20, 52000, 3,    'Pune');

-- @shot 1-tables
SELECT * FROM Department;
SELECT * FROM Employee;

-- @shot 2-cross-join
SELECT COUNT(*) AS emp_rows FROM Employee;
SELECT COUNT(*) AS dept_rows FROM Department;
SELECT COUNT(*) AS cross_rows FROM Employee CROSS JOIN Department;
SELECT E.EmpName, D.DeptName
FROM Employee E CROSS JOIN Department D
WHERE E.EmpID = 1;

-- @shot 3-inner-join
SELECT Employee.EmpID, Employee.EmpName, Department.DeptName
FROM Employee, Department
WHERE Employee.DeptID = Department.DeptID;

SELECT E.EmpID, E.EmpName, D.DeptName
FROM Employee E
INNER JOIN Department D ON E.DeptID = D.DeptID;

-- @shot 4-using-natural
SELECT EmpID, EmpName, DeptName
FROM Employee JOIN Department USING (DeptID);

SELECT EmpID, EmpName, DeptID, DeptName
FROM Employee NATURAL JOIN Department;

-- @shot 5-natural-pitfall
CREATE TABLE Dept_City AS
  SELECT DeptID, DeptName, Location AS City FROM Department;
SELECT * FROM Dept_City;
SELECT EmpName, DeptID, City, DeptName
FROM Employee NATURAL JOIN Dept_City;
SELECT E.EmpName, E.DeptID, E.City, D.DeptName
FROM Employee E JOIN Dept_City D ON E.DeptID = D.DeptID;

-- @shot 6-left-right
SELECT E.EmpName, D.DeptName
FROM Employee E LEFT JOIN Department D ON E.DeptID = D.DeptID;

SELECT E.EmpName, D.DeptName
FROM Employee E RIGHT JOIN Department D ON E.DeptID = D.DeptID;

-- @shot 7-find-unmatched
SELECT E.EmpName AS employee_without_dept
FROM Employee E LEFT JOIN Department D ON E.DeptID = D.DeptID
WHERE D.DeptID IS NULL;

SELECT D.DeptName AS dept_without_employees
FROM Employee E RIGHT JOIN Department D ON E.DeptID = D.DeptID
WHERE E.EmpID IS NULL;

-- @shot 8-full-outer
SELECT E.EmpName, D.DeptName
FROM Employee E FULL OUTER JOIN Department D ON E.DeptID = D.DeptID;

SELECT E.EmpName, D.DeptName
FROM Employee E LEFT JOIN Department D ON E.DeptID = D.DeptID
UNION
SELECT E.EmpName, D.DeptName
FROM Employee E RIGHT JOIN Department D ON E.DeptID = D.DeptID;

-- @shot 9-union-all
SELECT E.EmpName, D.DeptName
FROM Employee E LEFT JOIN Department D ON E.DeptID = D.DeptID
UNION ALL
SELECT E.EmpName, D.DeptName
FROM Employee E RIGHT JOIN Department D ON E.DeptID = D.DeptID;

SELECT E.EmpName, D.DeptName
FROM Employee E LEFT JOIN Department D ON E.DeptID = D.DeptID
UNION ALL
SELECT E.EmpName, D.DeptName
FROM Employee E RIGHT JOIN Department D ON E.DeptID = D.DeptID
WHERE E.EmpID IS NULL;

-- @shot 10-self-non-equi
SELECT W.EmpName AS employee, M.EmpName AS manager
FROM Employee W LEFT JOIN Employee M ON W.ManagerID = M.EmpID;

SELECT A.EmpName, A.Salary, B.EmpName AS earns_less_than_him
FROM Employee A JOIN Employee B ON A.Salary > B.Salary
WHERE A.EmpID = 4;
