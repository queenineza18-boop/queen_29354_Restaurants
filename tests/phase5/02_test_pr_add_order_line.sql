-- =====================================================
-- File: 02_test_pr_add_order_line.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development - tests
-- Description: Normal, edge and invalid tests for PR_ADD_ORDER_LINE.
--              Every block ends in ROLLBACK: real data is not changed.
--              Test IDs use the 9900001+ range (real IDs start at 100000).
-- =====================================================

SET SERVEROUTPUT ON;

DECLARE
    v_result   VARCHAR2(300);
    v_outlet   OUTLET.OUTLET_CODE%TYPE;
    v_item     MENU_ITEM.MENU_ITEM_ID%TYPE;
    v_price    MENU_ITEM.UNIT_PRICE%TYPE;
    v_paid_id  ORDERS.ORDER_ID%TYPE;
    v_total    ORDER_LINE.LINE_TOTAL%TYPE;
BEGIN
    SELECT MIN(OUTLET_CODE) INTO v_outlet FROM OUTLET;
    SELECT MIN(MENU_ITEM_ID) INTO v_item
      FROM MENU_ITEM WHERE IS_ACTIVE = 'Y' AND UNIT_PRICE > 0;
    SELECT UNIT_PRICE INTO v_price FROM MENU_ITEM WHERE MENU_ITEM_ID = v_item;

    PR_CREATE_ORDER(9900001, 'T5-9900001', v_outlet, NULL, 'OPEN', 'N', v_result);

    -- T2.1 NORMAL: 2 x an active item, price copied from MENU_ITEM
    PR_ADD_ORDER_LINE(9900001, 9900001, v_item, 1, 2, v_result);
    SELECT LINE_TOTAL INTO v_total FROM ORDER_LINE WHERE ORDER_LINE_ID = 9900001;
    DBMS_OUTPUT.PUT_LINE('T2.1 ' || v_result || ' | expected ' || (2 * v_price)
        || ' got ' || v_total);

    -- T2.2 EDGE: fractional quantity 0.5 (NUMBER(6,3) allows it)
    PR_ADD_ORDER_LINE(9900002, 9900001, v_item, 2, 0.5, v_result);
    DBMS_OUTPUT.PUT_LINE('T2.2 ' || v_result);

    -- T2.3 INVALID: quantity 0
    BEGIN
        PR_ADD_ORDER_LINE(9900003, 9900001, v_item, 3, 0, v_result);
        DBMS_OUTPUT.PUT_LINE('T2.3 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T2.3 ' || SQLERRM);
    END;

    -- T2.4 INVALID: menu item that does not exist
    BEGIN
        PR_ADD_ORDER_LINE(9900004, 9900001, -1, 4, 1, v_result);
        DBMS_OUTPUT.PUT_LINE('T2.4 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T2.4 ' || SQLERRM);
    END;

    -- T2.5 INVALID: duplicate line number on the same order
    BEGIN
        PR_ADD_ORDER_LINE(9900005, 9900001, v_item, 1, 1, v_result);
        DBMS_OUTPUT.PUT_LINE('T2.5 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T2.5 ' || SQLERRM);
    END;

    -- T2.6 INVALID: order that is already PAID (a real receipt)
    BEGIN
        SELECT MIN(ORDER_ID) INTO v_paid_id FROM ORDERS WHERE STATUS IN ('PAID','CLOSED') AND TOTAL_AMOUNT > 0;
        PR_ADD_ORDER_LINE(9900006, v_paid_id, v_item, 99, 1, v_result);
        DBMS_OUTPUT.PUT_LINE('T2.6 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T2.6 ' || SQLERRM);
    END;

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('TEST SCRIPT FAILED: ' || SQLERRM);
        RAISE;
END;
/
