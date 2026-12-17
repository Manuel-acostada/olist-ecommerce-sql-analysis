-- 1. How did sales evolve month by month?
-- Delivered orders only. Revenue = product price (freight excluded).
-- Uses a CTE and LAG() to calculate month-over-month growth.
WITH monthly AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        COUNT(DISTINCT o.order_id)                       AS orders,
        ROUND(SUM(oi.price), 2)                          AS revenue
    FROM olist.orders o
    JOIN olist.order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY month
)
SELECT
    month,
    orders,
    revenue,
    ROUND(revenue / orders, 2) AS avg_order_value,
    ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
          / LAG(revenue) OVER (ORDER BY month), 1) AS revenue_growth_pct
FROM monthly
ORDER BY month;
