# Part 11 — Backup and Recovery

1. In pgAdmin, right-click spotify and choose Backup. Select Custom format, UTF8, compression 6, and a local file named spotify_backup.backup.
2. Include Pre-data, Data and Post-data. Start the backup and check the Processes status for success.
3. Create an empty database spotify_restored, owned by postgres, on the same server.
4. Right-click spotify_restored and choose Restore. Select Custom or tar, the same backup file, and all three sections. Do not enable the Create database option. Confirm success in Processes.
5. Open Query Tool separately in each database and run sql/11_verify.sql. Compare table names (13 in the demonstration), all six tracks and their attributes. Confirm the database name in the output before comparing results.

Equivalent command-line steps (run in a shell with PostgreSQL utilities available; supply credentials locally):

    pg_dump -U postgres -Fc -Z 6 -f spotify_backup.backup spotify
    createdb -U postgres spotify_restored
    pg_restore -U postgres --exit-on-error -d spotify_restored spotify_backup.backup

The group and login roles already exist on the same server. A single database dump does not recreate cluster-wide roles; for another server, create the needed roles before restoring privileges, or intentionally restore without ACLs and reapply them. The original database is not overwritten. The local archive is not included in this repository.
