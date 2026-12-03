BEGIN;
SET LOCAL search_path TO public;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'group_listeners') THEN
    CREATE ROLE group_listeners NOLOGIN NOSUPERUSER INHERIT;
  END IF;
END $$;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'group_content_managers') THEN
    CREATE ROLE group_content_managers NOLOGIN NOSUPERUSER INHERIT;
  END IF;
END $$;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'listener_user1') THEN
    CREATE ROLE listener_user1 WITH LOGIN;
  END IF;
END $$;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'listener_user2') THEN
    CREATE ROLE listener_user2 WITH LOGIN;
  END IF;
END $$;
GRANT group_listeners TO listener_user1, listener_user2;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'manager_user1') THEN
    CREATE ROLE manager_user1 WITH LOGIN;
  END IF;
END $$;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'manager_user2') THEN
    CREATE ROLE manager_user2 WITH LOGIN;
  END IF;
END $$;
GRANT group_content_managers TO manager_user1, manager_user2;

-- Preserve Part 5: group_content_managers has CREATEROLE (not CREATEDB).
ALTER ROLE group_content_managers CREATEROLE;

-- FULL GRANT CODE FOR GROUP ROLES:
-- Listeners: read musical catalog, read/write user data
GRANT SELECT ON artists, genres, albums, tracks, album_artists, track_artists, track_genres, subscription_plans TO group_listeners;
GRANT SELECT, INSERT, UPDATE, DELETE ON users, subscriptions, playlists, playlist_tracks, listening_history TO group_listeners;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO group_listeners;

-- Content Managers: read/write musical catalog, read user data
GRANT SELECT, INSERT, UPDATE, DELETE ON artists, genres, albums, tracks, album_artists, track_artists, track_genres, subscription_plans TO group_content_managers;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO group_content_managers;
GRANT SELECT ON users, subscriptions, playlists, playlist_tracks, listening_history TO group_content_managers;

-- Part 6 reports a successful insert by manager_user1.
SET ROLE manager_user1;
INSERT INTO genres (genre_name) VALUES ('jazz') ON CONFLICT (genre_name) DO NOTHING;
RESET ROLE;
COMMIT;

SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;
SELECT COUNT(*) AS tracks_count FROM tracks;
SELECT track_id, track_name, popularity FROM tracks ORDER BY track_id;
SELECT rolname, rolcanlogin, rolcreaterole FROM pg_roles
WHERE rolname IN ('group_listeners','group_content_managers',
'listener_user1','listener_user2','manager_user1','manager_user2')
ORDER BY rolname;
