
 SHOW CON_NAME;

CON_NAME
------------------------------
CDB$ROOT
SQL> SELECT DBMS_XDB_CONFIG.GETHTTPSPORT()
  2  FROM DUAL;
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT()
       *
ERROR at line 1:
ORA-00904: "DBMS_XDB_CONFIG"."GETHTTPSPORT": invalid identifier


SQL> SELECT DBMS_XDB.GETHTTPPORT()
  2  FROM DUAL;
SELECT DBMS_XDB.GETHTTPPORT()
       *
ERROR at line 1:
ORA-00904: "DBMS_XDB"."GETHTTPPORT": invalid identifier


SQL> SELECT DBMS_XDB_CONFIG.GETHTTPSPORT()
  2  FROM DUAL;
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT()
       *
ERROR at line 1:
ORA-00904: "DBMS_XDB_CONFIG"."GETHTTPSPORT": invalid identifier


SQL> SELECT owner, object_name, procedure_name
  2  FROM all_procedures
  3  WHERE object_name = 'DBMS_XDB_CONFIG'
  4  AND procedure_name LIKE '%HTTPS%';
FROM all_procedures
     *
ERROR at line 2:
ORA-01219: database or pluggable database not open: queries allowed on fixed
tables or views only


SQL> SELECT status FROM v$instance;

STATUS
------------
MOUNTED

SQL> SHOW CON_NAME;

CON_NAME
------------------------------
CDB$ROOT
SQL> ALTER DATABASE OPEN;

Database altered.

SQL>
SQL> SELECT status FROM v$instance;SELECT status FROM v$instance;SELECT status FROM v$instance;
SELECT status FROM v$instance;SELECT status FROM v$instance;SELECT status FROM v$instance
                             *
ERROR at line 1:
ORA-00933: SQL command not properly ended


SQL>
SQL> SELECT status FROM v$instance;

STATUS
------------
OPEN

SQL> SELECT owner, object_name, procedure_name
  2  FROM all_procedures
  3  WHERE object_name = 'DBMS_XDB_CONFIG'
  4  AND procedure_name LIKE '%HTTPS%';

OWNER
--------------------------------------------------------------------------------
OBJECT_NAME
--------------------------------------------------------------------------------
PROCEDURE_NAME
--------------------------------------------------------------------------------
XDB
DBMS_XDB_CONFIG
GETHTTPSPORT

XDB
DBMS_XDB_CONFIG
GETREMOTEHTTPSPORT

OWNER
--------------------------------------------------------------------------------
OBJECT_NAME
--------------------------------------------------------------------------------
PROCEDURE_NAME
--------------------------------------------------------------------------------

XDB
DBMS_XDB_CONFIG
SETHTTPSPORT

XDB
DBMS_XDB_CONFIG

OWNER
--------------------------------------------------------------------------------
OBJECT_NAME
--------------------------------------------------------------------------------
PROCEDURE_NAME
--------------------------------------------------------------------------------
SETREMOTEHTTPSPORT


SQL> EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5554);

PL/SQL procedure successfully completed.

SQL> SELECT DBMS_XDB_CONFIG.GETHTTPSPORT()
  2  FROM DUAL;

DBMS_XDB_CONFIG.GETHTTPSPORT()
------------------------------
                          5554

SQL> https://localhost:5554/em
SP2-0734: unknown command beginning "https://lo..." - rest of line ignored.
SQL> SHOW PDBS;

    CON_ID CON_NAME                       OPEN MODE  RESTRICTED
---------- ------------------------------ ---------- ----------
         2 PDB$SEED                       READ ONLY  NO
         3 XEPDB1                         READ WRITE NO
         4 QU_PDB_29354                   READ WRITE NO
         5 C_29354_QUEEN_RESTAURANT_DB    READ WRITE NO
SQL>
