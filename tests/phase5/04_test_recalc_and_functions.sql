-- =====================================================
-- File: 04_test_recalc_and_functions.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development - tests
-- Description: Tests for PR_RECALCULATE_ORDER_TOTALS and the four FN_ functions.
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
    v_real   ORDERS.ORDER_ID%TYPE;
BEGIN
    SELECT MIN(OUTLET_CODE) INTO v_outlet FROM OUTLET;
    SELECT MIN(MENU_ITEM_ID) INTO v_item
      FROM MENU_ITEM WHERE IS_ACTIVE = 'Y' AND UNIT_PRICE > 0;
    PR_CREATE_ORDER(9900001, 'T5-9900001', v_outlet, NULL, 'OPEN', 'N', v_result);
    PR_ADD_ORDER_LINE(9900001, 9900001, v_item, 1, 2, v_result);
    v_total := 0;
    PR_RECALCULATE_ORDER_TOTALS(9900001, PKG_RESTAURANT_ORDERS.gc_tax_rate, v_total);

    -- T4.1 NORMAL: recalculated header, net + tax = total
    SELECT * INTO v_row FROM ORDERS WHERE ORDER_ID = 9900001;
    DBMS_OUTPUT.PUT_LINE('T4.1 total=' || v_row.TOTAL_AMOUNT || ' net=' || v_row.NET_AMOUNT
        || ' tax=' || v_row.TAX_AMOUNT || ' sum_ok='
        || CASE WHEN v_row.NET_AMOUNT + v_row.TAX_AMOUNT = v_row.TOTAL_AMOUNT THEN 'Y' ELSE 'N' END);

    -- T4.2 EDGE: order with no lines -> totals 0
    PR_CREATE_ORDER(9900002, 'T5-9900002', v_outlet, NULL, 'OPEN', 'N', v_result);
    v_total := 999;
    PR_RECALCULATE_ORDER_TOTALS(9900002, PKG_RESTAURANT_ORDERS.gc_tax_rate, v_total);
    DBMS_OUTPUT.PUT_LINE('T4.2 empty order total=' || v_total
        || ' items=' || FN_COUNT_ORDER_ITEMS(9900002));

    -- T4.3 INVALID: tax rate 1.5
    BEGIN
        PR_RECALCULATE_ORDER_TOTALS(9900001, 1.5, v_total);
        DBMS_OUTPUT.PUT_LINE('T4.3 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4.3 ' || SQLERRM);
    END;

    -- T4.4 INVALID: a closed (paid, final) receipt cannot be recalculated
    SELECT MIN(ORDER_ID) INTO v_real FROM ORDERS WHERE STATUS IN ('PAID','CLOSED') AND TOTAL_AMOUNT > 0;
    BEGIN
        PR_RECALCULATE_ORDER_TOTALS(v_real, PKG_RESTAURANT_ORDERS.gc_tax_rate, v_total);
        DBMS_OUTPUT.PUT_LINE('T4.4 FAIL: no error');
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4.4 ' || SQLERRM);
    END;

    -- T4.5 FN_CALCULATE_ORDER_TAX normal / edge / invalid
    DBMS_OUTPUT.PUT_LINE('T4.5a ' || FN_CALCULATE_ORDER_TAX(20720.721, 0.11));
    DBMS_OUTPUT.PUT_LINE('T4.5b ' || FN_CALCULATE_ORDER_TAX(0, 0.11));
    BEGIN
        DBMS_OUTPUT.PUT_LINE('T4.5c FAIL ' || FN_CALCULATE_ORDER_TAX(-1, 0.11));
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4.5c ' || SQLERRM);
    END;

    -- T4.6 FN_GET_ORDER_BALANCE normal (real paid receipt) / invalid
    DBMS_OUTPUT.PUT_LINE('T4.6a ' || FN_GET_ORDER_BALANCE(v_real));
    DBMS_OUTPUT.PUT_LINE('T4.6b ' || FN_GET_ORDER_BALANCE(9900001));
    BEGIN
        DBMS_OUTPUT.PUT_LINE('T4.6c FAIL ' || FN_GET_ORDER_BALANCE(-1));
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4.6c ' || SQLERRM);
    END;

    -- T4.7 FN_COUNT_ORDER_ITEMS normal / invalid
    DBMS_OUTPUT.PUT_LINE('T4.7a ' || FN_COUNT_ORDER_ITEMS(9900001));
    BEGIN
        DBMS_OUTPUT.PUT_LINE('T4.7b FAIL ' || FN_COUNT_ORDER_ITEMS(NULL));
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4.7b ' || SQLERRM);
    END;

    -- T4.8 FN_IS_ORDER_FULLY_PAID normal / edge / invalid
    DBMS_OUTPUT.PUT_LINE('T4.8a ' || FN_IS_ORDER_FULLY_PAID(v_real));
    DBMS_OUTPUT.PUT_LINE('T4.8b ' || FN_IS_ORDER_FULLY_PAID(9900002));
    BEGIN
        DBMS_OUTPUT.PUT_LINE('T4.8c FAIL ' || FN_IS_ORDER_FULLY_PAID(-1));
    EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4.8c ' || SQLERRM);
    END;

    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('TEST SCRIPT FAILED: ' || SQLERRM);
        RAISE;
END;
/
