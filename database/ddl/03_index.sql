-- =====================================================================
-- File        : database/ddl/03_index.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Indexes from docs/design/data_dictionary.md section 9:
--               one per foreign key, two composite, one function-based,
--               and the unique function-based index that enforces one
--               row per (item_name, variant) when variant is NULL.
--               All indexes go to the index tablespace from Phase III.
-- Run after   : 02_constraints.sql
-- Requires    : tablespace QUEEN_RESTAURANT_IDX (database/setup/03_tablespaces.sql)
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

-- Foreign-key indexes (Oracle does not create these automatically)
CREATE INDEX idx_staff_outlet_code           ON staff (outlet_code)                    TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_orders_outlet_code          ON orders (outlet_code)                   TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_orders_staff_id             ON orders (staff_id)                      TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_menu_item_category_id       ON menu_item (category_id)                TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_order_line_menu_item_id     ON order_line (menu_item_id)              TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_menu_item_ingredient_ingredient_id ON menu_item_ingredient (ingredient_id)   TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_stock_movement_ingredient_id ON stock_movement (ingredient_id)        TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_stock_movement_order_id     ON stock_movement (order_id)              TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_payment_order_id            ON payment (order_id)                     TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_payment_method_code         ON payment (method_code)                  TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_order_promotion_promotion_id ON order_promotion (promotion_id)        TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_price_history_menu_item_id  ON price_history (menu_item_id)           TABLESPACE queen_restaurant_idx;
-- ORDER_LINE.order_id and ORDER_PROMOTION.order_id are already the leading
-- column of a unique constraint index, so they are not indexed twice.

-- Composite indexes for the daily report and the cash-up
CREATE INDEX idx_orders_outlet_ordered_at    ON orders (outlet_code, ordered_at)       TABLESPACE queen_restaurant_idx;
CREATE INDEX idx_payment_method_paid_at      ON payment (method_code, paid_at)         TABLESPACE queen_restaurant_idx;

-- Function-based index for the monthly report
CREATE INDEX idx_orders_month ON orders (TO_CHAR(ordered_at,'YYYY-MM'))                TABLESPACE queen_restaurant_idx;

-- Unique function-based index: UNIQUE(item_name, variant) cannot stop two
-- rows with variant NULL, so the rule is enforced on NVL(variant,'-').
CREATE UNIQUE INDEX uq_menu_item_item_variant
  ON menu_item (item_name, NVL(variant,'-'))                                          TABLESPACE queen_restaurant_idx;

-- Evidence
COLUMN index_name FORMAT A34
COLUMN table_name FORMAT A22
COLUMN tablespace_name FORMAT A22
SELECT index_name, table_name, index_type, uniqueness, tablespace_name, status
  FROM user_indexes
 WHERE table_name NOT LIKE 'STG%'
 ORDER BY table_name, index_name;
