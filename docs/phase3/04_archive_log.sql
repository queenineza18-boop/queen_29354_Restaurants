
Microsoft Windows [Version 10.0.22621.4317]
(c) Microsoft Corporation. All rights reserved.

C:\Users\EVOTECH>cmd
Microsoft Windows [Version 10.0.22621.4317]
(c) Microsoft Corporation. All rights reserved.

C:\Users\EVOTECH>sqlplus / as sysdba

SQL*Plus: Release 21.0.0.0.0 - Production on Thu Dec 3 01:06:58 2026
Version 21.3.0.0.0

Copyright (c) 1982, 2021, Oracle.  All rights reserved.


Connected to:
Oracle Database 21c Express Edition Release 21.0.0.0.0 - Production
Version 21.3.0.0.0

SQL>
SQL>
SQL>
SQL>
SQL> SELECT status, log_mode FROM v$instance, v$database;

STATUS       LOG_MODE
------------ ------------
OPEN         NOARCHIVELOG

SQL> SHUTDOWN IMMEDIATE;
Database closed.
Database dismounted.
ORACLE instance shut down.
SQL>
SQL> SHUTDOWN IMMEDIATE;
ERROR:
ORA-01034: ORACLE not available
ORA-27101: shared memory realm does not exist
Process ID: 0
Session ID: 0 Serial number: 0


SQL> ORACLE instance started.
SP2-0734: unknown command beginning "ORACLE ins..." - rest of line ignored.
SQL> Database mounted.
SP2-0734: unknown command beginning "Database m..." - rest of line ignored.
SQL> ORACLE instance started.
SP2-0734: unknown command beginning "ORACLE ins..." - rest of line ignored.
SQL> Database mounted.
SP2-0734: unknown command beginning "Database m..." - rest of line ignored.
SP2-0044: For a list of known commands enter HELP
and to leave enter EXIT.
SQL> SELECT status FROM v$instance;
SELECT status FROM v$instance
*
ERROR at line 1:
ORA-01034: ORACLE not available
Process ID: 0
Session ID: 0 Serial number: 0


SQL> SELECT status FROM v$instance;
SELECT status FROM v$instance
*
ERROR at line 1:
ORA-01034: ORACLE not available
Process ID: 0
Session ID: 0 Serial number: 0


SQL> SELECT status FROM v$instance;
SELECT status FROM v$instance
*
ERROR at line 1:
ORA-01034: ORACLE not available
Process ID: 0
Session ID: 0 Serial number: 0


SQL> sqlplus / as sysdba
SP2-0734: unknown command beginning "sqlplus / ..." - rest of line ignored.
SQL> Connected to an idle instance.
SP2-0734: unknown command beginning "Connected ..." - rest of line ignored.
SQL> Connected to an idle instance.
SP2-0734: unknown command beginning "Connected ..." - rest of line ignored.
SQL> STARTUP MOUNT;
ORACLE instance started.

Total System Global Area 1610608792 bytes
Fixed Size                  9855128 bytes
Variable Size             973078528 bytes
Database Buffers          620756992 bytes
Redo Buffers                6918144 bytes
Database mounted.
SQL>
SQL>
SQL> ORACLE instance started.
SP2-0734: unknown command beginning "ORACLE ins..." - rest of line ignored.
SQL> Database mounted.
SP2-0734: unknown command beginning "Database m..." - rest of line ignored.
SQL> ALTER DATABASE ARCHIVELOG;

Database altered.

SQL> Database altered.
SP2-0734: unknown command beginning "Database a..." - rest of line ignored.
SQL> ALTER DATABASE ARCHIVELOG;

Database altered.

SQL> SELECT name, log_mode
  2  FROM v$database;

NAME      LOG_MODE
--------- ------------
XE        ARCHIVELOG

SQL> SHOW PDBS;

    CON_ID CON_NAME                       OPEN MODE  RESTRICTED
---------- ------------------------------ ---------- ----------
         2 PDB$SEED                       MOUNTED
         3 XEPDB1                         MOUNTED
         4 QU_PDB_29354                   MOUNTED
         5 C_29354_QUEEN_RESTAURANT_DB    MOUNTED
SQL>
