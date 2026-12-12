-- =====================================================
-- File: 01_test_pr_create_order.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development - tests
-- Description: Normal, edge and invalid tests for PR_CREATE_ORDER.
--              Every block ends in ROLLBACK: real data is not changed.
--              Test IDs use the 9900001+ range (real IDs start at 100000).
-- =====================================================

SET SERVEROUTPUT ON;

DECLARE
    v_result VARCHAR2(300);
    v_outlet OUTLET.OUTLET_CODE%TYPE;
    v_row    ORDERS%ROWTYPE;
BEGIN
    SELECT MIN(OUTLET_CODE) INTO v_outlet FROM OUTLET;

    -- T1.1 NORMAL: create an OPEN order
    PR_CREATE_ORDER(9900001, 'T5-9900001', v_outlet, NULL, 'OPEN', 'N', v_result);
    SELECT * INTO v_row FROM ORDERS WHERE ORDER_ID = 9900001;
    DBMS_OUTPUT.PUT_LINE('T1.1 ' || v_result || ' | status=' || v_row.STATUS
        || ' total=' || v_row.TOTAL_AMOUNT);

    -- T1.2 EDGE: lower-case, padded status and loyalty are normalised
    PR_CREATE_ORDER(9900002, '  T5-9900002 ', v_outlet, NULL, ' open', 'y', v_result);
    SELECT * INTO v_row FROM ORDERS WHERE ORDER_ID = 9900002;
    DBMS_OUTPUT.PUT_LINE('T1.2 order_no=[' || v_row.ORDER_NO || '] status='
        || v_row.STATUS || ' loyalty=' || v_row.LOYALTY_USED);

    -- T1.3 INVALID: loyalty flag X
    BEGIN
        PR_CREATE_ORDER(9900003, 'T5-9900003', v_outlet, NULL, 'OPEN', 'X', v_result);
        DBMS_OUTPUT.PUT_LINE('T1.3 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T1.3 ' || SQLERRM);
    END;

    -- T1.4 INVALID: duplicate order number
    BEGIN
        PR_CREATE_ORDER(9900004, 'T5-9900001', v_outlet, NULL, 'OPEN', 'N', v_result);
        DBMS_OUTPUT.PUT_LINE('T1.4 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T1.4 ' || SQLERRM);
    END;

    -- T1.5 INVALID: missing order number
    BEGIN
        PR_CREATE_ORDER(9900005, NULL, v_outlet, NULL, 'OPEN', 'N', v_result);
        DBMS_OUTPUT.PUT_LINE('T1.5 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T1.5 ' || SQLERRM);
    END;

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('TEST SCRIPT FAILED: ' || SQLERRM);
        RAISE;
END;
/
