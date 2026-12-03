-- Server-side COPY output; adjust the paths to your PostgreSQL server.
-- The report's exports contain one JSON object per row, not a single JSON array.
COPY (
SELECT json_build_object(
'artist_id', ar.artist_id, 'artist_name', ar.artist_name, 'country', ar.country,
'albums', (
  SELECT json_agg(json_build_object('album_id', al.album_id, 'album_name', al.album_name, 'release_date', al.release_date))
  FROM albums al JOIN album_artists aa ON al.album_id = aa.album_id WHERE aa.artist_id = ar.artist_id
)
) FROM artists ar
) TO 'C:\data\artists_catalog.json';

COPY (
SELECT json_build_object(
'user_id', u.user_id, 'username', u.username, 'email', u.email, 'country', u.country,
'active_subscription', json_build_object('plan_name', sp.plan_name, 'price', sp.price, 'start_date', s.start_date)
) FROM users u JOIN subscriptions s ON u.user_id = s.user_id JOIN subscription_plans sp ON s.plan_id = sp.plan_id
WHERE s.status = 'active'
) TO 'C:\data\active_users_subscriptions.json';
