SELECT DATE_TRUNC('month', order_date) AS order_month,
       COUNT(*)                        AS total_orders,
       SUM(total_amount)               AS total_revenue
FROM orders
WHERE order_status <> 'cancelled'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;