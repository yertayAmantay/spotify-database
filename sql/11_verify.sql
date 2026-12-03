-- Run separately on spotify and spotify_restored.
SELECT current_database() AS database_name, tablename
FROM pg_tables WHERE schemaname = 'public'
ORDER BY tablename;

SELECT track_id, track_name, popularity, duration_ms, danceability, tempo
FROM tracks ORDER BY track_id;

SELECT current_database() AS database_name, COUNT(*) AS total_tracks
FROM tracks;
