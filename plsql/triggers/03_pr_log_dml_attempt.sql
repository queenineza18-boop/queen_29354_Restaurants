-- =====================================================================
-- File        : plsql/triggers/03_pr_log_dml_attempt.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : PR_LOG_DML_ATTEMPT writes one DML_ATTEMPT_LOG row in an
--               AUTONOMOUS TRANSACTION, so a DENIED attempt stays logged
--               even though the trigger's error rolls the DML back.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

CREATE OR REPLACE PROCEDURE pr_log_dml_attempt (
    p_table     IN dml_attempt_log.table_name%TYPE,
    p_operation IN dml_attempt_log.operation%TYPE,
    p_result    IN dml_attempt_log.result%TYPE,
    p_message   IN VARCHAR2,
    p_rule_date IN DATE   DEFAULT NULL,
    p_row_count IN NUMBER DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO dml_attempt_log
        (db_user, os_user, rule_date, table_name, operation, result, row_count, message)
    VALUES
        (SYS_CONTEXT('USERENV','SESSION_USER'),   -- the real person, also inside definer-rights code
         SYS_CONTEXT('USERENV','OS_USER'),
         p_rule_date, UPPER(p_table), UPPER(p_operation), UPPER(p_result),
         p_row_count, SUBSTR(p_message, 1, 400));
    COMMIT;   -- commits only this autonomous transaction
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END pr_log_dml_attempt;
/
SHOW ERRORS PROCEDURE pr_log_dml_attempt
