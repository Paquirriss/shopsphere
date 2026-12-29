SELECT order_number, order_status, total_amount
FROM orders
WHERE order_status = 'delivered'
  AND total_amount = 500;