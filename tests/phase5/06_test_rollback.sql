-- =====================================================
-- File: 06_test_rollback.sql
-- Student Name: Queen Ineza
-- Student ID: 29354
-- Group: C
-- Project: Restaurant Order and Sales Tracking System (ROSTS)
-- PDB: C_29354_QUEEN_RESTAURANT_DB   Schema: QUEEN_ADMIN
-- Phase V: PL/SQL Development - tests
-- Description: Rollback test: a transaction that fails part-way leaves ORDERS, ORDER_LINE and PAYMENT unchanged.
--              Every block ends in ROLLBACK: real data is not changed.
--              Test IDs use the 9900001+ range (real IDs start at 100000).
-- =====================================================

SET SERVEROUTPUT ON;

DECLARE
    v_result  VARCHAR2(300);
    v_outlet  OUTLET.OUTLET_CODE%TYPE;
    v_item    MENU_ITEM.MENU_ITEM_ID%TYPE;
    v_orders_before   PLS_INTEGER;
    v_lines_before    PLS_INTEGER;
    v_payments_before PLS_INTEGER;
    v_orders_after    PLS_INTEGER;
    v_lines_after     PLS_INTEGER;
    v_payments_after  PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_orders_before   FROM ORDERS;
    SELECT COUNT(*) INTO v_lines_before    FROM ORDER_LINE;
    SELECT COUNT(*) INTO v_payments_before FROM PAYMENT;

    SELECT MIN(OUTLET_CODE) INTO v_outlet FROM OUTLET;
    SELECT MIN(MENU_ITEM_ID) INTO v_item
      FROM MENU_ITEM WHERE IS_ACTIVE = 'Y' AND UNIT_PRICE > 0;

    SAVEPOINT sp_before_order;
    BEGIN
        -- one business action: create, add a line, then an invalid payment
        PR_CREATE_ORDER(9900001, 'T5-9900001', v_outlet, NULL, 'OPEN', 'N', v_result);
        PR_ADD_ORDER_LINE(9900001, 9900001, v_item, 1, 1, v_result);
        PR_RECORD_PAYMENT(9900001, 9900001, 'CASH', 99999999, 'SETTLED', v_result); -- overpayment
        DBMS_OUTPUT.PUT_LINE('FAIL: payment should have been refused');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Expected failure: ' || SQLERRM);
            ROLLBACK TO SAVEPOINT sp_before_order;
    END;

    SELECT COUNT(*) INTO v_orders_after   FROM ORDERS;
    SELECT COUNT(*) INTO v_lines_after    FROM ORDER_LINE;
    SELECT COUNT(*) INTO v_payments_after FROM PAYMENT;

    DBMS_OUTPUT.PUT_LINE('ORDERS     before=' || v_orders_before   || ' after=' || v_orders_after);
    DBMS_OUTPUT.PUT_LINE('ORDER_LINE before=' || v_lines_before    || ' after=' || v_lines_after);
    DBMS_OUTPUT.PUT_LINE('PAYMENT    before=' || v_payments_before || ' after=' || v_payments_after);

    IF v_orders_before = v_orders_after
       AND v_lines_before = v_lines_after
       AND v_payments_before = v_payments_after THEN
        DBMS_OUTPUT.PUT_LINE('ROLLBACK TEST PASSED: data unchanged.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('ROLLBACK TEST FAILED.');
    END IF;

    ROLLBACK;
END;
/

-- Independent proof from a fresh query: no test rows remain
SELECT COUNT(*) AS LEFTOVER_TEST_ORDERS FROM ORDERS WHERE ORDER_ID >= 9900001;
