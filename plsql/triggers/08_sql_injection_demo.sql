-- =====================================================================
-- File        : plsql/triggers/08_sql_injection_demo.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : SQL injection demonstration on a menu-item lookup:
--                 FN_FIND_MENU_ITEM_UNSAFE - concatenates user input into
--                   dynamic SQL (vulnerable, kept only for the demo).
--                 FN_FIND_MENU_ITEM_SAFE   - bind variable for the value,
--                   whitelist + DBMS_ASSERT.SIMPLE_SQL_NAME for the
--                   column name (identifiers cannot be bound).
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

-- UNSAFE: do not grant this to anyone.
CREATE OR REPLACE FUNCTION fn_find_menu_item_unsafe (p_item_name IN VARCHAR2)
RETURN NUMBER
IS
    v_count NUMBER;
    v_sql   VARCHAR2(1000);
BEGIN
    v_sql := 'SELECT COUNT(*) FROM menu_item WHERE item_name = ''' || p_item_name || '''';
    DBMS_OUTPUT.PUT_LINE('UNSAFE SQL: ' || v_sql);
    EXECUTE IMMEDIATE v_sql INTO v_count;
    RETURN v_count;
END fn_find_menu_item_unsafe;
/
SHOW ERRORS FUNCTION fn_find_menu_item_unsafe

-- SAFE: value is a bind variable; the optional column name is checked
-- against a whitelist and DBMS_ASSERT before it reaches the SQL text.
CREATE OR REPLACE FUNCTION fn_find_menu_item_safe (
    p_value  IN VARCHAR2,
    p_column IN VARCHAR2 DEFAULT 'ITEM_NAME'
) RETURN NUMBER
IS
    v_col   VARCHAR2(128);
    v_count NUMBER;
BEGIN
    v_col := DBMS_ASSERT.SIMPLE_SQL_NAME(p_column);     -- ORA-44003 if not a plain name
    IF UPPER(v_col) NOT IN ('ITEM_NAME','VARIANT') THEN
        RAISE_APPLICATION_ERROR(-20510, 'Column ' || v_col || ' is not searchable.');
    END IF;
    EXECUTE IMMEDIATE
        'SELECT COUNT(*) FROM menu_item WHERE ' || UPPER(v_col) || ' = :v'
        INTO v_count USING p_value;
    RETURN v_count;
END fn_find_menu_item_safe;
/
SHOW ERRORS FUNCTION fn_find_menu_item_safe
