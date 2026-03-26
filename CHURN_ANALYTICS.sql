CREATE DATABASE churndb;
use churndb;
CREATE TABLE churn (
    customerID      VARCHAR(50),
    gender          VARCHAR(20),
    senior_citizen  INT,
    partner         VARCHAR(10),
    dependents      VARCHAR(10),
    tenure_months   INT,
    phone_service   VARCHAR(10),
    multiple_lines  VARCHAR(20),
    internet_service VARCHAR(20),
    online_security VARCHAR(20),
    online_backup   VARCHAR(20),
    device_protection VARCHAR(20),
    tech_support    VARCHAR(20),
    streaming_tv    VARCHAR(20),
    streaming_movies VARCHAR(20),
    contract        VARCHAR(30),
    paperless_billing VARCHAR(10),
    payment_method  VARCHAR(50),
    monthly_charges FLOAT,
    total_charges   FLOAT,
    churn_label     VARCHAR(10),
    churn_value     INT,
    churn_score     INT,
    cltv            INT,
    churn_reason    VARCHAR(100),
    tenure_group    VARCHAR(20),
    charge_category VARCHAR(20),
    risk_score      INT
);

USE churndb;
SELECT * FROM churn LIMIT 5;

USE churndb;
SELECT * FROM churn_clean LIMIT 5;

use churndb;

-- OVERALL CHURN RATE
select count(*) as total_customers,
sum(churn_value) as total_churned,
round(sum(churn_value)/count(*)*100,2) as churn_rate_pct
from churn_clean;

-- churn by coontract type
select contract,
count(*) as total_customers,
sum(churn_value) as churned,
round(sum(churn_value)/count(*)*100,2) as churn_rate_pct
from churn_clean
group by contract
order by churn_rate_pct desc;

-- churn by internt service
select internet_service,
count(*) as total_customers,
sum(churn_value) as churned,
round(sum(churn_value)/count(*)*100,2) as churn_rate_pct
from churn_clean
group by internet_service
order by churn_rate_pct desc;

-- churn rate by tenure group
select tenure_group,
count(*) as total_customers,
sum(churn_value) as churned,
round(sum(churn_value)/count(*) * 100,2) as churn_rate_pct
from churn_clean
group by tenure_group
order by churn_rate_pct desc;

-- churn by charge category
select charge_category,
count(*) as total_customers,
sum(churn_value) as churned,
round(sum(churn_value)/count(*) * 100,2) as churn_rate_pct
from churn_clean
group by charge_category
order by churn_rate_pct desc;

-- Query 6: Churn rate by contract (RANK)
SELECT 
contract,
ROUND(SUM(churn_value)/COUNT(*)*100, 2) AS churn_rate_pct,
RANK() OVER(ORDER BY SUM(churn_value)/COUNT(*)*100 DESC) AS risk_rank
FROM churn_clean
GROUP BY contract;

-- Query 7: Churn reasons (Top 10)
SELECT 
    churn_reason,
    COUNT(*) AS total,
    ROUND(COUNT(*)/SUM(COUNT(*)) OVER()*100, 2) AS pct
FROM churn_clean
WHERE churn_value = 1
GROUP BY churn_reason
ORDER BY total DESC
LIMIT 10;

-- Query 8: High risk customers using CTE
WITH risk_customers AS (
    SELECT 
        customerid,
        contract,
        tenure_months,
        monthly_charges,
        churn_score,
        risk_score,
        RANK() OVER(ORDER BY risk_score DESC) AS risk_rank
    FROM churn_clean
)
SELECT * FROM risk_customers
WHERE risk_rank <= 20;

-- Tenure vs Churn using LAG
WITH tenure_churn AS (
    SELECT 
        tenure_months,
        COUNT(*) AS total_customers,
        SUM(churn_value) AS churned,
        ROUND(SUM(churn_value)/COUNT(*)*100, 2) AS churn_rate
    FROM churn_clean
    GROUP BY tenure_months
)
SELECT 
    tenure_months,
    total_customers,
    churned,
    churn_rate,
    LAG(churn_rate) OVER(ORDER BY tenure_months) AS prev_churn_rate,
    ROUND(churn_rate - LAG(churn_rate) OVER(ORDER BY tenure_months), 2) AS churn_change
FROM tenure_churn
ORDER BY tenure_months;

-- Churn by payment method
SELECT 
    payment_method,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned,
    ROUND(SUM(churn_value)/COUNT(*)*100, 2) AS churn_rate_pct,
    RANK() OVER(ORDER BY SUM(churn_value)/COUNT(*)*100 DESC) AS risk_rank
FROM churn_clean
GROUP BY payment_method
ORDER BY churn_rate_pct DESC;

-- Senior citizen churn analysis
SELECT 
    senior_citizen,
    COUNT(*) AS total_customers,
    SUM(churn_value) AS churned,
    ROUND(SUM(churn_value)/COUNT(*)*100, 2) AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges
FROM churn_clean
GROUP BY senior_citizen
ORDER BY churn_rate_pct DESC;

-- Running churn count by tenure
SELECT 
    tenure_months,
    SUM(churn_value) AS churned,
    SUM(SUM(churn_value)) OVER(ORDER BY tenure_months) AS running_churn_total
FROM churn_clean
GROUP BY tenure_months
ORDER BY tenure_months;

 
