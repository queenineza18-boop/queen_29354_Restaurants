-- =====================================================================
-- File        : database/dml/07_load_tables.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Step 3 of 3. Loads the 15 tables, parents before children,
--               from the cleaned staging tables (REAL rows) and from
--               clearly labelled sample rows where the source has no data
--               (DERIVED: staff, ingredients, recipes, promotion).
--               All of it is one transaction: if any insert fails,
--               everything is rolled back and nothing is half-loaded.
-- Run after   : 06_clean.sql (with zero unmatched items)
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT ROLLBACK
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

-- Empty the tables (children first) so the script can be re-run
DELETE FROM audit_log;
DELETE FROM order_promotion;
DELETE FROM stock_movement;
DELETE FROM payment;
DELETE FROM order_line;
DELETE FROM orders;
DELETE FROM promotion;
DELETE FROM payment_method;
DELETE FROM menu_item_ingredient;
DELETE FROM ingredient;
DELETE FROM price_history;
DELETE FROM menu_item;
DELETE FROM menu_category;
DELETE FROM staff;
DELETE FROM outlet;

-- OUTLET: real code, supplied description -----------------------------
INSERT INTO outlet (outlet_code, outlet_name, city, opening_date, is_active)
SELECT DISTINCT outlet_code, 'Outlet ' || outlet_code, 'Jakarta', NULL, 'Y'
  FROM stg_receipt_clean;

-- STAFF: DERIVED sample people (the receipts name nobody) ---------------
INSERT INTO staff (staff_id, outlet_code, full_name, role, hire_date) VALUES (1,'SHOP001','Sample Manager A','MANAGER',DATE '2023-03-01');
INSERT INTO staff (staff_id, outlet_code, full_name, role, hire_date) VALUES (2,'SHOP001','Sample Cashier B','CASHIER',DATE '2023-06-15');
INSERT INTO staff (staff_id, outlet_code, full_name, role, hire_date) VALUES (3,'SHOP001','Sample Cashier C','CASHIER',DATE '2024-01-10');
INSERT INTO staff (staff_id, outlet_code, full_name, role, hire_date) VALUES (4,'SHOP001','Sample Barista D','BARISTA',DATE '2023-09-01');
INSERT INTO staff (staff_id, outlet_code, full_name, role, hire_date) VALUES (5,'SHOP001','Sample Barista E','BARISTA',DATE '2024-05-20');

-- MENU_CATEGORY: distinct sections of the catalogue (REAL) --------------
INSERT INTO menu_category (category_id, category_name)
SELECT ROW_NUMBER() OVER (ORDER BY category_name), category_name
  FROM (SELECT DISTINCT category_name FROM stg_product_clean);

-- MENU_ITEM: the 96 catalogue products, ProductId kept as key (REAL) ----
INSERT INTO menu_item (menu_item_id, category_id, item_name, variant, unit_price, description, is_active)
SELECT p.product_id, c.category_id, p.item_name, p.variant, p.unit_price, p.description, 'Y'
  FROM stg_product_clean p
  JOIN menu_category c ON c.category_name = p.category_name;

-- PRICE_HISTORY: one seed row per product (old_price NULL) --------------
INSERT INTO price_history (menu_item_id, old_price, new_price, changed_by, changed_at)
SELECT menu_item_id, NULL, unit_price, USER, TIMESTAMP '2025-01-01 00:00:00'
  FROM menu_item;

-- INGREDIENT: DERIVED sample stock --------------------------------------
INSERT INTO ingredient (ingredient_id, ingredient_name, unit, qty_on_hand, reorder_level)
SELECT 1,'Arabica beans','g',20000,3000      FROM dual UNION ALL
SELECT 2,'Houseblend beans','g',20000,3000   FROM dual UNION ALL
SELECT 3,'Whole milk','ml',60000,10000       FROM dual UNION ALL
SELECT 4,'Palm sugar syrup','ml',15000,2000  FROM dual UNION ALL
SELECT 5,'Matcha powder','g',3000,500        FROM dual UNION ALL
SELECT 6,'Tea leaves','g',4000,600           FROM dual UNION ALL
SELECT 7,'Chocolate powder','g',4000,600     FROM dual UNION ALL
SELECT 8,'Ice cubes','g',100000,15000        FROM dual UNION ALL
SELECT 9,'Cup','pc',3000,400                 FROM dual UNION ALL
SELECT 10,'Lid','pc',3000,400                FROM dual UNION ALL
SELECT 11,'Wheat flour','g',15000,2000       FROM dual UNION ALL
SELECT 12,'Fruit','pc',800,120               FROM dual;

-- MENU_ITEM_INGREDIENT: DERIVED recipes, one rule per category ----------
-- Coffee/Menu Gedhe: beans, milk, syrup, ice, cup, lid; Tea: tea, milk,
-- syrup, ice, cup, lid; Snacks: flour, syrup, fruit, cup;
-- Other: chocolate, matcha, milk, syrup, ice, cup, lid; Add on: syrup.
INSERT INTO menu_item_ingredient (menu_item_id, ingredient_id, qty_per_unit)
SELECT mi.menu_item_id, r.ingredient_id,
       r.qty * CASE WHEN mc.category_name = 'Menu Gedhe' THEN 2 ELSE 1 END
  FROM menu_item mi
  JOIN menu_category mc ON mc.category_id = mi.category_id
  JOIN (SELECT 'COFFEE' grp, 1 ingredient_id, 18 qty FROM dual UNION ALL
        SELECT 'COFFEE', 3, 150 FROM dual UNION ALL SELECT 'COFFEE', 4, 20 FROM dual UNION ALL
        SELECT 'COFFEE', 8, 120 FROM dual UNION ALL SELECT 'COFFEE', 9, 1 FROM dual UNION ALL
        SELECT 'COFFEE',10, 1 FROM dual UNION ALL
        SELECT 'TEA', 6, 5 FROM dual UNION ALL SELECT 'TEA', 3, 100 FROM dual UNION ALL
        SELECT 'TEA', 4, 20 FROM dual UNION ALL SELECT 'TEA', 8, 120 FROM dual UNION ALL
        SELECT 'TEA', 9, 1 FROM dual UNION ALL SELECT 'TEA',10, 1 FROM dual UNION ALL
        SELECT 'SNACK',11, 80 FROM dual UNION ALL SELECT 'SNACK', 4, 15 FROM dual UNION ALL
        SELECT 'SNACK',12, 1 FROM dual UNION ALL SELECT 'SNACK', 9, 1 FROM dual UNION ALL
        SELECT 'OTHER', 7, 20 FROM dual UNION ALL SELECT 'OTHER', 5, 5 FROM dual UNION ALL
        SELECT 'OTHER', 3, 150 FROM dual UNION ALL SELECT 'OTHER', 4, 20 FROM dual UNION ALL
        SELECT 'OTHER', 8, 120 FROM dual UNION ALL SELECT 'OTHER', 9, 1 FROM dual UNION ALL
        SELECT 'OTHER',10, 1 FROM dual UNION ALL
        SELECT 'ADDON', 4, 10 FROM dual) r
    ON r.grp = CASE mc.category_name
                 WHEN 'Coffee'     THEN 'COFFEE'
                 WHEN 'Menu Gedhe' THEN 'COFFEE'
                 WHEN 'Tea'        THEN 'TEA'
                 WHEN 'Snacks'     THEN 'SNACK'
                 WHEN 'Add on'     THEN 'ADDON'
                 ELSE 'OTHER' END;

-- PAYMENT_METHOD: 2 real codes + GOFOOD from the full source -------------
INSERT INTO payment_method (method_code, method_name, is_cash) VALUES ('BCA','BCA bank transfer / card','N');
INSERT INTO payment_method (method_code, method_name, is_cash) VALUES ('CASH','Cash','Y');
INSERT INTO payment_method (method_code, method_name, is_cash) VALUES ('GOFOOD','GoFood delivery','N');

-- ORDERS: one per receipt (REAL), historical receipts name no staff ------
INSERT INTO orders (order_id, order_no, outlet_code, staff_id, ordered_at, status,
                    net_amount, tax_amount, total_amount, amount_paid, loyalty_used)
SELECT ROW_NUMBER() OVER (ORDER BY order_no), order_no, outlet_code, NULL, ordered_at, 'CLOSED',
       net_amount, tax_amount, total_amount, total_amount, loyalty_used
  FROM stg_receipt_clean;

-- ORDER_LINE: the split Items cell, priced from the catalogue (REAL) -----
INSERT INTO order_line (order_id, menu_item_id, line_no, quantity, unit_price, line_total)
SELECT o.order_id, l.menu_item_id, l.line_no, 1, mi.unit_price, mi.unit_price
  FROM stg_line l
  JOIN orders    o  ON o.order_no      = l.order_no
  JOIN menu_item mi ON mi.menu_item_id = l.menu_item_id;

-- PAYMENT: one per receipt, same minute as the sale (REAL) ----------------
INSERT INTO payment (order_id, method_code, paid_at, amount, status)
SELECT o.order_id, r.method_code, r.ordered_at, r.total_amount, 'SETTLED'
  FROM stg_receipt_clean r
  JOIN orders o ON o.order_no = r.order_no;

-- PROMOTION + ORDER_PROMOTION: the loyalty redemption decided in Phase II
INSERT INTO promotion (promotion_id, promo_name, discount_pct, valid_from, valid_to)
VALUES (1, 'Loyalty redemption', 100, DATE '2025-01-01', DATE '2025-12-31');

INSERT INTO order_promotion (order_id, promotion_id, discount_pct, discount_amount)
SELECT o.order_id, 1, 100,
       (SELECT SUM(ol.line_total) FROM order_line ol WHERE ol.order_id = o.order_id)
  FROM orders o
 WHERE o.total_amount = 0 AND o.loyalty_used = 'Y';

COMMIT;

-- Evidence: row count per table (compare with data dictionary section 11)
SELECT 'OUTLET' t, COUNT(*) n FROM outlet UNION ALL
SELECT 'STAFF', COUNT(*) FROM staff UNION ALL
SELECT 'MENU_CATEGORY', COUNT(*) FROM menu_category UNION ALL
SELECT 'MENU_ITEM', COUNT(*) FROM menu_item UNION ALL
SELECT 'PRICE_HISTORY', COUNT(*) FROM price_history UNION ALL
SELECT 'INGREDIENT', COUNT(*) FROM ingredient UNION ALL
SELECT 'MENU_ITEM_INGREDIENT', COUNT(*) FROM menu_item_ingredient UNION ALL
SELECT 'PAYMENT_METHOD', COUNT(*) FROM payment_method UNION ALL
SELECT 'ORDERS', COUNT(*) FROM orders UNION ALL
SELECT 'ORDER_LINE', COUNT(*) FROM order_line UNION ALL
SELECT 'PAYMENT', COUNT(*) FROM payment UNION ALL
SELECT 'STOCK_MOVEMENT', COUNT(*) FROM stock_movement UNION ALL
SELECT 'PROMOTION', COUNT(*) FROM promotion UNION ALL
SELECT 'ORDER_PROMOTION', COUNT(*) FROM order_promotion UNION ALL
SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log;
