-- =====================================================================
-- File        : database/ddl/02_constraints.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Adds the 15 foreign keys with the delete rule chosen in
--               docs/design/data_dictionary.md section 8.1
--               (CASCADE x4, SET NULL x2, NO ACTION x9), then lists every
--               constraint with its status and validation.
-- Run after   : 01_create_table.sql
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

-- NO ACTION (Oracle default: no clause) -------------------------------
ALTER TABLE staff          ADD CONSTRAINT fk_staff_outlet
  FOREIGN KEY (outlet_code)   REFERENCES outlet (outlet_code);
ALTER TABLE orders         ADD CONSTRAINT fk_orders_outlet
  FOREIGN KEY (outlet_code)   REFERENCES outlet (outlet_code);
ALTER TABLE menu_item      ADD CONSTRAINT fk_menu_item_category
  FOREIGN KEY (category_id)   REFERENCES menu_category (category_id);
ALTER TABLE order_line     ADD CONSTRAINT fk_order_line_menu_item
  FOREIGN KEY (menu_item_id)  REFERENCES menu_item (menu_item_id);
ALTER TABLE menu_item_ingredient ADD CONSTRAINT fk_menu_item_ingredient_ingredient
  FOREIGN KEY (ingredient_id) REFERENCES ingredient (ingredient_id);
ALTER TABLE stock_movement ADD CONSTRAINT fk_stock_movement_ingredient
  FOREIGN KEY (ingredient_id) REFERENCES ingredient (ingredient_id);
ALTER TABLE payment        ADD CONSTRAINT fk_payment_order
  FOREIGN KEY (order_id)      REFERENCES orders (order_id);
ALTER TABLE payment        ADD CONSTRAINT fk_payment_method
  FOREIGN KEY (method_code)   REFERENCES payment_method (method_code);
ALTER TABLE order_promotion ADD CONSTRAINT fk_order_promotion_promotion
  FOREIGN KEY (promotion_id)  REFERENCES promotion (promotion_id);

-- ON DELETE CASCADE ---------------------------------------------------
ALTER TABLE menu_item_ingredient ADD CONSTRAINT fk_menu_item_ingredient_item
  FOREIGN KEY (menu_item_id) REFERENCES menu_item (menu_item_id) ON DELETE CASCADE;
ALTER TABLE order_line     ADD CONSTRAINT fk_order_line_order
  FOREIGN KEY (order_id)     REFERENCES orders (order_id)       ON DELETE CASCADE;
ALTER TABLE order_promotion ADD CONSTRAINT fk_order_promotion_order
  FOREIGN KEY (order_id)     REFERENCES orders (order_id)       ON DELETE CASCADE;
ALTER TABLE price_history  ADD CONSTRAINT fk_price_history_item
  FOREIGN KEY (menu_item_id) REFERENCES menu_item (menu_item_id) ON DELETE CASCADE;

-- ON DELETE SET NULL (child FK column is nullable) ---------------------
ALTER TABLE orders         ADD CONSTRAINT fk_orders_staff
  FOREIGN KEY (staff_id)     REFERENCES staff (staff_id)        ON DELETE SET NULL;
ALTER TABLE stock_movement ADD CONSTRAINT fk_stock_movement_order
  FOREIGN KEY (order_id)     REFERENCES orders (order_id)       ON DELETE SET NULL;

-- Constraint names follow data_dictionary.md 8.1 exactly.

-- Identity columns get an automatic NOT NULL constraint with a SYS_C name.
-- The brief forbids system names, so rename each to nn_<table>_<column>.
BEGIN
  FOR c IN (SELECT uc.constraint_name, uc.table_name, ucc.column_name
              FROM user_constraints uc
              JOIN user_cons_columns ucc ON ucc.constraint_name = uc.constraint_name
             WHERE uc.constraint_name LIKE 'SYS\_C%' ESCAPE '\'
               AND uc.constraint_type = 'C'
               AND uc.table_name NOT LIKE 'STG%')
  LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(c.table_name)
      || ' RENAME CONSTRAINT ' || DBMS_ASSERT.SIMPLE_SQL_NAME(c.constraint_name)
      || ' TO ' || DBMS_ASSERT.SIMPLE_SQL_NAME(
                     SUBSTR('NN_' || c.table_name || '_' || c.column_name, 1, 128));
  END LOOP;
END;
/

-- Evidence: every constraint, enabled and validated, none named SYS_C%
COLUMN constraint_name FORMAT A36
COLUMN table_name      FORMAT A22
COLUMN type            FORMAT A11
COLUMN delete_rule     FORMAT A10
SELECT c.table_name,
       c.constraint_name,
       DECODE(c.constraint_type,'P','PRIMARY','R','FOREIGN','U','UNIQUE',
              'C', CASE WHEN c.search_condition_vc LIKE '%IS NOT NULL'
                        THEN 'NOT NULL' ELSE 'CHECK' END) AS type,
       c.status, c.validated, c.delete_rule
  FROM user_constraints c
 WHERE c.table_name IN (SELECT table_name FROM user_tables WHERE table_name NOT LIKE 'STG%')
 ORDER BY c.table_name, c.constraint_type, c.constraint_name;

SELECT COUNT(*) AS system_named_constraints
  FROM user_constraints
 WHERE constraint_name LIKE 'SYS\_C%' ESCAPE '\'
   AND table_name NOT LIKE 'STG%';
