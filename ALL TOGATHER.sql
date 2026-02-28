-- DDL
-- create database
CREATE DATABASE Multi_Vendor_SaaS;

-- use database
USE Multi_Vendor_SaaS;

-- create subscription table
CREATE TABLE Subscription_Plan(
    Subscriptionplan_id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Plan_name VARCHAR(20) NOT NULL CHECK (Plan_name in ('Basic', 'Standard', 'Enterprise')), -- Check for 3 types
    Monthly_fee DECIMAL(8, 2) NOT NULL,
    Product_listing_limit INT NOT NULL,
    Commission_percentage DECIMAL(8, 2) NOT NULL,
    Features VARCHAR(255) NOT NULL
    );
    
ALTER TABLE Subscription_Plan MODIFY COLUMN Features VARCHAR(255) NULL; -- during DML data entry It found that one entry doesnt have any value so I made it null

-- create vendor table 
-- 5. Write SQL to create the Vendor table with: a. Unique email b. Foreign key to SubscriptionPlan c. Status constraint
CREATE TABLE Vendor(
    Vendor_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Business_name VARCHAR(100) NOT NULL,
    Owner_name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL,
    Business_address VARCHAR(255) NOT NULL,
    VAT_number INT NOT NULL,
    Join_date DATE NOT NULL,
    Account_status VARCHAR(20) NOT NULL CHECK (Account_status IN ('Active','Inactive')), -- check for active or inactive
    Subscriptionplan_id INT UNSIGNED  NOT NULL, 
    FOREIGN KEY (Subscriptionplan_id) REFERENCES Subscription_Plan(Subscriptionplan_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

-- create warehouse table
CREATE TABLE Warehouse(
    Warehouse_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Warehouse_name VARCHAR(100) NOT NULL,
    Location VARCHAR(255) NOT NULL,
    Capacity INT NOT NULL
);


-- create warehouse_vendor a junction table for ensuring M:N
CREATE TABLE Warehouse_Vendor(
    Warehouse_ID INT UNSIGNED NOT NULL,
    Vendor_ID INT UNSIGNED NOT NULL,
    PRIMARY KEY (Warehouse_ID,Vendor_ID), -- composit key
    FOREIGN KEY (Warehouse_ID) REFERENCES Warehouse(Warehouse_ID),
    FOREIGN KEY (Vendor_ID) REFERENCES Vendor(Vendor_ID)
);

-- create product table (Even if two vendors sell the "same" iPhone, they are treated as two distinct records because they have different stock levels, descriptions, and shipping rules.) so vendor to product is considered 1:N 
CREATE TABLE Product(
    Product_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Product_name VARCHAR(100) NOT NULL,
    Brand VARCHAR(100) NOT NULL,
    Base_price DECIMAL(8, 2) NOT NULL,
    Description VARCHAR(255) NOT NULL,
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('Active','Inactive')), -- check for active or inactive
    Vendor_ID INT UNSIGNED NOT NULL,
    FOREIGN KEY (Vendor_ID) REFERENCES Vendor(Vendor_ID)
);

-- create product variation table
-- 6. Create the ProductVariation table with: a. Unique SKU b. Foreign key reference to Product
CREATE TABLE Product_Variation(
    Variation_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Product_ID INT UNSIGNED NOT NULL,
    Size VARCHAR(50) NOT NULL,
    Color VARCHAR(50) NOT NULL,
    Additional_price DECIMAL(8, 2) NOT NULL,
    SKU VARCHAR(50) NOT NULL UNIQUE,
    FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID)
);

-- create warehouse_stock table for finding warehouse wise stock in every variation level
-- 8. Create the WarehouseStock table to manage stock per warehouse.
CREATE TABLE Warehouse_Stock(
    Warehouse_ID INT UNSIGNED  NOT NULL,
    Variation_ID INT UNSIGNED NOT NULL,
    Quantity INT NOT NULL,
    PRIMARY KEY(Warehouse_ID, Variation_ID),
    FOREIGN KEY (Warehouse_ID) REFERENCES Warehouse(Warehouse_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Variation_ID) REFERENCES Product_Variation(Variation_ID) ON UPDATE CASCADE
);


-- create category table
CREATE TABLE Category(
    Category_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Category_name VARCHAR(50) NOT NULL,
    Description VARCHAR(100) NOT NULL
);

-- crate product_category as junction table 
-- 7. Create a ProductCategory junction table to handle M:N relationship. 
CREATE TABLE Product_Category(
    Product_ID INT UNSIGNED NOT NULL,
    Category_ID INT UNSIGNED NOT NULL,
    PRIMARY KEY(Product_ID, Category_ID),
    FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID) ON UPDATE CASCADE
);

-- create customer table
CREATE TABLE Customer(
    Customer_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Full_name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL,
    Address VARCHAR(255) NOT NULL,
    Registration_date DATE NOT NULL,
    Status VARCHAR(20) NOT NULL CHECK (Status IN ('Active','Inactive')) -- check for active or inactive
    );

-- create order table named as POrder as only Order is not valid
CREATE TABLE POrder(
    Order_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Customer_ID INT UNSIGNED NOT NULL,
    Order_date DATE NOT NULL,
    Order_status VARCHAR(20) NOT NULL CHECK (Order_status in ('Pending', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled')),
    Total_amount DECIMAL(8, 2) NOT NULL,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON UPDATE CASCADE
);

-- create table order_item 
CREATE TABLE Order_Item(
    OrderItem_id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Order_ID INT UNSIGNED NOT NULL,
    Variation_ID INT UNSIGNED NOT NULL,
    Vendor_ID INT UNSIGNED NOT NULL,
    Quantity INT NOT NULL,
    Unit_price DECIMAL(8, 2) NOT NULL,
    Subtotal DECIMAL(8, 2) NOT NULL,
    FOREIGN KEY (Variation_ID) REFERENCES Product_Variation(Variation_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Order_ID) REFERENCES POrder(Order_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Vendor_ID) REFERENCES Vendor(Vendor_ID) ON UPDATE CASCADE
);

-- create Payment table
CREATE TABLE Payment(
    Payment_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Order_ID INT UNSIGNED NOT NULL,
    Payment_method VARCHAR(20) CHECK (Payment_method in ('Card', 'Bkash', 'Nagad', 'PayPal', 'COD')) ,
    Amount DECIMAL(8, 2) NOT NULL,
    Payment_date DATE NOT NULL,
    Payment_status VARCHAR(20) NOT NULL CHECK( Payment_status in ('Pending', 'Paid', 'Failed', 'Refunded')),
    FOREIGN KEY (Order_ID) REFERENCES POrder(Order_ID) ON UPDATE CASCADE
);

-- create return table named as OReturn as return is not valid
CREATE TABLE OReturn(
    Return_ID INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Order_ID INT UNSIGNED NOT NULL,
    Variation_ID INT UNSIGNED NOT NULL,
    Reason VARCHAR(255) NOT NULL,
    Return_status VARCHAR(20) NOT NULL CHECK( Return_status in ('Requested', 'Approved', 'Rejected', 'Refunded')),
    Request_date DATE NOT NULL,
    FOREIGN KEY (Order_ID) REFERENCES POrder(Order_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Variation_ID) REFERENCES Product_Variation(Variation_ID) ON UPDATE CASCADE
);

-- create product rating sigle customer can rate single rating for each product_variation for against each order for that composite key is used
CREATE TABLE Product_Rating(
    Customer_ID INT UNSIGNED NOT NULL,
    Variation_ID INT UNSIGNED NOT NULL,
    Order_ID INT UNSIGNED NOT NULL,
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment VARCHAR(255) NOT NULL,
    Rating_date DATE NOT NULL,
    PRIMARY KEY(Customer_ID, Variation_ID, Order_ID),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Order_ID) REFERENCES POrder(Order_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Variation_ID) REFERENCES Product_Variation(Variation_ID) ON UPDATE CASCADE
);

-- DML
USE Multi_Vendor_SaaS;

-- 9. Insert a new subscription plan named Standard, fee 3000, product limit 200, commission 8%.
INSERT INTO Subscription_Plan (Plan_name, Monthly_fee, Product_listing_limit, Commission_percentage)
VALUES 
('Standard', 3000, 200, 8); 
SELECT * FROM Subscription_Plan;

-- 10. Insert a vendor named TechZone Ltd. under the Standard plan.
INSERT INTO Vendor(Business_name, Owner_name, Email, Phone, Business_address, VAT_number, Join_date, Account_status, Subscriptionplan_id)
VALUES 
('TechZone Ltd.', 'TechZone Ltd.', 'techZone@Ltd.com', '01234567891', 'xyz', 123, '2025-12-21', 'Active', 1); 
SELECT * FROM Vendor;

-- 11. Insert a product "Smartphone" under TechZone Ltd.
INSERT INTO Product(Product_name, Brand, Base_price, Description, Status, Vendor_ID)
VALUES 
('Smartphone', 'apple', 100000, 'xyz', 'Active', 1); 
SELECT * FROM Product;

-- 12. Insert a variation for Smartphone: ● Size: 128GB ● Color: Black ● SKU: SP128B
INSERT INTO Product_Variation(Product_ID, Size, Color, Additional_price, SKU)
VALUES 
(1, '128GB', 'Black' , 20000, 'SP128B'); 
SELECT * FROM Product_Variation;

-- 13. Update stock of this variation in Dhaka warehouse to 25 units.
INSERT INTO Warehouse(Warehouse_name, Location, Capacity)
VALUES 
('ABC', 'xyz, Dhaka', 20000); 
SELECT * FROM Warehouse;
INSERT INTO Warehouse_Stock(Warehouse_ID, Variation_ID, Quantity)
VALUES 
(1, 1, 25); 
SELECT * FROM Warehouse_Stock;

-- 14. Delete a customer whose status is "Inactive".
INSERT INTO Customer(Full_name, Email, Phone, Address, Registration_date, Status)
VALUES
('Faisal', 'faisal@ostad.com', '01234567891', 'xyz', '2025-12-21', 'Inactive'),
('Rahim', 'rahim@ostad.com', '01234567892', 'abc', '2025-12-21', "Active");
SELECT * FROM Customer;
SET sql_safe_updates = 0;
DELETE FROM Customer WHERE Status='Inactive';

-- DQL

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

-- Advanced DQL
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




