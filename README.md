# Shopping Cart Database

SQL training task for Quazelle covering database design, sample data, 23 queries, and transactional cart operations.

## Setup

- MySQL Server 8.0.40.
- MySQL Workbench.
- SQL, Git and GitHub.

Start the local MySQL Server, open a connection in Workbench, and open `01_create_database.sql`. Execute the script once against a fresh database. It creates and selects `ShoppingCartDB`, then creates six InnoDB tables. If the tables already exist, do not drop them or rerun the creation statements; inspect the existing schema instead.

To inspect the schema, run:

```sql
USE ShoppingCartDB;
SHOW TABLES;
SHOW CREATE TABLE CartItems;

SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL;

SELECT TABLE_NAME, ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE();
```

## Tables and relationships

| Table | Purpose |
| --- | --- |
| Customers | Customer details and registration date |
| Products | Product details, current prices and stock |
| Carts | Customer shopping carts and their status |
| CartItems | Products and quantities in each cart |
| Orders | Customer orders, totals and status |
| OrderItems | Products, quantities and purchase-time unit prices |

Each customer can have many carts and orders. Each cart can contain many cart items, and each order can contain many order items. Each product can appear in many cart items and order items. Each item references one parent cart or order and one product.

```mermaid
erDiagram
    Customers ||--o{ Carts : owns
    Customers ||--o{ Orders : places
    Carts ||--o{ CartItems : contains
    Products ||--o{ CartItems : appears_in
    Orders ||--o{ OrderItems : contains
    Products ||--o{ OrderItems : appears_in
```

CartItems and OrderItems connect carts and orders to products. UnitPrice in OrderItems preserves the price at purchase time even if the current product price changes.

## Constraints

- Primary keys use AUTO_INCREMENT to identify each row.
- Foreign keys require valid related rows.
- NOT NULL marks required fields. UNIQUE prevents duplicate customer emails and duplicate product lines in a cart.
- CHECK requires positive item quantities, nonnegative prices, stock and order totals, and valid cart and order statuses.
- Timestamps and initial statuses have defaults.
- Deleting a cart cascades to its cart items. Other foreign keys restrict deletion of referenced rows.

A unique functional index on Carts allows one active cart per customer. It indexes the customer ID for active carts and NULL for other carts, so a customer can keep multiple completed or abandoned carts.

## Sample data and basic queries

On a fresh schema, run `02_insert_data.sql` once to load 5 customers, 10 products, 5 carts, 10 cart items, 4 orders, and 8 order items. Then open and run `03_required_queries.sql`. Run the write examples (14 through 18) together with their surrounding transaction and rollback. MySQL may still advance an auto-increment counter during a rolled-back insert.

## Joins and aggregations

Cart counts sum quantities, and cart totals use current product prices. Empty carts count as zero. Customer spending, purchase frequency, and revenue use paid orders. Spending shows zero for customers without paid orders. Order counts and average order value include every order status.

## Business logic

Run `04_business_logic.sql` after creating the tables. For an existing Phase 4 database, check for customers with multiple active carts and resolve any conflicts before adding the new index. Apply this statement once in ShoppingCartDB to upgrade the existing schema.

```sql
ALTER TABLE Carts
    ADD UNIQUE KEY OneActiveCartPerCustomer
    ((CASE WHEN Status = 'Active' THEN CustomerId END));
```

Use these calls in a test database to try the procedures. Replace the IDs with those in your schema.

```sql
CALL AddToCart(1, 3, 2);    -- Customer, product, quantity
CALL RemoveFromCart(1, 3);   -- Customer, product
CALL Checkout(1, 1);         -- Customer, cart
```

- `AddToCart` creates an active cart when needed and increases the existing line quantity if the product is already in the cart. It checks the combined quantity against stock. Stock is deducted at checkout.
- `RemoveFromCart` removes a line from the customer's active cart. It raises an error if the product or line is missing.
- `Checkout` verifies cart ownership and status, checks stock under row locks, creates a Pending order, stores the current prices in the order lines, deducts stock, and marks the cart Completed.

Call each procedure outside an existing transaction. Each call starts its own transaction. The customer and cart locks serialize operations for that customer, and checkout locks each product before checking and updating its stock, in product ID order. Successful calls commit. SQL exceptions roll back the transaction and return the error to the caller.

### What happens if checkout fails halfway?

The exception handler rolls back the order, order items, stock deductions, and cart status changes made by the attempt. It sends the error back to the caller.

### What happens if a customer tries to checkout an empty cart?

Checkout raises the Cart is empty error before creating an order and rolls back the transaction.

### Why do we store UnitPrice in OrderItems?

It records the product price at checkout. If the catalog price changes later, the order line and total still reflect the price recorded at checkout.
