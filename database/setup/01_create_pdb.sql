
SELECT name, cdb
FROM v$database;

SELECT name, open_mode
FROM v$pdbs;

SELECT name, value
FROM v$parameter
WHERE name IN (
    'db_create_file_dest',
    'pdb_file_name_convert'
);
SELECT name, cdb
FROM v$database;
SELECT name, open_mode
FROM v$pdbs;
SHOW PARAMETER pdb_file_name_convert;
SELECT
    SUBSTR(value, 1, 100) AS PART_1,
    SUBSTR(value, 101, 200) AS PART_2
FROM v$parameter
WHERE name =  'pdb_file_name_convert';
SHOW PARAMETER db_create_file_dest;
SELECT name, file_name
FROM v$datafile;
SELECT file#, name
FROM v$datafile;
SELECT name, open_mode
FROM v$pdbs;
SHOW PARAMETER db_create_file_dest;

SELECT name
FROM v$datafile
WHERE name LIKE '%QU_PDB_29354%';
SELECT con_id, file#, name
FROM v$datafile
WHERE con_id = (
    SELECT con_id
    FROM v$pdbs
    WHERE name = 'QU_PDB_29354'
    

);

SELECT p.name AS pdb_name,
       d.con_id,
       d.name AS file_name
FROM v$pdbs p
JOIN v$datafile d
ON p.con_id = d.con_id
WHERE p.name = 'PDB$SEED';
SELECT file#, name
FROM v$datafile
WHERE con_id = 2
ORDER BY file#;
SELECT file#, name
FROM v$datafile
WHERE con_id = 2
ORDER BY file#;
SELECT name
FROM v$pdbs
WHERE name = 'C_29354_QUEEN_RESTASHOW CON_NAME;URANT_DB';

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS CONTAINER_NAME
FROM DUAL;
SELECT name, cdb
FROM v$database;
SELECT directory_name, directory_path
FROM dba_directories
WHERE directory_path LIKE '%ORADATA%';

SELECT value
FROM v$parameter
WHERE name = 'db_create_file_dest';
CREATE PLUGGABLE DATABASE c_29354_queen_restaurant_db
ADMIN USER queen_admin IDENTIFIED BY "Queen"
ROLES = (DBA)
FILE_NAME_CONVERT = (
'C:\APP\EVOTECH\PRODUCT\21C\ORADATA\XE\PDBSEED\',
'C:\APP\EVOTECH\PRODUCT\21C\ORADATA\XE\C_29354_QUEEN_RESTAURANT_DB\'
);
ALTER PLUGGABLE DATABASE c_29354_queen_restaurant_db OPEN;
ALTER PLUGGABLE DATABASE c_29354_queen_restaurant_db SAVE STATE;

SELECT name, open_mode
FROM v$pdbs
WHERE name = 'C_29354_QUEEN_RESTAURANT_DB';
SELECT con_name, state
FROM dba_pdb_saved_states
WHERE con_name = 'C_29354_QUEEN_RESTAURANT_DB';
