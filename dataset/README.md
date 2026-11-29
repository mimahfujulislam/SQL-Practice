# 📦 Meridian Market Dataset

**Meridian Market** is a fictional retailer that sells through its website, a mobile app and physical stores to customers in six countries. The dataset covers **two full years of trading (1 Jan 2023 – 31 Dec 2024)** and is designed to feel like a real company database: it has seasonality (a November/December peak), year-over-year growth, promo codes, returns, split payments, a management hierarchy, and deliberately placed `NULL`s and edge cases.

All people, companies and email addresses are invented. Emails use reserved `example.*` domains.

## Files

| File | Purpose |
|------|---------|
| [`schema.sql`](schema.sql) | `CREATE TABLE` statements with keys, constraints, indexes and column comments |
| [`csv/`](csv) | One CSV per table (header row, UTF-8, empty field = `NULL`) |
| [`../setup/database_setup.sql`](../setup/database_setup.sql) | Schema **+ all data** as `INSERT`s — the one-file setup |
| [`../setup/load_from_csv.sql`](../setup/load_from_csv.sql) | Builds the schema and loads the CSVs with `\copy` |

## Tables at a glance

| Table | Rows | Description |
|-------|-----:|-------------|
| `categories` | 8 | Product categories |
| `suppliers` | 12 | Companies supplying products |
| `products` | 60 | Items for sale (price, cost, stock, launch date) |
| `customers` | 260 | Registered customers |
| `employees` | 18 | Staff, including a management hierarchy |
| `orders` | 1,697 | Order headers (date, status, channel, shipping) |
| `order_items` | 3,444 | Order lines (product, quantity, price paid, discount) |
| `payments` | 1,719 | Payments received (orders can be split across methods) |
| `reviews` | 585 | 1–5 star product reviews |

## Entity-relationship diagram

```mermaid
erDiagram
    categories  ||--o{ products    : "contains"
    suppliers   |o--o{ products    : "supplies"
    customers   ||--o{ orders      : "places"
    employees   |o--o{ orders      : "handles"
    employees   |o--o{ employees   : "manages"
    orders      ||--|{ order_items : "has"
    products    ||--o{ order_items : "sold as"
    orders      ||--o{ payments    : "paid by"
    customers   ||--o{ reviews     : "writes"
    products    ||--o{ reviews     : "receives"

    categories {
        int category_id PK
        string category_name
        string description
    }
    suppliers {
        int supplier_id PK
        string supplier_name
        string contact_email
        string country
        string city
    }
    products {
        int product_id PK
        string product_name
        int category_id FK
        int supplier_id FK
        numeric unit_price
        numeric cost_price
        int stock_quantity
        date launch_date
        bool is_discontinued
    }
    customers {
        int customer_id PK
        string first_name
        string last_name
        string email
        string phone
        char gender
        date date_of_birth
        string city
        string state
        string country
        date signup_date
        string loyalty_tier
    }
    employees {
        int employee_id PK
        string first_name
        string last_name
        string email
        string job_title
        string department
        int manager_id FK
        date hire_date
        numeric salary
    }
    orders {
        int order_id PK
        int customer_id FK
        int employee_id FK
        date order_date
        date shipped_date
        string status
        string channel
        string shipping_city
        string shipping_country
        numeric shipping_cost
        string discount_code
    }
    order_items {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        numeric unit_price
        numeric discount
    }
    payments {
        int payment_id PK
        int order_id FK
        date payment_date
        string payment_method
        numeric amount
    }
    reviews {
        int review_id PK
        int product_id FK
        int customer_id FK
        smallint rating
        date review_date
        string review_text
    }
```

## Relationships explained

| Relationship | Type | Join condition | Notes |
|--------------|------|----------------|-------|
| category → products | 1 : many | `products.category_id = categories.category_id` | Every product has a category |
| supplier → products | 0..1 : many | `products.supplier_id = suppliers.supplier_id` | `supplier_id` is **NULL** for 3 house-brand products |
| customer → orders | 1 : many | `orders.customer_id = customers.customer_id` | 34 customers have **never ordered** |
| employee → orders | 0..1 : many | `orders.employee_id = employees.employee_id` | **NULL** for self-service web/mobile orders |
| employee → employee | self-reference | `e.manager_id = m.employee_id` | CEO has `manager_id` **NULL**; up to 4 levels deep |
| order → order_items | 1 : many | `order_items.order_id = orders.order_id` | 1–5 lines per order |
| product → order_items | 1 : many | `order_items.product_id = products.product_id` | 2 products have **never sold** |
| order → payments | 1 : 0..many | `payments.order_id = orders.order_id` | Cancelled orders have **no** payment; ~10% of orders are split (Gift Card + another method) |
| customer / product → reviews | 1 : many | `reviews.customer_id`, `reviews.product_id` | At most one review per customer per product |

## Data dictionary

### `categories`
| Column | Type | Notes |
|--------|------|-------|
| `category_id` | INTEGER | Primary key |
| `category_name` | VARCHAR(50) | Unique: Electronics, Home & Kitchen, Books, Sports & Outdoors, Beauty & Personal Care, Toys & Games, Office Supplies, Grocery & Gourmet |
| `description` | VARCHAR(200) | Short description |

### `suppliers`
| Column | Type | Notes |
|--------|------|-------|
| `supplier_id` | INTEGER | Primary key |
| `supplier_name` | VARCHAR(100) | |
| `contact_email` | VARCHAR(100) | **NULL** for 2 suppliers |
| `country`, `city` | VARCHAR(50) | 8 countries |

### `products`
| Column | Type | Notes |
|--------|------|-------|
| `product_id` | INTEGER | Primary key |
| `product_name` | VARCHAR(100) | |
| `category_id` | INTEGER | FK → `categories` |
| `supplier_id` | INTEGER | FK → `suppliers`, **nullable** (house brand) |
| `unit_price` | NUMERIC(10,2) | **Current** list price (2024 price) |
| `cost_price` | NUMERIC(10,2) | Purchase cost from supplier |
| `stock_quantity` | INTEGER | Units on hand (0 for discontinued items) |
| `launch_date` | DATE | Product can only be sold on/after this date |
| `is_discontinued` | BOOLEAN | 5 products; no sales after May 2024 |

### `customers`
| Column | Type | Notes |
|--------|------|-------|
| `customer_id` | INTEGER | Primary key |
| `first_name`, `last_name` | VARCHAR(50) | Includes names with apostrophes and umlauts (`O'Brien`, `Müller`) |
| `email` | VARCHAR(100) | Unique |
| `phone` | VARCHAR(25) | **NULL** for ~19%; international format e.g. `+44 512 334 9081` |
| `gender` | CHAR(1) | `M`, `F`, or **NULL** (not disclosed) |
| `date_of_birth` | DATE | **NULL** for ~10% |
| `city` | VARCHAR(50) | 31 cities |
| `state` | VARCHAR(50) | **NULL** for UK and Germany |
| `country` | VARCHAR(50) | USA, Canada, UK, Germany, India, Australia |
| `signup_date` | DATE | 2021-01 to 2024-12 |
| `loyalty_tier` | VARCHAR(10) | Bronze / Silver / Gold / Platinum, **NULL** = not enrolled |

### `employees`
| Column | Type | Notes |
|--------|------|-------|
| `employee_id` | INTEGER | Primary key |
| `first_name`, `last_name`, `email` | VARCHAR | |
| `job_title` | VARCHAR(60) | e.g. Sales Associate, Warehouse Manager |
| `department` | VARCHAR(40) | Executive, Sales, Operations, Support |
| `manager_id` | INTEGER | FK → `employees.employee_id`; **NULL** for the CEO |
| `hire_date` | DATE | Employees only handle orders after being hired |
| `salary` | NUMERIC(10,2) | Annual salary |

### `orders`
| Column | Type | Notes |
|--------|------|-------|
| `order_id` | INTEGER | Primary key, increases with `order_date` |
| `customer_id` | INTEGER | FK → `customers` (always after the customer's `signup_date`) |
| `employee_id` | INTEGER | FK → `employees`; set for In-Store orders and ~8% of online orders (phone-assisted) |
| `order_date` | DATE | 2023-01-01 to 2024-12-31 |
| `shipped_date` | DATE | **NULL** for Processing and Cancelled orders; same day for In-Store |
| `status` | VARCHAR(15) | `Delivered`, `Shipped`, `Processing`, `Cancelled`, `Returned` |
| `channel` | VARCHAR(10) | `Web`, `Mobile`, `In-Store` |
| `shipping_city`, `shipping_country` | VARCHAR(50) | Usually the customer's city; ~8% ship elsewhere in the same country |
| `shipping_cost` | NUMERIC(8,2) | 0 for In-Store and orders ≥ 100; otherwise 4.99 / 7.99 / 9.99 |
| `discount_code` | VARCHAR(20) | **NULL** if none. `WELCOME10`, `LOYAL5`, `SUMMER15` (Jun–Aug), `BFRIDAY25` (late Nov), `HOLIDAY20` (Dec) |

### `order_items`
| Column | Type | Notes |
|--------|------|-------|
| `order_item_id` | INTEGER | Primary key |
| `order_id` | INTEGER | FK → `orders` |
| `product_id` | INTEGER | FK → `products` |
| `quantity` | INTEGER | 1–5 |
| `unit_price` | NUMERIC(10,2) | Price **at time of sale**. 2023 prices are 5% lower than current list prices |
| `discount` | NUMERIC(4,2) | Fraction (0.10 = 10% off). Equals the promo-code percentage when a code was used |

### `payments`
| Column | Type | Notes |
|--------|------|-------|
| `payment_id` | INTEGER | Primary key |
| `order_id` | INTEGER | FK → `orders` |
| `payment_date` | DATE | Same day as order (PayPal sometimes +1 day) |
| `payment_method` | VARCHAR(20) | Credit Card, Debit Card, PayPal, Gift Card, Cash (In-Store only) |
| `amount` | NUMERIC(10,2) | Sum of an order's payments = merchandise total + shipping |

### `reviews`
| Column | Type | Notes |
|--------|------|-------|
| `review_id` | INTEGER | Primary key, in date order |
| `product_id` | INTEGER | FK → `products` |
| `customer_id` | INTEGER | FK → `customers` (reviewer bought the product in a delivered order) |
| `rating` | SMALLINT | 1–5 |
| `review_date` | DATE | |
| `review_text` | VARCHAR(500) | **NULL** for star-only reviews (~30%) |

## Business rules used throughout the problems

- **Line total** = `quantity * unit_price * (1 - discount)` (from `order_items`).
- **Net revenue** = sum of line totals for orders whose status is **not** `Cancelled` or `Returned`. Shipping is excluded.
- **Order total** (what the customer paid) = sum of line totals + `shipping_cost` = sum of that order's `payments.amount`.
- Returned orders still have their payment rows (refunds are not modelled), so `payments` totals ≠ net revenue.
- "Today" for any date calculation is **2024-12-31**, the last day of the data. Solutions use this fixed date instead of `CURRENT_DATE` so results never change.

## Regenerating the data

The data is produced by [`../scripts/generate_dataset.py`](../scripts/generate_dataset.py) with a fixed random seed, so it is fully reproducible. You don't need to run it: the generated files are already in the repository.

```bash
python3 scripts/generate_dataset.py   # rewrites dataset/csv/*.csv and setup/database_setup.sql
```
