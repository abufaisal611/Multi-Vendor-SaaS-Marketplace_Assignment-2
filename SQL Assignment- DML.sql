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

