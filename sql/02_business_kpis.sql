-- ==========================================================
-- QUERY 1: Core Executive Summary (Orders, Revenue, AOV)
-- ==========================================================
SELECT 
    COUNT(DISTINCT o.order_id) AS total_delivered_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_product_revenue,
    ROUND(SUM(oi.freight_value)::NUMERIC, 2) AS total_shipping_revenue,
    ROUND((SUM(oi.price) / COUNT(DISTINCT o.order_id))::NUMERIC, 2) AS average_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- ==========================================================
-- QUERY 2: Top 5 Brazilian States by Revenue & Customer Count
-- ==========================================================
SELECT 
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC
LIMIT 5;


-- ==========================================================
-- QUERY 3: On-Time vs. Late Delivery Rate (%)
-- ==========================================================
SELECT 
    COUNT(*) AS total_delivered,
    SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END) AS on_time_orders,
    ROUND(
        100.0 * SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS on_time_delivery_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;


-- ==========================================================
-- QUERY 4: Monthly Revenue & Month-over-Month Growth (%)
-- ==========================================================
WITH monthly_sales AS (
    SELECT 
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS sales_month,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT 
    sales_month,
    revenue,
    LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY sales_month)) 
        / NULLIF(LAG(revenue) OVER (ORDER BY sales_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY sales_month;
