CREATE SCHEMA IF NOT EXISTS gold;

DROP TABLE IF EXISTS gold.fact_order             CASCADE;
DROP TABLE IF EXISTS gold.dim_date               CASCADE;
DROP TABLE IF EXISTS gold.sdim_day               CASCADE;
DROP TABLE IF EXISTS gold.sdim_month             CASCADE;
DROP TABLE IF EXISTS gold.sdim_quarter           CASCADE;
DROP TABLE IF EXISTS gold.dim_product            CASCADE;
DROP TABLE IF EXISTS gold.sdim_category          CASCADE;
DROP TABLE IF EXISTS gold.sdim_supplier_city     CASCADE;
DROP TABLE IF EXISTS gold.sdim_supplier_country  CASCADE;
DROP TABLE IF EXISTS gold.sdim_supplier_adress   CASCADE;
DROP TABLE IF EXISTS gold.dim_customers          CASCADE;
DROP TABLE IF EXISTS gold.sdim_city              CASCADE;
DROP TABLE IF EXISTS gold.sdim_country           CASCADE;
DROP TABLE IF EXISTS gold.sdim_adress            CASCADE;
DROP TABLE IF EXISTS gold.dim_shippers           CASCADE;
DROP TABLE IF EXISTS gold.dim_employee           CASCADE;

-- ---------- Dátum ----------
CREATE TABLE gold.sdim_day (
    day_id       INT PRIMARY KEY,
    day          VARCHAR(45),
    day_of_week  VARCHAR(45)
);

CREATE TABLE gold.sdim_month (
    month_id     INT PRIMARY KEY,
    month        VARCHAR(45),
    month_name   VARCHAR(45)
);

CREATE TABLE gold.sdim_quarter (
    quarter_id    INT PRIMARY KEY,
    quarter       VARCHAR(45),
    quarter_label VARCHAR(45)
);

CREATE TABLE gold.dim_date (
    date_id  INT PRIMARY KEY,
    week     VARCHAR(45),
    year     VARCHAR(45),
    day      INT REFERENCES gold.sdim_day (day_id),
    month    INT REFERENCES gold.sdim_month (month_id),
    quarter  INT REFERENCES gold.sdim_quarter (quarter_id)
);

-- ---------- Produkt ----------
CREATE TABLE gold.sdim_category (
    category_id    INT PRIMARY KEY,
    category_name  VARCHAR(45)
);

CREATE TABLE gold.sdim_supplier_city (
    supplier_id  INT PRIMARY KEY,
    city_name    VARCHAR(45)
);

CREATE TABLE gold.sdim_supplier_country (
    supplier_id   INT PRIMARY KEY,
    country_name  VARCHAR(15)
);

CREATE TABLE gold.sdim_supplier_adress (
    supplier_id  INT PRIMARY KEY,
    address      VARCHAR(60)
);

CREATE TABLE gold.dim_product (
    product_id                   INT PRIMARY KEY,
    product_name                 VARCHAR(45),
    product_unit                 VARCHAR(25),
    sdim_category_category_id    INT REFERENCES gold.sdim_category (category_id),
    sdim_suppliers_suppliers_id  INT,
    sdim_adress_supplier_id      INT REFERENCES gold.sdim_supplier_adress (supplier_id),
    sdim_country_supplier_id     INT REFERENCES gold.sdim_supplier_country (supplier_id),
    sdim_city_supplier_id        INT REFERENCES gold.sdim_supplier_city (supplier_id)
);

-- ---------- Zákazník ----------
CREATE TABLE gold.sdim_city (
    city_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_name  VARCHAR(45)
);

CREATE TABLE gold.sdim_country (
    country_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_name  VARCHAR(15)
);

CREATE TABLE gold.sdim_adress (
    adress_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address    VARCHAR(60)
);

CREATE TABLE gold.dim_customers (
    customers_id             INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_code            CHAR(5) UNIQUE,
    customer_name            VARCHAR(45),
    sdim_country_country_id  INT REFERENCES gold.sdim_country (country_id),
    sdim_adress_adress_id    INT REFERENCES gold.sdim_adress (adress_id),
    sdim_city_city_id        INT REFERENCES gold.sdim_city (city_id)
);

-- ---------- Prepravca, zamestnanec ----------
CREATE TABLE gold.dim_shippers (
    shippers_id   INT PRIMARY KEY,
    shipper_name  VARCHAR(45)
);

CREATE TABLE gold.dim_employee (
    employee_id  INT PRIMARY KEY,
    first_name   VARCHAR(45),
    last_name    VARCHAR(45)
);

-- ---------- Fakt ----------
CREATE TABLE gold.fact_order (
    order_id                    INT,
    quantity                    INT,
    product_price               DECIMAL(10,2),
    dim_date_date_id            INT REFERENCES gold.dim_date (date_id),
    dim_product_product_id      INT REFERENCES gold.dim_product (product_id),
    dim_shippers_shippers_id    INT REFERENCES gold.dim_shippers (shippers_id),
    dim_employee_employee_id    INT REFERENCES gold.dim_employee (employee_id),
    dim_customers_customers_id  INT REFERENCES gold.dim_customers (customers_id),
    PRIMARY KEY (order_id, dim_product_product_id)
);

-- NAPLNENIE ZO SILVER VRSTVY
INSERT INTO gold.sdim_day (day_id, day, day_of_week)
SELECT EXTRACT(ISODOW FROM d)::INT, TRIM(TO_CHAR(d, 'Day')), TO_CHAR(d, 'Dy')
FROM generate_series(DATE '2024-01-01', DATE '2024-01-07', INTERVAL '1 day') AS g(d);

INSERT INTO gold.sdim_month (month_id, month, month_name)
SELECT m, LPAD(m::TEXT, 2, '0'), TRIM(TO_CHAR(MAKE_DATE(2000, m, 1), 'Month'))
FROM generate_series(1, 12) AS g(m);

INSERT INTO gold.sdim_quarter (quarter_id, quarter, quarter_label)
SELECT q, 'Q' || q,
       'Q' || q || ' (' || TO_CHAR(MAKE_DATE(2000, q*3-2, 1), 'Mon')
                || '-' || TO_CHAR(MAKE_DATE(2000, q*3, 1), 'Mon') || ')'
FROM generate_series(1, 4) AS g(q);

INSERT INTO gold.dim_date (date_id, week, year, day, month, quarter)
SELECT date_id, week, year, day_id, month_id, quarter_id
FROM silver.stg_order_dates;

INSERT INTO gold.sdim_category (category_id, category_name)
SELECT category_id, category_name FROM silver.stg_categories;

INSERT INTO gold.sdim_supplier_city (supplier_id, city_name)
SELECT supplier_id, city FROM silver.stg_suppliers;

INSERT INTO gold.sdim_supplier_country (supplier_id, country_name)
SELECT supplier_id, country FROM silver.stg_suppliers;

INSERT INTO gold.sdim_supplier_adress (supplier_id, address)
SELECT supplier_id, address FROM silver.stg_suppliers;

INSERT INTO gold.dim_product (
    product_id, product_name, product_unit,
    sdim_category_category_id, sdim_suppliers_suppliers_id,
    sdim_adress_supplier_id, sdim_country_supplier_id, sdim_city_supplier_id
)
SELECT product_id, product_name, product_unit,
       category_id, supplier_id,
       supplier_id, supplier_id, supplier_id
FROM silver.stg_products;

INSERT INTO gold.sdim_city (city_name)
SELECT DISTINCT city FROM silver.stg_customers WHERE city IS NOT NULL ORDER BY city;

INSERT INTO gold.sdim_country (country_name)
SELECT DISTINCT country FROM silver.stg_customers WHERE country IS NOT NULL ORDER BY country;

INSERT INTO gold.sdim_adress (address)
SELECT DISTINCT address FROM silver.stg_customers WHERE address IS NOT NULL ORDER BY address;

INSERT INTO gold.dim_customers (
    customer_code, customer_name,
    sdim_country_country_id, sdim_adress_adress_id, sdim_city_city_id
)
SELECT c.customer_code, c.customer_name, co.country_id, a.adress_id, ci.city_id
FROM silver.stg_customers c
LEFT JOIN gold.sdim_country co ON co.country_name = c.country
LEFT JOIN gold.sdim_adress  a  ON a.address       = c.address
LEFT JOIN gold.sdim_city    ci ON ci.city_name    = c.city
ORDER BY c.customer_code;

INSERT INTO gold.dim_shippers (shippers_id, shipper_name)
SELECT shipper_id, shipper_name FROM silver.stg_shippers;

INSERT INTO gold.dim_employee (employee_id, first_name, last_name)
SELECT employee_id, first_name, last_name FROM silver.stg_employees;

INSERT INTO gold.fact_order (
    order_id, quantity, product_price,
    dim_date_date_id, dim_product_product_id, dim_shippers_shippers_id,
    dim_employee_employee_id, dim_customers_customers_id
)
SELECT
    od.order_id,
    od.quantity,
    od.unit_price,
    TO_CHAR(o.order_date, 'YYYYMMDD')::INT,
    od.product_id,
    o.shipper_id,
    o.employee_id,
    dc.customers_id
FROM silver.stg_order_details od
JOIN silver.stg_orders       o  ON o.order_id       = od.order_id
LEFT JOIN gold.dim_customers dc ON dc.customer_code = o.customer_code;

SELECT 'dim_date' AS tabulka, COUNT(*) FROM gold.dim_date
UNION ALL SELECT 'dim_product',   COUNT(*) FROM gold.dim_product
UNION ALL SELECT 'dim_customers', COUNT(*) FROM gold.dim_customers
UNION ALL SELECT 'dim_shippers',  COUNT(*) FROM gold.dim_shippers
UNION ALL SELECT 'dim_employee',  COUNT(*) FROM gold.dim_employee
UNION ALL SELECT 'fact_order',    COUNT(*) FROM gold.fact_order;