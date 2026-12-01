CREATE SCHEMA IF NOT EXISTS bronze;

DROP TABLE IF EXISTS bronze.users            CASCADE;
DROP TABLE IF EXISTS bronze.occupations      CASCADE;
DROP TABLE IF EXISTS bronze.education_levels CASCADE;
DROP TABLE IF EXISTS bronze.books            CASCADE;
DROP TABLE IF EXISTS bronze.ratings          CASCADE;

CREATE TABLE bronze.occupations (
    occupation_id   TEXT,
    name            TEXT
);

CREATE TABLE bronze.education_levels (
    education_id    TEXT,
    name            TEXT
);

CREATE TABLE bronze.users (
    user_id         TEXT,
    f_name          TEXT,
    l_name          TEXT,
    age             TEXT,
    gender          TEXT,
    occupation_id   TEXT,
    education_id    TEXT
);

CREATE TABLE bronze.books (
    isbn            TEXT,
    title           TEXT,
    author          TEXT,
    release_year    TEXT,
    publisher       TEXT
);

CREATE TABLE bronze.ratings (
    isbn            TEXT,
    user_id         TEXT,
    rating          TEXT,
    rated_at        TEXT
);

-- Načítanie CSV (\copy beží na strane klienta psql, cesty sú relatívne)
\copy bronze.occupations      FROM 'ingestion/data/occupations.csv'      WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.education_levels FROM 'ingestion/data/education_levels.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.users            FROM 'ingestion/data/users.csv'            WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.books            FROM 'ingestion/data/books.csv'            WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')
\copy bronze.ratings          FROM 'ingestion/data/ratings.csv'          WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8')

SELECT 'occupations' AS tabulka, COUNT(*) FROM bronze.occupations
UNION ALL SELECT 'education_levels', COUNT(*) FROM bronze.education_levels
UNION ALL SELECT 'users',            COUNT(*) FROM bronze.users
UNION ALL SELECT 'books',            COUNT(*) FROM bronze.books
UNION ALL SELECT 'ratings',          COUNT(*) FROM bronze.ratings;
