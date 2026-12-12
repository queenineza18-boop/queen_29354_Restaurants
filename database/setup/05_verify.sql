-- =====================================================================
-- File        : database/setup/05_verify.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Task 6. Own queries that prove every Phase III item.
--               Output is spooled to screenshots/phase3/05_verify_output.txt
-- Run as      : sqlplus / as sysdba   (from the repository folder)
-- =====================================================================
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SPOOL screenshots/phase3/05_verify_output.txt

SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS verified_at FROM dual;

-- 1. The PDB exists, is open, and its state is saved
COLUMN name FORMAT A32
SELECT con_id, name, open_mode FROM v$pdbs WHERE name = 'C_29354_QUEEN_RESTAURANT_DB';
SELECT con_name, state FROM dba_pdb_saved_states;

-- 4. Archive log mode (a CDB setting)
SELECT name AS cdb_name, log_mode FROM v$database;

ALTER SESSION SET CONTAINER = c_29354_queen_restaurant_db;
SHOW CON_NAME

-- 2. Admin user: default and temporary tablespaces, DBA role
COLUMN username FORMAT A14
COLUMN default_tablespace FORMAT A24
COLUMN temporary_tablespace FORMAT A24
SELECT username, account_status, default_tablespace, temporary_tablespace
  FROM dba_users WHERE username = 'QUEEN_ADMIN';
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'QUEEN_ADMIN';
SELECT tablespace_name,
       DECODE(max_bytes, -1, 'UNLIMITED', TO_CHAR(max_bytes)) AS quota
  FROM dba_ts_quotas WHERE username = 'QUEEN_ADMIN';

-- 3. Each tablespace: size, autoextend, increment and maximum
COLUMN tablespace_name FORMAT A24
SELECT tablespace_name, ROUND(bytes/1048576) AS size_mb, autoextensible,
       ROUND(increment_by * 8192 / 1048576) AS next_mb,
       ROUND(maxbytes/1048576) AS max_mb
  FROM dba_data_files WHERE tablespace_name LIKE 'QUEEN_RESTAURANT%'
UNION ALL
SELECT tablespace_name, ROUND(bytes/1048576), autoextensible,
       ROUND(increment_by * 8192 / 1048576), ROUND(maxbytes/1048576)
  FROM dba_temp_files WHERE tablespace_name LIKE 'QUEEN_RESTAURANT%';

-- EM Express HTTPS port (06_enterprise_manager.sql)
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS em_https_port FROM dual;

SPOOL OFF
