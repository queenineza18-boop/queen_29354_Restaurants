-- =====================================================================
-- File        : tests/phase6/01_test_weekday_denied.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Weekday (Wed 16-Dec-2026): INSERT, UPDATE and DELETE on all
--               four protected tables are denied with -20501, and every
--               attempt is logged as DENIED with the user name. Ends in ROLLBACK.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;
EXEC pkg_dml_guard.clear_test_date
EXEC pkg_dml_guard.disable_bulk_load
EXEC pkg_dml_guard.set_test_date(DATE '2026-12-16', DATE '2026-12-15')

DECLARE
    v_before  NUMBER;
    v_after   NUMBER;
    v_pass    PLS_INTEGER := 0;
    v_fail    PLS_INTEGER := 0;
    PROCEDURE expect_denied (p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE p_sql;
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('FAIL ' || p_label || ': statement was allowed');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20501 THEN
                v_pass := v_pass + 1;
                DBMS_OUTPUT.PUT_LINE('PASS ' || p_label || ': ' || SQLERRM);
            ELSE
                v_fail := v_fail + 1;
                DBMS_OUTPUT.PUT_LINE('FAIL ' || p_label || ': wrong error ' || SQLERRM);
            END IF;
    END;
BEGIN
    SELECT COUNT(*) INTO v_before FROM dml_attempt_log WHERE result = 'DENIED';

    expect_denied('ORDERS insert',
      q'[INSERT INTO orders (order_no, outlet_code, ordered_at)
         SELECT 'T6-WD-1', MIN(outlet_code), SYSTIMESTAMP FROM outlet]');
    expect_denied('ORDERS update',     'UPDATE orders SET loyalty_used = loyalty_used WHERE ROWNUM = 1');
    expect_denied('ORDERS delete',     'DELETE FROM orders WHERE order_id = -1');
    expect_denied('ORDER_LINE insert',
      q'[INSERT INTO order_line (order_id, menu_item_id, line_no, quantity, unit_price, line_total)
         SELECT (SELECT MIN(order_id) FROM orders), (SELECT MIN(menu_item_id) FROM menu_item), 999, 1, 0, 0 FROM dual]');
    expect_denied('ORDER_LINE update', 'UPDATE order_line SET quantity = quantity WHERE ROWNUM = 1');
    expect_denied('ORDER_LINE delete', 'DELETE FROM order_line WHERE order_line_id = -1');
    expect_denied('PAYMENT insert',
      q'[INSERT INTO payment (order_id, method_code, amount)
         SELECT (SELECT MIN(order_id) FROM orders), (SELECT MIN(method_code) FROM payment_method), 1 FROM dual]');
    expect_denied('PAYMENT update',    'UPDATE payment SET status = status WHERE ROWNUM = 1');
    expect_denied('PAYMENT delete',    'DELETE FROM payment WHERE payment_id = -1');
    expect_denied('MENU_ITEM insert',
      q'[INSERT INTO menu_item (category_id, item_name, unit_price)
         SELECT MIN(category_id), 'T6 test item', 100 FROM menu_category]');
    expect_denied('MENU_ITEM update',  'UPDATE menu_item SET unit_price = unit_price WHERE ROWNUM = 1');
    expect_denied('MENU_ITEM delete',  'DELETE FROM menu_item WHERE menu_item_id = -1');

    SELECT COUNT(*) INTO v_after FROM dml_attempt_log WHERE result = 'DENIED';
    IF v_after - v_before = 12 THEN
        v_pass := v_pass + 1;
        DBMS_OUTPUT.PUT_LINE('PASS 12 DENIED rows logged (autonomous transaction)');
    ELSE
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('FAIL expected 12 new DENIED rows, got ' || (v_after - v_before));
    END IF;
    DBMS_OUTPUT.PUT_LINE('RESULT: ' || v_pass || ' passed, ' || v_fail || ' failed');
END;
/
ROLLBACK;

-- The DENIED rows survive the ROLLBACK and show who tried what
SELECT db_user, table_name, operation, result, SUBSTR(message,1,70) AS message
  FROM dml_attempt_log ORDER BY attempt_id DESC FETCH FIRST 12 ROWS ONLY;
EXEC pkg_dml_guard.clear_test_date
