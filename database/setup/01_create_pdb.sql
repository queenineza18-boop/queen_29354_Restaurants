-- =====================================================================
-- File        : database/setup/01_create_pdb.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Task 1. Creates the pluggable database from PDB$SEED,
--               opens it and saves its state so it reopens after a
--               restart. Name pattern GroupName_StudentID_FirstName_
--               ProjectName_DB: c_29354_queen_restaurant_db (27 chars,
--               letters/digits/underscores, starts with a letter).
-- Run as      : sqlplus / as sysdba   (CDB$ROOT)
-- =====================================================================
SET ECHO ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT

ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW CON_NAME

-- Find the seed's datafile folder so the new PDB's files go next to it
COLUMN seed_dir NEW_VALUE seed_dir NOPRINT
SELECT SUBSTR(name, 1, INSTR(name, '\', -1)) AS seed_dir
  FROM v$datafile
 WHERE con_id = (SELECT con_id FROM v$pdbs WHERE name = 'PDB$SEED')
   AND ROWNUM = 1;
COLUMN pdb_dir NEW_VALUE pdb_dir NOPRINT
SELECT REGEXP_REPLACE('&seed_dir', '\\pdbseed\\', '\\C_29354_QUEEN_RESTAURANT_DB\\', 1, 1, 'i') AS pdb_dir FROM dual;
PROMPT Seed files : &seed_dir
PROMPT PDB files  : &pdb_dir

-- The PDB's built-in local admin (required by CREATE PLUGGABLE DATABASE).
-- The project admin QUEEN_ADMIN is created separately in 02_create_user.sql.
CREATE PLUGGABLE DATABASE c_29354_queen_restaurant_db
  ADMIN USER queen_pdbadmin IDENTIFIED BY queen
  FILE_NAME_CONVERT = ('&seed_dir', '&pdb_dir');

ALTER PLUGGABLE DATABASE c_29354_queen_restaurant_db OPEN;
ALTER PLUGGABLE DATABASE c_29354_queen_restaurant_db SAVE STATE;

-- Evidence
COLUMN name FORMAT A32
SELECT con_id, name, open_mode, restricted FROM v$pdbs ORDER BY con_id;
SELECT con_name, state FROM dba_pdb_saved_states;
