-- 21. Calculate total revenue per vendor.
SELECT CONCAT(v.vendor_id, " ", v.Business_name) AS Name, SUM(oi.subtotal) AS Total_Revenue 
FROM Vendor AS v JOIN Order_item AS oi
ON oi.Vendor_ID= v.Vendor_ID
GROUP BY Name;

-- 22. Find customers who purchased from more than two vendors.
SELECT c.Full_name AS Name, COUNT(DISTINCT v.Vendor_ID) AS TOTAL_VENDOR FROM customer AS c
JOIN Porder AS o 
ON o.Customer_ID=c.Customer_ID
JOIN Payment AS p
ON p.Order_ID=o.Order_ID
JOIN Order_item AS oi
ON p.Order_ID=oi.Order_ID
JOIN Vendor AS v
ON oi.Vendor_ID= v.Vendor_ID
GROUP BY c.Full_name
HAVING COUNT(DISTINCT v.Vendor_ID)>2;


-- 23. Show monthly sales summary for the current year.
SELECT DATE_FORMAT(o.Order_date, '%b') AS Month, SUM(p.Amount) AS Total_Sales 
FROM POrder AS o 
JOIN Payment AS p ON o.Order_ID = p.Order_ID 
WHERE YEAR(o.Order_date) = YEAR(CURRENT_DATE) 
GROUP BY Month, MONTH(o.Order_date)
ORDER BY MONTH(o.Order_date);


-- 24. Identify vendors who exceeded their product listing limit.
SELECT v.Business_Name AS Vendor, COUNT(pr.Product_ID) AS ProductCount, sp.Product_listing_limit AS LIMITS
FROM Vendor v 
JOIN Subscription_plan sp 
ON v.Subscriptionplan_ID = sp.Subscriptionplan_ID 
JOIN Product pr ON v.Vendor_ID = pr.Vendor_ID 
GROUP BY Vendor, LIMITS 
HAVING COUNT(pr.Product_ID) > LIMITS;


-- 25. Write a query using a CTE to rank vendors based on total sales.
WITH VendorSales AS (
        SELECT 
        v.Vendor_ID,
        v.Business_name,
        SUM(oi.Subtotal) AS Total_Revenue
    FROM Vendor v
    JOIN Order_Item AS oi ON v.Vendor_ID = oi.Vendor_ID
    GROUP BY v.Vendor_ID, v.Business_name
)
SELECT 
    vs.Business_name,
    vs.Total_Revenue
FROM VendorSales AS vs
ORDER BY vs.Total_Revenue DESC;
