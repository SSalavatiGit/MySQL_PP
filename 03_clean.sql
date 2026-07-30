-- Do we have duplicates?
WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(PARTITION BY 
first_name_en, last_name_en, age, province_en, province_id, year, course, course_category, registration_type, job_title, gender) AS row_no
FROM registrations_En
)
SELECT *
FROM duplicate_cte
WHERE row_no > 1
;

-- Yes we have! Here I validate it!
SELECT *
FROM registrations_En
WHERE first_name_en = 'Amirali' AND last_name_en = 'Kafili';

-- "deduplication"
-- 1. create a distinct table
CREATE TABLE registrations_En_nodup AS
SELECT DISTINCT *
FROM registrations_En;

-- 2. Count the number of rows before and after 
SELECT
  (SELECT COUNT(*) FROM registrations_En) AS before_count,
  (SELECT COUNT(*) FROM registrations_En_nodup) AS after_count;

-- 3. Replace the tables
DROP TABLE registrations_En;
RENAME TABLE registrations_En_nodup TO registrations_En;  

SELECT *
FROM registrations_En;
  
-- Maybe some first or last names are missing. So join first and last names
-- 1a. Is there a row which both first and last names are NULL? or empty?
SELECT *
FROM registrations_En
WHERE (first_name_en IS NULL OR first_name_en = '' OR first_name_en = ' ')
  AND (last_name_en IS NULL OR last_name_en = '' OR last_name_en = ' ');

-- 1b. Delete them
DELETE
FROM registrations_En
WHERE (first_name_en IS NULL OR first_name_en = '' OR first_name_en = ' ')
  AND (last_name_en IS NULL OR last_name_en = '' OR last_name_en = ' ');

-- 2. Now concat first and last names
ALTER TABLE registrations_En ADD COLUMN full_name VARCHAR(200);
ALTER TABLE registrations_En MODIFY COLUMN full_name VARCHAR(200) FIRST; -- or after for e.g. age : AFTER gender

UPDATE registrations_En
SET full_name = CONCAT(TRIM(first_name_en), ' ', TRIM(last_name_en));

-- 3. Remove first and last name columns
ALTER TABLE registrations_En
  DROP COLUMN first_name_en,
  DROP COLUMN last_name_en;

-- 4. Bring full name as the first column
ALTER TABLE registrations_En
MODIFY COLUMN full_name VARCHAR(200) FIRST;

SELECT *
FROM registrations_En;

-- See all NULLs
SELECT *
FROM registrations_En
WHERE age IS NULL
   OR province_en IS NULL OR TRIM(province_en) = ''
   OR province_id IS NULL
   OR `year` IS NULL
   OR course IS NULL OR TRIM(course) = ''
   OR course_category IS NULL OR TRIM(course_category) = ''
   OR registration_type IS NULL OR TRIM(registration_type) = ''
   OR job_title IS NULL OR TRIM(job_title) = ''
   OR gender IS NULL OR TRIM(gender) = ''
   OR full_name IS NULL OR TRIM(full_name) = '';

-- Apply new ID for each people
ALTER TABLE registrations_En
DROP COLUMN person_id; 
ALTER TABLE registrations_En
ADD COLUMN people_id INT AUTO_INCREMENT PRIMARY KEY;
ALTER TABLE registrations_En
MODIFY COLUMN people_id INT FIRST;

SELECT *
FROM registrations_En;











