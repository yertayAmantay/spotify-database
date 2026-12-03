-- Run statements individually as postgres.
SHOW shared_preload_libraries;
-- Only if the setting is empty on a dedicated local test server:
-- ALTER SYSTEM SET shared_preload_libraries TO 'pg_stat_statements';
-- If other libraries are present, preserve them and append pg_stat_statements.
-- Restart the PostgreSQL server before proceeding.
SHOW shared_preload_libraries;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

SELECT track_name, popularity FROM tracks
ORDER BY popularity DESC;

SELECT query, calls, total_exec_time, mean_exec_time, rows,
       shared_blks_hit, shared_blks_read
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database
              WHERE datname = current_database())
AND query ILIKE 'SELECT track_name, popularity%'
ORDER BY calls DESC;
