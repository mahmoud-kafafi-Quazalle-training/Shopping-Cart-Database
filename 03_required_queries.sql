USE ShoppingCartDB;

-- 1. Display all available products.
SELECT *
FROM Products
WHERE StockQuantity > 0;

-- 2. Find products with a price greater than 50.
SELECT *
FROM Products
WHERE Price > 50;

-- 3. Find products where stock quantity is less than 10.
SELECT *
FROM Products
WHERE StockQuantity < 10;

-- 4. Display customers ordered by registration date.
SELECT *
FROM Customers
ORDER BY CreatedAt ASC, Id ASC;

-- 5. Display each customer's name and their active shopping cart.
SELECT
    Customers.FullName,
    Carts.Id AS CartId,
    Carts.Status
FROM Customers
LEFT JOIN Carts
    ON Customers.Id = Carts.CustomerId
    AND Carts.Status = 'Active';

-- 6. Display all products inside a specific shopping cart.
SELECT
    Products.Name,
    Products.Price,
    CartItems.Quantity
FROM CartItems
INNER JOIN Products
    ON CartItems.ProductId = Products.Id
WHERE CartItems.CartId = 1;

-- 7. Find customers who have never created an order.
SELECT Customers.Id, Customers.FullName
FROM Customers
WHERE NOT EXISTS (
    SELECT 1
    FROM Orders
    WHERE Orders.CustomerId = Customers.Id
);

-- 8. Display all orders with customer names and order details.
SELECT
    Orders.Id AS OrderId,
    Customers.FullName,
    Orders.OrderDate,
    Orders.TotalAmount,
    Orders.Status
FROM Orders
INNER JOIN Customers
    ON Orders.CustomerId = Customers.Id;

-- 9. Calculate the total number of products in each cart.
SELECT
    Carts.Id AS CartId,
    COALESCE(SUM(CartItems.Quantity), 0) AS TotalProducts
FROM Carts
LEFT JOIN CartItems
    ON Carts.Id = CartItems.CartId
GROUP BY Carts.Id;

-- 10. Calculate the total price of each shopping cart.
SELECT
    Carts.Id AS CartId,
    COALESCE(SUM(Products.Price * CartItems.Quantity), 0)
        AS TotalPrice
FROM Carts
LEFT JOIN CartItems
    ON Carts.Id = CartItems.CartId
LEFT JOIN Products
    ON CartItems.ProductId = Products.Id
GROUP BY Carts.Id;

-- 11. Find the most frequently purchased products.
SELECT
    Products.Id,
    Products.Name,
    SUM(OrderItems.Quantity) AS TotalPurchased
FROM OrderItems
INNER JOIN Products
    ON OrderItems.ProductId = Products.Id
INNER JOIN Orders
    ON OrderItems.OrderId = Orders.Id
WHERE Orders.Status = 'Paid'
GROUP BY Products.Id, Products.Name
ORDER BY TotalPurchased DESC, Products.Id ASC;

-- 12. Calculate the total paid amount for each customer.
SELECT
    Customers.Id,
    Customers.FullName,
    COALESCE(SUM(Orders.TotalAmount), 0.00) AS TotalSpent
FROM Customers
LEFT JOIN Orders
    ON Orders.CustomerId = Customers.Id
    AND Orders.Status = 'Paid'
GROUP BY Customers.Id, Customers.FullName
ORDER BY Customers.Id;

-- 13. Find customers who have more than one order.
SELECT
    Customers.Id,
    Customers.FullName,
    COUNT(Orders.Id) AS TotalOrders
FROM Customers
INNER JOIN Orders
    ON Customers.Id = Orders.CustomerId
GROUP BY Customers.Id, Customers.FullName
HAVING COUNT(Orders.Id) > 1;

START TRANSACTION;

-- 14. Add a new product.
INSERT INTO Products (Name, Description, Price, StockQuantity)
VALUES ('Power Bank', 'power test ', 85.00, 25);

-- 15. Update a product's price.
UPDATE Products
SET Price = 110.00
WHERE Id = 1;

-- 16. Increase a product's stock quantity.
UPDATE Products
SET StockQuantity = StockQuantity + 10
WHERE Id = 3;

-- 17. Remove a product from a shopping cart.
DELETE FROM CartItems
WHERE CartId = 1 AND ProductId = 2;

-- 18. Delete an abandoned shopping cart.
DELETE FROM Carts
WHERE Id = 5 AND Status = 'Abandoned';

ROLLBACK;

-- 19. Find the customer with the highest total spending.
SELECT
    Customers.Id,
    Customers.FullName,
    SUM(Orders.TotalAmount) AS TotalSpent
FROM Customers
INNER JOIN Orders
    ON Customers.Id = Orders.CustomerId
WHERE Orders.Status = 'Paid'
GROUP BY Customers.Id, Customers.FullName
HAVING SUM(Orders.TotalAmount) = (
    SELECT MAX(CustomerTotal)
    FROM (
        SELECT SUM(TotalAmount) AS CustomerTotal
        FROM Orders
        WHERE Status = 'Paid'
        GROUP BY CustomerId
    ) AS CustomerSpending
);

-- 20. Find the top 3 most expensive products.
SELECT *
FROM Products
ORDER BY Price DESC, Id ASC
LIMIT 3;

-- 21. Find products that have never been added to any shopping cart.
SELECT Products.Id, Products.Name
FROM Products
WHERE NOT EXISTS (
    SELECT 1
    FROM CartItems
    WHERE CartItems.ProductId = Products.Id
);

-- 22. Find the average order value.
SELECT AVG(TotalAmount) AS AverageOrderValue
FROM Orders;

-- 23. Find the total revenue generated from paid orders.
SELECT
    COALESCE(SUM(TotalAmount), 0) AS TotalRevenue
FROM Orders
WHERE Status = 'Paid';
