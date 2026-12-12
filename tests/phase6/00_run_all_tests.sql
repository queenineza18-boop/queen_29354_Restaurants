-- =====================================================================
-- File        : tests/phase6/00_run_all_tests.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Runs tests 01-05 as QUEEN_ADMIN; 06 connects as ROSTS_CASHIER (last).
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SPOOL tests/phase6/phase6_test_output.txt
@@01_test_weekday_denied.sql
@@02_test_weekend_allowed.sql
@@03_test_holiday_denied.sql
@@04_test_bypass_and_override.sql
@@05_test_sql_injection.sql
@@06_test_unprivileged_user.sql
SPOOL OFF
