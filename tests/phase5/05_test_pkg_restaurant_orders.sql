-- =====================================================
-- File: 05_test_pkg_restaurant_orders.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development - tests
-- Description: Tests for PKG_RESTAURANT_ORDERS (public API; private helpers are not callable).
--              Every block ends in ROLLBACK: real data is not changed.
--              Test IDs use the 9900001+ range (real IDs start at 100000).
-- =====================================================

SET SERVEROUTPUT ON;

DECLARE
    v_result VARCHAR2(300);
    v_outlet OUTLET.OUTLET_CODE%TYPE;
    v_item   MENU_ITEM.MENU_ITEM_ID%TYPE;
    v_total  ORDERS.TOTAL_AMOUNT%TYPE;
    v_audit  PLS_INTEGER;
BEGIN
    SELECT MIN(OUTLET_CODE) INTO v_outlet FROM OUTLET;
    SELECT MIN(MENU_ITEM_ID) INTO v_item
      FROM MENU_ITEM WHERE IS_ACTIVE = 'Y' AND UNIT_PRICE > 0;
    PR_CREATE_ORDER(9900001, 'T5-9900001', v_outlet, NULL, 'OPEN', 'N', v_result);

    -- T5.1 NORMAL: ADD_ORDER_ITEM also updates the header total
    PKG_RESTAURANT_ORDERS.ADD_ORDER_ITEM(9900001, 9900001, v_item, 1, 3, v_result);
    DBMS_OUTPUT.PUT_LINE('T5.1 ' || v_result);

    -- T5.2 NORMAL: GET_ORDER_BALANCE equals the total before payment
    v_total := PKG_RESTAURANT_ORDERS.GET_ORDER_BALANCE(9900001);
    DBMS_OUTPUT.PUT_LINE('T5.2 balance=' || v_total);

    -- T5.3 EDGE: RECORD_PAYMENT for the full balance -> PAID, audit row written
    PKG_RESTAURANT_ORDERS.RECORD_PAYMENT(9900001, 9900001, 'GOFOOD', v_total, v_result);
    SELECT COUNT(*) INTO v_audit FROM AUDIT_LOG
     WHERE TABLE_NAME = 'PAYMENT' AND RECORD_KEY = '9900001';
    DBMS_OUTPUT.PUT_LINE('T5.3 ' || v_result || ' | fully_paid='
        || PKG_RESTAURANT_ORDERS.IS_FULLY_PAID(9900001) || ' audit_rows=' || v_audit);

    -- T5.4 INVALID: adding an item to the now-PAID order
    BEGIN
        PKG_RESTAURANT_ORDERS.ADD_ORDER_ITEM(9900002, 9900001, v_item, 2, 1, v_result);
        DBMS_OUTPUT.PUT_LINE('T5.4 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T5.4 ' || SQLERRM);
    END;

    -- T5.5 constant visible from the spec
    DBMS_OUTPUT.PUT_LINE('T5.5 gc_tax_rate=' || PKG_RESTAURANT_ORDERS.gc_tax_rate);

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('TEST SCRIPT FAILED: ' || SQLERRM);
        RAISE;
END;
/

-- T5.6 PRIVATE subprogram: this must FAIL to compile with
-- PLS-00302: component 'LOCK_OPEN_ORDER' must be declared
DECLARE
    v_row ORDERS%ROWTYPE;
BEGIN
    PKG_RESTAURANT_ORDERS.lock_open_order(9900001, v_row);
END;
/
