ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT con_id, name, open_mode, restricted FROM v$pdbs WHERE name = 'B_20252SEN057_KEN_VW_DB';
SELECT name AS db_name, log_mode FROM v$database;

ALTER SESSION SET CONTAINER = b_20252sen057_ken_vw_db;
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'KEN_ADMIN';

SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 2) AS size_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb
FROM dba_data_files
WHERE tablespace_name IN ('VW_DATA', 'VW_IDX')
UNION ALL
SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 2) AS size_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb
FROM dba_temp_files
WHERE tablespace_name = 'VW_TEMP'
ORDER BY tablespace_name;