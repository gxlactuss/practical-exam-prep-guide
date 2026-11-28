-- Experiment 8 (part 4 of 4, run as root): TCL. COMMIT, ROLLBACK, SAVEPOINT.
DROP DATABASE IF EXISTS lab8_bank;
CREATE DATABASE lab8_bank;
USE lab8_bank;
CREATE TABLE Account (
  AccNo   INT PRIMARY KEY,
  Holder  VARCHAR(40) NOT NULL,
  Branch  VARCHAR(30),
  Balance DECIMAL(10,2)
);
INSERT INTO Account VALUES
  (1001, 'Amit Sharma',  'Andheri', 25000.00),
  (1002, 'Priya Nair',   'Vidyavihar', 48000.50),
  (1003, 'Rohan Mehta',  'Ghatkopar', 12500.00);

-- @shot 5-autocommit
SELECT @@autocommit;
UPDATE Account SET Balance = Balance + 500 WHERE AccNo = 1003;
ROLLBACK;
SELECT AccNo, Balance FROM Account WHERE AccNo = 1003;

-- @shot 6-commit
START TRANSACTION;
UPDATE Account SET Balance = Balance - 5000 WHERE AccNo = 1001;
UPDATE Account SET Balance = Balance + 5000 WHERE AccNo = 1002;
SELECT AccNo, Balance FROM Account;
COMMIT;

-- @shot 7-rollback
START TRANSACTION;
DELETE FROM Account WHERE AccNo = 1003;
SELECT AccNo, Holder FROM Account;
ROLLBACK;
SELECT AccNo, Holder FROM Account;

-- @shot 8-savepoint
START TRANSACTION;
INSERT INTO Account VALUES (1004, 'Sneha Iyer', 'Andheri', 9000.00);
SAVEPOINT after_insert;
UPDATE Account SET Balance = 0 WHERE AccNo = 1001;
SAVEPOINT after_update;
DELETE FROM Account WHERE AccNo = 1002;
SELECT AccNo, Balance FROM Account;

-- @shot 9-rollback-to-savepoint
ROLLBACK TO after_update;
SELECT AccNo, Balance FROM Account;
ROLLBACK TO after_insert;
SELECT AccNo, Balance FROM Account;
RELEASE SAVEPOINT after_insert;
COMMIT;

-- @shot 10-ddl-implicit-commit
START TRANSACTION;
UPDATE Account SET Balance = 1 WHERE AccNo = 1003;
CREATE TABLE Temp_Log (id INT);
ROLLBACK;
SELECT AccNo, Balance FROM Account WHERE AccNo = 1003;
DROP TABLE Temp_Log;
