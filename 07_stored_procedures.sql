-- 26. Create a stored procedure to get customer order summary by customer id

DROP PROCEDURE IF EXISTS get_customer_summary;

DELIMITER $$ 

CREATE PROCEDURE get_customer_summary (
	IN p_customer_id INT 
) 

BEGIN
	
    IF NOT EXISTS ( 
		SELECT 1 FROM customers 
        WHERE customer_id = p_customer_id 
	) THEN 
		SELECT CONCAT('Customer ID',  p_customer_id,  'does not exists') AS error_message; 
        
	ELSE 
		-- Result set-1 customer profile with order aggregates
		SELECT 
			c.customer_id, c.full_name, c.city, c.state, c.registration_date,
			COUNT(o.order_id) AS total_orders, ROUND(SUM(o.total_amount), 2) AS Total_spent,
			ROUND(AVG(o.total_amount), 2) AS Avg_ord_val,
			ROUND(MAX(o.total_amount), 2) AS highest_order,
			ROUND(MIN(o.total_amount), 2) AS lowest_order,
			MIN(o.order_date) AS first_order_date,
			MAX(o.order_date) AS last_order_date, 
			DATEDIFF(CURDATE(), c.registration_date) AS customer_since_days,
			DATEDIFF(CURDATE(), MAX(o.order_date)) AS days_since_last_order 
        FROM customers c 
        LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.status = 'Completed' 
        WHERE c.customer_id = p_customer_id 
        GROUP BY c.customer_id, c.full_name, c.city, c.state, c.registration_date;

		-- Result set-2 Complete order history
        SELECT 
			o.order_id, o.order_date, o.status, o.total_amount, 
            COUNT(oi.item_id) AS items_in_order,
            GROUP_CONCAT(p.product_name ORDER BY p.product_name SEPARATOR ', ') AS products_ordered 
		FROM orders o 
        JOIN order_items oi ON o.order_id = oi.order_id 
        JOIN products p ON oi.product_id = p.product_id 
        WHERE o.customer_id = p_customer_id 
        GROUP BY o.order_id, o.order_date, o.status, o.total_amount 
        ORDER BY o.order_date DESC;
        
	-- Result set-3 Top products purchased 
		SELECT 
			p.product_name, cat.category_name,
			COUNT(oi.item_id) AS times_bought,
			SUM(oi.quantity) AS total_units,
			ROUND(SUM(oi.sub_total), 2) AS total_spent_on_product
		FROM order_items oi 
		JOIN orders o ON o.order_id = oi.order_id 
		JOIN products p ON oi.product_id = p.product_id 
		JOIN categories cat ON p.category_id = cat.category_id 
		WHERE o.customer_id = p_customer_id AND o.status = 'Completed'
		GROUP BY p.product_name, cat.category_name 
		ORDER BY total_spent_on_product DESC;
    
    END IF;
    
END $$ 
DELIMITER ;

CALL get_customer_summary(1);

CALL get_customer_summary(12);

CALL get_customer_summary(250);

CALL get_customer_summary(999);


