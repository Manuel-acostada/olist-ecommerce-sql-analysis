-- 4. Which Brazilian states buy the most, and how is their delivery experience?
WITH order_totals AS (
    SELECT order_id, SUM(price) AS revenue, SUM(freight_value) AS freight
    FROM olist.order_items
    GROUP BY order_id
)
SELECT
    c.customer_state                                   AS state,
    COUNT(*)                                           AS orders,
    ROUND(SUM(ot.revenue), 2)                          AS revenue,
    ROUND(AVG(ot.freight), 2)                          AS avg_freight,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date,
                       o.order_purchase_timestamp)), 1) AS avg_delivery_days
FROM olist.orders o
JOIN olist.customers c   ON o.customer_id = c.customer_id
JOIN order_totals ot     ON o.order_id = ot.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;
