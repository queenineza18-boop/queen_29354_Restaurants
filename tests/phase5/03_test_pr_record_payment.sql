-- =====================================================
-- File: 03_test_pr_record_payment.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development - tests
-- Description: Normal, edge and invalid tests for PR_RECORD_PAYMENT.
--              Every block ends in ROLLBACK: real data is not changed.
--              Test IDs use the 9900001+ range (real IDs start at 100000).
-- =====================================================

SET SERVEROUTPUT ON;

DECLARE
    v_result VARCHAR2(300);
    v_outlet OUTLET.OUTLET_CODE%TYPE;
    v_item   MENU_ITEM.MENU_ITEM_ID%TYPE;
    v_total  ORDERS.TOTAL_AMOUNT%TYPE;
    v_row    ORDERS%ROWTYPE;
BEGIN
    SELECT MIN(OUTLET_CODE) INTO v_outlet FROM OUTLET;
    SELECT MIN(MENU_ITEM_ID) INTO v_item
      FROM MENU_ITEM WHERE IS_ACTIVE = 'Y' AND UNIT_PRICE > 0;
    PR_CREATE_ORDER(9900001, 'T5-9900001', v_outlet, NULL, 'OPEN', 'N', v_result);
    PR_ADD_ORDER_LINE(9900001, 9900001, v_item, 1, 2, v_result);
    v_total := 0;
    PR_RECALCULATE_ORDER_TOTALS(9900001, PKG_RESTAURANT_ORDERS.gc_tax_rate, v_total);
    DBMS_OUTPUT.PUT_LINE('Setup: order total = ' || v_total);

    -- T3.1 NORMAL: pay half by CASH, order stays OPEN
    PR_RECORD_PAYMENT(9900001, 9900001, 'CASH', TRUNC(v_total / 2), 'SETTLED', v_result);
    SELECT * INTO v_row FROM ORDERS WHERE ORDER_ID = 9900001;
    DBMS_OUTPUT.PUT_LINE('T3.1 ' || v_result || ' | status=' || v_row.STATUS);

    -- T3.2 EDGE: pay exactly the remaining balance -> order becomes PAID
    PR_RECORD_PAYMENT(9900002, 9900001, 'bca', v_total - TRUNC(v_total / 2), 'SETTLED', v_result);
    SELECT * INTO v_row FROM ORDERS WHERE ORDER_ID = 9900001;
    DBMS_OUTPUT.PUT_LINE('T3.2 ' || v_result || ' | status=' || v_row.STATUS
        || ' balance=' || FN_GET_ORDER_BALANCE(9900001));

    -- T3.3 EDGE: a VOID payment is stored but does not change amount_paid
    PR_RECORD_PAYMENT(9900003, 9900001, 'CASH', 1000, 'VOID', v_result);
    DBMS_OUTPUT.PUT_LINE('T3.3 ' || v_result);

    -- T3.4 INVALID: overpayment (order already fully paid)
    BEGIN
        PR_RECORD_PAYMENT(9900004, 9900001, 'CASH', 1000, 'SETTLED', v_result);
        DBMS_OUTPUT.PUT_LINE('T3.4 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T3.4 ' || SQLERRM);
    END;

    -- T3.5 INVALID: unknown payment method
    BEGIN
        PR_RECORD_PAYMENT(9900005, 9900001, 'BITCOIN', 1000, 'SETTLED', v_result);
        DBMS_OUTPUT.PUT_LINE('T3.5 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T3.5 ' || SQLERRM);
    END;

    -- T3.6 INVALID: negative amount
    BEGIN
        PR_RECORD_PAYMENT(9900006, 9900001, 'CASH', -5, 'SETTLED', v_result);
        DBMS_OUTPUT.PUT_LINE('T3.6 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T3.6 ' || SQLERRM);
    END;

    -- T3.7 INVALID: order that does not exist
    BEGIN
        PR_RECORD_PAYMENT(9900007, -1, 'CASH', 1000, 'SETTLED', v_result);
        DBMS_OUTPUT.PUT_LINE('T3.7 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T3.7 ' || SQLERRM);
    END;

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('TEST SCRIPT FAILED: ' || SQLERRM);
        RAISE;
END;
/
