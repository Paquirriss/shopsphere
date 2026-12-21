SELECT p.sku,
       p.product_name,
       p.unit_price,
       i.quantity_on_hand,
       i.quantity_reserved,
       i.quantity_on_hand - i.quantity_reserved AS available_stock
FROM products p
         INNER JOIN inventory i
                    ON p.product_id = i.product_id
ORDER BY available_stock ASC;