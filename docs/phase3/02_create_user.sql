ALTER SESSION SET CONTAINER = C_29354_QUEEN_RESTAURANT_DB;
SELECT username, account_status
FROM dba_users
WHERE username = 'QUEEN_ADMIN';
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'QUEEN_ADMIN';
SELECT username, account_status
FROM dba_users
WHERE username = 'QUEEN_ADMIN';
GRANT DBA TO QUEEN_ADMIN;
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'QUEEN_ADMIN';
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee = 'QUEEN_ADMIN';
