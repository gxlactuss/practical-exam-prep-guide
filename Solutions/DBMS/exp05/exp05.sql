-- Experiment 5: Simple queries and string manipulation.
-- Case study (from the lab manual): Student table of a college.
-- Lines starting "-- @shot" split the file into screenshots (Scripts/capture.py).
-- Run as a normal script too:  mysql -u root < exp05.sql

DROP DATABASE IF EXISTS lab5_college;
CREATE DATABASE lab5_college;
USE lab5_college;
CREATE TABLE Student (
  StudentID   INT PRIMARY KEY,
  StudentName VARCHAR(50) NOT NULL,
  Gender      CHAR(1),
  Email       VARCHAR(60),
  Age         INT,
  Fees        DECIMAL(10,2),
  DeptID      INT
);
INSERT INTO Student VALUES
  (1,  'Amit Sharma',     'M', 'amit@kjsit.in',   19, 155000.00, 101),
  (2,  'Aman Verma',      'M', 'aman@kjsit.in',   18, 155000.00, 101),
  (3,  'Priya Nair',      'F', 'priya@kjsit.in',  18, 155000.00, 101),
  (4,  'Rohan Patil',     'M', NULL,              20, 148500.50, 102),
  (5,  'Sneha Kulkarni',  'F', 'sneha@kjsit.in',  21, 148500.50, 102),
  (6,  'Imran Shaikh',    'M', 'imran@kjsit.in',  22, 132000.00, 103),
  (7,  'Anjali Deshmukh', 'F', 'anjali@kjsit.in', 19, 132000.00, 103),
  (8,  'Kabir Khan',      'M', NULL,              23, 120000.00, 104),
  (9,  'Neha Joshi',      'F', 'neha@kjsit.in',   20, 120000.00, 104),
  (10, 'Fatima Ansari',   'F', 'fatima@kjsit.in', 21, 132000.00, 103),
  (11, 'Omkar Jadhav',    'M', 'omkar@kjsit.in',  18, 155000.00, 101),
  (12, 'Vikram Singh',    'M', 'vikram@kjsit.in', 22, 120000.00, NULL);

-- @shot 1-comparison-logical
SELECT StudentName, Age FROM Student WHERE Age > 21;
SELECT StudentName, DeptID FROM Student WHERE DeptID <> 101 AND Age >= 21;
SELECT StudentName, DeptID, Age FROM Student WHERE DeptID = 104 OR Age = 18;

-- @shot 2-not-xor-in
SELECT StudentName, DeptID FROM Student WHERE NOT DeptID = 101 AND Age < 20;
SELECT StudentName, Age, DeptID FROM Student WHERE Age > 20 XOR DeptID = 103;
SELECT StudentName, DeptID FROM Student WHERE DeptID IN (101, 102) AND Age > 19;
SELECT StudentName, DeptID FROM Student WHERE DeptID NOT IN (101, 102) AND Age < 21;

-- @shot 3-like
SELECT StudentName FROM Student WHERE StudentName LIKE 'A%';
SELECT StudentName FROM Student WHERE StudentName LIKE '%a';
SELECT StudentName FROM Student WHERE StudentName LIKE '%an%';

-- @shot 4-like-underscore
SELECT StudentName FROM Student WHERE StudentName LIKE '_m%';
SELECT StudentName FROM Student WHERE StudentName NOT LIKE 'A%';

-- @shot 5-arithmetic
SELECT StudentName, Fees, Fees + 500 AS Updated_Fees, Fees * 2 AS Double_Fees
FROM Student WHERE StudentID <= 4;
SELECT StudentID, StudentID % 2 AS Remainder FROM Student WHERE StudentID <= 5;
SELECT StudentName, Age + 1 AS Age_Next_Year, Fees / 12 AS Monthly FROM Student LIMIT 3;

-- @shot 6-between-null
SELECT StudentName, Age FROM Student WHERE Age BETWEEN 22 AND 23;
SELECT StudentName, Age FROM Student WHERE Age NOT BETWEEN 18 AND 21;
SELECT StudentName, Email FROM Student WHERE Email IS NULL;
SELECT StudentName, Email FROM Student WHERE Email = NULL;
SELECT StudentName, Email FROM Student WHERE Email IS NOT NULL AND Age = 22;

-- @shot 7-order-alias-distinct
SELECT StudentName AS Name, Age AS Student_Age FROM Student ORDER BY Age DESC LIMIT 3;
SELECT StudentName, DeptID, Age FROM Student WHERE DeptID IN (101, 102)
ORDER BY DeptID ASC, Age DESC;
SELECT DISTINCT DeptID FROM Student;
SELECT DISTINCT DeptID, Gender FROM Student WHERE DeptID IN (101, 104);

-- @shot 8-group-by
SELECT DeptID, COUNT(*) AS Total_Students FROM Student GROUP BY DeptID;
SELECT DeptID, SUM(Fees) AS Total_Fees, AVG(Age) AS Avg_Age,
       MAX(Age) AS Oldest, MIN(Age) AS Youngest
FROM Student GROUP BY DeptID;
SELECT COUNT(*) AS All_Rows, COUNT(Email) AS With_Email, COUNT(DeptID) AS With_Dept
FROM Student;

-- @shot 9-having
SELECT DeptID, COUNT(*) AS Total_Students FROM Student
GROUP BY DeptID HAVING COUNT(*) > 2;
SELECT DeptID, COUNT(*) AS Adults FROM Student
WHERE Age >= 20 GROUP BY DeptID HAVING COUNT(*) >= 2;
SELECT Gender, DeptID, COUNT(*) AS Total FROM Student
WHERE DeptID IS NOT NULL
GROUP BY Gender, DeptID HAVING AVG(Fees) > 140000
ORDER BY Total DESC, DeptID;

-- @shot 10-string-functions
SELECT StudentName, UPPER(StudentName) AS Upper_Name, LOWER(StudentName) AS Lower_Name,
       LENGTH(StudentName) AS Name_Length
FROM Student WHERE StudentID <= 3;
SELECT CONCAT(StudentName, ' - ', Email) AS Student_Details FROM Student WHERE StudentID <= 3;
SELECT StudentName, SUBSTRING(StudentName, 1, 4) AS Short_Name,
       LEFT(StudentName, 3) AS First_Three, RIGHT(StudentName, 3) AS Last_Three
FROM Student WHERE StudentID <= 3;

-- @shot 11-trim-replace
SELECT CONCAT('[', TRIM('   Amit Sharma   '), ']') AS Trimmed, LENGTH('   Amit Sharma   ') AS Before_Len,
       LENGTH(TRIM('   Amit Sharma   ')) AS After_Len;
SELECT StudentName, REPLACE(StudentName, 'Amit', 'Mr. Amit') AS Modified_Name
FROM Student WHERE StudentID <= 2;
SELECT LENGTH('café') AS Bytes, CHAR_LENGTH('café') AS Chars;
SELECT INSTR('Amit Sharma', 'Sh') AS Position, LPAD(StudentID, 4, '0') AS Roll
FROM Student WHERE StudentID <= 2;
