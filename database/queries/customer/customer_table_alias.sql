SELECT concat(customers.first_name, ' ', customers.last_name) AS nombre_completo,
       customers.email                                        AS Email,
       customers.phone                                        AS Telefono
FROM customers;