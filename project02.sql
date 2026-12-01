-- Show the first 5 rows of the branch table.
SELECT * FROM bank_data
fetch first 5 rows only;

-- How many branches, customers and transactions are there?
SELECT (SELECT COUNT(*) FROM bank_data)        AS branches,
       (SELECT COUNT(*) FROM customer_data)    AS customers,
       (SELECT COUNT(*) FROM transaction_data) AS transactions
FROM dual;

-- In which cities does the bank have branches?
SELECT DISTINCT City FROM bank_data ORDER BY City;

-- Which Pune branches earn more than 500,000 in revenue?
SELECT Branch_ID, City, Region, Firm_Revenue 
FROM bank_data WHERE City = 'Pune'
AND Firm_Revenue > 500000 ORDER BY Firm_Revenue DESC;

-- List customers aged 25 to 40 who live in Pune or Mumbai.
SELECT Customer_ID, Age, Customer_Type, City
FROM customer_data
WHERE Age BETWEEN 25 AND 40
  AND City IN ('Pune', 'Mumbai')
ORDER BY Age;

-- Which customers live in a city whose name starts with 'N'?
SELECT Customer_ID, City
FROM customer_data
WHERE City LIKE 'N%'
FETCH FIRST 20 ROWS ONLY;

-- Give a quick summary of all transactions.
SELECT COUNT(*)                          AS total_transactions,
       SUM(Transaction_Amount)           AS total_amount,
       ROUND(AVG(Transaction_Amount), 2) AS average_amount,
       MIN(Transaction_Amount)           AS min_amount,
       MAX(Transaction_Amount)           AS max_amount
FROM transaction_data;

-- How many customers are there of each customer type?
SELECT Customer_Type, COUNT(*) AS customers
FROM customer_data
GROUP BY Customer_Type
ORDER BY customers DESC;

-- What is the total transaction amount for each account type?
SELECT Account_Type,
       COUNT(*)                AS transactions,
       SUM(Transaction_Amount) AS total_amount
FROM transaction_data
GROUP BY Account_Type
ORDER BY total_amount DESC;

-- Which customer cities have more than 1,600 customers?
SELECT City, COUNT(*) AS customers
FROM customer_data
WHERE City IS NOT NULL
GROUP BY City
HAVING COUNT(*) > 1600
ORDER BY customers DESC;

-- How many customers have a missing age?
SELECT COUNT(*) AS customers_missing_age
FROM customer_data
WHERE Age IS NULL;

-- Show each customer with the city and region of their branch.
SELECT c.Customer_ID,
       c.Customer_Type,
       b.Branch_ID,
       b.City   AS branch_city,
       b.Region AS branch_region
FROM customer_data c
JOIN bank_data b ON c.Branch_ID = b.Branch_ID
ORDER BY c.Customer_ID
FETCH FIRST 10 ROWS ONLY;

-- What is the total transaction amount for each customer type?
SELECT COALESCE(c.Customer_Type, 'Unknown') AS customer_type,
       COUNT(*)                             AS transactions,
       SUM(t.Transaction_Amount)            AS total_amount
FROM transaction_data t
JOIN customer_data c ON t.Customer_ID = c.Customer_ID
GROUP BY COALESCE(c.Customer_Type, 'Unknown')
ORDER BY total_amount DESC;

-- List every city that appears in either the branch table or the customer table.
SELECT City FROM bank_data
UNION
SELECT City FROM customer_data
WHERE City IS NOT NULL
ORDER BY City;

-- Which transactions are larger than the average transaction?
SELECT Transaction_ID, Customer_ID, Account_Type, Transaction_Amount
FROM transaction_data
WHERE Transaction_Amount > (SELECT AVG(Transaction_Amount) FROM transaction_data)
ORDER BY Transaction_Amount DESC
FETCH FIRST 10 ROWS ONLY;

-- Which customers have made at least one transaction above 6,000?
SELECT Customer_ID, Age, Customer_Type, City
FROM customer_data
WHERE Customer_ID IN (SELECT Customer_ID
                      FROM transaction_data
                      WHERE Transaction_Amount > 6000)
ORDER BY Customer_ID;

-- Who are the top 3 branches by revenue in each region?
WITH ranked AS (
    SELECT Branch_ID, City, Region, Firm_Revenue,
           RANK() OVER (PARTITION BY Region ORDER BY Firm_Revenue DESC) AS rank_in_region
    FROM bank_data
    WHERE Firm_Revenue IS NOT NULL
)
SELECT Region, rank_in_region, Branch_ID, City, Firm_Revenue
FROM ranked
WHERE rank_in_region <= 3
ORDER BY Region, rank_in_region;

-- Which 10 branches have the highest revenue?
SELECT Branch_ID, City, Region, Firm_Revenue
FROM bank_data
WHERE Firm_Revenue IS NOT NULL
ORDER BY Firm_Revenue DESC
FETCH FIRST 10 ROWS ONLY;

-- How many values are missing in each customer column?
SELECT COUNT(*) - COUNT(Age)           AS missing_age,
       COUNT(*) - COUNT(Customer_Type) AS missing_customer_type,
       COUNT(*) - COUNT(City)          AS missing_city
FROM customer_data;

-- Count customers by type, showing missing types as 'Unknown'.
SELECT COALESCE(Customer_Type, 'Unknown') AS customer_type,
       COUNT(*) AS customers
FROM customer_data
GROUP BY COALESCE(Customer_Type, 'Unknown')
ORDER BY customers DESC;






