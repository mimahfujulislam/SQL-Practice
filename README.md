# 🧩 Solutions Guide

This folder contains one `.sql` file per problem in the [main README](../README.md). Every file has been executed against the Meridian Market database on **PostgreSQL 16** and runs without errors.

> **Try first, peek later.** Write your own query for a problem before opening its solution. The [Checking your answer](#-checking-your-answer) section shows how to compare your result against the official one automatically.

## 📁 How the files are organized

```
solutions/
├── README.md                  ← you are here
├── basic/                     ← 34 problems (B01–B34), topics 1–9
│   ├── b01_product_catalog.sql
│   ├── b02_customer_full_names.sql
│   └── ...
└── intermediate/              ← 53 problems (I01–I53), topics 10–22
    ├── i01_products_with_category_names.sql
    ├── i02_order_line_details.sql
    └── ...
```

### Naming convention

```
<level letter><two-digit number>_<short_snake_case_title>.sql
     b              07           _black_friday_orders     .sql
```

- `b` = basic, `i` = intermediate.
- The number matches the problem ID in the README (`B07` → `b07_…`), so files sort in the recommended learning order.

### Anatomy of a solution file

Every file follows the same layout:

```sql
-- ============================================================
-- B30 · Poorly Rated Products            ← ID and title
-- ------------------------------------------------------------
-- Level / Topic / Concepts / Dialect     ← metadata
-- Problem                                ← the full problem statement
-- Expected output                        ← required columns and sort order
-- ============================================================

-- Approach                               ← WHY the query is written this way
--   ...

SELECT ...;                               ← ✅ the main solution

-- ------------------------------------------------------------
-- Alternative 1                          ← other valid approaches, portable
--   explanation                             versions, or performance notes
-- ------------------------------------------------------------
SELECT ...;
```

The **main solution** is always the first statement. Alternatives (where present) are separate, complete statements you can run on their own. A section labelled **Note** is commentary only.

## 🔧 Database setup

You need **PostgreSQL 13 or newer** (any edition: local install, Docker, or a free cloud instance). All solutions use standard PostgreSQL. No extensions are required.

### Option A — one-file setup (recommended)

From the repository root:

```bash
createdb meridian_market
psql -d meridian_market -f setup/database_setup.sql
```

The script creates all 9 tables, inserts the data, and prints the row count of each table. Re-running it safely drops and rebuilds everything, which is handy if you've modified data while experimenting.

### Option B — load from CSV

```bash
createdb meridian_market
psql -d meridian_market -f setup/load_from_csv.sql    # run from the repo root
```

### Option C — Docker (no local install)

```bash
docker run --name meridian-pg -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:16
docker cp setup/database_setup.sql meridian-pg:/tmp/
docker exec -it meridian-pg createdb -U postgres meridian_market
docker exec -it meridian-pg psql -U postgres -d meridian_market -f /tmp/database_setup.sql
```

Then connect with `psql -h localhost -U postgres -d meridian_market` (password `postgres`) or any GUI client.

### Option D — GUI clients (pgAdmin, DBeaver, DataGrip, VS Code)

1. Create a database named `meridian_market`.
2. Open `setup/database_setup.sql` in the client's query editor and execute the whole script.
3. Open any solution file and run it.

> **Connection flags:** add `-h <host> -p <port> -U <user>` to `psql`/`createdb` if you are not using the defaults.

## 🏃 Running the solutions

| What you want | Command |
|---------------|---------|
| Run one solution file | `psql -d meridian_market -f solutions/basic/b01_product_catalog.sql` |
| Run it from inside `psql` | `\i solutions/basic/b01_product_catalog.sql` |
| Show `NULL` visibly | `\pset null '(null)'` (inside `psql`) |
| Prettier wide tables | `\x auto` (inside `psql`) |
| Run every file as a smoke test | `for f in solutions/*/*.sql; do psql -d meridian_market -X -q -v ON_ERROR_STOP=1 -f "$f" > /dev/null \|\| echo "FAILED: $f"; done` |

Running a file executes the main solution **and** any alternatives, so you may see several result sets. The first one is the main answer.

## ✅ Checking your answer

Your result is correct if it has the same rows as the official solution. Let SQL do the comparison with `EXCEPT`. Both queries must return the same columns in the same order, and you should remove the `ORDER BY`/`LIMIT` from each before comparing:

```sql
-- rows you returned that the solution does not
(  /* your query */  )
EXCEPT
(  /* solution query */  );

-- rows the solution returns that you missed
(  /* solution query */  )
EXCEPT
(  /* your query */  );
```

Both returning zero rows means your answer matches. The README also shows the **expected row count** and a **preview of the first rows** for every problem.

> Different-but-correct is fine! SQL usually has several valid ways to reach the same result. If your rows match, your solution is correct, even if it looks nothing like the official one.

## 🧭 How beginners should follow the repository

1. **Set up the database** (Option A above) and run `SELECT * FROM customers LIMIT 5;` to make sure it works.
2. **Read the [dataset guide](../dataset/README.md)**, especially the relationship table and the business rules (what "net revenue" means).
3. **Work through the problems in order.** IDs are ordered so each problem uses only concepts introduced before it or in its own section.
4. For each problem:
   1. Read the statement and the **Requirements** line (columns + sort order) in the main README.
   2. Write your query and run it.
   3. Compare the row count and preview with the README, or use the `EXCEPT` check above.
   4. Open the solution file and read the **Approach** comments, even if you got it right. They explain common traps.
   5. Run the **alternatives** and compare their output and readability.
5. **Revisit.** Many intermediate problems ask the same business question as a basic one with a more powerful tool (e.g. B25 → I45, I13 → I21 → I39). Comparing the approaches is where real understanding forms.

### Suggested pace

| Week | Problems | Focus |
|------|----------|-------|
| 1 | B01 – B20 | Reading data: SELECT, filtering, sorting, patterns |
| 2 | B21 – B34 | Summarising data: aggregates, GROUP BY, HAVING, NULLs |
| 3 | I01 – I21 | Combining tables: joins and subqueries |
| 4 | I22 – I39 | Structuring logic: CTEs, CASE, UNION, window functions |
| 5 | I40 – I53 | Analyst toolkit: dates, strings, pivots, ROLLUP/CUBE, capstones |

## 🐬 Using MySQL instead?

The repository targets **PostgreSQL**. Most basic solutions run unchanged on MySQL 8, but some PostgreSQL features need a translation:

| PostgreSQL (used here) | MySQL 8 equivalent |
|------------------------|--------------------|
| `a \|\| b` (concatenate) | `CONCAT(a, b)` |
| `ILIKE '%x%'` | `LIKE '%x%'` (case-insensitive by default collation) |
| `COUNT(*) FILTER (WHERE …)` | `SUM(CASE WHEN … THEN 1 ELSE 0 END)` |
| `date1 - date2` (days) | `DATEDIFF(date1, date2)` |
| `date + 90` | `DATE_ADD(date, INTERVAL 90 DAY)` |
| `DATE_TRUNC('month', d)` | `DATE_FORMAT(d, '%Y-%m-01')` |
| `TO_CHAR(d, 'YYYY-MM')` | `DATE_FORMAT(d, '%Y-%m')` |
| `AGE(a, b)` | `TIMESTAMPDIFF(YEAR, b, a)` |
| `SPLIT_PART(s, '@', 2)` | `SUBSTRING_INDEX(s, '@', -1)` |
| `x::int` | `CAST(x AS SIGNED)` |
| `DISTINCT ON (…)` | `ROW_NUMBER()` in a subquery |
| `GROUP BY ROLLUP (a, b)` | `GROUP BY a, b WITH ROLLUP` |
| `CUBE`, `GROUPING SETS` | Not supported: use `UNION ALL` |
| `PERCENTILE_CONT` | Not supported |
| `CROSS JOIN LATERAL` | `JOIN LATERAL` (8.0.14+) |
| `NULLS LAST` | `ORDER BY col IS NULL, col` |
| `INTERSECT` / `EXCEPT` | Supported from 8.0.31 |
