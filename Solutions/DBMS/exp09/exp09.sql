-- Experiment 9: Views and triggers. Database lab9_college.
-- Lines starting "-- @shot" split the file into screenshots (Scripts/capture.py).
-- Run as a normal script too:  mysql -u root < exp09.sql
DROP DATABASE IF EXISTS lab9_college;
CREATE DATABASE lab9_college;
USE lab9_college;
CREATE TABLE Department (
  DeptID   INT PRIMARY KEY,
  DeptName VARCHAR(40) NOT NULL
);
CREATE TABLE Student (
  StudentID   INT PRIMARY KEY,
  StudentName VARCHAR(40) NOT NULL,
  DeptID      INT,
  Marks       INT,
  Result      VARCHAR(10),
  FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);
INSERT INTO Department VALUES (1, 'Computer Engineering'), (2, 'Mechanical Engineering'), (3, 'IT');
INSERT INTO Student (StudentID, StudentName, DeptID, Marks) VALUES
  (101, 'Aarav Patil',   1, 82),
  (102, 'Sneha Iyer',    1, 35),
  (103, 'Rohan Mehta',   2, 67),
  (104, 'Priya Nair',    3, 91),
  (105, 'Kabir Shaikh',  1, NULL);

-- @shot 1-create-view
CREATE VIEW CompStudents AS
  SELECT StudentID, StudentName, Marks FROM Student WHERE DeptID = 1;
SELECT * FROM CompStudents;
SELECT StudentName FROM CompStudents WHERE Marks > 50;

-- @shot 2-join-view
CREATE VIEW StudentDept AS
  SELECT s.StudentID, s.StudentName, d.DeptName, s.Marks
  FROM Student s JOIN Department d ON s.DeptID = d.DeptID;
SELECT * FROM StudentDept;

-- @shot 3-update-through-view
UPDATE CompStudents SET Marks = 40 WHERE StudentID = 102;
SELECT * FROM CompStudents;
SELECT StudentID, StudentName, Marks FROM Student WHERE StudentID = 102;
UPDATE StudentDept SET Marks = 58 WHERE StudentID = 105;

-- @shot 4-with-check-option
CREATE OR REPLACE VIEW CompStudents AS
  SELECT StudentID, StudentName, DeptID, Marks FROM Student WHERE DeptID = 1
  WITH CHECK OPTION;
INSERT INTO CompStudents (StudentID, StudentName, DeptID, Marks) VALUES (106, 'Ishita Rao', 1, 74);
INSERT INTO CompStudents (StudentID, StudentName, DeptID, Marks) VALUES (107, 'Dev Kulkarni', 2, 60);
SELECT * FROM CompStudents;

-- @shot 5-show-drop-view
SHOW FULL TABLES;
DROP VIEW StudentDept;
SHOW FULL TABLES;

-- @shot 6-before-insert-trigger
DELIMITER //
CREATE TRIGGER trg_marks_check
BEFORE INSERT ON Student
FOR EACH ROW
BEGIN
  IF NEW.Marks < 0 OR NEW.Marks > 100 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Marks must be between 0 and 100';
  END IF;
  SET NEW.Result = IF(NEW.Marks >= 40, 'Pass', 'Fail');
END //
DELIMITER ;

INSERT INTO Student (StudentID, StudentName, DeptID, Marks) VALUES (108, 'Neha Joshi', 1, 72);
INSERT INTO Student (StudentID, StudentName, DeptID, Marks) VALUES (109, 'Arjun Das', 2, 28);
INSERT INTO Student (StudentID, StudentName, DeptID, Marks) VALUES (110, 'Zoya Khan', 3, 120);
SELECT StudentID, StudentName, Marks, Result FROM Student WHERE StudentID >= 108;

-- @shot 7-create-audit-triggers
CREATE TABLE Student_Audit (
  AuditID   INT AUTO_INCREMENT PRIMARY KEY,
  StudentID INT,
  OldMarks  INT,
  NewMarks  INT,
  Action    VARCHAR(10)
);

DELIMITER //
CREATE TRIGGER trg_marks_update
AFTER UPDATE ON Student
FOR EACH ROW
BEGIN
  IF NOT (OLD.Marks <=> NEW.Marks) THEN
    INSERT INTO Student_Audit (StudentID, OldMarks, NewMarks, Action)
    VALUES (OLD.StudentID, OLD.Marks, NEW.Marks, 'UPDATE');
  END IF;
END //
CREATE TRIGGER trg_student_delete
AFTER DELETE ON Student
FOR EACH ROW
BEGIN
  INSERT INTO Student_Audit (StudentID, OldMarks, NewMarks, Action)
  VALUES (OLD.StudentID, OLD.Marks, NULL, 'DELETE');
END //
DELIMITER ;

-- @shot 8-audit-triggers
UPDATE Student SET Marks = 55 WHERE StudentID = 108;
UPDATE Student SET DeptID = 2 WHERE StudentID = 108;
DELETE FROM Student WHERE StudentID = 109;
SELECT StudentID, OldMarks, NewMarks, Action FROM Student_Audit;

-- @shot 9-show-drop-trigger
SELECT TRIGGER_NAME, EVENT_MANIPULATION, ACTION_TIMING FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = 'lab9_college';
DROP TRIGGER trg_student_delete;
SELECT TRIGGER_NAME, EVENT_MANIPULATION, ACTION_TIMING FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = 'lab9_college';
