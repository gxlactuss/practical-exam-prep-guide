-- Experiment 8 (part 1 of 4, run as root): DCL. CREATE USER, GRANT, SHOW GRANTS.
-- Run order: exp08.sql (root), exp08_user.sql (lab_user), exp08_revoke.sql (root), exp08_tcl.sql (root).
-- Lines starting "-- @shot" split the file into screenshots (Scripts/capture.py).
DROP USER IF EXISTS 'lab_user'@'localhost';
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

-- @shot 1-create-user-grant
CREATE USER 'lab_user'@'localhost' IDENTIFIED BY 'Lab@1234';
GRANT SELECT, INSERT ON lab8_bank.* TO 'lab_user'@'localhost';
SHOW GRANTS FOR 'lab_user'@'localhost';
