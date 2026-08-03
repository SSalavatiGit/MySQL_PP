# Course Registrations: SQL Queries

Cleaning and analysis of real course-registration data from Pars Pajouhaan, where I headed the Mechanical Engineering Department.

## Background

Cleaning and analysis of real course-registration data from
[Pars Pajouhaan](https://parspajouhaan.com/), a consultancy and training
company, where I headed the Mechanical Engineering Department.

## Dataset

Registration records for training courses (2015–2021): name, age, gender,
province, year, course, course category, registration type, job title.

`course_registrations_sample.csv` in this repo is not the full dataset —
it's the first 500 rows only, included so the structure and shape of the
data is clear. The scripts were run against the complete file (~9,000
rows), which isn't included here.

The raw data has the usual messiness: duplicate registrations, some blank
names, a handful of garbled names, and some missing age/province/year
values.

## Files

- [01_schema.sql](01_schema.sql) — creates the `registrations` table
- [02_load_data.sql](02_load_data.sql) — loads the CSV with `LOAD DATA LOCAL INFILE`
- [03_clean.sql](03_clean.sql) — dedup, null handling, builds `full_name`, adds a proper primary key
- [04_queries_onClean.sql](04_queries_onClean.sql) — analysis queries
- `course_registrations_sample.csv` — first 500 rows, for reference only

## Running it

Needs MySQL 8.0+ (uses `ROW_NUMBER()` / `RANK()`).

1. `SET GLOBAL local_infile = 1;`
2. Run in order: `01_schema.sql`, `02_load_data.sql`, `03_clean.sql`, `04_queries_onClean.sql`
3. Update the file path in `02_load_data.sql` to match where you put the CSV
   (note: `course_registrations_sample.csv` only has 500 rows — swap in the
   full file to reproduce the actual analysis).

## Notes on cleaning

- Dedup is done by `ROW_NUMBER()` partitioned over all the business columns,
  keeping one row per partition. This means two different people with the
  same name/age/province/course/year would get merged as if they were
  duplicates — not an issue in this dataset, but worth knowing if you reuse
  the approach elsewhere.
- Rows with both first and last name blank were dropped, the rest got
  merged into `full_name`.
- Replaced the original `person_id` with a clean auto-increment
  `people_id` primary key.

## Queries

Registrations/students per year, job-title and gender split per year, age
buckets per year, oldest registrant by gender and job title, top 3
provinces by registrations per year, most registered course per category
per year.
