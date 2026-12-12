-- =====================================================================
-- File        : plsql/triggers/02_fn_is_restricted_day.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : PKG_DML_GUARD specification (session state: test date,
--               reference date, bulk-load bypass) and the function
--               FN_IS_RESTRICTED_DAY that decides if DML is allowed.
-- Rule        : DML is DENIED when the checked date
--                 (a) is Monday-Friday, or
--                 (b) is a public holiday that falls in the UPCOMING month.
--               Upcoming month = the calendar month after the reference
--               date (normally SYSDATE):
--                 start = TRUNC(ADD_MONTHS(ref,1),'MM')
--                 end   = ADD_MONTHS(start,1)   (exclusive)
--               e.g. ref 15-Dec-2026 -> 01-Jan-2027 .. 31-Jan-2027.
--               Weekday names use NLS_DATE_LANGUAGE=ENGLISH so the result
--               does not depend on the session language/territory.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET SERVEROUTPUT ON
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

CREATE OR REPLACE PACKAGE pkg_dml_guard
AS
    -- Error numbers raised by the triggers
    gc_err_weekday   CONSTANT PLS_INTEGER := -20501;
    gc_err_holiday   CONSTANT PLS_INTEGER := -20502;
    gc_err_config    CONSTANT PLS_INTEGER := -20503;

    -- Only this session user may change the session switches below
    gc_owner         CONSTANT VARCHAR2(30) := 'QUEEN_ADMIN';

    -- Testing: pretend "today" is p_check_date; p_ref_date decides which
    -- month is the "upcoming month" (defaults to p_check_date).
    PROCEDURE set_test_date (p_check_date IN DATE, p_ref_date IN DATE DEFAULT NULL);
    PROCEDURE clear_test_date;
    FUNCTION  get_check_date RETURN DATE;
    FUNCTION  get_ref_date   RETURN DATE;

    -- Bulk loader bypass (Phase IV 07_load_tables.sql), this session only
    PROCEDURE enable_bulk_load (p_reason IN VARCHAR2);
    PROCEDURE disable_bulk_load;
    FUNCTION  is_bulk_load RETURN BOOLEAN;

    -- Called by every trigger. Raises -20501/-20502 when denied.
    PROCEDURE check_dml (p_table IN VARCHAR2, p_operation IN VARCHAR2,
                         p_log_allowed IN BOOLEAN DEFAULT TRUE);
END pkg_dml_guard;
/
SHOW ERRORS PACKAGE pkg_dml_guard

-- Returns NULL when DML is allowed, otherwise the reason (used as message).
CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_check_date IN DATE DEFAULT NULL,
    p_ref_date   IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
    v_day        DATE := TRUNC(NVL(p_check_date, pkg_dml_guard.get_check_date));
    v_ref        DATE := TRUNC(NVL(p_ref_date,  NVL(p_check_date, pkg_dml_guard.get_ref_date)));
    v_from       DATE := TRUNC(ADD_MONTHS(v_ref, 1), 'MM');
    v_to         DATE := ADD_MONTHS(v_from, 1);           -- exclusive
    v_dy         VARCHAR2(3) := TO_CHAR(v_day, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
    v_name       holidays.holiday_name%TYPE;
BEGIN
    -- (b) holiday in the upcoming month (checked first: clearer message)
    BEGIN
        SELECT holiday_name INTO v_name
          FROM holidays
         WHERE holiday_date = v_day
           AND holiday_date >= v_from AND holiday_date < v_to;
        RETURN 'HOLIDAY: ' || TO_CHAR(v_day,'DD-MON-YYYY','NLS_DATE_LANGUAGE=ENGLISH')
               || ' is ' || v_name || ' (public holiday in the upcoming month '
               || TO_CHAR(v_from,'MON-YYYY','NLS_DATE_LANGUAGE=ENGLISH') || ')';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN NULL;
    END;

    -- (a) weekday
    IF v_dy NOT IN ('SAT','SUN') THEN
        RETURN 'WEEKDAY: ' || TO_CHAR(v_day,'DY DD-MON-YYYY','NLS_DATE_LANGUAGE=ENGLISH')
               || ' is a weekday (Mon-Fri)';
    END IF;

    RETURN NULL;   -- weekend, not an upcoming-month holiday: allowed
END fn_is_restricted_day;
/
SHOW ERRORS FUNCTION fn_is_restricted_day
