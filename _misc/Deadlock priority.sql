/*
https://www.sqlservercentral.com/articles/understanding-deadlock-victim-selection-in-sql-server
*/

USE master;
GO

DROP DATABASE IF EXISTS DeadlockDemo;
GO

CREATE DATABASE DeadlockDemo;
GO

USE DeadlockDemo;
GO

CREATE TABLE dbo.Orders (
    OrderID INT IDENTITY CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED,
    ProductName NVARCHAR(50) NULL,
    Quantity INT NULL
);
GO

CREATE TABLE dbo.Inventory (
    ProductID INT IDENTITY CONSTRAINT PK_Inventory PRIMARY KEY CLUSTERED,
    ProductName NVARCHAR(50) NULL,
    Stock INT NULL
);
GO

INSERT INTO dbo.Orders (ProductName, Quantity)
VALUES ('Laptop', 5),
    ('Monitor', 10),
    ('Keyboard', 15);
GO

INSERT INTO dbo.Inventory (ProductName, Stock)
VALUES ('Laptop', 20),
    ('Monitor', 30),
    ('Keyboard', 50);
GO

USE DeadlockDemo;
BEGIN TRAN;

-- Step 1: Lock Orders rows
UPDATE dbo.Orders
SET Quantity = Quantity + 1
WHERE OrderID IN (1,2);
-- Pause here before next update to simulate deadlock

-- Step 2: Attempt to update Inventory
UPDATE dbo.Inventory
SET Stock = Stock - 1
WHERE ProductID = 1;

-- COMMIT TRAN is not executed yet; wait for deadlock resolution

USE DeadlockDemo;
BEGIN TRAN;

-- Step 1: Lock Inventory row
UPDATE dbo.Inventory
SET Stock = Stock - 1
WHERE ProductID = 1;
-- Pause here before next update to simulate deadlock

-- Step 2: Attempt to update Orders
UPDATE dbo.Orders
SET Quantity = Quantity + 1
WHERE OrderID IN (1,2);

-- COMMIT TRAN is not executed yet; wait for deadlock resolution

SET DEADLOCK_PRIORITY HIGH;
BEGIN TRAN;

UPDATE dbo.Inventory
SET Stock = Stock - 1
WHERE ProductID = 1;

UPDATE dbo.Orders
SET Quantity = Quantity + 1
WHERE OrderID IN (1,2);

SELECT * FROM dbo.Orders;
SELECT * FROM dbo.Inventory;
GO
