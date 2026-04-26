-- 27. Create a summary VIEW for Power BI connection


-- VIEW 1: Monthly Revenue Summary

CREATE OR REPLACE VIEW vw_monthly_revenue AS
WITH monthly AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m')        AS month,
        MONTHNAME(order_date)                   AS month_name,
        COUNT(order_id)                         AS total_orders,
        COUNT(DISTINCT customer_id)             AS unique_customers,
        ROUND(SUM(total_amount), 2)             AS total_revenue,
        ROUND(AVG(total_amount), 2)             AS avg_order_value
    FROM orders
    WHERE status = 'Completed'
    GROUP BY
        DATE_FORMAT(order_date, '%Y-%m'),
        MONTHNAME(order_date)
)
SELECT
    month,
    month_name,
    total_orders,
    unique_customers,
    total_revenue,
    avg_order_value,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY month))
        * 100.0
        / LAG(total_revenue) OVER (ORDER BY month)
    , 2)                                        AS mom_growth_pct
FROM monthly;


-- VIEW 2: Category Performance

CREATE OR REPLACE VIEW vw_category_performance AS
SELECT
    c.category_name,
    COUNT(DISTINCT o.order_id)                  AS total_orders,
    SUM(oi.quantity)                            AS units_sold,
    ROUND(SUM(oi.sub_total), 2)                  AS total_revenue,
    ROUND(
        SUM(oi.sub_total) * 100.0
        / SUM(SUM(oi.sub_total)) OVER ()
    , 2)                                        AS revenue_pct,
    ROUND(AVG(p.unit_price), 2)                 AS avg_product_price,
    COUNT(DISTINCT p.product_id)                AS total_products
FROM order_items  oi
JOIN orders       o   ON oi.order_id   = o.order_id
JOIN products     p   ON oi.product_id = p.product_id
JOIN categories   c   ON p.category_id = c.category_id
WHERE o.status = 'Completed'
GROUP BY c.category_name;


-- VIEW 3: Customer Segments (CLV + RFM combined)

CREATE OR REPLACE VIEW vw_customer_segments AS
WITH customer_metrics AS (
    SELECT
        c.customer_id,
        c.full_name,
        c.city,
        c.state,
        c.registration_date,
        COUNT(o.order_id)                       AS total_orders,
        ROUND(SUM(o.total_amount), 2)           AS total_spent,
        ROUND(AVG(o.total_amount), 2)           AS avg_order_value,
        MIN(o.order_date)                       AS first_order,
        MAX(o.order_date)                       AS last_order,
        DATEDIFF(
            MAX(o.order_date),
            MIN(o.order_date)
        )                                       AS lifespan_days
    FROM customers  c
    JOIN orders     o ON c.customer_id = o.customer_id
    WHERE o.status = 'Completed'
    GROUP BY
        c.customer_id, c.full_name,
        c.city, c.state, c.registration_date
),
clv_calc AS (
    SELECT
        *,
        ROUND(
            total_spent / NULLIF(lifespan_days, 0) * 30
        , 2)                                    AS clv_score
    FROM customer_metrics
),
rfm_base AS (
    SELECT
        *,
        DATEDIFF('2023-12-31', last_order)      AS recency_days,
        NTILE(4) OVER (
            ORDER BY DATEDIFF('2023-12-31', last_order) ASC
        )                                       AS r_score,
        NTILE(4) OVER (
            ORDER BY total_orders DESC
        )                                       AS f_score,
        NTILE(4) OVER (
            ORDER BY total_spent DESC
        )                                       AS m_score
    FROM clv_calc
)
SELECT
    customer_id,
    full_name,
    city,
    state,
    registration_date,
    total_orders,
    total_spent,
    avg_order_value,
    first_order,
    last_order,
    lifespan_days,
    recency_days,
    clv_score,
    CASE
        WHEN clv_score >= 500 THEN 'Champion'
        WHEN clv_score >= 200 THEN 'Loyal'
        WHEN clv_score >= 50  THEN 'Potential'
        ELSE                       'At Risk'
    END                                         AS clv_segment,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score)               AS rfm_total,
    CASE
        WHEN (r_score + f_score + m_score) >= 11 THEN 'Champion'
        WHEN (r_score + f_score + m_score) >= 9  THEN 'Loyal Customer'
        WHEN (r_score + f_score + m_score) >= 7  THEN 'Potential Loyal'
        WHEN (r_score + f_score + m_score) >= 5  THEN 'At Risk'
        ELSE                                          'Lost Customer'
    END                                         AS rfm_segment
FROM rfm_base;


-- VIEW 4: Product Performance with Ranking

CREATE OR REPLACE VIEW vw_product_performance AS
WITH product_rev AS (
    SELECT
        p.product_id,
        p.product_name,
        c.category_name,
        COUNT(DISTINCT o.order_id)              AS total_orders,
        SUM(oi.quantity)                        AS units_sold,
        ROUND(SUM(oi.sub_total), 2)              AS total_revenue,
        ROUND(AVG(oi.unit_price), 2)            AS avg_selling_price
    FROM order_items  oi
    JOIN orders       o   ON oi.order_id   = o.order_id
    JOIN products     p   ON oi.product_id = p.product_id
    JOIN categories   c   ON p.category_id = c.category_id
    WHERE o.status = 'Completed'
    GROUP BY
        p.product_id, p.product_name,
        c.category_name
)
SELECT
    product_id,
    product_name,
    category_name,
    total_orders,
    units_sold,
    total_revenue,
    avg_selling_price,
    DENSE_RANK() OVER (
        ORDER BY total_revenue DESC
    )                                           AS overall_rank,
    DENSE_RANK() OVER (
        PARTITION BY category_name
        ORDER BY total_revenue DESC
    )                                           AS category_rank
FROM product_rev;



-- VIEW 5: Order Details Fact Table (main Power BI source)

CREATE OR REPLACE VIEW vw_order_details AS
SELECT
    o.order_id,
    o.order_date,
    DATE_FORMAT(o.order_date, '%Y-%m')          AS month,
    MONTHNAME(o.order_date)                     AS month_name,
    YEAR(o.order_date)                          AS year,
    QUARTER(o.order_date)                       AS quarter_num,
    CONCAT('Q', QUARTER(o.order_date))          AS quarter,
    CASE QUARTER(o.order_date)
        WHEN 1 THEN 'Jan-Mar'
        WHEN 2 THEN 'Apr-Jun'
        WHEN 3 THEN 'Jul-Sep'
        WHEN 4 THEN 'Oct-Dec'
    END                                         AS quarter_label,
    c.customer_id,
    c.full_name                                 AS customer_name,
    c.city,
    c.state,
    p.product_id,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    oi.sub_total,
    o.status                                    AS order_status,
    o.total_amount                              AS order_total
FROM orders       o
JOIN customers    c   ON o.customer_id  = c.customer_id
JOIN order_items  oi  ON o.order_id     = oi.order_id
JOIN products     p   ON oi.product_id  = p.product_id
JOIN categories   cat ON p.category_id  = cat.category_id;


SHOW FULL TABLES IN ecommerce_sales WHERE TABLE_TYPE = 'VIEW';


SELECT * FROM vw_monthly_revenue ORDER BY month;
SELECT * FROM vw_category_performance ORDER BY total_revenue DESC;
SELECT * FROM vw_customer_segments ORDER BY clv_score DESC;
SELECT * FROM vw_product_performance ORDER BY overall_rank;
SELECT * FROM vw_order_details ORDER BY order_date LIMIT 20;

