# Spotify Database — Music Streaming Platform

Advanced Database Theory course project (Parts 0–11).

Educational PostgreSQL database modeling tracks, albums, artists, genres, listeners, subscriptions, playlists and listening history. The sample data contains 13 tables and six tracks. The SQL files are based on the project report and the demonstration database, not the production Spotify database.

## Setup (PostgreSQL 18 / pgAdmin 4)

1. Connect to the server as postgres. Open Query Tool in the maintenance database and run sql/00_create_database.sql once.
2. Open a new Query Tool connected to the empty spotify database. Execute sql/01_spotify_tables.sql, then sql/02_spotify_roles.sql.
3. Run the Part 1–4 scripts for CSV/JSON export and analytical queries.
4. For Part 7–9, run individual statements in order and inspect the results. Part 7 commits one demo playlist; repeat runs create duplicates. Part 8 compares plans before and after indexes; small tables may still use sequential scans.
5. Follow the instructions in sql/10_monitoring.sql to enable pg_stat_statements.
6. Follow docs/backup-and-recovery.md for the backup and restore experiment.

## Project structure

| Part | Topic | File |
| --- | --- | --- |
| 0 | Database implementation | sql/00_create_database.sql, sql/01_spotify_tables.sql |
| 1 | CSV | sql/part01_csv.sql |
| 2 | JSON | sql/part02_json.sql |
| 3 | Window functions | sql/part03_window_functions.sql |
| 4 | Window functions (continuation) | sql/part04_window_functions.sql |
| 5–6 | Roles and privileges | sql/02_spotify_roles.sql |
| 7 | Transactions | sql/07_transactions.sql |
| 8 | Indexes | sql/08_indexes.sql |
| 9 | System catalogs | sql/09_catalogs.sql |
| 10 | Activity monitoring | sql/10_monitoring.sql |
| 11 | Backup and recovery | docs/backup-and-recovery.md, sql/11_verify.sql |

The login roles are created without passwords; use SET ROLE as postgres for local demonstrations or configure passwords locally if needed. Do not commit real credentials, database backups containing private data, or server configuration secrets. The final report with screenshots is submitted separately. Export paths may need adjustment for the local server.

Reference: [PostgreSQL 18 documentation](https://www.postgresql.org/docs/18/).
