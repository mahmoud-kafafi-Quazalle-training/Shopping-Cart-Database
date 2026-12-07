CREATE DATABASE IF NOT EXISTS ShoppingCartDB;

USE ShoppingCartDB;

CREATE TABLE Customers (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    CreatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Products (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Price DECIMAL(10, 2) NOT NULL,
    StockQuantity INT NOT NULL DEFAULT 0,

    CHECK (Price >= 0),
    CHECK (StockQuantity >= 0)
) ENGINE=InnoDB;

CREATE TABLE Carts (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    CustomerId INT NOT NULL,
    CreatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',

    FOREIGN KEY (CustomerId) REFERENCES Customers(Id),
    CHECK (Status IN ('Active', 'Completed', 'Abandoned')),
    UNIQUE KEY OneActiveCartPerCustomer ((CASE WHEN Status = 'Active' THEN CustomerId END))
) ENGINE=InnoDB;

CREATE TABLE CartItems (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    CartId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,

    FOREIGN KEY (CartId) REFERENCES Carts(Id)
        ON DELETE CASCADE,
    FOREIGN KEY (ProductId) REFERENCES Products(Id),

    UNIQUE (CartId, ProductId),
    CHECK (Quantity > 0)
) ENGINE=InnoDB;

CREATE TABLE Orders (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    CustomerId INT NOT NULL,
    OrderDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    TotalAmount DECIMAL(12, 2) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending',

    FOREIGN KEY (CustomerId) REFERENCES Customers(Id),

    CHECK (TotalAmount >= 0),
    CHECK (Status IN ('Pending', 'Paid', 'Cancelled'))
) ENGINE=InnoDB;

CREATE TABLE OrderItems (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL,

    FOREIGN KEY (OrderId) REFERENCES Orders(Id),
    FOREIGN KEY (ProductId) REFERENCES Products(Id),

    CHECK (Quantity > 0),
    CHECK (UnitPrice >= 0)
) ENGINE=InnoDB;
