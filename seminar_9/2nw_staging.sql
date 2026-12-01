CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE VIEW silver.stg_categories AS
SELECT category_id, TRIM(category_name) AS category_name
FROM bronze.categories;

CREATE OR REPLACE VIEW silver.stg_customers AS
SELECT
    customer_id        AS customer_code,
    TRIM(company_name) AS customer_name,
    TRIM(address)      AS address,
    TRIM(city)         AS city,
    TRIM(country)      AS country
FROM bronze.customers;

CREATE OR REPLACE VIEW silver.stg_employees AS
SELECT employee_id, TRIM(first_name) AS first_name, TRIM(last_name) AS last_name
FROM bronze.employees;

CREATE OR REPLACE VIEW silver.stg_suppliers AS
SELECT
    supplier_id,
    TRIM(company_name) AS supplier_name,
    TRIM(address)      AS address,
    TRIM(city)         AS city,
    TRIM(country)      AS country
FROM bronze.suppliers;

CREATE OR REPLACE VIEW silver.stg_shippers AS
SELECT shipper_id, TRIM(company_name) AS shipper_name
FROM bronze.shippers;

CREATE OR REPLACE VIEW silver.stg_products AS
SELECT
    product_id,
    TRIM(product_name)      AS product_name,
    TRIM(quantity_per_unit) AS product_unit,
    unit_price,
    supplier_id,
    category_id
FROM bronze.products;

CREATE OR REPLACE VIEW silver.stg_orders AS
SELECT
    order_id,
    customer_id AS customer_code,
    employee_id,
    ship_via    AS shipper_id,
    order_date
FROM bronze.orders;

CREATE OR REPLACE VIEW silver.stg_order_details AS
SELECT order_id, product_id, unit_price, quantity, discount
FROM bronze.order_details;

CREATE OR REPLACE VIEW silver.stg_order_dates AS
SELECT DISTINCT
    order_date,
    TO_CHAR(order_date, 'YYYYMMDD')::INT  AS date_id,
    EXTRACT(ISODOW  FROM order_date)::INT AS day_id,
    EXTRACT(MONTH   FROM order_date)::INT AS month_id,
    EXTRACT(QUARTER FROM order_date)::INT AS quarter_id,
    TO_CHAR(order_date, 'IW')             AS week,
    TO_CHAR(order_date, 'YYYY')           AS year
FROM bronze.orders
WHERE order_date IS NOT NULL;