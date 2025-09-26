select top 5 * from mentor;

-- Q1. List All Distinct Users and Their Stats
-- Description: Return the user name, total submissions, and total points earned by each user.
-- Expected Output: A list of users with their submission count and total points.
SELECT user_id,username, SUM(points) as tot_pts, COUNT(*) as tot_subs
FROM mentor
GROUP BY user_id,username;


-- Q2. Calculate the Daily Average Points for Each User
-- Description: For each day, calculate the average points earned by each user.
-- Expected Output: A report showing the average points per user for each day.
WITH mentor_date as (SELECT *,try_cast(LEFT(submitted_at ,CHARINDEX(' ',submitted_at)-1) as date) as sub_date
FROM mentor
) , mentor_summary as(SELECT user_id,username,SUM(points) as tot_pts,COUNT(distinct sub_date) AS num_of_day
FROM mentor_date
GROUP BY user_id, username)
SELECT *, tot_pts / num_of_day as daily_pts
from mentor_summary


-- Q3. Find the Top 3 Users with the Most Correct Submissions for Each Day
-- Description: Identify the top 3 users with the most correct submissions for each day.
-- Expected Output: A list of users and their correct submissions, ranked daily.

ALTER TABLE mentor
ADD sub_date DATE;
UPDATE mentor 
SET sub_date = try_cast(LEFT(submitted_at ,CHARINDEX(' ',submitted_at+' ')-1) as date);

select top 5 * from mentor

with mentor_corr as (SELECT *, 
	CASE 
	WHEN points >=0 THEN 'positive'
		ELSE 'negative'
	END AS correctness
FROM mentor
) SELECT user_id, sub_date,
	COUNT (CASE WHEN correctness ='positive' THEN 1 END) as positive_count,
	COUNT(CASE WHEN correctness = 'negative' THEN 1 END ) as negative_count,
	COUNT (*) as tot_sub
FROM mentor_corr
GROUP BY user_id, sub_date
ORDER BY positive_count desc;

-- Q4. Find the Top 5 Users with the Highest Number of Incorrect Submissions
-- Description: Identify the top 5 users with the highest number of incorrect submissions.
-- Expected Output: A list of users with the count of incorrect submissions.
with mentor_corr as (SELECT *, 
	CASE 
	WHEN points >=0 THEN 'positive'
		ELSE 'negative'
	END AS correctness
FROM mentor
) ,mentor_cnt as (SELECT user_id, sub_date,
	COUNT (CASE WHEN correctness ='positive' THEN 1 END) as positive_count,
	COUNT(CASE WHEN correctness = 'negative' THEN 1 END ) as negative_count,
	COUNT (*) as tot_sub
FROM mentor_corr
GROUP BY user_id, sub_date)
SELECT * FROM mentor_cnt
ORDER BY negative_count desc;

-- Q5. Find the Top 10 Performers for Each Week
-- Description: Identify the top 10 users with the highest total points earned each week.
-- Expected Output: A report showing the top 10 users ranked by total points per week.
WITH sum_table as (
select user_id, username, YEAR(sub_date) as year,DATEPART(WEEK, sub_date) as week,SUM(points) as tot_pts
from mentor
GROUP BY user_id, username, YEAR(sub_date),DATEPART(WEEK, sub_date)
) , mentor_rk as (
SELECT * ,RANK() OVER(partition by year,week ORDER BY tot_pts DESC) as rank
FROM sum_table)
SELECT *
FROM mentor_rk
WHERE rank<=10;