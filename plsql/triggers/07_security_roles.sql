-- =====================================================================
-- File        : plsql/triggers/07_security_roles.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Least privilege: role ROSTS_CLERK and low-privilege user
--               ROSTS_CASHIER. The cashier can log in, run the order
--               package and read the views. No direct INSERT/UPDATE/DELETE
--               on any table, no access to PKG_DML_GUARD.
--               Replace <your_password> before running; never commit it.
-- Run as      : SYS (or a PDB admin with CREATE USER/ROLE) connected to the PDB
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CONTAINER = C_29354_QUEEN_RESTAURANT_DB;

-- Re-runnable
BEGIN EXECUTE IMMEDIATE 'DROP USER rosts_cashier CASCADE'; EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1918 THEN RAISE; END IF; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP ROLE rosts_clerk'; EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1919 THEN RAISE; END IF; END;
/

CREATE ROLE rosts_clerk;
GRANT CREATE SESSION                             TO rosts_clerk;
GRANT EXECUTE ON queen_admin.pkg_restaurant_orders TO rosts_clerk;
GRANT SELECT  ON queen_admin.vw_order_detail     TO rosts_clerk;
GRANT SELECT  ON queen_admin.vw_daily_sales      TO rosts_clerk;
GRANT SELECT  ON queen_admin.vw_menu_sales       TO rosts_clerk;
GRANT SELECT  ON queen_admin.vw_active_menu      TO rosts_clerk;
GRANT EXECUTE ON queen_admin.fn_find_menu_item_safe TO rosts_clerk;  
-- (fn_find_menu_item_safe is created in 08)

CREATE USER rosts_cashier IDENTIFIED BY "<your_password>"
  DEFAULT TABLESPACE queen_restaurant_data
  QUOTA 0 ON queen_restaurant_data
  -- PASSWORD EXPIRE: the cashier must choose a new password at first login
  TEMPORARY TABLESPACE queen_restaurant_temp
  PASSWORD EXPIRE;
GRANT rosts_clerk TO rosts_cashier;

-- Tracing (trace/01_enable_trace.sql) needs these for QUEEN_ADMIN
GRANT EXECUTE ON sys.dbms_monitor TO queen_admin;
GRANT SELECT  ON sys.v_$diag_info TO queen_admin;
GRANT ALTER SESSION              TO queen_admin;

-- Evidence
SELECT grantee, owner, table_name, privilege
  FROM dba_tab_privs WHERE grantee = 'ROSTS_CLERK' ORDER BY table_name;
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'ROSTS_CASHIER';
SELECT grantee, privilege FROM dba_sys_privs WHERE grantee IN ('ROSTS_CLERK','ROSTS_CASHIER');
