CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS analytics;
SET search_path TO analytics;

CREATE TABLE dim_dates (date_key DATE PRIMARY KEY, year INT NOT NULL, month INT NOT NULL, quarter INT NOT NULL);
CREATE TABLE dim_customers (customer_id TEXT PRIMARY KEY, customer_unique_id TEXT NOT NULL, city TEXT, state CHAR(2));
CREATE INDEX ON dim_customers (customer_unique_id);
CREATE TABLE dim_products (product_id TEXT PRIMARY KEY, category TEXT NOT NULL DEFAULT 'unknown');
CREATE TABLE dim_sellers (seller_id TEXT PRIMARY KEY, city TEXT, state CHAR(2));
CREATE TABLE dim_orders (
  order_id TEXT PRIMARY KEY,
  customer_id TEXT NOT NULL REFERENCES dim_customers,
  status TEXT NOT NULL,
  purchase_date DATE NOT NULL REFERENCES dim_dates,
  delivered_date DATE,
  estimated_date DATE
);
CREATE INDEX ON dim_orders (purchase_date);
CREATE TABLE fact_order_items (
  order_id TEXT REFERENCES dim_orders, order_item_id INT,
  product_id TEXT NOT NULL REFERENCES dim_products,
  seller_id TEXT NOT NULL REFERENCES dim_sellers,
  price NUMERIC(12,2) NOT NULL CHECK (price >= 0),
  freight_value NUMERIC(12,2) NOT NULL CHECK (freight_value >= 0),
  PRIMARY KEY (order_id, order_item_id)
);
CREATE TABLE fact_payments (
  order_id TEXT REFERENCES dim_orders, payment_sequential INT,
  payment_type TEXT NOT NULL, installments INT, payment_value NUMERIC(12,2) NOT NULL,
  PRIMARY KEY (order_id, payment_sequential)
);
CREATE TABLE fact_reviews (
  review_id TEXT, order_id TEXT REFERENCES dim_orders,
  score INT NOT NULL CHECK (score BETWEEN 1 AND 5), created_date DATE,
  PRIMARY KEY (review_id, order_id)
);
