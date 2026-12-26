-- =============================================================================
-- E-Commerce Analytics Views for Power BI
-- =============================================================================

-- 1. REVENUE SUMMARY VIEW
CREATE OR ALTER VIEW vw_revenue_summary AS
SELECT
    YEAR(t.order_date) AS Year,
    MONTH(t.order_date) AS Month,
    CONCAT(YEAR(t.order_date), '-', FORMAT(MONTH(t.order_date), '00')) AS YearMonth,
    COUNT(DISTINCT t.order_id) AS Total_Orders,
    COUNT(DISTINCT t.customer_id) AS Unique_Customers,
    SUM(t.total_amount) AS Total_Revenue,
    AVG(t.total_amount) AS Avg_Order_Value,
    SUM(CASE WHEN t.status = 'Completed' THEN t.total_amount ELSE 0 END) AS Completed_Revenue
FROM transactions t
GROUP BY YEAR(t.order_date), MONTH(t.order_date);
GO

-- 2. PRODUCT PERFORMANCE VIEW (fixed: sales and ratings aggregated separately)
CREATE OR ALTER VIEW vw_product_performance AS
WITH sales AS (
    SELECT t.product_id,
           COUNT(t.order_id) AS Total_Orders,
           SUM(t.quantity) AS Total_Quantity_Sold,
           SUM(t.total_amount) AS Total_Revenue,
           SUM(p.cost_price * t.quantity) AS Total_Cost,
           COUNT(DISTINCT t.customer_id) AS Unique_Customers
    FROM transactions t
    JOIN products p ON t.product_id = p.product_id
    GROUP BY t.product_id
),
rating AS (
    SELECT t.product_id, AVG(r.rating) AS Avg_Rating
    FROM reviews r
    JOIN transactions t ON r.order_id = t.order_id
    GROUP BY t.product_id
)
SELECT p.product_id, p.product_name, p.category, p.unit_price, p.stock_quantity,
       ISNULL(s.Total_Orders, 0) AS Total_Orders,
       ISNULL(s.Total_Quantity_Sold, 0) AS Total_Quantity_Sold,
       ISNULL(s.Total_Revenue, 0) AS Total_Revenue,
       r.Avg_Rating,
       ISNULL(s.Unique_Customers, 0) AS Unique_Customers,
       ROUND((s.Total_Revenue - s.Total_Cost) / NULLIF(s.Total_Revenue, 0) * 100, 2) AS Profit_Margin_Pct
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
LEFT JOIN rating r ON p.product_id = r.product_id;
GO

-- 3. CUSTOMER RFM VIEW
CREATE OR ALTER VIEW vw_customer_rfm AS
SELECT
    c.customer_id,
    c.customer_name,
    c.email,
    c.country,
    c.customer_segment,
    MAX(t.order_date) AS Last_Purchase_Date,
    COUNT(DISTINCT t.order_id) AS Purchase_Frequency,
    SUM(t.total_amount) AS Lifetime_Value,
    AVG(t.total_amount) AS Avg_Order_Value,
    MIN(t.order_date) AS First_Purchase_Date,
    DATEDIFF(DAY, MAX(t.order_date), GETDATE()) AS Days_Since_Last_Purchase
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.customer_name, c.email, c.country, c.customer_segment;
GO

-- 4. ORDER STATUS SUMMARY VIEW
CREATE OR ALTER VIEW vw_order_status_summary AS
SELECT
    status,
    COUNT(order_id) AS Order_Count,
    SUM(total_amount) AS Total_Amount,
    AVG(total_amount) AS Avg_Amount,
    ROUND(COUNT(order_id) * 100.0 / (SELECT COUNT(*) FROM transactions), 2) AS Percentage
FROM transactions
GROUP BY status;
GO

-- 5. CATEGORY ANALYSIS VIEW (fixed: sales and ratings aggregated separately)
CREATE OR ALTER VIEW vw_category_analysis AS
WITH prod AS (
    SELECT category, COUNT(*) AS Product_Count
    FROM products
    GROUP BY category
),
sales AS (
    SELECT p.category,
           COUNT(DISTINCT t.order_id) AS Total_Orders,
           COUNT(DISTINCT t.customer_id) AS Unique_Customers,
           SUM(t.quantity) AS Total_Units_Sold,
           SUM(t.total_amount) AS Total_Revenue
    FROM products p
    JOIN transactions t ON p.product_id = t.product_id
    GROUP BY p.category
),
ratings AS (
    SELECT p.category, AVG(r.rating) AS Avg_Rating
    FROM reviews r
    JOIN transactions t ON r.order_id = t.order_id
    JOIN products p ON t.product_id = p.product_id
    GROUP BY p.category
)
SELECT pr.category,
       pr.Product_Count,
       s.Total_Orders,
       s.Unique_Customers,
       s.Total_Units_Sold,
       s.Total_Revenue,
       ra.Avg_Rating,
       ROUND(s.Total_Revenue * 100.0 / (SELECT SUM(total_amount) FROM transactions), 2) AS Revenue_Share_Pct
FROM prod pr
LEFT JOIN sales s ON pr.category = s.category
LEFT JOIN ratings ra ON pr.category = ra.category;
GO

-- 6. COUNTRY PERFORMANCE VIEW (fixed: sales and ratings aggregated separately)
CREATE OR ALTER VIEW vw_country_performance AS
WITH cust AS (
    SELECT country, COUNT(*) AS Total_Customers
    FROM customers
    GROUP BY country
),
sales AS (
    SELECT c.country,
           COUNT(DISTINCT t.order_id) AS Total_Orders,
           SUM(t.total_amount) AS Total_Revenue,
           AVG(t.total_amount) AS Avg_Order_Value
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
    GROUP BY c.country
),
ratings AS (
    SELECT c.country, AVG(r.rating) AS Avg_Rating
    FROM reviews r
    JOIN transactions t ON r.order_id = t.order_id
    JOIN customers c ON t.customer_id = c.customer_id
    GROUP BY c.country
)
SELECT cu.country,
       cu.Total_Customers,
       ISNULL(s.Total_Orders, 0) AS Total_Orders,
       ISNULL(s.Total_Revenue, 0) AS Total_Revenue,
       s.Avg_Order_Value,
       ra.Avg_Rating
FROM cust cu
LEFT JOIN sales s ON cu.country = s.country
LEFT JOIN ratings ra ON cu.country = ra.country;
GO

-- 7. MONTHLY TRENDS VIEW
CREATE OR ALTER VIEW vw_monthly_trends AS
SELECT
    YEAR(t.order_date) AS Year,
    MONTH(t.order_date) AS Month,
    DATEFROMPARTS(YEAR(t.order_date), MONTH(t.order_date), 1) AS Month_Start,
    COUNT(t.order_id) AS Orders,
    SUM(t.total_amount) AS Revenue,
    COUNT(DISTINCT t.customer_id) AS Active_Customers,
    SUM(CASE WHEN t.status = 'Completed' THEN 1 ELSE 0 END) AS Completed_Orders,
    ROUND(SUM(CASE WHEN t.status = 'Completed' THEN 1 ELSE 0 END) * 100.0 / COUNT(t.order_id), 2) AS Completion_Rate
FROM transactions t
GROUP BY YEAR(t.order_date), MONTH(t.order_date);
GO

-- 8. INVENTORY STATUS VIEW
CREATE OR ALTER VIEW vw_inventory_status AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.stock_quantity,
    p.reorder_level,
    COUNT(t.order_id) AS Orders_Last_30_Days,
    CASE
        WHEN p.stock_quantity < p.reorder_level THEN 'URGENT'
        WHEN p.stock_quantity < (p.reorder_level * 2) THEN 'LOW'
        ELSE 'ADEQUATE'
    END AS Stock_Status
FROM products p
LEFT JOIN transactions t ON p.product_id = t.product_id
    AND t.order_date >= DATEADD(DAY, -30, GETDATE())
GROUP BY p.product_id, p.product_name, p.category, p.stock_quantity, p.reorder_level;
GO 