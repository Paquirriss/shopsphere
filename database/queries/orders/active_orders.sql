SELECT order_number, order_status
FROM orders
WHERE order_status != 'cancelled';