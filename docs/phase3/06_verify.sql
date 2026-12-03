
SQL>
SQL> ALTER SESSION SET CONTAINER =
  2  C_29354_QUEEN_RESTAURANT_DB;

Session altered.

SQL> SELECT username,
  2         account_status,
  3         default_tablespace,
  4         temporary_tablespace
  5  FROM dba_users
  6  WHERE username = 'QUEEN_ADMIN';

USERNAME
--------------------------------------------------------------------------------
ACCOUNT_STATUS                   DEFAULT_TABLESPACE
-------------------------------- ------------------------------
TEMPORARY_TABLESPACE
------------------------------
QUEEN_ADMIN
OPEN                             QUEEN_RESTAURANT_DATA
QUEEN_RESTAURANT_TEMP


SQL> SELECT tablespace_name,
  2         contents,
  3         status
  4  FROM dba_tablespaces
  5  WHERE tablespace_name LIKE 'QUEEN_RESTAURANT%'
  6  ORDER BY tablespace_name;

TABLESPACE_NAME                CONTENTS              STATUS
------------------------------ --------------------- ---------
QUEEN_RESTAURANT_DATA          PERMANENT             ONLINE
QUEEN_RESTAURANT_IDX           PERMANENT             ONLINE
QUEEN_RESTAURANT_TEMP          TEMPORARY             ONLINE

SQL>
SQL> SELECT tablespace_name,
  2         file_name,
  3         bytes/1024/1024 AS size_mb,
  4         autoextensible,
  5         increment_by,
  6         maxbytes/1024/1024 AS max_size_mb
  7  FROM dba_data_files
  8  WHERE tablespace_name LIKE 'QUEEN_RESTAURANT%'
  9  ORDER BY tablespace_name;

TABLESPACE_NAME
------------------------------
FILE_NAME
--------------------------------------------------------------------------------
   SIZE_MB AUT INCREMENT_BY MAX_SIZE_MB
---------- --- ------------ -----------
QUEEN_RESTAURANT_DATA
C:\APP\EVOTECH\PRODUCT\21C\ORADATA\XE\C_29354_QUEEN_RESTAURANT_DB\QUEEN_RESTAURA
NT_DATA01.DBF
       100 YES         1280        1024

QUEEN_RESTAURANT_IDX
C:\APP\EVOTECH\PRODUCT\21C\ORADATA\XE\C_29354_QUEEN_RESTAURANT_DB\QUEEN_RESTAURA

TABLESPACE_NAME
------------------------------
FILE_NAME
--------------------------------------------------------------------------------
   SIZE_MB AUT INCREMENT_BY MAX_SIZE_MB
---------- --- ------------ -----------
NT_IDX01.DBF
        50 YES         1280         500


SQL> SET LINESIZE 200
SQL> SET PAGESIZE 100
SQL>
SQL> SELECT tablespace_name,
  2         ROUND(bytes/1024/1024) size_mb,
  3         autoextensible,
  4         increment_by,
  5         ROUND(maxbytes/1024/1024) max_size_mb
  6  FROM dba_data_files
  7  WHERE tablespace_name LIKE 'QUEEN_RESTAURANT%'
  8  ORDER BY tablespace_name;

TABLESPACE_NAME                   SIZE_MB AUT INCREMENT_BY MAX_SIZE_MB
------------------------------ ---------- --- ------------ -----------
QUEEN_RESTAURANT_DATA                 100 YES         1280        1024
QUEEN_RESTAURANT_IDX                   50 YES         1280         500

SQL> SELECT tablespace_name,
  2         ROUND(bytes/1024/1024) AS size_mb,
  3         autoextensible,
  4         increment_by,
  5         ROUND(maxbytes/1024/1024) AS max_size_mb
  6  FROM dba_temp_files
  7  WHERE tablespace_name = 'QUEEN_RESTAURANT_TEMP';

TABLESPACE_NAME                   SIZE_MB AUT INCREMENT_BY MAX_SIZE_MB
------------------------------ ---------- --- ------------ -----------
QUEEN_RESTAURANT_TEMP                  50 YES         1280         500

SQL> SELECT name, log_mode
  2  FROM v$database;

NAME      LOG_MODE
--------- ------------
XE        ARCHIVELOG

SQL>
