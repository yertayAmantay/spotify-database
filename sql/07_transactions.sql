-- Execute once on the demonstration database; the committed operation is not idempotent.
SELECT * FROM playlists WHERE playlist_name = 'Part 7 Mix';

BEGIN;
INSERT INTO playlists (user_id, playlist_name, is_public)
VALUES (1, 'Part 7 Mix', TRUE)
RETURNING playlist_id, playlist_name;
INSERT INTO playlist_tracks (playlist_id, track_id, position)
VALUES
    (currval(pg_get_serial_sequence('playlists', 'playlist_id')), 1, 1),
    (currval(pg_get_serial_sequence('playlists', 'playlist_id')), 5, 2);
COMMIT;

SELECT p.playlist_id, p.playlist_name, t.track_name, pt.position
FROM playlists p
JOIN playlist_tracks pt ON pt.playlist_id = p.playlist_id
JOIN tracks t ON t.track_id = pt.track_id
WHERE p.user_id = 1 AND p.playlist_name = 'Part 7 Mix'
ORDER BY pt.position;

BEGIN;
INSERT INTO playlists (user_id, playlist_name, is_public)
VALUES (1, 'Rollback Test', FALSE);
INSERT INTO playlist_tracks (playlist_id, track_id, position)
VALUES (currval(pg_get_serial_sequence('playlists', 'playlist_id')), 2, 1);
ROLLBACK;

SELECT * FROM playlists WHERE playlist_name = 'Rollback Test';
