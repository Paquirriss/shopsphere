SELECT order_number, order_status, total_amount
FROM orders
where total_amount > 500
  AND order_status <> 'cancelled'
ORDER BY total_amount DESC
LIMIT 5;