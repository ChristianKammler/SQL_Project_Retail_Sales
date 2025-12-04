-- Create Database
CREATE Database retailDB;
USE retailDB;

-- Create Table
CREATE TABLE retail_sales
(
    transactions_id INT PRIMARY KEY,
    sale_date DATE,	
    sale_time TIME,
    customer_id INT,	
    gender VARCHAR(10),
    age INT,
    category VARCHAR(35),
    quantity INT,
    price_per_unit FLOAT,	
    cogs FLOAT,
    total_sale FLOAT
);

-- Data Cleaning
SELECT * FROM retail_sales
WHERE transactions_id IS NULL OR
	sale_date IS NULL OR
    sale_time IS NULL OR
    customer_id IS NULL OR
    gender IS NULL OR
    age IS NULL OR
    category IS NULL OR
    price_per_unit IS NULL OR
    cogs IS NULL OR
    total_sale IS NULL;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM retail_sales
WHERE transactions_id IS NULL OR
	sale_date IS NULL OR
    sale_time IS NULL OR
    customer_id IS NULL OR
    gender IS NULL OR
    age IS NULL OR
    category IS NULL OR
    price_per_unit IS NULL OR
    cogs IS NULL OR
    total_sale IS NULL;
    
UPDATE retail_sales t
JOIN (
    SELECT customer_id, 
           age AS fixed_age
    FROM (
        SELECT customer_id, age,
               ROW_NUMBER() OVER (
                   PARTITION BY customer_id
                   ORDER BY COUNT(*) DESC
               ) AS rn
        FROM retail_sales
        GROUP BY customer_id, age
    ) x
    WHERE rn = 1
) c ON t.customer_id = c.customer_id
SET t.age = c.fixed_age;

-- Exploratory Data Analysis (EDA)
SELECT COUNT(*) FROM retail_sales;

SELECT COUNT(DISTINCT customer_id) FROM retail_sales;

SELECT DISTINCT category FROM retail_sales;

-- Busniess Analysis
SELECT * FROM retail_sales
WHERE sale_date = "2022-11-05";

SELECT * FROM retail_sales
WHERE category = 'Clothing'
  AND quantity >= 4
  AND sale_date >= '2022-11-01'
  AND sale_date <  '2022-12-01';

SELECT category, SUM(total_sale) AS total, COUNT(*) amount  FROM retail_sales
GROUP BY category;

SELECT ROUND(AVG(age)) AS average_age FROM retail_sales
WHERE category = 'Beauty';

SELECT * FROM retail_sales
WHERE total_sale > 1000;

SELECT COUNT(transactions_id) as total_transactions, gender, category FROM retail_sales
GROUP BY gender, category
ORDER BY category;

SELECT 
    year,
    month,
    avg_sale
FROM 
(
    SELECT 
        EXTRACT(YEAR FROM sale_date) AS year,
        EXTRACT(MONTH FROM sale_date) AS month,
        ROUND (AVG(total_sale), 2) AS avg_sale,
        RANK() OVER (
            PARTITION BY EXTRACT(YEAR FROM sale_date)
            ORDER BY AVG(total_sale) DESC
        ) AS r
    FROM retail_sales
    GROUP BY year, month
) AS t1
WHERE r = 1;

SELECT customer_id, SUM(total_sale) as total FROM retail_sales
GROUP BY customer_id
ORDER BY total DESC
LIMIT 5;

SELECT COUNT(DISTINCT customer_id) as distinct_customers, category FROM retail_sales
GROUP BY category;

WITH hourly_sale
AS
(
SELECT *,
    CASE
        WHEN EXTRACT(HOUR FROM sale_time) < 12 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END as shift
FROM retail_sales
)
SELECT 
    shift,
    COUNT(*) as total_orders    
FROM hourly_sale
GROUP BY shift


    
    