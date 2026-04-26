-- 7. Total revenue generated per product category

SELECT c.category_name, ROUND(SUM(ot.sub_total)) AS Total_revenue
FROM Categories c 
JOIN products P ON c.category_id = p. category_id
JOIN order_items ot ON p.product_id = ot.product_id
GROUP BY c.category_name;

-- 8. Find the top 10 products by total units sold

SELECT p.product_name, COUNT(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY units_sold DESC
LIMIT 10;


-- 9. Find customers who have placed more than 3 orders

SELECT c.full_name, COUNT(o.order_id) AS Orders_placed
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.full_name
HAVING COUNT(o.order_id) > 3;


-- 10. Monthly order count and revenue for full year 2023

SELECT MONTH(o.order_date) AS month, COUNT(oi.order_id) AS order_count, SUM(oi.sub_total) as Total_revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE YEAR(o.order_date) = '2023'
GROUP BY month;

-- or
SELECT MONTH(o.order_date) AS month, SUM(oi.sub_total) as Total_revenue
FROM orders o 
JOIN order_items oi ON o.order_id = oi.order_id
WHERE YEAR(o.order_date) = '2023'
GROUP BY month;

-- 11. Find all products that have never been ordered

SELECT product_id, product_name
FROM products
WHERE product_id NOT IN (
	SELECT product_id
    FROM order_items
);

-- 12. Show each customer's total spend with their city and state

SELECT c.full_name, c.city, c.state, SUM(o.Total_amount) AS Total_spent
FROM Customers c 
LEFT JOIN orders o ON c.customer_id = o.customer_id 
WHERE o.status = 'completed'
GROUP BY c.full_name, c.city, c.state;

-- 13. Average order value per order status type

SELECT status,COUNT(order_id) AS order_count, ROUND(AVG(total_amount), 2) AS Avg_Ord_Val, ROUND(MIN(total_amount), 2) AS min_ord_val,
ROUND(MAX(total_amount),2) AS max_ord_val, ROUND(SUM(total_amount),2) AS Total_revenue
FROM orders 
GROUP BY status;

-- 14. Which state generates the highest total revenue?

SELECT c.state, SUM(o.total_amount) AS Total_revenue
FROM customers c 
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.state
ORDER BY Total_revenue DESC
LIMIT 1;

