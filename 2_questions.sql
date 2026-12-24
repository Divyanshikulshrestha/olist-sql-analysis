-- Run ONE question at a time: highlight from its SELECT/WITH down to the semicolon, then press F5.

-- Q1. Monthly orders and revenue
SELECT date_trunc('month', o.order_purchase_timestamp)::date AS month,
       COUNT(DISTINCT o.order_id) AS orders, SUM(i.price) AS revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset i USING (order_id)
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY 1 ORDER BY 1;

-- Q2. Top 10 categories by revenue
SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       SUM(i.price) AS revenue
FROM olist_order_items_dataset i
JOIN olist_orders_dataset o USING (order_id)
JOIN olist_products_dataset p USING (product_id)
LEFT JOIN product_category_name_translation t USING (product_category_name)
WHERE o.order_status = 'delivered'
GROUP BY 1 ORDER BY 2 DESC LIMIT 10;

-- Q3. Revenue by customer state
SELECT c.customer_state, SUM(i.price) AS revenue
FROM olist_orders_dataset o
JOIN olist_customers_dataset c USING (customer_id)
JOIN olist_order_items_dataset i USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY 1 ORDER BY 2 DESC LIMIT 10;

-- Q4. What percent of customers ordered more than once?
WITH c AS (
  SELECT cu.customer_unique_id, COUNT(*) AS orders
  FROM olist_orders_dataset o
  JOIN olist_customers_dataset cu USING (customer_id)
  WHERE o.order_status = 'delivered'
  GROUP BY 1)
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 1) / COUNT(*), 2) AS repeat_pct FROM c;

-- Q5. Review score: on time vs late
WITH r AS (
  SELECT DISTINCT ON (order_id) order_id, review_score
  FROM olist_order_reviews_dataset
  ORDER BY order_id, review_answer_timestamp DESC)
SELECT CASE WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
            THEN 'late' ELSE 'on time' END AS delivery,
       COUNT(*) AS orders, ROUND(AVG(r.review_score), 2) AS avg_score
FROM olist_orders_dataset o
JOIN r USING (order_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1;

-- Q6. Which categories get the most poor (1-2 star) reviews?
WITH r AS (
  SELECT DISTINCT ON (order_id) order_id, review_score
  FROM olist_order_reviews_dataset
  ORDER BY order_id, review_answer_timestamp DESC),
oc AS (
  SELECT DISTINCT i.order_id,
         COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category
  FROM olist_order_items_dataset i
  JOIN olist_products_dataset p USING (product_id)
  LEFT JOIN product_category_name_translation t USING (product_category_name))
SELECT category, COUNT(*) AS reviews,
       ROUND(100.0 * COUNT(*) FILTER (WHERE review_score <= 2) / COUNT(*), 1) AS poor_pct
FROM oc JOIN r USING (order_id)
GROUP BY 1 HAVING COUNT(*) >= 1000
ORDER BY poor_pct DESC LIMIT 10;
