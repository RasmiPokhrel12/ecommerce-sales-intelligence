-- ==========================================================
-- DATA WAREHOUSE: STAR SCHEMA DESIGN (DIM & FACT TABLES)
-- ==========================================================

-- 1. DIMENSION TABLE: Customers
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_customers;
CREATE TABLE dim_customers AS
SELECT DISTINCT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix AS zip_code,
    customer_city AS city,
    customer_state AS state
FROM customers;
ALTER TABLE dim_customers ADD PRIMARY KEY (customer_id);

-- 2. DIMENSION TABLE: Products
DROP TABLE IF EXISTS dim_products;
CREATE TABLE dim_products AS
SELECT DISTINCT
    product_id,
    product_category_name_english AS category_name,
    product_weight_g AS weight_g,
    product_length_cm AS length_cm,
    product_height_cm AS height_cm,
    product_width_cm AS width_cm
FROM products;
ALTER TABLE dim_products ADD PRIMARY KEY (product_id);

-- 3. DIMENSION TABLE: Date (Calendar attributes for fast time analysis)
DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date AS
SELECT DISTINCT
    order_purchase_timestamp::DATE AS date_key,
    EXTRACT(YEAR FROM order_purchase_timestamp)::INT AS year,
    EXTRACT(QUARTER FROM order_purchase_timestamp)::INT AS quarter,
    EXTRACT(MONTH FROM order_purchase_timestamp)::INT AS month,
    TO_CHAR(order_purchase_timestamp, 'Month') AS month_name,
    EXTRACT(DAY FROM order_purchase_timestamp)::INT AS day,
    EXTRACT(DOW FROM order_purchase_timestamp)::INT AS day_of_week,
    CASE WHEN EXTRACT(DOW FROM order_purchase_timestamp) IN (0, 6) THEN TRUE ELSE FALSE END AS is_weekend
FROM orders
WHERE order_purchase_timestamp IS NOT NULL;
ALTER TABLE dim_date ADD PRIMARY KEY (date_key);

-- 4. FACT TABLE: Sales (Central table combining metrics & dimension keys)
CREATE TABLE fact_sales AS
SELECT 
    oi.order_id,
    oi.order_item_id,
    o.customer_id,
    oi.product_id,
    oi.seller_id,
    o.order_purchase_timestamp::DATE AS date_key,
    o.order_status,
    oi.price AS item_price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value,
    EXTRACT(DAY FROM (o.order_delivered_customer_date - o.order_purchase_timestamp))::INT AS actual_delivery_days,
    CASE 
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 
        ELSE 0 
    END AS is_late_delivery
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id;

-- Add Composite Primary Key & Foreign Keys to Fact Table
ALTER TABLE fact_sales ADD PRIMARY KEY (order_id, order_item_id);
ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_customer FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id);
ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_product FOREIGN KEY (product_id) REFERENCES dim_products(product_id);
ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_date FOREIGN KEY (date_key) REFERENCES dim_date(date_key);
