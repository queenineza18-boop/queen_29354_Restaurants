-- =====================================================================
-- File        : tests/phase6/05_test_sql_injection.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : SQL injection: the attack string returns every menu item
--               through the UNSAFE function and 0 rows through the SAFE
--               one; an injected column name is rejected by DBMS_ASSERT.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

DECLARE
    c_attack CONSTANT VARCHAR2(100) := 'x'' OR ''1''=''1';    -- x' OR '1'='1
    v_total  NUMBER;
    v_unsafe NUMBER;
    v_safe   NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total FROM menu_item;
    v_unsafe := fn_find_menu_item_unsafe(c_attack);
    v_safe   := fn_find_menu_item_safe(c_attack);
    DBMS_OUTPUT.PUT_LINE('Input: ' || c_attack || ' | table rows: ' || v_total);
    DBMS_OUTPUT.PUT_LINE('UNSAFE returned ' || v_unsafe
        || CASE WHEN v_unsafe = v_total THEN '  (injection WORKED - vulnerable)' END);
    DBMS_OUTPUT.PUT_LINE(CASE WHEN v_safe = 0 THEN 'PASS' ELSE 'FAIL' END
        || ' SAFE returned ' || v_safe || ' (input treated as plain text)');

    BEGIN
        v_safe := fn_find_menu_item_safe('Latte', 'item_name = item_name OR 1');
        DBMS_OUTPUT.PUT_LINE('FAIL injected column name accepted');
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(CASE WHEN SQLCODE = -44003 THEN 'PASS ' ELSE 'FAIL ' END
                             || 'injected column rejected: ' || SQLERRM);
    END;
END;
/
