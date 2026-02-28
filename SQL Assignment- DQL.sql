
-- 15. Display all vendors with their plan name and commission percentage.
SELECT V.Business_name, Plan_name, Commission_percentage FROM Subscription_Plan as SP
JOIN Vendor as V ON SP.Subscriptionplan_id=V.Subscriptionplan_id;

-- 16. Show all products with total available stock across all warehouses.
SELECT p.Product_name, SUM(ws.Quantity) AS TotalStock 
FROM Product AS p 
JOIN Product_Variation pv 
ON p.Product_ID = pv.Product_ID 
JOIN Warehouse_Stock ws 
ON pv.Variation_ID = ws.Variation_ID 
GROUP BY p.Product_name;

-- 17. List all orders placed in the last 30 days.
SELECT * FROM POrder WHERE Order_Date >= (CURRENT_DATE - INTERVAL 30 DAY);

-- 18. Find top 5 best-selling product variations.
SELECT p.Product_name AS Name, pv.Size, pv.Color, SUM(oi.Quantity) AS TotalSold 
FROM Order_Item AS oi 
JOIN Product_Variation AS pv 
ON oi.Variation_ID = pv.Variation_ID 
JOIN Product AS p
ON p.Product_id = pv.Product_id
GROUP BY pv.SKU 
ORDER BY TotalSold DESC 
LIMIT 5;

-- 19. Show customers who requested returns.
SELECT DISTINCT c.Full_name as Name, c.Phone as Phone
FROM Oreturn as r JOIN Porder as o
ON r.Order_id=o.Order_id
JOIN Customer as c
ON c.Customer_id=o.Customer_id;

-- 20. Retrieve orders that are delivered but payment status is not "Paid".
SELECT o.Order_Id, p.Payment_status AS Payment_Status, o.Order_status AS Delivery_Status FROM Porder AS o
JOIN Payment AS p
ON p.Order_id=o.Order_id
WHERE p.Payment_status <> 'Paid' AND o.Order_status= 'Delivered';



