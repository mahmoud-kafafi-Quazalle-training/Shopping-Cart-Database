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

-- 20. Find the top 3 most expensive products.
SELECT *
FROM Products
ORDER BY Price DESC, Id ASC
LIMIT 3;
