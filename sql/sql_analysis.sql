-- 1. DATABASE & TABLE SETUP

CREATE DATABASE IF NOT EXISTS loan_analysis;
USE loan_analysis;
CREATE TABLE loans_cleaned (
    loan_amnt INT,term VARCHAR(20),int_rate DECIMAL(5,2),installment DECIMAL(10,2),grade VARCHAR(5),sub_grade VARCHAR(5),
    emp_length VARCHAR(20),home_ownership VARCHAR(20),annual_inc DECIMAL(12,2),verification_status VARCHAR(30),
    purpose VARCHAR(50),dti DECIMAL(6,2),delinq_2yrs INT,open_acc INT,pub_rec INT,
    revol_util DECIMAL(6,2),total_acc INT,addr_state VARCHAR(5),loan_status VARCHAR(50),`default` INT
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cleaned_loan_data.csv'
INTO TABLE loans_cleaned
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM loans_cleaned;   

-- 2. DATA CLEANUP 
SELECT COUNT(*) FROM loans_cleaned WHERE annual_inc < 1000;   
SELECT COUNT(*) FROM loans_cleaned WHERE dti = 999;            


SELECT annual_inc, loan_amnt, dti, purpose
FROM loans_cleaned
WHERE annual_inc < 1000
ORDER BY annual_inc;

SET SQL_SAFE_UPDATES = 0;

DELETE FROM loans_cleaned
WHERE annual_inc < 1000 OR dti = 999;


SELECT COUNT(*) FROM loans_cleaned;  

-- 3. DEFAULT RATE & MONEY LOST BY CREDIT GRADE

SELECT
    grade,AVG(`default`) * 100 AS default_rate_percent
FROM loans_cleaned
GROUP BY grade;

SELECT
    grade,
    SUM(loan_amnt) AS total_amount_defaulted
FROM loans_cleaned
WHERE `default` = 1
GROUP BY grade;

-- 4. DEFAULT RATE & MONEY LOST BY LOAN PURPOSE
SELECT
    purpose,AVG(`default`) * 100 AS default_rate_percent,
    COUNT(*) AS total_loans
FROM loans_cleaned
GROUP BY purpose;

SELECT
    purpose,
    SUM(loan_amnt) AS total_amount_defaulted
FROM loans_cleaned
WHERE `default` = 1
GROUP BY purpose;

-- 5. DEFAULT RATE & MONEY LOST BY INCOME BRACKET
SELECT MIN(annual_inc), MAX(annual_inc), AVG(annual_inc) FROM loans_cleaned;

SELECT
    CASE
        WHEN annual_inc < 30000 THEN 'Below 30k'
        WHEN annual_inc BETWEEN 30000 AND 60000 THEN '30k-60k'
        WHEN annual_inc BETWEEN 60000 AND 90000 THEN '60k-90k'
        WHEN annual_inc BETWEEN 90000 AND 120000 THEN '90k-120k'
        WHEN annual_inc BETWEEN 120000 AND 250000 THEN '120k-250k'
        ELSE 'Above 250k'
    END AS income_bucket,
    AVG(`default`) * 100 AS default_rate_percent,
    COUNT(*) AS total_loans
FROM loans_cleaned
GROUP BY income_bucket;

SELECT
    CASE
        WHEN annual_inc < 30000 THEN 'Below 30k'
        WHEN annual_inc BETWEEN 30000 AND 60000 THEN '30k-60k'
        WHEN annual_inc BETWEEN 60000 AND 90000 THEN '60k-90k'
        WHEN annual_inc BETWEEN 90000 AND 120000 THEN '90k-120k'
        WHEN annual_inc BETWEEN 120000 AND 250000 THEN '120k-250k'
        ELSE 'Above 250k'
    END AS income_bucket,
    SUM(loan_amnt) AS total_amount_defaulted,
    COUNT(*) AS total_defaulted_loans
FROM loans_cleaned
WHERE `default` = 1
GROUP BY income_bucket;

-- 6. DEFAULT RATE BY LOAN TERM
SELECT
    term,
    SUM(loan_amnt) AS total_loan_amount,
    COUNT(*) AS total_loans,
    AVG(`default`) * 100 AS default_rate_percent
FROM loans_cleaned
GROUP BY term;

-- 7. DEFAULT RATE BY NUMBER OF OPEN CREDIT ACCOUNTS (open_acc)
SELECT COUNT(*) FROM loans_cleaned WHERE open_acc > 40;

SELECT
    CASE
        WHEN open_acc <= 5 THEN '0-5'
        WHEN open_acc BETWEEN 6 AND 10 THEN '6-10'
        WHEN open_acc BETWEEN 11 AND 15 THEN '11-15'
        WHEN open_acc BETWEEN 16 AND 20 THEN '16-20'
        WHEN open_acc >= 21 THEN '21+'
    END AS open_acc_group,
    AVG(`default`) * 100 AS default_rate_percent,
    COUNT(*) AS total_loans
FROM loans_cleaned
GROUP BY open_acc_group;


