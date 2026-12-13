USE test_env;

-- A. Size and date range
SELECT COUNT(*) AS total_rows,
       MIN(Order_Date_DD_MM_YYYY) AS first_date,
       MAX(Order_Date_DD_MM_YYYY) AS last_date,
       COUNT(DISTINCT Order_Date_DD_MM_YYYY) AS distinct_days
FROM new_table;

-- B (fixed). Nulls per column
SELECT
  SUM(CASE WHEN Order_Date_DD_MM_YYYY IS NULL THEN 1 ELSE 0 END) AS null_date,
  SUM(CASE WHEN Product_ID IS NULL THEN 1 ELSE 0 END) AS null_product_id,
  SUM(CASE WHEN Availability IS NULL THEN 1 ELSE 0 END) AS null_availability,
  SUM(CASE WHEN Demand IS NULL THEN 1 ELSE 0 END) AS null_demand,
  SUM(CASE WHEN product_name IS NULL THEN 1 ELSE 0 END) AS null_name,
  SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS null_price
FROM new_table;

-- C. Duplicate rows (same date and product)
SELECT Order_Date_DD_MM_YYYY, Product_ID, COUNT(*) AS cnt
FROM new_table
GROUP BY Order_Date_DD_MM_YYYY, Product_ID
HAVING COUNT(*) > 1;

-- D. Impossible values
SELECT COUNT(*) AS bad_rows
FROM new_table
WHERE Demand < 0 OR Availability < 0 OR unit_price <= 0;

-- E. Product names (look for extra spaces or mixed case)
SELECT product_name, COUNT(*) AS cnt
FROM new_table
GROUP BY product_name
ORDER BY product_name;

-- F. Does LOSS/PROFIT match availability minus demand?
SELECT
  SUM(CASE WHEN CAST(Availability AS INT) - CAST(Demand AS INT) > 0 THEN 1 ELSE 0 END) AS profit_rows,
  SUM(CASE WHEN CAST(Availability AS INT) - CAST(Demand AS INT) < 0 THEN 1 ELSE 0 END) AS loss_rows,
  SUM(CASE WHEN CAST(Availability AS INT) - CAST(Demand AS INT) = 0 THEN 1 ELSE 0 END) AS break_even_rows,
  SUM(CASE WHEN CAST(Availability AS INT) - CAST(Demand AS INT) > 0
           THEN (CAST(Availability AS INT) - CAST(Demand AS INT)) * unit_price ELSE 0 END) AS total_profit,
  SUM(CASE WHEN CAST(Availability AS INT) - CAST(Demand AS INT) < 0
           THEN (CAST(Availability AS INT) - CAST(Demand AS INT)) * unit_price ELSE 0 END) * -1 AS total_loss
FROM new_table;


USE test_env;

-- G. Recompute Page 1 from SQL
SELECT
  SUM(CAST(Demand AS INT))       AS total_demand,
  SUM(CAST(Availability AS INT)) AS total_availability,
  SUM(CAST(Demand AS INT)) - SUM(CAST(Availability AS INT)) AS supply_shortage,
  COUNT(DISTINCT Order_Date_DD_MM_YYYY) AS days
FROM new_table;

-- H. Future-dated rows
SELECT COUNT(*) AS future_rows
FROM new_table
WHERE Order_Date_DD_MM_YYYY > CAST(GETDATE() AS DATE);

-- I. Hidden spaces in names, and one name per product ID
SELECT COUNT(*) AS names_with_spaces
FROM new_table WHERE product_name <> LTRIM(RTRIM(product_name));

SELECT Product_ID, COUNT(DISTINCT product_name) AS names_per_id
FROM new_table GROUP BY Product_ID HAVING COUNT(DISTINCT product_name) > 1;



CREATE DATABASE production_env;
GO
USE production_env;
GO

SELECT
  CAST(Order_Date_DD_MM_YYYY AS DATE) AS Order_Date_DD_MM_YYYY,
  CAST(Product_ID AS INT)             AS Product_ID,
  CAST(Availability AS INT)           AS Availability,
  CAST(Demand AS INT)                 AS Demand,
  LTRIM(RTRIM(product_name))          AS product_name,
  unit_price
INTO dbo.demand_availability_clean
FROM test_env..new_table;
