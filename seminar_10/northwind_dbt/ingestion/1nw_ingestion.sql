-- =====================================================================
-- 1nw_ingestion.sql  |  BRONZE vrstva  |  ELT Northwind (DBT)
-- Spusti v pgAdmin nad databázou northwind_dbt PRED príkazom dbt run.
-- =====================================================================
-- Databázu vytvor raz (pripojený k DB "postgres"):
--   CREATE DATABASE northwind_dbt;

CREATE SCHEMA IF NOT EXISTS bronze;

-- ---------------------------------------------------------------------
-- Tabuľky (poradie stĺpcov = poradie stĺpcov v CSV)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS bronze.categories    CASCADE;
DROP TABLE IF EXISTS bronze.customers     CASCADE;
DROP TABLE IF EXISTS bronze.employees     CASCADE;
DROP TABLE IF EXISTS bronze.suppliers     CASCADE;
DROP TABLE IF EXISTS bronze.shippers      CASCADE;
DROP TABLE IF EXISTS bronze.products      CASCADE;
DROP TABLE IF EXISTS bronze.orders        CASCADE;
DROP TABLE IF EXISTS bronze.order_details CASCADE;

CREATE TABLE bronze.categories (
    category_id     INTEGER,
    category_name   VARCHAR(15),
    description     TEXT,
    picture         TEXT            -- hex reťazec obrázka (0x...)
);

CREATE TABLE bronze.customers (
    customer_id     CHAR(5),        -- textový kľúč, napr. ALFKI
    company_name    VARCHAR(40),
    contact_name    VARCHAR(30),
    contact_title   VARCHAR(30),
    address         VARCHAR(60),
    city            VARCHAR(20),     -- rezerva pre chybné riadky v CSV
    region          VARCHAR(15),
    postal_code     VARCHAR(10),
    country         VARCHAR(15),
    phone           VARCHAR(24),
    fax             VARCHAR(24)
);

CREATE TABLE bronze.employees (
    employee_id       INTEGER,
    last_name         VARCHAR(20),
    first_name        VARCHAR(10),
    title             VARCHAR(30),
    title_of_courtesy VARCHAR(25),
    birth_date        DATE,
    hire_date         DATE,
    address           VARCHAR(60),
    city              VARCHAR(15),
    region            VARCHAR(15),
    postal_code       VARCHAR(10),
    country           VARCHAR(15),
    home_phone        VARCHAR(24),
    extension         VARCHAR(4),
    photo             TEXT,
    notes             TEXT,
    reports_to        INTEGER,
    photo_path        VARCHAR(255)
);

CREATE TABLE bronze.suppliers (
    supplier_id     INTEGER,
    company_name    VARCHAR(40),
    contact_name    VARCHAR(30),
    contact_title   VARCHAR(30),
    address         VARCHAR(60),
    city            VARCHAR(15),
    region          VARCHAR(15),
    postal_code     VARCHAR(10),
    country         VARCHAR(15),
    phone           VARCHAR(24),
    fax             VARCHAR(24),
    home_page       TEXT
);

CREATE TABLE bronze.shippers (
    shipper_id      INTEGER,
    company_name    VARCHAR(40),
    phone           VARCHAR(24)
);

CREATE TABLE bronze.products (
    product_id        INTEGER,
    product_name      VARCHAR(40),
    supplier_id       INTEGER,
    category_id       INTEGER,
    quantity_per_unit VARCHAR(20),
    unit_price        NUMERIC(10,2),
    units_in_stock    SMALLINT,
    units_on_order    SMALLINT,
    reorder_level     SMALLINT,
    discontinued      BOOLEAN        -- v CSV 0/1
);

CREATE TABLE bronze.orders (
    order_id          INTEGER,
    customer_id       CHAR(5),
    employee_id       INTEGER,
    order_date        DATE,          -- v CSV "1996-07-04 00:00:00.000"
    required_date     DATE,
    shipped_date      DATE,
    ship_via          INTEGER,       -- = shipper_id
    freight           NUMERIC(10,2),
    ship_name         VARCHAR(40),
    ship_address      VARCHAR(60),
    ship_city         VARCHAR(15),
    ship_region       VARCHAR(15),
    ship_postal_code  VARCHAR(10),
    ship_country      VARCHAR(15)
);

CREATE TABLE bronze.order_details (
    order_id        INTEGER,
    product_id      INTEGER,
    unit_price      NUMERIC(10,2),
    quantity        SMALLINT,
    discount        NUMERIC(4,2)
);

-- ---------------------------------------------------------------------
-- Import CSV príkazom COPY
-- !!! Uprav cestu C:/cesta/k/... na skutočnú cestu k priečinku ingestion/data.
--     (COPY číta súbor na strane DB servera; na Windows musí mať PostgreSQL
--     prístup k priečinku, inak použi v psql \copy alebo pgAdmin Import/Export.)
--     V psql sa dá namiesto COPY použiť \copy s rovnakými parametrami.
-- Prázdne hodnoty sú v CSV zapísané ako text NULL -> NULL 'NULL'.
-- ---------------------------------------------------------------------
COPY bronze.categories    FROM 'C:/cesta/k/northwind_dbt/ingestion/data/categories.csv'    WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');
COPY bronze.customers     FROM 'C:/cesta/k/northwind_dbt/ingestion/data/customers.csv'     WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');
COPY bronze.employees     FROM 'C:/cesta/k/northwind_dbt/ingestion/data/employees.csv'     WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');
COPY bronze.suppliers     FROM 'C:/cesta/k/northwind_dbt/ingestion/data/suppliers.csv'     WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');
COPY bronze.shippers      FROM 'C:/cesta/k/northwind_dbt/ingestion/data/shippers.csv'      WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');
COPY bronze.products      FROM 'C:/cesta/k/northwind_dbt/ingestion/data/products.csv'      WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');
COPY bronze.orders        FROM 'C:/cesta/k/northwind_dbt/ingestion/data/orders.csv'        WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');
COPY bronze.order_details FROM 'C:/cesta/k/northwind_dbt/ingestion/data/order_details.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL 'NULL', ENCODING 'UTF8');

-- Kontrola počtu riadkov
SELECT 'categories' AS tabulka, COUNT(*) FROM bronze.categories
UNION ALL SELECT 'customers',     COUNT(*) FROM bronze.customers
UNION ALL SELECT 'employees',     COUNT(*) FROM bronze.employees
UNION ALL SELECT 'suppliers',     COUNT(*) FROM bronze.suppliers
UNION ALL SELECT 'shippers',      COUNT(*) FROM bronze.shippers
UNION ALL SELECT 'products',      COUNT(*) FROM bronze.products
UNION ALL SELECT 'orders',        COUNT(*) FROM bronze.orders
UNION ALL SELECT 'order_details', COUNT(*) FROM bronze.order_details;
