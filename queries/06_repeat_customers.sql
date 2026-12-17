-- 6. How many customers come back to buy again?
-- customer_id is created per order, so real customers are identified by customer_unique_id.
WITH orders_per_customer AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
    FROM olist.orders o
    JOIN olist.customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE WHEN orders = 1 THEN '1 order'
         WHEN orders = 2 THEN '2 orders'
         ELSE '3+ orders' END                         AS customer_type,
    COUNT(*)                                          AS customers,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS pct_customers
FROM orders_per_customer
GROUP BY customer_type
ORDER BY customer_type;
