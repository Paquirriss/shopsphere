SELECT order_number, order_status, total_amount
FROM orders
WHERE order_status IN ('delivered', 'pending')