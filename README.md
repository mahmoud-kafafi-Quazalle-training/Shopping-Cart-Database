# Shopping Cart Database

SQL training task for Quazelle. Phase 1 covers database design, relationships, and constraints.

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

Stock validation, active-cart selection and checkout transactions will be implemented in later phases. This phase does not insert sample data.

## Sample data and basic queries

On a fresh schema, run `02_insert_data.sql` once to load 5 customers, 10 products, 5 carts, 10 cart items, 4 orders, and 8 order items. Then open and run `03_required_queries.sql`. Run the write examples (14 through 18) together with their surrounding transaction and rollback. MySQL may still advance an auto-increment counter during a rolled-back insert.

## Joins and aggregations

Cart counts sum quantities, and cart totals use current product prices. Empty carts count as zero. Customer spending, purchase frequency, and revenue use paid orders. Spending shows zero for customers without paid orders. Order counts and average order value include every order status.
