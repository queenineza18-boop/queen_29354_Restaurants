-- =====================================================================
-- File        : plsql/triggers/09_run_loader_with_bypass.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Runs the Phase IV loader (database/dml/07_load_tables.sql,
--               unchanged) with the bulk-load bypass ON for THIS session.
-- Trade-off   : the loader deletes and re-inserts every table in one
--               transaction; with the triggers active it would fail on a
--               weekday and write thousands of log rows. The bypass is a
--               package variable: it exists only in this session, only
--               QUEEN_ADMIN can switch it on (-20503 otherwise), and ON/OFF
--               are both logged as BYPASSED rows. Risk: while it is ON,
--               any DML in this session skips the rule, so switch it off
--               right after the load (done below) or disconnect.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
-- Start SQL*Plus in the repo folder, connect as QUEEN_ADMIN, then:
--   @plsql/triggers/09_run_loader_with_bypass.sql
SET SERVEROUTPUT ON
EXEC pkg_dml_guard.enable_bulk_load('Phase IV 07_load_tables.sql')
@@../../database/dml/07_load_tables.sql
EXEC pkg_dml_guard.disable_bulk_load
-- Note: 07_load_tables.sql uses WHENEVER SQLERROR EXIT ROLLBACK; on an
-- error SQL*Plus disconnects, which also ends the bypass.
SELECT attempted_at, result, message FROM dml_attempt_log
 WHERE operation = 'CONFIG' ORDER BY attempt_id DESC FETCH FIRST 2 ROWS ONLY;
