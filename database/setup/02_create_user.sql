ALTER SESSION SET CONTAINER = b_20252sen057_ken_vw_db;

CREATE USER ken_admin IDENTIFIED BY ken;
GRANT DBA TO ken_admin;

SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'KEN_ADMIN';