# Olist E-commerce SQL Analysis

## Objective
Find out **what drives revenue, repeat purchases and poor reviews** for an online marketplace in Brazil.

## Dataset
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), about 100,000 orders. The raw CSV files are not included here.

## Tools
PostgreSQL, pgAdmin 4, SQL (joins, CTEs, aggregations), Microsoft Excel

## Process
1. Imported 8 CSV files into PostgreSQL.
2. Linked the tables using shared IDs.
3. Used `customer_unique_id` to identify repeat customers.
4. Answered 6 business questions with SQL.
5. Charted the results in Excel.

Revenue means the sum of item prices for delivered orders, excluding freight. Amounts are in Brazilian reais (R$).

## Key Findings

### 1. Monthly revenue
Revenue rose from about R$112k in January 2017 to R$839k in August 2018. It peaked in November 2017 and was roughly flat during 2018. Only January 2017 to August 2018 is shown.

![Monthly revenue](charts/chart1.png)

### 2. Top categories
Health and beauty earned the most (about R$1.23M), followed by watches and gifts, then bed, bath and table.

![Top 10 categories by revenue](charts/chart2.png)

### 3. Top states
São Paulo (SP) brought about 38% of revenue. SP, RJ and MG together brought about 63%.

![Top 10 states by revenue](charts/chart3.png)

### 4. Repeat customers
Only **3.00%** of customers had more than one delivered order.

### 5. Late delivery and reviews
Late orders averaged about **2.3 stars**, compared with about **4.3 stars** for on-time orders.

![Average review score, late vs on time](charts/chart5.png)

### 6. Poor reviews by category
Among categories with at least 1,000 reviewed orders, office furniture had the highest share of 1-2 star reviews (about 23%).

![Share of poor reviews by category](charts/chart6.png)

## Recommendations
1. **Reduce late deliveries.** Flag orders at risk of missing the estimated date and follow up with sellers. Track the late-delivery rate and average review score monthly.
2. **Encourage a second purchase.** Test a follow-up offer on some first-time customers and compare their repeat rate with customers who did not get it.
3. **Investigate office furniture complaints.** Read the low-score review comments to find the main problems, such as delivery or product damage, and track the poor-review share after fixes.

## Table Relationships
```mermaid
erDiagram
    CUSTOMERS ||--|| ORDERS : customer_id
    ORDERS ||--o{ ORDER_ITEMS : order_id
    ORDERS ||--o{ PAYMENTS : order_id
    ORDERS ||--o{ REVIEWS : order_id
    PRODUCTS ||--o{ ORDER_ITEMS : product_id
    SELLERS ||--o{ ORDER_ITEMS : seller_id
    CATEGORY_TRANSLATION |o--o{ PRODUCTS : product_category_name
```

## Limitations
- The results show links, not proof of cause.
- Recent customers had less time to place a second order.
- The data covers 2016 to 2018, so it may not reflect current behaviour.

## Files
- `1_create_tables.sql`: creates the database tables
- `2_questions.sql`: the 6 analysis queries
- `charts/`: chart images
