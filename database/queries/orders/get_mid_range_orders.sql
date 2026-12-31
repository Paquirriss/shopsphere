SELECT order_number, order_status, total_amount, order_date
FROM orders
WHERE total_amount BETWEEN 300 AND 1500
  AND order_status <> 'cancelled'
  AND order_status IN ('delivered', 'pending')
ORDER BY order_status, total_amount DESC
LIMIT 10;