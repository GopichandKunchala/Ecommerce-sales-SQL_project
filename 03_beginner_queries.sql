-- 1. List all unique cities where customers are from 

SELECT DISTINCT city, full_name
FROM customers;

-- 2. Show all orders placed in July 2023

SELECT * 
FROM orders
WHERE MONTH(order_date) = '7' AND YEAR(order_date) = '2023';

-- 3. Show all Cancelled and Returned orders

SELECT order_id, customer_id, order_date, status
FROM orders
WHERE status IN ('Cancelled', 'Returned');


-- 4. Count total number of products in the products table

SELECT COUNT(*) AS total_products
FROM products;

-- 5. Find the most expensive and cheapest product price

SELECT MAX(unit_price) AS expensive_product, MIN(unit_price) AS cheapest_product
FROM products;

-- 6. Total revenue generated per product category

SELECT product_id, SUM(sub_total) AS Total_revenue
FROM order_items
GROUP BY product_id;
