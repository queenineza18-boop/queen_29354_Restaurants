-- =====================================================================
-- File        : trace/01_enable_trace.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : SQL Trace of two different transactions, each in its own
--               trace file (tracefile_identifier):
--                 TX1 ROSTS_TX1_ORDER   - weekend order + 2 lines through
--                     PKG_RESTAURANT_ORDERS (fires the triggers), ROLLBACK
--                 TX2 ROSTS_TX2_REPORT  - denied weekday UPDATE + audit and
--                     daily sales queries (read work), ROLLBACK
--               Then format the .trc files with tkprof (commands below).
-- Needs       : grants at the end of plsql/triggers/07_security_roles.sql
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;
ALTER SESSION SET statistics_level = ALL;

-- ===================== TX1 =====================
ALTER SESSION SET tracefile_identifier = 'ROSTS_TX1_ORDER';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE)
EXEC pkg_dml_guard.set_test_date(DATE '2026-12-19', DATE '2026-12-15')
DECLARE
    v_order  orders.order_id%TYPE;
    v_item   menu_item.menu_item_id%TYPE;
    v_res    VARCHAR2(400);
    v_total  orders.total_amount%TYPE;
    v_outlet outlet.outlet_code%TYPE;
BEGIN
    SELECT MIN(menu_item_id) INTO v_item FROM menu_item WHERE is_active = 'Y' AND unit_price > 0;
    SELECT MIN(outlet_code) INTO v_outlet FROM outlet;
    INSERT INTO orders (order_no, outlet_code, ordered_at, status)
    VALUES ('TRACE-TX1', v_outlet, SYSTIMESTAMP, 'OPEN')
    RETURNING order_id INTO v_order;
    pkg_restaurant_orders.add_order_item(NULL, v_order, v_item, 1, 2, v_res);
    DBMS_OUTPUT.PUT_LINE('line 1: ' || v_res);
    pkg_restaurant_orders.add_order_item(NULL, v_order, v_item, 2, 1, v_res);
    DBMS_OUTPUT.PUT_LINE('line 2: ' || v_res);
    pkg_restaurant_orders.recalculate_totals(v_order, v_total);
    DBMS_OUTPUT.PUT_LINE('total: ' || v_total);
END;
/
ROLLBACK;
SELECT value AS tx1_trace_file FROM v$diag_info WHERE name = 'Default Trace File';
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE

-- ===================== TX2 =====================
ALTER SESSION SET tracefile_identifier = 'ROSTS_TX2_REPORT';
ALTER SESSION SET sql_trace = TRUE;
EXEC pkg_dml_guard.set_test_date(DATE '2026-12-16', DATE '2026-12-15')
BEGIN
    UPDATE menu_item SET unit_price = unit_price * 1.05 WHERE is_active = 'Y';
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('expected: ' || SQLERRM);
END;
/
SELECT * FROM vw_daily_sales ORDER BY 1;
SELECT db_user, result, COUNT(*) FROM dml_attempt_log GROUP BY db_user, result;
ROLLBACK;
SELECT value AS tx2_trace_file FROM v$diag_info WHERE name = 'Default Trace File';
ALTER SESSION SET sql_trace = FALSE;
EXEC pkg_dml_guard.clear_test_date

-- ===================== tkprof (run in PowerShell, not SQL*Plus) =====================
-- 1. Copy the two file paths printed above (they end in _ROSTS_TX1_ORDER.trc
--    and _ROSTS_TX2_REPORT.trc; folder is usually
--    C:\app\<user>\product\21c\diag\rdbms\xe\xe\trace).
-- 2. From the repo folder:
--    tkprof "<path>\xe_ora_<pid>_ROSTS_TX1_ORDER.trc"  trace\tx1_order_tkprof.txt  sys=no sort=exeela,fchela waits=yes
--    tkprof "<path>\xe_ora_<pid>_ROSTS_TX2_REPORT.trc" trace\tx2_report_tkprof.txt sys=no sort=exeela,fchela waits=yes
-- 3. Copy the raw .trc files into trace\ as well and commit both.
