-- Experiment 3: Create and populate a database using DDL and integrity constraints.
-- Case study (from the lab manual): CollegeDB with Department and Student.
-- Lines starting "-- @shot" split the file into screenshots (Scripts/capture.py).
-- Run as a normal script too:  mysql -u root < exp03.sql

DROP DATABASE IF EXISTS CollegeDB;

-- @shot 1-create-database
CREATE DATABASE CollegeDB;
SHOW DATABASES LIKE 'College%';
USE CollegeDB;

-- @shot 2-create-tables
CREATE TABLE Department (
  DeptID      INT PRIMARY KEY,
  DeptName    VARCHAR(50) NOT NULL UNIQUE,
  Campus      VARCHAR(30) DEFAULT 'Main Campus',
  OfficeOpens TIME
);
CREATE TABLE Student (
  StudentID   INT PRIMARY KEY,
  StudentName VARCHAR(50) NOT NULL,
  Gender      CHAR(1),
  Email       VARCHAR(100) UNIQUE,
  Age         INT,
  DOB         DATE,
  Fees        DECIMAL(10,2),
  AdmittedOn  DATETIME,
  IsHosteller BOOLEAN DEFAULT 0,
  Status      VARCHAR(20) DEFAULT 'Active',
  DeptID      INT,
  CONSTRAINT chk_age CHECK (Age >= 17),
  CONSTRAINT fk_dept FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);
SHOW TABLES;
DESC Student;

-- @shot 3-populate
INSERT INTO Department VALUES
  (101, 'Computer Engineering', 'Main Campus', '09:00:00'),
  (102, 'Information Technology', 'Main Campus', '09:30:00');
INSERT INTO Department (DeptID, DeptName) VALUES (103, 'Electronics');
INSERT INTO Student (StudentID, StudentName, Gender, Email, Age, DOB, Fees, AdmittedOn, IsHosteller, DeptID) VALUES
  (1, 'Amit Sharma', 'M', 'amit@kjsit.in', 19, '2007-03-14', 155000.00, '2025-08-01 10:30:00', 1, 101),
  (2, 'Priya Nair',  'F', 'priya@kjsit.in', 18, '2008-01-22', 155000.00, '2025-08-01 11:00:00', 0, 101),
  (3, 'Rohan Patil', 'M', 'rohan@kjsit.in', 20, '2006-11-05', 148500.50, '2025-08-02 09:45:00', 0, 102);
SELECT * FROM Department;
SELECT StudentID, StudentName, Age, Fees, IsHosteller, Status, DeptID FROM Student;

-- @shot 4-constraint-errors
INSERT INTO Student (StudentID, StudentName, DeptID) VALUES (1, 'Duplicate Id', 101);
INSERT INTO Student (StudentID, StudentName, DeptID) VALUES (4, NULL, 101);
INSERT INTO Student (StudentID, StudentName, Email) VALUES (4, 'Neha Joshi', 'amit@kjsit.in');
INSERT INTO Student (StudentID, StudentName, Age) VALUES (4, 'Neha Joshi', 15);
INSERT INTO Student (StudentID, StudentName, DeptID) VALUES (4, 'Neha Joshi', 999);
DELETE FROM Department WHERE DeptID = 101;

-- @shot 5-alter-table
ALTER TABLE Student ADD Address VARCHAR(100);
ALTER TABLE Student MODIFY StudentName VARCHAR(80) NOT NULL;
ALTER TABLE Student ADD Phone CHAR(10);
ALTER TABLE Student ADD CONSTRAINT uq_student_phone UNIQUE (Phone);
DESC Student;

-- @shot 6-rename-table
RENAME TABLE Student TO Student_Details;
SHOW TABLES;
RENAME TABLE Student_Details TO Student;
SHOW TABLES;

-- @shot 7-truncate-drop
TRUNCATE TABLE Student;
SELECT * FROM Student;
TRUNCATE TABLE Department;
DROP TABLE Student;
DROP TABLE Department;
SHOW TABLES;
