-- 5. How do customers pay, and how many installments do they use?
SELECT
    payment_type,
    COUNT(DISTINCT order_id)                                   AS orders,
    ROUND(SUM(payment_value), 2)                               AS total_paid,
    ROUND(100 * SUM(payment_value) / SUM(SUM(payment_value)) OVER (), 1) AS share_of_value_pct,
    ROUND(AVG(payment_value), 2)                               AS avg_payment,
    ROUND(AVG(payment_installments), 1)                        AS avg_installments
FROM olist.order_payments
WHERE payment_type <> 'not_defined'
GROUP BY payment_type
ORDER BY total_paid DESC;
