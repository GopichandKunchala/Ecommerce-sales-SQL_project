-- 15. Running total of revenue month by month

WITH running_sales as (
	SELECT DATE_FORMAT(order_date, '%y-%m') as month, SUM(Total_amount) as Total_revenue
    FROM orders
    WHERE status = 'Completed'
    GROUP BY month 
)
SELECT month, Total_revenue,
SUM(Total_revenue) OVER(ORDER BY month) as Running_total
FROM running_sales;


-- 16. Month-over-month revenue growth percentage

WITH MONTH_GROWTH AS (
	SELECT DATE_FORMAT(order_date, '%y-%m') as month_date, SUM(Total_amount) as Total_revenue
	FROM orders
	WHERE status = 'Completed'
	GROUP BY month_date
)
SELECT month_date, Total_revenue,
LAG(Total_revenue) OVER(ORDER BY month_date) AS previous_revenue,
CONCAT(ROUND(Total_revenue - LAG(Total_revenue) OVER(ORDER BY month_date) * 100.0, 2)), '%' AS mom_growth 
FROM Month_growth;


-- OR 
WITH MOM_GROWTH AS (
	SELECT DATE_FORMAT(order_date, '%m-%y') as Month_date, SUM(Total_amount) AS Total_revenue 
    FROM orders
    WHERE status = 'Completed'
    GROUP BY month_date 
) 
SELECT Month_date, Total_revenue,
LAG(Total_revenue) OVER(ORDER BY Month_date) AS previous_revenue,
Total_revenue - LAG(Total_revenue) OVER() AS monthly_growth
FROM MOM_GROWTH;


-- 17. Rank products by revenue within each category

WITH rnk_product AS ( 
	SELECT c.category_name AS category_name , SUM(oi.sub_total) AS Revenue
    FROM categories c 
    JOIN products p ON c.category_id = p.category_id
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY category_name
) 
SELECT category_name, Revenue,
DENSE_RANK() OVER(ORDER BY Revenue DESC) AS rnk 
FROM rnk_product;


-- 18. Category sales breakdown with grand total row

SELECT 
	COALESCE(c.category_name, 'GRAND TOTAL') AS Category_name,
    COUNT(DISTINCT o.order_id) AS Total_orders,
    SUM(oi.quantity) AS Units_sold,
    ROUND(SUM(oi.Sub_total), 2) AS Total_revenue,
    ROUND(SUM(oi.sub_total) * 100.00 / SUM(SUM(oi.sub_total)) OVER(), 2) AS Revenue_perct
FROM order_items oi 
JOIN orders o ON oi.order_id = o.order_id 
JOIN products p ON oi.product_id = p.product_id 
JOIN categories c ON p.category_id = c.category_id 
WHERE o.status = 'Completed' 
GROUP BY c.category_name WITH ROLLUP 
ORDER BY 
	CASE WHEN c.category_name IS NULL THEN 1 ELSE 0 END, total_revenue DESC;
    
-- 19. Category sales breakdown with grand total row BY USING UNION ALL 

WITH sales_breakdown AS ( 
	SELECT c.category_name, 
    COUNT(DISTINCT o.order_id) AS Total_orders,
    SUM(oi.quantity) AS Units_sold,
    ROUND(SUM(oi.sub_total),2) AS Total_revenue
    FROM orders o 
    JOIN order_items oi ON o.order_id = oi.order_id 
    JOIN products p ON oi.product_id = p.product_id 
    JOIN categories c ON p.category_id = c.category_id 
    WHERE o.status = 'Completed'
    GROUP BY c.category_name 
) 
SELECT category_name, Total_orders, Units_sold, Total_revenue,
CONCAT(ROUND(Total_revenue * 100 / SUM(Total_revenue) OVER(), 2), '%') AS Revenue_perc 
FROM sales_breakdown 
UNION ALL 
SELECT 'Grand Total', SUM(Total_orders), SUM(Units_sold), SUM(Total_revenue), '100%'
FROM sales_breakdown 
ORDER BY 
	CASE WHEN Category_name = 'Grand Total' THEN 1 ELSE 0 END, 
    Total_revenue DESC;


-- 20. CUSTOMER LIFE VALUE BY USING CTE

WITH customer_Life_value AS ( 
	SELECT c.customer_id, c.full_name, c.city,c.state, 
    COUNT(o.order_id) AS Total_orders,
    ROUND(SUM(o.Total_amount)) AS Total_spent,
    ROUND(AVG(o.Total_amount)) AS Avg_ord_value,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order,
    DATEDIFF(MAX(order_date), MIN(order_date)) AS Lifespan_days
    FROM orders o 
    JOIN customers c ON o.customer_id = c.customer_id 
    WHERE status = 'Completed'
    GROUP BY c.customer_id, c.full_name, c.city, c.state 
),
clv_calc AS ( 
	SELECT *, 
    ROUND(Total_spent / NULLIF(Lifespan_days, 0) * 30 , 2) AS clv_score
    FROM customer_Life_value 
) 
SELECT customer_id, full_name, city, state, Total_orders, Total_spent, Avg_ord_value, first_order, last_order, Lifespan_days, clv_score, 
CASE 
	WHEN clv_score >= 500 THEN 'Champion'
    WHEN clv_score >= 200 THEN 'Loyal'
    WHEN clv_score >= 50 THEN 'Potential'
    ELSE                      'At Risk'
END AS customer_segment 
FROM clv_calc 
ORDER BY Lifespan_days DESC;


-- 21. Find each customer's first and most recent order using window functions

WITH order_details AS ( 
	SELECT c.customer_id, c.full_name,
    o.order_date, p.product_name,
    FIRST_VALUE(o.order_date) OVER(PARTITION BY c.customer_id ORDER BY o.order_date) AS first_order_date,
    FIRST_VALUE(p.product_name) OVER(PARTITION BY c.customer_id ORDER BY o.order_date ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS first_product,
    LAST_VALUE(o.order_date) OVER(PARTITION BY c.customer_id ORDER BY o.order_date) AS last_order_date,
    LAST_VALUE(p.product_name) OVER(PARTITION BY c.customer_id ORDER BY o.order_date ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS Last_product
    FROM customers c 
    JOIN orders o ON c.customer_id = o.customer_id 
    JOIN order_items oi ON oi.order_id = o.order_id 
    JOIN products p ON p.product_id = oi.product_id 
    WHERE status = 'Completed'
) 
SELECT customer_id, full_name, 
COUNT(*) AS Total_orders, 
first_order_date, first_product,
last_order_date, last_product 
FROM order_details 
GROUP BY customer_id, full_name, first_order_date, first_product, last_order_date, last_product
ORDER BY Total_orders DESC;


-- 22. Find the top 3 products per category by revenue 

WITH product_details AS ( 
	SELECT c.category_name, p.product_name, SUM(oi.quantity) AS units_sold, SUM(oi.sub_total) AS Total_revenue
    FROM order_items oi 
    JOIN orders o ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id 
    JOIN categories c ON p.category_id = c.category_id 
    WHERE o.status = 'Completed'
    GROUP BY c.category_name, p.product_name 
), 
revenue_rank_cal AS ( 
	SELECT *, 
    DENSE_RANK() OVER(PARTITION BY category_name ORDER BY Total_revenue DESC) AS revenue_rank 
    FROM product_details 
) 
SELECT category_name, product_name, Units_sold, Total_revenue, revenue_rank 
FROM revenue_rank_cal
WHERE revenue_rank <= 3
ORDER BY category_name, revenue_rank;
    
    
-- 23. Identify customers who ordered in Q1 but not in Q3 2023

WITH q1_customers AS ( 
	SELECT c.customer_id, c.full_name, c.city, c.state,
    COUNT(o.order_id) AS q1_orders,
    MAX(o.order_date) AS last_q1_order_date,
    DATEDIFF('2023-09-30', MAX(o.order_date)) AS days_since_q1 
    FROM customers c 
    JOIN orders o ON c.customer_id = o.customer_id 
    WHERE o.status = 'Completed' AND o.order_date BETWEEN '2023-01-01' AND '2023-03-31' 
    GROUP BY c.customer_id, c.full_name, c.city, c.state 
), 
q3_customers AS ( 
	SELECT DISTINCT customer_id 
    FROM orders 
    WHERE order_date BETWEEN '2023-07-01' AND '2023-09-30' AND status = 'Completed'
) 
SELECT customer_id, full_name, city, state, q1_orders, last_q1_order_date, days_since_q1 
FROM q1_customers 
WHERE customer_id NOT IN ( 
	SELECT customer_id FROM q3_customers 
    ) 
ORDER BY q1_orders DESC;

