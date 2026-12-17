-- 2. Which product categories generate the most revenue?
-- Joins items -> products -> English category names; SUM() OVER () gives each category's share.
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(*)                                       AS units_sold,
    ROUND(SUM(oi.price), 2)                        AS revenue,
    ROUND(AVG(oi.price), 2)                        AS avg_price,
    ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (), 2) AS revenue_share_pct
FROM olist.order_items oi
JOIN olist.orders o    ON oi.order_id = o.order_id
JOIN olist.products p  ON oi.product_id = p.product_id
LEFT JOIN olist.category_translation t
       ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;
