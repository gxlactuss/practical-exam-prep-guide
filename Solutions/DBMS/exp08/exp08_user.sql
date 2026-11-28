-- Experiment 8 (part 2 of 4): run as the new user.
--   uv run --project ../../../Scripts python -I ../../../Scripts/capture.py sql exp08_user.sql screenshots -u lab_user -pLab@1234
USE lab8_bank;

-- @shot 2-as-lab-user
SELECT CURRENT_USER();
SELECT AccNo, Holder, Balance FROM Account;
INSERT INTO Account VALUES (1004, 'Sneha Iyer', 'Andheri', 9000.00);
UPDATE Account SET Balance = 0 WHERE AccNo = 1001;
DELETE FROM Account WHERE AccNo = 1002;
