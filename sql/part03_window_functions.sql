SELECT a.album_name, t.track_name, t.popularity,
DENSE_RANK() OVER (PARTITION BY t.album_id ORDER BY t.popularity DESC) AS rank_in_album
FROM tracks t JOIN albums a ON t.album_id = a.album_id;

SELECT track_id, track_name, duration_ms,
ROW_NUMBER() OVER (ORDER BY duration_ms DESC) AS row_num
FROM tracks;

SELECT track_name, popularity,
ROUND(PERCENT_RANK() OVER (ORDER BY popularity)::numeric, 2) AS percent_rank_val
FROM tracks;

SELECT track_name, tempo,
NTILE(3) OVER (ORDER BY tempo ASC) AS tempo_group
FROM tracks;

SELECT t.track_name, t.duration_ms,
ROUND(AVG(t.duration_ms) OVER (PARTITION BY t.album_id), 0) AS avg_album_duration,
t.duration_ms - ROUND(AVG(t.duration_ms) OVER (PARTITION BY t.album_id), 0) AS diff_from_avg
FROM tracks t;

SELECT user_id, played_at, track_id,
COUNT(*) OVER (PARTITION BY user_id ORDER BY played_at) AS cumulative_plays
FROM listening_history;

SELECT plan_name, price,
RANK() OVER (ORDER BY price DESC) AS price_rank
FROM subscription_plans;
