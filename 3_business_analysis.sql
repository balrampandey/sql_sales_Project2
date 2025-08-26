-- Key business analysis queries

-- 1. Revenue by category
SELECT * FROM retail_sales;

SELECT
	COUNT(*) AS Transaction_Count,
    SUM(Total_Sale) AS Total_Revenue,
	ROUND(AVG(Total_Sale),2) AS Total_Average_Sales,
    ROUND(SUM(Total_Sale) * 100.0 / (SELECT SUM(Total_Sale) FROM retail_sales), 2) as Revenue_Percentage
FROM retail_sales
GROUP BY Category
ORDER BY Total_Revenue DESC;

-- 2. Monthly sales trends
SELECT 
    YEAR(Date) as Years,
    MONTH(Date) as Months,
    COUNT(*) as Transactions,
    SUM(Total_Sale) as Monthly_Revenue
FROM retail_sales
GROUP BY YEAR(Date), MONTH(Date)
ORDER BY Years, Months;

-- 3. Top 10 products by revenue
SELECT 
    Product_Name,
    Category,
    COUNT(*) as Times_Sold,
    SUM(Quantity) as Total_Quantity_Sold,
    SUM(Total_Sale) as Total_Revenue
FROM retail_sales
GROUP BY Product_Name, Category
ORDER BY Total_Revenue DESC
LIMIT 10;

-- 4. High-value transactions analysis
SELECT 
    COUNT(*) as High_Value_Transactions,
   ROUND(AVG(Total_Sale),2) as Avg_High_Value_Sale
FROM retail_sales
WHERE Total_Sale > (SELECT AVG(Total_Sale) * 2 FROM retail_sales);