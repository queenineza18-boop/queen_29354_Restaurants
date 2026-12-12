-- =====================================================================
-- File        : plsql/triggers/00_run_all.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Run order for Phase VI objects (07 is run separately as SYS).
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
@@01_holidays_table.sql
@@02_fn_is_restricted_day.sql
@@03_pr_log_dml_attempt.sql
@@04_pkg_dml_guard_body.sql
@@05_trg_simple_protected_tables.sql
@@06_trg_order_line_compound.sql
@@08_sql_injection_demo.sql
-- Then, as SYS: @@07_security_roles.sql
SELECT object_name, object_type, status FROM user_objects
 WHERE object_name IN ('HOLIDAYS','DML_ATTEMPT_LOG','PKG_DML_GUARD','FN_IS_RESTRICTED_DAY',
       'PR_LOG_DML_ATTEMPT','TRG_ORDERS_DML_GUARD','TRG_PAYMENT_DML_GUARD',
       'TRG_MENU_ITEM_DML_GUARD','TRG_ORDER_LINE_DML_GUARD',
       'FN_FIND_MENU_ITEM_UNSAFE','FN_FIND_MENU_ITEM_SAFE')
 ORDER BY object_type, object_name;
