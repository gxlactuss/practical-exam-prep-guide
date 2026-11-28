-- Experiment 8 (part 3 of 4, run as root): REVOKE, then DROP USER so nothing is left behind.
USE lab8_bank;

-- @shot 3-revoke
REVOKE INSERT ON lab8_bank.* FROM 'lab_user'@'localhost';
SHOW GRANTS FOR 'lab_user'@'localhost';

-- @shot 4-drop-user
DROP USER 'lab_user'@'localhost';
SHOW GRANTS FOR 'lab_user'@'localhost';
