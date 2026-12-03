SELECT user_id, track_id, played_at,
LAG(played_at) OVER (PARTITION BY user_id ORDER BY played_at) AS prev_played_at,
played_at - LAG(played_at) OVER (PARTITION BY user_id ORDER BY played_at) AS time_since_last
FROM listening_history;

SELECT user_id, track_id AS current_track,
LEAD(track_id) OVER (PARTITION BY user_id ORDER BY played_at) AS next_track, played_at
FROM listening_history;

SELECT t.track_name, t.popularity, t.energy,
FIRST_VALUE(t.track_name) OVER (PARTITION BY t.album_id ORDER BY t.popularity DESC) AS top_track_in_album,
FIRST_VALUE(t.energy) OVER (PARTITION BY t.album_id ORDER BY t.popularity DESC) AS top_track_energy
FROM tracks t;

SELECT track_id, track_name, popularity,
ROUND(AVG(popularity) OVER (ORDER BY track_id ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING), 2) AS moving_avg_popularity
FROM tracks;

SELECT album_id, track_name, duration_ms,
SUM(duration_ms) OVER (ORDER BY album_id RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum_ms_range
FROM tracks ORDER BY album_id, track_id;

SELECT track_name, danceability,
NTH_VALUE(track_name, 2) OVER (ORDER BY danceability DESC RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS second_most_danceable
FROM tracks;

SELECT track_name, popularity,
LAST_VALUE(track_name) OVER (ORDER BY popularity DESC RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS least_popular_overall
FROM tracks;
