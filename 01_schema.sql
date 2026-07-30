-- SHOW GLOBAL VARIABLES LIKE 'local_infile';
-- SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;

-- Generate the table
DROP TABLE IF EXISTS registrations;
CREATE TABLE registrations (
  person_id         INT NOT NULL,
  first_name_fa     VARCHAR(100),
  first_name_en     VARCHAR(100),
  last_name_fa      VARCHAR(100),
  last_name_en      VARCHAR(100),
  age               TINYINT UNSIGNED,
  province_fa       VARCHAR(100),
  province_en       VARCHAR(100),
  province_id       INT,
  year              SMALLINT,
  course            VARCHAR(200),
  course_category   VARCHAR(100),
  registration_type VARCHAR(30),
  job_title         VARCHAR(30),
  gender            CHAR(1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
