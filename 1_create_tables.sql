-- STEP A: run once to create the empty tables (re-running erases imported data)
DROP TABLE IF EXISTS olist_order_reviews_dataset, olist_order_payments_dataset,
  olist_order_items_dataset, olist_orders_dataset, olist_customers_dataset,
  olist_products_dataset, olist_sellers_dataset, product_category_name_translation CASCADE;

CREATE TABLE olist_customers_dataset (
  customer_id text PRIMARY KEY, customer_unique_id text NOT NULL,
  customer_zip_code_prefix text, customer_city text, customer_state char(2));
CREATE TABLE olist_sellers_dataset (
  seller_id text PRIMARY KEY, seller_zip_code_prefix text, seller_city text, seller_state char(2));
CREATE TABLE olist_products_dataset (
  product_id text PRIMARY KEY, product_category_name text,
  product_name_lenght int, product_description_lenght int, product_photos_qty int,  -- source spelling
  product_weight_g int, product_length_cm int, product_height_cm int, product_width_cm int);
CREATE TABLE product_category_name_translation (
  product_category_name text PRIMARY KEY, product_category_name_english text);
CREATE TABLE olist_orders_dataset (
  order_id text PRIMARY KEY,
  customer_id text NOT NULL REFERENCES olist_customers_dataset,
  order_status text NOT NULL,
  order_purchase_timestamp timestamp, order_approved_at timestamp,
  order_delivered_carrier_date timestamp, order_delivered_customer_date timestamp,
  order_estimated_delivery_date timestamp);
CREATE TABLE olist_order_items_dataset (
  order_id text REFERENCES olist_orders_dataset, order_item_id int,
  product_id text NOT NULL REFERENCES olist_products_dataset,
  seller_id text NOT NULL REFERENCES olist_sellers_dataset,
  shipping_limit_date timestamp, price numeric(10,2), freight_value numeric(10,2),
  PRIMARY KEY (order_id, order_item_id));
CREATE TABLE olist_order_payments_dataset (
  order_id text REFERENCES olist_orders_dataset, payment_sequential int,
  payment_type text, payment_installments int, payment_value numeric(10,2),
  PRIMARY KEY (order_id, payment_sequential));
-- review_id alone is NOT unique in the source, so the key is the pair
CREATE TABLE olist_order_reviews_dataset (
  review_id text, order_id text REFERENCES olist_orders_dataset, review_score int,
  review_comment_title text, review_comment_message text,
  review_creation_date timestamp, review_answer_timestamp timestamp,
  PRIMARY KEY (review_id, order_id));
