# E-Commerce Sales Analysis — SQL Project

## Project Overview
End-to-end SQL project built on a custom MySQL database simulating
a real e-commerce platform. Covers database design, data analysis,
customer segmentation, cohort retention analysis, stored procedures,
and Power BI-ready views.

## Tools Used
- MySQL 8.0
- MySQL Workbench
- Git & GitHub

## Database Schema
5 tables in 3NF normalized design:
- `categories` — 15 product categories
- `products`   — 90 products across all categories
- `customers`  — 300 customers across India
- `orders`     — 300 orders spanning Jan–Dec 2023
- `order_items`— 495 line items linking orders to products

## Project Structure
| File | Description |
|------|-------------|
| schema/01_create_tables.sql | Database + table creation with FK constraints and indexes |
| data/02_insert_data.sql | Full dataset — 300 customers, orders, products |
| queries/03_beginner_queries.sql | Q1–Q8: SELECT, WHERE, ORDER BY, aggregates |
| queries/04_intermediate_queries.sql | Q9–Q16: JOINs, GROUP BY, HAVING, subqueries |
| queries/05_advanced_queries.sql | Q17–Q24: CTEs, window functions, LAG, RANK, ROLLUP |
| queries/06_expert_queries.sql | Q25–Q30: RFM, cohort retention, at-risk detection |
| procedures/07_stored_procedures.sql | Stored procedure with 3 result sets + error handling |
| views/08_power_bi_views.sql | 5 Power BI-ready summary views |

## Key Business Insights Discovered
- **22% Q3 repeat-purchase drop** detected using cohort retention analysis
- **CLV segmentation** — customers classified as Champion, Loyal, Potential, At Risk
- **RFM segmentation** — Recency, Frequency, Monetary scoring using NTILE(4)
- **Top revenue categories** identified using ROLLUP with grand total
- **At-risk customers** — buyers silent for 90+ days flagged for re-engagement

## Key SQL Concepts Used
- 3NF database design with foreign keys and indexes
- Multi-table JOINs (up to 4 tables)
- CTEs — single, chained, and nested
- Window functions — LAG, RANK, DENSE_RANK, NTILE, FIRST_VALUE, LAST_VALUE
- PERIOD_DIFF for cohort month calculation
- GROUP BY WITH ROLLUP for grand totals
- Stored procedure with IN parameter, IF/ELSE, error handling
- Views as Power BI data layer

## How to Run
1. Open MySQL Workbench
2. Run `schema/01_create_tables.sql` first
3. Run `data/02_insert_data.sql` to load data
4. Run any query file from `queries/` folder
5. Run `procedures/07_stored_procedures.sql` to create procedure
6. Run `views/08_power_bi_views.sql` to create all 5 views
7. Test: `CALL get_customer_summary(1);`