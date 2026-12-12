-- =====================================================================
-- File        : queries/01_dml_attempt_audit.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB    Schema : QUEEN_ADMIN
-- Phase       : VI - Triggers, Auditing, Security and Tracing
-- Purpose     : Audit queries on DML_ATTEMPT_LOG for the Phase VI rule.
-- Run as      : QUEEN_ADMIN connected to the PDB
-- =====================================================================
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
COLUMN message FORMAT A80
ALTER SESSION SET CURRENT_SCHEMA = QUEEN_ADMIN;

-- Q1 Denied attempts per user per day
SELECT db_user, TRUNC(attempted_at) AS attempt_day, COUNT(*) AS denied
  FROM dml_attempt_log
 WHERE result = 'DENIED'
 GROUP BY db_user, TRUNC(attempted_at)
 ORDER BY attempt_day DESC, denied DESC;

-- Q2 Latest 20 attempts, any result
SELECT attempt_id, attempted_at, db_user, os_user, table_name, operation, result, message
  FROM dml_attempt_log
 ORDER BY attempt_id DESC
 FETCH FIRST 20 ROWS ONLY;

-- Q3 Allowed vs denied per table and operation
SELECT table_name, operation,
       SUM(CASE WHEN result = 'ALLOWED'  THEN 1 ELSE 0 END) AS allowed,
       SUM(CASE WHEN result = 'DENIED'   THEN 1 ELSE 0 END) AS denied,
       SUM(CASE WHEN result = 'BYPASSED' THEN 1 ELSE 0 END) AS bypassed
  FROM dml_attempt_log
 GROUP BY table_name, operation
 ORDER BY table_name, operation;

-- Q4 Denial reason (weekday vs holiday)
SELECT SUBSTR(message, 1, INSTR(message, ':') - 1) AS reason, COUNT(*) AS attempts
  FROM dml_attempt_log
 WHERE result = 'DENIED' AND INSTR(message, ':') > 0
 GROUP BY SUBSTR(message, 1, INSTR(message, ':') - 1);

-- Q5 Users with 3+ denied attempts in the last 7 days (possible misuse)
SELECT db_user, COUNT(*) AS denied_7d, MAX(attempted_at) AS last_try
  FROM dml_attempt_log
 WHERE result = 'DENIED' AND attempted_at >= SYSTIMESTAMP - INTERVAL '7' DAY
 GROUP BY db_user HAVING COUNT(*) >= 3
 ORDER BY denied_7d DESC;

-- Q6 Every use of the bulk-load bypass and refused configuration calls
SELECT attempted_at, db_user, result, message
  FROM dml_attempt_log WHERE operation = 'CONFIG' ORDER BY attempted_at DESC;

-- Q7 Holidays in the upcoming month (what the rule is blocking next month)
SELECT holiday_date, TO_CHAR(holiday_date,'DY','NLS_DATE_LANGUAGE=ENGLISH') AS dy,
       holiday_name, is_confirmed
  FROM holidays
 WHERE holiday_date >= TRUNC(ADD_MONTHS(SYSDATE,1),'MM')
   AND holiday_date <  ADD_MONTHS(TRUNC(ADD_MONTHS(SYSDATE,1),'MM'),1)
 ORDER BY holiday_date;

-- Q8 Movable holidays still to confirm
SELECT holiday_date, holiday_name FROM holidays WHERE is_confirmed = 'N' ORDER BY holiday_date;
