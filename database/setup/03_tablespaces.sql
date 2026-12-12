-- =====================================================================
-- File        : database/setup/03_tablespaces.sql
-- Student     : Queen Ineza            Student ID : 29354
-- Group       : C
-- Project     : Restaurant Order and Sales Tracking System (ROSTS)
-- PDB         : C_29354_QUEEN_RESTAURANT_DB
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Task 3. Creates inside the PDB:
--                 queen_restaurant_data  100M, autoextend next 10M, max 1G
--                 queen_restaurant_idx    50M, autoextend next 10M, max 500M
--                 queen_restaurant_temp   50M, autoextend next 10M, max 500M
--               and makes data/temp the defaults of QUEEN_ADMIN with an
--               unlimited quota on the data and index tablespaces.
-- Run as      : sqlplus / as sysdba   (after 02_create_user.sql)
-- =====================================================================
SET ECHO ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT

ALTER SESSION SET CONTAINER = c_29354_queen_restaurant_db;
SHOW CON_NAME

-- Datafiles go in the PDB's own folder (taken from its SYSTEM datafile)
COLUMN pdb_dir NEW_VALUE pdb_dir NOPRINT
SELECT SUBSTR(file_name, 1, INSTR(file_name, '\', -1)) AS pdb_dir
  FROM dba_data_files WHERE tablespace_name = 'SYSTEM';
PROMPT Datafile folder: &pdb_dir

CREATE TABLESPACE queen_restaurant_data
  DATAFILE '&pdb_dir.queen_restaurant_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE queen_restaurant_idx
  DATAFILE '&pdb_dir.queen_restaurant_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE queen_restaurant_temp
  TEMPFILE '&pdb_dir.queen_restaurant_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER queen_admin
  DEFAULT TABLESPACE   queen_restaurant_data
  TEMPORARY TABLESPACE queen_restaurant_temp
  QUOTA UNLIMITED ON queen_restaurant_data
  QUOTA UNLIMITED ON queen_restaurant_idx;

-- Evidence
COLUMN tablespace_name FORMAT A24
COLUMN file_name FORMAT A70
SELECT tablespace_name, contents, status FROM dba_tablespaces
 WHERE tablespace_name LIKE 'QUEEN_RESTAURANT%';
SELECT tablespace_name, username, max_bytes FROM dba_ts_quotas WHERE username = 'QUEEN_ADMIN';
