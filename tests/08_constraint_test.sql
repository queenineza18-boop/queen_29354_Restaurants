-- =====================================================================
-- File        : tests/08_constraint_test.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Proves every constraint type works: each statement below
--               is EXPECTED TO FAIL, and the Oracle error printed under it
--               is the evidence for the screenshot. Nothing is committed.
-- Run after   : database/dml/07_load_tables.sql
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR CONTINUE
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER, SYSTIMESTAMP FROM dual;

-- T1 PRIMARY KEY: duplicate outlet code      -> ORA-00001 (PK_OUTLET)
INSERT INTO outlet (outlet_code, outlet_name, city) VALUES ('SHOP001','Duplicate shop','Kigali');

-- T2 FOREIGN KEY: order for an unknown shop   -> ORA-02291 (FK_ORDERS_OUTLET)
INSERT INTO orders (order_no, outlet_code, ordered_at) VALUES ('TEST-FK-01','NOSHOP', SYSTIMESTAMP);

-- T3 NOT NULL: menu item without a name       -> ORA-01400
INSERT INTO menu_item (category_id, item_name, unit_price) VALUES (1, NULL, 10000);

-- T4 UNIQUE: second receipt with same number  -> ORA-00001 (UQ_ORDERS_ORDER_NO)
INSERT INTO orders (order_no, outlet_code, ordered_at)
SELECT order_no, outlet_code, ordered_at FROM orders WHERE ROWNUM = 1;

-- T5 UNIQUE function-based index: same product, empty variant twice
--                                            -> ORA-00001 (UQ_MENU_ITEM_ITEM_VARIANT)
INSERT INTO menu_item (category_id, item_name, variant, unit_price)
SELECT category_id, item_name, variant, unit_price FROM menu_item WHERE variant IS NULL AND ROWNUM = 1;

-- T6 CHECK: negative price                    -> ORA-02290 (CK_MENU_ITEM_UNIT_PRICE)
UPDATE menu_item SET unit_price = -5 WHERE ROWNUM = 1;

-- T7 CHECK: status outside the closed list    -> ORA-02290 (CK_ORDERS_STATUS)
UPDATE orders SET status = 'LOST' WHERE ROWNUM = 1;

-- T8 CHECK: net + tax must equal total        -> ORA-02290 (CK_ORDERS_AMOUNTS)
UPDATE orders SET total_amount = total_amount + 1000 WHERE total_amount > 0 AND ROWNUM = 1;

-- T9 CHECK: line_total = quantity x price      -> ORA-02290 (CK_ORDER_LINE_TOTAL)
UPDATE order_line SET line_total = line_total + 1 WHERE ROWNUM = 1;

-- T10 CHECK: promotion ends before it starts  -> ORA-02290 (CK_PROMOTION_VALID_DATES)
INSERT INTO promotion (promo_name, discount_pct, valid_from, valid_to)
VALUES ('Bad dates', 10, DATE '2025-02-01', DATE '2025-01-01');

-- T11 CHECK via view: WITH CHECK OPTION        -> ORA-01402
UPDATE vw_active_menu SET is_active = 'N' WHERE ROWNUM = 1;

-- T12 READ ONLY view                           -> ORA-42399
UPDATE vw_staff_directory SET full_name = 'X' WHERE ROWNUM = 1;

-- T13 DEFAULT works (this one SUCCEEDS): status, amounts, loyalty filled in
INSERT INTO orders (order_no, outlet_code, ordered_at) VALUES ('TEST-DEFAULT-01','SHOP001', SYSTIMESTAMP);
SELECT order_no, status, net_amount, total_amount, amount_paid, loyalty_used
  FROM orders WHERE order_no = 'TEST-DEFAULT-01';

ROLLBACK;

-- Constraint status from the data dictionary
COLUMN constraint_name FORMAT A36
COLUMN table_name      FORMAT A22
SELECT table_name, constraint_name, constraint_type, status, validated
  FROM user_constraints
 WHERE table_name NOT LIKE 'STG%' AND constraint_type IN ('P','R','U','C')
 ORDER BY table_name, constraint_type;

SELECT status, validated, COUNT(*) AS constraints
  FROM user_constraints
 WHERE table_name NOT LIKE 'STG%'
 GROUP BY status, validated;
