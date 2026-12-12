-- =====================================================================
-- File        : database/setup/04_archive_log.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Task 4. Shows the archive log mode and, on this LOCAL
--               installation only, switches the CDB to ARCHIVELOG.
--               Never run the second part on the shared lab server.
-- Run as      : sqlplus / as sysdba
-- =====================================================================
-- Why archive logging cannot be enabled for a single PDB:
--   All PDBs in a CDB share ONE set of online redo logs, owned by the CDB.
--   Archiving copies those redo logs, so it is a property of the whole
--   container database, set with ALTER DATABASE in CDB$ROOT while the CDB
--   is MOUNTED. A PDB has no redo logs of its own to archive, so the mode
--   is the same for every PDB, and changing it needs SYSDBA and a CDB restart.
-- =====================================================================
SET ECHO ON
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- 1. Current mode
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST

-- 2. LOCAL INSTALL ONLY: enable ARCHIVELOG (restarts the whole CDB)
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

-- The PDB reopens by itself because its state was saved in 01_create_pdb.sql
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST
SELECT name, open_mode FROM v$pdbs;
