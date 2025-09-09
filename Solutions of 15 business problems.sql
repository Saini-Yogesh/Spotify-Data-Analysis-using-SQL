-- 🔹 Easy Level

-- 1. Retrieve the names of all tracks that have more than 1 billion streams.

SELECT track
FROM spotify
WHERE stream > 1000000000;


-- 2. List all albums along with their respective artists.

SELECT DISTINCT album, artist
FROM spotify;


-- 3. Get the total number of comments for tracks where licensed = TRUE.

SELECT SUM(comments) AS total_comments
FROM spotify
WHERE licensed = TRUE;


-- 4. Find all tracks that belong to the album type single.

SELECT track, album
FROM spotify
WHERE album_type = 'single';


-- 5. Count the total number of tracks by each artist.

SELECT artist, COUNT(track) AS total_tracks
FROM spotify
GROUP BY artist
ORDER BY total_tracks DESC;

-- 🔹 Medium Level

-- 1. Calculate the average danceability of tracks in each album.

SELECT album, AVG(danceability) AS avg_danceability
FROM spotify
GROUP BY album
ORDER BY avg_danceability DESC;


-- 2. Find the top 5 tracks with the highest energy values.

SELECT track, artist, energy
FROM spotify
ORDER BY energy DESC
LIMIT 5;


-- 3. List all tracks along with their views and likes where official_video = TRUE.

SELECT track, views, likes
FROM spotify
WHERE official_video = TRUE;


-- 4. For each album, calculate the total views of all associated tracks.

SELECT album, SUM(views) AS total_views
FROM spotify
GROUP BY album
ORDER BY total_views DESC;


-- 5. Retrieve the track names that have been streamed on Spotify more than YouTube.

SELECT track, stream, views
FROM spotify
WHERE stream > views;

🔹 Advanced Level

-- 1. Find the top 3 most-viewed tracks for each artist using window functions.

SELECT artist, track, views
FROM (
    SELECT artist, track, views,
           ROW_NUMBER() OVER (PARTITION BY artist ORDER BY views DESC) AS rn
    FROM spotify
) t
WHERE rn <= 3
ORDER BY artist, views DESC;


-- 2. Write a query to find tracks where the liveness score is above the average.

SELECT track, artist, liveness
FROM spotify
WHERE liveness > (SELECT AVG(liveness) FROM spotify)
ORDER BY liveness DESC;


-- 3. Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.

WITH cte AS (
    SELECT album,
           MAX(energy) AS highest_energy,
           MIN(energy) AS lowest_energy
    FROM spotify
    GROUP BY album
)
SELECT album,
       highest_energy - lowest_energy AS energy_diff
FROM cte
ORDER BY energy_diff DESC;


-- 4. Find tracks where the energy-to-liveness ratio is greater than 1.2.

SELECT track, artist, energy, liveness
FROM spotify
WHERE (energy / NULLIF(liveness, 0)) > 1.2;


-- 5. Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.

SELECT track, artist, views, likes,
       SUM(likes) OVER (ORDER BY views DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_likes
FROM spotify
ORDER BY views DESC;


------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------
                                    -- Optimized SQL Queries for Spotify Project --
------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------

-- 🔹 Easy Level

-- 1. Tracks with > 1B streams

SELECT track
FROM spotify
WHERE stream > 1000000000;


-- Optimization:

-- Add index on stream for faster range queries.

CREATE INDEX idx_stream ON spotify(stream);


-- 2. List albums with artists

SELECT DISTINCT album, artist
FROM spotify;


-- Optimization:

-- Composite index speeds DISTINCT retrieval.

CREATE INDEX idx_album_artist ON spotify(album, artist);


-- 3. Total comments where licensed = TRUE

SELECT SUM(comments) AS total_comments
FROM spotify
WHERE licensed = TRUE;


-- Optimization:

-- Partial index only on licensed = TRUE rows.

CREATE INDEX idx_comments_licensed ON spotify(licensed) WHERE licensed = TRUE;


-- 4. Tracks from single album type

SELECT track, album
FROM spotify
WHERE album_type = 'single';


-- Optimization:

-- Index on album_type.

CREATE INDEX idx_album_type ON spotify(album_type);


-- 5. Count tracks by artist

SELECT artist, COUNT(track) AS total_tracks
FROM spotify
GROUP BY artist
ORDER BY total_tracks DESC;


-- Optimization:

-- Index on artist for faster grouping.

CREATE INDEX idx_artist ON spotify(artist);

-- 🔹 Medium Level

-- 1. Average danceability per album

SELECT album, AVG(danceability) AS avg_danceability
FROM spotify
GROUP BY album
ORDER BY avg_danceability DESC;


-- Optimization:

-- Index on (album, danceability).

CREATE INDEX idx_album_danceability ON spotify(album, danceability);


-- 2. Top 5 tracks by energy

SELECT track, artist, energy
FROM spotify
ORDER BY energy DESC
LIMIT 5;


-- Optimization:

-- Index on energy DESC for top-k queries.

CREATE INDEX idx_energy ON spotify(energy DESC);


-- 3. Tracks where official_video = TRUE

SELECT track, views, likes
FROM spotify
WHERE official_video = TRUE;


-- Optimization:

-- Partial index.

CREATE INDEX idx_official_video ON spotify(official_video) WHERE official_video = TRUE;


-- 4. Total views per album

SELECT album, SUM(views) AS total_views
FROM spotify
GROUP BY album
ORDER BY total_views DESC;


-- Optimization:

-- Index on (album, views).

CREATE INDEX idx_album_views ON spotify(album, views);


-- 5. Tracks streamed more on Spotify than YouTube

SELECT track, stream, views
FROM spotify
WHERE stream > views;


-- Optimization:

-- Index on (stream, views) improves comparison queries.

CREATE INDEX idx_stream_views ON spotify(stream, views);

-- 🔹 Advanced Level

-- 1. Top 3 most-viewed tracks per artist

SELECT artist, track, views
FROM (
    SELECT artist, track, views,
           ROW_NUMBER() OVER (PARTITION BY artist ORDER BY views DESC) AS rn
    FROM spotify
) t
WHERE rn <= 3
ORDER BY artist, views DESC;


-- Optimization:

-- Index on (artist, views DESC) for window function.

CREATE INDEX idx_artist_views ON spotify(artist, views DESC);


-- 2. Tracks with above-average liveness

SELECT track, artist, liveness
FROM spotify
WHERE liveness > (SELECT AVG(liveness) FROM spotify)
ORDER BY liveness DESC;


-- Optimization:

-- Rewrite to use CTE (so avg is computed once).

WITH avg_liveness AS (
    SELECT AVG(liveness) AS avg_l FROM spotify
)
SELECT track, artist, liveness
FROM spotify, avg_liveness
WHERE liveness > avg_l
ORDER BY liveness DESC;


-- Index on liveness.

CREATE INDEX idx_liveness ON spotify(liveness);


-- 3. Energy difference per album (WITH CTE)

WITH cte AS (
    SELECT album,
           MAX(energy) AS highest_energy,
           MIN(energy) AS lowest_energy
    FROM spotify
    GROUP BY album
)
SELECT album,
       highest_energy - lowest_energy AS energy_diff
FROM cte
ORDER BY energy_diff DESC;


-- Optimization:

-- Index on (album, energy).

CREATE INDEX idx_album_energy ON spotify(album, energy);


-- 4. Tracks with energy-to-liveness ratio > 1.2

SELECT track, artist, energy, liveness
FROM spotify
WHERE (energy / NULLIF(liveness, 0)) > 1.2;


-- Optimization:

-- Function indexes are possible in PostgreSQL:

CREATE INDEX idx_energy_liveness_ratio 
ON spotify ((energy / NULLIF(liveness, 0)));


-- 5. Cumulative sum of likes by views

SELECT track, artist, views, likes,
       SUM(likes) OVER (ORDER BY views DESC 
                        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_likes
FROM spotify
ORDER BY views DESC;


-- Optimization:

-- Index on views DESC for ordering.

CREATE INDEX idx_views_likes ON spotify(views DESC, likes);

