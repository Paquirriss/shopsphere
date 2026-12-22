SELECT concat(customers.first_name, ' ', customers.last_name) AS nombre_completo,
       customers.email,
       customers.phone
FROM customers;