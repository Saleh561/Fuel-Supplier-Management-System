-- STEP 1: CREATE DATABASE
CREATE DATABASE FuelSupplierDB;

-- STEP 2: CREATE TABLES (DDL - CREATE)

-- Table 1: Supplier
CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY IDENTITY(1,1),
    SupplierName VARCHAR(100) NOT NULL,
    ContactPerson VARCHAR(100),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    City VARCHAR(50),
    Country VARCHAR(50) DEFAULT 'Pakistan'
);

select * from OrderDetail

-- Table 2: FuelType
CREATE TABLE FuelType (
    FuelTypeID INT PRIMARY KEY IDENTITY(1,1),
    FuelName VARCHAR(50) NOT NULL,
    Unit VARCHAR(20) DEFAULT 'Liter',
    CurrentPrice DECIMAL(10,2) NOT NULL
);
select * from FuelType

-- Table 3: SupplyOrder
CREATE TABLE SupplyOrder (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    OrderNumber VARCHAR(50) NOT NULL UNIQUE,
    OrderDate DATE DEFAULT GETDATE(),
    SupplierID INT FOREIGN KEY REFERENCES Supplier(SupplierID),
    TotalQuantity DECIMAL(10,2),
    TotalAmount DECIMAL(10,2),
    Status VARCHAR(20) DEFAULT 'Pending'
);

-- Table 4: OrderDetail
CREATE TABLE OrderDetail (
    OrderDetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT FOREIGN KEY REFERENCES SupplyOrder(OrderID),
    FuelTypeID INT FOREIGN KEY REFERENCES FuelType(FuelTypeID),
    Quantity DECIMAL(10,2) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    LineTotal DECIMAL(10,2)
);

-- Table 5: Payment
CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT FOREIGN KEY REFERENCES SupplyOrder(OrderID),
    PaymentDate DATE DEFAULT GETDATE(),
    AmountPaid DECIMAL(10,2) NOT NULL,
    PaymentMethod VARCHAR(30)
);

-- Table 6: Inventory
CREATE TABLE Inventory (
    InventoryID INT PRIMARY KEY IDENTITY(1,1),
    FuelTypeID INT FOREIGN KEY REFERENCES FuelType(FuelTypeID),
    CurrentStock DECIMAL(10,2) DEFAULT 0,
    MinStockLevel DECIMAL(10,2) DEFAULT 1000,
    MaxStockLevel DECIMAL(10,2) DEFAULT 50000,
    LastUpdated DATE DEFAULT GETDATE()
);

-- STEP 3: INSERT SAMPLE DATA (DML - INSERT)

-- Insert Suppliers
INSERT INTO Supplier (SupplierName, ContactPerson, Phone, Email, City, Country)
VALUES 
('PSO', 'Ali Raza', '0300-1234567', 'ali@pso.com', 'Karachi', 'Pakistan'),
('Shell Pakistan', 'Sara Khan', '0301-2345678', 'sara@shell.com', 'Lahore', 'Pakistan'),
('Total Parco', 'Ahmed Malik', '0302-3456789', 'ahmed@total.com', 'Islamabad', 'Pakistan'),
('Gas & Oil', 'Fatima Ali', '0303-4567890', 'fatima@gasoil.com', 'Karachi', 'Pakistan');

-- Insert Fuel Types
INSERT INTO FuelType (FuelName, Unit, CurrentPrice)
VALUES 
('Petrol 92', 'Liter', 280.50),
('Petrol 95', 'Liter', 310.75),
('Diesel', 'Liter', 270.00),
('Kerosene', 'Liter', 220.00),
('CNG', 'KG', 180.00);

-- Insert Inventory
INSERT INTO Inventory (FuelTypeID, CurrentStock, MinStockLevel, MaxStockLevel)
VALUES 
(1, 5000, 1000, 20000),
(2, 3000, 800, 15000),
(3, 8000, 1500, 25000),
(4, 2000, 500, 10000),
(5, 4000, 1000, 12000);

-- Insert Supply Orders
INSERT INTO SupplyOrder (OrderNumber, OrderDate, SupplierID, TotalQuantity, TotalAmount, Status)
VALUES
('ORD-001', '2025-01-05', 1, 10000, 2850000, 'Delivered'),
('ORD-002', '2025-01-10', 2, 5000, 1553750, 'Delivered'),
('ORD-003', '2025-01-15', 3, 8000, 2160000, 'In Transit'),
('ORD-004', '2025-01-20', 1, 3000, 930000, 'Pending'),
('ORD-005', '2025-01-25', 4, 4000, 1080000, 'Pending');

-- Insert Order Details
INSERT INTO OrderDetail (OrderID, FuelTypeID, Quantity, UnitPrice, LineTotal)
VALUES 
(1, 1, 6000, 280.50, 6000 * 280.50),
(1, 3, 4000, 270.00, 4000 * 270.00),
(2, 2, 5000, 310.75, 5000 * 310.75),
(3, 3, 8000, 270.00, 8000 * 270.00),
(4, 1, 3000, 280.50, 3000 * 280.50),
(5, 4, 4000, 220.00, 4000 * 220.00);

-- Insert Payments
INSERT INTO Payment (OrderID, PaymentDate, AmountPaid, PaymentMethod)
VALUES 
(1, '2025-01-10', 2850000, 'Bank Transfer'),
(2, '2025-01-15', 1500000, 'Cheque'),
(3, '2025-01-18', 1000000, 'Cash');

-- STEP 4: BASIC SELECT QUERIES
SELECT * FROM Supplier;
SELECT * FROM FuelType;
SELECT * FROM SupplyOrder WHERE Status = 'Pending';
SELECT OrderNumber, TotalAmount FROM SupplyOrder WHERE TotalAmount > 1000000;
SELECT SupplierName, City FROM Supplier WHERE City = 'Karachi';

-- STEP 5: JOINS

-- INNER JOIN - Orders with Supplier names
SELECT so.OrderNumber, so.OrderDate, s.SupplierName, so.TotalAmount, so.Status
FROM SupplyOrder so
INNER JOIN Supplier s ON so.SupplierID = s.SupplierID;

-- INNER JOIN - Order details with Fuel names
SELECT so.OrderNumber, ft.FuelName, od.Quantity, od.UnitPrice, od.LineTotal
FROM OrderDetail od
INNER JOIN SupplyOrder so ON od.OrderID = so.OrderID
INNER JOIN FuelType ft ON od.FuelTypeID = ft.FuelTypeID;

-- LEFT JOIN - All suppliers and their orders
SELECT s.SupplierName, so.OrderNumber, so.TotalAmount, ISNULL(so.Status, 'No Order') AS Status
FROM Supplier s
LEFT JOIN SupplyOrder so ON s.SupplierID = so.SupplierID;

-- LEFT JOIN - Orders and payments
SELECT so.OrderNumber, so.TotalAmount, p.AmountPaid, p.PaymentMethod, 
       (so.TotalAmount - ISNULL(p.AmountPaid, 0)) AS RemainingAmount
FROM SupplyOrder so
LEFT JOIN Payment p ON so.OrderID = p.OrderID;

-- STEP 6: AGGREGATE FUNCTIONS

-- Summary of all orders
SELECT 
    SUM(TotalAmount) AS TotalOrderAmount,
    AVG(TotalAmount) AS AverageOrderAmount,
    COUNT(*) AS TotalOrders,
    MAX(TotalAmount) AS MaxOrderAmount,
    MIN(TotalAmount) AS MinOrderAmount
FROM SupplyOrder;

-- Orders grouped by status
SELECT Status, COUNT(*) AS OrderCount, SUM(TotalAmount) AS TotalAmount
FROM SupplyOrder
GROUP BY Status;

-- Total quantity by fuel type
SELECT ft.FuelName, SUM(od.Quantity) AS TotalQuantitySupplied, COUNT(od.OrderDetailID) AS TimesOrdered
FROM OrderDetail od
INNER JOIN FuelType ft ON od.FuelTypeID = ft.FuelTypeID
GROUP BY ft.FuelName;

-- Supplier-wise total purchases
SELECT s.SupplierName, COUNT(so.OrderID) AS NumberOfOrders, SUM(so.TotalAmount) AS TotalPurchaseAmount
FROM Supplier s
LEFT JOIN SupplyOrder so ON s.SupplierID = so.SupplierID
GROUP BY s.SupplierName;

-- STEP 7: OPERATORS (AND, OR, LIKE, BETWEEN, IN)

-- AND Operator
SELECT * FROM SupplyOrder WHERE SupplierID = 1 AND Status = 'Delivered';

-- OR Operator
SELECT * FROM SupplyOrder WHERE SupplierID = 1 OR SupplierID = 2;

-- LIKE Operator
SELECT * FROM Supplier WHERE SupplierName LIKE 'P%';
SELECT * FROM Supplier WHERE Email LIKE '%gmail%';

-- BETWEEN Operator
SELECT * FROM SupplyOrder WHERE OrderDate BETWEEN '2025-01-01' AND '2025-01-20';
SELECT * FROM SupplyOrder WHERE TotalAmount BETWEEN 1000000 AND 2000000;

-- IN Operator
SELECT * FROM SupplyOrder WHERE SupplierID IN (1, 2, 4);
SELECT * FROM FuelType WHERE FuelName IN ('Petrol 92', 'Diesel');

-- STEP 8: NESTED QUERIES (Subqueries)

-- Orders with amount greater than average
SELECT OrderNumber, TotalAmount
FROM SupplyOrder
WHERE TotalAmount > (SELECT AVG(TotalAmount) FROM SupplyOrder);

-- Suppliers who have placed orders
SELECT SupplierName
FROM Supplier
WHERE SupplierID IN (SELECT DISTINCT SupplierID FROM SupplyOrder);

-- Suppliers who have NOT placed any order
SELECT SupplierName
FROM Supplier
WHERE SupplierID NOT IN (SELECT DISTINCT SupplierID FROM SupplyOrder WHERE SupplierID IS NOT NULL);

-- Each order with average order amount
SELECT OrderNumber, TotalAmount, (SELECT AVG(TotalAmount) FROM SupplyOrder) AS AvgOrderAmount
FROM SupplyOrder;

-- Orders with fuel type 'Petrol 92'
SELECT DISTINCT so.OrderNumber
FROM SupplyOrder so
WHERE so.OrderID IN (
    SELECT od.OrderID 
    FROM OrderDetail od 
    WHERE od.FuelTypeID IN (
        SELECT ft.FuelTypeID 
        FROM FuelType ft 
        WHERE ft.FuelName = 'Petrol 92'
    )
);

-- STEP 9: VIEWS

-- View 1: Order Summary
CREATE VIEW vw_OrderSummary AS
SELECT 
    so.OrderNumber, 
    so.OrderDate, 
    s.SupplierName, 
    so.TotalAmount, 
    so.Status,
    ISNULL(p.AmountPaid, 0) AS AmountPaid, 
    ISNULL(p.PaymentMethod, 'Not Paid') AS PaymentMethod
FROM SupplyOrder so
INNER JOIN Supplier s ON so.SupplierID = s.SupplierID
LEFT JOIN Payment p ON so.OrderID = p.OrderID;

-- View 2: Stock Status
CREATE VIEW vw_StockStatus AS
SELECT ft.FuelName, i.CurrentStock, i.MinStockLevel, i.MaxStockLevel,
    CASE 
        WHEN i.CurrentStock < i.MinStockLevel THEN 'LOW STOCK'
        WHEN i.CurrentStock > i.MaxStockLevel THEN 'OVER STOCK'
        ELSE 'NORMAL'
    END AS StockStatus
FROM Inventory i
INNER JOIN FuelType ft ON i.FuelTypeID = ft.FuelTypeID;

-- View 3: Supplier Performance
CREATE VIEW vw_SupplierPerformance AS
SELECT s.SupplierName, COUNT(so.OrderID) AS TotalOrders, 
       ISNULL(SUM(so.TotalAmount), 0) AS TotalSupplyValue, ISNULL(AVG(so.TotalAmount), 0) AS AvgOrderValue
FROM Supplier s
LEFT JOIN SupplyOrder so ON s.SupplierID = so.SupplierID
GROUP BY s.SupplierName;

-- View 4: Monthly Summary
CREATE VIEW vw_MonthlySummary AS
SELECT MONTH(OrderDate) AS MonthNumber, DATENAME(MONTH, OrderDate) AS MonthName,
       COUNT(*) AS TotalOrders, SUM(TotalAmount) AS TotalAmount, AVG(TotalAmount) AS AvgAmount
FROM SupplyOrder
GROUP BY MONTH(OrderDate), DATENAME(MONTH, OrderDate);

-- Query the views
SELECT * FROM vw_OrderSummary;
SELECT * FROM vw_StockStatus;
SELECT * FROM vw_SupplierPerformance;
SELECT * FROM vw_MonthlySummary;

-- STEP 10: STORED PROCEDURES

-- Procedure 1: Add a new supplier
CREATE PROCEDURE sp_AddSupplier
    @SupplierName VARCHAR(100),
    @ContactPerson VARCHAR(100),
    @Phone VARCHAR(20),
    @Email VARCHAR(100),
    @City VARCHAR(50)
AS
BEGIN
    INSERT INTO Supplier (SupplierName, ContactPerson, Phone, Email, City)
    VALUES (@SupplierName, @ContactPerson, @Phone, @Email, @City);
    PRINT 'Supplier added successfully!';
END;

-- Execute Procedure 1
EXEC sp_AddSupplier 'BYCO', 'Usman Ahmed', '0304-5678901', 'usman@byco.com', 'Karachi';

-- Procedure 2: Get orders by supplier name
CREATE PROCEDURE sp_GetOrdersBySupplier
    @SupplierName VARCHAR(100)
AS
BEGIN
    SELECT so.OrderNumber, so.OrderDate, so.TotalAmount, so.Status
    FROM SupplyOrder so
    INNER JOIN Supplier s ON so.SupplierID = s.SupplierID
    WHERE s.SupplierName = @SupplierName;
END;

-- Execute Procedure 2
EXEC sp_GetOrdersBySupplier 'PSO';

-- Procedure 3: Get low stock fuels
CREATE PROCEDURE sp_GetLowStockFuels
AS
BEGIN
    SELECT ft.FuelName, i.CurrentStock, i.MinStockLevel, 
           (i.MinStockLevel - i.CurrentStock) AS QuantityToOrder
    FROM Inventory i
    INNER JOIN FuelType ft ON i.FuelTypeID = ft.FuelTypeID
    WHERE i.CurrentStock < i.MinStockLevel;
END;

-- Execute Procedure 3
EXEC sp_GetLowStockFuels;

-- Procedure 4: Place a new order
CREATE PROCEDURE sp_PlaceOrder
    @OrderNumber VARCHAR(50),
    @SupplierID INT,
    @FuelTypeID INT,
    @Quantity DECIMAL(10,2)
AS
BEGIN
    DECLARE @UnitPrice DECIMAL(10,2);
    DECLARE @LineTotal DECIMAL(10,2);
    
    SELECT @UnitPrice = CurrentPrice FROM FuelType WHERE FuelTypeID = @FuelTypeID;
    SET @LineTotal = @Quantity * @UnitPrice;
    
    INSERT INTO SupplyOrder (OrderNumber, SupplierID, TotalQuantity, TotalAmount, Status)
    VALUES (@OrderNumber, @SupplierID, @Quantity, @LineTotal, 'Pending');
    
    DECLARE @NewOrderID INT = SCOPE_IDENTITY();
    
    INSERT INTO OrderDetail (OrderID, FuelTypeID, Quantity, UnitPrice, LineTotal)
    VALUES (@NewOrderID, @FuelTypeID, @Quantity, @UnitPrice, @LineTotal);
    
    PRINT 'Order placed successfully! Order ID: ' + CAST(@NewOrderID AS VARCHAR);
END;

-- Execute Procedure 4
EXEC sp_PlaceOrder 'ORD-006', 2, 2, 2000;

-- Procedure 5: Update order status
CREATE PROCEDURE sp_UpdateOrderStatus
    @OrderNumber VARCHAR(50),
    @NewStatus VARCHAR(20)
AS
BEGIN
    UPDATE SupplyOrder SET Status = @NewStatus WHERE OrderNumber = @OrderNumber;
    PRINT 'Order status updated to: ' + @NewStatus;
END;

-- Execute Procedure 5
EXEC sp_UpdateOrderStatus 'ORD-006', 'Delivered';

-- STEP 11: TRIGGERS

-- Create audit table for trigger
CREATE TABLE OrderAudit (
    AuditID INT PRIMARY KEY IDENTITY(1,1),
    OrderNumber VARCHAR(50),
    DeletedDate DATE DEFAULT GETDATE(),
    DeletedBy VARCHAR(50) DEFAULT SYSTEM_USER
);

-- Trigger 1: Update inventory when order is delivered
CREATE TRIGGER trg_UpdateInventoryOnDelivery
ON SupplyOrder
AFTER UPDATE
AS
BEGIN
    IF UPDATE(Status)
    BEGIN
        UPDATE i
        SET i.CurrentStock = i.CurrentStock + od.Quantity,
            i.LastUpdated = GETDATE()
        FROM Inventory i
        INNER JOIN OrderDetail od ON i.FuelTypeID = od.FuelTypeID
        INNER JOIN inserted ins ON od.OrderID = ins.OrderID
        WHERE ins.Status = 'Delivered';
    END
END;

-- Trigger 2: Log deleted orders
CREATE TRIGGER trg_LogDeletedOrder
ON SupplyOrder
AFTER DELETE
AS
BEGIN
    INSERT INTO OrderAudit (OrderNumber)
    SELECT OrderNumber FROM deleted;
    PRINT 'Order deletion logged in audit table';
END;

-- Test trigger (optional - uncomment to test)
-- DELETE FROM SupplyOrder WHERE OrderNumber = 'ORD-006';
-- SELECT * FROM OrderAudit;

-- STEP 12: UPDATE AND DELETE

-- Update fuel price
UPDATE FuelType SET CurrentPrice = 290.00 WHERE FuelName = 'Petrol 92';

-- Update order status
UPDATE SupplyOrder SET Status = 'Delivered' WHERE OrderNumber = 'ORD-004';

-- Add new column using ALTER TABLE
ALTER TABLE Supplier ADD GSTNumber VARCHAR(50);

-- STEP 13: COMPREHENSIVE REPORTS

-- Report 1: Complete order details with all joins
SELECT so.OrderNumber, so.OrderDate, s.SupplierName, ft.FuelName, od.Quantity, 
       od.UnitPrice, od.LineTotal, so.Status, ISNULL(p.AmountPaid, 0) AS PaidAmount,
       (so.TotalAmount - ISNULL(p.AmountPaid, 0)) AS DueAmount
FROM SupplyOrder so
INNER JOIN Supplier s ON so.SupplierID = s.SupplierID
INNER JOIN OrderDetail od ON so.OrderID = od.OrderID
INNER JOIN FuelType ft ON od.FuelTypeID = ft.FuelTypeID
LEFT JOIN Payment p ON so.OrderID = p.OrderID
ORDER BY so.OrderDate DESC;

-- Report 2: Stock status with values
SELECT ft.FuelName, ft.CurrentPrice, i.CurrentStock, i.MinStockLevel, i.MaxStockLevel,
       (i.CurrentStock * ft.CurrentPrice) AS TotalStockValue,
       CASE 
           WHEN i.CurrentStock < i.MinStockLevel THEN 'URGENT: Need to Order'
           WHEN i.CurrentStock BETWEEN i.MinStockLevel AND i.MaxStockLevel THEN 'OK'
           ELSE 'EXCESS: Reduce Stock'
       END AS Recommendation
FROM Inventory i
INNER JOIN FuelType ft ON i.FuelTypeID = ft.FuelTypeID;

-- Report 3: Top 3 suppliers by order value
SELECT TOP 3 s.SupplierName, COUNT(so.OrderID) AS TotalOrders, 
       SUM(so.TotalAmount) AS TotalSupply, AVG(so.TotalAmount) AS AvgOrderValue
FROM Supplier s
INNER JOIN SupplyOrder so ON s.SupplierID = so.SupplierID
GROUP BY s.SupplierName
ORDER BY TotalSupply DESC;

-- STEP 14: DISPLAY ALL DATA

SELECT '--- SUPPLIERS ---' AS Info;
SELECT * FROM Supplier;

SELECT '--- FUEL TYPES ---' AS Info;
SELECT * FROM FuelType;

SELECT '--- INVENTORY ---' AS Info;
SELECT * FROM Inventory;

SELECT '--- SUPPLY ORDERS ---' AS Info;
SELECT * FROM SupplyOrder;

SELECT '--- ORDER DETAILS ---' AS Info;
SELECT * FROM OrderDetail;

SELECT '--- PAYMENTS ---' AS Info;
SELECT * FROM Payment;




