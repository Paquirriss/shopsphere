SELECT email,
       COUNT(*) AS occurrences
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;