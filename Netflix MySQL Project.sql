-- CREATE DATABASE netflix;
USE netflix;
-- DROP TABLE IF EXISTS netflix;
-- CREATE TABLE netflix
-- (
-- 	show_id	VARCHAR(10),
-- 	type    VARCHAR(100),
-- 	title	VARCHAR(350),
-- 	director VARCHAR(570),
-- 	casts	VARCHAR(1060),
-- 	country	VARCHAR(570),
-- 	date_added	VARCHAR(57),
-- 	release_year	INT,
-- 	rating	VARCHAR(16),
-- 	duration	VARCHAR(17),
-- 	listed_in	VARCHAR(251),
-- 	description VARCHAR(552)
-- );

SELECT * FROM netflix;
-- LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/netflix_titles.csv'
-- INTO TABLE netflix
-- CHARACTER SET utf8mb4
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'  -- <-- This is the only change
-- IGNORE 1 ROWS;


-- 1. Count the number of Movies vs TV Shows
SELECT 
	type,
	COUNT(*)
FROM netflix
GROUP BY 1



-- 2. Find the most common rating for movies and TV shows

WITH RatingCounts AS (
    SELECT 
        type,
        rating,
        COUNT(*) AS rating_count
    FROM netflix
    GROUP BY type, rating
),
RankedRatings AS (
    SELECT 
        type,
        rating,
        rating_count,
        RANK() OVER (PARTITION BY type ORDER BY rating_count DESC) AS rank
    FROM RatingCounts
)
SELECT 
    type,
    rating AS most_frequent_rating
FROM RankedRatings
WHERE rank = 1;


-- 3. List all movies released in a specific year (e.g., 2020)

SELECT * 
FROM netflix
WHERE release_year = 2020


-- 4. Find the top 5 countries with the most content on Netflix

SELECT * 
FROM
(
	SELECT 
		-- country,
		UNNEST(STRING_TO_ARRAY(country, ',')) as country,
		COUNT(*) as total_content
	FROM netflix
	GROUP BY 1
)as t1
WHERE country IS NOT NULL
ORDER BY total_content DESC
LIMIT 5


-- 5. Identify the longest movie

SELECT 
	*
FROM netflix
WHERE type = 'Movie'
ORDER BY SPLIT_PART(duration, ' ', 1)::INT DESC


-- 6. Find content added in the last 5 years
SELECT
*
FROM netflix
WHERE TO_DATE(date_added, 'Month DD, YYYY') >= CURRENT_DATE - INTERVAL '5 years'


-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'!

SELECT *
FROM
(

SELECT 
	*,
	UNNEST(STRING_TO_ARRAY(director, ',')) as director_name
FROM 
netflix
)
WHERE 
	director_name = 'Rajiv Chilaka'



-- 8. List all TV shows with more than 5 seasons

SELECT *
FROM netflix
WHERE 
	TYPE = 'TV Show'
	AND
	SPLIT_PART(duration, ' ', 1)::INT > 5


-- 9. Count the number of content items in each genre

SELECT 
	UNNEST(STRING_TO_ARRAY(listed_in, ',')) as genre,
	COUNT(*) as total_content
FROM netflix
GROUP BY 1


-- 10. Find each year and the average numbers of content release by India on netflix. 
-- return top 5 year with highest avg content release !


SELECT 
	country,
	release_year,
	COUNT(show_id) as total_release,
	ROUND(
		COUNT(show_id)::numeric/
								(SELECT COUNT(show_id) FROM netflix WHERE country = 'India')::numeric * 100 
		,2
		)
		as avg_release
FROM netflix
WHERE country = 'India' 
GROUP BY country, 2
ORDER BY avg_release DESC 
LIMIT 5


-- 11. List all movies that are documentaries
SELECT * FROM netflix
WHERE listed_in LIKE '%Documentaries'



-- 12. Find all content without a director
SELECT * FROM netflix
WHERE director IS NULL


-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

SELECT * FROM netflix
WHERE 
	casts LIKE '%Salman Khan%'
	AND 
	release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10


-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.



SELECT 
	UNNEST(STRING_TO_ARRAY(casts, ',')) as actor,
	COUNT(*)
FROM netflix
WHERE country = 'India'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10

/*
Question 15:
Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
the description field. Label content containing these keywords as 'Bad' and all other 
content as 'Good'. Count how many items fall into each category.
*/


SELECT 
    category,
	TYPE,
    COUNT(*) AS content_count
FROM (
    SELECT 
		*,
        CASE 
            WHEN description ILIKE '%kill%' OR description ILIKE '%violence%' THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflix
) AS categorized_content
GROUP BY 1,2
ORDER BY 2


-- 1. What is the fundamental breakdown of our content library? Are we more of a movie platform or a TV show platform?
SELECT 
    type, 
    COUNT(show_id) AS total_count
FROM netflix
GROUP BY type;

-- 2. A competitor just announced a major deal with 'Shah Rukh Khan'. How many titles do we currently have in our library that feature him? We need to know our competitive standing.
SELECT 
    type,
    COUNT(show_id) AS title_count
FROM netflix
WHERE 
    casts LIKE '%Shah Rukh Khan%'
GROUP BY type;

-- 4. For brand safety and marketing, we need to categorize our content. Can you count how many titles are 'Kid-Friendly' (G, PG, TV-Y) vs. 'Mature' (R, NC-17, TV-MA)
SELECT 
    CASE 
        WHEN ratng IN ('G', 'PG', 'TV-Y', 'TV-Y7', 'TV-G', 'TV-PG') THEN 'Kid-Friendly'
        WHEN rating IN ('R', 'NC-17', 'TV-MA') THEN 'Mature'
        ELSE 'General/Not Rated'
    END AS audience_category,
    COUNT(*) AS count
FROM netflix
GROUP BY 
    audience_category;

-- 1. What is the fundamental breakdown of our content library? Are we more of a movie platform or a TV show platform?
SELECT 
    type, 
    COUNT(show_id) AS total_count
FROM netflix
GROUP BY type;

-- 2. We are focusing on expanding our market in India. To set a baseline, how much of our current content was produced in India?
SELECT 
    COUNT(*) AS india_content_count
FROM netflix
WHERE 
    country LIKE '%India%';
    
-- 2. Who are our most important creative partners? I need a list of the top 5 directors we have worked with the most, as we want to nurture these relationships.
SELECT 
    director,
    COUNT(show_id) AS title_count
FROM 
    netflix
WHERE 
    -- 1. Filter out all the content that has no director listed
    director IS NOT NULL AND director != ''
GROUP BY 
    director
ORDER BY 
    title_count DESC
LIMIT 5;

-- 3. Our marketing team is planning a new campaign for 'International TV Shows' in the United States. Is this a strong category for us? What are the top 5 genres we actually have in the US?

SELECT 
    listed_in AS genre,
    COUNT(show_id) AS title_count
FROM 
    netflix
WHERE 
    -- 1. Filter for content available in the US
    country LIKE '%United States%'
GROUP BY 
    listed_in
ORDER BY 
    title_count DESC
LIMIT 5;
