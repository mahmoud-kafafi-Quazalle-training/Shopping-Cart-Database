USE ShoppingCartDB;

INSERT INTO Customers (Id, FullName, Email)
VALUES
    (1, 'Mahmoud Kafafi', 'mahmoud@example.com'),
    (2, 'Ahmad Ali', 'ahmad@example.com'),
    (3, 'Omar Hassan', 'omar@example.com'),
    (4, 'Sara Khaled', 'sara@example.com'),
    (5, 'Noor Mohammed', 'noor@example.com');

INSERT INTO Products (Id, Name, Description, Price, StockQuantity)
VALUES
    (1, 'Keyboard', 'Mechanical keyboard', 100.00, 20),
    (2, 'Mouse', 'Wireless mouse', 50.00, 30),
    (3, 'Headset', 'Gaming headset', 150.00, 5),
    (4, 'Monitor', '24-inch monitor', 350.00, 8),
    (5, 'USB Flash Drive', '64GB USB drive', 20.00, 50),
    (6, 'HDMI Cable', '2-meter HDMI cable', 30.00, 15),
    (7, 'Laptop Stand', 'Adjustable laptop stand', 75.00, 7),
    (8, 'Mouse Pad', 'Gaming mouse pad', 15.00, 40),
    (9, 'Webcam', 'Full HD webcam', 120.00, 4),
    (10, 'Speaker', 'Bluetooth speaker', 90.00, 0);

INSERT INTO Carts (Id, CustomerId, Status)
VALUES
    (1, 1, 'Active'),
    (2, 2, 'Completed'),
    (3, 3, 'Active'),
    (4, 4, 'Active'),
    (5, 5, 'Abandoned');

INSERT INTO CartItems (Id, CartId, ProductId, Quantity)
VALUES
    (1, 1, 1, 2),
    (2, 1, 2, 3),
    (3, 2, 4, 1),
    (4, 2, 6, 2),
    (5, 3, 3, 1),
    (6, 3, 5, 2),
    (7, 4, 7, 1),
    (8, 4, 8, 3),
    (9, 5, 2, 1),
    (10, 5, 5, 2);

INSERT INTO Orders (Id, CustomerId, TotalAmount, Status)
VALUES
    (1, 1, 200.00, 'Paid'),
    (2, 1, 190.00, 'Paid'),
    (3, 2, 410.00, 'Pending'),
    (4, 3, 105.00, 'Cancelled');

INSERT INTO OrderItems (Id, OrderId, ProductId, Quantity, UnitPrice)
VALUES
    (1, 1, 1, 1, 100.00),
    (2, 1, 2, 2, 50.00),
    (3, 2, 3, 1, 150.00),
    (4, 2, 5, 2, 20.00),
    (5, 3, 4, 1, 350.00),
    (6, 3, 6, 2, 30.00),
    (7, 4, 7, 1, 75.00),
    (8, 4, 8, 2, 15.00);
