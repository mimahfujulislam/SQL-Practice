-- =============================================================================
-- I43 · Formatted Labels for Invoices
-- -----------------------------------------------------------------------------
-- Level      : Intermediate (Medium)
-- Topic      : 19. Date and String Functions
-- Concepts   : UPPER, INITCAP, LEFT, LPAD, LENGTH, REPLACE, CONCAT_WS
-- Dialect    : PostgreSQL 13+
--
-- Problem
--   Generate invoice-ready labels for the 10 most recent orders: an
--   invoice number like INV-2024-001697 (year + order id padded to 6
--   digits), the customer as LASTNAME, F., a masked phone (only the last
--   4 digits visible, e.g. *-6789, or - if missing) and the shipping
--   location as City (Country).
--
-- Expected output
--   Columns: invoice_no, customer_label, masked_phone, ship_to. Most
--   recent orders first.
-- =============================================================================

-- Approach
--   LPAD(text, 6, '0') left-pads to 6 characters.
--   LEFT(text, n) / RIGHT(text, n) take the first / last n characters.
--   UPPER() upper-cases; CONCAT_WS(sep, ...) joins values with a separator, skipping NULLs.
--   order_id must be cast to text before LPAD.

SELECT
    'INV-' || EXTRACT(YEAR FROM o.order_date) || '-' || LPAD(o.order_id::text, 6, '0') AS invoice_no,
    UPPER(c.last_name) || ', ' || LEFT(c.first_name, 1) || '.'                          AS customer_label,
    COALESCE('***-' || RIGHT(REPLACE(c.phone, ' ', ''), 4), '-')                         AS masked_phone,
    CONCAT_WS(' ', o.shipping_city, '(' || o.shipping_country || ')')                   AS ship_to
FROM orders    AS o
JOIN customers AS c ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC, o.order_id DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- Alternative 1
--   FORMAT() works like printf: %s = string, %06s is not supported, so we
--   still LPAD.
-- -----------------------------------------------------------------------------
SELECT FORMAT('INV-%s-%s', EXTRACT(YEAR FROM order_date), LPAD(order_id::text, 6, '0')) AS invoice_no
FROM orders
ORDER BY order_date DESC, order_id DESC
LIMIT 10;
