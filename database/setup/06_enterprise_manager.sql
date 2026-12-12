-- =====================================================================
-- File        : database/setup/06_enterprise_manager.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Task 5. Gives the PDB its own EM Express HTTPS port:
--               55xx where xx = last two digits of student ID 29354 -> 5554.
--               Then open https://localhost:5554/em and log in as
--               QUEEN_ADMIN (container name blank, or the PDB name).
-- Run as      : sqlplus / as sysdba   (after 01-04)
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CONTAINER = c_29354_queen_restaurant_db;
SHOW CON_NAME

EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5554);

SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS em_https_port FROM dual;

-- If EM Express does not open in the browser, use SQL Developer > View > DBA
-- instead and show the same PDB, user and tablespaces, as the brief allows.

-- PDB-level EM Express (log in here as queen_admin): https://localhost:5555/em
ALTER SESSION SET CONTAINER = c_29354_queen_restaurant_db;
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5555);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS pdb_em_port FROM dual;
