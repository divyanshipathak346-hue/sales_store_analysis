CREATE TABLE sales_store(
transaction_id VARCHAR(15),
customer_id VARCHAR(15),
customer_name VARCHAR(15),
customer_age INT,
gender VARCHAR(15),
product_id VARCHAR(15),
product_name VARCHAR(15),
product_category VARCHAR(15),
quantiy INT,
prce FLOAT,
payment_mode VARCHAR(15),
purchase_date DATE,
time_of_purchase TIME,
status VARCHAR(15),
);

SELECT * FROM sales_store 

SET DATEFORMAT dmy
BULK INSERT sales_store 
FROM 'C:\DATA\MY SQL DATABASE FILE'
    WITH(
       FIRSTROW=2,
       FIELDTERMINATOR=',',
       ROWTERMINATOR='\n'
       );
       --yyyy-mm-d


 
SELECT * INTO sales FROM sales_store 
SELECT * FROM sales_store 
SELECT * FROM sales
       --data cleaning
--step 1: to check for duplicate
SELECT transaction_id,count(*)
FROM sales 
GROUP BY transaction_id  
HAVING COUNT(transaction_id) >1 

--TXN240646
--TXN342128
--TXN855235
--TXN981773
WITH CTE AS(
SELECT *,
   ROW_NUMBER() OVER(PARTITION BY transaction_id ORDER BY transaction_id) AS ROW_NUM
   FROM sales 
   )
   --DELETE FROM CTE
   --WHERE ROW_NUM = 2
   SELECT * FROM CTE 
   WHERE transaction_id IN ('TXN240646','TXN342128','TXN855235','TXN981773') 
   -- STEP 2: CORRECTION OF HEADERS
   SELECT * FROM sales
   EXEC sp_rename'sales.quantiy','quantity','COLUMN'
   EXEC sp_rename'sales.prce','price','COLUMN'
  -- step 3: to check datatype
  SELECT COLUMN_NAME, DATA_TYPE
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_NAME='SALES'
  --STEP 4 TO CHECK NULL VALUES
  -- NULL COUNT
  DECLARE @SQL NVARCHAR(MAX) = '';

  SELECT @SQL = STRING_AGG(
  'SELECT ''' + COLUMN_NAME + ''' AS ColumnName,'+
  'COUNT(*) AS NullCount '+
  'FROM ' + QUOTENAME(TABLE_SCHEMA) + '.sales ' +
  'WHERE ' + QUOTENAME(COLUMN_NAME) + ' IS NULL',
  ' UNION ALL '
  )
  WITHIN GROUP (ORDER BY COLUMN_NAME)
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_NAME = 'sales';

  --execute the dynamic sql
  EXEC sp_executesql @SQL;

  -- Treating null value
  SELECT *
  FROM sales
  WHERE transaction_id is null
  OR
  customer_id IS NULL
  OR
  customer_name IS NULL
  
  OR
  customer_age  IS NULL
  OR
  gender IS NULL
  OR
  product_id IS NULL
  OR
  product_name  IS NULL
  OR
  product_category  IS NULL
  OR
  quantity  IS NULL
  OR
  price IS NULL
  OR
  payment_mode IS NULL
  OR 
  purchase_date IS NULL
  OR
  time_of_purchase IS NULL
  OR 
  status IS NULL

  --- delete the outlier
  DELETE FROM sales
  WHERE transaction_id  IS NULL

  SELECT * FROM sales
  WHERE customer_name = 'Ehsaan Ram'

  UPDATE sales 
  SET customer_id = 'CUST9494'
  WHERE transaction_id = 'TXN977900'

   SELECT * FROM sales
  WHERE customer_name = 'Damini Raju'

  UPDATE sales 
  SET customer_id = 'CUST1401'
  WHERE transaction_id = 'TXN985663'

  SELECT * FROM sales
  WHERE customer_id  = 'CUST1003'

  UPDATE sales 
  SET customer_name  = 'Mahika Saini'
  WHERE transaction_id = 'TXN432798'

   UPDATE sales 
  SET customer_age   = '35',
      gender = 'Male'
  WHERE transaction_id = 'TXN432798'

  SELECT * FROM sales

  -- step:5 data cleaning
  SELECT DISTINCT gender
  FROM sales 
  UPDATE sales 
  SET gender   = 'M'
  WHERE gender = 'Male'

  UPDATE sales 
  SET gender  = 'F'
  WHERE gender  = 'Female'

  SELECT DISTINCT payment_mode 
  FROM sales 
 UPDATE sales 
  SET payment_mode   = 'Credit Card'
  WHERE  payment_mode = 'CC'

  --#DATA ANALYSIS--
  ---11. 5 MOST SELLING PRODUCT BY QUANTITY ( business problem: we don't know
  --which products are most in demand)--
  SELECT * FROM sales
  
  SELECT DISTINCT status  
  FROM sales 
  SELECT TOP 5 product_name,SUM(quantity) AS total_quantity_sold
  FROM sales
  WHERE status = 'delivered'
  GROUP BY product_name 
  ORDER BY total_quantity_sold DESC
  --( business impact: helps priotize stock and boost sales through targeted promotions)

  -- 2. which products are most frequently cancelled
  --( business problem: frequent cancellation affect revenue and customer trut)--
  SELECT TOP 5  product_name,COUNT(*) AS total_cancelled
  FROM sales
   WHERE status = 'cancelled'
  GROUP BY product_name 
  ORDER BY total_cancelled  DESC
  -- business impact : identify poor-performing products to improve quality or remove from catalog

  --3.what time of the day has the highest number of purchases?
  SELECT * FROM sales
   SELECT
        CASE 
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 0 AND 5 THEN 'NIGHT'
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 6 AND 11 THEN 'MORNING'
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 12 AND 17 THEN 'AFTERNOON'
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 18 AND 23 THEN 'EVENING'
END AS time_of_day,
COUNT(*) AS total_orders
FROM sales
GROUP BY 
   CASE
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 0 AND 5 THEN 'NIGHT'
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 6 AND 11 THEN 'MORNING'
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 12 AND 17 THEN 'AFTERNOON'
            WHEN DATEPART(HOUR,time_of_purchase) BETWEEN 18 AND 23 THEN 'EVENING'
    END
    ORDER BY total_orders  DESC
    --business problrm solved : find peak sales time.
    -- business impact: optimize staffing, promotions,server loads.

 --4. who are the top 5 highest spending customers?
 SELECT * FROM sales
 SELECT TOP 5 customer_name,
   FORMAT(SUM(price*quantity),'C0','en-IN') AS total_spend
 FROM sales
 GROUP BY customer_name
 ORDER BY  SUM(price*quantity) DESC
 --BUSINESS PROBLEM : identify VIP customers.
 --business impact: personalized offers, loyalty rewards , and retention

 -- 5. which product categories generate the highest revenue?
 SELECT * FROM sales
 SELECT product_category, 
 FORMAT(SUM(price*quantity),'C0','en-IN') AS revenue
 FROM sales
 GROUP BY product_category
 ORDER BY SUM(price*quantity) DESC
 --BUSINESS PROBLEM :identify top-performing product categories
 ---BUSINESS IMPACT: refine product strategy , supply chain , and promotions , allowing the buisness to invest more in high-margin or high-demand categories

 -- 6. what is the return and cancellation rate per product category?
 SELECT * FROM sales
 -- cancallation
 SELECT product_category,
 FORMAT(COUNT(CASE when status='cancelled'THEN 1 END )*100.0/COUNT(*),'N3')+' %' AS cancelled_percent
  FROM sales
 GROUP BY product_category
 ORDER BY cancelled_percent DESC   
 -- RETURN
 SELECT product_category,
 FORMAT(COUNT(CASE when status='returned'THEN 1 END )*100.0/COUNT(*),'N3')+' %' AS returned_percent
  FROM sales
 GROUP BY product_category
 ORDER BY returned_percent DESC   
 --BUSINESS PROBLEM: monitor dissatisfaction trends per category.
 --business impact: reduce returns , improve product discription,/expectations
 --helps identify and fix product or logistics issues.

 --7. what is the most preferred payment mode?
 SELECT * FROM sales
 SELECT payment_mode ,
 COUNT(payment_mode) AS total_count
  FROM sales
 GROUP BY payment_mode
 ORDER BY total_count DESC   
 -- business problem: know which payment option customers prefer.
 -- business imopact : stremline payment processing , prioritize popular modes.

 -- 8 how soes age group affect purchasing behavior?
  SELECT * FROM sales
  SELECT
    CASE
       WHEN customer_age BETWEEN 18 AND 25 THEN '18-25'
        WHEN customer_age BETWEEN 26 AND 35 THEN '26-35'
         WHEN customer_age BETWEEN 36 AND 50 THEN '36-50'
      ELSE '51+'
      END AS customer_age,
    FORMAT(SUM(price*quantity),'C0','en-IN') AS total_purchase
FROM sales
GROUP BY CASE
       WHEN customer_age BETWEEN 18 AND 25 THEN '18-25'
        WHEN customer_age BETWEEN 26 AND 35 THEN '26-35'
         WHEN customer_age BETWEEN 36 AND 50 THEN '36-50'
      ELSE '51+'
      END 
ORDER BY SUM(price*quantity) DESC
-- BUSINESS PROBLEM: understand customer demographics.
-- business impact : targeted marketing and product recommendation by age group.

--9. what is the monthly sales trend?
SELECT * FROM sales
--method 1
SELECT 
FORMAT(purchase_date,'yyyy-MM') AS Moth_year,

FORMAT(SUM(price*quantity),'C0','en-IN') AS total_sales,
SUM(quantity) AS total_quantity
FROM sales
GROUP BY FORMAT(purchase_date,'yyyy-MM')
--method 2 
SELECT * FROM sales
SELECT 
YEAR(purchase_date) AS years,
MONTH(purchase_date) AS months,
FORMAT(SUM(price*quantity),'C0','en-IN') AS total_sales,
SUM(quantity) AS total_quantity
FROM sales
GROUP BY YEAR(purchase_date),MONTH(purchase_date) 
ORDER BY months 
-- BUSINESS PROBLEM : sales fluctuations go unnoticed.
-- business impact: plan inventory and marketing according to seasonal trends.

-- 10. Are certain genders buying more specifice products categories?
SELECT * FROM sales
SELECT gender, product_category,COUNT(product_category) AS total_purchase
FROM sales
GROUP BY gender, product_category 
ORDER BY total_purchase DESC
-- business problem : gender-based product preferences.
-- business impact: personalized ads, gender-focused campaigns.


