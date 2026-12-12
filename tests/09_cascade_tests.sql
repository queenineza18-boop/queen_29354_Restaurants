-- =====================================================================
-- File        : tests/09_cascade_tests.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Demonstrates the three delete rules on real rows with
--               counts before and after: ON DELETE CASCADE, ON DELETE
--               SET NULL and NO ACTION. Everything is rolled back.
-- Run after   : database/dml/07_load_tables.sql
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR CONTINUE
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER, SYSTIMESTAMP FROM dual;

-- ---------------------------------------------------------------------
-- 1. ON DELETE CASCADE  (fk_order_line_order)
--    A receipt with 2 lines and no payment: deleting it deletes its lines.
-- ---------------------------------------------------------------------
INSERT INTO orders (order_id, order_no, outlet_code, ordered_at, status)
VALUES (900001, 'TEST-CASCADE-01', 'SHOP001', SYSTIMESTAMP, 'OPEN');
INSERT INTO order_line (order_id, menu_item_id, line_no, quantity, unit_price, line_total)
SELECT 900001, menu_item_id, ROWNUM, 1, unit_price, unit_price
  FROM menu_item WHERE ROWNUM <= 2;

SELECT COUNT(*) AS lines_before FROM order_line WHERE order_id = 900001;
DELETE FROM orders WHERE order_id = 900001;
SELECT COUNT(*) AS lines_after  FROM order_line WHERE order_id = 900001;   -- 0

-- ---------------------------------------------------------------------
-- 2. ON DELETE SET NULL  (fk_orders_staff)
--    A cashier who leaves: their receipts stay, staff_id becomes NULL.
-- ---------------------------------------------------------------------
INSERT INTO staff (staff_id, outlet_code, full_name, role, hire_date)
VALUES (900, 'SHOP001', 'Test Leaver', 'CASHIER', DATE '2024-01-01');
UPDATE orders SET staff_id = 900 WHERE order_id IN (1, 2, 3);

SELECT order_id, staff_id FROM orders WHERE order_id IN (1, 2, 3);
DELETE FROM staff WHERE staff_id = 900;
SELECT order_id, staff_id FROM orders WHERE order_id IN (1, 2, 3);        -- staff_id NULL

-- ---------------------------------------------------------------------
-- 3. NO ACTION  (fk_payment_order)
--    A paid receipt cannot be deleted: Oracle refuses with ORA-02292.
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS payments_on_order_1 FROM payment WHERE order_id = 1;
DELETE FROM orders WHERE order_id = 1;                                    -- ORA-02292
SELECT COUNT(*) AS order_1_still_there FROM orders WHERE order_id = 1;    -- 1

-- 3b. NO ACTION on the menu: a product that has sold cannot be deleted
DELETE FROM menu_item
 WHERE menu_item_id = (SELECT menu_item_id FROM order_line WHERE ROWNUM = 1); -- ORA-02292

ROLLBACK;

-- The decision table, straight from the data dictionary
COLUMN constraint_name FORMAT A32
COLUMN child  FORMAT A22
COLUMN parent FORMAT A16
SELECT c.constraint_name, c.table_name AS child, p.table_name AS parent, c.delete_rule
  FROM user_constraints c
  JOIN user_constraints p ON p.constraint_name = c.r_constraint_name
 WHERE c.constraint_type = 'R'
 ORDER BY c.delete_rule, c.table_name;
