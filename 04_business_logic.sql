USE ShoppingCartDB;

DELIMITER $$

-- Challenge 1: Add to Cart (includes stock validation).
CREATE PROCEDURE AddToCart(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_customer_id INT DEFAULT NULL;
    DECLARE v_cart_id INT DEFAULT NULL;
    DECLARE v_stock INT DEFAULT NULL;
    DECLARE v_current_quantity INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    -- Serialize cart operations for the same customer.
    SELECT Id INTO v_customer_id
    FROM Customers
    WHERE Id = p_customer_id
    FOR UPDATE;

    IF v_customer_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer not found';
    END IF;

    SELECT Id INTO v_cart_id
    FROM Carts
    WHERE CustomerId = p_customer_id AND Status = 'Active'
    FOR UPDATE;

    IF v_cart_id IS NULL THEN
        INSERT INTO Carts (CustomerId, Status)
        VALUES (p_customer_id, 'Active');

        SET v_cart_id = LAST_INSERT_ID();
    END IF;

    SELECT StockQuantity INTO v_stock
    FROM Products
    WHERE Id = p_product_id
    FOR UPDATE;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Product not found';
    END IF;

    -- A missing cart item means that its current quantity is zero.
    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_current_quantity = 0;

        SELECT Quantity INTO v_current_quantity
        FROM CartItems
        WHERE CartId = v_cart_id AND ProductId = p_product_id
        FOR UPDATE;
    END;

    -- Challenge 4: Validate the total requested quantity.
    IF p_quantity > v_stock - v_current_quantity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Not enough stock';
    END IF;

    -- UNIQUE (CartId, ProductId) prevents duplicate cart items.
    INSERT INTO CartItems (CartId, ProductId, Quantity)
    VALUES (v_cart_id, p_product_id, p_quantity)
    ON DUPLICATE KEY UPDATE Quantity = Quantity + p_quantity;

    COMMIT;
END$$

-- Challenge 2: Remove a product from the customer's active cart.
CREATE PROCEDURE RemoveFromCart(
    IN p_customer_id INT,
    IN p_product_id INT
)
BEGIN
    DECLARE v_customer_id INT DEFAULT NULL;
    DECLARE v_cart_id INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Id INTO v_customer_id
    FROM Customers
    WHERE Id = p_customer_id
    FOR UPDATE;

    IF v_customer_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer not found';
    END IF;

    SELECT Id INTO v_cart_id
    FROM Carts
    WHERE CustomerId = p_customer_id AND Status = 'Active'
    FOR UPDATE;

    IF v_cart_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Active cart not found';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Products WHERE Id = p_product_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Product not found';
    END IF;

    DELETE FROM CartItems
    WHERE CartId = v_cart_id AND ProductId = p_product_id;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Product not found in cart';
    END IF;

    COMMIT;
END$$

-- Challenge 3: Convert an active cart into an order atomically.
CREATE PROCEDURE Checkout(
    IN p_customer_id INT,
    IN p_cart_id INT
)
BEGIN
    DECLARE v_customer_id INT DEFAULT NULL;
    DECLARE v_cart_id INT DEFAULT NULL;
    DECLARE v_order_id INT;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10, 2);
    DECLARE v_total DECIMAL(30, 2) DEFAULT 0;
    DECLARE v_done BOOLEAN DEFAULT FALSE;

    DECLARE cart_cursor CURSOR FOR
        SELECT ProductId, Quantity
        FROM CartItems
        WHERE CartId = p_cart_id
        ORDER BY ProductId
        FOR UPDATE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Id INTO v_customer_id
    FROM Customers
    WHERE Id = p_customer_id
    FOR UPDATE;

    IF v_customer_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer not found';
    END IF;

    SELECT Id INTO v_cart_id
    FROM Carts
    WHERE Id = p_cart_id
        AND CustomerId = p_customer_id
        AND Status = 'Active'
    FOR UPDATE;

    IF v_cart_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Active cart not found';
    END IF;

    OPEN cart_cursor;
    FETCH cart_cursor INTO v_product_id, v_quantity;

    IF v_done THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cart is empty';
    END IF;

    INSERT INTO Orders (CustomerId, TotalAmount, Status)
    VALUES (p_customer_id, 0, 'Pending');

    SET v_order_id = LAST_INSERT_ID();
    checkout_loop: LOOP
        IF v_done THEN
            LEAVE checkout_loop;
        END IF;

        SET v_stock = NULL;
        SET v_price = NULL;

        -- Lock the product and read its current price and stock.
        SELECT StockQuantity, Price INTO v_stock, v_price
        FROM Products
        WHERE Id = v_product_id
        FOR UPDATE;

        -- Challenge 4: Recheck stock before buying each product.
        IF v_quantity IS NULL OR v_quantity <= 0
            OR v_stock IS NULL OR v_price IS NULL
            OR v_stock < v_quantity THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Not enough stock or invalid quantity for checkout';
        END IF;

        INSERT INTO OrderItems (OrderId, ProductId, Quantity, UnitPrice)
        VALUES (v_order_id, v_product_id, v_quantity, v_price);

        UPDATE Products
        SET StockQuantity = StockQuantity - v_quantity
        WHERE Id = v_product_id;

        SET v_total = v_total + (v_price * v_quantity);

        -- Orders.TotalAmount uses DECIMAL(12, 2).
        IF v_total > 9999999999.99 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Order total exceeds the supported amount';
        END IF;

        FETCH cart_cursor INTO v_product_id, v_quantity;
    END LOOP;

    CLOSE cart_cursor;

    UPDATE Orders
    SET TotalAmount = v_total
    WHERE Id = v_order_id;

    UPDATE Carts
    SET Status = 'Completed'
    WHERE Id = p_cart_id;

    COMMIT;

    SELECT v_order_id AS OrderId,
           v_total AS TotalAmount,
           'Checkout completed successfully' AS Message;
END$$

DELIMITER ;
