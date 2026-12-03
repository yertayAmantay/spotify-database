-- Execute individual statements in order in the demo database.
-- DROP INDEX removes only the indexes introduced by this lab.

-- Query 1
DROP INDEX IF EXISTS idx_p8_popular_energy;
SELECT t.track_id, t.track_name, a.album_name,
       t.popularity, t.energy, t.tempo
FROM tracks t JOIN albums a ON t.album_id = a.album_id
WHERE t.popularity >= 90 AND t.energy > 0.700
ORDER BY t.popularity DESC, t.energy DESC;

EXPLAIN ANALYZE
SELECT t.track_id, t.track_name, a.album_name,
       t.popularity, t.energy, t.tempo
FROM tracks t JOIN albums a ON t.album_id = a.album_id
WHERE t.popularity >= 90 AND t.energy > 0.700
ORDER BY t.popularity DESC, t.energy DESC;

CREATE INDEX idx_p8_popular_energy
ON tracks (popularity DESC, energy DESC)
WHERE popularity >= 90 AND energy > 0.700;

EXPLAIN ANALYZE
SELECT t.track_id, t.track_name, a.album_name,
       t.popularity, t.energy, t.tempo
FROM tracks t JOIN albums a ON t.album_id = a.album_id
WHERE t.popularity >= 90 AND t.energy > 0.700
ORDER BY t.popularity DESC, t.energy DESC;

-- Query 2
DROP INDEX IF EXISTS idx_p8_duration;
SELECT track_id, track_name, duration_ms,
       ROW_NUMBER() OVER (ORDER BY duration_ms DESC) AS row_num
FROM tracks;

EXPLAIN ANALYZE
SELECT track_id, track_name, duration_ms,
       ROW_NUMBER() OVER (ORDER BY duration_ms DESC) AS row_num
FROM tracks;

CREATE INDEX idx_p8_duration
ON tracks (duration_ms DESC);

EXPLAIN ANALYZE
SELECT track_id, track_name, duration_ms,
       ROW_NUMBER() OVER (ORDER BY duration_ms DESC) AS row_num
FROM tracks;

-- Query 3
DROP INDEX IF EXISTS idx_p8_tempo;
SELECT track_name, tempo,
       NTILE(3) OVER (ORDER BY tempo ASC) AS tempo_group
FROM tracks;

EXPLAIN ANALYZE
SELECT track_name, tempo,
       NTILE(3) OVER (ORDER BY tempo ASC) AS tempo_group
FROM tracks;

CREATE INDEX idx_p8_tempo
ON tracks (tempo ASC);

EXPLAIN ANALYZE
SELECT track_name, tempo,
       NTILE(3) OVER (ORDER BY tempo ASC) AS tempo_group
FROM tracks;

-- Query 4
DROP INDEX IF EXISTS idx_p8_listening_history;
SELECT user_id, played_at, track_id,
       COUNT(*) OVER (PARTITION BY user_id ORDER BY played_at) AS cumulative_plays
FROM listening_history;

EXPLAIN ANALYZE
SELECT user_id, played_at, track_id,
       COUNT(*) OVER (PARTITION BY user_id ORDER BY played_at) AS cumulative_plays
FROM listening_history;

CREATE INDEX idx_p8_listening_history
ON listening_history (user_id, played_at);

EXPLAIN ANALYZE
SELECT user_id, played_at, track_id,
       COUNT(*) OVER (PARTITION BY user_id ORDER BY played_at) AS cumulative_plays
FROM listening_history;

-- Query 5
DROP INDEX IF EXISTS idx_p8_danceability;
SELECT track_name, danceability,
       NTH_VALUE(track_name, 2) OVER (
           ORDER BY danceability DESC
           RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS second_most_danceable
FROM tracks;

EXPLAIN ANALYZE
SELECT track_name, danceability,
       NTH_VALUE(track_name, 2) OVER (
           ORDER BY danceability DESC
           RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS second_most_danceable
FROM tracks;

CREATE INDEX idx_p8_danceability
ON tracks (danceability DESC);

EXPLAIN ANALYZE
SELECT track_name, danceability,
       NTH_VALUE(track_name, 2) OVER (
           ORDER BY danceability DESC
           RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS second_most_danceable
FROM tracks;
