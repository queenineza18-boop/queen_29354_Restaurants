-- =====================================================================
-- File        : plsql/triggers/05_trg_simple_protected_tables.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Simple BEFORE statement-level triggers on ORDERS, PAYMENT and
--               MENU_ITEM. Statement level = one check and one log row per
--               DML statement, whatever the number of rows.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

CREATE OR REPLACE TRIGGER trg_orders_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON orders
BEGIN
    pkg_dml_guard.check_dml('ORDERS',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
SHOW ERRORS TRIGGER trg_orders_dml_guard

CREATE OR REPLACE TRIGGER trg_payment_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON payment
BEGIN
    pkg_dml_guard.check_dml('PAYMENT',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
SHOW ERRORS TRIGGER trg_payment_dml_guard

CREATE OR REPLACE TRIGGER trg_menu_item_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON menu_item
BEGIN
    pkg_dml_guard.check_dml('MENU_ITEM',
        CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END;
/
SHOW ERRORS TRIGGER trg_menu_item_dml_guard

SELECT trigger_name, table_name, trigger_type, triggering_event, status
  FROM user_triggers WHERE trigger_name LIKE 'TRG\_%DML\_GUARD' ESCAPE '\'
 ORDER BY table_name;
