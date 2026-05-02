--DROP THE DATABASE IF EXISTS//
DROP DATABASE IF EXISTS olist_ecommerce;
--Creating a database
CREATE DATABASE olist_ecommerce;
--creating table 

-- 1. Create the Customers Table
DROP TABLE IF EXISTS customers;
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY, -- The unique key for each order-customer link [1]
    customer_unique_id VARCHAR(50),      -- The actual unique ID of a person [1]
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state CHAR(2)               -- E.g., 'SP', 'RJ' [1]
);
SELECT * FROM customers;

-- 2. Create the Orders Table
CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
SELECT * FROM orders;

-- 3. Create the Order Items Table
CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price DECIMAL(10, 2),
    freight_value DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
SELECT * FROM order_items;

--Importing the csv files 
-- 1. customer
COPY customers(customer_id,customer_unique_id,customer_zip_code_prefix,customer_city,customer_state)
FROM 'C:\Users\Tasmiya Kausar\Downloads\temp\olist_customers_dataset.csv'
CSV HEADER; 


--2.orders
COPY orders(order_id,customer_id,order_status,order_purchase_timestamp,order_approved_at,order_delivered_carrier_date,order_delivered_customer_date,order_estimated_delivery_date)
FROM 'C:\Users\Tasmiya Kausar\Downloads\temp\olist_orders_dataset.csv'
WITH (FORMAT CSV, HEADER, NULL 'NA');

-- 3. order_items
COPY order_items(
    order_id, 
    order_item_id, 
    product_id, 
    seller_id, 
    shipping_limit_date, 
    price, 
    freight_value
)
FROM 'C:\Users\Tasmiya Kausar\Downloads\temp\olist_order_items_dataset.csv'
WITH (FORMAT CSV, HEADER, NULL 'NA');

--Data Cleaning and Validation
---- Standardize city names to proper capitalization
UPDATE customers 
SET customer_city = INITCAP(customer_city);

SELECT * FROM customers;

--SQL Command to find mismatched IDs:
SELECT 
    o.order_id, 
    o.customer_id AS orphaned_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

--Check for Duplicate Primary Keys (customer_id)
SELECT 
    customer_id, 
    COUNT(*) as appearance_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

--Analyze Customer Behavior (customer_unique_id)
--SQL Command to find customers with multiple entries:
SELECT 
    customer_unique_id, 
    COUNT(customer_id) AS total_orders,
    COUNT(DISTINCT customer_city) AS unique_cities_listed
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(customer_id) > 1;

select*from customers;


/*Rank the top 10 cities by the number of unique customers.*/
SELECT 
    customer_city, 
    COUNT(DISTINCT customer_unique_id) AS total_unique_customers
FROM customers
GROUP BY customer_city
ORDER BY total_unique_customers DESC
LIMIT 10;


/*Calculate the total revenue and average order value (AOV) per state.*/
SELECT 
    c.customer_state, 
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS average_order_value,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY total_revenue DESC;


/*Average Delivery Time per State*/
SELECT 
    c.customer_state,
    ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400), 2) AS avg_delivery_days,
    COUNT(o.order_id) AS total_delivered_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC;



/*Customer Retention and Loyalty Analysis
To calculate the retention rate, you need to find the ratio of customers who have placed more than one order against the total number of unique customers.
*/
WITH customer_order_counts AS (
    SELECT 
        customer_unique_id, 
        COUNT(customer_id) AS total_orders
    FROM customers
    GROUP BY customer_unique_id
)
SELECT 
    COUNT(*) AS total_unique_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 
        2
    ) AS retention_rate_percentage
FROM customer_order_counts;


/* Step 5: RFM (Recency, Frequency, Monetary) Analysis*/
WITH customer_rfm AS (
    SELECT 
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_order_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)
SELECT 
    customer_unique_id,
    -- Recency: Days since last purchase
    EXTRACT(DAY FROM (SELECT MAX(last_order_date) FROM customer_rfm) - last_order_date) AS recency_days,
    frequency,
    ROUND(monetary, 2) AS total_monetary_value
FROM customer_rfm
ORDER BY total_monetary_value DESC;



--1. DML & String Functions: Data Standardizing
-- Standardize city names to proper capitalization
UPDATE customers 
SET customer_city = INITCAP(customer_city);
select * from customers;

-- Fix specific truncated shortcuts identified in previous analysis
UPDATE customers 
SET customer_city = 'Rio De Janeiro' 
WHERE customer_city LIKE 'Rio De Janeir%';

--2. Logical Operators: Regional Filtering
-- Find customers specifically in the three major states you mentioned earlier
SELECT customer_unique_id, customer_city, customer_state
FROM customers
WHERE customer_state IN ('SP', 'RJ', 'MG')
AND customer_city != 'Sao Paulo' -- Exclude the main hub to see secondary cities
ORDER BY customer_city ASC;

--3. Aggregation Functions: Business Stats 
-- Calculate total revenue and average item price for the whole platform
SELECT 
    COUNT(*) AS total_items_sold,
    SUM(price) AS total_revenue,
    AVG(price) AS average_item_price,
    MAX(price) AS most_expensive_item
FROM order_items;

--Date & Time Functions: Sales Trends
-- Identify which months have the highest order volume
SELECT 
    EXTRACT(MONTH FROM order_purchase_timestamp) AS order_month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_month
ORDER BY total_orders DESC;


--Conditional Functions: Region Mapping
SELECT 
    customer_unique_id,
    customer_state,
    CASE 
        WHEN customer_state IN ('SP', 'RJ', 'MG', 'ES') THEN 'Southeast'
        WHEN customer_state IN ('PR', 'SC', 'RS') THEN 'South'
        WHEN customer_state IN ('BA', 'PE', 'CE', 'RN', 'PB', 'PI', 'MA', 'AL', 'SE') THEN 'Northeast'
        WHEN customer_state IN ('MT', 'MS', 'GO', 'DF') THEN 'Midwest'
        ELSE 'North'
    END AS brazil_region
FROM customers;

--COALESCE: Handling Missing Data
-- Replace missing delivery dates with a placeholder text for reporting
SELECT 
    order_id,
    order_status,
    COALESCE(order_delivered_customer_date::text, 'Pending/Canceled') AS delivery_info
FROM orders
WHERE order_status != 'delivered';


--Window Functions: Geographic Ranking
-- Rank the top cities within each state by the number of unique customers
WITH city_counts AS (
    SELECT 
        customer_state,
        customer_city,
        COUNT(DISTINCT customer_unique_id) AS total_customers
    FROM customers
    GROUP BY customer_state, customer_city
)
SELECT 
    customer_state,
    customer_city,
    total_customers,
    DENSE_RANK() OVER (PARTITION BY customer_state ORDER BY total_customers DESC) AS city_rank_in_state
FROM city_counts
ORDER BY customer_state, city_rank_in_state ASC;

--Identify all Brazilian cities that have more than 500 unique customers, excluding the primary economic hub of 'Sao Paulo', to find high-density regional opportunities.
SELECT 
    customer_city, 
    COUNT(DISTINCT customer_unique_id) AS unique_customer_count
FROM customers
WHERE customer_city != 'Sao Paulo'
GROUP BY customer_city
HAVING COUNT(DISTINCT customer_unique_id) > 500
ORDER BY unique_customer_count DESC;

