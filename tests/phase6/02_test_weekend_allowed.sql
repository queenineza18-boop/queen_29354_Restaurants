-- =====================================================================
-- File        : tests/phase6/02_test_weekend_allowed.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Weekend (Sat 19-Dec-2026, no holiday): INSERT on ORDERS,
--               ORDER_LINE and PAYMENT succeeds, ALLOWED rows are logged,
--               the compound trigger logs one summary row for a 2-row
--               statement. Ends in ROLLBACK (log rows stay).
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;
EXEC pkg_dml_guard.set_test_date(DATE '2026-12-19', DATE '2026-12-15')

DECLARE
    v_order   orders.order_id%TYPE;
    v_item    menu_item.menu_item_id%TYPE;
    v_price   menu_item.unit_price%TYPE;
    v_start   dml_attempt_log.attempt_id%TYPE;
    v_allowed NUMBER;
    v_ol_msg  dml_attempt_log.message%TYPE;
    v_outlet  outlet.outlet_code%TYPE;
BEGIN
    SELECT NVL(MAX(attempt_id),0) INTO v_start FROM dml_attempt_log;
    SELECT menu_item_id, unit_price INTO v_item, v_price
      FROM menu_item ORDER BY menu_item_id FETCH FIRST 1 ROW ONLY;

    SELECT MIN(outlet_code) INTO v_outlet FROM outlet;
    INSERT INTO orders (order_no, outlet_code, ordered_at, status)
    VALUES ('T6-WE-1', v_outlet, SYSTIMESTAMP, 'OPEN')
    RETURNING order_id INTO v_order;

    -- one statement, two rows -> one compound-trigger summary row
    INSERT INTO order_line (order_id, menu_item_id, line_no, quantity, unit_price, line_total)
    SELECT v_order, v_item, LEVEL, 1, v_price, v_price FROM dual CONNECT BY LEVEL <= 2;

    INSERT INTO payment (order_id, method_code, amount)
    SELECT v_order, MIN(method_code), v_price * 2 FROM payment_method;

    DBMS_OUTPUT.PUT_LINE('PASS weekend INSERTs accepted, order_id ' || v_order);

    SELECT COUNT(*) INTO v_allowed FROM dml_attempt_log
     WHERE attempt_id > v_start AND result = 'ALLOWED'
       AND db_user = SYS_CONTEXT('USERENV','SESSION_USER');
    DBMS_OUTPUT.PUT_LINE(CASE WHEN v_allowed = 3 THEN 'PASS' ELSE 'FAIL' END
                         || ' ALLOWED rows logged: ' || v_allowed || ' (expected 3)');

    SELECT message INTO v_ol_msg FROM dml_attempt_log
     WHERE attempt_id > v_start AND table_name = 'ORDER_LINE';
    DBMS_OUTPUT.PUT_LINE(CASE WHEN v_ol_msg LIKE '2 row(s) in 1 order(s)%' THEN 'PASS' ELSE 'FAIL' END
                         || ' compound summary: ' || v_ol_msg);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('FAIL weekend DML refused: ' || SQLERRM);
END;
/
ROLLBACK;
EXEC pkg_dml_guard.clear_test_date
