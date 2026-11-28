-- Experiment 4: Apply DML commands (INSERT, SELECT, UPDATE, DELETE).
-- Case study (from the lab manual): Department and Student of a college.
-- Lines starting "-- @shot" split the file into screenshots (Scripts/capture.py).
-- Run as a normal script too:  mysql -u root < exp04.sql

DROP DATABASE IF EXISTS lab4_college;
CREATE DATABASE lab4_college;
USE lab4_college;
CREATE TABLE Department (
  DeptID   INT PRIMARY KEY,
  DeptName VARCHAR(50) NOT NULL,
  Location VARCHAR(30)
);
CREATE TABLE Student (
  StudentID   INT PRIMARY KEY,
  StudentName VARCHAR(50) NOT NULL,
  Email       VARCHAR(60),
  Phone       CHAR(10),
  Age         INT,
  Status      VARCHAR(20) DEFAULT 'Active',
  DeptID      INT,
  FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- @shot 1-insert-department
INSERT INTO Department VALUES (101, 'Computer Engineering', 'Main Campus');
INSERT INTO Department VALUES
  (102, 'Information Technology', 'Main Campus'),
  (103, 'Electronics', 'North Campus'),
  (104, 'Mechanical Engineering', 'Main Campus');
SELECT * FROM Department;

-- @shot 2-insert-student
INSERT INTO Student VALUES
  (1, 'Amit Sharma', 'amit@kjsit.in', '9820011223', 19, 'Active', 101),
  (2, 'Priya Nair', 'priya@kjsit.in', '9820044556', 18, 'Active', 101);
INSERT INTO Student (StudentID, StudentName, Email, Age, DeptID) VALUES
  (3, 'Rohan Patil', 'rohan@kjsit.in', 20, 102),
  (4, 'Sneha Kulkarni', 'sneha@kjsit.in', 21, 102),
  (5, 'Imran Shaikh', 'imran@kjsit.in', 22, 103);
SELECT * FROM Student;

-- @shot 3-select
SELECT StudentName, Age FROM Student;
SELECT * FROM Student WHERE Age > 19;
SELECT StudentName, Email FROM Student WHERE DeptID = 101;

-- @shot 4-update
UPDATE Student SET Status = 'Inactive' WHERE StudentID = 3;
SELECT StudentID, StudentName, Status FROM Student WHERE StudentID = 3;
UPDATE Student
SET Email = 'amit.sharma@gmail.com', Phone = '9999999999'
WHERE StudentID = 1;
SELECT StudentID, Email, Phone FROM Student WHERE StudentID = 1;

-- @shot 5-update-many
UPDATE Student SET Status = 'Active' WHERE DeptID = 102;
SELECT StudentID, StudentName, Status, DeptID FROM Student;

-- @shot 6-delete
DELETE FROM Student WHERE StudentID = 5;
SELECT StudentID, StudentName FROM Student;
UPDATE Student SET Status = 'Inactive' WHERE StudentID = 2;
DELETE FROM Student WHERE Status = 'Inactive';
SELECT StudentID, StudentName, Status FROM Student;

-- @shot 7-safe-and-fk
SET SQL_SAFE_UPDATES = 1;
UPDATE Student SET Age = Age + 1 WHERE StudentName = 'Amit Sharma';
SET SQL_SAFE_UPDATES = 0;
DELETE FROM Department WHERE DeptID = 101;
INSERT INTO Student (StudentID, StudentName, DeptID) VALUES (9, 'Test', 999);
DELETE FROM Department WHERE DeptID = 104;
SELECT * FROM Department;

-- @shot 8-delete-all-rollback
START TRANSACTION;
DELETE FROM Student;
SELECT COUNT(*) AS rows_inside_transaction FROM Student;
ROLLBACK;
SELECT COUNT(*) AS rows_after_rollback FROM Student;
DELETE FROM Student;
SELECT COUNT(*) AS rows_after_delete FROM Student;
DESC Student;
