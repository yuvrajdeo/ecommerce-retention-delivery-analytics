USE olist_db;
SELECT COUNT(*) FROM cleaned_orders_master;

WITH monthly_sales AS (
    SELECT
        order_year_month,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(total_payment_value), 2) AS monthly_revenue
    FROM cleaned_orders_master
    GROUP BY order_year_month
)
SELECT
    order_year_month,
    total_orders,
    monthly_revenue,
    LAG(monthly_revenue) OVER (ORDER BY order_year_month) AS prev_month_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY order_year_month)) * 100.0 /
        NULLIF(LAG(monthly_revenue) OVER (ORDER BY order_year_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY order_year_month;

WITH customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM cleaned_orders_master
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*) AS total_unique_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_rate_pct
FROM customer_orders;

WITH rfm_base AS (
    SELECT
        m.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM cleaned_orders_master),
            MAX(m.order_purchase_timestamp)
        ) AS recency_days,
        COUNT(DISTINCT m.order_id) AS frequency,
        ROUND(SUM(m.total_payment_value), 2) AS monetary
    FROM cleaned_orders_master m
    GROUP BY m.customer_unique_id
),
rfm_scores AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        CASE
            WHEN frequency >= 3 THEN 5
            WHEN frequency = 2 THEN 3
            ELSE 1
        END AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM rfm_base
),
rfm_segments AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 4 AND f_score >= 3 AND m_score >= 4 THEN 'Champions'
            WHEN f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
            WHEN r_score >= 4 AND m_score >= 3 THEN 'Promising / High Value'
            WHEN r_score <= 2 AND m_score >= 4 THEN 'At-Risk High Value'
            WHEN r_score <= 2 THEN 'Hibernating / Lost'
            ELSE 'Regular / Low Value'
        END AS customer_segment
    FROM rfm_scores
)
SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency), 2) AS avg_frequency,
    ROUND(AVG(monetary), 2) AS avg_monetary,
    ROUND(SUM(monetary), 2) AS total_segment_revenue
FROM rfm_segments
GROUP BY customer_segment
ORDER BY total_segment_revenue DESC;

SELECT
    CASE
        WHEN is_late = 1 THEN 'Late Delivery'
        ELSE 'On-Time / Early'
    END AS delivery_status,
    COUNT(*) AS total_orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    ROUND(AVG(actual_delivery_days), 1) AS avg_delivery_days,
    ROUND(AVG(delivery_delay_days), 1) AS avg_delay_days,
    ROUND(AVG(review_score), 2) AS avg_review_score,
    ROUND(SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS bad_review_pct
FROM cleaned_orders_master
GROUP BY is_late;

SELECT
    p.category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_product_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM clean_order_items oi
JOIN clean_products p ON oi.product_id = p.product_id
JOIN cleaned_orders_master m ON oi.order_id = m.order_id
GROUP BY p.category
ORDER BY total_product_revenue DESC
LIMIT 10;

SELECT
    customer_state,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_payment_value), 2) AS total_revenue,
    ROUND(AVG(is_late) * 100, 2) AS late_delivery_pct,
    ROUND(AVG(actual_delivery_days), 1) AS avg_delivery_days,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM cleaned_orders_master
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY late_delivery_pct DESC
LIMIT 10;

SELECT
    primary_payment_type,
    COUNT(*) AS total_orders,
    ROUND(SUM(total_payment_value), 2) AS total_revenue,
    ROUND(AVG(total_payment_value), 2) AS avg_order_value,
    ROUND(AVG(payment_installments), 1) AS avg_installments
FROM cleaned_orders_master
WHERE primary_payment_type IS NOT NULL
GROUP BY primary_payment_type
ORDER BY total_revenue DESC;