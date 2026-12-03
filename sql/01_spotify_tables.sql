-- Reconstructed from Parts 0, 5 and 6 of the original report.
-- Run ONCE as postgres in a NEW, EMPTY database named spotify.
-- Login roles have no passwords; SET ROLE works as postgres.
BEGIN;
SET LOCAL search_path TO public;

-- REFERENCE / LOOKUP TABLES
CREATE TABLE artists (artist_id SERIAL PRIMARY KEY, artist_name VARCHAR(150) NOT NULL, country VARCHAR(60), formed_year SMALLINT CHECK (formed_year > 1900));
CREATE TABLE genres (genre_id SERIAL PRIMARY KEY, genre_name VARCHAR(60) NOT NULL UNIQUE);
CREATE TABLE subscription_plans (plan_id SERIAL PRIMARY KEY, plan_name VARCHAR(50) NOT NULL UNIQUE, price NUMERIC(6,2) NOT NULL CHECK (price >= 0), duration_days SMALLINT NOT NULL CHECK (duration_days > 0));

-- CATALOG TABLES
CREATE TABLE albums (album_id SERIAL PRIMARY KEY, album_name VARCHAR(200) NOT NULL, release_date DATE, album_type VARCHAR(20) CHECK (album_type IN ('single','album','compilation')));
CREATE TABLE tracks (track_id SERIAL PRIMARY KEY, track_name VARCHAR(200) NOT NULL, album_id INTEGER REFERENCES albums(album_id) ON DELETE SET NULL, duration_ms INTEGER NOT NULL CHECK (duration_ms > 0), explicit BOOLEAN NOT NULL DEFAULT FALSE, popularity SMALLINT CHECK (popularity BETWEEN 0 AND 100), danceability NUMERIC(4,3) CHECK (danceability BETWEEN 0 AND 1), energy NUMERIC(4,3) CHECK (energy BETWEEN 0 AND 1), track_key SMALLINT CHECK (track_key BETWEEN -1 AND 11), loudness NUMERIC(6,3), mode SMALLINT CHECK (mode IN (0,1)), speechiness NUMERIC(4,3) CHECK (speechiness BETWEEN 0 AND 1), acousticness NUMERIC(4,3) CHECK (acousticness BETWEEN 0 AND 1), instrumentalness NUMERIC(4,3) CHECK (instrumentalness BETWEEN 0 AND 1), liveness NUMERIC(4,3) CHECK (liveness BETWEEN 0 AND 1), valence NUMERIC(4,3) CHECK (valence BETWEEN 0 AND 1), tempo NUMERIC(6,2), time_signature SMALLINT CHECK (time_signature BETWEEN 1 AND 7));
CREATE TABLE album_artists (album_id INTEGER NOT NULL REFERENCES albums(album_id) ON DELETE CASCADE, artist_id INTEGER NOT NULL REFERENCES artists(artist_id) ON DELETE CASCADE, PRIMARY KEY (album_id, artist_id));
CREATE TABLE track_artists (track_id INTEGER NOT NULL REFERENCES tracks(track_id) ON DELETE CASCADE, artist_id INTEGER NOT NULL REFERENCES artists(artist_id) ON DELETE CASCADE, PRIMARY KEY (track_id, artist_id));
CREATE TABLE track_genres (track_id INTEGER NOT NULL REFERENCES tracks(track_id) ON DELETE CASCADE, genre_id INTEGER NOT NULL REFERENCES genres(genre_id) ON DELETE CASCADE, PRIMARY KEY (track_id, genre_id));

-- USER-FACING TABLES
CREATE TABLE users (user_id SERIAL PRIMARY KEY, username VARCHAR(50) NOT NULL UNIQUE, email VARCHAR(120) NOT NULL UNIQUE, password_hash VARCHAR(255) NOT NULL, country VARCHAR(60), signup_date DATE NOT NULL DEFAULT CURRENT_DATE);
CREATE TABLE subscriptions (subscription_id SERIAL PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE, plan_id INTEGER NOT NULL REFERENCES subscription_plans(plan_id), start_date DATE NOT NULL, end_date DATE, status VARCHAR(20) NOT NULL CHECK (status IN ('active','expired','cancelled')));
CREATE TABLE playlists (playlist_id SERIAL PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE, playlist_name VARCHAR(150) NOT NULL, created_date DATE NOT NULL DEFAULT CURRENT_DATE, is_public BOOLEAN NOT NULL DEFAULT TRUE);
CREATE TABLE playlist_tracks (playlist_id INTEGER NOT NULL REFERENCES playlists(playlist_id) ON DELETE CASCADE, track_id INTEGER NOT NULL REFERENCES tracks(track_id) ON DELETE CASCADE, added_date DATE NOT NULL DEFAULT CURRENT_DATE, position SMALLINT NOT NULL, PRIMARY KEY (playlist_id, track_id));
CREATE TABLE listening_history (history_id SERIAL PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE, track_id INTEGER NOT NULL REFERENCES tracks(track_id) ON DELETE CASCADE, played_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, device_type VARCHAR(30) CHECK (device_type IN ('mobile','desktop','web','smart_speaker')));

-- DATA INSERTION
INSERT INTO artists (artist_name, country, formed_year) VALUES ('The Weeknd', 'Canada', 2010), ('Ed Sheeran', 'United Kingdom', 2004), ('Queen', 'United Kingdom', 1970), ('Harry Styles', 'United Kingdom', 2016), ('Dua Lipa', 'United Kingdom', 2015);
INSERT INTO genres (genre_name) VALUES ('pop'), ('rock'), ('r&b'), ('dance'), ('acoustic');
INSERT INTO subscription_plans (plan_name, price, duration_days) VALUES ('Free', 0.00, 30), ('Individual', 4.99, 30), ('Family', 9.99, 30), ('Student', 2.49, 30);
INSERT INTO albums (album_name, release_date, album_type) VALUES ('After Hours', '2020-03-20', 'album'), ('÷ (Divide)', '2017-03-03', 'album'), ('A Night at the Opera', '1975-11-21', 'album'), ('Harry''s House', '2022-05-20', 'album'), ('Future Nostalgia', '2020-03-27', 'album');
INSERT INTO tracks (track_name, album_id, duration_ms, explicit, popularity, danceability, energy, track_key, loudness, mode, speechiness, acousticness, instrumentalness, liveness, valence, tempo, time_signature) VALUES
('Blinding Lights', 1, 200040, FALSE, 95, 0.514, 0.730, 1, -5.934, 1, 0.0598, 0.00146, 0.000095, 0.0897, 0.334, 171.005, 4),
('Shape of You', 2, 233712, FALSE, 92, 0.825, 0.652, 1, -3.183, 0, 0.0802, 0.5810, 0.000000, 0.0931, 0.931, 95.977, 4),
('Bohemian Rhapsody', 3, 354320, FALSE, 89, 0.392, 0.402, 0, -9.961, 1, 0.0536, 0.2890, 0.000000, 0.2530, 0.221, 143.883, 4),
('As It Was', 4, 167303, FALSE, 91, 0.520, 0.731, 6, -5.338, 1, 0.0557, 0.3420, 0.001010, 0.3110, 0.662, 173.930, 4),
('Levitating', 5, 203807, FALSE, 88, 0.702, 0.825, 6, -3.787, 0, 0.0601, 0.0083, 0.000000, 0.0674, 0.915, 102.977, 4),
('Save Your Tears', 1, 215626, FALSE, 90, 0.680, 0.826, 0, -5.487, 1, 0.0309, 0.0177, 0.000000, 0.5140, 0.644, 118.051, 4);
INSERT INTO album_artists (album_id, artist_id) VALUES (1, 1), (2, 2), (3, 3), (4, 4), (5, 5);
-- Fixed mapping: track 6 only mapped to artist 1
INSERT INTO track_artists (track_id, artist_id) VALUES (1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 1);
INSERT INTO track_genres (track_id, genre_id) VALUES (1, 3), (1, 4), (2, 1), (2, 5), (3, 2), (4, 1), (5, 4), (6, 3);
INSERT INTO users (username, email, password_hash, country, signup_date) VALUES
('aidos_k', 'aidos.k@example.com', '$2b$12$abcdefghijklmnopqrstuv', 'Kazakhstan', '2023-02-11'),
('dana_m', 'dana.m@example.com', '$2b$12$bcdefghijklmnopqrstuvw', 'Kazakhstan', '2022-08-04'),
('john_doe', 'john.doe@example.com', '$2b$12$cdefghijklmnopqrstuvwx', 'USA', '2021-11-30'),
('mila_r', 'mila.r@example.com', '$2b$12$defghijklmnopqrstuvwxy', 'Kazakhstan', '2024-01-19');
INSERT INTO subscriptions (user_id, plan_id, start_date, end_date, status) VALUES
(1, 2, '2024-01-01', '2024-01-31', 'expired'), (1, 2, '2024-02-01', NULL, 'active'),
(2, 3, '2023-09-01', NULL, 'active'), (3, 1, '2021-11-30', NULL, 'active'), (4, 4, '2024-01-19', NULL, 'active');
INSERT INTO playlists (user_id, playlist_name, created_date, is_public) VALUES
(1, 'Workout Hits', '2023-05-01', TRUE), (1, 'Chill Evenings', '2023-06-15', FALSE),
(2, 'Road Trip Mix', '2022-09-10', TRUE), (3, 'Classic Rock Gold', '2021-12-01', TRUE);
INSERT INTO playlist_tracks (playlist_id, track_id, added_date, position) VALUES
(1, 1, '2023-05-01', 1), (1, 5, '2023-05-01', 2), (1, 6, '2023-05-02', 3),
(2, 2, '2023-06-15', 1), (2, 4, '2023-06-16', 2), (3, 5, '2022-09-10', 1), (4, 3, '2021-12-01', 1);
INSERT INTO listening_history (user_id, track_id, played_at, device_type) VALUES
(1, 1, '2024-03-01 08:15:00', 'mobile'), (1, 6, '2024-03-01 08:19:00', 'mobile'),
(2, 2, '2024-03-02 19:40:00', 'desktop'), (3, 3, '2024-03-03 21:05:00', 'smart_speaker'),
(4, 4, '2024-03-04 12:30:00', 'web'), (2, 5, '2024-03-05 17:22:00', 'mobile');

COMMIT;

SELECT count(*) AS tables_count FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE';
SELECT count(*) AS tracks_count FROM public.tracks;
