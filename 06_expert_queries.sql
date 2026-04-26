--  24. RFM segmentation recency frequency monetary using CTEs and window functions
WITH raw_metrics AS ( 
	SELECT c.customer_id, c.full_name, c.city, c.state,
    DATEDIFF('2023-12-31', MAX(o.order_date)) AS Recency, 
    COUNT(o.order_id) AS frequency,
    SUM(o.total_amount) AS metrics 
    FROM customers c 
    JOIN orders o ON c.customer_id = o.customer_id 
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name, c.city, c.state 
),
rfm_scores AS ( 
	SELECT *, 
    NTILE(4) OVER(ORDER BY Recency) AS r_score,
    NTILE(4) OVER(ORDER BY frequency) AS f_score,
    NTILE(4) OVER(ORDER BY metrics) AS m_score
    FROM raw_metrics 
), 
raw_combine AS ( 
	SELECT *, 
    (r_score + f_score + m_score) AS total_score, 
    CASE 
		WHEN (r_score + f_score + m_score) >= 11 THEN 'Champion'
        WHEN (r_score + f_score + m_score) >= 9 THEN 'Loyal Customeer'
        WHEN (r_score + f_score + m_score) >= 7 THEN 'Potential Loyal'
        WHEN (r_score + f_score + m_score) >=5 THEN 'AT Risk'
        ELSE                                        'Lost Customer'
	END AS customer_segment 
	FROM rfm_scores 
)
SELECT customer_id, full_name,city, state, Recency, Frequency, metrics, 
r_score, f_score, m_score, Total_score, customer_segment
FROM raw_combine
ORDER BY Total_score DESC;
    
-- 25. Cohort retention analysis month by month
WITH first_purchase AS ( 
	SELECT customer_id, 
    DATE_FORMAT(MIN(order_date), '%Y-%m-01') AS cohort_month 
    FROM orders 
    WHERE status = 'Completed'
    GROUP BY customer_id 
), 
Cohort_activity AS ( 
	SELECT o.customer_id, fp.cohort_month,
    PERIOD_DIFF(
		DATE_FORMAT(o.order_date, '%Y%m'),
        DATE_FORMAT(fp.cohort_month, '%Y%m') 
	) AS Month_number 
	FROM orders o 
    JOIN first_purchase fp ON o.customer_id = fp.customer_id 
    WHERE o.status = 'Completed'
), 
Cohort_size AS ( 
	SELECT cohort_month, COUNT(DISTINCT customer_id) AS Total_customers 
    FROM first_purchase 
    GROUP BY cohort_month 
),
retention_data AS ( 
	SELECT DATE_FORMAT(ca.cohort_month, '%Y-%m') AS cohort_month, cs.total_customers AS cohor_size,
	ca.month_number, 
	COUNT(DISTINCT ca.customer_id) AS active_customers,
	ROUND(COUNT(DISTINCT ca.customer_id) * 100 / cs.total_customers, 2) As retention_pct 
	FROM cohort_activity ca
	JOIN cohort_size cs ON ca.cohort_month = cs.cohort_month 
	GROUP BY ca.cohort_month, cs.total_customers, ca.month_number
)
SELECT cohort_month, cohor_size, month_number, active_customers,
CONCAT(retention_pct, '%') AS retenstion_pct 
FROM retention_data 
ORDER BY cohort_month, month_number;

