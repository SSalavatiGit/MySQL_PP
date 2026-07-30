SELECT *
FROM registrations;

-- The following is important, if I wanna redo the SQL codes; otherwise it would remeber registrations_En from previous sessions
DROP TABLE IF EXISTS registrations_En;
CREATE TABLE registrations_En LIKE registrations;
INSERT INTO registrations_En
SELECT * FROM registrations;

ALTER TABLE registrations_En
-- DROP COLUMN person_id, 
DROP COLUMN first_name_fa,
DROP COLUMN last_name_fa,
DROP COLUMN province_fa;

SELECT *
FROM registrations_En;

-- Sum of people each year 	-- , order by  max
SELECT `year`, COUNT(*) AS num_people
FROM registrations_En
GROUP BY `year`
-- ORDER BY num_people DESC
;

-- Count of Students each year
WITH only_students AS
(
SELECT *
FROM registrations_En
WHERE job_title = 'Student'
)
SELECT `year`, COUNT(*) AS num_students
FROM only_students
GROUP BY `year`
;

-- Job titles
SELECT DISTINCT job_title
FROM registrations_En;

-- Percentage of each job each year
SELECT `year`, COUNT(*) AS num_people,
  ROUND(COUNT(CASE WHEN job_title = 'Student' THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_students,
  ROUND(COUNT(CASE WHEN job_title = 'Researcher' THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_researcher,
  ROUND(COUNT(CASE WHEN job_title = 'Engineer' THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_engineer,
  ROUND(COUNT(CASE WHEN job_title = 'Others' THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_others
FROM registrations_En
GROUP BY `year`;

-- Percentage of gender each year
SELECT `year`, 
  ROUND(COUNT(CASE WHEN gender = 'm' THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_males,
  ROUND(COUNT(CASE WHEN gender = 'f' THEN 1 END) * 100.0 / COUNT(*), 2) AS pct_females
FROM registrations_En
GROUP BY `year`;

-- oldest man and woman
SELECT gender, MAX(age)
FROM registrations_En
GROUP BY gender;

-- oldest man and woman in each job over all times
SELECT gender, 
	MAX(CASE WHEN job_title = 'Student' THEN age END) AS max_age_students,
	MAX(CASE WHEN job_title = 'Researcher' THEN age END) AS max_age_researchers,
	MAX(CASE WHEN job_title = 'Engineer' THEN age END) AS max_age_engineers
FROM registrations_En
GROUP BY gender
;

-- oldest man and woman in each job each year
SELECT gender, `year`,
	MAX(CASE WHEN job_title = 'Student' THEN age END) AS max_age_students,
	MAX(CASE WHEN job_title = 'Researcher' THEN age END) AS max_age_researchers,
	MAX(CASE WHEN job_title = 'Engineer' THEN age END) AS max_age_engineers
FROM registrations_En
GROUP BY gender, `year`
ORDER BY `year` DESC, gender ASC
;

SELECT *
FROM registrations_En;

-- Age-group distribution each year (GROUP BY + CASE bucketing)
SELECT `year`,
  CASE
    WHEN age < 20 THEN 'Under 20'
    WHEN age BETWEEN 20 AND 29 THEN '20-29'
    WHEN age BETWEEN 30 AND 39 THEN '30-39'
    WHEN age BETWEEN 40 AND 49 THEN '40-49'
    ELSE '50+'
  END AS age_group,
  COUNT(*) AS num_people
FROM registrations_En
WHERE age IS NOT NULL
GROUP BY `year`, age_group
ORDER BY `year` DESC,
  FIELD(age_group, 'Under 20', '20-29', '30-39', '40-49', '50+');

-- Top 3 provinces by registrations, each year (RANK, top-N per group)
WITH province_counts AS (
  SELECT `year`, province_en, COUNT(*) AS num_people
  FROM registrations_En
  WHERE province_en IS NOT NULL AND province_en <> ''
  GROUP BY `year`, province_en
),
ranked_provinces AS (
  SELECT *,
    RANK() OVER (PARTITION BY `year` ORDER BY num_people DESC) AS province_rank
  FROM province_counts
)
SELECT `year`, province_en, num_people, province_rank
FROM ranked_provinces
WHERE province_rank <= 3
ORDER BY `year` DESC, province_rank;

-- Most popular course within each course_category, each year (RANK)
WITH course_counts AS (
  SELECT `year`, course_category, course, COUNT(*) AS num_registrations
  FROM registrations_En
  GROUP BY `year`, course_category, course
),
ranked_courses AS (
  SELECT *,
    RANK() OVER (PARTITION BY `year`, course_category ORDER BY num_registrations DESC) AS course_rank
  FROM course_counts
)
SELECT `year`, course_category, course, num_registrations
FROM ranked_courses
WHERE course_rank = 1
ORDER BY `year` DESC, course_category;



