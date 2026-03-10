# Create the following dummy table in MySQL Workbench using CREATE FUNCTION-
create database product_sales_db;
use product_sales_db;


CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

INSERT INTO Products VALUES
(1, 'Keyboard', 'Electronics', 1200),
(2, 'Mouse', 'Electronics', 800),
(3, 'Chair', 'Furniture', 2500),
(4, 'Desk', 'Furniture', 5500);



CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO Sales VALUES
(1, 1, 4, '2024-01-05'),
(2, 2, 10, '2024-01-06'),
(3, 3, 2, '2024-01-10'),
(4, 4, 1, '2024-01-11');

#Q6. CTE to Calculate Revenue (Revenue = Price × Quantity)

WITH ProductRevenue AS (
    SELECT 
        p.ProductID,
        p.ProductName,
        SUM(p.Price * s.Quantity) AS Revenue
    FROM Products p
    JOIN Sales s 
        ON p.ProductID = s.ProductID
    GROUP BY p.ProductID, p.ProductName
)

SELECT * FROM ProductRevenue
WHERE Revenue > 3000;

#Q7. Create View: vw_CategorySummary

CREATE VIEW vw_CategorySummary AS
SELECT 
    Category,
    COUNT(*) AS TotalProducts,
    AVG(Price) AS AveragePrice
FROM Products
GROUP BY Category;

SELECT * FROM vw_CategorySummary;

#Q8. Create an Updatable View and Update Price

CREATE VIEW vw_ProductBasic AS
SELECT 
    ProductID,
    ProductName,
    Price
FROM Products;

UPDATE vw_ProductBasic
SET Price = 900
WHERE ProductID = 1;

#Q9. Stored Procedure to Get Products by Category

DELIMITER //

CREATE PROCEDURE GetProductsByCategory(IN category_name VARCHAR(50))

BEGIN
    SELECT *
    FROM Products
    WHERE Category = category_name;
END //

DELIMITER ;

CALL GetProductsByCategory('Electronics');

#Q10. AFTER DELETE Trigger to Archive Deleted Products

CREATE TABLE ProductArchive (
    ProductID INT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    DeletedAt TIMESTAMP
);

DELIMITER //

CREATE TRIGGER AfterProductDelete
AFTER DELETE ON Products
FOR EACH ROW

BEGIN
    INSERT INTO ProductArchive
    (ProductID, ProductName, Category, Price, DeletedAt)

    VALUES
    (OLD.ProductID, OLD.ProductName, OLD.Category, OLD.Price, NOW());
END //

DELIMITER ;

DELETE FROM Sales WHERE ProductID = 2;

DELETE FROM Products WHERE ProductID = 2;

SELECT * FROM ProductArchive;