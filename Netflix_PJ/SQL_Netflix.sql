-- SCHEMAS of Netflix
SELECT TOP 5 *
FROM netflix;

----Count the Number of Movies vs TV Shows
SELECT type, COUNT(*) AS total_content
FROM netflix
GROUP BY type;

-----2. Find the Most Common Rating for Movies and TV Shows
WITH RatingCounts AS (
	SELECT type,rating,COUNT(*) AS rating_count
	FROM netflix
	GROUP BY type,rating
	
),
RankedRatings AS (
	SELECT type, rating, rating_count, RANK() OVER (PARTITION BY type ORDER BY rating_count DESC) AS rank
	FROM RatingCounts
)
SELECT type,rating AS most_frequent_rating,rank
FROM RankedRatings;

--3. List All Movies Released in a Specific Year (e.g., 2020)
SELECT*
FROM netflix
WHERE release_year = 2020;

--4. Find the Top 5 Countries with the Most Content on Netflix
--split string to rows, eg china, us, aus to 3 row
WITH Country_count AS (
	SELECT n.title, TRIM(value) AS country
	FROM netflix AS n
	CROSS APPLY
		STRING_SPLIT(n.country,',')
) SELECT country, COUNT(*)
FROM Country_count
GROUP BY Country
ORDER BY COUNT(*) DESC;
--------------------------------
SELECT * 
FROM
(
    SELECT 
        UNNEST(STRING_TO_ARRAY(country, ',')) AS country,
        COUNT(*) AS total_content
    FROM netflix
    GROUP BY 1
) AS t1
WHERE country IS NOT NULL
ORDER BY total_content DESC
LIMIT 5;

---5. Identify the Longest Movie
SELECT * 
FROM netflix
WHERE type = 'Movie'
ORDER BY TRY_CAST(LEFT(duration,CHARINDEX(' ',duration + ' ')-1) AS INT) DESC;

---6. Find Content Added in the Last 5 Years
SELECT *
FROM netflix
WHERE  TRY_CAST(date_added AS DATE) >=DATEADD(YEAR, -5, GETDATE());

---7. Find All Movies/TV Shows by Director 'Rajiv Chilaka'
SELECT *
FROM netflix
WHERE director ='Rajiv Chilaka';
--actually no because we can see multi director, treat it like country
WITH diretor_mov AS(
SELECT n.title, TRIM(value) AS director
FROM netflix AS n
CROSS APPLY STRING_SPLIT(n.director, ',')
) SELECT title,director
	FROM diretor_mov
	WHERE director ='Rajiv Chilaka';

---8. List All TV Shows with More Than 5 Seasons
SELECT *
FROM netflix
WHERE type = 'TV Show' AND TRY_CAST(LEFT(duration,CHARINDEX(' ',duration+' ')-1) AS INT) >=5;

--9. Count the Number of Content Items in Each Genre
---break listed in
WITH cate_table AS(
	SELECT *, TRIM(value) as category
	FROM netflix AS n
	CROSS APPLY STRING_SPLIT(n.listed_in,',')
) SELECT category, COUNT(*)
FROM cate_table
GROUP BY category;
---10.Find each year and the average numbers of content release in India on netflix
WITH Sep_table AS(
	SELECT *, TRIM(value) as sep_country
	FROM netflix as n
	CROSS APPLY STRING_SPLIT(n.country,',')
) SELECT release_year,COUNT(*)
FROM Sep_table
GROUP BY release_year;


WITH Sep_table AS(
	SELECT *, TRIM(value) as sep_country
	FROM netflix as n
	CROSS APPLY STRING_SPLIT(n.country,',')
) ,YearlyCounts AS(
SELECT release_year,COUNT(*) AS yearly_count
FROM Sep_table
GROUP BY release_year) SELECT AVG(yearly_count) AS avg_yearly_count
FROM YearlyCounts;

-- 11. List All Movies that are Documentaries
SELECT *
FROM netflix 
WHERE listed_in LIKE '%Documentaries';

--12. Find All Content Without a Director
SELECT *
FROM netflix
WHERE director IS NULL;

---13. Find How Many Movies Actor 'Salman Khan' Appeared in the Last 10 Years
SELECT title,cast
FROM netflix
WHERE cast LIKE '%Salman Khan%';

--14. Find the Top 10 Actors Who Have Appeared in the Highest Number of Movies Produced in India
SELECT TRIM(value) AS actor,COUNT(*)
FROM netflix as n
CROSS APPLY STRING_SPLIT(n.cast,',')
WHERE country = 'India'
GROUP BY TRIM(value)
ORDER BY COUNT(*) DESC;

--15 Categorize Content Based on the Presence of 'Kill' and 'Violence' Keywords


SELECT
	category,
	COUNT(*)
FROM(
	SELECT *,
		CASE
			WHEN description LIKE '%kill%' OR description LIKE '%violence%' THEN 'Bad'
			ELSE 'Good'
		END AS category
	FROM netflix
	) AS categorized_content
GROUP BY category;