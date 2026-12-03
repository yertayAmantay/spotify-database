-- Run on spotify. Create C:\data and grant the PostgreSQL service write access,
-- or replace the output paths with writable absolute server-side paths.
COPY (
SELECT t.track_id, t.track_name, a.album_name, t.popularity, t.energy, t.tempo
FROM tracks t JOIN albums a ON t.album_id = a.album_id
WHERE t.popularity >= 90 AND t.energy > 0.700
ORDER BY t.popularity DESC, t.energy DESC
) TO 'C:\data\popular_energetic_tracks.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',');

COPY (
SELECT device_type, COUNT(history_id) AS total_plays, COUNT(DISTINCT user_id) AS unique_listeners
FROM listening_history WHERE played_at >= '2024-01-01'
GROUP BY device_type HAVING COUNT(history_id) >= 1
ORDER BY total_plays DESC
) TO 'C:\data\device_listening_stats.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',');
