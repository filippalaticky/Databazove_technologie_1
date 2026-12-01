-- 1_ingestion.sql  |  BRONZE vrstva  |  MovieLens

CREATE SCHEMA IF NOT EXISTS bronze;

DROP TABLE IF EXISTS bronze.age_group     CASCADE;
DROP TABLE IF EXISTS bronze.occupations   CASCADE;
DROP TABLE IF EXISTS bronze.users         CASCADE;
DROP TABLE IF EXISTS bronze.genres        CASCADE;
DROP TABLE IF EXISTS bronze.movies        CASCADE;
DROP TABLE IF EXISTS bronze.genres_movies CASCADE;
DROP TABLE IF EXISTS bronze.ratings       CASCADE;

CREATE TABLE bronze.age_group     (id INT, name VARCHAR(45));
CREATE TABLE bronze.occupations   (id INT, name VARCHAR(255));
CREATE TABLE bronze.users         (id INT, age INT, gender CHAR(1), occupation_id INT, zip_code VARCHAR(255));
CREATE TABLE bronze.genres        (id INT, name VARCHAR(255));
CREATE TABLE bronze.movies        (id INT, title VARCHAR(255), release_year CHAR(4));
CREATE TABLE bronze.genres_movies (id INT, movie_id INT, genre_id INT);
CREATE TABLE bronze.ratings       (id INT, user_id INT, movie_id INT, rating INT, rated_at TIMESTAMP);

\copy bronze.age_group     FROM 'ingestion/data/age_group.csv'     WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bronze.occupations   FROM 'ingestion/data/occupations.csv'   WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bronze.users         FROM 'ingestion/data/users.csv'         WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bronze.genres        FROM 'ingestion/data/genres.csv'        WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bronze.movies        FROM 'ingestion/data/movies.csv'        WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bronze.genres_movies FROM 'ingestion/data/genres_movies.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy bronze.ratings       FROM 'ingestion/data/ratings.csv'       WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

SELECT 'age_group' AS tabulka, COUNT(*) FROM bronze.age_group
UNION ALL SELECT 'occupations',   COUNT(*) FROM bronze.occupations
UNION ALL SELECT 'users',         COUNT(*) FROM bronze.users
UNION ALL SELECT 'genres',        COUNT(*) FROM bronze.genres
UNION ALL SELECT 'movies',        COUNT(*) FROM bronze.movies
UNION ALL SELECT 'genres_movies', COUNT(*) FROM bronze.genres_movies
UNION ALL SELECT 'ratings',       COUNT(*) FROM bronze.ratings;
