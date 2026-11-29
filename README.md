# 🛒 SQL Practice Lab

### 87 hands-on SQL problems, from your first `SELECT` to window functions, all on one realistic retail database.

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-336791?logo=postgresql&logoColor=white)
![Problems](https://img.shields.io/badge/problems-87-blue)
![Level](https://img.shields.io/badge/level-beginner%20→%20intermediate-brightgreen)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

Every problem in this repository uses the same database: **Meridian Market**, a fictional retailer with customers, products, orders, payments, staff and reviews across two years of trading. Because the data stays the same, each new concept builds on tables you already know, and the questions read like the ones a data analyst actually gets asked: *Which products are underperforming? Who are our best customers? Is revenue growing month over month?*

- ✅ **87 problems** in 22 topic sections, ordered from beginner to intermediate
- ✅ **One `.sql` file per problem**, with commented logic and alternative approaches
- ✅ **Every solution tested** on PostgreSQL 16; every problem shows its expected row count and an output preview
- ✅ **Realistic data** with seasonality, promo codes, returns, split payments, a management hierarchy and deliberate `NULL`s

---

## 📑 Table of Contents

- [Repository Structure](#-repository-structure)
- [Quick Start](#-quick-start)
- [The Dataset](#-the-dataset)
- [How to Use This Repository](#-how-to-use-this-repository)
- [Problem Index](#-problem-index)
- [Part 1 — Basic Level](#-part-1--basic-level)
  - [1. SELECT and DISTINCT](#1-select-and-distinct) · [2. WHERE](#2-where-and-filtering-conditions) · [3. ORDER BY and LIMIT](#3-order-by-and-limit) · [4. AND, OR, NOT](#4-and-or-not) · [5. IN, BETWEEN, LIKE](#5-in-between-like) · [6. Aggregates](#6-aggregate-functions) · [7. GROUP BY](#7-group-by) · [8. HAVING](#8-having) · [9. NULL Handling](#9-null-handling)
- [Part 2 — Intermediate Level](#-part-2--intermediate-level)
  - [10. INNER JOIN](#10-inner-join) · [11. LEFT/RIGHT/Self Joins](#11-left-join-right-join-and-self-joins) · [12. Multi-table JOINs](#12-multiple-table-joins) · [13. Subqueries](#13-subqueries) · [14. Correlated Subqueries](#14-correlated-subqueries) · [15. CTEs](#15-common-table-expressions-ctes) · [16. CASE](#16-case-expressions) · [17. UNION](#17-union-and-union-all) · [18. Window Functions](#18-window-functions) · [19. Date & String Functions](#19-date-and-string-functions) · [20. Conditional Aggregation](#20-conditional-aggregation) · [21. ROLLUP/CUBE/GROUPING SETS](#21-advanced-group-by-rollup-cube-grouping-sets) · [22. Capstone Challenges](#22-capstone-challenges)

---

## 📂 Repository Structure

```
sql-practice-lab/
├── README.md                    ← problem statements (this file)
├── LICENSE
├── dataset/
│   ├── README.md                ← data dictionary, ER diagram, business rules
│   ├── schema.sql               ← CREATE TABLE statements
│   └── csv/                     ← raw data, one CSV per table
│       ├── categories.csv   ├── customers.csv   ├── employees.csv
│       ├── order_items.csv  ├── orders.csv      ├── payments.csv
│       ├── products.csv     ├── reviews.csv     └── suppliers.csv
├── setup/
│   ├── database_setup.sql       ← one-file setup: schema + all data
│   └── load_from_csv.sql        ← alternative: schema + \copy from CSV
├── solutions/
│   ├── README.md                ← how solutions are organized & executed
│   ├── basic/                   ← b01_*.sql … b34_*.sql
│   └── intermediate/            ← i01_*.sql … i53_*.sql
└── scripts/
    └── generate_dataset.py      ← (optional) reproducible data generator
```

---

## 🚀 Quick Start

**Requirements:** PostgreSQL 13+ and the `psql` command-line client (or any GUI such as pgAdmin, DBeaver or DataGrip).

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/sql-practice-lab.git
cd sql-practice-lab

# 2. Create the database and load everything (schema + data)
createdb meridian_market
psql -d meridian_market -f setup/database_setup.sql

# 3. Run your first solution
psql -d meridian_market -f solutions/basic/b01_product_catalog.sql
```

The setup script ends by printing a row count per table. You should see **8, 12, 60, 260, 18, 1697, 3444, 1719, 585**.

Docker, CSV loading and GUI instructions are in the [solutions guide](solutions/README.md#-database-setup).

---

## 📊 The Dataset

**Meridian Market** sells through **Web**, **Mobile** and **In-Store** channels to customers in the **USA, Canada, UK, Germany, India and Australia**. The data runs from **1 Jan 2023 to 31 Dec 2024**.

| Table | Rows | What it holds |
|-------|-----:|---------------|
| `categories` | 8 | Product categories (Electronics, Books, …) |
| `suppliers` | 12 | Companies that supply products |
| `products` | 60 | Price, cost, stock, launch date, discontinued flag |
| `customers` | 260 | Demographics, location, sign-up date, loyalty tier |
| `employees` | 18 | Staff with a `manager_id` hierarchy |
| `orders` | 1,697 | Date, status, channel, shipping, promo code |
| `order_items` | 3,444 | Product, quantity, price paid, discount |
| `payments` | 1,719 | Payment method and amount (orders can be split) |
| `reviews` | 585 | 1–5 star ratings with optional text |

```mermaid
erDiagram
    categories  ||--o{ products    : contains
    suppliers   |o--o{ products    : supplies
    customers   ||--o{ orders      : places
    employees   |o--o{ orders      : handles
    employees   |o--o{ employees   : manages
    orders      ||--|{ order_items : has
    products    ||--o{ order_items : "sold as"
    orders      ||--o{ payments    : "paid by"
    customers   ||--o{ reviews     : writes
    products    ||--o{ reviews     : receives
```

### Key definitions (used in many problems)

| Term | Definition |
|------|------------|
| **Line total** | `quantity * unit_price * (1 - discount)` from `order_items` |
| **Net revenue** | Sum of line totals for orders whose `status` is **not** `'Cancelled'` or `'Returned'` (shipping excluded) |
| **Valid order** | An order that is not Cancelled or Returned |
| **"Today"** | `2024-12-31`, the last day in the data. Used instead of `CURRENT_DATE` so results never change |

📖 Full column-by-column documentation, the detailed ER diagram, and every relationship are in **[dataset/README.md](dataset/README.md)**.

---

## 🧭 How to Use This Repository

1. **Set up the database** using the [Quick Start](#-quick-start).
2. **Skim the [dataset guide](dataset/README.md)** so you know what each table contains.
3. **Solve the problems in order.** Each one has:
   - a unique **ID** (`B` = basic, `I` = intermediate) and a **difficulty** — 🟢 Easy · 🟡 Medium · 🔴 Hard
   - a **problem statement** written as a business request
   - **requirements**: the exact columns and sort order expected
   - the **expected row count** and a collapsible **output preview**
   - a one-click **link to the solution file**
4. **Check your answer** against the preview, or use the `EXCEPT` technique in the [solutions guide](solutions/README.md#-checking-your-answer).
5. **Read the solution's comments** even when you are right. They explain traps such as `NULL` comparisons, `COUNT(*)` vs `COUNT(col)` after a `LEFT JOIN`, and `WHERE` vs `HAVING`.

> 💡 Monetary results are rounded to 2 decimals. Small differences in the last decimal usually mean you rounded at a different step (per line vs. on the total). The solutions round only at the end.

---

## 📋 Problem Index

### Basic Level

| ID | Problem | Topic | Difficulty | Solution |
|----|---------|-------|------------|----------|
| B01 | [Product Catalog](#b01-product-catalog) | SELECT and DISTINCT | 🟢 Easy | [`b01_product_catalog.sql`](solutions/basic/b01_product_catalog.sql) |
| B02 | [Customer Directory with Full Names](#b02-customer-directory-with-full-names) | SELECT and DISTINCT | 🟢 Easy | [`b02_customer_full_names.sql`](solutions/basic/b02_customer_full_names.sql) |
| B03 | [Countries We Sell To](#b03-countries-we-sell-to) | SELECT and DISTINCT | 🟢 Easy | [`b03_distinct_customer_countries.sql`](solutions/basic/b03_distinct_customer_countries.sql) |
| B04 | [Unique City and Country Combinations](#b04-unique-city-and-country-combinations) | SELECT and DISTINCT | 🟢 Easy | [`b04_distinct_city_country_pairs.sql`](solutions/basic/b04_distinct_city_country_pairs.sql) |
| B05 | [Product Profit Margins](#b05-product-profit-margins) | SELECT and DISTINCT | 🟢 Easy | [`b05_product_profit_margin.sql`](solutions/basic/b05_product_profit_margin.sql) |
| B06 | [Low Stock Alert](#b06-low-stock-alert) | WHERE and Filtering Conditions | 🟢 Easy | [`b06_low_stock_products.sql`](solutions/basic/b06_low_stock_products.sql) |
| B07 | [Black Friday 2024 Orders](#b07-black-friday-2024-orders) | WHERE and Filtering Conditions | 🟢 Easy | [`b07_black_friday_orders.sql`](solutions/basic/b07_black_friday_orders.sql) |
| B08 | [Discontinued Products](#b08-discontinued-products) | WHERE and Filtering Conditions | 🟢 Easy | [`b08_discontinued_products.sql`](solutions/basic/b08_discontinued_products.sql) |
| B09 | [Products Sorted by Category and Price](#b09-products-sorted-by-category-and-price) | ORDER BY and LIMIT | 🟢 Easy | [`b09_products_by_category_and_price.sql`](solutions/basic/b09_products_by_category_and_price.sql) |
| B10 | [Top 5 Most Expensive Products](#b10-top-5-most-expensive-products) | ORDER BY and LIMIT | 🟢 Easy | [`b10_top_5_most_expensive_products.sql`](solutions/basic/b10_top_5_most_expensive_products.sql) |
| B11 | [10 Most Recent Sign-ups](#b11-10-most-recent-sign-ups) | ORDER BY and LIMIT | 🟢 Easy | [`b11_newest_customers.sql`](solutions/basic/b11_newest_customers.sql) |
| B12 | [Paginate the Product Catalog](#b12-paginate-the-product-catalog) | ORDER BY and LIMIT | 🟢 Easy | [`b12_paginate_product_catalog.sql`](solutions/basic/b12_paginate_product_catalog.sql) |
| B13 | [Top-Tier Customers in the USA](#b13-top-tier-customers-in-the-usa) | AND, OR, NOT | 🟢 Easy | [`b13_usa_gold_platinum_customers.sql`](solutions/basic/b13_usa_gold_platinum_customers.sql) |
| B14 | [Problem Online Orders in 2024](#b14-problem-online-orders-in-2024) | AND, OR, NOT | 🟢 Easy | [`b14_problem_web_orders_2024.sql`](solutions/basic/b14_problem_web_orders_2024.sql) |
| B15 | [Active Products Outside Electronics](#b15-active-products-outside-electronics) | AND, OR, NOT | 🟢 Easy | [`b15_active_non_electronics_products.sql`](solutions/basic/b15_active_non_electronics_products.sql) |
| B16 | [Customers in Commonwealth Markets](#b16-customers-in-commonwealth-markets) | IN, BETWEEN, LIKE | 🟢 Easy | [`b16_customers_in_selected_countries.sql`](solutions/basic/b16_customers_in_selected_countries.sql) |
| B17 | [Mid-Range Products](#b17-mid-range-products) | IN, BETWEEN, LIKE | 🟢 Easy | [`b17_mid_range_products.sql`](solutions/basic/b17_mid_range_products.sql) |
| B18 | [Holiday Quarter Orders](#b18-holiday-quarter-orders) | IN, BETWEEN, LIKE | 🟢 Easy | [`b18_q4_2024_order_count.sql`](solutions/basic/b18_q4_2024_order_count.sql) |
| B19 | [Find Wireless Products](#b19-find-wireless-products) | IN, BETWEEN, LIKE | 🟢 Easy | [`b19_wireless_products.sql`](solutions/basic/b19_wireless_products.sql) |
| B20 | [Name and Email Patterns](#b20-name-and-email-patterns) | IN, BETWEEN, LIKE | 🟢 Easy | [`b20_customer_name_patterns.sql`](solutions/basic/b20_customer_name_patterns.sql) |
| B21 | [Product Price Statistics](#b21-product-price-statistics) | Aggregate Functions | 🟢 Easy | [`b21_product_price_statistics.sql`](solutions/basic/b21_product_price_statistics.sql) |
| B22 | [Payment Totals](#b22-payment-totals) | Aggregate Functions | 🟢 Easy | [`b22_payment_summary.sql`](solutions/basic/b22_payment_summary.sql) |
| B23 | [COUNT(*) vs COUNT(column) vs COUNT(DISTINCT)](#b23-count-vs-countcolumn-vs-countdistinct) | Aggregate Functions | 🟢 Easy | [`b23_count_variants.sql`](solutions/basic/b23_count_variants.sql) |
| B24 | [Customers per Country](#b24-customers-per-country) | GROUP BY | 🟢 Easy | [`b24_customers_per_country.sql`](solutions/basic/b24_customers_per_country.sql) |
| B25 | [Orders by Channel and Status](#b25-orders-by-channel-and-status) | GROUP BY | 🟢 Easy | [`b25_orders_by_channel_and_status.sql`](solutions/basic/b25_orders_by_channel_and_status.sql) |
| B26 | [Collections by Payment Method](#b26-collections-by-payment-method) | GROUP BY | 🟢 Easy | [`b26_amount_by_payment_method.sql`](solutions/basic/b26_amount_by_payment_method.sql) |
| B27 | [Orders per Month](#b27-orders-per-month) | GROUP BY | 🟢 Easy | [`b27_orders_per_year_month.sql`](solutions/basic/b27_orders_per_year_month.sql) |
| B28 | [Cities with More Than 10 Customers](#b28-cities-with-more-than-10-customers) | HAVING | 🟢 Easy | [`b28_cities_with_many_customers.sql`](solutions/basic/b28_cities_with_many_customers.sql) |
| B29 | [Frequent Buyers](#b29-frequent-buyers) | HAVING | 🟢 Easy | [`b29_frequent_buyers.sql`](solutions/basic/b29_frequent_buyers.sql) |
| B30 | [Poorly Rated Products](#b30-poorly-rated-products) | HAVING | 🟡 Medium | [`b30_poorly_rated_products.sql`](solutions/basic/b30_poorly_rated_products.sql) |
| B31 | [Customers Without a Phone Number](#b31-customers-without-a-phone-number) | NULL Handling | 🟢 Easy | [`b31_customers_missing_phone.sql`](solutions/basic/b31_customers_missing_phone.sql) |
| B32 | [Fill In Missing Values](#b32-fill-in-missing-values) | NULL Handling | 🟢 Easy | [`b32_coalesce_default_values.sql`](solutions/basic/b32_coalesce_default_values.sql) |
| B33 | [Open Orders Not Yet Shipped](#b33-open-orders-not-yet-shipped) | NULL Handling | 🟢 Easy | [`b33_unshipped_open_orders.sql`](solutions/basic/b33_unshipped_open_orders.sql) |
| B34 | [Promo Code Usage Rate](#b34-promo-code-usage-rate) | NULL Handling | 🟡 Medium | [`b34_promo_code_usage_rate.sql`](solutions/basic/b34_promo_code_usage_rate.sql) |

### Intermediate Level

| ID | Problem | Topic | Difficulty | Solution |
|----|---------|-------|------------|----------|
| I01 | [Products with Category Names](#i01-products-with-category-names) | INNER JOIN | 🟢 Easy | [`i01_products_with_category_names.sql`](solutions/intermediate/i01_products_with_category_names.sql) |
| I02 | [Line Items of a Single Order](#i02-line-items-of-a-single-order) | INNER JOIN | 🟢 Easy | [`i02_order_line_details.sql`](solutions/intermediate/i02_order_line_details.sql) |
| I03 | [Order Summary with Customer Names](#i03-order-summary-with-customer-names) | INNER JOIN | 🟡 Medium | [`i03_order_summary_with_customer.sql`](solutions/intermediate/i03_order_summary_with_customer.sql) |
| I04 | [Customers Who Never Ordered](#i04-customers-who-never-ordered) | LEFT JOIN, RIGHT JOIN and Self Joins | 🟢 Easy | [`i04_customers_without_orders.sql`](solutions/intermediate/i04_customers_without_orders.sql) |
| I05 | [Review Count for Every Product](#i05-review-count-for-every-product) | LEFT JOIN, RIGHT JOIN and Self Joins | 🟡 Medium | [`i05_review_count_per_product.sql`](solutions/intermediate/i05_review_count_per_product.sql) |
| I06 | [Orders Handled by Every Employee](#i06-orders-handled-by-every-employee) | LEFT JOIN, RIGHT JOIN and Self Joins | 🟡 Medium | [`i06_orders_handled_per_employee.sql`](solutions/intermediate/i06_orders_handled_per_employee.sql) |
| I07 | [Employees and Their Managers](#i07-employees-and-their-managers) | LEFT JOIN, RIGHT JOIN and Self Joins | 🟡 Medium | [`i07_employee_manager_self_join.sql`](solutions/intermediate/i07_employee_manager_self_join.sql) |
| I08 | [Products and Their Suppliers](#i08-products-and-their-suppliers) | LEFT JOIN, RIGHT JOIN and Self Joins | 🟢 Easy | [`i08_products_with_supplier.sql`](solutions/intermediate/i08_products_with_supplier.sql) |
| I09 | [Net Revenue by Category](#i09-net-revenue-by-category) | Multiple-Table JOINs | 🟡 Medium | [`i09_revenue_by_category.sql`](solutions/intermediate/i09_revenue_by_category.sql) |
| I10 | [Top 10 Customers by Lifetime Spend](#i10-top-10-customers-by-lifetime-spend) | Multiple-Table JOINs | 🟡 Medium | [`i10_top_10_customers_by_revenue.sql`](solutions/intermediate/i10_top_10_customers_by_revenue.sql) |
| I11 | [Sales Staff Performance in 2024](#i11-sales-staff-performance-in-2024) | Multiple-Table JOINs | 🟡 Medium | [`i11_sales_staff_performance_2024.sql`](solutions/intermediate/i11_sales_staff_performance_2024.sql) |
| I12 | [Revenue by Supplier Country](#i12-revenue-by-supplier-country) | Multiple-Table JOINs | 🟡 Medium | [`i12_revenue_by_supplier_country.sql`](solutions/intermediate/i12_revenue_by_supplier_country.sql) |
| I13 | [Products Priced Above Average](#i13-products-priced-above-average) | Subqueries | 🟢 Easy | [`i13_products_above_average_price.sql`](solutions/intermediate/i13_products_above_average_price.sql) |
| I14 | [Customers Active in December 2024](#i14-customers-active-in-december-2024) | Subqueries | 🟢 Easy | [`i14_customers_ordering_in_december_2024.sql`](solutions/intermediate/i14_customers_ordering_in_december_2024.sql) |
| I15 | [Orders Larger Than the Average Order](#i15-orders-larger-than-the-average-order) | Subqueries | 🟡 Medium | [`i15_orders_above_average_value.sql`](solutions/intermediate/i15_orders_above_average_value.sql) |
| I16 | [Products That Have Never Sold](#i16-products-that-have-never-sold) | Subqueries | 🟡 Medium | [`i16_products_never_sold.sql`](solutions/intermediate/i16_products_never_sold.sql) |
| I17 | [Each Category's Share of Revenue](#i17-each-categorys-share-of-revenue) | Subqueries | 🟡 Medium | [`i17_category_revenue_share.sql`](solutions/intermediate/i17_category_revenue_share.sql) |
| I18 | [Most Expensive Product in Each Category](#i18-most-expensive-product-in-each-category) | Correlated Subqueries | 🟡 Medium | [`i18_most_expensive_product_per_category.sql`](solutions/intermediate/i18_most_expensive_product_per_category.sql) |
| I19 | [Last Order of Each Platinum Customer](#i19-last-order-of-each-platinum-customer) | Correlated Subqueries | 🟡 Medium | [`i19_platinum_customers_last_order.sql`](solutions/intermediate/i19_platinum_customers_last_order.sql) |
| I20 | [Customers Who Bought in Both 2023 and 2024](#i20-customers-who-bought-in-both-2023-and-2024) | Correlated Subqueries | 🟡 Medium | [`i20_customers_active_both_years.sql`](solutions/intermediate/i20_customers_active_both_years.sql) |
| I21 | [Products Priced Above Their Category Average](#i21-products-priced-above-their-category-average) | Correlated Subqueries | 🟡 Medium | [`i21_products_above_category_average.sql`](solutions/intermediate/i21_products_above_category_average.sql) |
| I22 | [Monthly Net Revenue for 2024](#i22-monthly-net-revenue-for-2024) | Common Table Expressions (CTEs) | 🟡 Medium | [`i22_monthly_revenue_2024.sql`](solutions/intermediate/i22_monthly_revenue_2024.sql) |
| I23 | [Customer Spend Segments](#i23-customer-spend-segments) | Common Table Expressions (CTEs) | 🟡 Medium | [`i23_customer_spend_segments.sql`](solutions/intermediate/i23_customer_spend_segments.sql) |
| I24 | [Company Org Chart (Recursive CTE)](#i24-company-org-chart-recursive-cte) | Common Table Expressions (CTEs) | 🔴 Hard | [`i24_recursive_org_chart.sql`](solutions/intermediate/i24_recursive_org_chart.sql) |
| I25 | [Average Order Value by Loyalty Tier vs Overall](#i25-average-order-value-by-loyalty-tier-vs-overall) | Common Table Expressions (CTEs) | 🟡 Medium | [`i25_aov_by_loyalty_tier_vs_overall.sql`](solutions/intermediate/i25_aov_by_loyalty_tier_vs_overall.sql) |
| I26 | [Price Band Distribution](#i26-price-band-distribution) | CASE Expressions | 🟢 Easy | [`i26_product_price_bands.sql`](solutions/intermediate/i26_product_price_bands.sql) |
| I27 | [Shipping Speed Analysis](#i27-shipping-speed-analysis) | CASE Expressions | 🟡 Medium | [`i27_delivery_speed_buckets.sql`](solutions/intermediate/i27_delivery_speed_buckets.sql) |
| I28 | [Custom Sort Order for Loyalty Tiers](#i28-custom-sort-order-for-loyalty-tiers) | CASE Expressions | 🟢 Easy | [`i28_custom_sort_loyalty_tier.sql`](solutions/intermediate/i28_custom_sort_loyalty_tier.sql) |
| I29 | [Unified Contact Directory](#i29-unified-contact-directory) | UNION and UNION ALL | 🟢 Easy | [`i29_unified_contact_directory.sql`](solutions/intermediate/i29_unified_contact_directory.sql) |
| I30 | [Cities with Customers or Suppliers](#i30-cities-with-customers-or-suppliers) | UNION and UNION ALL | 🟡 Medium | [`i30_union_vs_union_all_cities.sql`](solutions/intermediate/i30_union_vs_union_all_cities.sql) |
| I31 | [Channel Revenue Report with a Total Row](#i31-channel-revenue-report-with-a-total-row) | UNION and UNION ALL | 🟡 Medium | [`i31_channel_revenue_with_total_row.sql`](solutions/intermediate/i31_channel_revenue_with_total_row.sql) |
| I32 | [ROW_NUMBER vs RANK vs DENSE_RANK](#i32-row_number-vs-rank-vs-dense_rank) | Window Functions | 🟡 Medium | [`i32_rank_row_number_dense_rank.sql`](solutions/intermediate/i32_rank_row_number_dense_rank.sql) |
| I33 | [Rank Products by Revenue Within Each Category](#i33-rank-products-by-revenue-within-each-category) | Window Functions | 🟡 Medium | [`i33_rank_products_within_category.sql`](solutions/intermediate/i33_rank_products_within_category.sql) |
| I34 | [Top 3 Best-Selling Products per Category (by Units)](#i34-top-3-best-selling-products-per-category-by-units) | Window Functions | 🟡 Medium | [`i34_top_3_products_per_category.sql`](solutions/intermediate/i34_top_3_products_per_category.sql) |
| I35 | [Each Customer's First Order](#i35-each-customers-first-order) | Window Functions | 🟡 Medium | [`i35_first_order_per_customer.sql`](solutions/intermediate/i35_first_order_per_customer.sql) |
| I36 | [Month-over-Month Revenue Growth](#i36-month-over-month-revenue-growth) | Window Functions | 🔴 Hard | [`i36_month_over_month_growth.sql`](solutions/intermediate/i36_month_over_month_growth.sql) |
| I37 | [Time Between Consecutive Orders](#i37-time-between-consecutive-orders) | Window Functions | 🔴 Hard | [`i37_days_between_orders_lead.sql`](solutions/intermediate/i37_days_between_orders_lead.sql) |
| I38 | [Running Total and 3-Month Moving Average](#i38-running-total-and-3-month-moving-average) | Window Functions | 🔴 Hard | [`i38_running_total_and_moving_average.sql`](solutions/intermediate/i38_running_total_and_moving_average.sql) |
| I39 | [Salary Compared to Department Average](#i39-salary-compared-to-department-average) | Window Functions | 🟡 Medium | [`i39_salary_vs_department_average.sql`](solutions/intermediate/i39_salary_vs_department_average.sql) |
| I40 | [Busiest Days of the Week](#i40-busiest-days-of-the-week) | Date and String Functions | 🟢 Easy | [`i40_orders_by_day_of_week.sql`](solutions/intermediate/i40_orders_by_day_of_week.sql) |
| I41 | [Customer Age Groups](#i41-customer-age-groups) | Date and String Functions | 🟡 Medium | [`i41_customer_age_groups.sql`](solutions/intermediate/i41_customer_age_groups.sql) |
| I42 | [Email Domain Breakdown](#i42-email-domain-breakdown) | Date and String Functions | 🟢 Easy | [`i42_email_domain_analysis.sql`](solutions/intermediate/i42_email_domain_analysis.sql) |
| I43 | [Formatted Labels for Invoices](#i43-formatted-labels-for-invoices) | Date and String Functions | 🟡 Medium | [`i43_string_formatting.sql`](solutions/intermediate/i43_string_formatting.sql) |
| I44 | [Time from Sign-up to First Purchase](#i44-time-from-sign-up-to-first-purchase) | Date and String Functions | 🟡 Medium | [`i44_signup_to_first_order.sql`](solutions/intermediate/i44_signup_to_first_order.sql) |
| I45 | [Pivot: Order Status by Channel](#i45-pivot-order-status-by-channel) | Conditional Aggregation | 🟡 Medium | [`i45_pivot_order_status_by_channel.sql`](solutions/intermediate/i45_pivot_order_status_by_channel.sql) |
| I46 | [Year-over-Year Revenue by Category](#i46-year-over-year-revenue-by-category) | Conditional Aggregation | 🔴 Hard | [`i46_category_revenue_yoy.sql`](solutions/intermediate/i46_category_revenue_yoy.sql) |
| I47 | [Cancellation and Return Rates](#i47-cancellation-and-return-rates) | Conditional Aggregation | 🟡 Medium | [`i47_cancellation_return_rates.sql`](solutions/intermediate/i47_cancellation_return_rates.sql) |
| I48 | [Revenue by Year and Quarter with Subtotals](#i48-revenue-by-year-and-quarter-with-subtotals) | Advanced GROUP BY (ROLLUP, CUBE, GROUPING SETS) | 🟡 Medium | [`i48_rollup_year_quarter.sql`](solutions/intermediate/i48_rollup_year_quarter.sql) |
| I49 | [Revenue Cube: Country × Channel](#i49-revenue-cube-country--channel) | Advanced GROUP BY (ROLLUP, CUBE, GROUPING SETS) | 🔴 Hard | [`i49_cube_country_channel.sql`](solutions/intermediate/i49_cube_country_channel.sql) |
| I50 | [Customer Counts with GROUPING SETS](#i50-customer-counts-with-grouping-sets) | Advanced GROUP BY (ROLLUP, CUBE, GROUPING SETS) | 🔴 Hard | [`i50_grouping_sets_customer_counts.sql`](solutions/intermediate/i50_grouping_sets_customer_counts.sql) |
| I51 | [RFM Customer Scoring](#i51-rfm-customer-scoring) | Capstone Challenges | 🔴 Hard | [`i51_rfm_customer_scoring.sql`](solutions/intermediate/i51_rfm_customer_scoring.sql) |
| I52 | [Frequently Bought Together](#i52-frequently-bought-together) | Capstone Challenges | 🔴 Hard | [`i52_frequently_bought_together.sql`](solutions/intermediate/i52_frequently_bought_together.sql) |
| I53 | [Quarterly Cohort Repeat-Purchase Rate](#i53-quarterly-cohort-repeat-purchase-rate) | Capstone Challenges | 🔴 Hard | [`i53_quarterly_cohort_retention.sql`](solutions/intermediate/i53_quarterly_cohort_retention.sql) |
---

## 🟦 Part 1 — Basic Level

### 1. SELECT and DISTINCT

#### B01 Product Catalog

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** SELECT, column list

The merchandising team wants a simple product catalog. Return every product's `product_id`, `product_name`, `unit_price` and `stock_quantity`.

**Requirements:** Columns: `product_id`, `product_name`, `unit_price`, `stock_quantity`. Sort by `product_id`.

**Expected result:** 60 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name | unit_price | stock_quantity |
|---|---|---|---|
| 1 | Wireless Noise-Cancelling Headphones | 199.99 | 71 |
| 2 | Bluetooth Portable Speaker | 79.99 | 147 |
| 3 | USB-C Fast Charger 65W | 39.99 | 9 |
| 4 | Mechanical Gaming Keyboard | 129.99 | 14 |
| 5 | Wireless Ergonomic Mouse | 49.99 | 11 |

*First 5 of 60 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b01_product_catalog.sql`](solutions/basic/b01_product_catalog.sql)

#### B02 Customer Directory with Full Names

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** Column aliases, string concatenation (||)

Customer support needs a directory. Return each customer's `customer_id`, a single `full_name` column (first name, a space, last name), their `email` and `country`.

**Requirements:** Columns: `customer_id`, `full_name`, `email`, `country`. Sort by `customer_id`.

**Expected result:** 260 rows

<details>
<summary>Preview expected output</summary>

| customer_id | full_name | email | country |
|---|---|---|---|
| 1 | Chloe Rodriguez | chloe.rodriguez@example.org | Canada |
| 2 | Isla Evans | isla.evans@example.net | UK |
| 3 | James Walker | james.walker@example.com | Germany |
| 4 | Clara Scott | clara.scott@example.net | India |
| 5 | William White | william.white@example.net | USA |

*First 5 of 260 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b02_customer_full_names.sql`](solutions/basic/b02_customer_full_names.sql)

#### B03 Countries We Sell To

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** DISTINCT

Management wants to know which countries Meridian Market has customers in. Return each country **once**.

**Requirements:** One column: `country`. Sort alphabetically.

**Expected result:** 6 rows

<details>
<summary>Preview expected output</summary>

| country |
|---|
| Australia |
| Canada |
| Germany |
| India |
| UK |

*First 5 of 6 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b03_distinct_customer_countries.sql`](solutions/basic/b03_distinct_customer_countries.sql)

#### B04 Unique City and Country Combinations

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** DISTINCT on multiple columns

The logistics team is planning delivery zones. List every unique combination of `country` and `city` where customers live.

**Requirements:** Columns: `country`, `city`. Sort by `country`, then `city`.

**Expected result:** 31 rows

<details>
<summary>Preview expected output</summary>

| country | city |
|---|---|
| Australia | Brisbane |
| Australia | Melbourne |
| Australia | Perth |
| Australia | Sydney |
| Canada | Calgary |

*First 5 of 31 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b04_distinct_city_country_pairs.sql`](solutions/basic/b04_distinct_city_country_pairs.sql)

#### B05 Product Profit Margins

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** Arithmetic expressions, ROUND

Finance wants to see how much profit each product makes per unit. For every product return `product_name`, `unit_price`, `cost_price`, `profit_per_unit` (`unit_price - cost_price`) and `margin_pct` (profit as a percentage of `unit_price`, rounded to 1 decimal place).

**Requirements:** Columns: `product_name`, `unit_price`, `cost_price`, `profit_per_unit`, `margin_pct`. Sort by `margin_pct` descending, then `product_name`.

**Expected result:** 60 rows

<details>
<summary>Preview expected output</summary>

| product_name | unit_price | cost_price | profit_per_unit | margin_pct |
|---|---|---|---|---|
| Air Fryer 5.5L | 119.99 | 53.45 | 66.54 | 55.5 |
| LED Desk Lamp | 42.00 | 18.75 | 23.25 | 55.4 |
| The Last Lighthouse (Novel) | 14.99 | 6.70 | 8.29 | 55.3 |
| Matcha Powder Ceremonial Grade | 28.50 | 12.90 | 15.60 | 54.7 |
| The Silent Orchard (Novel) | 16.99 | 7.69 | 9.30 | 54.7 |

*First 5 of 60 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b05_product_profit_margin.sql`](solutions/basic/b05_product_profit_margin.sql)

### 2. WHERE and Filtering Conditions

#### B06 Low Stock Alert

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** WHERE, comparison operators

The warehouse needs to reorder anything that is running low. Return products with **fewer than 20 units** in stock.

**Requirements:** Columns: `product_id`, `product_name`, `stock_quantity`. Sort by `stock_quantity` ascending, then `product_id`.

**Expected result:** 26 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name | stock_quantity |
|---|---|---|
| 10 | HD Webcam 1080p | 0 |
| 18 | Cotton Bath Towel Set | 0 |
| 23 | Cooking Through the Seasons | 0 |
| 25 | The Last Lighthouse (Novel) | 0 |
| 44 | Family Card Game Night | 0 |

*First 5 of 26 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b06_low_stock_products.sql`](solutions/basic/b06_low_stock_products.sql)

#### B07 Black Friday 2024 Orders

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** Filtering on a DATE column

Black Friday 2024 was on **29 November 2024**. Return every order placed on that day.

**Requirements:** Columns: `order_id`, `customer_id`, `channel`, `status`, `discount_code`. Sort by `order_id`.

**Expected result:** 6 rows

<details>
<summary>Preview expected output</summary>

| order_id | customer_id | channel | status | discount_code |
|---|---|---|---|---|
| 1540 | 17 | Web | Delivered | BFRIDAY25 |
| 1541 | 115 | Web | Delivered | *NULL* |
| 1542 | 173 | Web | Delivered | WELCOME10 |
| 1543 | 202 | Web | Delivered | *NULL* |
| 1544 | 138 | Web | Delivered | *NULL* |

*First 5 of 6 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b07_black_friday_orders.sql`](solutions/basic/b07_black_friday_orders.sql)

#### B08 Discontinued Products

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** Filtering on a BOOLEAN column

List all products that have been **discontinued**, with their category and launch date.

**Requirements:** Columns: `product_id`, `product_name`, `category_id`, `launch_date`. Sort by `product_id`.

**Expected result:** 5 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name | category_id | launch_date |
|---|---|---|---|
| 10 | HD Webcam 1080p | 1 | 2020-04-28 |
| 18 | Cotton Bath Towel Set | 2 | 2019-12-27 |
| 25 | The Last Lighthouse (Novel) | 3 | 2022-07-03 |
| 44 | Family Card Game Night | 6 | 2020-09-24 |
| 49 | Hardcover Notebook A5 | 7 | 2021-09-09 |

</details>

➡️ **Solution:** [`solutions/basic/b08_discontinued_products.sql`](solutions/basic/b08_discontinued_products.sql)

### 3. ORDER BY and LIMIT

#### B09 Products Sorted by Category and Price

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** ORDER BY multiple columns, ASC/DESC

Return all products ordered by `category_id` (ascending) and, within each category, from the **most expensive** to the cheapest.

**Requirements:** Columns: `category_id`, `product_name`, `unit_price`. Sort by `category_id` ASC, `unit_price` DESC, then `product_name`.

**Expected result:** 60 rows

<details>
<summary>Preview expected output</summary>

| category_id | product_name | unit_price |
|---|---|---|
| 1 | 27-inch 4K Monitor | 349.99 |
| 1 | Smart Fitness Watch | 249.00 |
| 1 | Wireless Noise-Cancelling Headphones | 199.99 |
| 1 | Wireless Earbuds Pro | 149.99 |
| 1 | Mechanical Gaming Keyboard | 129.99 |

*First 5 of 60 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b09_products_by_category_and_price.sql`](solutions/basic/b09_products_by_category_and_price.sql)

#### B10 Top 5 Most Expensive Products

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** ORDER BY + LIMIT

Return the **five** products with the highest `unit_price`.

**Requirements:** Columns: `product_name`, `unit_price`. 5 rows, most expensive first.

**Expected result:** 5 rows

<details>
<summary>Preview expected output</summary>

| product_name | unit_price |
|---|---|
| 27-inch 4K Monitor | 349.99 |
| Espresso Machine | 299.00 |
| Ergonomic Office Chair | 279.00 |
| Smart Fitness Watch | 249.00 |
| Adjustable Dumbbell Pair | 229.00 |

</details>

➡️ **Solution:** [`solutions/basic/b10_top_5_most_expensive_products.sql`](solutions/basic/b10_top_5_most_expensive_products.sql)

#### B11 10 Most Recent Sign-ups

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** ORDER BY date DESC, LIMIT

Marketing wants to send a welcome offer to the **10 most recently signed-up** customers.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `signup_date`. Newest first; break ties by `customer_id`.

**Expected result:** 10 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | signup_date |
|---|---|---|---|
| 253 | Sophia | Hughes | 2024-12-29 |
| 147 | Olivia | Young | 2024-12-28 |
| 213 | Chloe | White | 2024-12-27 |
| 257 | Emma | Hughes | 2024-12-27 |
| 19 | Meera | Roy | 2024-12-24 |

*First 5 of 10 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b11_newest_customers.sql`](solutions/basic/b11_newest_customers.sql)

#### B12 Paginate the Product Catalog

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** LIMIT + OFFSET (pagination)

The website shows products alphabetically, **10 per page**. Return the products shown on **page 3**.

**Requirements:** Columns: `product_id`, `product_name`, `unit_price`. 10 rows, sorted by `product_name`.

**Expected result:** 10 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name | unit_price |
|---|---|---|
| 44 | Family Card Game Night | 14.99 |
| 48 | Gel Pen Set (24 pack) | 12.99 |
| 59 | Gourmet Spice Collection | 39.00 |
| 10 | HD Webcam 1080p | 69.99 |
| 39 | Hair Dryer Ionic 1800W | 79.00 |

*First 5 of 10 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b12_paginate_product_catalog.sql`](solutions/basic/b12_paginate_product_catalog.sql)

### 4. AND, OR, NOT

#### B13 Top-Tier Customers in the USA

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** AND, OR, parentheses / operator precedence

Find customers who live in the **USA** and are in the **Gold or Platinum** loyalty tier.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `city`, `loyalty_tier`. Sort by `loyalty_tier`, then `customer_id`.

**Expected result:** 27 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | city | loyalty_tier |
|---|---|---|---|---|
| 8 | Zoe | Gupta | Los Angeles | Gold |
| 14 | Arjun | White | Los Angeles | Gold |
| 36 | Chloe | Wilson | Austin | Gold |
| 52 | Samuel | King | Miami | Gold |
| 55 | Felix | Nair | Seattle | Gold |

*First 5 of 27 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b13_usa_gold_platinum_customers.sql`](solutions/basic/b13_usa_gold_platinum_customers.sql)

#### B14 Problem Online Orders in 2024

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** Combining AND / OR with date ranges

Customer experience is investigating online issues. Return orders placed in **2024** through the **Web or Mobile** channel whose status is **Cancelled or Returned**.

**Requirements:** Columns: `order_id`, `order_date`, `channel`, `status`. Sort by `order_date`, then `order_id`.

**Expected result:** 102 rows

<details>
<summary>Preview expected output</summary>

| order_id | order_date | channel | status |
|---|---|---|---|
| 727 | 2024-01-02 | Web | Cancelled |
| 736 | 2024-01-06 | Mobile | Cancelled |
| 739 | 2024-01-08 | Web | Returned |
| 741 | 2024-01-09 | Web | Returned |
| 747 | 2024-01-10 | Mobile | Returned |

*First 5 of 102 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b14_problem_web_orders_2024.sql`](solutions/basic/b14_problem_web_orders_2024.sql)

#### B15 Active Products Outside Electronics

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** NOT, <>

Return products that are **not discontinued** and are **not** in the Electronics category (`category_id = 1`).

**Requirements:** Columns: `product_id`, `product_name`, `category_id`. Sort by `category_id`, then `product_id`.

**Expected result:** 46 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name | category_id |
|---|---|---|
| 11 | Stainless Steel Cookware Set | 2 |
| 12 | Electric Kettle 1.7L | 2 |
| 13 | Cast Iron Skillet 12-inch | 2 |
| 14 | Air Fryer 5.5L | 2 |
| 15 | Memory Foam Pillow | 2 |

*First 5 of 46 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b15_active_non_electronics_products.sql`](solutions/basic/b15_active_non_electronics_products.sql)

### 5. IN, BETWEEN, LIKE

#### B16 Customers in Commonwealth Markets

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** IN

A partnership offer is launching in **Canada, the UK and Australia**. Return all customers in those countries.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `country`. Sort by `country`, then `customer_id`.

**Expected result:** 86 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | country |
|---|---|---|---|
| 12 | Liam | Schmidt | Australia |
| 39 | Olivia | Smith | Australia |
| 71 | James | Becker | Australia |
| 76 | Jack | Martin | Australia |
| 79 | Mason | Wilson | Australia |

*First 5 of 86 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b16_customers_in_selected_countries.sql`](solutions/basic/b16_customers_in_selected_countries.sql)

#### B17 Mid-Range Products

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** BETWEEN (numbers)

Return products priced **from 25 to 50** (inclusive).

**Requirements:** Columns: `product_name`, `unit_price`. Sort by `unit_price`, then `product_name`.

**Expected result:** 22 rows

<details>
<summary>Preview expected output</summary>

| product_name | unit_price |
|---|---|
| Desk Organizer Bamboo | 26.99 |
| Insulated Water Bottle 1L | 27.99 |
| Matcha Powder Ceremonial Grade | 28.50 |
| Bamboo Cutting Board Set | 29.99 |
| Vitamin C Face Serum | 29.99 |

*First 5 of 22 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b17_mid_range_products.sql`](solutions/basic/b17_mid_range_products.sql)

#### B18 Holiday Quarter Orders

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** BETWEEN (dates)

How many orders were placed in **Q4 2024** (1 October – 31 December 2024)?

**Requirements:** One row, one column: `q4_orders`.

**Expected result:** 1 row

<details>
<summary>Preview expected output</summary>

| q4_orders |
|---|
| 340 |

</details>

➡️ **Solution:** [`solutions/basic/b18_q4_2024_order_count.sql`](solutions/basic/b18_q4_2024_order_count.sql)

#### B19 Find Wireless Products

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** LIKE, ILIKE, % wildcard

A customer searches the site for **"wireless"**. Return every product whose name contains that word, regardless of upper/lower case.

**Requirements:** Columns: `product_id`, `product_name`. Sort by `product_id`.

**Expected result:** 4 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name |
|---|---|
| 1 | Wireless Noise-Cancelling Headphones |
| 5 | Wireless Ergonomic Mouse |
| 8 | Wireless Earbuds Pro |
| 52 | Wireless Label Printer |

</details>

➡️ **Solution:** [`solutions/basic/b19_wireless_products.sql`](solutions/basic/b19_wireless_products.sql)

#### B20 Name and Email Patterns

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** LIKE with prefix and suffix patterns

Return customers whose **last name starts with "M"** and whose **email ends with "@example.org"**.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `email`. Sort by `last_name`, then `customer_id`.

**Expected result:** 3 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | email |
|---|---|---|---|
| 18 | Lena | Martin | lena.martin@example.org |
| 84 | Daniel | Martin | daniel.martin@example.org |
| 28 | Lily | Müller | lily.muller@example.org |

</details>

➡️ **Solution:** [`solutions/basic/b20_customer_name_patterns.sql`](solutions/basic/b20_customer_name_patterns.sql)

### 6. Aggregate Functions

#### B21 Product Price Statistics

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** COUNT, MIN, MAX, AVG

Give a one-row summary of the product catalog: number of products, cheapest price, most expensive price, and average price (rounded to 2 decimals).

**Requirements:** Columns: `product_count`, `min_price`, `max_price`, `avg_price`. One row.

**Expected result:** 1 row

<details>
<summary>Preview expected output</summary>

| product_count | min_price | max_price | avg_price |
|---|---|---|---|
| 60 | 12.99 | 349.99 | 75.66 |

</details>

➡️ **Solution:** [`solutions/basic/b21_product_price_statistics.sql`](solutions/basic/b21_product_price_statistics.sql)

#### B22 Payment Totals

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** SUM, COUNT, AVG

Using the `payments` table, report the number of payments, the **total amount** collected, and the average payment amount (2 decimals).

**Requirements:** Columns: `payment_count`, `total_collected`, `avg_payment`. One row.

**Expected result:** 1 row

<details>
<summary>Preview expected output</summary>

| payment_count | total_collected | avg_payment |
|---|---|---|
| 1719 | 328430.55 | 191.06 |

</details>

➡️ **Solution:** [`solutions/basic/b22_payment_summary.sql`](solutions/basic/b22_payment_summary.sql)

#### B23 COUNT(*) vs COUNT(column) vs COUNT(DISTINCT)

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** COUNT(*), COUNT(col), COUNT(DISTINCT col)

In a single query, return: the total number of customers, how many have a phone number on file, how many have a loyalty tier, and how many distinct countries they come from.

**Requirements:** Columns: `total_customers`, `with_phone`, `with_loyalty_tier`, `distinct_countries`. One row.

**Expected result:** 1 row

<details>
<summary>Preview expected output</summary>

| total_customers | with_phone | with_loyalty_tier | distinct_countries |
|---|---|---|---|
| 260 | 211 | 196 | 6 |

</details>

➡️ **Solution:** [`solutions/basic/b23_count_variants.sql`](solutions/basic/b23_count_variants.sql)

### 7. GROUP BY

#### B24 Customers per Country

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** GROUP BY, COUNT

How many customers are there in each country?

**Requirements:** Columns: `country`, `customer_count`. Sort by `customer_count` descending, then `country`.

**Expected result:** 6 rows

<details>
<summary>Preview expected output</summary>

| country | customer_count |
|---|---|
| USA | 105 |
| India | 41 |
| Canada | 36 |
| Germany | 28 |
| Australia | 25 |

*First 5 of 6 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b24_customers_per_country.sql`](solutions/basic/b24_customers_per_country.sql)

#### B25 Orders by Channel and Status

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** GROUP BY multiple columns

Count orders for every combination of `channel` and `status`.

**Requirements:** Columns: `channel`, `status`, `order_count`. Sort by `channel`, then `order_count` descending.

**Expected result:** 15 rows

<details>
<summary>Preview expected output</summary>

| channel | status | order_count |
|---|---|---|
| In-Store | Delivered | 288 |
| In-Store | Cancelled | 19 |
| In-Store | Returned | 16 |
| In-Store | Shipped | 9 |
| In-Store | Processing | 4 |

*First 5 of 15 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b25_orders_by_channel_and_status.sql`](solutions/basic/b25_orders_by_channel_and_status.sql)

#### B26 Collections by Payment Method

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** GROUP BY, SUM, AVG

For each payment method, show the number of payments, total amount and average amount (2 decimals).

**Requirements:** Columns: `payment_method`, `payments`, `total_amount`, `avg_amount`. Sort by `total_amount` descending.

**Expected result:** 5 rows

<details>
<summary>Preview expected output</summary>

| payment_method | payments | total_amount | avg_amount |
|---|---|---|---|
| Credit Card | 802 | 163016.59 | 203.26 |
| Debit Card | 392 | 79970.79 | 204.01 |
| PayPal | 313 | 65879.30 | 210.48 |
| Cash | 86 | 15021.95 | 174.67 |
| Gift Card | 126 | 4541.92 | 36.05 |

</details>

➡️ **Solution:** [`solutions/basic/b26_amount_by_payment_method.sql`](solutions/basic/b26_amount_by_payment_method.sql)

#### B27 Orders per Month

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** GROUP BY an expression, EXTRACT

Count orders per calendar month across the whole dataset.

**Requirements:** Columns: `order_year`, `order_month`, `order_count`. Sort chronologically.

**Expected result:** 24 rows

<details>
<summary>Preview expected output</summary>

| order_year | order_month | order_count |
|---|---|---|
| 2023 | 1 | 44 |
| 2023 | 2 | 38 |
| 2023 | 3 | 43 |
| 2023 | 4 | 44 |
| 2023 | 5 | 58 |

*First 5 of 24 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b27_orders_per_year_month.sql`](solutions/basic/b27_orders_per_year_month.sql)

### 8. HAVING

#### B28 Cities with More Than 10 Customers

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** HAVING

Return the cities (with their country) that have **more than 10** customers.

**Requirements:** Columns: `country`, `city`, `customer_count`. Sort by `customer_count` descending, then `city`.

**Expected result:** 7 rows

<details>
<summary>Preview expected output</summary>

| country | city | customer_count |
|---|---|---|
| USA | Houston | 16 |
| USA | Miami | 16 |
| USA | Los Angeles | 15 |
| Canada | Vancouver | 13 |
| USA | Seattle | 12 |

*First 5 of 7 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b28_cities_with_many_customers.sql`](solutions/basic/b28_cities_with_many_customers.sql)

#### B29 Frequent Buyers

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** GROUP BY + HAVING on the orders table

Find customers who have placed **at least 20 orders** (any status). Show their id, number of orders, and the date of their first and last order.

**Requirements:** Columns: `customer_id`, `order_count`, `first_order`, `last_order`. Sort by `order_count` descending, then `customer_id`.

**Expected result:** 14 rows

<details>
<summary>Preview expected output</summary>

| customer_id | order_count | first_order | last_order |
|---|---|---|---|
| 5 | 46 | 2023-01-05 | 2024-12-30 |
| 83 | 40 | 2024-04-14 | 2024-12-23 |
| 236 | 40 | 2023-04-27 | 2024-12-28 |
| 165 | 39 | 2023-01-03 | 2024-12-20 |
| 142 | 37 | 2023-01-27 | 2024-12-24 |

*First 5 of 14 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b29_frequent_buyers.sql`](solutions/basic/b29_frequent_buyers.sql)

#### B30 Poorly Rated Products

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** WHERE + GROUP BY + HAVING with two conditions

Quality control wants products with an **average rating below 3.5**, but only if the product has **at least 5 reviews** (so one bad review doesn't flag it). Only consider reviews written in **2024**.

**Requirements:** Columns: `product_id`, `review_count`, `avg_rating` (2 decimals). Sort by `avg_rating`.

**Expected result:** 11 rows

<details>
<summary>Preview expected output</summary>

| product_id | review_count | avg_rating |
|---|---|---|
| 30 | 11 | 2.45 |
| 31 | 8 | 2.63 |
| 32 | 7 | 2.71 |
| 24 | 5 | 2.80 |
| 36 | 5 | 2.80 |

*First 5 of 11 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b30_poorly_rated_products.sql`](solutions/basic/b30_poorly_rated_products.sql)

### 9. NULL Handling

#### B31 Customers Without a Phone Number

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** IS NULL

Support wants to collect missing phone numbers. Return customers whose `phone` is missing.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `email`. Sort by `customer_id`.

**Expected result:** 49 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | email |
|---|---|---|---|
| 14 | Arjun | White | arjun.white@mail.example.com |
| 18 | Lena | Martin | lena.martin@example.org |
| 24 | Mason | Kelly | mason.kelly@mail.example.com |
| 27 | Lena | Thompson | lena.thompson@mail.example.com |
| 28 | Lily | Müller | lily.muller@example.org |

*First 5 of 49 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b31_customers_missing_phone.sql`](solutions/basic/b31_customers_missing_phone.sql)

#### B32 Fill In Missing Values

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** COALESCE

Produce a customer list where missing values are replaced with readable text: `phone` → `'Not provided'`, `loyalty_tier` → `'Not enrolled'`, `state` → `'N/A'`. Only include customers from **Germany**.

**Requirements:** Columns: `customer_id`, `full_name`, `phone`, `state`, `loyalty_tier`. Sort by `customer_id`.

**Expected result:** 28 rows

<details>
<summary>Preview expected output</summary>

| customer_id | full_name | phone | state | loyalty_tier |
|---|---|---|---|---|
| 3 | James Walker | +49 873 865 2336 | N/A | Gold |
| 11 | Chloe Patel | +49 476 161 2754 | N/A | Not enrolled |
| 13 | Zoe King | +49 560 372 9957 | N/A | Bronze |
| 16 | Emily Becker | +49 358 591 1326 | N/A | Gold |
| 32 | Lucas Edwards | +49 434 117 7233 | N/A | Bronze |

*First 5 of 28 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b32_coalesce_default_values.sql`](solutions/basic/b32_coalesce_default_values.sql)

#### B33 Open Orders Not Yet Shipped

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** IS NULL combined with other filters

Return orders that have **not been shipped yet** and were **not cancelled**.

**Requirements:** Columns: `order_id`, `order_date`, `channel`, `status`. Sort by `order_date`, then `order_id`.

**Expected result:** 21 rows

<details>
<summary>Preview expected output</summary>

| order_id | order_date | channel | status |
|---|---|---|---|
| 1672 | 2024-12-25 | Web | Processing |
| 1673 | 2024-12-26 | Web | Processing |
| 1676 | 2024-12-26 | In-Store | Processing |
| 1677 | 2024-12-26 | Mobile | Processing |
| 1678 | 2024-12-27 | Web | Processing |

*First 5 of 21 rows.*

</details>

➡️ **Solution:** [`solutions/basic/b33_unshipped_open_orders.sql`](solutions/basic/b33_unshipped_open_orders.sql)

#### B34 Promo Code Usage Rate

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** NULLs in aggregates, NULLIF, safe division

For each `channel`, report the total number of orders, the number that used a discount code, and the **percentage** that used one (1 decimal).

**Requirements:** Columns: `channel`, `total_orders`, `orders_with_code`, `pct_with_code`. Sort by `pct_with_code` descending.

**Expected result:** 3 rows

<details>
<summary>Preview expected output</summary>

| channel | total_orders | orders_with_code | pct_with_code |
|---|---|---|---|
| Mobile | 520 | 116 | 22.3 |
| In-Store | 336 | 73 | 21.7 |
| Web | 841 | 174 | 20.7 |

</details>

➡️ **Solution:** [`solutions/basic/b34_promo_code_usage_rate.sql`](solutions/basic/b34_promo_code_usage_rate.sql)

---

## 🟪 Part 2 — Intermediate Level

### 10. INNER JOIN

#### I01 Products with Category Names

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** INNER JOIN, table aliases

The `products` table only stores `category_id`. Return each product's name, its **category name** and its price.

**Requirements:** Columns: `product_name`, `category_name`, `unit_price`. Sort by `category_name`, then `product_name`.

**Expected result:** 60 rows

<details>
<summary>Preview expected output</summary>

| product_name | category_name | unit_price |
|---|---|---|
| Argan Oil Shampoo | Beauty & Personal Care | 18.99 |
| Electric Toothbrush | Beauty & Personal Care | 59.99 |
| Hair Dryer Ionic 1800W | Beauty & Personal Care | 79.00 |
| Hydrating Night Cream | Beauty & Personal Care | 34.50 |
| Men's Grooming Kit | Beauty & Personal Care | 44.99 |

*First 5 of 60 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i01_products_with_category_names.sql`](solutions/intermediate/i01_products_with_category_names.sql)

#### I02 Line Items of a Single Order

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** INNER JOIN, calculated columns

A customer calls about **order 1170**. Show every line of that order: product name, quantity, unit price paid, discount and the line total (`quantity × unit_price × (1 − discount)`, rounded to 2 decimals).

**Requirements:** Columns: `order_item_id`, `product_name`, `quantity`, `unit_price`, `discount`, `line_total`. Sort by `order_item_id`.

**Expected result:** 5 rows

<details>
<summary>Preview expected output</summary>

| order_item_id | product_name | quantity | unit_price | discount | line_total |
|---|---|---|---|---|---|
| 2377 | Mechanical Gaming Keyboard | 2 | 129.99 | 0.00 | 259.98 |
| 2378 | Building Blocks Starter Kit | 2 | 39.99 | 0.00 | 79.98 |
| 2379 | Hiking Backpack 40L | 1 | 89.99 | 0.00 | 89.99 |
| 2380 | Python Projects for Beginners | 1 | 34.99 | 0.10 | 31.49 |
| 2381 | Trail Running Shoes | 1 | 119.00 | 0.00 | 119.00 |

</details>

➡️ **Solution:** [`solutions/intermediate/i02_order_line_details.sql`](solutions/intermediate/i02_order_line_details.sql)

#### I03 Order Summary with Customer Names

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Joining three tables + GROUP BY

For every order placed on **24 December 2024**, show the order id, the customer's full name, the number of line items and the order's merchandise total (sum of line totals, 2 decimals; shipping excluded).

**Requirements:** Columns: `order_id`, `customer_name`, `line_items`, `order_total`. Sort by `order_total` descending.

**Expected result:** 5 rows

<details>
<summary>Preview expected output</summary>

| order_id | customer_name | line_items | order_total |
|---|---|---|---|
| 1664 | Olivia Smith | 4 | 938.96 |
| 1663 | Ava King | 4 | 428.94 |
| 1665 | James Reddy | 2 | 378.49 |
| 1666 | Leon White | 2 | 148.48 |
| 1667 | Jonas Baker | 1 | 23.74 |

</details>

➡️ **Solution:** [`solutions/intermediate/i03_order_summary_with_customer.sql`](solutions/intermediate/i03_order_summary_with_customer.sql)

### 11. LEFT JOIN, RIGHT JOIN and Self Joins

#### I04 Customers Who Never Ordered

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** LEFT JOIN + IS NULL (anti-join)

Marketing wants to re-engage people who signed up but **never placed an order**. Return those customers.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `signup_date`. Sort by `signup_date`, then `customer_id`.

**Expected result:** 34 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | signup_date |
|---|---|---|---|
| 215 | Oliver | Smith | 2021-05-23 |
| 2 | Isla | Evans | 2021-07-06 |
| 111 | Benjamin | Gagnon | 2021-12-11 |
| 256 | Felix | Schmidt | 2021-12-29 |
| 177 | Mia | Scott | 2022-02-03 |

*First 5 of 34 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i04_customers_without_orders.sql`](solutions/intermediate/i04_customers_without_orders.sql)

#### I05 Review Count for Every Product

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** LEFT JOIN + COUNT(column), keeping zero counts

List **every** product with its number of reviews and average rating (2 decimals), including products that have **no reviews** (they should show 0 reviews).

**Requirements:** Columns: `product_id`, `product_name`, `review_count`, `avg_rating`. Sort by `review_count`, then `product_id`.

**Expected result:** 60 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name | review_count | avg_rating |
|---|---|---|---|
| 52 | Wireless Label Printer | 0 | *NULL* |
| 59 | Gourmet Spice Collection | 0 | *NULL* |
| 60 | Matcha Powder Ceremonial Grade | 2 | 4.00 |
| 8 | Wireless Earbuds Pro | 4 | 4.50 |
| 10 | HD Webcam 1080p | 4 | 4.00 |

*First 5 of 60 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i05_review_count_per_product.sql`](solutions/intermediate/i05_review_count_per_product.sql)

#### I06 Orders Handled by Every Employee

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** RIGHT JOIN

Show **every employee** and how many orders they handled (`orders.employee_id`). Employees who handled no orders must appear with 0. Write it with a **RIGHT JOIN**.

**Requirements:** Columns: `employee_id`, `employee_name`, `job_title`, `orders_handled`. Sort by `orders_handled` descending, then `employee_id`.

**Expected result:** 18 rows

<details>
<summary>Preview expected output</summary>

| employee_id | employee_name | job_title | orders_handled |
|---|---|---|---|
| 9 | Isabella Rossi | Sales Associate | 78 |
| 7 | Ava Martinez | Sales Associate | 75 |
| 8 | Ethan Brooks | Sales Associate | 68 |
| 10 | Rahul Mehta | Sales Associate | 66 |
| 11 | Hannah Schulz | Sales Associate | 55 |

*First 5 of 18 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i06_orders_handled_per_employee.sql`](solutions/intermediate/i06_orders_handled_per_employee.sql)

#### I07 Employees and Their Managers

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Self join, LEFT JOIN

Show each employee's name and job title alongside their **manager's name**. The CEO has no manager; show `'(none)'` for them.

**Requirements:** Columns: `employee_id`, `employee_name`, `job_title`, `manager_name`. Sort by `employee_id`.

**Expected result:** 18 rows

<details>
<summary>Preview expected output</summary>

| employee_id | employee_name | job_title | manager_name |
|---|---|---|---|
| 1 | Olivia Bennett | Chief Executive Officer | (none) |
| 2 | Marcus Hale | VP of Sales | Olivia Bennett |
| 3 | Priya Raman | VP of Operations | Olivia Bennett |
| 4 | Daniel Okafor | Head of Customer Support | Olivia Bennett |
| 5 | Sophie Laurent | Sales Manager | Marcus Hale |

*First 5 of 18 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i07_employee_manager_self_join.sql`](solutions/intermediate/i07_employee_manager_self_join.sql)

#### I08 Products and Their Suppliers

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** LEFT JOIN on a nullable foreign key

List all products with their supplier name and supplier country. Some products are Meridian Market's **own house brand** (`supplier_id` is NULL): show `'House brand'` as the supplier name and `'-'` as the country.

**Requirements:** Columns: `product_name`, `supplier_name`, `supplier_country`. Sort by `supplier_name`, then `product_name`.

**Expected result:** 60 rows

<details>
<summary>Preview expected output</summary>

| product_name | supplier_name | supplier_country |
|---|---|---|
| 1TB Portable SSD | Apex Components Inc | USA |
| HD Webcam 1080p | Apex Components Inc | USA |
| Mechanical Gaming Keyboard | Apex Components Inc | USA |
| STEM Robotics Kit | Apex Components Inc | USA |
| USB-C Fast Charger 65W | Apex Components Inc | USA |

*First 5 of 60 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i08_products_with_supplier.sql`](solutions/intermediate/i08_products_with_supplier.sql)

### 12. Multiple-Table JOINs

#### I09 Net Revenue by Category

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Joining 4 tables, filtering, aggregation

Calculate **net revenue** per category for the whole dataset. Show the category name, number of orders that included the category, units sold and net revenue (2 decimals).

**Requirements:** Columns: `category_name`, `orders`, `units_sold`, `net_revenue`. Sort by `net_revenue` descending.

**Expected result:** 8 rows

<details>
<summary>Preview expected output</summary>

| category_name | orders | units_sold | net_revenue |
|---|---|---|---|
| Electronics | 461 | 691 | 96650.43 |
| Home & Kitchen | 379 | 557 | 55084.02 |
| Sports & Outdoors | 357 | 558 | 46785.04 |
| Office Supplies | 307 | 496 | 43456.70 |
| Beauty & Personal Care | 340 | 514 | 20278.08 |

*First 5 of 8 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i09_revenue_by_category.sql`](solutions/intermediate/i09_revenue_by_category.sql)

#### I10 Top 10 Customers by Lifetime Spend

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Multi-table join, GROUP BY, ORDER BY + LIMIT

Find the **10 customers** with the highest net revenue (merchandise only). Show their name, country, loyalty tier, number of orders and net revenue.

**Requirements:** Columns: `customer_id`, `customer_name`, `country`, `loyalty_tier`, `orders`, `net_revenue`. 10 rows, highest revenue first.

**Expected result:** 10 rows

<details>
<summary>Preview expected output</summary>

| customer_id | customer_name | country | loyalty_tier | orders | net_revenue |
|---|---|---|---|---|---|
| 5 | William White | USA | *NULL* | 44 | 10499.89 |
| 83 | Noah Reddy | Canada | Bronze | 35 | 8314.53 |
| 198 | Lucas Lee | USA | Silver | 33 | 7669.38 |
| 236 | James Reddy | USA | Gold | 34 | 7466.98 |
| 142 | Ava King | India | Gold | 29 | 7129.97 |

*First 5 of 10 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i10_top_10_customers_by_revenue.sql`](solutions/intermediate/i10_top_10_customers_by_revenue.sql)

#### I11 Sales Staff Performance in 2024

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Multi-table join with date filter, COUNT DISTINCT

For each employee who handled orders in **2024**, show their name, manager's name, number of orders, number of distinct customers served, and net revenue.

**Requirements:** Columns: `employee_name`, `manager_name`, `orders`, `customers_served`, `net_revenue`. Sort by `net_revenue` descending.

**Expected result:** 8 rows

<details>
<summary>Preview expected output</summary>

| employee_name | manager_name | orders | customers_served | net_revenue |
|---|---|---|---|---|
| Isabella Rossi | Sophie Laurent | 46 | 41 | 10170.26 |
| Ava Martinez | Sophie Laurent | 36 | 30 | 7648.48 |
| Ethan Brooks | Sophie Laurent | 35 | 30 | 6930.56 |
| Jack Thompson | Kenji Watanabe | 27 | 21 | 5147.90 |
| Rahul Mehta | Kenji Watanabe | 33 | 27 | 4790.41 |

*First 5 of 8 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i11_sales_staff_performance_2024.sql`](solutions/intermediate/i11_sales_staff_performance_2024.sql)

#### I12 Revenue by Supplier Country

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Join chain across 4 tables with LEFT JOIN

Procurement wants to know how dependent the business is on each sourcing country. Calculate net revenue and units sold grouped by **supplier country** (use `'House brand'` for products without a supplier).

**Requirements:** Columns: `supplier_country`, `products_sold`, `units_sold`, `net_revenue`. Sort by `net_revenue` descending.

**Expected result:** 9 rows

<details>
<summary>Preview expected output</summary>

| supplier_country | products_sold | units_sold | net_revenue |
|---|---|---|---|
| USA | 20 | 1339 | 85771.69 |
| China | 5 | 342 | 70178.25 |
| India | 9 | 724 | 45741.91 |
| Germany | 4 | 299 | 40122.64 |
| Canada | 3 | 246 | 19739.72 |

*First 5 of 9 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i12_revenue_by_supplier_country.sql`](solutions/intermediate/i12_revenue_by_supplier_country.sql)

### 13. Subqueries

#### I13 Products Priced Above Average

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** Scalar subquery in WHERE

Return products whose price is **above the average price** of all products, and show the average next to each row for comparison.

**Requirements:** Columns: `product_name`, `unit_price`, `avg_price` (2 decimals). Sort by `unit_price` descending.

**Expected result:** 19 rows

<details>
<summary>Preview expected output</summary>

| product_name | unit_price | avg_price |
|---|---|---|
| 27-inch 4K Monitor | 349.99 | 75.66 |
| Espresso Machine | 299.00 | 75.66 |
| Ergonomic Office Chair | 279.00 | 75.66 |
| Smart Fitness Watch | 249.00 | 75.66 |
| Adjustable Dumbbell Pair | 229.00 | 75.66 |

*First 5 of 19 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i13_products_above_average_price.sql`](solutions/intermediate/i13_products_above_average_price.sql)

#### I14 Customers Active in December 2024

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** IN with a subquery

Return customers who placed **at least one order in December 2024**. Each customer should appear once.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `loyalty_tier`. Sort by `customer_id`.

**Expected result:** 100 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | loyalty_tier |
|---|---|---|---|
| 3 | James | Walker | Gold |
| 4 | Clara | Scott | Bronze |
| 5 | William | White | *NULL* |
| 6 | Zoe | Rodriguez | *NULL* |
| 8 | Zoe | Gupta | Gold |

*First 5 of 100 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i14_customers_ordering_in_december_2024.sql`](solutions/intermediate/i14_customers_ordering_in_december_2024.sql)

#### I15 Orders Larger Than the Average Order

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Derived table (subquery in FROM)

Compute each order's merchandise total, then return the orders from **November 2024** whose total is **more than twice** the average order total of all valid orders (not Cancelled/Returned).

**Requirements:** Columns: `order_id`, `order_date`, `order_total`. Sort by `order_total` descending.

**Expected result:** 10 rows

<details>
<summary>Preview expected output</summary>

| order_id | order_date | order_total |
|---|---|---|
| 1544 | 2024-11-29 | 740.06 |
| 1474 | 2024-11-11 | 701.08 |
| 1472 | 2024-11-10 | 696.00 |
| 1461 | 2024-11-08 | 660.95 |
| 1456 | 2024-11-07 | 458.00 |

*First 5 of 10 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i15_orders_above_average_value.sql`](solutions/intermediate/i15_orders_above_average_value.sql)

#### I16 Products That Have Never Sold

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** NOT IN vs NOT EXISTS, the NULL trap

Return products that do not appear in **any** order line.

**Requirements:** Columns: `product_id`, `product_name`, `launch_date`. Sort by `product_id`.

**Expected result:** 2 rows

<details>
<summary>Preview expected output</summary>

| product_id | product_name | launch_date |
|---|---|---|
| 52 | Wireless Label Printer | 2024-12-27 |
| 59 | Gourmet Spice Collection | 2024-12-30 |

</details>

➡️ **Solution:** [`solutions/intermediate/i16_products_never_sold.sql`](solutions/intermediate/i16_products_never_sold.sql)

#### I17 Each Category's Share of Revenue

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Scalar subquery in SELECT for percentage of total

Show each category's net revenue and its **percentage of total net revenue** (1 decimal).

**Requirements:** Columns: `category_name`, `net_revenue`, `pct_of_total`. Sort by `net_revenue` descending.

**Expected result:** 8 rows

<details>
<summary>Preview expected output</summary>

| category_name | net_revenue | pct_of_total |
|---|---|---|
| Electronics | 96650.43 | 32.1 |
| Home & Kitchen | 55084.02 | 18.3 |
| Sports & Outdoors | 46785.04 | 15.5 |
| Office Supplies | 43456.70 | 14.4 |
| Beauty & Personal Care | 20278.08 | 6.7 |

*First 5 of 8 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i17_category_revenue_share.sql`](solutions/intermediate/i17_category_revenue_share.sql)

### 14. Correlated Subqueries

#### I18 Most Expensive Product in Each Category

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Correlated subquery in WHERE

For each category, return the product(s) with the **highest price** in that category.

**Requirements:** Columns: `category_id`, `product_name`, `unit_price`. Sort by `category_id`.

**Expected result:** 8 rows

<details>
<summary>Preview expected output</summary>

| category_id | product_name | unit_price |
|---|---|---|
| 1 | 27-inch 4K Monitor | 349.99 |
| 2 | Espresso Machine | 299.00 |
| 3 | SQL for Analysts: A Practical Guide | 39.99 |
| 4 | Adjustable Dumbbell Pair | 229.00 |
| 5 | Hair Dryer Ionic 1800W | 79.00 |

*First 5 of 8 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i18_most_expensive_product_per_category.sql`](solutions/intermediate/i18_most_expensive_product_per_category.sql)

#### I19 Last Order of Each Platinum Customer

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Correlated scalar subquery in SELECT

For every **Platinum** customer, show their name, the date of their **most recent order** and how many days before 31 Dec 2024 that was. Customers with no orders should show NULL.

**Requirements:** Columns: `customer_id`, `customer_name`, `last_order_date`, `days_since_last_order`. Sort by `last_order_date` (NULLs last).

**Expected result:** 15 rows

<details>
<summary>Preview expected output</summary>

| customer_id | customer_name | last_order_date | days_since_last_order |
|---|---|---|---|
| 126 | Charlotte Anderson | 2024-06-07 | 207 |
| 252 | Ethan Rodriguez | 2024-06-13 | 201 |
| 208 | Clara Walker | 2024-07-03 | 181 |
| 168 | Leon Weber | 2024-08-21 | 132 |
| 25 | Liam Anderson | 2024-09-18 | 104 |

*First 5 of 15 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i19_platinum_customers_last_order.sql`](solutions/intermediate/i19_platinum_customers_last_order.sql)

#### I20 Customers Who Bought in Both 2023 and 2024

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** EXISTS with correlated subqueries

Find **retained customers**: those with at least one non-cancelled order in **2023** *and* at least one in **2024**. Return the count by country.

**Requirements:** Columns: `country`, `retained_customers`. Sort by `retained_customers` descending, then `country`.

**Expected result:** 6 rows

<details>
<summary>Preview expected output</summary>

| country | retained_customers |
|---|---|
| USA | 61 |
| India | 19 |
| Canada | 17 |
| Germany | 14 |
| UK | 14 |

*First 5 of 6 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i20_customers_active_both_years.sql`](solutions/intermediate/i20_customers_active_both_years.sql)

#### I21 Products Priced Above Their Category Average

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Correlated subquery comparing to a group average

Return products that are **more expensive than the average price of their own category**, with that category average and how far above it the product is.

**Requirements:** Columns: `product_name`, `category_id`, `unit_price`, `category_avg`, `above_avg_by`. Sort by `category_id`, then `above_avg_by` descending.

**Expected result:** 26 rows

<details>
<summary>Preview expected output</summary>

| product_name | category_id | unit_price | category_avg | above_avg_by |
|---|---|---|---|---|
| 27-inch 4K Monitor | 1 | 349.99 | 142.89 | 207.10 |
| Smart Fitness Watch | 1 | 249.00 | 142.89 | 106.11 |
| Wireless Noise-Cancelling Headphones | 1 | 199.99 | 142.89 | 57.10 |
| Wireless Earbuds Pro | 1 | 149.99 | 142.89 | 7.10 |
| Espresso Machine | 2 | 299.00 | 100.93 | 198.07 |

*First 5 of 26 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i21_products_above_category_average.sql`](solutions/intermediate/i21_products_above_category_average.sql)

### 15. Common Table Expressions (CTEs)

#### I22 Monthly Net Revenue for 2024

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** WITH (CTE), DATE_TRUNC

Using a CTE, produce a monthly report for **2024**: month, number of valid orders, net revenue, and average order value (2 decimals).

**Requirements:** Columns: `month`, `orders`, `net_revenue`, `avg_order_value`. 12 rows, chronological.

**Expected result:** 12 rows

<details>
<summary>Preview expected output</summary>

| month | orders | net_revenue | avg_order_value |
|---|---|---|---|
| 2024-01 | 52 | 11832.17 | 227.54 |
| 2024-02 | 48 | 8923.42 | 185.90 |
| 2024-03 | 61 | 10206.03 | 167.31 |
| 2024-04 | 59 | 11893.67 | 201.59 |
| 2024-05 | 60 | 11444.69 | 190.74 |

*First 5 of 12 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i22_monthly_revenue_2024.sql`](solutions/intermediate/i22_monthly_revenue_2024.sql)

#### I23 Customer Spend Segments

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** CTE + CASE + aggregation over the CTE

Segment customers by lifetime net revenue: **High value** (≥ 3,000), **Medium value** (1,000 – 2,999.99), **Low value** (> 0 and < 1,000) and **No purchases** (0 or never ordered). Report how many customers fall in each segment and their combined revenue.

**Requirements:** Columns: `segment`, `customers`, `segment_revenue`. Sort from High to No purchases.

**Expected result:** 4 rows

<details>
<summary>Preview expected output</summary>

| segment | customers | segment_revenue |
|---|---|---|
| High value | 20 | 105230.87 |
| Medium value | 83 | 139329.92 |
| Low value | 120 | 56815.28 |
| No purchases | 37 | 0.00 |

</details>

➡️ **Solution:** [`solutions/intermediate/i23_customer_spend_segments.sql`](solutions/intermediate/i23_customer_spend_segments.sql)

#### I24 Company Org Chart (Recursive CTE)

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** WITH RECURSIVE, hierarchy traversal

Build the reporting hierarchy starting from the CEO. For each employee show their **level** (CEO = 1), and the full **reporting path** from the CEO down to them, e.g. `Olivia Bennett > Marcus Hale > Sophie Laurent`.

**Requirements:** Columns: `level`, `employee_id`, `employee_name`, `job_title`, `reporting_path`. Sort by `reporting_path`.

**Expected result:** 18 rows

<details>
<summary>Preview expected output</summary>

| level | employee_id | employee_name | job_title | reporting_path |
|---|---|---|---|---|
| 1 | 1 | Olivia Bennett | Chief Executive Officer | Olivia Bennett |
| 2 | 4 | Daniel Okafor | Head of Customer Support | Olivia Bennett > Daniel Okafor |
| 3 | 16 | Amara Nwosu | Support Specialist | Olivia Bennett > Daniel Okafor > Amara Nwosu |
| 3 | 17 | Lucas Moreau | Support Specialist | Olivia Bennett > Daniel Okafor > Lucas Moreau |
| 2 | 2 | Marcus Hale | VP of Sales | Olivia Bennett > Marcus Hale |

*First 5 of 18 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i24_recursive_org_chart.sql`](solutions/intermediate/i24_recursive_org_chart.sql)

#### I25 Average Order Value by Loyalty Tier vs Overall

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Multiple CTEs referencing each other

Does the loyalty program bring bigger baskets? For each loyalty tier (`'Not enrolled'` for NULL), show the number of valid orders, average order value, and how that compares to the **overall** average order value as a difference and as a percentage.

**Requirements:** Columns: `loyalty_tier`, `orders`, `avg_order_value`, `overall_aov`, `diff_vs_overall`, `pct_vs_overall`. Sort by `avg_order_value` descending.

**Expected result:** 5 rows

<details>
<summary>Preview expected output</summary>

| loyalty_tier | orders | avg_order_value | overall_aov | diff_vs_overall | pct_vs_overall |
|---|---|---|---|---|---|
| Platinum | 77 | 207.62 | 202.54 | 5.08 | 2.5 |
| Not enrolled | 400 | 206.27 | 202.54 | 3.73 | 1.8 |
| Gold | 219 | 205.72 | 202.54 | 3.19 | 1.6 |
| Bronze | 510 | 203.62 | 202.54 | 1.08 | 0.5 |
| Silver | 282 | 191.43 | 202.54 | -11.11 | -5.5 |

</details>

➡️ **Solution:** [`solutions/intermediate/i25_aov_by_loyalty_tier_vs_overall.sql`](solutions/intermediate/i25_aov_by_loyalty_tier_vs_overall.sql)

### 16. CASE Expressions

#### I26 Price Band Distribution

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** CASE in SELECT and GROUP BY

Classify products into price bands — **Budget** (< 25), **Standard** (25 – 99.99), **Premium** (100 – 249.99), **Luxury** (≥ 250) — and count products and average stock per band.

**Requirements:** Columns: `price_band`, `products`, `avg_stock`. Sort from Budget to Luxury.

**Expected result:** 4 rows

<details>
<summary>Preview expected output</summary>

| price_band | products | avg_stock |
|---|---|---|
| Budget | 16 | 108 |
| Standard | 30 | 161 |
| Premium | 11 | 232 |
| Luxury | 3 | 127 |

</details>

➡️ **Solution:** [`solutions/intermediate/i26_product_price_bands.sql`](solutions/intermediate/i26_product_price_bands.sql)

#### I27 Shipping Speed Analysis

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** CASE with date arithmetic

For **online** orders (Web and Mobile) that have shipped, measure days from order to shipment and bucket them: **Next day** (≤ 1), **2–3 days**, **4–5 days**, **Over 5 days**. Show the number of orders and percentage per bucket.

**Requirements:** Columns: `shipping_speed`, `orders`, `pct_of_orders`. Sort from fastest to slowest.

**Expected result:** 4 rows

<details>
<summary>Preview expected output</summary>

| shipping_speed | orders | pct_of_orders |
|---|---|---|
| Next day | 260 | 20.7 |
| 2-3 days | 699 | 55.5 |
| 4-5 days | 234 | 18.6 |
| Over 5 days | 66 | 5.2 |

</details>

➡️ **Solution:** [`solutions/intermediate/i27_delivery_speed_buckets.sql`](solutions/intermediate/i27_delivery_speed_buckets.sql)

#### I28 Custom Sort Order for Loyalty Tiers

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** CASE in ORDER BY

List customers from **Australia** ordered by loyalty tier from most to least valuable: Platinum, Gold, Silver, Bronze, then not enrolled (NULL). Within a tier, sort by last name.

**Requirements:** Columns: `customer_id`, `first_name`, `last_name`, `loyalty_tier`. Custom tier order.

**Expected result:** 25 rows

<details>
<summary>Preview expected output</summary>

| customer_id | first_name | last_name | loyalty_tier |
|---|---|---|---|
| 167 | Daniel | Weber | Platinum |
| 71 | James | Becker | Gold |
| 154 | Mason | Hoffmann | Gold |
| 132 | Oliver | Lewis | Gold |
| 155 | Noah | Baker | Silver |

*First 5 of 25 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i28_custom_sort_loyalty_tier.sql`](solutions/intermediate/i28_custom_sort_loyalty_tier.sql)

### 17. UNION and UNION ALL

#### I29 Unified Contact Directory

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** UNION ALL, literal columns

Build one contact list containing **employees** and **suppliers**, with a column saying which kind of contact each row is.

**Requirements:** Columns: `contact_type`, `name`, `email`. Sort by `contact_type`, then `name`.

**Expected result:** 30 rows

<details>
<summary>Preview expected output</summary>

| contact_type | name | email |
|---|---|---|
| Employee | Amara Nwosu | amara.nwosu@meridianmarket.example.com |
| Employee | Ava Martinez | ava.martinez@meridianmarket.example.com |
| Employee | Carlos Mendes | carlos.mendes@meridianmarket.example.com |
| Employee | Daniel Okafor | daniel.okafor@meridianmarket.example.com |
| Employee | Ethan Brooks | ethan.brooks@meridianmarket.example.com |

*First 5 of 30 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i29_unified_contact_directory.sql`](solutions/intermediate/i29_unified_contact_directory.sql)

#### I30 Cities with Customers or Suppliers

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** UNION vs UNION ALL, INTERSECT

Return each distinct city (with country) where Meridian Market has **customers or suppliers**. Then, as a second query, list the cities where it has **both**.

**Requirements:** Query 1 columns: `city`, `country`. Sort by `country`, `city`. Query 2 (alternative section) shows the overlap.

**Expected result:** 36 rows

<details>
<summary>Preview expected output</summary>

| city | country |
|---|---|
| Brisbane | Australia |
| Melbourne | Australia |
| Perth | Australia |
| Sydney | Australia |
| Calgary | Canada |

*First 5 of 36 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i30_union_vs_union_all_cities.sql`](solutions/intermediate/i30_union_vs_union_all_cities.sql)

#### I31 Channel Revenue Report with a Total Row

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** UNION ALL to append a summary row

Show 2024 net revenue per sales channel, followed by a final **'TOTAL'** row with the overall figure.

**Requirements:** Columns: `channel`, `orders`, `net_revenue`. Channels by revenue descending, TOTAL last.

**Expected result:** 4 rows

<details>
<summary>Preview expected output</summary>

| channel | orders | net_revenue |
|---|---|---|
| Web | 423 | 88988.28 |
| Mobile | 255 | 50090.12 |
| In-Store | 171 | 32971.45 |
| TOTAL | 849 | 172049.84 |

</details>

➡️ **Solution:** [`solutions/intermediate/i31_channel_revenue_with_total_row.sql`](solutions/intermediate/i31_channel_revenue_with_total_row.sql)

### 18. Window Functions

#### I32 ROW_NUMBER vs RANK vs DENSE_RANK

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** ROW_NUMBER, RANK, DENSE_RANK, PARTITION BY

Within each department, rank employees by **hire year** (earliest first) using `ROW_NUMBER`, `RANK` and `DENSE_RANK` side by side, so the difference in how they treat **ties** is visible.

**Requirements:** Columns: `department`, `employee_name`, `hire_year`, `row_num`, `rnk`, `dense_rnk`. Sort by `department`, `row_num`.

**Expected result:** 18 rows

<details>
<summary>Preview expected output</summary>

| department | employee_name | hire_year | row_num | rnk | dense_rnk |
|---|---|---|---|---|---|
| Executive | Olivia Bennett | 2018 | 1 | 1 | 1 |
| Operations | Priya Raman | 2018 | 1 | 1 | 1 |
| Operations | Carlos Mendes | 2019 | 2 | 2 | 2 |
| Operations | Grace Kim | 2021 | 3 | 3 | 3 |
| Operations | Tom Fletcher | 2022 | 4 | 4 | 4 |

*First 5 of 18 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i32_rank_row_number_dense_rank.sql`](solutions/intermediate/i32_rank_row_number_dense_rank.sql)

#### I33 Rank Products by Revenue Within Each Category

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** RANK() OVER (PARTITION BY ... ORDER BY ...) on aggregated data

Rank products by net revenue **within their category** (1 = best seller). Also show each product's rank across the **whole store**.

**Requirements:** Columns: `category_name`, `product_name`, `net_revenue`, `rank_in_category`, `overall_rank`. Sort by `category_name`, `rank_in_category`.

**Expected result:** 58 rows

<details>
<summary>Preview expected output</summary>

| category_name | product_name | net_revenue | rank_in_category | overall_rank |
|---|---|---|---|---|
| Beauty & Personal Care | Hair Dryer Ionic 1800W | 6491.04 | 1 | 14 |
| Beauty & Personal Care | Electric Toothbrush | 3721.91 | 2 | 20 |
| Beauty & Personal Care | Vitamin C Face Serum | 2526.72 | 3 | 31 |
| Beauty & Personal Care | Men's Grooming Kit | 2502.11 | 4 | 32 |
| Beauty & Personal Care | Hydrating Night Cream | 2190.81 | 5 | 40 |

*First 5 of 58 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i33_rank_products_within_category.sql`](solutions/intermediate/i33_rank_products_within_category.sql)

#### I34 Top 3 Best-Selling Products per Category (by Units)

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** ROW_NUMBER in a CTE, filtering on the window result (Top-N per group)

For each category, return the **top 3 products by units sold** in **2024**.

**Requirements:** Columns: `category_name`, `position`, `product_name`, `units_sold`. Up to 3 rows per category; sort by `category_name`, `position`.

**Expected result:** 24 rows

<details>
<summary>Preview expected output</summary>

| category_name | position | product_name | units_sold |
|---|---|---|---|
| Beauty & Personal Care | 1 | Argan Oil Shampoo | 59 |
| Beauty & Personal Care | 2 | Vitamin C Face Serum | 56 |
| Beauty & Personal Care | 3 | Hair Dryer Ionic 1800W | 52 |
| Books | 1 | The Data Detective's Handbook | 58 |
| Books | 2 | Mindful Leadership | 50 |

*First 5 of 24 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i34_top_3_products_per_category.sql`](solutions/intermediate/i34_top_3_products_per_category.sql)

#### I35 Each Customer's First Order

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** ROW_NUMBER to pick one row per group

For each customer who has ordered, return the details of their **first ever order**: date, channel and whether they used a discount code. Then summarise: how many customers made their first purchase through each channel?

**Requirements:** Main query columns: `first_channel`, `customers`, `used_code_pct`. Sort by `customers` descending.

**Expected result:** 3 rows

<details>
<summary>Preview expected output</summary>

| first_channel | customers | used_code_pct |
|---|---|---|
| Web | 115 | 16.5 |
| Mobile | 73 | 17.8 |
| In-Store | 38 | 36.8 |

</details>

➡️ **Solution:** [`solutions/intermediate/i35_first_order_per_customer.sql`](solutions/intermediate/i35_first_order_per_customer.sql)

#### I36 Month-over-Month Revenue Growth

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** LAG, percentage change

For every month in the dataset, show net revenue, the **previous month's** revenue, the change, and the % change. Also show revenue for the **same month a year earlier** where available.

**Requirements:** Columns: `month`, `net_revenue`, `prev_month_revenue`, `mom_change`, `mom_pct`, `same_month_last_year`. 24 rows, chronological.

**Expected result:** 24 rows

<details>
<summary>Preview expected output</summary>

| month | net_revenue | prev_month_revenue | mom_change | mom_pct | same_month_last_year |
|---|---|---|---|---|---|
| 2023-01 | 9156.60 | *NULL* | *NULL* | *NULL* | *NULL* |
| 2023-02 | 6375.09 | 9156.60 | -2781.51 | -30.4 | *NULL* |
| 2023-03 | 8859.41 | 6375.09 | 2484.32 | 39.0 | *NULL* |
| 2023-04 | 8209.53 | 8859.41 | -649.88 | -7.3 | *NULL* |
| 2023-05 | 8487.78 | 8209.53 | 278.25 | 3.4 | *NULL* |

*First 5 of 24 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i36_month_over_month_growth.sql`](solutions/intermediate/i36_month_over_month_growth.sql)

#### I37 Time Between Consecutive Orders

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** LEAD, LAG, aggregating window results

For each customer's orders (excluding cancelled), use **LEAD** to find the date of their **next** order and the gap in days. Then report, per loyalty tier, the average and median number of days between consecutive orders.

**Requirements:** Columns: `loyalty_tier`, `repeat_gaps`, `avg_days_between`, `median_days_between`. Sort by `avg_days_between`.

**Expected result:** 5 rows

<details>
<summary>Preview expected output</summary>

| loyalty_tier | repeat_gaps | avg_days_between | median_days_between |
|---|---|---|---|
| Not enrolled | 371 | 50.5 | 26 |
| Bronze | 472 | 58.1 | 30 |
| Silver | 256 | 63.0 | 34.5 |
| Gold | 204 | 66.3 | 38.5 |
| Platinum | 65 | 79.5 | 40 |

</details>

➡️ **Solution:** [`solutions/intermediate/i37_days_between_orders_lead.sql`](solutions/intermediate/i37_days_between_orders_lead.sql)

#### I38 Running Total and 3-Month Moving Average

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** SUM() OVER (ORDER BY ...), window frames (ROWS BETWEEN)

For 2024, show each month's net revenue, the **year-to-date running total**, and a **3-month moving average** (current month and the two before it).

**Requirements:** Columns: `month`, `net_revenue`, `ytd_revenue`, `moving_avg_3m`. 12 rows.

**Expected result:** 12 rows

<details>
<summary>Preview expected output</summary>

| month | net_revenue | ytd_revenue | moving_avg_3m |
|---|---|---|---|
| Jan 2024 | 11832.17 | 11832.17 | 11832.17 |
| Feb 2024 | 8923.42 | 20755.59 | 10377.80 |
| Mar 2024 | 10206.03 | 30961.63 | 10320.54 |
| Apr 2024 | 11893.67 | 42855.30 | 10341.04 |
| May 2024 | 11444.69 | 54299.99 | 11181.47 |

*First 5 of 12 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i38_running_total_and_moving_average.sql`](solutions/intermediate/i38_running_total_and_moving_average.sql)

#### I39 Salary Compared to Department Average

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Aggregate window functions (AVG/SUM/COUNT OVER PARTITION BY)

Show every employee with their salary, their **department's average salary**, the difference, and what **share of the department's payroll** they represent.

**Requirements:** Columns: `department`, `employee_name`, `salary`, `dept_avg_salary`, `diff_from_avg`, `pct_of_dept_payroll`, `dept_headcount`. Sort by `department`, `salary` descending.

**Expected result:** 18 rows

<details>
<summary>Preview expected output</summary>

| department | employee_name | salary | dept_avg_salary | diff_from_avg | pct_of_dept_payroll | dept_headcount |
|---|---|---|---|---|---|---|
| Executive | Olivia Bennett | 245000.00 | 245000.00 | 0.00 | 100.0 | 1 |
| Operations | Priya Raman | 162000.00 | 79700.00 | 82300.00 | 40.7 | 5 |
| Operations | Carlos Mendes | 78000.00 | 79700.00 | -1700.00 | 19.6 | 5 |
| Operations | Zoe Campbell | 72000.00 | 79700.00 | -7700.00 | 18.1 | 5 |
| Operations | Grace Kim | 44000.00 | 79700.00 | -35700.00 | 11.0 | 5 |

*First 5 of 18 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i39_salary_vs_department_average.sql`](solutions/intermediate/i39_salary_vs_department_average.sql)

### 19. Date and String Functions

#### I40 Busiest Days of the Week

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** EXTRACT(ISODOW), TO_CHAR

Which days of the week get the most orders? Show the day name, number of orders and the average orders per occurrence of that weekday in the dataset.

**Requirements:** Columns: `day_of_week`, `orders`, `avg_orders_per_day`. Sort Monday → Sunday.

**Expected result:** 7 rows

<details>
<summary>Preview expected output</summary>

| day_of_week | orders | avg_orders_per_day |
|---|---|---|
| Monday | 221 | 2.23 |
| Tuesday | 236 | 2.51 |
| Wednesday | 239 | 2.57 |
| Thursday | 248 | 2.64 |
| Friday | 230 | 2.40 |

*First 5 of 7 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i40_orders_by_day_of_week.sql`](solutions/intermediate/i40_orders_by_day_of_week.sql)

#### I41 Customer Age Groups

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** AGE(), DATE_PART, CASE on derived values

Calculate each customer's age **as of 31 Dec 2024** and group them into **18–24, 25–34, 35–44, 45–54, 55+** and **Unknown** (no birth date). Count customers per group.

**Requirements:** Columns: `age_group`, `customers`. Sort by age group, Unknown last.

**Expected result:** 6 rows

<details>
<summary>Preview expected output</summary>

| age_group | customers |
|---|---|
| 18-24 | 29 |
| 25-34 | 46 |
| 35-44 | 40 |
| 45-54 | 45 |
| 55+ | 78 |

*First 5 of 6 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i41_customer_age_groups.sql`](solutions/intermediate/i41_customer_age_groups.sql)

#### I42 Email Domain Breakdown

**Difficulty:** 🟢 Easy &nbsp;·&nbsp; **Concepts:** SPLIT_PART, POSITION, SUBSTRING

Extract the **domain** (the part after `@`) from each customer email and count customers per domain.

**Requirements:** Columns: `email_domain`, `customers`. Sort by `customers` descending, then domain.

**Expected result:** 4 rows

<details>
<summary>Preview expected output</summary>

| email_domain | customers |
|---|---|
| mail.example.com | 73 |
| example.org | 69 |
| example.com | 65 |
| example.net | 53 |

</details>

➡️ **Solution:** [`solutions/intermediate/i42_email_domain_analysis.sql`](solutions/intermediate/i42_email_domain_analysis.sql)

#### I43 Formatted Labels for Invoices

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** UPPER, INITCAP, LEFT, LPAD, LENGTH, REPLACE, CONCAT_WS

Generate invoice-ready labels for the **10 most recent** orders: an invoice number like `INV-2024-001697` (year + order id padded to 6 digits), the customer as `LASTNAME, F.`, a masked phone (only the last 4 digits visible, e.g. `***-6789`, or `-` if missing) and the shipping location as `City (Country)`.

**Requirements:** Columns: `invoice_no`, `customer_label`, `masked_phone`, `ship_to`. Most recent orders first.

**Expected result:** 10 rows

<details>
<summary>Preview expected output</summary>

| invoice_no | customer_label | masked_phone | ship_to |
|---|---|---|---|
| INV-2024-001697 | ANDERSON, T. | ***-8700 | Birmingham (UK) |
| INV-2024-001696 | WEBER, A. | ***-6036 | Hyderabad (India) |
| INV-2024-001695 | SHARMA, D. | - | Berlin (Germany) |
| INV-2024-001694 | JOHNSON, M. | - | Edinburgh (UK) |
| INV-2024-001693 | WHITE, W. | ***-6727 | San Francisco (USA) |

*First 5 of 10 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i43_string_formatting.sql`](solutions/intermediate/i43_string_formatting.sql)

#### I44 Time from Sign-up to First Purchase

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** Date subtraction, EXTRACT, aggregation of date differences

For customers who signed up in **2023 or 2024** and have ordered, compute the days between `signup_date` and their first order. Report the number of customers, average and maximum days, and how many bought within **7 days**, by sign-up year.

**Requirements:** Columns: `signup_year`, `customers`, `avg_days_to_first_order`, `max_days`, `bought_within_7_days`. Sort by `signup_year`.

**Expected result:** 2 rows

<details>
<summary>Preview expected output</summary>

| signup_year | customers | avg_days_to_first_order | max_days | bought_within_7_days |
|---|---|---|---|---|
| 2023 | 68 | 77.2 | 390 | 10 |
| 2024 | 65 | 73.2 | 293 | 8 |

</details>

➡️ **Solution:** [`solutions/intermediate/i44_signup_to_first_order.sql`](solutions/intermediate/i44_signup_to_first_order.sql)

### 20. Conditional Aggregation

#### I45 Pivot: Order Status by Channel

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** COUNT(*) FILTER, SUM(CASE WHEN ...) pivoting

Turn the channel/status breakdown from B25 into a **pivot table**: one row per channel, one column per status, plus a total column.

**Requirements:** Columns: `channel`, `delivered`, `shipped`, `processing`, `returned`, `cancelled`, `total`. Sort by `total` descending.

**Expected result:** 3 rows

<details>
<summary>Preview expected output</summary>

| channel | delivered | shipped | processing | returned | cancelled | total |
|---|---|---|---|---|---|---|
| Web | 696 | 19 | 15 | 58 | 53 | 841 |
| Mobile | 443 | 12 | 2 | 31 | 32 | 520 |
| In-Store | 288 | 9 | 4 | 16 | 19 | 336 |

</details>

➡️ **Solution:** [`solutions/intermediate/i45_pivot_order_status_by_channel.sql`](solutions/intermediate/i45_pivot_order_status_by_channel.sql)

#### I46 Year-over-Year Revenue by Category

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** SUM(...) FILTER for year columns, growth calculation

For each category show **2023 revenue**, **2024 revenue**, the absolute change and the **growth %** (1 decimal), in a single query without joins between years.

**Requirements:** Columns: `category_name`, `revenue_2023`, `revenue_2024`, `change`, `growth_pct`. Sort by `growth_pct` descending.

**Expected result:** 8 rows

<details>
<summary>Preview expected output</summary>

| category_name | revenue_2023 | revenue_2024 | change | growth_pct |
|---|---|---|---|---|
| Toys & Games | 4767.62 | 9742.48 | 4974.86 | 104.3 |
| Beauty & Personal Care | 7599.55 | 12678.53 | 5078.98 | 66.8 |
| Grocery & Gourmet | 4323.93 | 7095.70 | 2771.77 | 64.1 |
| Sports & Outdoors | 19401.72 | 27383.31 | 7981.59 | 41.1 |
| Office Supplies | 18622.71 | 24833.99 | 6211.28 | 33.4 |

*First 5 of 8 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i46_category_revenue_yoy.sql`](solutions/intermediate/i46_category_revenue_yoy.sql)

#### I47 Cancellation and Return Rates

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** AVG(CASE ...) for rates, conditional sums of money

For each channel, calculate the **cancellation rate** and **return rate** (as % of orders, 1 decimal), and the **merchandise value lost** to returns.

**Requirements:** Columns: `channel`, `orders`, `cancel_rate_pct`, `return_rate_pct`, `returned_value`. Sort by `return_rate_pct` descending.

**Expected result:** 3 rows

<details>
<summary>Preview expected output</summary>

| channel | orders | cancel_rate_pct | return_rate_pct | returned_value |
|---|---|---|---|---|
| Web | 841 | 6.3 | 6.9 | 13441.37 |
| Mobile | 520 | 6.2 | 6.0 | 7822.37 |
| In-Store | 336 | 5.7 | 4.8 | 1866.98 |

</details>

➡️ **Solution:** [`solutions/intermediate/i47_cancellation_return_rates.sql`](solutions/intermediate/i47_cancellation_return_rates.sql)

### 21. Advanced GROUP BY (ROLLUP, CUBE, GROUPING SETS)

#### I48 Revenue by Year and Quarter with Subtotals

**Difficulty:** 🟡 Medium &nbsp;·&nbsp; **Concepts:** GROUP BY ROLLUP, GROUPING()

Report net revenue by **year and quarter**, with a **subtotal per year** and a **grand total**, using `ROLLUP`. Label subtotal rows clearly.

**Requirements:** Columns: `year`, `quarter`, `net_revenue`. Quarters, then the year subtotal, then the grand total.

**Expected result:** 11 rows

<details>
<summary>Preview expected output</summary>

| year | quarter | net_revenue |
|---|---|---|
| 2023 | Q1 | 24391.10 |
| 2023 | Q2 | 26496.64 |
| 2023 | Q3 | 28628.39 |
| 2023 | Q4 | 49810.09 |
| 2023 | Year total | 129326.22 |

*First 5 of 11 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i48_rollup_year_quarter.sql`](solutions/intermediate/i48_rollup_year_quarter.sql)

#### I49 Revenue Cube: Country × Channel

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** GROUP BY CUBE

Using `CUBE`, produce 2024 net revenue for every combination of **shipping country** and **channel**, plus totals per country, totals per channel and a grand total.

**Requirements:** Columns: `country`, `channel`, `net_revenue`. Use `'All countries'` / `'All channels'` labels.

**Expected result:** 28 rows

<details>
<summary>Preview expected output</summary>

| country | channel | net_revenue |
|---|---|---|
| Australia | In-Store | 2341.42 |
| Australia | Mobile | 3983.78 |
| Australia | Web | 9319.87 |
| Australia | All channels | 15645.06 |
| Canada | In-Store | 6333.18 |

*First 5 of 28 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i49_cube_country_channel.sql`](solutions/intermediate/i49_cube_country_channel.sql)

#### I50 Customer Counts with GROUPING SETS

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** GROUPING SETS, GROUPING()

In a single query, count customers **by country**, **by loyalty tier**, **by gender** and **overall** — four independent breakdowns stacked in one result with a column identifying the breakdown.

**Requirements:** Columns: `breakdown`, `value`, `customers`. Sort by `breakdown`, then `customers` descending.

**Expected result:** 15 rows

<details>
<summary>Preview expected output</summary>

| breakdown | value | customers |
|---|---|---|
| Country | USA | 105 |
| Country | India | 41 |
| Country | Canada | 36 |
| Country | Germany | 28 |
| Country | Australia | 25 |

*First 5 of 15 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i50_grouping_sets_customer_counts.sql`](solutions/intermediate/i50_grouping_sets_customer_counts.sql)

### 22. Capstone Challenges

#### I51 RFM Customer Scoring

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** CTEs + NTILE window function + CASE

Score customers on **Recency** (days since last order as of 2024-12-31), **Frequency** (number of valid orders) and **Monetary** value (net revenue), each from 1 (worst) to 4 (best) using quartiles. Label: **Champions** (R ≥ 3 and F ≥ 3 and M ≥ 3), **At risk** (R = 1 and F ≥ 3), **New / promising** (R = 4 and F ≤ 2), otherwise **Regular**. Count customers and average revenue per label.

**Requirements:** Columns: `rfm_segment`, `customers`, `avg_revenue`, `avg_orders`, `avg_recency_days`. Sort by `avg_revenue` descending.

**Expected result:** 4 rows

<details>
<summary>Preview expected output</summary>

| rfm_segment | customers | avg_revenue | avg_orders | avg_recency_days |
|---|---|---|---|---|
| Champions | 54 | 2933.09 | 13.7 | 16 |
| At risk | 16 | 1838.28 | 7.9 | 209 |
| Regular | 133 | 782.49 | 4.3 | 105 |
| New / promising | 20 | 475.28 | 2.4 | 8 |

</details>

➡️ **Solution:** [`solutions/intermediate/i51_rfm_customer_scoring.sql`](solutions/intermediate/i51_rfm_customer_scoring.sql)

#### I52 Frequently Bought Together

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** Self join on order_items, pair counting

Find the **10 product pairs** that appear together in the same order most often (market-basket analysis). Each pair should be listed once (A+B, not also B+A).

**Requirements:** Columns: `product_a`, `product_b`, `orders_together`. 10 rows, most frequent first.

**Expected result:** 10 rows

<details>
<summary>Preview expected output</summary>

| product_a | product_b | orders_together |
|---|---|---|
| 27-inch 4K Monitor | Dark Chocolate Gift Box | 8 |
| SQL for Analysts: A Practical Guide | Hiking Backpack 40L | 7 |
| Smart Fitness Watch | Dark Chocolate Gift Box | 7 |
| USB-C Fast Charger 65W | The Data Detective's Handbook | 7 |
| Yoga Mat Premium 6mm | Mixed Nuts Variety Pack | 7 |

*First 5 of 10 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i52_frequently_bought_together.sql`](solutions/intermediate/i52_frequently_bought_together.sql)

#### I53 Quarterly Cohort Repeat-Purchase Rate

**Difficulty:** 🔴 Hard &nbsp;·&nbsp; **Concepts:** Cohorts, CTE chains, conditional aggregation, date intervals

Group customers into **cohorts by the quarter of their first order** (2023 Q1 – 2024 Q3). For each cohort, report its size and the percentage of customers who placed **another order within 90 days** of their first order and within **180 days**.

**Requirements:** Columns: `cohort`, `cohort_size`, `repeat_90d_pct`, `repeat_180d_pct`. Chronological.

**Expected result:** 7 rows

<details>
<summary>Preview expected output</summary>

| cohort | cohort_size | repeat_90d_pct | repeat_180d_pct |
|---|---|---|---|
| 2023-Q1 | 62 | 56.5 | 82.3 |
| 2023-Q2 | 32 | 56.3 | 87.5 |
| 2023-Q3 | 30 | 63.3 | 93.3 |
| 2023-Q4 | 19 | 63.2 | 84.2 |
| 2024-Q1 | 17 | 35.3 | 58.8 |

*First 5 of 7 rows.*

</details>

➡️ **Solution:** [`solutions/intermediate/i53_quarterly_cohort_retention.sql`](solutions/intermediate/i53_quarterly_cohort_retention.sql)

---

## 🙌 Contributing

Contributions are welcome! Good first contributions:

- A new problem that practises an existing topic in a fresh, realistic way
- A MySQL / SQL Server / SQLite version of an existing solution (as an extra *Alternative* block)
- Fixes to typos or clearer explanations

Please keep the conventions: one problem per file, the `<id>_<snake_case_title>.sql` naming pattern, the standard header block, and a link from this README.

## 📄 License

Released under the [MIT License](LICENSE). The dataset is entirely fictional and free to use for learning, teaching and workshops.

---

<p align="center"><b>Happy querying! 🚀</b><br>If this repository helped you, consider giving it a ⭐</p>
