-- =====================================================================
-- File        : plsql/triggers/04_pkg_dml_guard_body.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : PKG_DML_GUARD body: session switches (test date, bulk-load
--               bypass) and CHECK_DML used by all triggers.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

CREATE OR REPLACE PACKAGE BODY pkg_dml_guard
AS
    -- Package variables live for one session only: another session can
    -- never see or inherit them.
    g_test_date  DATE;
    g_ref_date   DATE;
    g_bulk_load  BOOLEAN := FALSE;

    PROCEDURE assert_owner (p_what IN VARCHAR2) IS
    BEGIN
        IF SYS_CONTEXT('USERENV','SESSION_USER') <> gc_owner THEN
            pr_log_dml_attempt('PKG_DML_GUARD','CONFIG','DENIED',
                               p_what || ' refused for ' || SYS_CONTEXT('USERENV','SESSION_USER'));
            RAISE_APPLICATION_ERROR(gc_err_config,
                p_what || ' is allowed only for ' || gc_owner || '.');
        END IF;
    END assert_owner;

    PROCEDURE set_test_date (p_check_date IN DATE, p_ref_date IN DATE DEFAULT NULL) IS
    BEGIN
        assert_owner('SET_TEST_DATE');
        g_test_date := TRUNC(p_check_date);
        g_ref_date  := TRUNC(NVL(p_ref_date, p_check_date));
    END set_test_date;

    PROCEDURE clear_test_date IS
    BEGIN
        g_test_date := NULL;
        g_ref_date  := NULL;
    END clear_test_date;

    FUNCTION get_check_date RETURN DATE IS
    BEGIN
        RETURN NVL(g_test_date, TRUNC(SYSDATE));
    END get_check_date;

    FUNCTION get_ref_date RETURN DATE IS
    BEGIN
        RETURN NVL(g_ref_date, TRUNC(SYSDATE));
    END get_ref_date;

    PROCEDURE enable_bulk_load (p_reason IN VARCHAR2) IS
    BEGIN
        assert_owner('ENABLE_BULK_LOAD');
        g_bulk_load := TRUE;
        pr_log_dml_attempt('ALL_PROTECTED','CONFIG','BYPASSED',
                           'Bulk-load bypass ON: ' || NVL(p_reason,'(no reason)'), get_check_date);
    END enable_bulk_load;

    PROCEDURE disable_bulk_load IS
    BEGIN
        IF g_bulk_load THEN
            pr_log_dml_attempt('ALL_PROTECTED','CONFIG','BYPASSED',
                               'Bulk-load bypass OFF', get_check_date);
        END IF;
        g_bulk_load := FALSE;
    END disable_bulk_load;

    FUNCTION is_bulk_load RETURN BOOLEAN IS
    BEGIN
        RETURN g_bulk_load;
    END is_bulk_load;

    PROCEDURE check_dml (p_table IN VARCHAR2, p_operation IN VARCHAR2,
                         p_log_allowed IN BOOLEAN DEFAULT TRUE) IS
        v_reason VARCHAR2(400);
    BEGIN
        IF g_bulk_load THEN
            RETURN;   -- one CONFIG row was logged when the bypass was switched on
        END IF;

        v_reason := fn_is_restricted_day(get_check_date, get_ref_date);

        IF v_reason IS NULL THEN
            IF p_log_allowed THEN
                pr_log_dml_attempt(p_table, p_operation, 'ALLOWED',
                                   'Weekend, not an upcoming-month holiday', get_check_date);
            END IF;
            RETURN;
        END IF;

        pr_log_dml_attempt(p_table, p_operation, 'DENIED', v_reason, get_check_date);

        RAISE_APPLICATION_ERROR(
            CASE WHEN v_reason LIKE 'HOLIDAY%' THEN gc_err_holiday ELSE gc_err_weekday END,
            p_operation || ' on ' || UPPER(p_table) || ' denied for '
            || SYS_CONTEXT('USERENV','SESSION_USER') || '. ' || v_reason
            || '. Changes are allowed only on weekends that are not public holidays of the upcoming month.');
    END check_dml;
END pkg_dml_guard;
/
SHOW ERRORS PACKAGE BODY pkg_dml_guard

-- Quick check of the function (no data is changed)
SELECT d AS check_date,
       TO_CHAR(d,'DY','NLS_DATE_LANGUAGE=ENGLISH') AS dy,
       NVL(fn_is_restricted_day(d, DATE '2026-12-15'), 'ALLOWED') AS verdict
  FROM (SELECT DATE '2026-12-16' d FROM dual UNION ALL   -- Wed  -> weekday
        SELECT DATE '2026-12-19'   FROM dual UNION ALL   -- Sat  -> allowed
        SELECT DATE '2026-12-26'   FROM dual UNION ALL   -- Sat, holiday but in CURRENT month -> allowed
        SELECT DATE '2027-01-02'   FROM dual)            -- Sat, holiday in upcoming month (Dec->Jan) -> denied
;
