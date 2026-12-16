/* =====================================================================
   Amazon E-commerce Sales Analysis
   Tool    : Microsoft SQL Server (T-SQL)
   Table   : ecommerce_sales  (100,000 orders, Jan 2020 - Dec 2024)
   Author  : Kartikey Upadhyay
   ===================================================================== */


/* ---------------------------------------------------------------------
   1. KPIs
   --------------------------------------------------------------------- */

-- 1.1 Total Revenue
SELECT ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM ecommerce_sales;

-- 1.2 Total Orders
SELECT COUNT(DISTINCT OrderID) AS Total_Orders
FROM ecommerce_sales;

-- 1.3 Total Quantity Sold
SELECT SUM(Quantity) AS Total_Quantity_Sold
FROM ecommerce_sales;

-- 1.4 Average Order Value (AOV)
SELECT ROUND(SUM(TotalAmount) * 1.0 / COUNT(DISTINCT OrderID), 2) AS AOV
FROM ecommerce_sales;

-- 1.5 Cancellation Rate (% of all orders)
SELECT ROUND(
         COUNT(CASE WHEN OrderStatus = 'Cancelled' THEN 1 END) * 100.0 / COUNT(*),
       2) AS Cancellation_Rate
FROM ecommerce_sales;

-- 1.6 Shipping Cost as % of Revenue
SELECT ROUND(SUM(ShippingCost) * 100.0 / SUM(TotalAmount), 2) AS Shipping_Cost_Percentage
FROM ecommerce_sales;


/* ---------------------------------------------------------------------
   2. Sales trends
   --------------------------------------------------------------------- */

-- 2.1 Monthly sales trend
SELECT
    YEAR(OrderDate)            AS Year,
    MONTH(OrderDate)           AS Month_No,
    DATENAME(MONTH, OrderDate) AS Month_Name,
    ROUND(SUM(TotalAmount), 2) AS Monthly_Revenue
FROM ecommerce_sales
GROUP BY YEAR(OrderDate), MONTH(OrderDate), DATENAME(MONTH, OrderDate)
ORDER BY Year, Month_No;

-- 2.2 Month-over-Month (MoM) revenue growth
WITH MonthlyRevenue AS (
    SELECT
        YEAR(OrderDate)  AS Year,
        MONTH(OrderDate) AS Month_No,
        SUM(TotalAmount) AS Total_Revenue
    FROM ecommerce_sales
    GROUP BY YEAR(OrderDate), MONTH(OrderDate)
)
SELECT
    Year,
    Month_No,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(LAG(Total_Revenue) OVER (ORDER BY Year, Month_No), 2) AS Previous_Month_Revenue,
    ROUND(
        (Total_Revenue - LAG(Total_Revenue) OVER (ORDER BY Year, Month_No)) * 100.0
        / LAG(Total_Revenue) OVER (ORDER BY Year, Month_No),
    2) AS MoM_Growth_Percentage
FROM MonthlyRevenue
ORDER BY Year, Month_No;

-- 2.3 Monthly revenue trend by category
SELECT
    YEAR(OrderDate)            AS Year,
    MONTH(OrderDate)           AS Month_No,
    DATENAME(MONTH, OrderDate) AS Month_Name,
    Category,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM ecommerce_sales
GROUP BY YEAR(OrderDate), MONTH(OrderDate), DATENAME(MONTH, OrderDate), Category
ORDER BY Year, Month_No, Total_Revenue DESC;


/* ---------------------------------------------------------------------
   3. Orders: delivered vs cancelled
   --------------------------------------------------------------------- */

-- 3.1 Order count by every status
SELECT
    OrderStatus,
    COUNT(*) AS Total_Orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS Percentage_Of_All_Orders
FROM ecommerce_sales
GROUP BY OrderStatus
ORDER BY Total_Orders DESC;

-- 3.2 Delivered vs Cancelled only (percentage is out of these two statuses)
SELECT
    OrderStatus,
    COUNT(*) AS Total_Orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS Percentage_Of_Delivered_Plus_Cancelled
FROM ecommerce_sales
WHERE OrderStatus IN ('Delivered', 'Cancelled')
GROUP BY OrderStatus;


/* ---------------------------------------------------------------------
   4. Products
   --------------------------------------------------------------------- */

-- 4.1 Top 10 products by revenue, with total quantity and the country
--     that brings the most revenue for each product
WITH Best_Product AS (
    SELECT TOP 10
        ProductName,
        SUM(Quantity)              AS Total_Sales,
        ROUND(SUM(TotalAmount), 2) AS Total_Revenue
    FROM ecommerce_sales
    GROUP BY ProductName
    ORDER BY SUM(TotalAmount) DESC
),
Country_Rank AS (
    SELECT
        e.Country,
        e.ProductName,
        SUM(e.Quantity)    AS Country_Sales,
        SUM(e.TotalAmount) AS Country_Revenue,
        ROW_NUMBER() OVER (PARTITION BY e.ProductName ORDER BY SUM(e.TotalAmount) DESC) AS Rank_No
    FROM ecommerce_sales e
    JOIN Best_Product bp ON e.ProductName = bp.ProductName
    GROUP BY e.Country, e.ProductName
)
SELECT
    bp.ProductName,
    bp.Total_Sales,
    bp.Total_Revenue,
    cr.Country                    AS Top_Country,
    cr.Country_Sales,
    ROUND(cr.Country_Revenue, 2)  AS Country_Revenue
FROM Best_Product bp
JOIN Country_Rank cr ON bp.ProductName = cr.ProductName
WHERE cr.Rank_No = 1
ORDER BY bp.Total_Revenue DESC;

-- 4.2 Top 3 brands by quantity sold
SELECT TOP 3
    Brand,
    SUM(Quantity) AS Total_Sales
FROM ecommerce_sales
GROUP BY Brand
ORDER BY Total_Sales DESC;

-- 4.3 How do discounts affect sales?
SELECT
    CONCAT(ROUND(Discount * 100, 0), '%')                       AS Discount,
    ROUND(SUM(TotalAmount), 2)                                  AS Total_Revenue,
    COUNT(DISTINCT OrderID)                                     AS Order_Count,
    ROUND(SUM(TotalAmount) * 1.0 / COUNT(DISTINCT OrderID), 2)  AS AOV,
    SUM(Quantity)                                               AS Total_Quantity
FROM ecommerce_sales
GROUP BY Discount
ORDER BY Discount;


/* ---------------------------------------------------------------------
   5. Geography
   --------------------------------------------------------------------- */

-- 5.1 Revenue and orders by country, with % contribution and rank
SELECT
    Country,
    COUNT(DISTINCT OrderID)    AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue,
    ROUND(AVG(TotalAmount), 2) AS Avg_Order_Value,
    ROUND(SUM(TotalAmount) * 100.0 / SUM(SUM(TotalAmount)) OVER (), 2) AS Revenue_Contribution_Percentage,
    RANK() OVER (ORDER BY SUM(TotalAmount) DESC) AS Rank_Based_On_Revenue
FROM ecommerce_sales
GROUP BY Country
ORDER BY Total_Revenue DESC;

-- 5.2 Top 3 cities by revenue
SELECT TOP 3
    City,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue,
    COUNT(DISTINCT OrderID)    AS Order_Volume
FROM ecommerce_sales
GROUP BY City
ORDER BY Total_Revenue DESC;

-- 5.3 Bottom 3 city + country combinations by revenue
SELECT TOP 3
    City,
    Country,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue,
    COUNT(DISTINCT OrderID)    AS Order_Volume
FROM ecommerce_sales
GROUP BY City, Country
ORDER BY Total_Revenue ASC;


/* ---------------------------------------------------------------------
   6. Customers
   --------------------------------------------------------------------- */

-- 6.1 Repeat customers (more than one order)
SELECT
    CustomerID,
    COUNT(DISTINCT OrderID) AS Total_Orders
FROM ecommerce_sales
GROUP BY CustomerID
HAVING COUNT(DISTINCT OrderID) > 1
ORDER BY Total_Orders DESC;

-- 6.2 Top 10 customers by revenue
SELECT TOP 10
    CustomerID,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM ecommerce_sales
GROUP BY CustomerID
ORDER BY Total_Revenue DESC;

/* Data quality note:
   Many CustomerID values are linked to more than one CustomerName
   (29,643 of 43,233 IDs). So CustomerID is used as the only customer
   key in 6.1 and 6.2. This should be fixed during data cleaning. */


/* ---------------------------------------------------------------------
   7. Sellers and payments
   --------------------------------------------------------------------- */

-- 7.1 Top 5 sellers by revenue
SELECT TOP 5
    SellerID,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM ecommerce_sales
GROUP BY SellerID
ORDER BY Total_Revenue DESC;

-- 7.2 Most used payment methods
SELECT
    PaymentMethod,
    COUNT(*) AS Order_Count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS Order_Percentage
FROM ecommerce_sales
GROUP BY PaymentMethod
ORDER BY Order_Count DESC;
