-- Advanced SQL Queries for Retail Sales Analysis
-- Demonstrating complex analytical techniques

-- 1. WINDOW FUNCTIONS - Running totals and rankings
SELECT 
    Date,
    Category,
    Total_Sale,
    SUM(Total_Sale) OVER (ORDER BY Date) as running_total,
    RANK() OVER (PARTITION BY Category ORDER BY Total_Sale DESC) as category_rank,
    ROW_NUMBER() OVER (ORDER BY Total_Sale DESC) as overall_rank
FROM retail_sales
ORDER BY Date;

-- 2. ADVANCED AGGREGATIONS - Moving averages
SELECT 
    Date,
    Total_Sale,
    AVG(Total_Sale) OVER (
        ORDER BY Date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) as seven_day_moving_avg
FROM retail_sales
ORDER BY Date;

-- 3. COHORT ANALYSIS - Customer behavior patterns
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(Date, '%Y-%m') as sale_month,
        Category,
        COUNT(*) as transactions,
        SUM(Total_Sale) as revenue
    FROM retail_sales
    GROUP BY DATE_FORMAT(Date, '%Y-%m'), Category
),
category_growth AS (
    SELECT 
        sale_month,
        Category,
        revenue,
        LAG(revenue) OVER (PARTITION BY Category ORDER BY sale_month) as prev_month_revenue,
        CASE 
            WHEN LAG(revenue) OVER (PARTITION BY Category ORDER BY sale_month) IS NOT NULL 
            THEN ROUND(((revenue - LAG(revenue) OVER (PARTITION BY Category ORDER BY sale_month)) / LAG(revenue) OVER (PARTITION BY Category ORDER BY sale_month)) * 100, 2)
            ELSE NULL 
        END as growth_rate_percent
    FROM monthly_sales
)
SELECT * FROM category_growth
ORDER BY sale_month, Category;

-- 4. PERCENTILE ANALYSIS - Transaction value distribution
SELECT 
    Category,
    COUNT(*) as total_transactions,
    MIN(Total_Sale) as min_sale,
    MAX(Total_Sale) as max_sale,
    ROUND(AVG(Total_Sale), 2) as avg_sale,
    ROUND(PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY Total_Sale), 2) as q1_25th_percentile,
    ROUND(PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY Total_Sale), 2) as median_50th_percentile,
    ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY Total_Sale), 2) as q3_75th_percentile,
    ROUND(PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY Total_Sale), 2) as p95_percentile
FROM retail_sales
GROUP BY Category
ORDER BY avg_sale DESC;

-- 5. COMPLEX JOINS WITH SUBQUERIES - Category performance vs overall
WITH category_stats AS (
    SELECT 
        Category,
        COUNT(*) as category_transactions,
        SUM(Total_Sale) as category_revenue,
        AVG(Total_Sale) as category_avg_sale
    FROM retail_sales
    GROUP BY Category
),
overall_stats AS (
    SELECT 
        COUNT(*) as total_transactions,
        SUM(Total_Sale) as total_revenue,
        AVG(Total_Sale) as overall_avg_sale
    FROM retail_sales
)
SELECT 
    cs.Category,
    cs.category_transactions,
    ROUND((cs.category_transactions * 100.0 / os.total_transactions), 2) as transaction_share_percent,
    cs.category_revenue,
    ROUND((cs.category_revenue * 100.0 / os.total_revenue), 2) as revenue_share_percent,
    cs.category_avg_sale,
    os.overall_avg_sale,
    ROUND(((cs.category_avg_sale - os.overall_avg_sale) / os.overall_avg_sale) * 100, 2) as avg_sale_vs_overall_percent
FROM category_stats cs
CROSS JOIN overall_stats os
ORDER BY cs.category_revenue DESC;

-- 6. TIME SERIES ANALYSIS - Day of week performance
SELECT 
    DAYNAME(Date) as day_of_week,
    DAYOFWEEK(Date) as day_number,
    COUNT(*) as transactions,
    SUM(Total_Sale) as daily_revenue,
    AVG(Total_Sale) as avg_transaction_value,
    SUM(Quantity) as total_items_sold
FROM retail_sales
GROUP BY DAYNAME(Date), DAYOFWEEK(Date)
ORDER BY day_number;

-- 7. ADVANCED FILTERING - High-value customer transactions
WITH high_value_threshold AS (
    SELECT AVG(Total_Sale) + (2 * STDDEV(Total_Sale)) as threshold
    FROM retail_sales
)
SELECT 
    rs.Sale_ID,
    rs.Date,
    rs.Category,
    rs.Product_Name,
    rs.Total_Sale,
    'High Value Transaction' as transaction_type
FROM retail_sales rs
CROSS JOIN high_value_threshold hvt
WHERE rs.Total_Sale > hvt.threshold
ORDER BY rs.Total_Sale DESC;

-- 8. SEASONAL ANALYSIS - Quarter comparison
SELECT 
    YEAR(Date) as year,
    QUARTER(Date) as quarter,
    CONCAT('Q', QUARTER(Date), ' ', YEAR(Date)) as quarter_year,
    COUNT(*) as transactions,
    SUM(Total_Sale) as quarterly_revenue,
    AVG(Total_Sale) as avg_transaction_value,
    SUM(Total_Sale) - LAG(SUM(Total_Sale)) OVER (ORDER BY YEAR(Date), QUARTER(Date)) as revenue_change_from_prev_quarter
FROM retail_sales
GROUP BY YEAR(Date), QUARTER(Date)
ORDER BY year, quarter;

-- 9. PRODUCT PERFORMANCE MATRIX - ABC Analysis
WITH product_analysis AS (
    SELECT 
        Product_Name,
        Category,
        COUNT(*) as frequency,
        SUM(Total_Sale) as total_revenue,
        SUM(Quantity) as total_quantity
    FROM retail_sales
    GROUP BY Product_Name, Category
),
revenue_rankings AS (
    SELECT 
        *,
        NTILE(3) OVER (ORDER BY total_revenue DESC) as revenue_tier,
        NTILE(3) OVER (ORDER BY frequency DESC) as frequency_tier
    FROM product_analysis
)
SELECT 
    Product_Name,
    Category,
    total_revenue,
    frequency,
    total_quantity,
    CASE 
        WHEN revenue_tier = 1 AND frequency_tier = 1 THEN 'A - High Revenue, High Frequency'
        WHEN revenue_tier = 1 THEN 'B - High Revenue, Lower Frequency'
        WHEN frequency_tier = 1 THEN 'C - Lower Revenue, High Frequency'
        ELSE 'D - Lower Revenue, Lower Frequency'
    END as product_classification
FROM revenue_rankings
ORDER BY total_revenue DESC;

-- 10. COMPLEX CASE STUDY - Monthly category trends with YoY comparison
SELECT 
    DATE_FORMAT(Date, '%Y') as year,
    DATE_FORMAT(Date, '%m') as month,
    Category,
    SUM(Total_Sale) as monthly_revenue,
    LAG(SUM(Total_Sale), 12) OVER (PARTITION BY Category, DATE_FORMAT(Date, '%m') ORDER BY DATE_FORMAT(Date, '%Y')) as same_month_prev_year,
    CASE 
        WHEN LAG(SUM(Total_Sale), 12) OVER (PARTITION BY Category, DATE_FORMAT(Date, '%m') ORDER BY DATE_FORMAT(Date, '%Y')) IS NOT NULL
        THEN ROUND(((SUM(Total_Sale) - LAG(SUM(Total_Sale), 12) OVER (PARTITION BY Category, DATE_FORMAT(Date, '%m') ORDER BY DATE_FORMAT(Date, '%Y'))) / 
             LAG(SUM(Total_Sale), 12) OVER (PARTITION BY Category, DATE_FORMAT(Date, '%m') ORDER BY DATE_FORMAT(Date, '%Y'))) * 100, 2)
        ELSE NULL
    END as yoy_growth_percent
FROM retail_sales
GROUP BY DATE_FORMAT(Date, '%Y'), DATE_FORMAT(Date, '%m'), Category
ORDER BY year, month, Category;
