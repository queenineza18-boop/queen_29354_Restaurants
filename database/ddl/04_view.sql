-- =====================================================================
-- File        : database/ddl/04_view.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : The six views of docs/design/data_dictionary.md section 10.
-- Run after   : 03_index.sql
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

-- One row per receipt line with names instead of keys
CREATE OR REPLACE VIEW vw_order_detail AS
SELECT o.order_id, o.order_no, o.ordered_at, o.status,
       ou.outlet_name, s.full_name AS staff_name,
       ol.line_no, mc.category_name, mi.item_name, mi.variant,
       ol.quantity, ol.unit_price, ol.line_total, o.loyalty_used
  FROM orders o
  JOIN outlet        ou ON ou.outlet_code = o.outlet_code
  LEFT JOIN staff    s  ON s.staff_id     = o.staff_id
  JOIN order_line    ol ON ol.order_id    = o.order_id
  JOIN menu_item     mi ON mi.menu_item_id = ol.menu_item_id
  JOIN menu_category mc ON mc.category_id = mi.category_id;

-- Receipts, items and money per trading day
CREATE OR REPLACE VIEW vw_daily_sales AS
SELECT o.outlet_code,
       TRUNC(o.ordered_at)              AS sale_day,
       COUNT(*)                         AS receipts,
       SUM(l.items)                     AS items_sold,
       SUM(o.net_amount)                AS net_amount,
       SUM(o.tax_amount)                AS tax_amount,
       SUM(o.total_amount)              AS total_amount
  FROM orders o
  JOIN (SELECT order_id, SUM(quantity) AS items FROM order_line GROUP BY order_id) l
    ON l.order_id = o.order_id
 WHERE o.status <> 'CANCELLED'
 GROUP BY o.outlet_code, TRUNC(o.ordered_at);

-- Units and revenue per product, including products that never sold
CREATE OR REPLACE VIEW vw_menu_sales AS
SELECT mi.menu_item_id, mi.item_name, mi.variant, mc.category_name,
       NVL(SUM(ol.quantity),0)   AS units_sold,
       NVL(SUM(ol.line_total),0) AS revenue
  FROM menu_item mi
  JOIN menu_category mc ON mc.category_id = mi.category_id
  LEFT JOIN order_line ol ON ol.menu_item_id = mi.menu_item_id
 GROUP BY mi.menu_item_id, mi.item_name, mi.variant, mc.category_name;

-- Ingredients at or below their reorder level
CREATE OR REPLACE VIEW vw_low_stock AS
SELECT ingredient_id, ingredient_name, unit, qty_on_hand, reorder_level,
       reorder_level - qty_on_hand AS shortfall
  FROM ingredient
 WHERE qty_on_hand <= reorder_level;

-- The menu the price clerk may edit: an update that would hide the row
-- (is_active = 'N') is refused by the check option.
CREATE OR REPLACE VIEW vw_active_menu AS
SELECT menu_item_id, category_id, item_name, variant, unit_price, is_active
  FROM menu_item
 WHERE is_active = 'Y'
  WITH CHECK OPTION CONSTRAINT ck_vw_active_menu;

-- What the order screen may read about staff; nothing may be written
CREATE OR REPLACE VIEW vw_staff_directory AS
SELECT staff_id, outlet_code, full_name, role
  FROM staff
 WHERE is_active = 'Y'
  WITH READ ONLY CONSTRAINT ro_vw_staff_directory;

-- Evidence
SELECT view_name FROM user_views ORDER BY view_name;
