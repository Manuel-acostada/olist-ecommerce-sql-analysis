-- 3. Do late deliveries hurt customer reviews?
-- Compares actual vs. estimated delivery date and groups orders by days late.
WITH deliveries AS (
    SELECT
        o.order_id,
        DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS days_late
    FROM olist.orders o
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    CASE
        WHEN d.days_late <= 0 THEN '1. On time or early'
        WHEN d.days_late <= 3 THEN '2. 1-3 days late'
        WHEN d.days_late <= 7 THEN '3. 4-7 days late'
        ELSE                       '4. 8+ days late'
    END                                              AS delivery_group,
    COUNT(*)                                         AS reviews,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders,
    ROUND(AVG(r.review_score), 2)                    AS avg_review_score,
    ROUND(100 * AVG(r.review_score <= 2), 1)         AS pct_negative_reviews
FROM deliveries d
JOIN olist.order_reviews r ON d.order_id = r.order_id
GROUP BY delivery_group
ORDER BY delivery_group;
