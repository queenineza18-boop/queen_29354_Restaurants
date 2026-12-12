-- =====================================================================
-- File        : tests/phase6/06_test_unprivileged_user.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : ROSTS_CASHIER cannot run direct DML on QUEEN_ADMIN tables
--               (ORA-00942/ORA-01031) and cannot switch the bypass, but can
--               read a granted view. Run after 07_security_roles.sql and
--               after the cashier has changed the expired password.
-- Run as      : SQL*Plus; the script connects as ROSTS_CASHIER
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ACCEPT cashier_pw CHAR PROMPT 'ROSTS_CASHIER password: ' HIDE
CONNECT rosts_cashier/"&cashier_pw"@localhost:1521/C_29354_QUEEN_RESTAURANT_DB
-- CONNECT resets SERVEROUTPUT, so set it again
SET SERVEROUTPUT ON

SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS who FROM dual;
SELECT COUNT(*) AS readable_rows FROM queen_admin.vw_daily_sales;

DECLARE
    PROCEDURE expect_blocked (p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE p_sql;
        DBMS_OUTPUT.PUT_LINE('FAIL ' || p_label || ': allowed');
        ROLLBACK;
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(CASE WHEN SQLCODE IN (-942,-1031,-6550,-904) THEN 'PASS ' ELSE 'FAIL ' END
                             || p_label || ': ' || SQLERRM);
    END;
BEGIN
    expect_blocked('INSERT orders',    q'[INSERT INTO queen_admin.orders (order_no, outlet_code, ordered_at) VALUES ('T6-SEC','X',SYSTIMESTAMP)]');
    expect_blocked('UPDATE menu_item', 'UPDATE queen_admin.menu_item SET unit_price = 0');
    expect_blocked('DELETE payment',   'DELETE FROM queen_admin.payment');
    expect_blocked('enable bypass',    q'[BEGIN queen_admin.pkg_dml_guard.enable_bulk_load('hack'); END;]');
    expect_blocked('read HOLIDAYS',    'SELECT COUNT(*) FROM queen_admin.holidays');
END;
/
ROLLBACK;
SELECT * FROM session_privs ORDER BY 1;
SELECT * FROM session_roles;
