-- =============================================================================
-- Meridian Market — Database Schema
-- Dialect : PostgreSQL 13+
-- Purpose : Table definitions for the SQL practice dataset.
--
-- Meridian Market is a fictional online + in-store retailer that sells
-- electronics, home goods, books, sports gear and more to customers in
-- six countries. The data covers two full years of orders (2023–2024).
--
-- Entity overview
--   categories   1 ──< products >── 1 suppliers
--   customers    1 ──< orders   >── 0..1 employees (sales rep)
--   orders       1 ──< order_items >── 1 products
--   orders       1 ──< payments
--   employees    1 ──< employees (manager_id, self-reference)
--   customers    1 ──< reviews  >── 1 products
--
-- Run this file on its own to create empty tables, or run
-- setup/database_setup.sql to create the tables AND load all data.
-- =============================================================================

DROP TABLE IF EXISTS reviews     CASCADE;
DROP TABLE IF EXISTS payments    CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders      CASCADE;
DROP TABLE IF EXISTS employees   CASCADE;
DROP TABLE IF EXISTS customers   CASCADE;
DROP TABLE IF EXISTS products    CASCADE;
DROP TABLE IF EXISTS suppliers   CASCADE;
DROP TABLE IF EXISTS categories  CASCADE;

-- -----------------------------------------------------------------------------
-- categories: product groupings (Electronics, Books, ...)
-- -----------------------------------------------------------------------------
CREATE TABLE categories (
    category_id    INTEGER      PRIMARY KEY,
    category_name  VARCHAR(50)  NOT NULL UNIQUE,
    description    VARCHAR(200)
);

-- -----------------------------------------------------------------------------
-- suppliers: companies that supply products
-- -----------------------------------------------------------------------------
CREATE TABLE suppliers (
    supplier_id    INTEGER      PRIMARY KEY,
    supplier_name  VARCHAR(100) NOT NULL,
    contact_email  VARCHAR(100),                 -- may be NULL
    country        VARCHAR(50)  NOT NULL,
    city           VARCHAR(50)  NOT NULL
);

-- -----------------------------------------------------------------------------
-- products: items for sale
-- -----------------------------------------------------------------------------
CREATE TABLE products (
    product_id       INTEGER       PRIMARY KEY,
    product_name     VARCHAR(100)  NOT NULL,
    category_id      INTEGER       NOT NULL REFERENCES categories (category_id),
    supplier_id      INTEGER       REFERENCES suppliers (supplier_id),  -- may be NULL (house brand)
    unit_price       NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),     -- current list price
    cost_price       NUMERIC(10,2) NOT NULL CHECK (cost_price > 0),     -- what we pay the supplier
    stock_quantity   INTEGER       NOT NULL CHECK (stock_quantity >= 0),
    launch_date      DATE          NOT NULL,
    is_discontinued  BOOLEAN       NOT NULL DEFAULT FALSE
);

-- -----------------------------------------------------------------------------
-- customers: people who have signed up
-- -----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id    INTEGER      PRIMARY KEY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(25),                  -- may be NULL
    gender         CHAR(1)      CHECK (gender IN ('M', 'F')),  -- may be NULL (not disclosed)
    date_of_birth  DATE,                         -- may be NULL
    city           VARCHAR(50)  NOT NULL,
    state          VARCHAR(50),                  -- may be NULL (not every country uses states)
    country        VARCHAR(50)  NOT NULL,
    signup_date    DATE         NOT NULL,
    loyalty_tier   VARCHAR(10)  CHECK (loyalty_tier IN ('Bronze', 'Silver', 'Gold', 'Platinum'))
                                                 -- NULL = not enrolled in loyalty program
);

-- -----------------------------------------------------------------------------
-- employees: staff; manager_id points to another employee (self-reference)
-- -----------------------------------------------------------------------------
CREATE TABLE employees (
    employee_id  INTEGER       PRIMARY KEY,
    first_name   VARCHAR(50)   NOT NULL,
    last_name    VARCHAR(50)   NOT NULL,
    email        VARCHAR(100)  NOT NULL UNIQUE,
    job_title    VARCHAR(60)   NOT NULL,
    department   VARCHAR(40)   NOT NULL,
    manager_id   INTEGER       REFERENCES employees (employee_id),  -- NULL for the CEO
    hire_date    DATE          NOT NULL,
    salary       NUMERIC(10,2) NOT NULL
);

-- -----------------------------------------------------------------------------
-- orders: one row per customer order
-- -----------------------------------------------------------------------------
CREATE TABLE orders (
    order_id          INTEGER       PRIMARY KEY,
    customer_id       INTEGER       NOT NULL REFERENCES customers (customer_id),
    employee_id       INTEGER       REFERENCES employees (employee_id),  -- NULL for self-service web/mobile orders
    order_date        DATE          NOT NULL,
    shipped_date      DATE,                      -- NULL if not shipped yet / cancelled
    status            VARCHAR(15)   NOT NULL
                      CHECK (status IN ('Processing', 'Shipped', 'Delivered', 'Cancelled', 'Returned')),
    channel           VARCHAR(10)   NOT NULL CHECK (channel IN ('Web', 'Mobile', 'In-Store')),
    shipping_city     VARCHAR(50)   NOT NULL,
    shipping_country  VARCHAR(50)   NOT NULL,
    shipping_cost     NUMERIC(8,2)  NOT NULL DEFAULT 0,
    discount_code     VARCHAR(20)                -- NULL if no promo code used
);

-- -----------------------------------------------------------------------------
-- order_items: line items of each order
-- unit_price is the price at the time of sale (may differ from products.unit_price)
-- discount is a fraction: 0.10 = 10% off the line
-- -----------------------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id  INTEGER       PRIMARY KEY,
    order_id       INTEGER       NOT NULL REFERENCES orders (order_id),
    product_id     INTEGER       NOT NULL REFERENCES products (product_id),
    quantity       INTEGER       NOT NULL CHECK (quantity > 0),
    unit_price     NUMERIC(10,2) NOT NULL,
    discount       NUMERIC(4,2)  NOT NULL DEFAULT 0 CHECK (discount BETWEEN 0 AND 1)
);

-- -----------------------------------------------------------------------------
-- payments: money received for an order (an order can be split across methods)
-- Cancelled orders have no payment rows.
-- -----------------------------------------------------------------------------
CREATE TABLE payments (
    payment_id      INTEGER       PRIMARY KEY,
    order_id        INTEGER       NOT NULL REFERENCES orders (order_id),
    payment_date    DATE          NOT NULL,
    payment_method  VARCHAR(20)   NOT NULL
                    CHECK (payment_method IN ('Credit Card', 'Debit Card', 'PayPal', 'Gift Card', 'Cash')),
    amount          NUMERIC(10,2) NOT NULL CHECK (amount > 0)
);

-- -----------------------------------------------------------------------------
-- reviews: product ratings left by customers (1–5 stars)
-- -----------------------------------------------------------------------------
CREATE TABLE reviews (
    review_id    INTEGER  PRIMARY KEY,
    product_id   INTEGER  NOT NULL REFERENCES products (product_id),
    customer_id  INTEGER  NOT NULL REFERENCES customers (customer_id),
    rating       SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_date  DATE     NOT NULL,
    review_text  VARCHAR(500)                    -- NULL = star rating only, no text
);

-- Helpful indexes on foreign keys (PostgreSQL does not create these automatically)
CREATE INDEX idx_products_category    ON products    (category_id);
CREATE INDEX idx_products_supplier    ON products    (supplier_id);
CREATE INDEX idx_orders_customer      ON orders      (customer_id);
CREATE INDEX idx_orders_employee      ON orders      (employee_id);
CREATE INDEX idx_orders_order_date    ON orders      (order_date);
CREATE INDEX idx_order_items_order    ON order_items (order_id);
CREATE INDEX idx_order_items_product  ON order_items (product_id);
CREATE INDEX idx_payments_order       ON payments    (order_id);
CREATE INDEX idx_reviews_product      ON reviews     (product_id);
CREATE INDEX idx_reviews_customer     ON reviews     (customer_id);
