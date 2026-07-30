-- Populate
LOAD DATA LOCAL INFILE 'C:/Users/au776119/OneDrive - Aarhus universitet/Desktop/MySQL/course_registrations.csv'
   INTO TABLE registrations
   CHARACTER SET utf8mb4
   FIELDS TERMINATED BY ','
   ENCLOSED BY '"'
   LINES TERMINATED BY '\n'
   IGNORE 1 ROWS
   (person_id, first_name_fa, first_name_en, last_name_fa, last_name_en, @age,
    province_fa, province_en, @province_id, @year, course, course_category,
    registration_type, job_title, gender)
   SET
     age = NULLIF(@age, ''),
     province_id = NULLIF(@province_id, ''),
     year = NULLIF(@year, '');
     
SELECT *
FROM registrations;