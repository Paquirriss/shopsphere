SELECT customer_id, first_name, last_name, email
FROM customers
WHERE customer_id > 100
ORDER BY last_name
LIMIT 10;