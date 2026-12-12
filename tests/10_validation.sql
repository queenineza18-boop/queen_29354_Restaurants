-- =====================================================================
-- File        : tests/10_validation.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Proves the load is complete and correct: staging vs table
--               counts, no orphans, the Phase II figures recomputed from
--               the tables, and every constraint ENABLED / VALIDATED.
-- Run after   : database/dml/07_load_tables.sql
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER, SYSTIMESTAMP FROM dual;

-- V1 Staging vs loaded (each pair must be equal)
SELECT 'receipts' AS what,
       (SELECT COUNT(*) FROM stg_receipt_clean) AS staging,
       (SELECT COUNT(*) FROM orders)            AS loaded FROM dual
UNION ALL
SELECT 'lines',    (SELECT COUNT(*) FROM stg_line),          (SELECT COUNT(*) FROM order_line) FROM dual
UNION ALL
SELECT 'products', (SELECT COUNT(*) FROM stg_product_clean), (SELECT COUNT(*) FROM menu_item)  FROM dual
UNION ALL
SELECT 'payments', (SELECT COUNT(*) FROM stg_receipt_clean), (SELECT COUNT(*) FROM payment)    FROM dual;

-- V2 Orphans (all must be 0)
SELECT
  (SELECT COUNT(*) FROM order_line ol WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.order_id = ol.order_id))        AS lines_without_order,
  (SELECT COUNT(*) FROM orders o WHERE NOT EXISTS (SELECT 1 FROM order_line ol WHERE ol.order_id = o.order_id))        AS orders_without_lines,
  (SELECT COUNT(*) FROM orders o WHERE NOT EXISTS (SELECT 1 FROM payment p WHERE p.order_id = o.order_id))             AS orders_without_payment,
  (SELECT COUNT(*) FROM menu_item mi WHERE NOT EXISTS (SELECT 1 FROM menu_category c WHERE c.category_id = mi.category_id)) AS items_without_category
FROM dual;

-- V3 Phase II figures recomputed from the tables
SELECT COUNT(*)                                          AS receipts,
       SUM(total_amount)                                 AS gross_takings,
       SUM(CASE WHEN total_amount = 0 THEN 1 ELSE 0 END) AS zero_value_receipts,
       MIN(ordered_at)                                   AS first_sale,
       MAX(ordered_at)                                   AS last_sale
  FROM orders;

SELECT method_code, COUNT(*) AS payments, SUM(amount) AS amount
  FROM payment GROUP BY method_code ORDER BY method_code;

SELECT sale_day, receipts, items_sold, total_amount
  FROM vw_daily_sales ORDER BY sale_day;

-- V4 Header money matches the payment (amount_paid = sum of payments)
SELECT COUNT(*) AS orders_where_paid_differs
  FROM orders o
 WHERE o.amount_paid <> (SELECT NVL(SUM(p.amount),0) FROM payment p
                          WHERE p.order_id = o.order_id AND p.status = 'SETTLED');

-- V5 Sample data, shown for the screenshot
SELECT * FROM vw_order_detail WHERE ROWNUM <= 10 ORDER BY order_no, line_no;

-- V6 Constraint health
SELECT status, validated, COUNT(*) AS constraints
  FROM user_constraints
 WHERE table_name NOT LIKE 'STG%'
 GROUP BY status, validated;
