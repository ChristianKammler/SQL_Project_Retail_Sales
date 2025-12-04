# Retail Sales Analysis SQL project

## Project Overview

This project is designed to demonstrate SQL skills and techniques to explore, clean, and analyze retail sales data. The project involves setting up a retail sales database, performing exploratory data analysis (EDA), and answering specific business questions using SQL queries. 

## Objectives

1. Set up the retail sales database: Create and populate the retail sales database with the provided sales data
2. Data cleaning: Identify and remove any records with missing or null values, and fix potential issues due to the randomness of the dataset
3. Exploratory Data Analysis (EDA): Perform exploratory data analysis to understand the dataset
4. Business Analysis: Use SQL to answer specific business questions and derive insights from the sales data

## Project Execution

### 1. Set up the retail sales database (Objective 1)

- Database Creation: The first step is to create the database `retailDB` and use it
```sql
CREATE DATABASE retailDB;
USE retailDB;
```
- Table Creation: The second step is to create the table that stores the data. The table has the followings columns: transaction ID, sale date, sale time, customer ID, gender, age, product category, quantity sold, price per unit, cost of goods sold (COGS), and total sale amount
```sql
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
```

### 2. Data Cleaning (Objective 2)

The next step is to clean the data. This is important to prepare the data for analysis. 

- The first step in this process is to identify and remove all rows which contain missing values or null values.
```sql
SELECT * FROM retail_sales
WHERE transactions_id IS NULL OR
	sale_date IS NULL OR sale_time IS NULL OR customer_id IS NULL OR gender IS NULL OR
    age IS NULL OR category IS NULL OR price_per_unit IS NULL OR cogs IS NULL OR
    total_sale IS NULL;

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
```

- The next step is to fix potential issues due to the randomness of the dataset. Specifically, the same customer_id has sometimes multiple ages connected to it. This does not make sense given the timespan. To solve this issue, I chose the median age, as it is the most sensible one since we do not know anything about the people behind the data. Furthermore, it also works with multiple different ages.
```sql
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
```

### 3. Exploratory Data Analysis (EDA, Objective 3)

After the dataset is cleaned now, we can start to explore the data. Note here that it is also possible to first explore the data on a surface level to understand where potential cleanup is necessary, and then do the actual cleanup. However, since I was familiar with the dataset to some extend, and given the order of the objectives, I decided to do the steps in this order. It is also very important to note here that this is not an exhaustive exploratory data analysis.

- The first exploratory step is to understand how many records are in the database
```sql
SELECT COUNT(*) FROM retail_sales;
```

- The next step is to understand how many unique customers are in the dataset, as one customer can come shopping multiple times
```sql
SELECT COUNT(DISTINCT customer_id) FROM retail_sales;
```

- Finally, we can identify all unique categories present in the dataset
```sql
SELECT DISTINCT category FROM retail_sales;
```

### 4. Business Analysis (Objective 4)

Now that we have cleaned the data and have a basic understanding, we can use SQL to answer specific questions and derive insights from the sales data.

- Identify all sales made on 2022-11-05
```sql
SELECT * FROM retail_sales
WHERE sale_date = '2022-11-05';
```

- Identify all transactions where the category is 'Clothing' and the quantity sold is at least 4 in the month of November 2022:
```sql
SELECT * FROM retail_sales
WHERE category = 'Clothing'
  AND quantity >= 4
  AND sale_date >= '2022-11-01'
  AND sale_date <  '2022-12-01';
```

- Calculate the total sales for each category
```sql
SELECT category, SUM(total_sale) AS total, COUNT(*) amount  FROM retail_sales
GROUP BY category;
```

- Find the average age of customers who purchased items from the 'Beauty' category
```sql
SELECT ROUND(AVG(age)) AS average_age FROM retail_sales
WHERE category = 'Beauty';
```

- Find all transactions where the total_sale is greater than 1000
```sql
SELECT * FROM retail_sales
WHERE total_sale > 1000;
```

- Find the total number of transactions (transaction_id) made by each gender in each category
```sql
SELECT COUNT(transactions_id) as total_transactions, gender, category FROM retail_sales
GROUP BY gender, category
ORDER BY category;
```

- Calculate the average sale for each month. Find out best selling month in each year
```sql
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
```

- Find the top 5 customers based on the highest total sales 
```sql
SELECT customer_id, SUM(total_sale) as total FROM retail_sales
GROUP BY customer_id
ORDER BY total DESC
LIMIT 5;
```

- Find the number of distinct customers who purchased items from each category
```sql
SELECT COUNT(DISTINCT customer_id) as distinct_customers, category FROM retail_sales
GROUP BY category
```

- Create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17)
```sql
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
```
- Findings
    - Customer Demographics: The dataset includes customers from various age groups, with sales distributed across different categories such as Clothing and Beauty.
    - High-Value Transactions: Several transactions had a total sale amount greater than 1000, indicating premium purchases.
    - Sales Trends: Monthly analysis shows variations in sales, helping identify peak seasons.
    - Customer Insights: The analysis identifies the top-spending customers and the most popular product categories.

## Conclusion
This project covered database setup, data cleaning, exploratory data analysis, and business-driven SQL queries. The findings from this project can help drive business decisions by understanding sales patterns, customer behavior, and product performance.
