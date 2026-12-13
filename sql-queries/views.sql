-- =============================================================================
-- E-Commerce Analytics Views for Power BI
-- =============================================================================

-- 1. REVENUE SUMMARY VIEW
CREATE VIEW vw_revenue_summary AS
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

-- 2. PRODUCT PERFORMANCE VIEW
CREATE VIEW vw_product_performance AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    p.stock_quantity,
    COUNT(t.order_id) AS Total_Orders,
    SUM(t.quantity) AS Total_Quantity_Sold,
    SUM(t.total_amount) AS Total_Revenue,
    AVG(r.rating) AS Avg_Rating,
    COUNT(DISTINCT t.customer_id) AS Unique_Customers,
    ROUND((SUM(t.total_amount) - SUM(p.cost_price * t.quantity)) / SUM(t.total_amount) * 100, 2) AS Profit_Margin_Pct
FROM products p
LEFT JOIN transactions t ON p.product_id = t.product_id
LEFT JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.product_id, p.product_name, p.category, p.unit_price, p.stock_quantity;
GO

-- 3. CUSTOMER RFM VIEW
CREATE VIEW vw_customer_rfm AS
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
CREATE VIEW vw_order_status_summary AS
SELECT
    status,
    COUNT(order_id) AS Order_Count,
    SUM(total_amount) AS Total_Amount,
    AVG(total_amount) AS Avg_Amount,
    ROUND(COUNT(order_id) * 100.0 / (SELECT COUNT(*) FROM transactions), 2) AS Percentage
FROM transactions
GROUP BY status;
GO

-- 5. CATEGORY ANALYSIS VIEW
CREATE VIEW vw_category_analysis AS
SELECT
    p.category,
    COUNT(DISTINCT t.order_id) AS Total_Orders,
    COUNT(DISTINCT t.customer_id) AS Unique_Customers,
    COUNT(DISTINCT p.product_id) AS Product_Count,
    SUM(t.quantity) AS Total_Units_Sold,
    SUM(t.total_amount) AS Total_Revenue,
    AVG(r.rating) AS Avg_Rating,
    ROUND(SUM(t.total_amount) * 100.0 / (SELECT SUM(total_amount) FROM transactions), 2) AS Revenue_Share_Pct
FROM products p
LEFT JOIN transactions t ON p.product_id = t.product_id
LEFT JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.category;
GO

-- 6. COUNTRY PERFORMANCE VIEW
CREATE VIEW vw_country_performance AS
SELECT
    c.country,
    COUNT(DISTINCT c.customer_id) AS Total_Customers,
    COUNT(DISTINCT t.order_id) AS Total_Orders,
    SUM(t.total_amount) AS Total_Revenue,
    AVG(t.total_amount) AS Avg_Order_Value,
    AVG(r.rating) AS Avg_Rating
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
LEFT JOIN reviews r ON t.order_id = r.order_id
GROUP BY c.country;
GO

-- 7. MONTHLY TRENDS VIEW
CREATE VIEW vw_monthly_trends AS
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
CREATE VIEW vw_inventory_status AS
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