-- =====================================================================
-- File        : database/setup/02_create_user.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Task 2. Creates the PDB admin user QUEEN_ADMIN with the
--               password "queen" (lab-only convention from the brief; never
--               use a weak password on a real system) and grants DBA.
--               Default/temporary tablespaces and quotas are set in
--               03_tablespaces.sql once the tablespaces exist.
-- Run as      : sqlplus / as sysdba   (after 01_create_pdb.sql)
-- =====================================================================
SET ECHO ON
WHENEVER SQLERROR EXIT

ALTER SESSION SET CONTAINER = c_29354_queen_restaurant_db;
SHOW CON_NAME

CREATE USER queen_admin IDENTIFIED BY queen;
GRANT DBA TO queen_admin;
GRANT CREATE SESSION TO queen_admin;

-- Evidence
COLUMN username FORMAT A16
COLUMN granted_role FORMAT A12
SELECT username, account_status, created FROM dba_users WHERE username = 'QUEEN_ADMIN';
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'QUEEN_ADMIN';

-- Confirm the connection as the new user (screenshot this part)
CONNECT queen_admin/queen@localhost:1521/c_29354_queen_restaurant_db
SELECT SYS_CONTEXT('USERENV','CON_NAME')    AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS connected_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_at
  FROM dual;
