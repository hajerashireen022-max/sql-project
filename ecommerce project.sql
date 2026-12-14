/* ============================================================================
   ECOMMERCE MANAGEMENT SYSTEM  -  COMPLETE SQL SERVER (SSMS) PROJECT
                     Database: ECommerceDB
   ============================================================================*/

   -- Look at the server you are connected to (runs on every installation):
SELECT  @@SERVERNAME            AS ServerName,
        @@VERSION               AS FullVersionText,
        SERVERPROPERTY('ProductVersion') AS ProductVersion,
        SERVERPROPERTY('Edition')        AS Edition;
USE master;


IF DB_ID(N'ECommerceDB') IS NOT NULL
BEGIN
    ALTER DATABASE ECommerceDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ECommerceDB;
END


CREATE DATABASE ECommerceDB;

-- EXPECTED OUTPUT: "Commands completed successfully."

USE ECommerceDB;


-- Quick check that the database exists and which recovery model it uses:
SELECT name, create_date, recovery_model_desc, compatibility_level
FROM   sys.databases
WHERE  name = N'ECommerceDB';
-- EXPECTED OUTPUT: 1 row; recovery_model_desc is usually FULL (inherited from model DB).

CREATE SCHEMA rpt;

CREATE SCHEMA sec;

CREATE SCHEMA stg;


SELECT name AS SchemaName FROM sys.schemas WHERE name IN (N'dbo', N'rpt', N'sec', N'stg');
-- EXPECTED OUTPUT: 4 rows (dbo, rpt, sec, stg).

-- 1) dbo.Categories  (self-referencing: ParentCategoryID -> CategoryID)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Categories
(
    CategoryID        INT IDENTITY(1,1)  NOT NULL,   -- auto number: 1,2,3...
    CategoryName      NVARCHAR(100)      NOT NULL,
    ParentCategoryID  INT                NULL,       -- NULL means top-level category
    Description       NVARCHAR(300)      NULL,
    IsActive          BIT                NOT NULL CONSTRAINT DF_Categories_IsActive DEFAULT (1),
    CONSTRAINT PK_Categories          PRIMARY KEY (CategoryID),
    CONSTRAINT UQ_Categories_Name     UNIQUE (CategoryName),
    CONSTRAINT FK_Categories_Parent   FOREIGN KEY (ParentCategoryID)
                                      REFERENCES dbo.Categories (CategoryID)
);

INSERT INTO dbo.Categories (CategoryName, ParentCategoryID, Description) VALUES
 (N'Electronics',      NULL, N'Gadgets and electronic devices'),      -- ID 1
 (N'Fashion',          NULL, N'Clothing and accessories'),            -- ID 2
 (N'Home & Kitchen',   NULL, N'Appliances and home needs'),           -- ID 3
 (N'Books',            NULL, N'Printed books and handbooks'),         -- ID 4
 (N'Sports',           NULL, N'Sports and fitness'),                  -- ID 5
 (N'Mobiles',          1,    N'Smartphones'),                         -- ID 6
 (N'Laptops',          1,    N'Laptops and notebooks'),               -- ID 7
 (N'Audio',            1,    N'Headphones, earbuds, speakers'),       -- ID 8
 (N'Men''s Wear',      2,    N'Men clothing'),                        -- ID 9
 (N'Women''s Wear',    2,    N'Women clothing'),                      -- ID 10
 (N'Kitchen Appliances',3,   N'Mixers, fryers, cookware'),            -- ID 11
 (N'Fitness',          5,    N'Gym and yoga equipment');              -- ID 12

select * from dbo.Categories ;

-- 2) dbo.Suppliers
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Suppliers
(
    SupplierID    INT IDENTITY(1,1)  NOT NULL,
    SupplierName  NVARCHAR(150)      NOT NULL,
    ContactName   NVARCHAR(100)      NULL,
    Email         NVARCHAR(150)      NULL,
    Phone         VARCHAR(20)        NULL,
    City          NVARCHAR(80)       NULL,
    Country       NVARCHAR(80)       NOT NULL CONSTRAINT DF_Suppliers_Country DEFAULT (N'India'),
    IsActive      BIT                NOT NULL CONSTRAINT DF_Suppliers_IsActive DEFAULT (1),
    CONSTRAINT PK_Suppliers       PRIMARY KEY (SupplierID),
    CONSTRAINT UQ_Suppliers_Name  UNIQUE (SupplierName)
);
-- ---------- Suppliers ----------
INSERT INTO dbo.Suppliers (SupplierName, ContactName, Email, Phone, City) VALUES
 (N'TechNova Distributors', N'Rajesh Menon',  N'sales@technova.example',   '9000000001', N'Hyderabad'),   -- 1
 (N'StyleHub Garments',     N'Farah Khan',    N'orders@stylehub.example',  '9000000002', N'Mumbai'),      -- 2
 (N'HomeEase Traders',      N'Suresh Babu',   N'info@homeease.example',    '9000000003', N'Chennai'),     -- 3
 (N'BookWorld Publishers',  N'Alok Sinha',    N'supply@bookworld.example', '9000000004', N'Delhi'),       -- 4
 (N'FitGear India',         N'Divya Shetty',  N'b2b@fitgear.example',      '9000000005', N'Bengaluru'),   -- 5
 (N'SoundWave Imports',     N'Nikhil Joshi',  N'import@soundwave.example', '9000000006', N'Pune');        -- 6

select * from dbo.Suppliers ;


-- ---------------------------------------------------------------------
-- 3) dbo.Employees  (self-referencing: ManagerID -> EmployeeID)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Employees
(
    EmployeeID  INT IDENTITY(1,1)  NOT NULL,
    FirstName   NVARCHAR(60)       NOT NULL,
    LastName    NVARCHAR(60)       NOT NULL,
    Email       NVARCHAR(150)      NOT NULL,
    JobTitle    NVARCHAR(80)       NOT NULL,
    Department  NVARCHAR(60)       NOT NULL,
    HireDate    DATE               NOT NULL,
    Salary      DECIMAL(12,2)      NOT NULL,
    ManagerID   INT                NULL,
    IsActive    BIT                NOT NULL CONSTRAINT DF_Employees_IsActive DEFAULT (1),
    CONSTRAINT PK_Employees         PRIMARY KEY (EmployeeID),
    CONSTRAINT UQ_Employees_Email   UNIQUE (Email),
    CONSTRAINT CK_Employees_Salary  CHECK (Salary > 0),
    CONSTRAINT FK_Employees_Manager FOREIGN KEY (ManagerID) REFERENCES dbo.Employees (EmployeeID)
);
-- ---------- Employees (manager must be inserted before the employee who reports to them) ----------
INSERT INTO dbo.Employees (FirstName, LastName, Email, JobTitle, Department, HireDate, Salary, ManagerID) VALUES
 (N'Ramesh', N'Kumar',  N'ramesh.kumar@shop.example',  N'General Manager',   N'Management', '2018-01-15', 200000, NULL),  -- 1
 (N'Sunita', N'Rao',    N'sunita.rao@shop.example',    N'Sales Manager',     N'Sales',      '2019-03-01', 120000, 1),     -- 2
 (N'Arjun',  N'Mehta',  N'arjun.mehta@shop.example',   N'Sales Executive',   N'Sales',      '2021-06-10',  60000, 2),     -- 3
 (N'Priya',  N'Nair',   N'priya.nair@shop.example',    N'Sales Executive',   N'Sales',      '2021-09-20',  60000, 2),     -- 4 (same salary as 3 on purpose)
 (N'Vikram', N'Singh',  N'vikram.singh@shop.example',  N'Sales Executive',   N'Sales',      '2022-02-14',  58000, 2),     -- 5
 (N'Anita',  N'Desai',  N'anita.desai@shop.example',   N'Warehouse Manager', N'Warehouse',  '2020-05-05',  90000, 1),     -- 6
 (N'Kiran',  N'Reddy',  N'kiran.reddy@shop.example',   N'Warehouse Associate',N'Warehouse', '2023-01-09',  35000, 6),     -- 7
 (N'Meera',  N'Iyer',   N'meera.iyer@shop.example',    N'Support Executive', N'Support',    '2023-07-17',  40000, 1);     -- 8

select * from dbo.Employees;


-- ---------------------------------------------------------------------
-- 4) dbo.Customers
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Customers
(
    CustomerID      INT IDENTITY(1000,1) NOT NULL,   -- starts at 1000 to show IDENTITY seed
    FirstName       NVARCHAR(60)         NOT NULL,
    LastName        NVARCHAR(60)         NOT NULL,
    Email           NVARCHAR(150)        NOT NULL,
    Phone           VARCHAR(20)          NULL,
    City            NVARCHAR(80)         NULL,
    State           NVARCHAR(80)         NULL,
    Country         NVARCHAR(80)         NOT NULL CONSTRAINT DF_Customers_Country DEFAULT (N'India'),
    DateOfBirth     DATE                 NULL,
    CreditLimit     DECIMAL(12,2)        NOT NULL CONSTRAINT DF_Customers_Credit DEFAULT (50000),
    RegisteredDate  DATETIME2(0)         NOT NULL CONSTRAINT DF_Customers_RegDate DEFAULT (SYSDATETIME()),
    IsActive        BIT                  NOT NULL CONSTRAINT DF_Customers_IsActive DEFAULT (1),
    CONSTRAINT PK_Customers        PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email  UNIQUE (Email),
    CONSTRAINT CK_Customers_Credit CHECK (CreditLimit >= 0)
);
INSERT INTO dbo.Customers (FirstName, LastName, Email, Phone, City, State, DateOfBirth, RegisteredDate) VALUES
 (N'Aarav',  N'Sharma',  N'aarav.sharma@mail.example',  '9111111101', N'Hyderabad',  N'Telangana',      '1992-04-12', '2025-11-20'),  -- 1000
 (N'Diya',   N'Patel',   N'diya.patel@mail.example',    '9111111102', N'Ahmedabad',  N'Gujarat',        '1995-08-23', '2025-12-05'),  -- 1001
 (N'Rohan',  N'Gupta',   N'rohan.gupta@mail.example',   '9111111103', N'Delhi',      N'Delhi',          '1989-01-30', '2026-01-10'),  -- 1002
 (N'Sneha',  N'Reddy',   N'sneha.reddy@mail.example',   '9111111104', N'Hyderabad',  N'Telangana',      '1998-11-02', '2026-01-18'),  -- 1003
 (N'Karthik',N'Iyer',    N'karthik.iyer@mail.example',  '9111111105', N'Chennai',    N'Tamil Nadu',     '1990-06-15', '2026-02-01'),  -- 1004
 (N'Ishita', N'Banerjee',N'ishita.b@mail.example',      NULL,         N'Kolkata',    N'West Bengal',    '1993-09-09', '2026-02-20'),  -- 1005
 (N'Vivaan', N'Joshi',   N'vivaan.joshi@mail.example',  '9111111107', N'Pune',       N'Maharashtra',    '1996-03-27', '2026-03-12'),  -- 1006
 (N'Ananya', N'Nair',    N'ananya.nair@mail.example',   '9111111108', N'Kochi',      N'Kerala',         '1994-12-19', '2026-04-02'),  -- 1007
 (N'Aditya', N'Verma',   N'aditya.verma@mail.example',  NULL,         N'Lucknow',    N'Uttar Pradesh',  '1991-07-07', '2026-04-15'),  -- 1008
 (N'Kavya',  N'Menon',   N'kavya.menon@mail.example',   '9111111110', N'Bengaluru',  N'Karnataka',      '1997-05-21', '2026-05-03'),  -- 1009
 (N'Arjun',  N'Kapoor',  N'arjun.kapoor@mail.example',  '9111111111', N'Mumbai',     N'Maharashtra',    '1988-10-10', '2026-05-30'),  -- 1010
 (N'Pooja',  N'Singh',   N'pooja.singh@mail.example',   '9111111112', N'Jaipur',     N'Rajasthan',      '1992-02-14', '2026-06-11'),  -- 1011
 (N'Manish', N'Yadav',   N'manish.yadav@mail.example',  '9111111113', N'Patna',      N'Bihar',          '1990-08-01', '2026-07-01'),  -- 1012
 (N'Neha',   N'Agarwal', N'neha.agarwal@mail.example',  '9111111114', N'Delhi',      N'Delhi',          '1995-04-04', '2026-07-20'),  -- 1013
 (N'Sai',    N'Teja',    N'sai.teja@mail.example',      '9111111115', N'Vijayawada', N'Andhra Pradesh', '1999-01-25', '2026-08-15'),  -- 1014
 (N'Riya',   N'Das',     N'riya.das@mail.example',      NULL,         N'Kolkata',    N'West Bengal',    '1996-06-30', '2026-09-02'),  -- 1015
 (N'Harsh',  N'Vardhan', N'harsh.vardhan@mail.example', '9111111117', N'Hyderabad',  N'Telangana',      '1987-12-12', '2026-09-25'),  -- 1016
 (N'Lakshmi',N'Prasad',  N'lakshmi.prasad@mail.example','9111111118', N'Chennai',    N'Tamil Nadu',     '1993-03-03', '2026-10-10'),  -- 1017
 (N'Tanmay', N'Kulkarni',N'tanmay.k@mail.example',      '9111111119', N'Pune',       N'Maharashtra',    '2000-09-18', '2026-11-05'),  -- 1018
 (N'Meghana',N'Rao',     N'meghana.rao@mail.example',   '9111111120', N'Bengaluru',  N'Karnataka',      '1994-05-05', '2026-11-28');  -- 1019 (no orders: used for LEFT JOIN demos)
GO
select * from dbo.Customers;


-- ---------------------------------------------------------------------
-- 5) dbo.Products
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Products
(
    ProductID    INT IDENTITY(1,1) NOT NULL,
    ProductName  NVARCHAR(150)     NOT NULL,
    SKU          VARCHAR(30)       NOT NULL,           -- Stock Keeping Unit (unique product code)
    CategoryID   INT               NOT NULL,
    SupplierID   INT               NOT NULL,
    UnitPrice    DECIMAL(12,2)     NOT NULL,           -- selling price
    CostPrice    DECIMAL(12,2)     NOT NULL,           -- what we paid the supplier
    IsActive     BIT               NOT NULL CONSTRAINT DF_Products_IsActive DEFAULT (1),
    CreatedDate  DATETIME2(0)      NOT NULL CONSTRAINT DF_Products_Created DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Products          PRIMARY KEY (ProductID),
    CONSTRAINT UQ_Products_SKU      UNIQUE (SKU),
    CONSTRAINT CK_Products_Price    CHECK (UnitPrice >= 0 AND CostPrice >= 0),
    CONSTRAINT FK_Products_Category FOREIGN KEY (CategoryID) REFERENCES dbo.Categories (CategoryID),
    CONSTRAINT FK_Products_Supplier FOREIGN KEY (SupplierID) REFERENCES dbo.Suppliers  (SupplierID)
);
INSERT INTO dbo.Products (ProductName, SKU, CategoryID, SupplierID, UnitPrice, CostPrice, IsActive) VALUES
 (N'Galaxy Nova 5G Smartphone',     'MOB-001', 6, 1, 24999, 19500, 1),   -- 1
 (N'Pixel Edge Smartphone',         'MOB-002', 6, 1, 38999, 31000, 1),   -- 2
 (N'UltraBook Pro 14 Laptop',       'LAP-001', 7, 1, 74999, 62000, 1),   -- 3
 (N'WorkBook Air 13 Laptop',        'LAP-002', 7, 1, 52999, 43000, 1),   -- 4
 (N'BassBoost Wireless Earbuds',    'AUD-001', 8, 6,  2999,  1500, 1),   -- 5
 (N'StudioPro Headphones',          'AUD-002', 8, 6,  7999,  4800, 1),   -- 6
 (N'SmartSpeaker Mini',             'AUD-003', 8, 6,  3499,  2000, 1),   -- 7
 (N'Men''s Cotton T-Shirt',         'MEN-001', 9, 2,   599,   250, 1),   -- 8
 (N'Men''s Slim Fit Jeans',         'MEN-002', 9, 2,  1499,   800, 1),   -- 9
 (N'Women''s Kurti Set',            'WOM-001',10, 2,  1299,   650, 1),   -- 10
 (N'Women''s Summer Dress',         'WOM-002',10, 2,  1899,   950, 1),   -- 11
 (N'Mixer Grinder 750W',            'KIT-001',11, 3,  3499,  2200, 1),   -- 12
 (N'Air Fryer 4L',                  'KIT-002',11, 3,  6999,  4500, 1),   -- 13
 (N'Non-Stick Cookware Set',        'KIT-003',11, 3,  2499,  1400, 1),   -- 14
 (N'SQL Server Mastery (Book)',     'BOK-001', 4, 4,   899,   450, 1),   -- 15
 (N'Data Structures Handbook',      'BOK-002', 4, 4,   749,   380, 1),   -- 16
 (N'Python for Analytics',          'BOK-003', 4, 4,   999,   500, 1),   -- 17
 (N'Yoga Mat Premium',              'FIT-001',12, 5,  1299,   600, 1),   -- 18
 (N'Adjustable Dumbbell Set',       'FIT-002',12, 5,  5999,  3800, 1),   -- 19
 (N'Running Shoes Pro',             'SPT-001', 5, 5,  3999,  2200, 1),   -- 20
 (N'Cricket Bat Kashmir Willow',    'SPT-002', 5, 5,  4499,  2700, 1),   -- 21
 (N'Smart Watch Active',            'ELE-001', 1, 1,  8999,  5500, 1),   -- 22
 (N'Power Bank 20000mAh',           'ELE-002', 1, 1,  1999,  1100, 1),   -- 23
 (N'Home Cleaning Robot',           'HOM-001', 3, 3, 19999, 14000, 0);   -- 24 (discontinued)

select * from dbo.Products;


-- ---------------------------------------------------------------------
-- 6) dbo.Inventory  (one row per product; stock level)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Inventory
(
    InventoryID     INT IDENTITY(1,1) NOT NULL,
    ProductID       INT               NOT NULL,
    QuantityOnHand  INT               NOT NULL CONSTRAINT DF_Inventory_Qty DEFAULT (0),
    ReorderLevel    INT               NOT NULL CONSTRAINT DF_Inventory_Reorder DEFAULT (10),
    LastUpdated     DATETIME2(0)      NOT NULL CONSTRAINT DF_Inventory_Updated DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Inventory         PRIMARY KEY (InventoryID),
    CONSTRAINT UQ_Inventory_Product UNIQUE (ProductID),                -- makes it 1-to-1
    CONSTRAINT CK_Inventory_Qty     CHECK (QuantityOnHand >= 0),       -- stock can never go negative
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (ProductID) REFERENCES dbo.Products (ProductID)
);
-- ---------- Inventory (ProductID, QuantityOnHand, ReorderLevel) ----------
-- Products 3, 13, 22 and 24 are intentionally LOW / OUT of stock for low-stock reports.
INSERT INTO dbo.Inventory (ProductID, QuantityOnHand, ReorderLevel) VALUES
 (1,50,10),(2,30,10),(3,4,5),(4,15,5),(5,200,30),(6,40,10),(7,60,15),(8,300,50),
 (9,150,40),(10,120,30),(11,90,25),(12,35,10),(13,6,8),(14,45,10),(15,80,20),(16,70,20),
 (17,55,15),(18,100,20),(19,10,10),(20,65,15),(21,25,8),(22,3,5),(23,140,30),(24,0,5);

select * from dbo.Inventory;


-- ---------------------------------------------------------------------
-- 7) dbo.Coupons
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Coupons
(
    CouponID         INT IDENTITY(1,1) NOT NULL,
    CouponCode       VARCHAR(20)       NOT NULL,
    DiscountPercent  DECIMAL(5,2)      NOT NULL,
    ValidFrom        DATE              NOT NULL,
    ValidTo          DATE              NOT NULL,
    IsActive         BIT               NOT NULL CONSTRAINT DF_Coupons_IsActive DEFAULT (1),
    CONSTRAINT PK_Coupons         PRIMARY KEY (CouponID),
    CONSTRAINT UQ_Coupons_Code    UNIQUE (CouponCode),
    CONSTRAINT CK_Coupons_Percent CHECK (DiscountPercent BETWEEN 0 AND 100),
    CONSTRAINT CK_Coupons_Dates   CHECK (ValidTo >= ValidFrom)
);
-- ---------- Coupons ----------
INSERT INTO dbo.Coupons (CouponCode, DiscountPercent, ValidFrom, ValidTo, IsActive) VALUES
 ('WELCOME10', 10, '2026-01-01', '2026-12-31', 1),   -- 1
 ('FEST20',    20, '2026-10-01', '2026-11-30', 1),   -- 2
 ('SAVE5',      5, '2026-01-01', '2026-12-31', 1),   -- 3
 ('EXPIRED15', 15, '2025-01-01', '2025-12-31', 0);   -- 4

select * from dbo.Coupons;


-- ---------------------------------------------------------------------
-- 8) dbo.Orders  (header of an order)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Orders
(
    OrderID         INT IDENTITY(5000,1) NOT NULL,
    CustomerID      INT                  NOT NULL,
    EmployeeID      INT                  NULL,          -- sales employee (NULL for online orders)
    CouponID        INT                  NULL,
    OrderDate       DATETIME2(0)         NOT NULL CONSTRAINT DF_Orders_Date DEFAULT (SYSDATETIME()),
    OrderStatus     VARCHAR(20)          NOT NULL CONSTRAINT DF_Orders_Status DEFAULT ('Pending'),
    SubTotal        DECIMAL(12,2)        NOT NULL CONSTRAINT DF_Orders_SubTotal DEFAULT (0),
    DiscountAmount  DECIMAL(12,2)        NOT NULL CONSTRAINT DF_Orders_Discount DEFAULT (0),
    TotalAmount     DECIMAL(12,2)        NOT NULL CONSTRAINT DF_Orders_Total DEFAULT (0),
    ShippingCity    NVARCHAR(80)         NULL,
    CONSTRAINT PK_Orders          PRIMARY KEY (OrderID),
    CONSTRAINT CK_Orders_Status   CHECK (OrderStatus IN ('Pending','Paid','Shipped','Delivered','Cancelled','Returned')),
    CONSTRAINT CK_Orders_Amounts  CHECK (SubTotal >= 0 AND DiscountAmount >= 0 AND TotalAmount >= 0),
    CONSTRAINT FK_Orders_Customer FOREIGN KEY (CustomerID) REFERENCES dbo.Customers (CustomerID),
    CONSTRAINT FK_Orders_Employee FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees (EmployeeID),
    CONSTRAINT FK_Orders_Coupon   FOREIGN KEY (CouponID)   REFERENCES dbo.Coupons   (CouponID)
);
select * from dbo.Coupons;
-- ---------- Orders (headers). OrderID is IDENTITY starting at 5000, so these become 5000..5027.
--            Totals are zero for now; we calculate them from OrderDetails below.
INSERT INTO dbo.Orders (CustomerID, EmployeeID, CouponID, OrderDate, OrderStatus, ShippingCity) VALUES
 (1000, 3,    NULL, '2026-01-12T10:15:00', 'Delivered', N'Hyderabad'),   -- 5000
 (1001, NULL, 1,    '2026-01-25T14:40:00', 'Delivered', N'Ahmedabad'),   -- 5001
 (1002, 4,    NULL, '2026-02-03T11:05:00', 'Delivered', N'Delhi'),       -- 5002
 (1003, NULL, NULL, '2026-02-14T19:20:00', 'Delivered', N'Hyderabad'),   -- 5003
 (1004, 5,    3,    '2026-03-08T09:30:00', 'Delivered', N'Chennai'),     -- 5004
 (1000, NULL, NULL, '2026-03-19T16:45:00', 'Delivered', N'Hyderabad'),   -- 5005
 (1005, 3,    NULL, '2026-04-02T12:10:00', 'Delivered', N'Kolkata'),     -- 5006
 (1006, NULL, 1,    '2026-04-21T18:00:00', 'Delivered', N'Pune'),        -- 5007
 (1007, 4,    NULL, '2026-05-05T10:50:00', 'Delivered', N'Kochi'),       -- 5008
 (1008, NULL, NULL, '2026-05-17T13:25:00', 'Returned',  N'Lucknow'),     -- 5009
 (1009, 5,    NULL, '2026-06-09T15:15:00', 'Delivered', N'Bengaluru'),   -- 5010
 (1010, NULL, 3,    '2026-06-22T17:35:00', 'Delivered', N'Mumbai'),      -- 5011
 (1002, 3,    NULL, '2026-07-04T09:05:00', 'Delivered', N'Delhi'),       -- 5012
 (1011, NULL, NULL, '2026-07-18T20:10:00', 'Delivered', N'Jaipur'),      -- 5013
 (1012, 4,    NULL, '2026-08-06T11:55:00', 'Cancelled', N'Patna'),       -- 5014
 (1013, NULL, 1,    '2026-08-23T14:20:00', 'Delivered', N'Delhi'),       -- 5015
 (1003, 5,    NULL, '2026-09-10T10:40:00', 'Delivered', N'Hyderabad'),   -- 5016
 (1014, NULL, NULL, '2026-09-28T16:00:00', 'Delivered', N'Vijayawada'),  -- 5017
 (1015, 3,    NULL, '2026-10-05T12:30:00', 'Delivered', N'Kolkata'),     -- 5018
 (1000, NULL, 2,    '2026-10-12T18:45:00', 'Delivered', N'Hyderabad'),   -- 5019
 (1016, 4,    2,    '2026-10-30T13:10:00', 'Delivered', N'Hyderabad'),   -- 5020
 (1004, NULL, 2,    '2026-11-08T09:55:00', 'Shipped',   N'Chennai'),     -- 5021
 (1017, 5,    NULL, '2026-11-15T15:25:00', 'Shipped',   N'Chennai'),     -- 5022
 (1010, NULL, NULL, '2026-11-24T19:05:00', 'Paid',      N'Mumbai'),      -- 5023
 (1009, 3,    NULL, '2026-11-29T11:15:00', 'Paid',      N'Bengaluru'),   -- 5024
 (1018, NULL, 1,    '2026-12-01T10:00:00', 'Pending',   N'Pune'),        -- 5025
 (1001, 4,    NULL, '2026-12-03T17:20:00', 'Pending',   N'Ahmedabad'),   -- 5026
 (1005, NULL, NULL, '2026-12-05T08:45:00', 'Cancelled', N'Kolkata');     -- 5027

select * from dbo.Orders;


-- ---------------------------------------------------------------------
-- 9) dbo.OrderDetails  (lines of an order)  -> COMPOSITE PRIMARY KEY
-- ---------------------------------------------------------------------
-- The same product cannot appear twice in the same order, so
-- (OrderID, ProductID) together are unique = COMPOSITE KEY.
CREATE TABLE dbo.OrderDetails
(
    OrderID      INT            NOT NULL,
    ProductID    INT            NOT NULL,
    Quantity     INT            NOT NULL,
    UnitPrice    DECIMAL(12,2)  NOT NULL,       -- price at the time of sale (prices change later!)
    LineTotal    AS (Quantity * UnitPrice) PERSISTED,   -- computed column
    CONSTRAINT PK_OrderDetails         PRIMARY KEY (OrderID, ProductID),
    CONSTRAINT CK_OrderDetails_Qty     CHECK (Quantity > 0),
    CONSTRAINT CK_OrderDetails_Price   CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderDetails_Order   FOREIGN KEY (OrderID)   REFERENCES dbo.Orders   (OrderID),
    CONSTRAINT FK_OrderDetails_Product FOREIGN KEY (ProductID) REFERENCES dbo.Products (ProductID)
);
-- ---------- OrderDetails (OrderID, ProductID, Quantity, UnitPrice). LineTotal is a computed column.
INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity, UnitPrice) VALUES
 (5000,1,1,24999),(5000,5,2,2999),(5000,23,1,1999),
 (5001,8,3,599),(5001,9,1,1499),
 (5002,3,1,74999),(5002,6,1,7999),
 (5003,10,2,1299),(5003,11,1,1899),
 (5004,12,1,3499),(5004,14,1,2499),
 (5005,15,2,899),(5005,17,1,999),
 (5006,2,1,38999),(5006,5,1,2999),
 (5007,20,1,3999),(5007,18,1,1299),
 (5008,22,1,8999),(5008,23,2,1999),
 (5009,13,1,6999),
 (5010,4,1,52999),(5010,7,1,3499),
 (5011,19,1,5999),(5011,18,2,1299),
 (5012,21,1,4499),(5012,20,1,3999),
 (5013,8,5,599),(5013,9,2,1499),
 (5014,1,1,24999),
 (5015,6,1,7999),(5015,5,2,2999),
 (5016,13,1,6999),(5016,12,1,3499),
 (5017,16,2,749),(5017,15,1,899),
 (5018,22,1,8999),(5018,7,1,3499),
 (5019,3,1,74999),
 (5020,2,1,38999),(5020,23,1,1999),
 (5021,11,2,1899),(5021,10,1,1299),
 (5022,1,1,24999),(5022,22,1,8999),
 (5023,5,3,2999),
 (5024,14,2,2499),(5024,12,1,3499),
 (5025,17,1,999),(5025,15,1,899),
 (5026,20,2,3999),
 (5027,7,1,3499);

select * from dbo.OrderDetails;


-- ---------------------------------------------------------------------
-- 10) dbo.Payments
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Payments
(
    PaymentID       INT IDENTITY(1,1) NOT NULL,
    OrderID         INT               NOT NULL,
    PaymentDate     DATETIME2(0)      NOT NULL CONSTRAINT DF_Payments_Date DEFAULT (SYSDATETIME()),
    Amount          DECIMAL(12,2)     NOT NULL,
    PaymentMethod   VARCHAR(20)       NOT NULL,
    PaymentStatus   VARCHAR(20)       NOT NULL CONSTRAINT DF_Payments_Status DEFAULT ('Success'),
    TransactionRef  VARCHAR(40)       NULL,
    CONSTRAINT PK_Payments        PRIMARY KEY (PaymentID),
    CONSTRAINT CK_Payments_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN ('Card','UPI','NetBanking','COD','Wallet')),
    CONSTRAINT CK_Payments_Status CHECK (PaymentStatus IN ('Success','Failed','Refunded','Pending')),
    CONSTRAINT FK_Payments_Order  FOREIGN KEY (OrderID) REFERENCES dbo.Orders (OrderID)
);
-- ---------- Payments (successful payment for every Paid/Shipped/Delivered/Returned order) ----------
-- CHOOSE(n, a, b, c...) returns the n-th item; OrderID % 5 + 1 rotates the payment method.
INSERT INTO dbo.Payments (OrderID, PaymentDate, Amount, PaymentMethod, PaymentStatus, TransactionRef)
SELECT OrderID,
       DATEADD(HOUR, 1, OrderDate),
       TotalAmount,
       CHOOSE(OrderID % 5 + 1, 'Card', 'UPI', 'NetBanking', 'COD', 'Wallet'),
       'Success',
       'TXN' + CAST(OrderID AS VARCHAR(10))
FROM   dbo.Orders
WHERE  OrderStatus IN ('Paid','Shipped','Delivered','Returned');

select * from dbo.Payments;
select * from dbo.Orders;

-- Cancelled order 5014 had a payment which was refunded:
INSERT INTO dbo.Payments (OrderID, PaymentDate, Amount, PaymentMethod, PaymentStatus, TransactionRef)
SELECT OrderID, DATEADD(HOUR, 1, OrderDate), TotalAmount, 'UPI', 'Refunded', 'TXN' + CAST(OrderID AS VARCHAR(10))
FROM   dbo.Orders WHERE OrderID = 5014;

select * from dbo.Payments;
-- The fully returned order 5009 was refunded as well:
UPDATE dbo.Payments SET PaymentStatus = 'Refunded' WHERE OrderID = 5009;


-- ---------------------------------------------------------------------
-- 11) dbo.Shipments
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Shipments
(
    ShipmentID      INT IDENTITY(1,1) NOT NULL,
    OrderID         INT               NOT NULL,
    TrackingNumber  VARCHAR(30)       NOT NULL,
    Carrier         VARCHAR(40)       NOT NULL,
    ShippedDate     DATETIME2(0)      NULL,
    DeliveredDate   DATETIME2(0)      NULL,
    ShipmentStatus  VARCHAR(20)       NOT NULL CONSTRAINT DF_Shipments_Status DEFAULT ('Preparing'),
    CONSTRAINT PK_Shipments        PRIMARY KEY (ShipmentID),
    CONSTRAINT UQ_Shipments_Track  UNIQUE (TrackingNumber),
    CONSTRAINT CK_Shipments_Status CHECK (ShipmentStatus IN ('Preparing','InTransit','OutForDelivery','Delivered','Lost')),
    CONSTRAINT CK_Shipments_Dates  CHECK (DeliveredDate IS NULL OR ShippedDate IS NULL OR DeliveredDate >= ShippedDate),
    CONSTRAINT FK_Shipments_Order  FOREIGN KEY (OrderID) REFERENCES dbo.Orders (OrderID)
);
INSERT INTO dbo.Shipments (OrderID, TrackingNumber, Carrier, ShippedDate, DeliveredDate, ShipmentStatus)
SELECT OrderID,
       'TRK' + CAST(OrderID AS VARCHAR(10)) + 'IN',
       CHOOSE(OrderID % 3 + 1, 'BlueDart', 'Delhivery', 'EcomExpress'),
       CASE WHEN OrderStatus = 'Paid' THEN NULL ELSE DATEADD(DAY, 1, OrderDate) END,
       CASE WHEN OrderStatus IN ('Delivered','Returned') THEN DATEADD(DAY, 4, OrderDate) END,   -- no ELSE = NULL
       CASE OrderStatus WHEN 'Paid' THEN 'Preparing'
                        WHEN 'Shipped' THEN 'InTransit'
                        ELSE 'Delivered' END
FROM   dbo.Orders
WHERE  OrderStatus IN ('Paid','Shipped','Delivered','Returned');

select * from dbo.Shipments;


-- ---------------------------------------------------------------------
-- 12) dbo.Returns  -> COMPOSITE FOREIGN KEY to OrderDetails (OrderID, ProductID)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Returns
(
    ReturnID       INT IDENTITY(1,1) NOT NULL,
    OrderID        INT               NOT NULL,
    ProductID      INT               NOT NULL,
    Quantity       INT               NOT NULL,
    ReturnDate     DATETIME2(0)      NOT NULL CONSTRAINT DF_Returns_Date DEFAULT (SYSDATETIME()),
    Reason         NVARCHAR(200)     NULL,
    RefundAmount   DECIMAL(12,2)     NOT NULL CONSTRAINT DF_Returns_Refund DEFAULT (0),
    ReturnStatus   VARCHAR(20)       NOT NULL CONSTRAINT DF_Returns_Status DEFAULT ('Requested'),
    CONSTRAINT PK_Returns        PRIMARY KEY (ReturnID),
    CONSTRAINT CK_Returns_Qty    CHECK (Quantity > 0),
    CONSTRAINT CK_Returns_Status CHECK (ReturnStatus IN ('Requested','Approved','Refunded','Rejected')),
    CONSTRAINT FK_Returns_OrderLine FOREIGN KEY (OrderID, ProductID)
                                    REFERENCES dbo.OrderDetails (OrderID, ProductID)
);
-- ---------- Returns ----------
INSERT INTO dbo.Returns (OrderID, ProductID, Quantity, ReturnDate, Reason, RefundAmount, ReturnStatus) VALUES
 (5009, 13, 1, '2026-05-25T10:00:00', N'Product defective',    6999, 'Refunded'),
 (5013,  9, 1, '2026-07-25T12:30:00', N'Size mismatch',        1499, 'Approved'),
 (5016, 12, 1, '2026-09-18T09:15:00', N'Changed my mind',         0, 'Requested'),
 (5002,  6, 1, '2026-02-12T16:40:00', N'Sound quality issue',     0, 'Rejected');

select * from dbo.Returns;


-- ---------------------------------------------------------------------
-- 13) dbo.Reviews
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Reviews
(
    ReviewID    INT IDENTITY(1,1) NOT NULL,
    ProductID   INT               NOT NULL,
    CustomerID  INT               NOT NULL,
    Rating      TINYINT           NOT NULL,
    ReviewText  NVARCHAR(500)     NULL,
    ReviewDate  DATETIME2(0)      NOT NULL CONSTRAINT DF_Reviews_Date DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Reviews          PRIMARY KEY (ReviewID),
    CONSTRAINT CK_Reviews_Rating   CHECK (Rating BETWEEN 1 AND 5),
    CONSTRAINT UQ_Reviews_OnePerCustomer UNIQUE (ProductID, CustomerID),   -- composite UNIQUE
    CONSTRAINT FK_Reviews_Product  FOREIGN KEY (ProductID)  REFERENCES dbo.Products  (ProductID),
    CONSTRAINT FK_Reviews_Customer FOREIGN KEY (CustomerID) REFERENCES dbo.Customers (CustomerID)
);
-- ---------- Reviews ----------
INSERT INTO dbo.Reviews (ProductID, CustomerID, Rating, ReviewText, ReviewDate) VALUES
 (1, 1000, 5, N'Great phone, fast delivery',          '2026-01-20'),
 (5, 1000, 4, N'Good sound for the price',            '2026-01-21'),
 (3, 1002, 5, N'Excellent laptop for developers',     '2026-02-12'),
 (6, 1002, 4, N'Comfortable headphones',              '2026-02-12'),
 (12,1004, 3, N'Works fine but a bit noisy',          '2026-03-15'),
 (13,1008, 1, N'Stopped working within a week',       '2026-05-24'),
 (4, 1009, 5, N'Lightweight and fast',                '2026-06-18'),
 (22,1007, 4, N'Nice battery life',                   '2026-05-12'),
 (19,1010, 5, N'Solid build quality',                 '2026-07-01'),
 (15,1000, 5, N'Best SQL book for beginners',         '2026-03-30'),
 (17,1000, 4, N'Clear examples',                      '2026-03-31'),
 (8, 1001, 4, N'Soft cotton, true to size',           '2026-02-02'),
 (20,1006, 5, N'Very comfortable for running',        '2026-04-30'),
 (18,1006, 4, N'Good grip',                           '2026-05-01'),
 (10,1003, 5, N'Beautiful fabric',                    '2026-02-22'),
 (21,1002, 2, N'Bat quality is average',              '2026-07-14'),
 (2, 1005, 5, N'Camera is superb',                    '2026-04-10'),
 (7, 1009, 3, N'Sound is okay, app is slow',          '2026-06-20'),
 (23,1007, 4, N'Charges quickly',                     '2026-05-13');

select * from dbo.Reviews;


-- ---------------------------------------------------------------------
-- 14) dbo.AuditLog  (filled by triggers and procedures)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.AuditLog
(
    AuditID      BIGINT IDENTITY(1,1) NOT NULL,
    TableName    SYSNAME              NOT NULL,
    Operation    VARCHAR(10)          NOT NULL,
    RecordKey    VARCHAR(50)          NULL,
    OldValue     NVARCHAR(MAX)        NULL,
    NewValue     NVARCHAR(MAX)        NULL,
    ChangedBy    SYSNAME              NOT NULL CONSTRAINT DF_Audit_By   DEFAULT (SUSER_SNAME()),
    ChangedDate  DATETIME2(3)         NOT NULL CONSTRAINT DF_Audit_Date DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_AuditLog PRIMARY KEY (AuditID)
);


-- VALIDATION: all 14 tables must exist.
SELECT COUNT(*) AS TablesCreated   -- EXPECTED OUTPUT: 14
FROM   sys.tables
WHERE  schema_id = SCHEMA_ID('dbo');

SELECT t.name AS ChildTable, fk.name AS ForeignKeyName, OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM   sys.foreign_keys fk
JOIN   sys.tables t ON t.object_id = fk.parent_object_id
ORDER  BY t.name, fk.name;
-- EXPECTED OUTPUT: 15 rows - every foreign key and the parent table it points to.

-- =====================================================================
-- VALIDATION: row counts after sample data load
-- EXPECTED OUTPUT (every number must match):
--   Categories 12 | Suppliers 6 | Employees 8 | Customers 20 | Products 24 | Inventory 24
--   Coupons 4 | Orders 28 | OrderDetails 51 | Payments 25 | Shipments 24 | Returns 4 | Reviews 19
-- =====================================================================
SELECT 'Categories' AS TableName, COUNT(*) AS Rows FROM dbo.Categories UNION ALL
SELECT 'Suppliers',    COUNT(*) FROM dbo.Suppliers    UNION ALL
SELECT 'Employees',    COUNT(*) FROM dbo.Employees    UNION ALL
SELECT 'Customers',    COUNT(*) FROM dbo.Customers    UNION ALL
SELECT 'Products',     COUNT(*) FROM dbo.Products     UNION ALL
SELECT 'Inventory',    COUNT(*) FROM dbo.Inventory    UNION ALL
SELECT 'Coupons',      COUNT(*) FROM dbo.Coupons      UNION ALL
SELECT 'Orders',       COUNT(*) FROM dbo.Orders       UNION ALL
SELECT 'OrderDetails', COUNT(*) FROM dbo.OrderDetails UNION ALL
SELECT 'Payments',     COUNT(*) FROM dbo.Payments     UNION ALL
SELECT 'Shipments',    COUNT(*) FROM dbo.Shipments    UNION ALL
SELECT 'Returns',      COUNT(*) FROM dbo.Returns      UNION ALL
SELECT 'Reviews',      COUNT(*) FROM dbo.Reviews;

-- Check that order totals were calculated (no order with lines should have TotalAmount = 0):
SELECT COUNT(*) AS OrdersWithZeroTotal   -- EXPECTED OUTPUT: 0
FROM   dbo.Orders WHERE TotalAmount = 0;
-- Example 1: all columns, all rows
SELECT * FROM dbo.Categories;
-- EXPECTED OUTPUT: 12 rows, 5 columns.

-- Example 2: only the columns we need, with ALIASES (AS gives a friendlier column name)
SELECT  CustomerID,
        FirstName + N' ' + LastName AS FullName,    -- + joins strings
        City
FROM    dbo.Customers;
-- EXPECTED OUTPUT: 20 rows. First row: 1000 | Aarav Sharma | Hyderabad.

-- Example 3: WHERE (filtering rows)
SELECT CustomerID, FirstName, City
FROM   dbo.Customers
WHERE  City = N'Hyderabad';
-- EXPECTED OUTPUT: 3 rows (Aarav, Sneha, Harsh).

-- Example 4: ORDER BY (sorting)
SELECT ProductName, UnitPrice
FROM   dbo.Products
ORDER  BY UnitPrice DESC, ProductName ASC;
-- EXPECTED OUTPUT: 24 rows; first row = UltraBook Pro 14 Laptop (74999).

--Example 5:DISTINCT
SELECT DISTINCT City FROM dbo.Customers ORDER BY City;
-- EXPECTED OUTPUT: 13 distinct cities.

-- TOPIC: TOP and OFFSET-FETCH (limiting rows)
SELECT TOP (5) ProductName, UnitPrice FROM dbo.Products ORDER BY UnitPrice DESC;
-- EXPECTED OUTPUT: 5 rows: UltraBook Pro 14, WorkBook Air 13, Pixel Edge, Galaxy Nova 5G, Home Cleaning Robot.

SELECT TOP (3) WITH TIES Rating, ReviewText FROM dbo.Reviews ORDER BY Rating DESC;
-- WITH TIES also returns extra rows that tie with the 3rd row's rating (many 5-star reviews tie).

-- Paging: page 2 with 5 rows per page (skip 5, take 5)
SELECT ProductID, ProductName
FROM   dbo.Products
ORDER  BY ProductID
OFFSET 5 ROWS FETCH NEXT 5 ROWS ONLY;
-- EXPECTED OUTPUT: ProductID 6 to 10.

-- TOPIC: INSERT (single row, multi-row, INSERT...SELECT, SELECT...INTO)
IF OBJECT_ID('dbo.Practice_Products', 'U') IS NOT NULL DROP TABLE dbo.Practice_Products;
SELECT ProductID, ProductName, CategoryID, UnitPrice, CostPrice, IsActive
INTO   dbo.Practice_Products
FROM   dbo.Products;
-- EXPECTED OUTPUT: a new table with 24 rows.


SET IDENTITY_INSERT dbo.Practice_Products ON;
INSERT INTO dbo.Practice_Products (ProductID, ProductName, CategoryID, UnitPrice, CostPrice, IsActive)
VALUES (101, N'Practice Item A', 1, 100, 60, 1);                      -- single row

INSERT INTO dbo.Practice_Products (ProductID, ProductName, CategoryID, UnitPrice, CostPrice, IsActive)
VALUES (102, N'Practice Item B', 1, 200, 120, 1),                     -- multiple rows
       (103, N'Practice Item C', 2, 300, 180, 0);

INSERT INTO dbo.Practice_Products (ProductID, ProductName, CategoryID, UnitPrice, CostPrice, IsActive)
SELECT ProductID + 200, ProductName + N' (Copy)', CategoryID, UnitPrice, CostPrice, IsActive
FROM   dbo.Products WHERE CategoryID = 4;    -- INSERT ... SELECT
SET IDENTITY_INSERT dbo.Practice_Products OFF;

SELECT COUNT(*) AS PracticeRows FROM dbo.Practice_Products;   -- EXPECTED OUTPUT: 24 + 1 + 2 + 3 = 30

select * from dbo.Practice_Products;

-- TOPIC: UPDATE
-- Safe habit step 1: preview the rows
SELECT * FROM dbo.Practice_Products WHERE CategoryID = 1 AND ProductID > 100;
-- Step 2: update
UPDATE dbo.Practice_Products
SET    UnitPrice = UnitPrice * 1.10          -- 10% price increase
WHERE  CategoryID = 1 AND ProductID > 100;
-- EXPECTED OUTPUT: 2 rows updated (Items A and B): 110.00 and 220.00.

-- UPDATE with JOIN (change one table using values of another):
UPDATE p
SET    p.IsActive = 0
FROM   dbo.Practice_Products p
JOIN   dbo.Categories c ON c.CategoryID = p.CategoryID
WHERE  c.CategoryName = N'Books' AND p.ProductID > 200;

SELECT * FROM dbo.Practice_Products;

-- TOPIC: DELETE
DELETE FROM dbo.Practice_Products WHERE ProductID > 200;     -- removes the 3 copied book rows
SELECT COUNT(*) AS RowsAfterDelete FROM dbo.Practice_Products;   -- EXPECTED OUTPUT: 27

-- TOPIC: ALTER TABLE, TRUNCATE TABLE, DROP TABLE  (DDL) 

IF OBJECT_ID('dbo.PracticeDemo', 'U') IS NOT NULL DROP TABLE dbo.PracticeDemo;
CREATE TABLE dbo.PracticeDemo (Id INT IDENTITY(1,1) PRIMARY KEY, Note VARCHAR(50));
INSERT INTO dbo.PracticeDemo (Note) VALUES ('one'), ('two'), ('three');

ALTER TABLE dbo.PracticeDemo ADD CreatedOn DATETIME2(0) NOT NULL CONSTRAINT DF_PracticeDemo_Created DEFAULT (SYSDATETIME());
ALTER TABLE dbo.PracticeDemo ALTER COLUMN Note VARCHAR(200) NULL;      -- widen the column
EXEC sp_rename 'dbo.PracticeDemo.Note', 'NoteText', 'COLUMN';          -- rename a column
ALTER TABLE dbo.PracticeDemo DROP CONSTRAINT DF_PracticeDemo_Created;  -- must drop default before dropping the column
ALTER TABLE dbo.PracticeDemo DROP COLUMN CreatedOn;
SELECT * FROM dbo.PracticeDemo;      -- EXPECTED OUTPUT: 3 rows: Id 1,2,3 and NoteText.

DELETE FROM dbo.PracticeDemo;                    -- removes rows, identity continues
INSERT INTO dbo.PracticeDemo (NoteText) VALUES ('after delete');
SELECT Id FROM dbo.PracticeDemo;                 -- EXPECTED OUTPUT: 4  (identity continued)

TRUNCATE TABLE dbo.PracticeDemo;                 -- removes rows, identity RESET
INSERT INTO dbo.PracticeDemo (NoteText) VALUES ('after truncate');
SELECT Id FROM dbo.PracticeDemo;                 -- EXPECTED OUTPUT: 1  (identity restarted)

DROP TABLE dbo.PracticeDemo;                     -- table is gone
SELECT OBJECT_ID('dbo.PracticeDemo', 'U') AS StillExists;   -- EXPECTED OUTPUT: NULL


-- =====================================================================
--  SQL OPERATORS
-- =====================================================================
SELECT ProductName,
       UnitPrice,
       CostPrice,
       UnitPrice - CostPrice                                 AS ProfitPerUnit,
       CAST((UnitPrice - CostPrice) * 100.0 / UnitPrice AS DECIMAL(5,2)) AS ProfitPercent,
       UnitPrice * 0.18                                      AS GST_18_Percent,
       7 / 2 AS IntegerDivision, 7 / 2.0 AS DecimalDivision, 7 % 3 AS Modulo
FROM   dbo.Products
WHERE  ProductID <= 3;
-- EXPECTED OUTPUT: 3 rows. Galaxy Nova: ProfitPerUnit 5499.00, ProfitPercent 22.00, IntegerDivision 3, DecimalDivision 3.500000, Modulo 1.


-- TOPIC: COMPARISON OPERATORS  ( =  <>  !=  >  <  >=  <= )
SELECT ProductName, UnitPrice FROM dbo.Products WHERE UnitPrice >= 50000;
-- EXPECTED OUTPUT: 2 rows (UltraBook Pro 14 = 74999, WorkBook Air 13 = 52999).
SELECT ProductName FROM dbo.Products WHERE CategoryID <> 4 AND ProductID <= 5;   -- <> means "not equal"


-- TOPIC: LOGICAL OPERATORS - AND, OR, NOT
-- WHAT? Combine conditions. AND = both true; OR = at least one true; NOT = reverses.
-- PRECEDENCE: NOT, then AND, then OR. ALWAYS use parentheses to be clear.
-- COMMON MISTAKE: A OR B AND C is evaluated as A OR (B AND C).
SELECT ProductName, CategoryID, UnitPrice
FROM   dbo.Products
WHERE  (CategoryID = 6 OR CategoryID = 7)      -- Mobiles or Laptops
  AND  UnitPrice < 60000
  AND  NOT IsActive = 0;                       -- NOT negates the condition
-- EXPECTED OUTPUT: 3 rows: Galaxy Nova 5G, Pixel Edge, WorkBook Air 13.


-- TOPIC: BETWEEN (inclusive range)
-- SYNTAX: col BETWEEN low AND high   (includes both ends). NOT BETWEEN also exists.
-- COMMON MISTAKE: BETWEEN with datetime '2026-01-31' misses times after midnight; use >= and < next day.
SELECT OrderID, OrderDate, TotalAmount
FROM   dbo.Orders
WHERE  TotalAmount BETWEEN 5000 AND 10000
ORDER  BY TotalAmount;
-- EXPECTED OUTPUT: 8 rows, sorted by TotalAmount:
--   5004 (5698.10), 5013 (5993.00), 5009 (6999.00), 5026 (7998.00),
--   5011 (8167.15), 5024 (8497.00), 5012 (8498.00), 5023 (8997.00)

-- Correct date-range pattern (half-open interval):
SELECT OrderID, OrderDate FROM dbo.Orders
WHERE  OrderDate >= '2026-03-01' AND OrderDate < '2026-04-01';
-- EXPECTED OUTPUT: 2 rows (5004 on Mar 8, 5005 on Mar 19).


-- TOPIC: IN / NOT IN
-- WHAT? Match any value in a list. Shorter than many ORs.
-- COMMON MISTAKE: NOT IN with a NULL inside the list returns NO rows (NULL makes comparison unknown).
SELECT FirstName, City FROM dbo.Customers WHERE City IN (N'Hyderabad', N'Pune', N'Chennai');
-- EXPECTED OUTPUT: 7 rows (3 Hyderabad, 2 Pune, 2 Chennai).


-- TOPIC: LIKE (pattern matching)
-- WILDCARDS: %  = any number of characters   _ = exactly one character   [abc] = one of those   [^abc] = not those
-- PERFORMANCE: 'abc%' can use an index; '%abc' cannot (full scan).
SELECT ProductName FROM dbo.Products WHERE ProductName LIKE N'Men%';         -- starts with Men
SELECT ProductName FROM dbo.Products WHERE ProductName LIKE N'%Watch%';      -- contains Watch
SELECT SKU         FROM dbo.Products WHERE SKU LIKE 'MOB-00_';               -- _ = one character
SELECT FirstName   FROM dbo.Customers WHERE FirstName LIKE N'[A-D]%';        -- first letter A to D
-- EXPECTED OUTPUT: (1) 2 rows (T-Shirt, Jeans) (2) Smart Watch Active (3) MOB-001, MOB-002 (4) names starting with A-D.


-- TOPIC: IS NULL / IS NOT NULL
-- WHAT? NULL means "unknown/missing". It is not zero and not empty string. NULL = NULL is NOT true.
SELECT CustomerID, FirstName, Phone FROM dbo.Customers WHERE Phone IS NULL;       -- EXPECTED OUTPUT: 3 rows (1005, 1008, 1015)
SELECT COUNT(*) AS WithPhone FROM dbo.Customers WHERE Phone IS NOT NULL;           -- EXPECTED OUTPUT: 17


-- TOPIC: EXISTS
-- WHAT? TRUE if the subquery returns at least one row. Stops at the first match (efficient).
-- REAL USE: "customers who have placed at least one order".
SELECT c.CustomerID, c.FirstName
FROM   dbo.Customers c
WHERE  EXISTS (SELECT 1 FROM dbo.Orders o WHERE o.CustomerID = c.CustomerID);
-- EXPECTED OUTPUT: 19 customers (Meghana Rao, 1019, has no orders).
SELECT c.CustomerID, c.FirstName
FROM   dbo.Customers c
WHERE  NOT EXISTS (SELECT 1 FROM dbo.Orders o WHERE o.CustomerID = c.CustomerID);
-- EXPECTED OUTPUT: 1 row (1019 Meghana).


-- TOPIC: ANY / SOME / ALL
-- ANY : condition true for at least one value returned by the subquery.
-- ALL : condition true for every value returned.
-- Products more expensive than ANY Audio product (i.e. more than the cheapest Audio product):
SELECT ProductName, UnitPrice FROM dbo.Products
WHERE  UnitPrice > ANY (SELECT UnitPrice FROM dbo.Products WHERE CategoryID = 8)
  AND  CategoryID <> 8
ORDER  BY UnitPrice;
-- Products more expensive than ALL Audio products (i.e. more than the most expensive Audio product, 7999):
SELECT ProductName, UnitPrice FROM dbo.Products
WHERE  UnitPrice > ALL (SELECT UnitPrice FROM dbo.Products WHERE CategoryID = 8);
-- EXPECTED OUTPUT (ALL): 6 rows - every product priced above 7999:
--   Galaxy Nova 5G, Pixel Edge, UltraBook Pro 14, WorkBook Air 13, Smart Watch Active, Home Cleaning Robot.

-- =====================================================================
--   CONSTRAINTS (live demonstrations)
-- =====================================================================

-- TOPIC: PRIMARY KEY  - unique + not null, one per table
BEGIN TRY
    INSERT INTO dbo.Categories (CategoryName) VALUES (N'Books');   -- duplicates UNIQUE name (not PK, see next)
END TRY
BEGIN CATCH
    SELECT 'UNIQUE violated' AS Test, ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;
-- EXPECTED OUTPUT: ErrNo 2627 "Violation of UNIQUE KEY constraint 'UQ_Categories_Name'..."

BEGIN TRY
    SET IDENTITY_INSERT dbo.Categories ON;
    INSERT INTO dbo.Categories (CategoryID, CategoryName) VALUES (1, N'Duplicate Id Test');
    SET IDENTITY_INSERT dbo.Categories OFF;
END TRY
BEGIN CATCH
    SET IDENTITY_INSERT dbo.Categories OFF;
    SELECT 'PRIMARY KEY violated' AS Test, ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;
-- EXPECTED OUTPUT: ErrNo 2627 "Violation of PRIMARY KEY constraint 'PK_Categories'..."


-- TOPIC: FOREIGN KEY + REFERENTIAL INTEGRITY
-- WHAT? A child row cannot point to a non-existing parent, and a parent with children cannot be deleted.
BEGIN TRY
    INSERT INTO dbo.Orders (CustomerID, OrderStatus) VALUES (99999, 'Pending');   -- customer 99999 does not exist
END TRY
BEGIN CATCH
    SELECT 'FK insert violated' AS Test, ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;
-- EXPECTED OUTPUT: ErrNo 547 "The INSERT statement conflicted with the FOREIGN KEY constraint 'FK_Orders_Customer'..."

BEGIN TRY
    DELETE FROM dbo.Customers WHERE CustomerID = 1000;    -- customer 1000 has orders
END TRY
BEGIN CATCH
    SELECT 'FK delete violated' AS Test, ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;
-- EXPECTED OUTPUT: ErrNo 547 "The DELETE statement conflicted with the REFERENCE constraint..."
-- NOTE: Other FK actions exist: ON DELETE CASCADE / SET NULL / SET DEFAULT. We use the safe default (NO ACTION).


-- TOPIC: NOT NULL
BEGIN TRY
    INSERT INTO dbo.Customers (FirstName, LastName, Email) VALUES (NULL, N'NoName', N'nn@mail.example');
END TRY
BEGIN CATCH
    SELECT 'NOT NULL violated' AS Test, ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;
-- EXPECTED OUTPUT: ErrNo 515 "Cannot insert the value NULL into column 'FirstName'..."


-- TOPIC: CHECK
BEGIN TRY
    INSERT INTO dbo.Reviews (ProductID, CustomerID, Rating) VALUES (24, 1019, 9);    -- rating must be 1..5
END TRY
BEGIN CATCH
    SELECT 'CHECK violated' AS Test, ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;
-- EXPECTED OUTPUT: ErrNo 547 "...conflicted with the CHECK constraint 'CK_Reviews_Rating'..."


-- TOPIC: DEFAULT and IDENTITY
-- Insert a customer WITHOUT Country, RegisteredDate, CreditLimit, IsActive: defaults fill them. 
-- We wrap it in a transaction and ROLLBACK so sample data is unchanged (Transactions: Level 15).
BEGIN TRANSACTION;
    INSERT INTO dbo.Customers (FirstName, LastName, Email) VALUES (N'Default', N'Demo', N'default.demo@mail.example');
    SELECT CustomerID, Country, CreditLimit, IsActive, RegisteredDate    -- EXPECTED OUTPUT: Country India, CreditLimit 50000.00, IsActive 1, today's date
    FROM   dbo.Customers WHERE Email = N'default.demo@mail.example';
    SELECT SCOPE_IDENTITY() AS NewIdentityValue;     -- last identity generated in THIS scope (best practice)
ROLLBACK TRANSACTION;
-- NOTE: after ROLLBACK the identity number is still "used" (gaps in identity are normal).
-- IDENTITY FUNCTIONS: SCOPE_IDENTITY() (preferred), @@IDENTITY (can be wrong with triggers), IDENT_CURRENT('table').


-- TOPIC: COMPOSITE KEY (OrderDetails: OrderID + ProductID)
BEGIN TRY
    INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity, UnitPrice) VALUES (5000, 1, 1, 24999);   -- already exists
END TRY
BEGIN CATCH
    SELECT 'COMPOSITE PK violated' AS Test, ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;
END CATCH;
-- EXPECTED OUTPUT: ErrNo 2627 "Violation of PRIMARY KEY constraint 'PK_OrderDetails'..."


-- TOPIC: ADDING / DROPPING CONSTRAINTS LATER  (ALTER TABLE)
-- SYNTAX: ALTER TABLE T ADD CONSTRAINT name CHECK (...);   ALTER TABLE T DROP CONSTRAINT name;
-- WITH NOCHECK = do not validate old rows (not recommended: constraint becomes "not trusted").
IF OBJECT_ID('dbo.Practice_Products','U') IS NOT NULL
BEGIN
    ALTER TABLE dbo.Practice_Products ADD CONSTRAINT CK_Practice_Price CHECK (UnitPrice > 0);
    ALTER TABLE dbo.Practice_Products DROP CONSTRAINT CK_Practice_Price;
END

select * from dbo.Practice_Products;

-- See every constraint of a table (useful metadata query):
SELECT  t.name AS TableName, c.name AS ConstraintName, c.type_desc
FROM    sys.objects c
JOIN    sys.tables  t ON t.object_id = c.parent_object_id
WHERE   t.name = 'Orders' AND c.type_desc LIKE '%CONSTRAINT'
ORDER   BY c.type_desc, c.name;
-- EXPECTED OUTPUT: PK_Orders, 3 FKs, CK_Orders_Status, CK_Orders_Amounts and 5 DEFAULT constraints.



/* ============================================================================
          FUNCTIONS 
   ============================================================================ */
SET NOCOUNT ON;

-- TOPIC: STRING FUNCTIONS
-- LEN, UPPER, LOWER, LTRIM, RTRIM, TRIM, LEFT, RIGHT, SUBSTRING, CHARINDEX, REPLACE, STUFF, REVERSE,
-- CONCAT, STRING_AGG (2017+), STRING_SPLIT (2016+)
SELECT  FirstName,
        LEN(FirstName)                         AS NameLength,          -- number of characters (ignores trailing spaces)
        UPPER(FirstName)                       AS UpperName,
        LOWER(LastName)                        AS LowerLast,
        LEFT(FirstName, 3)                     AS First3,
        RIGHT(Email, 12)                       AS Last12OfEmail,
        SUBSTRING(Email, 1, CHARINDEX(N'@', Email) - 1) AS EmailUserName,   -- text before @
        REPLACE(Phone, '9111', 'XXXX')         AS MaskedPhone,
        CONCAT(FirstName, N' ', LastName, N' (', City, N')') AS Display   -- CONCAT treats NULL as empty
FROM    dbo.Customers
WHERE   CustomerID = 1000;
-- EXPECTED OUTPUT: Aarav | 5 | AARAV | sharma | Aar | (last 12 chars of email) | aarav.sharma | XXXX111101 | Aarav Sharma (Hyderabad)

SELECT  TRIM(N'   hello   ') AS Trimmed,          -- EXPECTED OUTPUT: hello
        REVERSE('SQL')       AS Reversed,         -- EXPECTED OUTPUT: LQS
        STUFF('abcdef', 2, 3, 'XYZ') AS Stuffed,  -- replaces 3 characters starting at position 2 -> aXYZef
        CHARINDEX('Server', 'SQL Server') AS Pos; -- EXPECTED OUTPUT: 5 (1-based position; 0 = not found)

-- STRING_AGG: combine many rows into one comma separated text (very common in reports)
SELECT  c.CategoryName,
        STRING_AGG(p.ProductName, N', ') WITHIN GROUP (ORDER BY p.ProductName) AS ProductList
FROM    dbo.Categories c
JOIN    dbo.Products   p ON p.CategoryID = c.CategoryID
WHERE   c.CategoryName = N'Books'
GROUP BY c.CategoryName;
-- EXPECTED OUTPUT: Books | Data Structures Handbook, Python for Analytics, SQL Server Mastery (Book)

-- STRING_SPLIT: one row per item of a delimited list (use it to pass many IDs to a procedure)
SELECT value AS ProductID FROM STRING_SPLIT('1,5,8', ',');      -- EXPECTED OUTPUT: 3 rows: 1, 5, 8


-- TOPIC: DATE FUNCTIONS
-- GETDATE()/SYSDATETIME() now, DATEADD, DATEDIFF, DATEPART, DATENAME, YEAR/MONTH/DAY, EOMONTH, DATEFROMPARTS, FORMAT
-- COMMON MISTAKE: DATEDIFF counts BOUNDARIES crossed, not full units (Dec 31 -> Jan 1 = 1 YEAR difference).
SELECT  SYSDATETIME()                                  AS Now_Precise,
        CAST(GETDATE() AS DATE)                        AS TodayDateOnly,
        DATEADD(MONTH, 3, '2026-01-31')                AS Plus3Months,      -- EXPECTED OUTPUT: 2026-04-30
        DATEDIFF(DAY, '2026-01-01', '2026-12-08')      AS DaysBetween,      -- EXPECTED OUTPUT: 341
        DATEPART(QUARTER, '2026-08-15')                AS QuarterNo,        -- EXPECTED OUTPUT: 3
        DATENAME(WEEKDAY, '2026-12-08')                AS DayName,          -- EXPECTED OUTPUT: Tuesday
        DATENAME(MONTH, '2026-12-08')                  AS MonthName,        -- EXPECTED OUTPUT: December
        EOMONTH('2026-02-15')                          AS LastDayOfFeb,     -- EXPECTED OUTPUT: 2026-02-28
        DATEFROMPARTS(2026, 12, 25)                    AS Christmas,        -- EXPECTED OUTPUT: 2026-12-25
        FORMAT(CAST('2026-12-08' AS DATE), 'dd-MMM-yyyy') AS Formatted;     -- EXPECTED OUTPUT: 08-Dec-2026

-- Real use: customer age in years (accurate way) and delivery time in days
SELECT  FirstName,
        DATEDIFF(YEAR, DateOfBirth, GETDATE())
          - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, DateOfBirth, GETDATE()), DateOfBirth) > CAST(GETDATE() AS DATE) THEN 1 ELSE 0 END AS AgeYears
FROM    dbo.Customers
WHERE   CustomerID IN (1000, 1002);
-- EXPECTED OUTPUT: depends on today's date (e.g. in Dec 2026 Aarav (born 1992-04-12) is 34).

SELECT  OrderID, DATEDIFF(DAY, ShippedDate, DeliveredDate) AS DaysInTransit
FROM    dbo.Shipments
WHERE   OrderID IN (5000, 5001);
-- EXPECTED OUTPUT: 3 for each order (ShippedDate = OrderDate + 1 day, DeliveredDate = OrderDate + 4 days).


-- TOPIC: MATHEMATICAL FUNCTIONS
-- ABS, ROUND, CEILING, FLOOR, POWER, SQRT, SIGN, RAND, SQUARE
SELECT  ABS(-15)            AS AbsValue,      -- 15
        ROUND(123.4567, 2)  AS Rounded2,      -- 123.4600
        CEILING(4.1)        AS CeilingVal,    -- 5  (round up)
        FLOOR(4.9)          AS FloorVal,      -- 4  (round down)
        POWER(2, 10)        AS TwoPow10,      -- 1024
        SQRT(144)           AS SquareRoot,    -- 12
        SIGN(-9)            AS SignVal;       -- -1


-- TOPIC: CONVERSION FUNCTIONS  (CAST, CONVERT, TRY_CAST, TRY_CONVERT, implicit conversion)
-- CAST is ANSI standard; CONVERT is T-SQL specific and has style codes for dates.
-- TRY_ versions return NULL instead of an error when conversion fails (great for dirty data).
SELECT  CAST('123' AS INT)                            AS CastToInt,            -- 123
        TRY_CAST('abc' AS INT)                        AS TryCastBad,           -- NULL
        CONVERT(VARCHAR(10), CAST('2026-12-08' AS DATE), 103) AS UKFormat,     -- 08/12/2026
        CONVERT(VARCHAR(10), CAST('2026-12-08' AS DATE), 101) AS USFormat,     -- 12/08/2026
        TRY_CONVERT(DATE, '31-02-2026', 105)          AS InvalidDate;          -- NULL (Feb 31 does not exist)
-- COMMON MISTAKE: 'Total: ' + 100 fails (varchar + int). Use CAST(100 AS VARCHAR) or CONCAT.


-- TOPIC: NULL FUNCTIONS  (ISNULL, COALESCE, NULLIF)
-- ISNULL(a,b)    : T-SQL, 2 arguments, result type of the FIRST argument.
-- COALESCE(a,b,c): ANSI, many arguments, returns the first non-NULL.
-- NULLIF(a,b)    : returns NULL if a = b, else a. Famous use: avoid divide-by-zero.
SELECT  FirstName,
        ISNULL(Phone, 'Not provided')                  AS PhoneOrText,
        COALESCE(Phone, Email, 'No contact')           AS BestContact,
        10 / NULLIF(0, 0)                              AS SafeDivide        -- NULL instead of a divide-by-zero error
FROM    dbo.Customers
WHERE   CustomerID IN (1000, 1005);
-- EXPECTED OUTPUT: Aarav -> 9111111101 | 9111111101 | NULL ;  Ishita -> Not provided | ishita.b@mail.example | NULL


-- TOPIC: AGGREGATE FUNCTIONS  (COUNT, SUM, AVG, MIN, MAX)
-- WHAT? They collapse many rows into ONE value (or one per group with GROUP BY).
-- KEY RULES: COUNT(*) counts rows; COUNT(col) ignores NULLs; COUNT(DISTINCT col) counts unique values.
--            SUM/AVG/MIN/MAX ignore NULLs. AVG of an INT column is an integer average!
SELECT  COUNT(*)                   AS TotalProducts,         -- 24
        COUNT(DISTINCT CategoryID) AS CategoriesUsed,        -- 11
        MIN(UnitPrice)             AS CheapestPrice,         -- 599.00
        MAX(UnitPrice)             AS CostliestPrice,        -- 74999.00
        SUM(UnitPrice)             AS SumOfPrices,           -- 274226.00
        AVG(UnitPrice)             AS AveragePrice           -- 11426.083333
FROM    dbo.Products;

SELECT  COUNT(*) AS AllCustomers, COUNT(Phone) AS CustomersWithPhone FROM dbo.Customers;   -- EXPECTED OUTPUT: 20 | 17


-- TOPIC: CASE and IIF  (conditional logic inside a query)
-- CASE (searched):  CASE WHEN cond1 THEN r1 WHEN cond2 THEN r2 ELSE r3 END
-- CASE (simple)  :  CASE col WHEN val1 THEN r1 ... END
-- IIF(cond, a, b): short form for a 2-way CASE (SQL Server 2012+).
SELECT  ProductName,
        UnitPrice,
        CASE WHEN UnitPrice >= 50000 THEN 'Premium'
             WHEN UnitPrice >= 5000  THEN 'Mid-Range'
             ELSE 'Budget' END                         AS PriceBand,
        IIF(IsActive = 1, 'Active', 'Discontinued')    AS Status
FROM    dbo.Products
ORDER BY UnitPrice DESC;
-- EXPECTED OUTPUT: 24 rows. UltraBook & WorkBook = Premium; Home Cleaning Robot = Mid-Range + Discontinued; T-Shirt = Budget.

-- CASE inside ORDER BY: custom sort order (Pending first, then Paid ...)
SELECT OrderID, OrderStatus
FROM   dbo.Orders
ORDER  BY CASE OrderStatus WHEN 'Pending' THEN 1 WHEN 'Paid' THEN 2 WHEN 'Shipped' THEN 3 ELSE 4 END, OrderID;


-- =====================================================================
--  JOINS
-- =====================================================================
-- TOPIC: INNER JOIN
-- SYNTAX: SELECT cols FROM A INNER JOIN B ON A.key = B.key;
SELECT  o.OrderID, o.OrderDate, c.FirstName + N' ' + c.LastName AS CustomerName, o.TotalAmount
FROM    dbo.Orders    o
INNER JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;
-- EXPECTED OUTPUT: 28 rows (every order has a customer). First row: 5000 | Aarav Sharma | 32996.00


-- TOPIC: LEFT JOIN  - "customers and their orders, including customers with NO orders"
SELECT  c.CustomerID, c.FirstName, o.OrderID
FROM    dbo.Customers c
LEFT JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
ORDER BY c.CustomerID;
-- EXPECTED OUTPUT: 29 rows (28 orders + customer 1019 Meghana with OrderID NULL).

-- Classic pattern: find rows with NO match ("anti-join")
SELECT  c.CustomerID, c.FirstName
FROM    dbo.Customers c
LEFT JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
WHERE   o.OrderID IS NULL;
-- EXPECTED OUTPUT: 1 row: 1019 Meghana.

-- Products that were never sold:
SELECT  p.ProductID, p.ProductName
FROM    dbo.Products p
LEFT JOIN dbo.OrderDetails od ON od.ProductID = p.ProductID
WHERE   od.OrderID IS NULL;
-- EXPECTED OUTPUT: 1 row: 24 Home Cleaning Robot.


-- TOPIC: RIGHT JOIN  (same as LEFT JOIN with the tables swapped; most developers prefer LEFT)
SELECT  o.OrderID, c.CustomerID, c.FirstName
FROM    dbo.Orders o
RIGHT JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
WHERE   o.OrderID IS NULL;
-- EXPECTED OUTPUT: 1 row (Meghana) - identical to the LEFT JOIN anti-join above.


-- TOPIC: FULL OUTER JOIN  - everything from both sides
-- REAL USE: reconcile two lists (e.g. products in inventory vs products in catalog).
SELECT  p.ProductID, p.ProductName, i.QuantityOnHand
FROM    dbo.Products  p
FULL OUTER JOIN dbo.Inventory i ON i.ProductID = p.ProductID
WHERE   p.ProductID IS NULL OR i.ProductID IS NULL;
-- EXPECTED OUTPUT: 0 rows (every product has an inventory row and vice versa) = data is consistent.


-- TOPIC: CROSS JOIN  - every combination
-- REAL USE: generate a calendar x store grid, or "which coupon x category" combinations.
SELECT  c.CategoryName, cp.CouponCode
FROM    dbo.Categories c
CROSS JOIN dbo.Coupons cp
WHERE   c.ParentCategoryID IS NULL;
-- EXPECTED OUTPUT: 20 rows (5 top-level categories x 4 coupons).


-- TOPIC: SELF JOIN
-- WHAT? Join a table to itself: Employee -> Manager, Category -> Parent category.
SELECT  e.EmployeeID, e.FirstName + N' ' + e.LastName AS Employee,
        m.FirstName + N' ' + m.LastName               AS Manager
FROM    dbo.Employees e
LEFT JOIN dbo.Employees m ON m.EmployeeID = e.ManagerID
ORDER BY e.EmployeeID;
-- EXPECTED OUTPUT: 8 rows. Ramesh Kumar has Manager NULL (top of the hierarchy); Arjun Mehta -> Sunita Rao.

SELECT  child.CategoryName AS SubCategory, parent.CategoryName AS ParentCategory
FROM    dbo.Categories child
INNER JOIN dbo.Categories parent ON parent.CategoryID = child.ParentCategoryID;
-- EXPECTED OUTPUT: 7 rows (Mobiles->Electronics, Laptops->Electronics, Audio->Electronics, ...).


-- TOPIC: MULTIPLE TABLE JOINS  (5 tables: Orders, Customers, OrderDetails, Products, Categories)
SELECT  o.OrderID,
        c.FirstName + N' ' + c.LastName AS CustomerName,
        p.ProductName,
        cat.CategoryName,
        od.Quantity, od.UnitPrice, od.LineTotal
FROM    dbo.Orders       o
JOIN    dbo.Customers    c   ON c.CustomerID  = o.CustomerID
JOIN    dbo.OrderDetails od  ON od.OrderID    = o.OrderID
JOIN    dbo.Products     p   ON p.ProductID   = od.ProductID
JOIN    dbo.Categories   cat ON cat.CategoryID = p.CategoryID
ORDER BY o.OrderID, p.ProductName;
-- EXPECTED OUTPUT: 51 rows (one per order line).


-- TOPIC: JOINS WITH GROUP BY  - revenue per customer (cancelled orders excluded)
SELECT  c.CustomerID,
        c.FirstName + N' ' + c.LastName AS CustomerName,
        COUNT(o.OrderID)                AS OrdersPlaced,
        SUM(o.TotalAmount)              AS TotalSpent
FROM    dbo.Customers c
JOIN    dbo.Orders    o ON o.CustomerID = c.CustomerID
WHERE   o.OrderStatus <> 'Cancelled'
GROUP BY c.CustomerID, c.FirstName, c.LastName
ORDER BY TotalSpent DESC;
-- EXPECTED OUTPUT: 18 rows. Top: 1000 Aarav Sharma | 3 orders | 95792.20 ; second: 1002 Rohan Gupta | 2 | 91496.00


-- TOPIC: JOINS WITH HAVING  - customers who spent more than 50,000
SELECT  c.CustomerID, c.FirstName, SUM(o.TotalAmount) AS TotalSpent
FROM    dbo.Customers c
JOIN    dbo.Orders    o ON o.CustomerID = c.CustomerID
WHERE   o.OrderStatus <> 'Cancelled'
GROUP BY c.CustomerID, c.FirstName
HAVING  SUM(o.TotalAmount) > 50000
ORDER BY TotalSpent DESC;
-- EXPECTED OUTPUT: 3 rows: Aarav (95792.20), Rohan (91496.00), Kavya (64995.00).


-- TOPIC: JOINS WITH SUBQUERIES  (join to a derived table)
-- A derived table is a subquery in the FROM clause; it MUST have an alias.
SELECT  c.FirstName, x.OrdersPlaced, x.LastOrderDate
FROM    dbo.Customers c
JOIN   (SELECT CustomerID, COUNT(*) AS OrdersPlaced, MAX(OrderDate) AS LastOrderDate
        FROM   dbo.Orders GROUP BY CustomerID) x ON x.CustomerID = c.CustomerID
WHERE   x.OrdersPlaced >= 2
ORDER BY x.OrdersPlaced DESC, c.FirstName;
-- EXPECTED OUTPUT: 7 rows - Aarav (3 orders), then Arjun, Ishita, Karthik, Kavya, Rohan, Sneha (2 orders each).

-- =====================================================================
--   SUBQUERIES
-- =====================================================================
-- TOPIC: SINGLE-ROW SUBQUERY (non-correlated)
SELECT  ProductName, UnitPrice
FROM    dbo.Products
WHERE   UnitPrice > (SELECT AVG(UnitPrice) FROM dbo.Products)
ORDER BY UnitPrice DESC;
-- EXPECTED OUTPUT: 5 rows (average is 11426.08): UltraBook, WorkBook, Pixel Edge, Galaxy Nova, Home Cleaning Robot.

-- Customer who placed the single biggest order:
SELECT  c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM    dbo.Orders o JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
WHERE   o.TotalAmount = (SELECT MAX(TotalAmount) FROM dbo.Orders);
-- EXPECTED OUTPUT: Rohan Gupta | order 5002 | 82998.00


-- TOPIC: MULTI-ROW SUBQUERY (IN / NOT IN)
-- Customers who bought at least one Electronics product (category 1 or its sub-categories 6,7,8):
SELECT  DISTINCT c.CustomerID, c.FirstName
FROM    dbo.Customers c
WHERE   c.CustomerID IN (
            SELECT o.CustomerID
            FROM   dbo.Orders o
            JOIN   dbo.OrderDetails od ON od.OrderID = o.OrderID
            JOIN   dbo.Products p      ON p.ProductID = od.ProductID
            WHERE  p.CategoryID IN (1, 6, 7, 8));
-- EXPECTED OUTPUT: 11 rows - Aarav, Rohan, Ishita, Ananya, Kavya, Arjun (Kapoor), Neha, Manish, Riya, Harsh, Lakshmi.
--   (Manish is included because the subquery does not filter cancelled orders; Aditya bought only an Air Fryer so he is NOT included.)


-- TOPIC: NESTED SUBQUERY (subquery inside a subquery)
-- Names of customers who ordered the most expensive product:
SELECT  FirstName, LastName
FROM    dbo.Customers
WHERE   CustomerID IN (SELECT CustomerID FROM dbo.Orders
                       WHERE  OrderID IN (SELECT OrderID FROM dbo.OrderDetails
                                          WHERE  ProductID = (SELECT TOP (1) ProductID FROM dbo.Products ORDER BY UnitPrice DESC)));
-- EXPECTED OUTPUT: Rohan Gupta and Aarav Sharma (both bought the UltraBook Pro 14: orders 5002 and 5019).


-- TOPIC: CORRELATED SUBQUERY
-- Products priced ABOVE the average price of THEIR OWN category.
-- The inner query uses p.CategoryID from the outer query, so it is evaluated for each outer row.
SELECT  p.ProductName, p.CategoryID, p.UnitPrice
FROM    dbo.Products p
WHERE   p.UnitPrice > (SELECT AVG(p2.UnitPrice) FROM dbo.Products p2 WHERE p2.CategoryID = p.CategoryID)
ORDER BY p.CategoryID, p.UnitPrice DESC;
-- EXPECTED OUTPUT: 11 rows (one or two per category - e.g. Books: SQL Server Mastery and Python for Analytics).

-- Latest order per customer (classic correlated use):
SELECT  o.CustomerID, o.OrderID, o.OrderDate
FROM    dbo.Orders o
WHERE   o.OrderDate = (SELECT MAX(o2.OrderDate) FROM dbo.Orders o2 WHERE o2.CustomerID = o.CustomerID)
ORDER BY o.CustomerID;
-- EXPECTED OUTPUT: 19 rows (one per customer who has orders).


-- TOPIC: EXISTS vs IN
-- EXISTS: checks "is there any row?" - stops at first match, handles NULLs safely.
-- IN    : builds/compares a list of values - NOT IN breaks when the list contains NULL.
-- Both give the same answer below; the optimizer often produces the same plan.
SELECT FirstName FROM dbo.Customers c WHERE EXISTS (SELECT 1 FROM dbo.Orders o WHERE o.CustomerID = c.CustomerID AND o.OrderStatus = 'Cancelled');
SELECT FirstName FROM dbo.Customers WHERE CustomerID IN (SELECT CustomerID FROM dbo.Orders WHERE OrderStatus = 'Cancelled');
-- EXPECTED OUTPUT (both): Manish and Ishita (orders 5014 and 5027 are cancelled).
-- RULES OF THUMB: use EXISTS/NOT EXISTS for "has/has no related rows"; avoid NOT IN on nullable columns.


-- TOPIC: JOINS vs SUBQUERIES
-- * JOIN      : best when you need columns from BOTH tables in the result.
-- * SUBQUERY  : best when you only need to FILTER by another table, or compute a one-value comparison.
-- * Performance: the optimizer often rewrites one into the other; test with the execution plan.
-- Same question two ways - "customers who have at least one order":
SELECT DISTINCT c.CustomerID, c.FirstName FROM dbo.Customers c JOIN dbo.Orders o ON o.CustomerID = c.CustomerID;   -- JOIN + DISTINCT
SELECT c.CustomerID, c.FirstName FROM dbo.Customers c WHERE EXISTS (SELECT 1 FROM dbo.Orders o WHERE o.CustomerID = c.CustomerID); -- EXISTS (no duplicates, no DISTINCT needed)
-- EXPECTED OUTPUT: 19 rows each.


-- =====================================================================
--  GROUPING AND SET OPERATORS
-- =====================================================================
SET NOCOUNT ON;
-- TOPIC: GROUP BY and HAVING
SELECT  State, COUNT(*) AS CustomerCount
FROM    dbo.Customers
GROUP BY State
HAVING  COUNT(*) >= 2
ORDER BY CustomerCount DESC, State;
-- EXPECTED OUTPUT: 6 rows: Maharashtra 3, Telangana 3, Delhi 2, Karnataka 2, Tamil Nadu 2, West Bengal 2.


-- TOPIC: UNION, UNION ALL, INTERSECT, EXCEPT  (set operators)
-- RULES: both queries need the SAME number of columns with compatible data types; column names come from the first query.
--   UNION      : combine + remove duplicates (slower: sorts/hashes)
--   UNION ALL  : combine, keep duplicates (faster - use when duplicates are impossible or wanted)
--   INTERSECT  : only rows found in BOTH
--   EXCEPT     : rows in the first query that are NOT in the second (like MINUS in Oracle)
SELECT City FROM dbo.Customers UNION     SELECT City FROM dbo.Suppliers;   -- EXPECTED OUTPUT: 13 rows
SELECT City FROM dbo.Customers UNION ALL SELECT City FROM dbo.Suppliers;   -- EXPECTED OUTPUT: 26 rows (20 + 6)
SELECT City FROM dbo.Customers INTERSECT SELECT City FROM dbo.Suppliers;   -- EXPECTED OUTPUT: 6 rows (Hyderabad, Mumbai, Chennai, Delhi, Bengaluru, Pune)
SELECT City FROM dbo.Customers EXCEPT    SELECT City FROM dbo.Suppliers;   -- EXPECTED OUTPUT: 7 rows (cities with customers but no supplier)


-- TOPIC: ROLLUP  (subtotals + grand total)
-- SYNTAX: GROUP BY ROLLUP (a, b)  -> groups (a,b), (a), and ()
-- REAL USE: sales by year and quarter with subtotals.
SELECT  YEAR(OrderDate)       AS SalesYear,
        DATEPART(QUARTER, OrderDate) AS SalesQuarter,
        SUM(TotalAmount)      AS Sales,
        GROUPING(DATEPART(QUARTER, OrderDate)) AS IsSubtotalRow       -- 1 means this row is a rolled-up row
FROM    dbo.Orders
WHERE   OrderStatus <> 'Cancelled'
GROUP BY ROLLUP (YEAR(OrderDate), DATEPART(QUARTER, OrderDate))
ORDER BY SalesYear, SalesQuarter;
-- EXPECTED OUTPUT: 6 rows. Q1 131952.50 | Q2 131427.35 | Q3 39983.30 | Q4 170571.40 | 2026 subtotal 473934.55 | grand total 473934.55


-- TOPIC: CUBE  (all combinations of subtotals)
-- SYNTAX: GROUP BY CUBE (a, b) -> (a,b), (a), (b), ()
SELECT  OrderStatus,
        IIF(CouponID IS NULL, 'No coupon', 'Coupon used') AS CouponUse,
        COUNT(*) AS Orders
FROM    dbo.Orders
GROUP BY CUBE (OrderStatus, IIF(CouponID IS NULL, 'No coupon', 'Coupon used'));
-- EXPECTED OUTPUT: detail rows + subtotal per status + subtotal per coupon use + one grand total row (28 orders). NULL = "all".


-- TOPIC: GROUPING SETS  (choose exactly which groupings you want)
SELECT  OrderStatus, ShippingCity, COUNT(*) AS Orders, SUM(TotalAmount) AS Amount
FROM    dbo.Orders
GROUP BY GROUPING SETS ( (OrderStatus), (ShippingCity), () );
-- EXPECTED OUTPUT: one block per status (6 statuses), one block per city, and a grand-total row (COUNT 28).


-- TOPIC: PIVOT  (rows -> columns)
-- WHAT? Turns the distinct values of one column into column headings. REAL USE: cross-tab reports.
SELECT  PaymentMethod, [Success], [Refunded], [Pending], [Failed]
FROM   (SELECT PaymentMethod, PaymentStatus, PaymentID FROM dbo.Payments) AS src
PIVOT  (COUNT(PaymentID) FOR PaymentStatus IN ([Success], [Refunded], [Pending], [Failed])) AS pvt;
-- EXPECTED OUTPUT: Card 5/0/0/0 | UPI 5/1/0/0 | NetBanking 5/0/0/0 | COD 5/0/0/0 | Wallet 3/1/0/0

-- TOPIC: UNPIVOT  (columns -> rows)
SELECT  ProductID, PriceType, Amount
FROM    (SELECT ProductID, UnitPrice, CostPrice FROM dbo.Products WHERE ProductID <= 2) AS p
UNPIVOT (Amount FOR PriceType IN (UnitPrice, CostPrice)) AS u;
-- EXPECTED OUTPUT: 4 rows: (1,UnitPrice,24999) (1,CostPrice,19500) (2,UnitPrice,38999) (2,CostPrice,31000)

-- =====================================================================
--  CTE  (Common Table Expression)
-- =====================================================================
-- TOPIC: SIMPLE CTE + CTE WITH AGGREGATES
;WITH CustomerSpend AS
(
    SELECT  CustomerID, COUNT(*) AS Orders, SUM(TotalAmount) AS TotalSpent
    FROM    dbo.Orders
    WHERE   OrderStatus <> 'Cancelled'
    GROUP BY CustomerID
)
SELECT TOP (3) CustomerID, Orders, TotalSpent
FROM   CustomerSpend
ORDER BY TotalSpent DESC;
-- EXPECTED OUTPUT: 1000 (3 orders, 95792.20), 1002 (2, 91496.00), 1009 (2, 64995.00)


-- TOPIC: MULTIPLE CTEs + CTE WITH JOINS  (separate CTEs with a comma, later ones can use earlier ones)
;WITH Sales AS
(
    SELECT od.ProductID, SUM(od.Quantity) AS UnitsSold, SUM(od.LineTotal) AS Revenue
    FROM   dbo.OrderDetails od
    JOIN   dbo.Orders o ON o.OrderID = od.OrderID
    WHERE  o.OrderStatus <> 'Cancelled'
    GROUP BY od.ProductID
),
Rated AS
(
    SELECT ProductID, AVG(CAST(Rating AS DECIMAL(4,2))) AS AvgRating, COUNT(*) AS Reviews
    FROM   dbo.Reviews GROUP BY ProductID
)
SELECT  p.ProductName, s.UnitsSold, s.Revenue, r.AvgRating, r.Reviews
FROM    dbo.Products p
JOIN    Sales s       ON s.ProductID = p.ProductID
LEFT JOIN Rated r     ON r.ProductID = p.ProductID
ORDER BY s.Revenue DESC;
-- EXPECTED OUTPUT: 23 rows (product 24 never sold). Top revenue: UltraBook Pro 14 (149998.00, 2 units, avg rating 5.00).


-- TOPIC: RECURSIVE CTE
-- WHAT?   A CTE that refers to itself: an ANCHOR query (starting rows) UNION ALL a RECURSIVE query (next level).
-- WHY?    Hierarchies: org charts, category trees, bill of materials. Default limit 100 levels (OPTION MAXRECURSION n).
-- COMMON MISTAKES: no stopping condition (infinite loop -> error 530).
-- (a) Employee hierarchy
;WITH OrgChart AS
(
    SELECT EmployeeID, FirstName, ManagerID, 0 AS Level,
           CAST(FirstName AS NVARCHAR(400)) AS ReportingPath
    FROM   dbo.Employees WHERE ManagerID IS NULL                         -- ANCHOR: the top boss
    UNION ALL
    SELECT e.EmployeeID, e.FirstName, e.ManagerID, o.Level + 1,
           CAST(o.ReportingPath + N' > ' + e.FirstName AS NVARCHAR(400))
    FROM   dbo.Employees e
    JOIN   OrgChart o ON e.ManagerID = o.EmployeeID                       -- RECURSIVE part
)
SELECT EmployeeID, FirstName, Level, ReportingPath FROM OrgChart ORDER BY ReportingPath;
-- EXPECTED OUTPUT: 8 rows. Level 0: Ramesh. Level 1: Anita, Meera, Sunita. Level 2: Kiran (under Anita), Arjun/Priya/Vikram (under Sunita).

-- (b) Category tree
;WITH CatTree AS
(
    SELECT CategoryID, CategoryName, ParentCategoryID, 0 AS Depth, CAST(CategoryName AS NVARCHAR(400)) AS FullPath
    FROM   dbo.Categories WHERE ParentCategoryID IS NULL
    UNION ALL
    SELECT c.CategoryID, c.CategoryName, c.ParentCategoryID, t.Depth + 1, CAST(t.FullPath + N' / ' + c.CategoryName AS NVARCHAR(400))
    FROM   dbo.Categories c JOIN CatTree t ON c.ParentCategoryID = t.CategoryID
)
SELECT CategoryID, FullPath, Depth FROM CatTree ORDER BY FullPath;
-- EXPECTED OUTPUT: 12 rows, e.g. "Electronics", "Electronics / Audio", "Electronics / Laptops", "Electronics / Mobiles"...

-- (c) Number generator (no helper table needed)
;WITH Numbers AS
(
    SELECT 1 AS n UNION ALL SELECT n + 1 FROM Numbers WHERE n < 10
)
SELECT n FROM Numbers;        -- EXPECTED OUTPUT: 1 to 10
GO

-- TOPIC: CTE vs SUBQUERY vs TEMP TABLE  - the same job three ways: "products above the overall average price"
-- 1) Subquery
SELECT ProductName FROM dbo.Products WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM dbo.Products);
-- 2) CTE
;WITH Avg_ AS (SELECT AVG(UnitPrice) AS AvgPrice FROM dbo.Products)
SELECT p.ProductName FROM dbo.Products p CROSS JOIN Avg_ a WHERE p.UnitPrice > a.AvgPrice;
-- 3) Temp table (see next topic)
SELECT AVG(UnitPrice) AS AvgPrice INTO #AvgTemp FROM dbo.Products;
SELECT p.ProductName FROM dbo.Products p CROSS JOIN #AvgTemp a WHERE p.UnitPrice > a.AvgPrice;
DROP TABLE #AvgTemp;
-- EXPECTED OUTPUT (all three): the same 5 products.

-- =====================================================================
--  TEMPORARY TABLES
-- =====================================================================
-- Local temporary table: create, insert, update, read
CREATE TABLE #TopCustomers
(
    CustomerID INT PRIMARY KEY,
    FullName   NVARCHAR(150),
    TotalSpent DECIMAL(12,2),
    Tier       VARCHAR(10) NULL
);

INSERT INTO #TopCustomers (CustomerID, FullName, TotalSpent)
SELECT c.CustomerID, c.FirstName + N' ' + c.LastName, SUM(o.TotalAmount)
FROM   dbo.Customers c JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
WHERE  o.OrderStatus <> 'Cancelled'
GROUP BY c.CustomerID, c.FirstName, c.LastName;

 select * from #TopCustomers;

UPDATE #TopCustomers
SET    Tier = CASE WHEN TotalSpent >= 60000 THEN 'Gold' WHEN TotalSpent >= 30000 THEN 'Silver' ELSE 'Bronze' END;

SELECT Tier, COUNT(*) AS Customers FROM #TopCustomers GROUP BY Tier ORDER BY Tier;
-- EXPECTED OUTPUT: Bronze 12 | Gold 3 | Silver 3
--   (Gold: Aarav, Rohan, Kavya; Silver: Ishita 41998, Lakshmi 33998, Harsh 32798.40; everyone else is Bronze)

-- NOTE: the table #TopCustomers is still alive in this SSMS window (same session) - only GO ended the batch.
SELECT TOP (3) * FROM #TopCustomers ORDER BY TotalSpent DESC;
DROP TABLE #TopCustomers;


-- Global temporary table (two hash signs). Another query window could read it too.
CREATE TABLE ##SharedNumbers (N INT);
INSERT INTO ##SharedNumbers VALUES (1), (2), (3);
SELECT * FROM ##SharedNumbers;          -- EXPECTED OUTPUT: 3 rows
DROP TABLE ##SharedNumbers;


-- Table variable
DECLARE @LowStock TABLE (ProductID INT, QuantityOnHand INT);
INSERT INTO @LowStock
SELECT ProductID, QuantityOnHand FROM dbo.Inventory WHERE QuantityOnHand <= ReorderLevel;
UPDATE @LowStock SET QuantityOnHand = QuantityOnHand + 100;     -- works exactly like a table
SELECT COUNT(*) AS LowStockProducts FROM @LowStock;             -- EXPECTED OUTPUT: 5 (products 3, 13, 19, 22, 24)
-- The variable vanishes when the batch ends (at the next GO).


-- Demonstrate the ROLLBACK difference between #temp and @table variable
CREATE TABLE #t (x INT);
DECLARE @v TABLE (x INT);
BEGIN TRANSACTION;
    INSERT INTO #t VALUES (1);
    INSERT INTO @v VALUES (1);
ROLLBACK TRANSACTION;
SELECT (SELECT COUNT(*) FROM #t) AS TempTableRows, (SELECT COUNT(*) FROM @v) AS TableVariableRows;
-- EXPECTED OUTPUT: TempTableRows 0 | TableVariableRows 1  (the table variable ignores ROLLBACK)
DROP TABLE #t;


-- =====================================================================
--  WINDOW FUNCTIONS
-- =====================================================================
-- TOPIC: ROW_NUMBER, RANK, DENSE_RANK  on employee salaries (note the tie: Arjun and Priya earn 60000)
SELECT  FirstName, Salary,
        ROW_NUMBER() OVER (ORDER BY Salary DESC) AS RowNo,       -- always unique: 1,2,3,4,5...
        RANK()       OVER (ORDER BY Salary DESC) AS Rnk,         -- ties share a rank, then a GAP: 1,2,3,4,4,6
        DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseRnk     -- ties share a rank, NO gap: 1,2,3,4,4,5
FROM    dbo.Employees
ORDER BY Salary DESC, FirstName;
-- EXPECTED OUTPUT: Ramesh 200000 (1,1,1) | Sunita 120000 (2,2,2) | Anita 90000 (3,3,3) | Arjun 60000 (4,4,4) |
--                  Priya 60000 (5,4,4) | Vikram 58000 (6,6,5) | Meera 40000 (7,7,6) | Kiran 35000 (8,8,7)


-- TOPIC: PARTITION BY  - first order of every customer (ROW_NUMBER per partition)
;WITH Ranked AS
(
    SELECT CustomerID, OrderID, OrderDate, TotalAmount,
           ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY OrderDate) AS rn
    FROM   dbo.Orders
)
SELECT CustomerID, OrderID, OrderDate, TotalAmount FROM Ranked WHERE rn = 1 ORDER BY CustomerID;
-- EXPECTED OUTPUT: 19 rows (each customer's first order). Customer 1000 -> order 5000.


-- TOPIC: Top N per group - the 2 most expensive products in each category
;WITH P AS
(
    SELECT CategoryID, ProductName, UnitPrice,
           DENSE_RANK() OVER (PARTITION BY CategoryID ORDER BY UnitPrice DESC) AS PriceRank
    FROM   dbo.Products
)
SELECT CategoryID, ProductName, UnitPrice, PriceRank FROM P WHERE PriceRank <= 2 ORDER BY CategoryID, PriceRank;


-- TOPIC: NTILE(n)  - split rows into n equal buckets (quartiles, deciles)
;WITH Spend AS
(
    SELECT CustomerID, SUM(TotalAmount) AS TotalSpent FROM dbo.Orders WHERE OrderStatus <> 'Cancelled' GROUP BY CustomerID
)
SELECT CustomerID, TotalSpent, NTILE(4) OVER (ORDER BY TotalSpent DESC) AS Quartile
FROM   Spend ORDER BY TotalSpent DESC;
-- EXPECTED OUTPUT: 18 customers split 5/5/4/4 into quartiles 1..4 (the first buckets get the extra rows).


-- TOPIC: LAG, LEAD  - compare with the previous / next row  (month-over-month growth)
;WITH Monthly AS
(
    SELECT DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MonthStart, SUM(TotalAmount) AS Sales
    FROM   dbo.Orders WHERE OrderStatus <> 'Cancelled'
    GROUP BY DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1)
)
SELECT  MonthStart, Sales,
        LAG(Sales)  OVER (ORDER BY MonthStart)             AS PreviousMonth,   -- NULL for the first month
        LEAD(Sales) OVER (ORDER BY MonthStart)             AS NextMonth,
        CAST((Sales - LAG(Sales) OVER (ORDER BY MonthStart)) * 100.0
             / NULLIF(LAG(Sales) OVER (ORDER BY MonthStart), 0) AS DECIMAL(8,2)) AS GrowthPercent
FROM    Monthly
ORDER BY MonthStart;
-- EXPECTED OUTPUT: 12 rows. Jan 35962.40 | Feb 87495.00 | Mar 8495.10 | Apr 46766.20 | May 19996.00 | Jun 64665.15 |
--                  Jul 14491.00 | Aug 12597.30 | Sep 12895.00 | Oct 105295.60 | Nov 55569.60 | Dec 9706.20


-- TOPIC: RUNNING TOTAL and MOVING AVERAGE  (frame clause)
--   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW  = from the first row up to this row  (running total)
--   ROWS BETWEEN 2 PRECEDING AND CURRENT ROW          = this row and the 2 before it       (3-month moving average)
;WITH Monthly AS
(
    SELECT DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MonthStart, SUM(TotalAmount) AS Sales
    FROM   dbo.Orders WHERE OrderStatus <> 'Cancelled'
    GROUP BY DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1)
)
SELECT  MonthStart, Sales,
        SUM(Sales) OVER (ORDER BY MonthStart ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RunningTotal,
        CAST(AVG(Sales) OVER (ORDER BY MonthStart ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS DECIMAL(12,2)) AS MovingAvg3M
FROM    Monthly
ORDER BY MonthStart;
-- EXPECTED OUTPUT: RunningTotal ends at 473934.55 in December. MovingAvg3M for March = (35962.40+87495.00+8495.10)/3 = 43984.17.


-- TOPIC: FIRST_VALUE, LAST_VALUE
-- LAST_VALUE needs the full frame, otherwise it returns the current row (the default frame ends at CURRENT ROW).
SELECT  CategoryID, ProductName, UnitPrice,
        FIRST_VALUE(ProductName) OVER (PARTITION BY CategoryID ORDER BY UnitPrice
                                       ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS CheapestInCategory,
        LAST_VALUE(ProductName)  OVER (PARTITION BY CategoryID ORDER BY UnitPrice
                                       ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS CostliestInCategory
FROM    dbo.Products
ORDER BY CategoryID, UnitPrice;


-- TOPIC: Aggregate window functions  - each order next to its customer's total and share
SELECT  OrderID, CustomerID, TotalAmount,
        SUM(TotalAmount) OVER (PARTITION BY CustomerID)                          AS CustomerTotal,
        CAST(TotalAmount * 100.0 / SUM(TotalAmount) OVER (PARTITION BY CustomerID) AS DECIMAL(5,2)) AS PctOfCustomerTotal
FROM    dbo.Orders
WHERE   OrderStatus <> 'Cancelled' AND CustomerID IN (1000, 1002)
ORDER BY CustomerID, OrderID;
-- EXPECTED OUTPUT: 5 rows. Customer 1000: orders 5000 (34.45%), 5005 (2.92%), 5019 (62.63%).

-- =====================================================================
--  VIEWS
-- =====================================================================
SET NOCOUNT ON;

-- VIEW 1: views with JOINS  - customer + order information
CREATE VIEW rpt.vw_CustomerOrders
AS
SELECT  o.OrderID,
        o.OrderDate,
        o.OrderStatus,
        c.CustomerID,
        c.FirstName + N' ' + c.LastName AS CustomerName,
        c.City,
        o.SubTotal, o.DiscountAmount, o.TotalAmount
FROM    dbo.Orders    o
JOIN    dbo.Customers c ON c.CustomerID = o.CustomerID;

SELECT TOP (5) * FROM rpt.vw_CustomerOrders ORDER BY OrderID;
-- EXPECTED OUTPUT: 5 rows (orders 5000..5004) with CustomerName filled. The full view returns 28 rows.


-- VIEW 2: product catalog (products + category + supplier + stock)
CREATE VIEW rpt.vw_ProductCatalog
AS
SELECT  p.ProductID, p.SKU, p.ProductName,
        cat.CategoryName, s.SupplierName,
        p.UnitPrice, p.CostPrice,
        p.UnitPrice - p.CostPrice AS ProfitPerUnit,
        i.QuantityOnHand, i.ReorderLevel,
        CASE WHEN i.QuantityOnHand = 0 THEN 'Out of stock'
             WHEN i.QuantityOnHand <= i.ReorderLevel THEN 'Low stock'
             ELSE 'In stock' END AS StockStatus,
        p.IsActive
FROM    dbo.Products   p
JOIN    dbo.Categories cat ON cat.CategoryID = p.CategoryID
JOIN    dbo.Suppliers  s   ON s.SupplierID   = p.SupplierID
JOIN    dbo.Inventory  i   ON i.ProductID    = p.ProductID;

SELECT StockStatus, COUNT(*) AS Products FROM rpt.vw_ProductCatalog GROUP BY StockStatus ORDER BY StockStatus;
-- EXPECTED OUTPUT: In stock 19 | Low stock 4 | Out of stock 1   (24 products in total)


-- VIEW 3: view with AGGREGATES  - sales by category (cancelled orders excluded)
CREATE VIEW rpt.vw_CategorySales
AS
SELECT  cat.CategoryID,
        cat.CategoryName,
        SUM(od.Quantity)  AS UnitsSold,
        SUM(od.LineTotal) AS GrossRevenue,
        SUM(od.Quantity * (od.UnitPrice - p.CostPrice)) AS GrossProfit
FROM    dbo.OrderDetails od
JOIN    dbo.Orders       o   ON o.OrderID    = od.OrderID
JOIN    dbo.Products     p   ON p.ProductID  = od.ProductID
JOIN    dbo.Categories   cat ON cat.CategoryID = p.CategoryID
WHERE   o.OrderStatus <> 'Cancelled'
GROUP BY cat.CategoryID, cat.CategoryName;

SELECT * FROM rpt.vw_CategorySales ORDER BY GrossRevenue DESC;
-- EXPECTED OUTPUT: 10 rows (categories that have sold products). Laptops lead: 3 units | GrossRevenue 202997.00 | GrossProfit 35997.00
--                  (2 UltraBooks + 1 WorkBook). Mobiles are second: 4 units | 127996.00.


-- VIEW 4: ALTER VIEW  (change the definition, keep permissions)  and  DROP VIEW
CREATE VIEW rpt.vw_ActiveProducts
AS
SELECT ProductID, ProductName, UnitPrice, IsActive FROM dbo.Products WHERE IsActive = 1;

ALTER VIEW rpt.vw_ActiveProducts
AS
SELECT ProductID, ProductName, SKU, UnitPrice, CategoryID, IsActive    -- added SKU and CategoryID
FROM   dbo.Products
WHERE  IsActive = 1
WITH CHECK OPTION;       -- rows changed through the view must still satisfy WHERE IsActive = 1

-- WITH CHECK OPTION demonstration (blocked update):
BEGIN TRY
    UPDATE rpt.vw_ActiveProducts SET IsActive = 0 WHERE ProductID = 1;   -- would make the row disappear from the view
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;           -- EXPECTED OUTPUT: 550 "attempted insert or update failed because the target view ... WITH CHECK OPTION"
END CATCH;

-- DROP VIEW demo using a throw-away view:
CREATE VIEW rpt.vw_TempDemo AS SELECT 1 AS Dummy;

DROP VIEW rpt.vw_TempDemo;

-- (DROP VIEW IF EXISTS rpt.vw_Name;  works in SQL Server 2016+)

-- VIEW 5: INDEXED VIEW + SCHEMABINDING

CREATE VIEW rpt.vw_ProductSalesIndexed
WITH SCHEMABINDING
AS
SELECT  od.ProductID,
        COUNT_BIG(*)                AS OrderLines,
        SUM(od.Quantity)            AS TotalUnits,
        SUM(od.Quantity * od.UnitPrice) AS TotalRevenue
FROM    dbo.OrderDetails od
GROUP BY od.ProductID;

CREATE UNIQUE CLUSTERED INDEX IX_vw_ProductSalesIndexed ON rpt.vw_ProductSalesIndexed (ProductID);

SELECT ProductID, OrderLines, TotalUnits, TotalRevenue
FROM   rpt.vw_ProductSalesIndexed WITH (NOEXPAND)        -- NOEXPAND = read the stored index, do not expand the query
ORDER BY TotalRevenue DESC;
-- EXPECTED OUTPUT: 23 rows (product 24 never sold). Top row: ProductID 3 | 2 lines | 2 units | 149998.00
--                  (this view includes cancelled orders - it counts every order line).

--to check all available views
SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ViewName,
    create_date AS CreatedDate,
    modify_date AS ModifiedDate
FROM sys.views
WHERE SCHEMA_NAME(schema_id) = 'rpt'
ORDER BY name;

-- =====================================================================
--  STORED PROCEDURES
-- =====================================================================
-- PROC 1: CUSTOMER REGISTRATION  (input params, default params, OUTPUT param, IF ... THROW)
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_RegisterCustomer
    @FirstName  NVARCHAR(60),
    @LastName   NVARCHAR(60),
    @Email      NVARCHAR(150),
    @Phone      VARCHAR(20)   = NULL,      -- DEFAULT PARAMETERS: optional when calling
    @City       NVARCHAR(80)  = NULL,
    @State      NVARCHAR(80)  = NULL,
    @DateOfBirth DATE         = NULL,
    @CustomerID INT           OUTPUT       -- OUTPUT PARAMETER: value is sent back to the caller
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @FirstName IS NULL OR LTRIM(RTRIM(@FirstName)) = N'' OR @Email IS NULL OR @Email NOT LIKE N'%_@_%._%'
            THROW 50010, 'First name and a valid e-mail address are required.', 1;
        IF EXISTS (SELECT 1 FROM dbo.Customers WHERE Email = @Email)
            THROW 50011, 'A customer with this e-mail already exists.', 1;

        INSERT INTO dbo.Customers (FirstName, LastName, Email, Phone, City, State, DateOfBirth)
        VALUES (LTRIM(RTRIM(@FirstName)), LTRIM(RTRIM(@LastName)), LOWER(LTRIM(RTRIM(@Email))), @Phone, @City, @State, @DateOfBirth);

        SET @CustomerID = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        SET @CustomerID = NULL;
        THROW;      -- re-throw the original error to the caller
    END CATCH
END;


-- Demo (rolled back so sample data is unchanged):
BEGIN TRANSACTION;
    DECLARE @NewCust INT;
    EXEC dbo.usp_RegisterCustomer @FirstName = N'Test', @LastName = N'User', @Email = N'test.user@mail.example',
                                  @City = N'Hyderabad', @State = N'Telangana', @CustomerID = @NewCust OUTPUT;
    SELECT @NewCust AS NewCustomerID, FirstName, LastName, Country, CreditLimit
    FROM   dbo.Customers WHERE CustomerID = @NewCust;
    -- EXPECTED OUTPUT: a new CustomerID (1020 or higher), Test | User | India | 50000.00 (defaults applied)
ROLLBACK TRANSACTION;

-- Duplicate e-mail test (error expected):
BEGIN TRY
    DECLARE @x INT;
    EXEC dbo.usp_RegisterCustomer @FirstName = N'Dup', @LastName = N'Test', @Email = N'aarav.sharma@mail.example', @CustomerID = @x OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;    -- EXPECTED OUTPUT: 50011 | A customer with this e-mail already exists.
END CATCH;


-- ---------------------------------------------------------------------
-- PROC 2: PRODUCT REGISTRATION  (multiple parameters + transaction: product row AND inventory row together)
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_RegisterProduct
    @ProductName  NVARCHAR(150),
    @SKU          VARCHAR(30),
    @CategoryID   INT,
    @SupplierID   INT,
    @UnitPrice    DECIMAL(12,2),
    @CostPrice    DECIMAL(12,2),
    @InitialStock INT = 0,
    @ReorderLevel INT = 10,
    @ProductID    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @OwnTran BIT = 0;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Categories WHERE CategoryID = @CategoryID AND IsActive = 1)
            THROW 50020, 'Category does not exist or is inactive.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Suppliers WHERE SupplierID = @SupplierID AND IsActive = 1)
            THROW 50021, 'Supplier does not exist or is inactive.', 1;
        IF EXISTS (SELECT 1 FROM dbo.Products WHERE SKU = @SKU)
            THROW 50022, 'SKU already exists.', 1;
        IF @UnitPrice < @CostPrice
            THROW 50023, 'Selling price is below cost price.', 1;

        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END      -- own-transaction pattern

        INSERT INTO dbo.Products (ProductName, SKU, CategoryID, SupplierID, UnitPrice, CostPrice)
        VALUES (@ProductName, @SKU, @CategoryID, @SupplierID, @UnitPrice, @CostPrice);
        SET @ProductID = SCOPE_IDENTITY();

        INSERT INTO dbo.Inventory (ProductID, QuantityOnHand, ReorderLevel)
        VALUES (@ProductID, @InitialStock, @ReorderLevel);

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        SET @ProductID = NULL;
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


BEGIN TRANSACTION;
    DECLARE @NewProd INT;
    EXEC dbo.usp_RegisterProduct @ProductName = N'Demo Gadget', @SKU = 'DEM-001', @CategoryID = 1, @SupplierID = 1,
                                 @UnitPrice = 999, @CostPrice = 600, @InitialStock = 25, @ProductID = @NewProd OUTPUT;
    SELECT p.ProductID, p.ProductName, i.QuantityOnHand, i.ReorderLevel
    FROM   dbo.Products p JOIN dbo.Inventory i ON i.ProductID = p.ProductID WHERE p.ProductID = @NewProd;
    -- EXPECTED OUTPUT: ProductID 25 (or higher) | Demo Gadget | 25 | 10
ROLLBACK TRANSACTION;


-- ---------------------------------------------------------------------
-- PROC 3: PRODUCT CATEGORY MANAGEMENT  (IF ... ELSE IF branching by @Action)
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_ManageCategory
    @Action           VARCHAR(10),            -- 'ADD', 'RENAME' or 'DEACTIVATE'
    @CategoryID       INT           = NULL,
    @CategoryName     NVARCHAR(100) = NULL,
    @ParentCategoryID INT           = NULL,
    @NewCategoryID    INT           = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF @Action = 'ADD'
        BEGIN
            IF @CategoryName IS NULL THROW 50030, 'Category name is required.', 1;
            INSERT INTO dbo.Categories (CategoryName, ParentCategoryID) VALUES (@CategoryName, @ParentCategoryID);
            SET @NewCategoryID = SCOPE_IDENTITY();
        END
        ELSE IF @Action = 'RENAME'
        BEGIN
            UPDATE dbo.Categories SET CategoryName = @CategoryName WHERE CategoryID = @CategoryID;
            IF @@ROWCOUNT = 0 THROW 50031, 'Category not found.', 1;
        END
        ELSE IF @Action = 'DEACTIVATE'
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.Products WHERE CategoryID = @CategoryID AND IsActive = 1)
                THROW 50032, 'Cannot deactivate a category that still has active products.', 1;
            UPDATE dbo.Categories SET IsActive = 0 WHERE CategoryID = @CategoryID;
            IF @@ROWCOUNT = 0 THROW 50031, 'Category not found.', 1;
        END
        ELSE
            THROW 50033, 'Unknown action. Use ADD, RENAME or DEACTIVATE.', 1;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;


BEGIN TRANSACTION;
    DECLARE @NewCat INT;
    EXEC dbo.usp_ManageCategory @Action = 'ADD', @CategoryName = N'Toys', @NewCategoryID = @NewCat OUTPUT;
    EXEC dbo.usp_ManageCategory @Action = 'RENAME', @CategoryID = @NewCat, @CategoryName = N'Toys & Games';
    EXEC dbo.usp_ManageCategory @Action = 'DEACTIVATE', @CategoryID = @NewCat;
    SELECT CategoryID, CategoryName, IsActive FROM dbo.Categories WHERE CategoryID = @NewCat;   -- EXPECTED OUTPUT: new id | Toys & Games | 0
ROLLBACK TRANSACTION;


-- ---------------------------------------------------------------------
-- PROC 4: INVENTORY MANAGEMENT  (stock in / stock out with validation and audit record)
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_AdjustInventory
    @ProductID      INT,
    @QuantityChange INT,                      -- positive = stock received, negative = stock removed
    @Reason         NVARCHAR(100) = N'Manual adjustment'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @Old INT;
        IF @QuantityChange = 0 THROW 50040, 'Quantity change cannot be zero.', 1;

        SELECT @Old = QuantityOnHand FROM dbo.Inventory WITH (UPDLOCK) WHERE ProductID = @ProductID;
        IF @Old IS NULL THROW 50041, 'Product has no inventory record.', 1;
        IF @Old + @QuantityChange < 0 THROW 50042, 'Adjustment would make stock negative.', 1;

        UPDATE dbo.Inventory
        SET    QuantityOnHand = QuantityOnHand + @QuantityChange, LastUpdated = SYSDATETIME()
        WHERE  ProductID = @ProductID;

        INSERT INTO dbo.AuditLog (TableName, Operation, RecordKey, OldValue, NewValue)
        VALUES (N'Inventory', 'STOCK', CAST(@ProductID AS VARCHAR(50)),
                CONCAT(N'Qty=', @Old), CONCAT(N'Qty=', @Old + @QuantityChange, N'; ', @Reason));
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;


BEGIN TRANSACTION;
    EXEC dbo.usp_AdjustInventory @ProductID = 3, @QuantityChange = 20, @Reason = N'Supplier delivery';
    SELECT ProductID, QuantityOnHand FROM dbo.Inventory WHERE ProductID = 3;        -- EXPECTED OUTPUT: 3 | 24   (was 4)
    SELECT TOP (1) TableName, Operation, OldValue, NewValue FROM dbo.AuditLog ORDER BY AuditID DESC;   -- Inventory | STOCK | Qty=4 | Qty=24; Supplier delivery
ROLLBACK TRANSACTION;


-- ---------------------------------------------------------------------
-- TABLE TYPE for passing MANY products in one call (Table-Valued Parameter)
-- ---------------------------------------------------------------------
-- WHAT? A user-defined table type lets an application send a whole list (cart items) to a procedure in one call.
-- The PRIMARY KEY on ProductID also prevents the same product appearing twice in one order.
CREATE TYPE dbo.OrderItemType AS TABLE
(
    ProductID INT NOT NULL PRIMARY KEY,
    Quantity  INT NOT NULL CHECK (Quantity > 0)
);


-- ---------------------------------------------------------------------
-- PROC 5: CUSTOMER ORDER PLACEMENT  (multiple products, stock deduction, coupon, transaction, error handling)
-- ---------------------------------------------------------------------
-- STEPS:  1 validate customer, items, coupon  2 BEGIN TRAN  3 lock + check stock  4 insert order header
--         5 insert order lines (price taken from Products, never from the caller)  6 deduct stock
--         7 calculate totals  8 COMMIT   (any error -> everything rolls back)
CREATE PROCEDURE dbo.usp_PlaceOrder
    @CustomerID   INT,
    @Items        dbo.OrderItemType READONLY,       -- table-valued parameters must be READONLY
    @CouponCode   VARCHAR(20)   = NULL,
    @EmployeeID   INT           = NULL,
    @ShippingCity NVARCHAR(80)  = NULL,
    @OrderID      INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @OwnTran BIT = 0, @CouponID INT = NULL, @Pct DECIMAL(5,2) = 0,
            @Sub DECIMAL(12,2), @Disc DECIMAL(12,2);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerID = @CustomerID AND IsActive = 1)
            THROW 50001, 'Customer not found or inactive.', 1;
        IF NOT EXISTS (SELECT 1 FROM @Items)
            THROW 50002, 'An order must contain at least one item.', 1;

        IF @CouponCode IS NOT NULL
        BEGIN
            SELECT @CouponID = CouponID, @Pct = DiscountPercent
            FROM   dbo.Coupons
            WHERE  CouponCode = @CouponCode AND IsActive = 1
              AND  CAST(SYSDATETIME() AS DATE) BETWEEN ValidFrom AND ValidTo;
            IF @CouponID IS NULL THROW 50003, 'Coupon is invalid or expired.', 1;
        END

        IF EXISTS (SELECT 1 FROM @Items it LEFT JOIN dbo.Products p ON p.ProductID = it.ProductID
                   WHERE p.ProductID IS NULL OR p.IsActive = 0)
            THROW 50004, 'One or more products do not exist or are discontinued.', 1;

        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        -- Lock the inventory rows we are about to change, then verify stock (prevents two buyers taking the last item)
        IF EXISTS (SELECT 1
                   FROM   @Items it
                   JOIN   dbo.Inventory i WITH (UPDLOCK, HOLDLOCK) ON i.ProductID = it.ProductID
                   WHERE  i.QuantityOnHand < it.Quantity)
            THROW 50005, 'Insufficient stock for one or more products.', 1;

        INSERT INTO dbo.Orders (CustomerID, EmployeeID, CouponID, OrderStatus, ShippingCity)
        SELECT @CustomerID, @EmployeeID, @CouponID, 'Pending', ISNULL(@ShippingCity, c.City)
        FROM   dbo.Customers c WHERE c.CustomerID = @CustomerID;
        SET @OrderID = SCOPE_IDENTITY();

        INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity, UnitPrice)
        SELECT @OrderID, it.ProductID, it.Quantity, p.UnitPrice
        FROM   @Items it JOIN dbo.Products p ON p.ProductID = it.ProductID;

        UPDATE i
        SET    i.QuantityOnHand = i.QuantityOnHand - it.Quantity, i.LastUpdated = SYSDATETIME()
        FROM   dbo.Inventory i JOIN @Items it ON it.ProductID = i.ProductID;      -- STOCK DEDUCTION

        SELECT @Sub = SUM(LineTotal) FROM dbo.OrderDetails WHERE OrderID = @OrderID;
        SET @Disc = ROUND(@Sub * @Pct / 100.0, 2);
        UPDATE dbo.Orders SET SubTotal = @Sub, DiscountAmount = @Disc, TotalAmount = @Sub - @Disc WHERE OrderID = @OrderID;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        SET @OrderID = NULL;
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


-- ---------------------------------------------------------------------
-- PROC 6: PAYMENT PROCESSING SIMULATION
-- ---------------------------------------------------------------------
-- No real bank is called. @SimulateFailure = 1 pretends the bank declined the payment.
-- Returns 0 = success, 1 = payment failed (order stays Pending so the customer can retry).
CREATE PROCEDURE dbo.usp_ProcessPayment
    @OrderID         INT,
    @PaymentMethod   VARCHAR(20),
    @SimulateFailure BIT = 0,
    @PaymentID       INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @OwnTran BIT = 0, @Amount DECIMAL(12,2), @Status VARCHAR(20), @Ref VARCHAR(40);
    BEGIN TRY
        SELECT @Amount = TotalAmount, @Status = OrderStatus FROM dbo.Orders WITH (UPDLOCK) WHERE OrderID = @OrderID;
        IF @Status IS NULL         THROW 50050, 'Order not found.', 1;
        IF @Status <> 'Pending'    THROW 50051, 'Only Pending orders can be paid.', 1;
        IF @Amount <= 0            THROW 50052, 'Order amount must be greater than zero.', 1;

        SET @Ref = 'TXN' + CAST(@OrderID AS VARCHAR(10)) + '-' + RIGHT(CONVERT(VARCHAR(36), NEWID()), 6);
        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        IF @SimulateFailure = 1
        BEGIN
            INSERT INTO dbo.Payments (OrderID, Amount, PaymentMethod, PaymentStatus, TransactionRef)
            VALUES (@OrderID, @Amount, @PaymentMethod, 'Failed', @Ref);
            SET @PaymentID = SCOPE_IDENTITY();
            IF @OwnTran = 1 COMMIT TRANSACTION;
            RETURN 1;
        END

        INSERT INTO dbo.Payments (OrderID, Amount, PaymentMethod, PaymentStatus, TransactionRef)
        VALUES (@OrderID, @Amount, @PaymentMethod, 'Success', @Ref);
        SET @PaymentID = SCOPE_IDENTITY();
        UPDATE dbo.Orders SET OrderStatus = 'Paid' WHERE OrderID = @OrderID;

        IF @OwnTran = 1 COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        SET @PaymentID = NULL;
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


-- ---------------------------------------------------------------------
-- PROC 7: ORDER CANCELLATION + STOCK RESTORATION
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_CancelOrder
    @OrderID INT,
    @Reason  NVARCHAR(200) = N'Cancelled by customer'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @OwnTran BIT = 0, @Status VARCHAR(20);
    BEGIN TRY
        SELECT @Status = OrderStatus FROM dbo.Orders WITH (UPDLOCK) WHERE OrderID = @OrderID;
        IF @Status IS NULL THROW 50060, 'Order not found.', 1;
        IF @Status NOT IN ('Pending', 'Paid') THROW 50061, 'Only Pending or Paid orders can be cancelled.', 1;

        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        UPDATE i                                                    -- STOCK RESTORATION
        SET    i.QuantityOnHand = i.QuantityOnHand + od.Quantity, i.LastUpdated = SYSDATETIME()
        FROM   dbo.Inventory i JOIN dbo.OrderDetails od ON od.ProductID = i.ProductID
        WHERE  od.OrderID = @OrderID;

        UPDATE dbo.Payments SET PaymentStatus = 'Refunded'          -- refund simulation
        WHERE  OrderID = @OrderID AND PaymentStatus = 'Success';

        DELETE FROM dbo.Shipments WHERE OrderID = @OrderID AND ShipmentStatus = 'Preparing';

        UPDATE dbo.Orders SET OrderStatus = 'Cancelled' WHERE OrderID = @OrderID;

        INSERT INTO dbo.AuditLog (TableName, Operation, RecordKey, OldValue, NewValue)
        VALUES (N'Orders', 'CANCEL', CAST(@OrderID AS VARCHAR(50)), @Status, @Reason);

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


-- ---------------------------------------------------------------------
-- PROC 8: SHIPMENT TRACKING  (creates the shipment if needed, moves its status, keeps the order status in sync)
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_UpdateShipment
    @OrderID   INT,
    @NewStatus VARCHAR(20),                 -- Preparing, InTransit, OutForDelivery, Delivered, Lost
    @Carrier   VARCHAR(40) = 'Delhivery'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @OwnTran BIT = 0, @OrderStatus VARCHAR(20);
    BEGIN TRY
        SELECT @OrderStatus = OrderStatus FROM dbo.Orders WITH (UPDLOCK) WHERE OrderID = @OrderID;
        IF @OrderStatus IS NULL THROW 50070, 'Order not found.', 1;
        IF @OrderStatus NOT IN ('Paid', 'Shipped', 'Delivered') THROW 50071, 'Only paid orders can be shipped.', 1;
        IF @NewStatus NOT IN ('Preparing', 'InTransit', 'OutForDelivery', 'Delivered', 'Lost') THROW 50072, 'Invalid shipment status.', 1;

        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        IF NOT EXISTS (SELECT 1 FROM dbo.Shipments WHERE OrderID = @OrderID)
            INSERT INTO dbo.Shipments (OrderID, TrackingNumber, Carrier, ShipmentStatus)
            VALUES (@OrderID, 'TRK' + CAST(@OrderID AS VARCHAR(10)) + 'IN', @Carrier, 'Preparing');

        UPDATE dbo.Shipments
        SET    ShipmentStatus = @NewStatus,
               ShippedDate    = CASE WHEN @NewStatus IN ('InTransit','OutForDelivery','Delivered') AND ShippedDate IS NULL
                                     THEN SYSDATETIME() ELSE ShippedDate END,
               DeliveredDate  = CASE WHEN @NewStatus = 'Delivered' THEN SYSDATETIME() ELSE DeliveredDate END
        WHERE  OrderID = @OrderID;

        UPDATE dbo.Orders
        SET    OrderStatus = CASE WHEN @NewStatus IN ('InTransit','OutForDelivery') THEN 'Shipped'
                                  WHEN @NewStatus = 'Delivered'                     THEN 'Delivered'
                                  ELSE OrderStatus END
        WHERE  OrderID = @OrderID;

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


-- ---------------------------------------------------------------------
-- PROC 9: PRODUCT RETURNS + PROC 10: REFUND PROCESSING SIMULATION
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_ProcessReturn
    @OrderID   INT,
    @ProductID INT,
    @Quantity  INT,
    @Reason    NVARCHAR(200) = NULL,
    @ReturnID  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @Bought INT, @AlreadyReturned INT, @Status VARCHAR(20);
        SELECT @Status = OrderStatus FROM dbo.Orders WHERE OrderID = @OrderID;
        IF @Status IS NULL          THROW 50080, 'Order not found.', 1;
        IF @Status <> 'Delivered'   THROW 50081, 'Only delivered orders can be returned.', 1;

        SELECT @Bought = Quantity FROM dbo.OrderDetails WHERE OrderID = @OrderID AND ProductID = @ProductID;
        IF @Bought IS NULL THROW 50082, 'This product is not part of the order.', 1;

        SELECT @AlreadyReturned = ISNULL(SUM(Quantity), 0)
        FROM   dbo.Returns WHERE OrderID = @OrderID AND ProductID = @ProductID AND ReturnStatus <> 'Rejected';
        IF @Quantity > @Bought - @AlreadyReturned THROW 50083, 'Return quantity is more than the quantity still returnable.', 1;

        INSERT INTO dbo.Returns (OrderID, ProductID, Quantity, Reason, ReturnStatus)
        VALUES (@OrderID, @ProductID, @Quantity, @Reason, 'Requested');
        SET @ReturnID = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        SET @ReturnID = NULL;
        THROW;
    END CATCH
END;


CREATE PROCEDURE dbo.usp_ApproveRefund
    @ReturnID INT,
    @Approve  BIT = 1                       -- 1 = approve and refund, 0 = reject
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @OwnTran BIT = 0, @OrderID INT, @ProductID INT, @Qty INT, @Status VARCHAR(20),
            @UnitPrice DECIMAL(12,2), @Sub DECIMAL(12,2), @Disc DECIMAL(12,2), @Refund DECIMAL(12,2), @Method VARCHAR(20);
    BEGIN TRY
        SELECT @OrderID = OrderID, @ProductID = ProductID, @Qty = Quantity, @Status = ReturnStatus
        FROM   dbo.Returns WITH (UPDLOCK) WHERE ReturnID = @ReturnID;
        IF @OrderID IS NULL THROW 50090, 'Return not found.', 1;
        IF @Status NOT IN ('Requested', 'Approved') THROW 50091, 'This return was already completed or rejected.', 1;

        IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @OwnTran = 1; END

        IF @Approve = 0
        BEGIN
            UPDATE dbo.Returns SET ReturnStatus = 'Rejected' WHERE ReturnID = @ReturnID;
        END
        ELSE
        BEGIN
            -- Refund = quantity x price paid, reduced by the order-level coupon discount share
            SELECT @UnitPrice = od.UnitPrice, @Sub = o.SubTotal, @Disc = o.DiscountAmount
            FROM   dbo.OrderDetails od JOIN dbo.Orders o ON o.OrderID = od.OrderID
            WHERE  od.OrderID = @OrderID AND od.ProductID = @ProductID;
            SET @Refund = ROUND(@Qty * @UnitPrice * (1 - @Disc / NULLIF(@Sub, 0)), 2);

            UPDATE dbo.Inventory                                           -- returned goods go back to stock
            SET    QuantityOnHand = QuantityOnHand + @Qty, LastUpdated = SYSDATETIME()
            WHERE  ProductID = @ProductID;

            SELECT TOP (1) @Method = PaymentMethod FROM dbo.Payments WHERE OrderID = @OrderID ORDER BY PaymentID;
            IF @Refund > 0
                INSERT INTO dbo.Payments (OrderID, Amount, PaymentMethod, PaymentStatus, TransactionRef)
                VALUES (@OrderID, @Refund, ISNULL(@Method, 'Card'), 'Refunded', 'RFD' + CAST(@ReturnID AS VARCHAR(10)));

            UPDATE dbo.Returns SET ReturnStatus = 'Refunded', RefundAmount = @Refund WHERE ReturnID = @ReturnID;

            -- If every unit of the order has now been refunded, mark the whole order Returned
            IF NOT EXISTS (SELECT 1
                           FROM   dbo.OrderDetails od
                           WHERE  od.OrderID = @OrderID
                             AND  od.Quantity > (SELECT ISNULL(SUM(r.Quantity), 0) FROM dbo.Returns r
                                                 WHERE r.OrderID = od.OrderID AND r.ProductID = od.ProductID AND r.ReturnStatus = 'Refunded'))
                UPDATE dbo.Orders SET OrderStatus = 'Returned' WHERE OrderID = @OrderID;
        END

        IF @OwnTran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTran = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


-- ---------------------------------------------------------------------
-- PROC 10: CUSTOMER PURCHASE HISTORY
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_GetCustomerPurchaseHistory
    @CustomerID INT,
    @IncludeCancelled BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  o.OrderID, o.OrderDate, o.OrderStatus,
            p.ProductName, od.Quantity, od.UnitPrice, od.LineTotal,
            o.DiscountAmount, o.TotalAmount
    FROM    dbo.Orders o
    JOIN    dbo.OrderDetails od ON od.OrderID = o.OrderID
    JOIN    dbo.Products     p  ON p.ProductID = od.ProductID
    WHERE   o.CustomerID = @CustomerID
      AND  (@IncludeCancelled = 1 OR o.OrderStatus <> 'Cancelled')
    ORDER BY o.OrderDate, p.ProductName;
END;

EXEC dbo.usp_GetCustomerPurchaseHistory @CustomerID = 1000;
-- EXPECTED OUTPUT: 6 rows:
--   order 5000 (3 lines: Galaxy Nova, BassBoost x2, Power Bank), order 5005 (2 lines: SQL Server Mastery x2,
--   Python for Analytics), order 5019 (1 line: UltraBook, FEST20 discount 14999.80, total 59999.20)


-- ---------------------------------------------------------------------
-- PROC 11: WHILE LOOP  - restock planner (loops over low-stock products one by one)
-- ---------------------------------------------------------------------
-- WHILE repeats a block while a condition is true. Always make sure the counter changes inside the loop,
-- otherwise you create an infinite loop. In production prefer set-based SQL; loops are for row-by-row tasks.
CREATE PROCEDURE dbo.usp_PlanRestock
    @TargetMultiplier INT = 3,                -- target stock = ReorderLevel x multiplier
    @Execute          BIT = 0                 -- 0 = only show the plan, 1 = really update inventory
AS
BEGIN
    SET NOCOUNT ON;
    CREATE TABLE #Low (RowNo INT IDENTITY(1,1), ProductID INT, QuantityOnHand INT, ReorderLevel INT);
    CREATE TABLE #Plan (ProductID INT, ProductName NVARCHAR(150), CurrentQty INT, OrderQty INT);

    INSERT INTO #Low (ProductID, QuantityOnHand, ReorderLevel)
    SELECT ProductID, QuantityOnHand, ReorderLevel FROM dbo.Inventory WHERE QuantityOnHand <= ReorderLevel ORDER BY ProductID;

    DECLARE @i INT = 1, @max INT = (SELECT COUNT(*) FROM #Low), @pid INT, @qty INT, @rl INT, @need INT;
    WHILE @i <= @max
    BEGIN
        SELECT @pid = ProductID, @qty = QuantityOnHand, @rl = ReorderLevel FROM #Low WHERE RowNo = @i;
        SET @need = @rl * @TargetMultiplier - @qty;
        INSERT INTO #Plan SELECT @pid, ProductName, @qty, @need FROM dbo.Products WHERE ProductID = @pid;
        IF @Execute = 1
            UPDATE dbo.Inventory SET QuantityOnHand = QuantityOnHand + @need, LastUpdated = SYSDATETIME() WHERE ProductID = @pid;
        SET @i += 1;                          -- never forget the counter!
    END

    SELECT * FROM #Plan ORDER BY ProductID;
END;

EXEC dbo.usp_PlanRestock @TargetMultiplier = 3, @Execute = 0;
-- EXPECTED OUTPUT: 5 rows (plan only, nothing changes): product 3 (qty 4 -> order 11), 13 (6 -> 18), 19 (10 -> 20),
--                  22 (3 -> 12), 24 (0 -> 15)


-- ---------------------------------------------------------------------
-- PROC 12: DYNAMIC SQL - safe, parameterised product search  (also see Level 18: SQL injection prevention)
-- ---------------------------------------------------------------------
-- WHAT? Dynamic SQL = building the SQL text at run time (needed when columns/filters/sort order are optional).
-- SAFE RULES: (1) values go in as PARAMETERS through sp_executesql, never concatenated into the text;
--             (2) identifiers (column names) come only from a WHITELIST; (3) use QUOTENAME for identifiers.
CREATE PROCEDURE dbo.usp_SearchProducts
    @Keyword    NVARCHAR(100) = NULL,
    @CategoryID INT           = NULL,
    @MinPrice   DECIMAL(12,2) = NULL,
    @MaxPrice   DECIMAL(12,2) = NULL,
    @SortBy     SYSNAME       = N'ProductName',
    @SortDesc   BIT           = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sql NVARCHAR(MAX), @sort SYSNAME;

    -- whitelist: only these column names may be used for sorting
    SET @sort = CASE @SortBy WHEN N'ProductName' THEN N'ProductName' WHEN N'UnitPrice' THEN N'UnitPrice'
                             WHEN N'ProductID' THEN N'ProductID' ELSE N'ProductName' END;

    SET @sql = N'SELECT ProductID, ProductName, UnitPrice, CategoryID FROM dbo.Products WHERE IsActive = 1';
    IF @Keyword    IS NOT NULL SET @sql += N' AND ProductName LIKE ''%'' + @pKeyword + ''%''';
    IF @CategoryID IS NOT NULL SET @sql += N' AND CategoryID = @pCategoryID';
    IF @MinPrice   IS NOT NULL SET @sql += N' AND UnitPrice >= @pMinPrice';
    IF @MaxPrice   IS NOT NULL SET @sql += N' AND UnitPrice <= @pMaxPrice';
    SET @sql += N' ORDER BY ' + QUOTENAME(@sort) + CASE WHEN @SortDesc = 1 THEN N' DESC' ELSE N' ASC' END;

    EXEC sys.sp_executesql @sql,
         N'@pKeyword NVARCHAR(100), @pCategoryID INT, @pMinPrice DECIMAL(12,2), @pMaxPrice DECIMAL(12,2)',
         @pKeyword = @Keyword, @pCategoryID = @CategoryID, @pMinPrice = @MinPrice, @pMaxPrice = @MaxPrice;
END;
GO
EXEC dbo.usp_SearchProducts @Keyword = N'Smart';                                             -- EXPECTED OUTPUT: 4 rows (Smart Watch Active, SmartSpeaker Mini,Galaxy Nova 5G Smartphone,Pixel Edge Smartphone)
EXEC dbo.usp_SearchProducts @MinPrice = 20000, @SortBy = N'UnitPrice', @SortDesc = 1;        -- EXPECTED OUTPUT: 4 active products: 74999, 52999, 38999, 24999 (robot is inactive)
EXEC dbo.usp_SearchProducts @Keyword = N'x''; DROP TABLE dbo.Customers; --';                 -- EXPECTED OUTPUT: 0 rows - the injection text is treated as plain data

--to check all stored procedue
SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ProcedureName,
    create_date AS CreatedDate,
    modify_date AS ModifiedDate
FROM sys.procedures
ORDER BY SchemaName, ProcedureName;
-- ---------------------------------------------------------------------
-- ALTER PROCEDURE and DROP PROCEDURE  (using a throw-away procedure)
-- ---------------------------------------------------------------------
CREATE PROCEDURE dbo.usp_HelloDemo AS BEGIN SET NOCOUNT ON; SELECT 'Hello' AS Msg; END;
GO
ALTER PROCEDURE dbo.usp_HelloDemo @Name NVARCHAR(50) = N'World'      -- ALTER keeps permissions; DROP+CREATE loses them
AS BEGIN SET NOCOUNT ON; SELECT CONCAT(N'Hello, ', @Name) AS Msg; END;
GO
EXEC dbo.usp_HelloDemo;                    -- EXPECTED OUTPUT: Hello, World  (default parameter used)
EXEC dbo.usp_HelloDemo @Name = N'SQL';     -- EXPECTED OUTPUT: Hello, SQL

DROP PROCEDURE dbo.usp_HelloDemo;

-- =====================================================================
--  USER-DEFINED FUNCTIONS (UDF)
-- =====================================================================
-- Scalar function 1 (with parameters)
CREATE FUNCTION dbo.fn_FullName (@First NVARCHAR(60), @Last NVARCHAR(60))
RETURNS NVARCHAR(125)
AS
BEGIN
    RETURN LTRIM(RTRIM(@First)) + N' ' + LTRIM(RTRIM(@Last));
END;

-- Scalar function 2: profit margin percent (NULLIF avoids divide by zero)
CREATE FUNCTION dbo.fn_ProfitMarginPercent (@UnitPrice DECIMAL(12,2), @CostPrice DECIMAL(12,2))
RETURNS DECIMAL(6,2)
AS
BEGIN
    RETURN CAST((@UnitPrice - @CostPrice) * 100.0 / NULLIF(@UnitPrice, 0) AS DECIMAL(6,2));
END;

-- Scalar function 3: customer tier from total spend (same rule we used in the #temp table demo)
CREATE FUNCTION dbo.fn_CustomerTier (@TotalSpent DECIMAL(12,2))
RETURNS VARCHAR(10)
AS
BEGIN
    RETURN CASE WHEN @TotalSpent >= 60000 THEN 'Gold' WHEN @TotalSpent >= 30000 THEN 'Silver' ELSE 'Bronze' END;
END;

SELECT  dbo.fn_FullName(FirstName, LastName)               AS FullName,
        dbo.fn_ProfitMarginPercent(UnitPrice, CostPrice)   AS MarginPercent
FROM    (SELECT N'Aarav' AS FirstName, N'Sharma' AS LastName, CAST(24999 AS DECIMAL(12,2)) AS UnitPrice, CAST(19500 AS DECIMAL(12,2)) AS CostPrice) x;
-- EXPECTED OUTPUT: Aarav Sharma | 22.00

SELECT  TOP (3) ProductName, dbo.fn_ProfitMarginPercent(UnitPrice, CostPrice) AS MarginPercent
FROM    dbo.Products ORDER BY MarginPercent DESC;
-- EXPECTED OUTPUT: 3 rows: Men's Cotton T-Shirt 58.26 | Yoga Mat Premium 53.81 | BassBoost Wireless Earbuds 49.98


-- Inline table-valued function (one RETURN (SELECT ...))
CREATE FUNCTION dbo.fn_OrdersByCustomer (@CustomerID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT OrderID, OrderDate, OrderStatus, TotalAmount
    FROM   dbo.Orders
    WHERE  CustomerID = @CustomerID
);

SELECT * FROM dbo.fn_OrdersByCustomer(1000) ORDER BY OrderDate;      -- EXPECTED OUTPUT: 3 rows (5000, 5005, 5019)

-- CROSS APPLY runs a table function once per row of the left table (a "correlated join"):
SELECT c.FirstName, f.OrderID, f.TotalAmount
FROM   dbo.Customers c
CROSS APPLY dbo.fn_OrdersByCustomer(c.CustomerID) f
WHERE  c.CustomerID IN (1002, 1003);
-- EXPECTED OUTPUT: 4 rows - Rohan: 5002, 5012 ; Sneha: 5003, 5016


-- Inline TVF with two parameters: sales between two dates
CREATE FUNCTION dbo.fn_SalesBetween (@FromDate DATE, @ToDate DATE)
RETURNS TABLE
AS
RETURN
(
    SELECT o.OrderID, o.OrderDate, o.CustomerID, o.TotalAmount
    FROM   dbo.Orders o
    WHERE  o.OrderStatus <> 'Cancelled'
      AND  o.OrderDate >= @FromDate
      AND  o.OrderDate <  DATEADD(DAY, 1, @ToDate)        -- includes the whole last day
);

SELECT COUNT(*) AS Orders, SUM(TotalAmount) AS Sales FROM dbo.fn_SalesBetween('2026-01-01', '2026-03-31');
-- EXPECTED OUTPUT: 6 | 131952.50   (Q1 2026)


-- Multi-statement table-valued function: low stock report with a suggested order quantity
CREATE FUNCTION dbo.fn_LowStockReport (@ExtraBuffer INT)
RETURNS @Result TABLE
(
    ProductID INT, ProductName NVARCHAR(150), QuantityOnHand INT, ReorderLevel INT, SuggestedOrderQty INT
)
AS
BEGIN
    INSERT INTO @Result (ProductID, ProductName, QuantityOnHand, ReorderLevel)
    SELECT p.ProductID, p.ProductName, i.QuantityOnHand, i.ReorderLevel
    FROM   dbo.Products p JOIN dbo.Inventory i ON i.ProductID = p.ProductID
    WHERE  i.QuantityOnHand <= i.ReorderLevel + @ExtraBuffer;

    UPDATE @Result SET SuggestedOrderQty = ReorderLevel * 2 - QuantityOnHand;   -- aim for twice the reorder level
    RETURN;
END;

SELECT * FROM dbo.fn_LowStockReport(0) ORDER BY ProductID;
-- EXPECTED OUTPUT: 5 rows: (3, qty 4, suggest 6) (13, 6, 10) (19, 10, 10) (22, 3, 7) (24, 0, 10)

--to check all available functions in dbo schema
SELECT
    name AS FunctionName,
    type_desc AS FunctionType,
    create_date,
    modify_date
FROM sys.objects
WHERE type IN ('FN', 'IF', 'TF')
  AND schema_id = SCHEMA_ID('dbo')
ORDER BY name;
-- =====================================================================
--  TRIGGERS
-- =====================================================================
SET NOCOUNT ON;
-- TRIGGER 1: AFTER UPDATE audit trigger on Products (price changes) - handles MULTIPLE ROWS
CREATE TRIGGER dbo.tr_Products_PriceAudit
ON dbo.Products
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(UnitPrice) RETURN;                 -- UPDATE(col) is TRUE if the column appeared in the SET list

    INSERT INTO dbo.AuditLog (TableName, Operation, RecordKey, OldValue, NewValue)
    SELECT  N'Products', 'UPDATE', CAST(i.ProductID AS VARCHAR(50)),
            CONCAT(N'UnitPrice=', d.UnitPrice), CONCAT(N'UnitPrice=', i.UnitPrice)
    FROM    inserted i
    JOIN    deleted  d ON d.ProductID = i.ProductID   -- match new and old version of each row
    WHERE   i.UnitPrice <> d.UnitPrice;               -- only rows whose price really changed
END;


BEGIN TRANSACTION;
    UPDATE dbo.Products SET UnitPrice = UnitPrice * 1.10 WHERE CategoryID = 4;       -- 3 books in ONE statement
    SELECT RecordKey, OldValue, NewValue FROM dbo.AuditLog WHERE TableName = N'Products' ORDER BY AuditID;
    -- EXPECTED OUTPUT: 3 rows (trigger fired once, wrote 3 rows):
    --   15 | UnitPrice=899.00 | UnitPrice=988.90
    --   16 | UnitPrice=749.00 | UnitPrice=823.90
    --   17 | UnitPrice=999.00 | UnitPrice=1098.90
ROLLBACK TRANSACTION;           -- undoes the price change AND the audit rows (trigger is part of the transaction)


-- TRIGGER 2: AFTER INSERT on Orders (audit new orders)
CREATE TRIGGER dbo.tr_Orders_InsertAudit
ON dbo.Orders
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AuditLog (TableName, Operation, RecordKey, NewValue)
    SELECT N'Orders', 'INSERT', CAST(OrderID AS VARCHAR(50)), CONCAT(N'Customer=', CustomerID, N'; Status=', OrderStatus)
    FROM   inserted;
END;


-- IDENTITY pitfall demo: SCOPE_IDENTITY() vs @@IDENTITY when a trigger also inserts into an identity table
BEGIN TRANSACTION;
    INSERT INTO dbo.Orders (CustomerID, OrderStatus) VALUES (1019, 'Pending');
    SELECT  SCOPE_IDENTITY() AS ScopeIdentity_Correct,        -- EXPECTED OUTPUT: the new OrderID (5029 or higher - failed/rolled-back inserts also burn identity values)
            @@IDENTITY       AS AtAtIdentity_Misleading;       -- EXPECTED OUTPUT: an AuditID (the trigger's insert) - different number!
ROLLBACK TRANSACTION;


-- TRIGGER 3: AFTER DELETE on OrderDetails - archive deleted lines into AuditLog
CREATE TRIGGER dbo.tr_OrderDetails_DeleteAudit
ON dbo.OrderDetails
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AuditLog (TableName, Operation, RecordKey, OldValue)
    SELECT N'OrderDetails', 'DELETE', CONCAT(OrderID, N'-', ProductID), CONCAT(N'Qty=', Quantity, N'; Price=', UnitPrice)
    FROM   deleted;
END;


-- TRIGGER 4: INSTEAD OF DELETE on Customers = SOFT DELETE (mark inactive, never lose history)
CREATE TRIGGER dbo.tr_Customers_SoftDelete
ON dbo.Customers
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE c SET IsActive = 0
    FROM   dbo.Customers c JOIN deleted d ON d.CustomerID = c.CustomerID;
    INSERT INTO dbo.AuditLog (TableName, Operation, RecordKey, OldValue, NewValue)
    SELECT N'Customers', 'SOFTDEL', CAST(CustomerID AS VARCHAR(50)), N'IsActive=1', N'IsActive=0' FROM deleted;
END;


BEGIN TRANSACTION;
    DELETE FROM dbo.Customers WHERE CustomerID = 1019;          -- would normally remove the row ...
    SELECT CustomerID, FirstName, IsActive FROM dbo.Customers WHERE CustomerID = 1019;
    -- EXPECTED OUTPUT: the row STILL exists with IsActive = 0 (INSTEAD OF trigger turned DELETE into UPDATE)
    DELETE FROM dbo.OrderDetails WHERE OrderID = 5025;          -- fires tr_OrderDetails_DeleteAudit
    SELECT RecordKey, OldValue FROM dbo.AuditLog WHERE TableName = N'OrderDetails' ORDER BY AuditID;
    -- EXPECTED OUTPUT: 2 rows: 5025-15 | Qty=1; Price=899.00   and   5025-17 | Qty=1; Price=999.00
ROLLBACK TRANSACTION;


-- TRIGGER 5: DDL trigger (database level) - protects the core tables from DROP TABLE
-- Tables whose names start with Practice or Demo may still be dropped (our teaching tables).
CREATE TRIGGER trg_ProtectCoreTables
ON DATABASE
FOR DROP_TABLE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @obj SYSNAME = EVENTDATA().value('(/EVENT_INSTANCE/ObjectName)[1]', 'sysname');
    IF @obj NOT LIKE N'Practice%' AND @obj NOT LIKE N'Demo%'
    BEGIN
        ROLLBACK;                                         -- cancels the DROP TABLE
        THROW 50100, 'Dropping core tables is blocked by trg_ProtectCoreTables.', 1;
    END
END;

BEGIN TRY
    DROP TABLE dbo.AuditLog;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;     -- EXPECTED OUTPUT: 50100 | Dropping core tables is blocked ...
END CATCH;
GO
SELECT COUNT(*) AS AuditLogStillExists FROM sys.tables WHERE name = 'AuditLog';    -- EXPECTED OUTPUT: 1


-- Manage triggers
SELECT name, parent_class_desc, is_instead_of_trigger, is_disabled FROM sys.triggers ORDER BY name;
-- EXPECTED OUTPUT: 5 triggers (tr_Customers_SoftDelete, tr_OrderDetails_DeleteAudit, tr_Orders_InsertAudit,
--                  tr_Products_PriceAudit, trg_ProtectCoreTables)
DISABLE TRIGGER dbo.tr_Orders_InsertAudit ON dbo.Orders;     -- temporarily switch off (e.g. during bulk load)
ENABLE  TRIGGER dbo.tr_Orders_InsertAudit ON dbo.Orders;     -- switch on again
-- =====================================================================
-- TRANSACTIONS
-- =====================================================================
-- DEMO 1: COMMIT vs ROLLBACK  (we undo everything at the end to keep sample data intact)
BEGIN TRANSACTION;
    UPDATE dbo.Inventory SET QuantityOnHand = QuantityOnHand - 5 WHERE ProductID = 1;
    SELECT QuantityOnHand AS InsideTransaction FROM dbo.Inventory WHERE ProductID = 1;    -- EXPECTED OUTPUT: 45
ROLLBACK TRANSACTION;
SELECT QuantityOnHand AS AfterRollback FROM dbo.Inventory WHERE ProductID = 1;            -- EXPECTED OUTPUT: 50


-- DEMO 2: SAVE TRANSACTION (savepoint) - undo only a part
BEGIN TRANSACTION;
    UPDATE dbo.Inventory SET QuantityOnHand = QuantityOnHand - 1 WHERE ProductID = 1;       -- step A
    SAVE TRANSACTION AfterStepA;
    UPDATE dbo.Inventory SET QuantityOnHand = QuantityOnHand - 1 WHERE ProductID = 2;       -- step B
    ROLLBACK TRANSACTION AfterStepA;                                                        -- undo ONLY step B
    SELECT ProductID, QuantityOnHand FROM dbo.Inventory WHERE ProductID IN (1, 2) ORDER BY ProductID;
    -- EXPECTED OUTPUT: 1 | 49   and   2 | 30   (step A kept, step B undone)
ROLLBACK TRANSACTION;           -- now undo everything


-- DEMO 3: NESTED TRANSACTIONS and @@TRANCOUNT
-- Inner COMMIT only decrements the counter. Only the OUTERMOST COMMIT really saves. ANY ROLLBACK undoes EVERYTHING.
BEGIN TRANSACTION;                                          -- @@TRANCOUNT = 1
    SELECT @@TRANCOUNT AS Level1;                           -- EXPECTED OUTPUT: 1
    BEGIN TRANSACTION;                                      -- @@TRANCOUNT = 2
        SELECT @@TRANCOUNT AS Level2;                       -- EXPECTED OUTPUT: 2
    COMMIT TRANSACTION;                                     -- back to 1, nothing is saved yet!
    SELECT @@TRANCOUNT AS AfterInnerCommit;                 -- EXPECTED OUTPUT: 1
ROLLBACK TRANSACTION;                                       -- rolls back the whole thing, count = 0
SELECT @@TRANCOUNT AS AfterRollback;                        -- EXPECTED OUTPUT: 0


-- DEMO 4: the classic bank-style transfer pattern with TRY...CATCH - move stock from product 5 to product 8
-- (a warehouse transfer). If the second step fails, the first is undone automatically.
BEGIN TRY
    BEGIN TRANSACTION;
        UPDATE dbo.Inventory SET QuantityOnHand = QuantityOnHand - 250 WHERE ProductID = 5;   -- only 200 in stock -> CHECK fails
        UPDATE dbo.Inventory SET QuantityOnHand = QuantityOnHand + 250 WHERE ProductID = 8;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg;    -- EXPECTED OUTPUT: 547 (CK_Inventory_Qty violated)
END CATCH;
SELECT ProductID, QuantityOnHand FROM dbo.Inventory WHERE ProductID IN (5, 8) ORDER BY ProductID;   -- EXPECTED OUTPUT: 5 | 200   8 | 300 (nothing changed)


-- DEMO 5: see the LOCKS a transaction holds (sys.dm_tran_locks) - needs VIEW SERVER STATE (you are sysadmin on your PC)
BEGIN TRANSACTION;
    UPDATE dbo.Inventory SET QuantityOnHand = QuantityOnHand WHERE ProductID = 1;
    SELECT resource_type, request_mode, request_status, COUNT(*) AS LockCount
    FROM   sys.dm_tran_locks
    WHERE  request_session_id = @@SPID AND resource_database_id = DB_ID()
    GROUP BY resource_type, request_mode, request_status
    ORDER BY resource_type;
    -- EXPECTED OUTPUT: DATABASE S (shared), OBJECT IX (intent exclusive), PAGE IX, KEY X (exclusive row lock)
ROLLBACK TRANSACTION;

-- =====================================================================
-- INDEXES
-- =====================================================================
SET NOCOUNT ON;
-- HEAP vs CLUSTERED INDEX
SELECT * INTO dbo.Demo_Heap FROM dbo.OrderDetails;          -- SELECT ... INTO creates a HEAP (no indexes)
SELECT i.name, i.index_id, i.type_desc FROM sys.indexes i WHERE i.object_id = OBJECT_ID('dbo.Demo_Heap');
-- EXPECTED OUTPUT: 1 row: NULL | 0 | HEAP
CREATE CLUSTERED INDEX CIX_Demo_Heap ON dbo.Demo_Heap (OrderID, ProductID);
SELECT i.name, i.index_id, i.type_desc FROM sys.indexes i WHERE i.object_id = OBJECT_ID('dbo.Demo_Heap');
-- EXPECTED OUTPUT: 1 row: CIX_Demo_Heap | 1 | CLUSTERED


-- A LARGER practice table (100,000 rows) so that index effects are visible.
-- Status is deliberately SKEWED: only 10 rows are 'Cancelled', the rest are 'Delivered' (used for parameter-sniffing later).
CREATE TABLE dbo.Demo_Big
(
    Id          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Demo_Big PRIMARY KEY CLUSTERED,   -- clustered index
    CustomerRef INT           NOT NULL,
    OrderDate   DATE          NOT NULL,
    Status      VARCHAR(12)   NOT NULL,
    Amount      DECIMAL(12,2) NOT NULL,
    Note        CHAR(100)     NOT NULL CONSTRAINT DF_Demo_Big_Note DEFAULT ('x')
);

;WITH N AS
(
    SELECT TOP (100000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM   sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.Demo_Big (CustomerRef, OrderDate, Status, Amount)
SELECT  n % 1000,
        DATEADD(DAY, n % 365, CAST('2026-01-01' AS DATE)),
        CASE WHEN n % 10000 = 0 THEN 'Cancelled' ELSE 'Delivered' END,
        (n % 500) + 10.50
FROM    N;

SELECT COUNT(*) AS TotalRows, SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS CancelledRows FROM dbo.Demo_Big;
-- EXPECTED OUTPUT: 100000 | 10


-- ---- SEEK vs SCAN (turn on I/O statistics: results appear in the MESSAGES tab; fewer "logical reads" = better) ----
SET STATISTICS IO ON;
SELECT Id, Amount FROM dbo.Demo_Big WHERE Id = 50000;                       -- Clustered Index SEEK  -> about 3 logical reads
SELECT COUNT(*)    FROM dbo.Demo_Big WHERE CustomerRef = 7;                 -- no index on CustomerRef yet -> Clustered Index SCAN -> ~1,800 reads
SET STATISTICS IO OFF;

-- NONCLUSTERED INDEX + KEY LOOKUP + COVERING INDEX with INCLUDE
CREATE NONCLUSTERED INDEX IX_Demo_Big_CustomerRef ON dbo.Demo_Big (CustomerRef);
GO
SET STATISTICS IO ON;
SELECT Id, Amount FROM dbo.Demo_Big WHERE CustomerRef = 7;                  -- Index Seek + Key Lookup (Amount is not in the index) ~ 300 reads
SET STATISTICS IO OFF;
GO
DROP INDEX IX_Demo_Big_CustomerRef ON dbo.Demo_Big;
CREATE NONCLUSTERED INDEX IX_Demo_Big_CustomerRef_Cover ON dbo.Demo_Big (CustomerRef) INCLUDE (Amount);   -- COVERING index
GO
SET STATISTICS IO ON;
SELECT Id, Amount FROM dbo.Demo_Big WHERE CustomerRef = 7;                  -- Index Seek only, NO lookup -> only a few reads (~4)
SET STATISTICS IO OFF;
-- EXPECTED OUTPUT: the third query needs far fewer logical reads than the first two. (Id is found automatically because
--                  every nonclustered index carries the clustering key.)


-- COMPOSITE INDEX - column order matters
CREATE NONCLUSTERED INDEX IX_Demo_Big_Cust_Date ON dbo.Demo_Big (CustomerRef, OrderDate);

-- Can SEEK:  WHERE CustomerRef = 7                       (left-most column)
-- Can SEEK:  WHERE CustomerRef = 7 AND OrderDate = '2026-03-01'
-- Cannot seek efficiently:  WHERE OrderDate = '2026-03-01' (left-most column is missing -> scan)
-- RULE OF THUMB: equality columns first, then range columns; most selective column usually first.
SELECT COUNT(*) AS Rows_ FROM dbo.Demo_Big WHERE CustomerRef = 7 AND OrderDate >= '2026-03-01' AND OrderDate < '2026-04-01';


-- UNIQUE INDEX and FILTERED INDEX on Demo_Big
CREATE UNIQUE NONCLUSTERED INDEX UX_Demo_Big_Id_Date ON dbo.Demo_Big (Id, OrderDate);   -- unique because Id is already unique
CREATE NONCLUSTERED INDEX IX_Demo_Big_Cancelled ON dbo.Demo_Big (OrderDate) INCLUDE (Amount) WHERE Status = 'Cancelled';
GO
SELECT i.name, i.type_desc, i.is_unique, i.has_filter, i.filter_definition
FROM   sys.indexes i WHERE i.object_id = OBJECT_ID('dbo.Demo_Big') ORDER BY i.index_id;
-- EXPECTED OUTPUT: PK_Demo_Big (CLUSTERED, unique) + IX_Demo_Big_CustomerRef_Cover + IX_Demo_Big_Cust_Date + UX_Demo_Big_Id_Date
--                  + IX_Demo_Big_Cancelled (has_filter = 1, filter_definition [Status]='Cancelled')


-- ---- INDEXES FOR THE REAL PROJECT TABLES (these stay) ----
-- Foreign key columns are NOT indexed automatically in SQL Server. Joins and FK checks on them benefit from an index.
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID      ON dbo.Orders       (CustomerID) INCLUDE (OrderDate, OrderStatus, TotalAmount);
CREATE NONCLUSTERED INDEX IX_Orders_Status_Date     ON dbo.Orders       (OrderStatus, OrderDate) INCLUDE (TotalAmount);
CREATE NONCLUSTERED INDEX IX_OrderDetails_ProductID ON dbo.OrderDetails (ProductID) INCLUDE (Quantity, UnitPrice);
CREATE NONCLUSTERED INDEX IX_Payments_OrderID       ON dbo.Payments     (OrderID);
CREATE NONCLUSTERED INDEX IX_Shipments_OrderID      ON dbo.Shipments    (OrderID);
CREATE NONCLUSTERED INDEX IX_Products_CategoryID    ON dbo.Products     (CategoryID);
CREATE NONCLUSTERED INDEX IX_Reviews_CustomerID     ON dbo.Reviews      (CustomerID);
CREATE UNIQUE NONCLUSTERED INDEX UX_Customers_Phone ON dbo.Customers    (Phone) WHERE Phone IS NOT NULL;   -- unique only when a phone exists
-- NOTE: filtered indexes need SET QUOTED_IDENTIFIER ON when you modify data (SSMS default is ON; with sqlcmd use the -I switch).

SELECT OBJECT_NAME(object_id) AS TableName, name AS IndexName, type_desc, is_unique
FROM   sys.indexes
WHERE  (name LIKE 'IX[_]%' OR name LIKE 'UX[_]%')
  AND  object_id IN (SELECT object_id FROM sys.tables WHERE name IN ('Orders','OrderDetails','Payments','Shipments','Products','Reviews','Customers'))
ORDER  BY TableName, IndexName;
-- EXPECTED OUTPUT: 8 rows (the indexes created just above).


-- ---- FRAGMENTATION, REBUILD, REORGANIZE ----
-- Fragmentation = index pages are out of logical order or half empty (caused by page splits, e.g. random GUID keys).
-- Rules of thumb (for indexes with > 1,000 pages):  < 5% leave alone | 5-30% REORGANIZE | > 30% REBUILD.
--   REORGANIZE : online, light, compacts leaf pages, always interruptible.
--   REBUILD    : drops and recreates the index (ONLINE = ON needs Enterprise/Developer), also updates statistics.
CREATE TABLE dbo.Demo_Frag
(
    Id  UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_Demo_Frag_Id DEFAULT NEWID() CONSTRAINT PK_Demo_Frag PRIMARY KEY CLUSTERED,
    Pad CHAR(500) NOT NULL CONSTRAINT DF_Demo_Frag_Pad DEFAULT 'x'
);

INSERT INTO dbo.Demo_Frag DEFAULT VALUES;                                              -- 1 row to start
INSERT INTO dbo.Demo_Frag (Pad) SELECT TOP (20000) 'x' FROM sys.all_objects a CROSS JOIN sys.all_objects b;   -- random GUID keys -> page splits
GO
SELECT index_type_desc, page_count, CAST(avg_fragmentation_in_percent AS DECIMAL(5,2)) AS FragPercent
FROM   sys.dm_db_index_physical_stats(DB_ID(), OBJECT_ID('dbo.Demo_Frag'), NULL, NULL, 'LIMITED');
-- EXPECTED OUTPUT: CLUSTERED INDEX | about 1,300 pages | FragPercent high (typically 90-99)
ALTER INDEX PK_Demo_Frag ON dbo.Demo_Frag REORGANIZE;
SELECT CAST(avg_fragmentation_in_percent AS DECIMAL(5,2)) AS FragAfterReorganize
FROM   sys.dm_db_index_physical_stats(DB_ID(), OBJECT_ID('dbo.Demo_Frag'), NULL, NULL, 'LIMITED');    -- lower (often < 10)
ALTER INDEX PK_Demo_Frag ON dbo.Demo_Frag REBUILD WITH (FILLFACTOR = 90);              -- FILLFACTOR leaves 10% free space per page
SELECT CAST(avg_fragmentation_in_percent AS DECIMAL(5,2)) AS FragAfterRebuild
FROM   sys.dm_db_index_physical_stats(DB_ID(), OBJECT_ID('dbo.Demo_Frag'), NULL, NULL, 'LIMITED');    -- EXPECTED OUTPUT: about 0
-- ALTER INDEX ALL ON dbo.Demo_Frag REBUILD;    -- rebuilds every index of the table
-- Better key choice for clustered GUIDs: NEWSEQUENTIALID() (ever-increasing) or an INT IDENTITY.


-- INDEX USAGE and MISSING INDEXES (statistics since the last server restart)
SELECT  OBJECT_NAME(s.object_id) AS TableName, i.name AS IndexName, s.user_seeks, s.user_scans, s.user_lookups, s.user_updates
FROM    sys.dm_db_index_usage_stats s
JOIN    sys.indexes i ON i.object_id = s.object_id AND i.index_id = s.index_id
WHERE   s.database_id = DB_ID() AND OBJECT_NAME(s.object_id) = 'Demo_Big'
ORDER BY IndexName;
-- Indexes with many updates but zero seeks/scans are candidates to DROP.

SELECT TOP (5) d.statement AS TableName, d.equality_columns, d.inequality_columns, d.included_columns,
       s.user_seeks, CAST(s.avg_user_impact AS DECIMAL(5,1)) AS AvgImpactPercent
FROM   sys.dm_db_missing_index_details d
JOIN   sys.dm_db_missing_index_groups  g ON g.index_handle = d.index_handle
JOIN   sys.dm_db_missing_index_group_stats s ON s.group_handle = g.index_group_handle
WHERE  d.database_id = DB_ID()
ORDER BY s.user_seeks * s.avg_user_impact DESC;
-- Missing-index suggestions are HINTS only - review them, merge overlaps, never create blindly.
-- ---------------------------------------------------------------------
-- TOPIC: SECOND HIGHEST SALARY and NTH HIGHEST SALARY
-- ---------------------------------------------------------------------
-- Method 1: subquery        Method 2: DENSE_RANK (best - handles ties and any N)     Method 3: OFFSET-FETCH
SELECT MAX(Salary) AS SecondHighest
FROM   dbo.Employees
WHERE  Salary < (SELECT MAX(Salary) FROM dbo.Employees);                               -- EXPECTED OUTPUT: 120000.00

DECLARE @N INT = 3;
;WITH R AS (SELECT Salary, DENSE_RANK() OVER (ORDER BY Salary DESC) AS rnk FROM dbo.Employees)
SELECT DISTINCT Salary AS NthHighest FROM R WHERE rnk = @N;                            -- EXPECTED OUTPUT: 90000.00

SELECT DISTINCT Salary FROM dbo.Employees ORDER BY Salary DESC OFFSET 2 ROWS FETCH NEXT 1 ROWS ONLY;   -- EXPECTED OUTPUT: 90000.00

-- Nth highest per department (2nd highest in each department; departments with fewer than 2 distinct salaries drop out)
;WITH R AS (SELECT Department, Salary, DENSE_RANK() OVER (PARTITION BY Department ORDER BY Salary DESC) AS rnk FROM dbo.Employees)
SELECT DISTINCT Department, Salary AS SecondHighestSalary FROM R WHERE rnk = 2;
-- EXPECTED OUTPUT: 2 rows: Sales | 60000.00   and   Warehouse | 35000.00   (Management and Support have only one salary each)


-- ---------------------------------------------------------------------
-- TOPIC: DUPLICATE RECORD HANDLING  (find, then delete duplicates but keep one)
-- ---------------------------------------------------------------------
CREATE TABLE dbo.Demo_Dups (Id INT IDENTITY(1,1) PRIMARY KEY, Email VARCHAR(50) NOT NULL, FullName VARCHAR(50) NOT NULL);
INSERT INTO dbo.Demo_Dups (Email, FullName) VALUES
 ('a@x.com','A'),('b@x.com','B'),('a@x.com','A (dup 1)'),('c@x.com','C'),('b@x.com','B (dup 1)'),('a@x.com','A (dup 2)'),('d@x.com','D');
-- 1) FIND duplicates
SELECT Email, COUNT(*) AS Copies FROM dbo.Demo_Dups GROUP BY Email HAVING COUNT(*) > 1 ORDER BY Email;
-- EXPECTED OUTPUT: a@x.com | 3   and   b@x.com | 2

-- 2) DELETE duplicates, keeping the lowest Id of each e-mail (deleting through a CTE deletes from the base table)
;WITH D AS (SELECT Id, ROW_NUMBER() OVER (PARTITION BY Email ORDER BY Id) AS rn FROM dbo.Demo_Dups)
DELETE FROM D WHERE rn > 1;
SELECT COUNT(*) AS RowsLeft FROM dbo.Demo_Dups;                    -- EXPECTED OUTPUT: 4 (a, b, c, d)
select * from dbo.Demo_Dups;

-- 3) PREVENT them in future:
ALTER TABLE dbo.Demo_Dups ADD CONSTRAINT UQ_Demo_Dups_Email UNIQUE (Email);


-- ---------------------------------------------------------------------
-- TOPIC: TOP N RECORDS  (top-selling products, ties handled with WITH TIES / DENSE_RANK)
-- ---------------------------------------------------------------------
SELECT TOP (3) p.ProductName, SUM(od.LineTotal) AS Revenue
FROM   dbo.OrderDetails od
JOIN   dbo.Orders   o ON o.OrderID   = od.OrderID AND o.OrderStatus <> 'Cancelled'
JOIN   dbo.Products p ON p.ProductID = od.ProductID
GROUP BY p.ProductName
ORDER BY Revenue DESC;
-- EXPECTED OUTPUT: UltraBook Pro 14 Laptop 149998.00 | Pixel Edge Smartphone 77998.00 | WorkBook Air 13 Laptop 52999.00


-- ---------------------------------------------------------------------
-- TOPIC: CONDITIONAL AGGREGATION  (CASE inside an aggregate = a pivot without PIVOT)
-- ---------------------------------------------------------------------
SELECT  COUNT(*)                                              AS TotalOrders,
        SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END) AS Delivered,
        SUM(CASE WHEN OrderStatus = 'Returned'  THEN 1 ELSE 0 END) AS Returned,
        SUM(CASE WHEN OrderStatus IN ('Shipped','Paid','Pending') THEN 1 ELSE 0 END) AS InProgress,
        SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
        CAST(100.0 * SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS CancelPercent
FROM    dbo.Orders;
-- EXPECTED OUTPUT: 28 | 19 | 1 | 6 | 2 | 7.14


-- ---------------------------------------------------------------------
-- TOPIC: DATE-BASED REPORTS  (last 30 days, month boundaries, quarter, weekday)
-- ---------------------------------------------------------------------
DECLARE @Today DATE = '2026-12-08';       -- fixed so the expected output never changes (use CAST(GETDATE() AS DATE) in real life)
SELECT COUNT(*) AS OrdersLast30Days, SUM(TotalAmount) AS Sales
FROM   dbo.Orders
WHERE  OrderDate >= DATEADD(DAY, -30, @Today) AND OrderDate < DATEADD(DAY, 1, @Today) AND OrderStatus <> 'Cancelled';
-- EXPECTED OUTPUT: 6 | 65275.80   (orders 5021-5026; 6 non-cancelled orders from 8 Nov to 8 Dec)

DECLARE @Today DATE = CAST(GETDATE() AS DATE);
SELECT  DATEFROMPARTS(YEAR(@Today), MONTH(@Today), 1) AS FirstDayOfMonth,      -- 2026-12-01
        EOMONTH(@Today)                                AS LastDayOfMonth,       -- 2026-12-31
        DATEADD(DAY, 1 - DATEPART(WEEKDAY, @Today), @Today) AS WeekStartSunday; -- depends on DATEFIRST setting

SELECT  DATENAME(WEEKDAY, OrderDate) AS WeekDayName, COUNT(*) AS Orders, SUM(TotalAmount) AS Sales
FROM    dbo.Orders WHERE OrderStatus <> 'Cancelled'
GROUP BY DATENAME(WEEKDAY, OrderDate), DATEPART(WEEKDAY, OrderDate)
ORDER BY DATEPART(WEEKDAY, OrderDate);

 /*============================================================================
     BUSINESS REPORTS  (reporting schema: rpt)
   ============================================================================ */
   -- =====================================================================
-- REPORT 1: MONTHLY SALES REPORT  (calendar of 12 months + running total + month-over-month growth)
-- =====================================================================
   CREATE PROCEDURE rpt.usp_MonthlySales
    @Year INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @From DATE = DATEFROMPARTS(@Year, 1, 1), @To DATE = DATEFROMPARTS(@Year + 1, 1, 1);

    ;WITH Months AS
    (
        SELECT 1 AS MonthNo UNION ALL SELECT MonthNo + 1 FROM Months WHERE MonthNo < 12
    ),
    Sales AS
    (
        SELECT  MONTH(OrderDate) AS MonthNo,
                COUNT(*)            AS Orders,
                SUM(SubTotal)       AS GrossSales,
                SUM(DiscountAmount) AS Discounts,
                SUM(TotalAmount)    AS NetSales
        FROM    dbo.Orders
        WHERE   OrderDate >= @From AND OrderDate < @To AND OrderStatus <> 'Cancelled'
        GROUP BY MONTH(OrderDate)
    ),
    Final AS
    (
        SELECT  m.MonthNo,
                DATENAME(MONTH, DATEFROMPARTS(@Year, m.MonthNo, 1)) AS MonthName,
                ISNULL(s.Orders, 0)     AS Orders,
                ISNULL(s.GrossSales, 0) AS GrossSales,
                ISNULL(s.Discounts, 0)  AS Discounts,
                ISNULL(s.NetSales, 0)   AS NetSales
        FROM    Months m LEFT JOIN Sales s ON s.MonthNo = m.MonthNo
    )
    SELECT  MonthNo, MonthName, Orders, GrossSales, Discounts, NetSales,
            CAST(NetSales / NULLIF(Orders, 0) AS DECIMAL(12,2))                                   AS AvgOrderValue,
            SUM(NetSales) OVER (ORDER BY MonthNo ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RunningNetSales,
            CAST((NetSales - LAG(NetSales) OVER (ORDER BY MonthNo)) * 100.0
                 / NULLIF(LAG(NetSales) OVER (ORDER BY MonthNo), 0) AS DECIMAL(10,2))             AS GrowthPercent
    FROM    Final
    ORDER BY MonthNo;
END;

EXEC rpt.usp_MonthlySales @Year = 2026;
-- EXPECTED OUTPUT: 12 rows.
--   Jan: 2 orders, net 35962.40 | Feb: 2, 87495.00 (growth 143.29%) | Mar: 2, 8495.10 | Apr: 2, 46766.20 | May: 2, 19996.00
--   Jun: 2, 64665.15 | Jul: 2, 14491.00 | Aug: 1, 12597.30 | Sep: 2, 12895.00 | Oct: 3, 105295.60 | Nov: 4, 55569.60 | Dec: 2, 9706.20
--   RunningNetSales in December = 473934.55.
EXEC rpt.usp_MonthlySales @Year = 2025;      -- EXPECTED OUTPUT: 12 rows of zeros (no orders in 2025; growth is NULL)


-- =====================================================================
-- REPORT 2: TOP-SELLING PRODUCTS  (by units, ties included)
-- =====================================================================
-- TOP (@n) WITH TIES returns extra rows that tie with the last row. The variable must be in parentheses.
CREATE PROCEDURE rpt.usp_TopSellingProducts
    @TopN INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopN) WITH TIES
           p.ProductID, p.ProductName, cat.CategoryName,
           SUM(od.Quantity)  AS UnitsSold,
           SUM(od.LineTotal) AS Revenue,
           SUM(od.Quantity * (od.UnitPrice - p.CostPrice)) AS Profit
    FROM   dbo.OrderDetails od
    JOIN   dbo.Orders     o   ON o.OrderID    = od.OrderID AND o.OrderStatus <> 'Cancelled'
    JOIN   dbo.Products   p   ON p.ProductID  = od.ProductID
    JOIN   dbo.Categories cat ON cat.CategoryID = p.CategoryID
    GROUP BY p.ProductID, p.ProductName, cat.CategoryName
    ORDER BY UnitsSold DESC, Revenue DESC;
END;

EXEC rpt.usp_TopSellingProducts @TopN = 5;
-- EXPECTED OUTPUT: 5 rows ordered by units, then revenue:
--   BassBoost Wireless Earbuds 8 units (23992.00) | Men's Cotton T-Shirt 8 (4792.00) | Running Shoes Pro 4 (15996.00)
--   Power Bank 20000mAh 4 (7996.00) | SQL Server Mastery (Book) 4 (3596.00)


-- =====================================================================
-- REPORT 3: HIGHEST-REVENUE CUSTOMERS (with customer tier from the function of Level 12)
-- =====================================================================
CREATE PROCEDURE rpt.usp_TopCustomers
    @TopN INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopN)
           c.CustomerID,
           dbo.fn_FullName(c.FirstName, c.LastName) AS CustomerName,
           c.City,
           COUNT(o.OrderID)       AS Orders,
           SUM(o.TotalAmount)     AS TotalSpent,
           MAX(o.OrderDate)       AS LastOrderDate,
           dbo.fn_CustomerTier(SUM(o.TotalAmount)) AS Tier
    FROM   dbo.Customers c
    JOIN   dbo.Orders    o ON o.CustomerID = c.CustomerID AND o.OrderStatus <> 'Cancelled'
    GROUP BY c.CustomerID, c.FirstName, c.LastName, c.City
    ORDER BY TotalSpent DESC;
END;

EXEC rpt.usp_TopCustomers @TopN = 5;
-- EXPECTED OUTPUT: 5 rows:
--   1000 Aarav Sharma, Hyderabad | 3 orders | 95792.20 | Gold
--   1002 Rohan Gupta,  Delhi     | 2 | 91496.00 | Gold
--   1009 Kavya Menon,  Bengaluru | 2 | 64995.00 | Gold
--   1005 Ishita Banerjee, Kolkata| 1 | 41998.00 | Silver
--   1017 Lakshmi Prasad, Chennai | 1 | 33998.00 | Silver


-- =====================================================================
-- REPORT 4: LOW-STOCK REPORT  (what should we re-order?)
-- =====================================================================
CREATE PROCEDURE rpt.usp_LowStock
    @IncludeDiscontinued BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  v.ProductID, v.SKU, v.ProductName, v.SupplierName,
            v.QuantityOnHand, v.ReorderLevel, v.StockStatus,
            v.ReorderLevel * 2 - v.QuantityOnHand AS SuggestedOrderQty,           -- aim for twice the reorder level
            (v.ReorderLevel * 2 - v.QuantityOnHand) * (SELECT CostPrice FROM dbo.Products p WHERE p.ProductID = v.ProductID) AS EstimatedPurchaseCost
    FROM    rpt.vw_ProductCatalog v
    WHERE   v.StockStatus <> 'In stock' AND (v.IsActive = 1 OR @IncludeDiscontinued = 1)
    ORDER BY v.QuantityOnHand, v.ProductName;
END;

EXEC rpt.usp_LowStock;                                    -- EXPECTED OUTPUT: 4 rows - Smart Watch Active (3), UltraBook Pro 14 (4), Air Fryer 4L (6), Adjustable Dumbbell Set (10)
EXEC rpt.usp_LowStock @IncludeDiscontinued = 1;           -- EXPECTED OUTPUT: 5 rows - the discontinued Home Cleaning Robot (0 in stock) comes first


-- =====================================================================
-- REPORT 5: EMPLOYEE PERFORMANCE REPORT  (sales department)
-- =====================================================================
-- Orders with EmployeeID = NULL are online orders (no sales person); they are summarised in the second result set.
CREATE PROCEDURE rpt.usp_EmployeePerformance
    @Year INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @From DATE = DATEFROMPARTS(@Year, 1, 1), @To DATE = DATEFROMPARTS(@Year + 1, 1, 1);

    SELECT  e.EmployeeID,
            dbo.fn_FullName(e.FirstName, e.LastName) AS Employee,
            e.JobTitle,
            COUNT(o.OrderID)                          AS OrdersHandled,
            ISNULL(SUM(o.TotalAmount), 0)             AS TotalSales,
            CAST(AVG(o.TotalAmount) AS DECIMAL(12,2)) AS AvgOrderValue,
            RANK() OVER (ORDER BY ISNULL(SUM(o.TotalAmount), 0) DESC) AS SalesRank
    FROM    dbo.Employees e
    LEFT JOIN dbo.Orders o ON o.EmployeeID = e.EmployeeID
                          AND o.OrderStatus <> 'Cancelled'
                          AND o.OrderDate >= @From AND o.OrderDate < @To       -- filter in ON (not WHERE) to keep employees with no sales
    WHERE   e.Department = N'Sales'
    GROUP BY e.EmployeeID, e.FirstName, e.LastName, e.JobTitle
    ORDER BY SalesRank, e.EmployeeID;

    SELECT  CASE WHEN EmployeeID IS NULL THEN 'Online (no sales person)' ELSE 'Handled by sales staff' END AS Channel,
            COUNT(*) AS Orders, SUM(TotalAmount) AS Sales
    FROM    dbo.Orders
    WHERE   OrderStatus <> 'Cancelled' AND OrderDate >= @From AND OrderDate < @To
    GROUP BY CASE WHEN EmployeeID IS NULL THEN 'Online (no sales person)' ELSE 'Handled by sales staff' END;
END;

EXEC rpt.usp_EmployeePerformance @Year = 2026;
-- EXPECTED OUTPUT (result set 1, 4 rows):
--   rank 1: Priya Nair      | 4 orders | 136791.40 | avg 34197.85
--   rank 2: Vikram Singh    | 4 orders | 106692.10 | avg 26673.03
--   rank 3: Arjun Mehta     | 5 orders | 104487.00 | avg 20897.40
--   rank 4: Sunita Rao      | 0 orders | 0.00      | NULL
-- (result set 2): Handled by sales staff 13 orders | 347970.50   and   Online 13 orders | 125964.05


-- =====================================================================
-- REPORT 6: PROFIT AND SALES ANALYSIS
-- =====================================================================
-- GROSS REVENUE = quantity x selling price      COST OF GOODS = quantity x cost price
-- GROSS PROFIT  = revenue - cost                COUPON DISCOUNTS reduce what the customer really pays
-- NET PROFIT    = gross profit - discounts
CREATE PROCEDURE rpt.usp_ProfitAnalysis
AS
BEGIN
    SET NOCOUNT ON;

    -- Result set 1: company totals
    SELECT  SUM(od.LineTotal)                                             AS GrossRevenue,
            SUM(od.Quantity * p.CostPrice)                                AS CostOfGoods,
            SUM(od.Quantity * (od.UnitPrice - p.CostPrice))               AS GrossProfit,
            (SELECT SUM(DiscountAmount) FROM dbo.Orders WHERE OrderStatus <> 'Cancelled') AS CouponDiscounts,
            SUM(od.Quantity * (od.UnitPrice - p.CostPrice))
              - (SELECT SUM(DiscountAmount) FROM dbo.Orders WHERE OrderStatus <> 'Cancelled') AS NetProfit,
            CAST((SUM(od.Quantity * (od.UnitPrice - p.CostPrice))
              - (SELECT SUM(DiscountAmount) FROM dbo.Orders WHERE OrderStatus <> 'Cancelled')) * 100.0
              / (SELECT SUM(TotalAmount) FROM dbo.Orders WHERE OrderStatus <> 'Cancelled') AS DECIMAL(6,2)) AS NetMarginPercentOfNetSales
    FROM    dbo.OrderDetails od
    JOIN    dbo.Orders   o ON o.OrderID   = od.OrderID AND o.OrderStatus <> 'Cancelled'
    JOIN    dbo.Products p ON p.ProductID = od.ProductID;

    -- Result set 2: profit by category with share of total profit
    SELECT  CategoryName, UnitsSold, GrossRevenue, GrossProfit,
            CAST(GrossProfit * 100.0 / SUM(GrossProfit) OVER () AS DECIMAL(5,2)) AS ShareOfProfitPercent
    FROM    rpt.vw_CategorySales
    ORDER BY GrossProfit DESC;
END;

EXEC rpt.usp_ProfitAnalysis;
-- EXPECTED OUTPUT (result set 1, one row):
--   GrossRevenue 501332.00 | CostOfGoods 364160.00 | GrossProfit 137172.00 | CouponDiscounts 27397.45 | NetProfit 109774.55 | NetMargin 23.16
-- (result set 2, 10 rows): Laptops first: GrossProfit 35997.00 (26.24%), then Mobiles 26996.00, Audio 21388.00 ...


-- =====================================================================
-- REPORT 7: SALES BY STATE with subtotal (ROLLUP) - a quick geographic view
-- =====================================================================
SELECT  ISNULL(c.State, N'** ALL STATES **') AS State,
        COUNT(*)            AS Orders,
        SUM(o.TotalAmount)  AS NetSales
FROM    dbo.Orders o
JOIN    dbo.Customers c ON c.CustomerID = o.CustomerID
WHERE   o.OrderStatus <> 'Cancelled'
GROUP BY ROLLUP (c.State)
ORDER BY GROUPING(c.State), NetSales DESC;
-- EXPECTED OUTPUT: 11 state rows + 1 grand-total row (Bihar has only a cancelled order, so it does not appear):
--   Telangana 6 orders | 143585.60      Delhi 3 | 104093.30        Karnataka 2 | 64995.00      West Bengal 2 | 54496.00
--   Tamil Nadu 3 | 43773.70             Maharashtra 4 | 23640.55   Kerala 1 | 12997.00       Gujarat 2 | 10964.40
--   Uttar Pradesh 1 | 6999.00           Rajasthan 1 | 5993.00      Andhra Pradesh 1 | 2397.00
--   ** ALL STATES ** | 26 | 473934.55


-- =====================================================================
-- REPORT 8: CUSTOMER PURCHASE HISTORY  (stored procedure from Level 11)
-- =====================================================================
EXEC dbo.usp_GetCustomerPurchaseHistory @CustomerID = 1002;
-- EXPECTED OUTPUT: 4 rows - order 5002 (UltraBook, StudioPro Headphones) and order 5012 (Running Shoes, Cricket Bat)

-- =====================================================================
--  END-TO-END BUSINESS TEST
-- =====================================================================
-- WHY THE ORDER OF THE TEST MATTERS:
--   * Our procedures use SET XACT_ABORT ON. When a procedure raises an error INSIDE someone else's open transaction, that
--     transaction becomes "doomed" (XACT_STATE = -1): it can only be rolled back. So:
--       PHASE 1 runs the "must fail" tests with NO outer transaction.
--       PHASE 2 runs the happy path inside a transaction.
--       PHASE 3 runs the last failure tests (they doom the transaction - fine, we roll back anyway) and stores only the error numbers.
--       PHASE 4 rolls back and writes the PASS/FAIL list.
DECLARE @R TABLE
(
    Step INT IDENTITY(1,1), TestName VARCHAR(120), Expected VARCHAR(60), Actual VARCHAR(60),
    Result AS (CASE WHEN Expected = Actual THEN 'PASS' ELSE 'FAIL' END)
);

DECLARE @StockBefore INT = (SELECT SUM(QuantityOnHand) FROM dbo.Inventory),
        @CustBefore INT = (SELECT COUNT(*) FROM dbo.Customers),
        @OrdBefore  INT = (SELECT COUNT(*) FROM dbo.Orders),
        @ProdBefore INT = (SELECT COUNT(*) FROM dbo.Products);
DECLARE @Err INT, @Items dbo.OrderItemType, @Dummy INT;

-- ---------------- PHASE 1: tests that MUST fail (no outer transaction) ----------------
SET @Err = 0;  -- empty cart
BEGIN TRY  EXEC dbo.usp_PlaceOrder @CustomerID = 1000, @Items = @Items, @OrderID = @Dummy OUTPUT;  END TRY
BEGIN CATCH SET @Err = ERROR_NUMBER(); END CATCH;
INSERT INTO @R (TestName, Expected, Actual) VALUES ('Order with empty cart is rejected (50002)', '50002', CAST(@Err AS VARCHAR(60)));

INSERT INTO @Items (ProductID, Quantity) VALUES (5, 1);
SET @Err = 0;  -- invalid coupon
BEGIN TRY  EXEC dbo.usp_PlaceOrder @CustomerID = 1000, @Items = @Items, @CouponCode = 'NOPE', @OrderID = @Dummy OUTPUT;  END TRY
BEGIN CATCH SET @Err = ERROR_NUMBER(); END CATCH;
INSERT INTO @R (TestName, Expected, Actual) VALUES ('Invalid coupon is rejected (50003)', '50003', CAST(@Err AS VARCHAR(60)));

DELETE FROM @Items;  INSERT INTO @Items (ProductID, Quantity) VALUES (3, 100);      -- only 4 UltraBooks in stock
SET @Err = 0;
BEGIN TRY  EXEC dbo.usp_PlaceOrder @CustomerID = 1000, @Items = @Items, @OrderID = @Dummy OUTPUT;  END TRY
BEGIN CATCH SET @Err = ERROR_NUMBER(); END CATCH;
INSERT INTO @R (TestName, Expected, Actual) VALUES ('Order exceeding stock is rejected (50005)', '50005', CAST(@Err AS VARCHAR(60)));
INSERT INTO @R (TestName, Expected, Actual)
SELECT 'Failed order left stock of product 3 unchanged (4)', '4', CAST(QuantityOnHand AS VARCHAR(60)) FROM dbo.Inventory WHERE ProductID = 3;

SET @Err = 0;  -- duplicate e-mail
BEGIN TRY  EXEC dbo.usp_RegisterCustomer @FirstName = N'Dup', @LastName = N'Mail', @Email = N'aarav.sharma@mail.example', @CustomerID = @Dummy OUTPUT;  END TRY
BEGIN CATCH SET @Err = ERROR_NUMBER(); END CATCH;
INSERT INTO @R (TestName, Expected, Actual) VALUES ('Duplicate customer e-mail is rejected (50011)', '50011', CAST(@Err AS VARCHAR(60)));

SET @Err = 0;  -- duplicate SKU
BEGIN TRY  EXEC dbo.usp_RegisterProduct @ProductName = N'Dup', @SKU = 'MOB-001', @CategoryID = 1, @SupplierID = 1, @UnitPrice = 10, @CostPrice = 5, @ProductID = @Dummy OUTPUT;  END TRY
BEGIN CATCH SET @Err = ERROR_NUMBER(); END CATCH;
INSERT INTO @R (TestName, Expected, Actual) VALUES ('Duplicate SKU is rejected (50022)', '50022', CAST(@Err AS VARCHAR(60)));

-- ---------------- PHASE 2: the happy path (one transaction, rolled back at the end) ----------------
DECLARE @Cust INT, @Prod INT, @Ord INT, @Ord2 INT, @Pay INT, @Rc INT, @Ret1 INT, @Ret2 INT, @Ret3 INT, @Tmp DECIMAL(12,2);
DECLARE @Err1 INT = 0, @Fatal VARCHAR(60) = '';
BEGIN TRANSACTION;
BEGIN TRY

    -- 1) customer registration
    EXEC dbo.usp_RegisterCustomer @FirstName = N'E2E', @LastName = N'Tester', @Email = N'e2e.tester@mail.example', @City = N'Hyderabad', @CustomerID = @Cust OUTPUT;
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Customer registered (id returned)', '1', CASE WHEN @Cust IS NOT NULL THEN '1' ELSE '0' END);

    -- 2) product registration (stock 10)
    EXEC dbo.usp_RegisterProduct @ProductName = N'E2E Gadget', @SKU = 'E2E-001', @CategoryID = 1, @SupplierID = 1,
                                 @UnitPrice = 1000, @CostPrice = 600, @InitialStock = 10, @ProductID = @Prod OUTPUT;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Product registered with stock 10', '10', CAST(QuantityOnHand AS VARCHAR(60)) FROM dbo.Inventory WHERE ProductID = @Prod;

    -- 3) order with several products: 2 x E2E Gadget (1000) + 1 x BassBoost Earbuds (2999)
    DELETE FROM @Items;
    INSERT INTO @Items (ProductID, Quantity) VALUES (@Prod, 2), (5, 1);
    EXEC dbo.usp_PlaceOrder @CustomerID = @Cust, @Items = @Items, @ShippingCity = N'Hyderabad', @OrderID = @Ord OUTPUT;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Order total = 4999.00', '4999.00', CAST(TotalAmount AS VARCHAR(60)) FROM dbo.Orders WHERE OrderID = @Ord;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Order starts as Pending', 'Pending', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord;
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Order has 2 lines', '2', CAST((SELECT COUNT(*) FROM dbo.OrderDetails WHERE OrderID = @Ord) AS VARCHAR(60)));
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Stock deducted: gadget 10 -> 8, earbuds 200 -> 199', '8/199',
        (SELECT CAST(MAX(CASE WHEN ProductID = @Prod THEN QuantityOnHand END) AS VARCHAR(10)) + '/' + CAST(MAX(CASE WHEN ProductID = 5 THEN QuantityOnHand END) AS VARCHAR(10))
         FROM dbo.Inventory WHERE ProductID IN (@Prod, 5)));

    -- 4) payment simulation (first a simulated bank failure, then success)
    EXEC @Rc = dbo.usp_ProcessPayment @OrderID = @Ord, @PaymentMethod = 'Card', @SimulateFailure = 1, @PaymentID = @Pay OUTPUT;
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Failed payment returns code 1', '1', CAST(@Rc AS VARCHAR(60)));
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Order stays Pending after failed payment', 'Pending', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord;
    EXEC @Rc = dbo.usp_ProcessPayment @OrderID = @Ord, @PaymentMethod = 'UPI', @PaymentID = @Pay OUTPUT;
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Successful payment returns code 0', '0', CAST(@Rc AS VARCHAR(60)));
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Order becomes Paid', 'Paid', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord;

    -- 5) shipment tracking
    EXEC dbo.usp_UpdateShipment @OrderID = @Ord, @NewStatus = 'InTransit';
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'In transit -> order Shipped', 'Shipped', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord;
    EXEC dbo.usp_UpdateShipment @OrderID = @Ord, @NewStatus = 'Delivered';
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Delivered -> order Delivered', 'Delivered', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Shipment has delivered date', '1', CASE WHEN DeliveredDate IS NOT NULL THEN '1' ELSE '0' END FROM dbo.Shipments WHERE OrderID = @Ord;

    -- 6) partial return + refund: 1 gadget
    EXEC dbo.usp_ProcessReturn @OrderID = @Ord, @ProductID = @Prod, @Quantity = 1, @Reason = N'Changed my mind', @ReturnID = @Ret1 OUTPUT;
    EXEC dbo.usp_ApproveRefund @ReturnID = @Ret1;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Refund of 1 gadget = 1000.00', '1000.00', CAST(RefundAmount AS VARCHAR(60)) FROM dbo.Returns WHERE ReturnID = @Ret1;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Order is still Delivered after a partial return', 'Delivered', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Returned gadget went back to stock (9)', '9', CAST(QuantityOnHand AS VARCHAR(60)) FROM dbo.Inventory WHERE ProductID = @Prod;

    -- 7) return everything that is left -> the whole order becomes Returned
    EXEC dbo.usp_ProcessReturn @OrderID = @Ord, @ProductID = @Prod, @Quantity = 1, @ReturnID = @Ret2 OUTPUT;
    EXEC dbo.usp_ProcessReturn @OrderID = @Ord, @ProductID = 5,     @Quantity = 1, @ReturnID = @Ret3 OUTPUT;
    EXEC dbo.usp_ApproveRefund @ReturnID = @Ret2;
    EXEC dbo.usp_ApproveRefund @ReturnID = @Ret3;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'All refunds add up to the order total (4999.00)', '4999.00', CAST(SUM(RefundAmount) AS VARCHAR(60)) FROM dbo.Returns WHERE OrderID = @Ord;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Fully returned order becomes Returned', 'Returned', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord;
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Stock fully restored: gadget 10, earbuds 200', '10/200',
        (SELECT CAST(MAX(CASE WHEN ProductID = @Prod THEN QuantityOnHand END) AS VARCHAR(10)) + '/' + CAST(MAX(CASE WHEN ProductID = 5 THEN QuantityOnHand END) AS VARCHAR(10))
         FROM dbo.Inventory WHERE ProductID IN (@Prod, 5)));
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('3 refund payments were recorded', '3', CAST((SELECT COUNT(*) FROM dbo.Payments WHERE OrderID = @Ord AND PaymentStatus = 'Refunded') AS VARCHAR(60)));

    -- 8) a second order that is CANCELLED while Pending -> stock restored
    DELETE FROM @Items;  INSERT INTO @Items (ProductID, Quantity) VALUES (5, 3);
    EXEC dbo.usp_PlaceOrder @CustomerID = @Cust, @Items = @Items, @OrderID = @Ord2 OUTPUT;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Earbuds stock after 2nd order = 197', '197', CAST(QuantityOnHand AS VARCHAR(60)) FROM dbo.Inventory WHERE ProductID = 5;
    EXEC dbo.usp_CancelOrder @OrderID = @Ord2, @Reason = N'End-to-end test';
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Cancelled order status', 'Cancelled', OrderStatus FROM dbo.Orders WHERE OrderID = @Ord2;
    INSERT INTO @R (TestName, Expected, Actual) SELECT 'Stock restored after cancellation = 200', '200', CAST(QuantityOnHand AS VARCHAR(60)) FROM dbo.Inventory WHERE ProductID = 5;

    -- 9) audit trigger wrote one INSERT row per order created in this test, and a CANCEL row
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Audit trigger logged 2 order INSERTs', '2',
        CAST((SELECT COUNT(*) FROM dbo.AuditLog WHERE TableName = N'Orders' AND Operation = 'INSERT' AND RecordKey IN (CAST(@Ord AS VARCHAR(50)), CAST(@Ord2 AS VARCHAR(50)))) AS VARCHAR(60)));
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Cancellation logged in AuditLog', '1',
        CAST((SELECT COUNT(*) FROM dbo.AuditLog WHERE TableName = N'Orders' AND Operation = 'CANCEL' AND RecordKey = CAST(@Ord2 AS VARCHAR(50))) AS VARCHAR(60)));

    -- 10) report procedures still work on the test data (profit report must return rows)
    INSERT INTO @R (TestName, Expected, Actual) VALUES ('Purchase-history proc returns the 2 order lines of the test order', '2',
        CAST((SELECT COUNT(*) FROM dbo.OrderDetails od JOIN dbo.Orders o ON o.OrderID = od.OrderID WHERE o.CustomerID = @Cust AND o.OrderID = @Ord) AS VARCHAR(60)));

    -- ---------------- PHASE 3: failure test inside the transaction (it dooms the transaction: we only store the error number) ----------------
    BEGIN TRY  EXEC dbo.usp_CancelOrder @OrderID = @Ord;  END TRY                                     -- the order is 'Returned' now
    BEGIN CATCH SET @Err1 = ERROR_NUMBER(); END CATCH;

END TRY
BEGIN CATCH
    SET @Fatal = LEFT(ERROR_MESSAGE(), 60);          -- an unexpected error: remember it, then clean up below
END CATCH;
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;             -- undo the whole test (works for committable AND doomed transactions)

-- ---------------- PHASE 4: results ----------------
INSERT INTO @R (TestName, Expected, Actual) VALUES ('A Returned order cannot be cancelled (50061)', '50061', CAST(@Err1 AS VARCHAR(60)));
INSERT INTO @R (TestName, Expected, Actual) VALUES ('Happy path ran without an unexpected error', '', @Fatal);
INSERT INTO @R (TestName, Expected, Actual) VALUES ('ROLLBACK restored customers',   CAST(@CustBefore AS VARCHAR(60)),  CAST((SELECT COUNT(*) FROM dbo.Customers) AS VARCHAR(60)));
INSERT INTO @R (TestName, Expected, Actual) VALUES ('ROLLBACK restored products',    CAST(@ProdBefore AS VARCHAR(60)),  CAST((SELECT COUNT(*) FROM dbo.Products) AS VARCHAR(60)));
INSERT INTO @R (TestName, Expected, Actual) VALUES ('ROLLBACK restored orders',      CAST(@OrdBefore AS VARCHAR(60)),   CAST((SELECT COUNT(*) FROM dbo.Orders) AS VARCHAR(60)));
INSERT INTO @R (TestName, Expected, Actual) VALUES ('ROLLBACK restored total stock', CAST(@StockBefore AS VARCHAR(60)), CAST((SELECT SUM(QuantityOnHand) FROM dbo.Inventory) AS VARCHAR(60)));

SELECT Step, TestName, Expected, Actual, Result FROM @R ORDER BY Step;
SELECT SUM(CASE WHEN Result = 'PASS' THEN 1 ELSE 0 END) AS Passed, SUM(CASE WHEN Result = 'FAIL' THEN 1 ELSE 0 END) AS Failed FROM @R;
-- EXPECTED OUTPUT: every row shows PASS; summary: Failed = 0  (about 38 checks).
-- If a test shows FAIL: read the TestName, compare Expected/Actual, then re-run the matching procedure from Part 06 step by step.
-- NOTE: usp_PlaceOrder and the coupon feature depend on today's date (coupons have validity dates) - this test deliberately uses no coupon.










