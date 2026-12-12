-- =====================================================================
-- File        : tests/phase6/04_test_bypass_and_override.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Bulk-load bypass: with the flag ON a weekday INSERT passes;
--               after OFF it is denied again. Ends in ROLLBACK.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;
EXEC pkg_dml_guard.set_test_date(DATE '2026-12-16', DATE '2026-12-15')
EXEC pkg_dml_guard.enable_bulk_load('Phase VI test 04')
BEGIN
    INSERT INTO orders (order_no, outlet_code, ordered_at)
    SELECT 'T6-BYP-1', MIN(outlet_code), SYSTIMESTAMP FROM outlet;
    DBMS_OUTPUT.PUT_LINE('PASS bypass ON: weekday INSERT accepted');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('FAIL bypass ON: ' || SQLERRM);
END;
/
EXEC pkg_dml_guard.disable_bulk_load
BEGIN
    INSERT INTO orders (order_no, outlet_code, ordered_at)
    SELECT 'T6-BYP-2', MIN(outlet_code), SYSTIMESTAMP FROM outlet;
    DBMS_OUTPUT.PUT_LINE('FAIL bypass OFF: weekday INSERT accepted');
EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(CASE WHEN SQLCODE = -20501 THEN 'PASS bypass OFF: ' ELSE 'FAIL ' END || SQLERRM);
END;
/
ROLLBACK;
SELECT result, operation, message FROM dml_attempt_log ORDER BY attempt_id DESC FETCH FIRST 3 ROWS ONLY;
EXEC pkg_dml_guard.clear_test_date
