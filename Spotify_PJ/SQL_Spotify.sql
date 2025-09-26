
SELECT TOP 5 * FROM spotify;

SELECT COUNT(DISTINCT artist) FROM spotify;
--------------------------------------------------------------------
--1. Retreivev the names of all tracks that have more than 1 billion streams

SELECT Track,stream
FROM spotify
WHERE stream >100000000;

--2. List all albums along with their respective artists.
SELECT Artist, Album
FROM spotify
order by Artist;

--3. Get the total number of comments for tracks where licensed = TRUE.
SELECT licensed, sum(Comments) as tot_com
from spotify
WHERE licensed = 'TRUE'
GROUP BY licensed;
--4. Find all tracks that belong to the album type single.
SELECT Track
From spotify
where Album_type = 'single';


--5. Count the total number of tracks by each artist.
Select Artist, COUNT (Distinct Track) as track_num
FROM spotify
Group by Artist;
---------------------------------------------------medium
--1. Calculate the average danceability of tracks in each album
SELECT TOP 5 * FROM spotify;

SELECT Album, AVG(Danceability) as average_danceability
FROM spotify
GROUP BY Album;

--2. Find the top 5 tracks with the highest energy values.
SELECT top 5 Track, energy, rank() over(order by energy desc)
FROM spotify
ORDER BY energy DESC;

--3. List all tracks along with their views and likes where official_video = TRUE.
SELECT Track, Views, Likes
FROM spotify
WHERE official_video = 'TRUE'
ORDER BY Views DESC ,Likes DESC;

--4. For each album, calculate the total views of all associated tracks.
SELECT Album, Track, SUM(views) as tot_views
FROM spotify
GROUP BY Album, Track;



--5. Retrieve the track names that have been streamed on Spotify more than YouTube.
SELECT Track, Stream, Most_playedon
FROM spotify
where MosT_playedon = 'Spotify';

---------------------------------------------------Advanced
--Find the top 3 most-viewed tracks for each artist using window functions.
--EACH ARTIST AND total_vews for each artist (we need top 3)
---dense rank
--cte and filter rank <=3
WITH ranking_artist AS (
	SELECT Artist,Track, SUM(views) as tot_v, DENSE_RANK() OVER(PARTITION BY artist ORDER BY SUM(views) DESC) as rank
	FROM spotify
	Group by Artist, Track

	) select * from
	ranking_artist
	WHERE RANK <=3;


-- Write a query to find tracks where the liveness score is above the average
WITH track_avg AS(
	SELECT Track , AVG(Liveness) as avg_track
	FROM spotify
	GROUP BY Track
	), track_live as (
	SELECT Track, Liveness
	FROM spotify
	) SELECT tl.track
	FROM track_live as tl
	JOIN track_avg as ta
	ON tl.Track = ta.Track
	WHERE Liveness>avg_track;

--Q13
-- Use a With clause to calculate the difference bwtween the highest and lowest energy values for traccks in each album.
	
	WIth track_mm as(
	SELECT Track, MAX(energy) as mx, MIN(energy) as mn
	FROM spotify
	group by Track
	) SELECT Track, (mx-mn) as diff
	FROM track_mm
	WHERE mx>mn;

	
