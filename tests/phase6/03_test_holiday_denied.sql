-- =====================================================================
-- File        : tests/phase6/03_test_holiday_denied.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Holiday: Sat 02-Jan-2027 is a weekend day but a public holiday
--               in the upcoming month of 15-Dec-2026 (Dec->Jan crossing),
--               so INSERT is denied with -20502. Also shows that a
--               holiday of the CURRENT month (Sat 26-Dec-2026) is not
--               blocked by the holiday rule. Ends in ROLLBACK.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

-- Function alone (no data changed)
SELECT NVL(fn_is_restricted_day(DATE '2027-01-02', DATE '2026-12-15'),'ALLOWED') AS jan_02_2027,
       NVL(fn_is_restricted_day(DATE '2026-12-26', DATE '2026-12-15'),'ALLOWED') AS dec_26_2026
  FROM dual;

EXEC pkg_dml_guard.set_test_date(DATE '2027-01-02', DATE '2026-12-15')
BEGIN
    INSERT INTO orders (order_no, outlet_code, ordered_at)
    SELECT 'T6-HOL-1', MIN(outlet_code), SYSTIMESTAMP FROM outlet;
    DBMS_OUTPUT.PUT_LINE('FAIL holiday INSERT was allowed');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(CASE WHEN SQLCODE = -20502 THEN 'PASS ' ELSE 'FAIL ' END || SQLERRM);
END;
/
ROLLBACK;

SELECT db_user, rule_date, table_name, operation, result, message
  FROM dml_attempt_log ORDER BY attempt_id DESC FETCH FIRST 1 ROW ONLY;
EXEC pkg_dml_guard.clear_test_date
