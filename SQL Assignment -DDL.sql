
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










