-- Basic data exploration queries

-- 1. Total number of records
SELECT *
	FROM retail_sales;
SELECT
	COUNT(*) AS total_record
    FROM retail_sales;
-- 2. Date range of the dataset
SELECT 
    MIN(Date) as earliest_date,
    MAX(Date) as latest_date,
    DATEDIFF(MAX(Date), MIN(Date)) as date_span_days
FROM retail_sales;
-- 3. Unique categories and products
SELECT
	COUNT(DISTINCT Category) AS Categories,
    COUNT(DISTINCT Product_Name) AS Products
FROM
	retail_sales;
-- 4. Check for null values
SELECT * FROM retail_sales;
SELECT
	SUM(CASE WHEN Sale_id IS NULL THEN 1 ELSE 0 END) AS Sales_Null,
    SUM(CASE WHEN Date IS NULL THEN 1 ELSE 0 END) AS Date_Null,
    SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS Cat_Null,
    SUM(CASE WHEN Product_Name IS NULL THEN 1 ELSE 0 END) AS Pro_Null,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Price_Null,
    SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS Qua_Null,
    SUM(CASE WHEN Total_Sale IS NULL THEN 1 ELSE 0 END) AS Total_Null
	FROM retail_sales;

    