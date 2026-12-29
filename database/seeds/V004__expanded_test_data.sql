-- V004__expanded_test_data.sql
-- Carga ampliada de catálogo, clientes, direcciones, inventario, pedidos, ítems y pagos
-- para entornos de QA, pruebas de carga y validación de reportes en ShopSphere.

-- 1. CATEGORIES
-- Incorpora verticales adicionales del catálogo para validar filtros por categoría,
-- distribución de ingresos y cobertura de inventario en la tienda.
INSERT INTO categories (category_name, description)
VALUES ('Gaming', 'Consoles, controllers, headsets, and gaming accessories'),
       ('Automotive', 'Car care, organizers, dash accessories, and travel gear'),
       ('Pet Supplies', 'Feeders, toys, carriers, and pet accessories'),
       ('Garden & Outdoor', 'Planters, outdoor lighting, hoses, and patio items'),
       ('Books & Media', 'Technical manuals, novels, and reference guides'),
       ('Office & Workspace', 'Desk risers, notebooks, and ergonomic accessories'),
       ('Beauty & Care', 'Skincare, grooming, and personal care products'),
       ('Toys & Games', 'Board games, puzzles, and kids toys'),
       ('Baby & Kids', 'Strollers, nursery gear, and children essentials'),
       ('Tools & Hardware', 'Hand tools, power accessories, and measurement gear'),
       ('Travel & Luggage', 'Backpacks, packing cubes, and travel organizers'),
       ('Audio & Music', 'Speakers, microphones, interfaces, and studio gear')
ON CONFLICT (category_name) DO NOTHING;


-- 2. SUPPLIERS
-- Registra proveedores internacionales y regionales con códigos ISO de país
-- para segmentar abastecimiento y consultar directorios por origen.
INSERT INTO suppliers (company_name,
                       email,
                       phone,
                       country_code)
SELECT format('Supplier Hub %s', lpad(i::text, 3, '0')),
       format('supplier%s@shopsphere-test.example', lpad(i::text, 3, '0')),
       format('+52-55-%s-%s', lpad((1000 + (i * 37) % 8999)::text, 4, '0'),
              lpad((1000 + (i * 73) % 8999)::text, 4, '0')),
       (ARRAY ['MX', 'US', 'GB', 'JP', 'DE', 'BR', 'CO', 'AU', 'ES', 'KR', 'CA', 'AR', 'CL', 'PE'])[1 + (i % 14)]
FROM generate_series(1, 30) AS i
ON CONFLICT (email) DO NOTHING;


-- 3. CUSTOMERS
-- Alta de base de clientes con correos normalizados y teléfonos de contacto
-- para simular recurrencia, cohortes y segmentación comercial.
WITH first_names AS (SELECT unnest(ARRAY [
    'Sofia', 'Diego', 'Valeria', 'Fernanda', 'Alejandro', 'Camila', 'Mateo', 'Renata',
    'Emiliano', 'Daniela', 'Ricardo', 'Paola', 'Andres', 'Lucia', 'Hector', 'Natalia',
    'Jorge', 'Mariana', 'Sebastian', 'Ximena', 'Adrian', 'Carolina', 'Mauricio', 'Andrea'
    ]) AS fname),
     last_names AS (SELECT unnest(ARRAY [
         'Mendoza', 'Castillo', 'Rojas', 'Vargas', 'Ortiz', 'Silva', 'Nunez', 'Cruz',
         'Reyes', 'Morales', 'Diaz', 'Molina', 'Vega', 'Rios', 'Salazar', 'Guerrero',
         'Dominguez', 'Pena', 'Delgado', 'Navarro', 'Sandoval', 'Ibarra', 'Pacheco', 'Solis'
         ]) AS lname),
     numbered_names AS (SELECT row_number() OVER (ORDER BY fn.fname, ln.lname) AS rn,
                               fn.fname,
                               ln.lname
                        FROM first_names fn
                                 CROSS JOIN last_names ln
                        LIMIT 120)
INSERT
INTO customers (first_name,
                last_name,
                email,
                phone)
SELECT nn.fname,
       nn.lname,
       format('%s.%s.%s@example.com', lower(nn.fname), lower(nn.lname), nn.rn),
       format('55%s', lpad((10000000 + (nn.rn * 7919) % 89999999)::text, 8, '0'))
FROM numbered_names nn
ON CONFLICT (email) DO NOTHING;


-- 4. ADDRESSES
-- Asigna una dirección de envío principal por cliente y agrega direcciones de facturación
-- en clientes pares para probar consultas con múltiples domicilios por cuenta.
WITH new_customers AS (SELECT customer_id,
                              row_number() OVER (ORDER BY customer_id) AS rn
                       FROM customers
                       WHERE email ~ '^[a-z]+\.[a-z]+\.[0-9]+@example\.com$'),
     city_pool(idx, city, state, postal_code) AS (VALUES (1, 'Ciudad de Mexico', 'CDMX', '06600'),
                                                         (2, 'Guadalajara', 'Jalisco', '44100'),
                                                         (3, 'Monterrey', 'Nuevo Leon', '64000'),
                                                         (4, 'Puebla', 'Puebla', '72000'),
                                                         (5, 'Queretaro', 'Queretaro', '76000'),
                                                         (6, 'Merida', 'Yucatan', '97000'),
                                                         (7, 'Tijuana', 'Baja California', '22000'),
                                                         (8, 'Leon', 'Guanajuato', '37000'))
INSERT
INTO addresses (customer_id,
                address_type,
                address_line,
                city,
                state,
                postal_code,
                country_code,
                is_default)
SELECT nc.customer_id,
       'shipping',
       format('Av. Principal %s, Col. Centro', 100 + (nc.rn * 13)),
       cp.city,
       cp.state,
       cp.postal_code,
       'MX',
       TRUE
FROM new_customers nc
         JOIN city_pool cp ON cp.idx = ((nc.rn - 1) % 8) + 1
WHERE NOT EXISTS (SELECT 1
                  FROM addresses a
                  WHERE a.customer_id = nc.customer_id
                    AND a.address_type = 'shipping'
                    AND a.is_default = TRUE);

-- Direcciones de facturación complementarias para cuentas con perfil fiscal adicional
WITH new_customers AS (SELECT customer_id,
                              row_number() OVER (ORDER BY customer_id) AS rn
                       FROM customers
                       WHERE email ~ '^[a-z]+\.[a-z]+\.[0-9]+@example\.com$'),
     city_pool(idx, city, state, postal_code) AS (VALUES (1, 'Ciudad de Mexico', 'CDMX', '06600'),
                                                         (2, 'Guadalajara', 'Jalisco', '44100'),
                                                         (3, 'Monterrey', 'Nuevo Leon', '64000'),
                                                         (4, 'Puebla', 'Puebla', '72000'),
                                                         (5, 'Queretaro', 'Queretaro', '76000'),
                                                         (6, 'Merida', 'Yucatan', '97000'),
                                                         (7, 'Tijuana', 'Baja California', '22000'),
                                                         (8, 'Leon', 'Guanajuato', '37000'))
INSERT
INTO addresses (customer_id,
                address_type,
                address_line,
                city,
                state,
                postal_code,
                country_code,
                is_default)
SELECT nc.customer_id,
       'billing',
       format('Calle Fiscal %s, Piso %s', 200 + (nc.rn * 7), 1 + (nc.rn % 10)),
       cp.city,
       cp.state,
       cp.postal_code,
       'MX',
       FALSE
FROM new_customers nc
         JOIN city_pool cp ON cp.idx = ((nc.rn - 1) % 8) + 1
WHERE nc.rn % 2 = 0
  AND NOT EXISTS (SELECT 1
                  FROM addresses a
                  WHERE a.customer_id = nc.customer_id
                    AND a.address_type = 'billing');


-- 5. PRODUCTS
-- Distribuye SKUs nuevos de forma cíclica entre categorías con precios unitarios
-- escalonados para evaluar ticket promedio, rangos de precio y rotación por línea.
WITH all_categories AS (SELECT category_id,
                               category_name,
                               row_number() OVER (ORDER BY category_id) AS cat_idx,
                               count(*) OVER ()                         AS total_cats
                        FROM categories),
     product_bases AS (SELECT unnest(ARRAY [
         'Pro Kit', 'Standard Edition', 'Compact Series', 'Ultra Pack',
         'Essential Set', 'Deluxe Model', 'Smart Edition', 'Classic Line'
         ]) AS suffix)
INSERT
INTO products (category_id,
               sku,
               product_name,
               description,
               unit_price)
SELECT ac.category_id,
       format('SEED-%s', lpad(i::text, 4, '0')),
       format('%s %s #%s', ac.category_name, pb.suffix, i),
       format('Catalog item %s under %s with tiered pricing and multi-channel availability', i, ac.category_name),
       round((120 + ((i * 275) % 9500) + ((i * 37) % 100) / 100.0)::numeric, 2)
FROM generate_series(1, 80) AS i
         JOIN all_categories ac ON ac.cat_idx = ((i - 1) % ac.total_cats) + 1
         CROSS JOIN LATERAL (
    SELECT suffix
    FROM product_bases
    OFFSET ((i - 1) % 8) LIMIT 1
    ) pb
ON CONFLICT (sku) DO NOTHING;


-- 6. INVENTORY
-- Inicializa existencia por producto contemplando quiebres de stock (0),
-- umbrales críticos de reposición (1 a 5) y disponibilidad regular.
INSERT INTO inventory (product_id, quantity_on_hand)
SELECT p.product_id,
       CASE
           WHEN p.product_id % 15 = 0 THEN 0
           WHEN p.product_id % 5 = 0 THEN 1 + (p.product_id % 5)
           ELSE 10 + ((p.product_id * 11) % 140)
           END
FROM products p
WHERE NOT EXISTS (SELECT 1
                  FROM inventory inv
                  WHERE inv.product_id = p.product_id);


-- 7. ORDERS
-- Genera pedidos con múltiples líneas previstas, cálculo consistente de subtotal,
-- impuesto (16%) y envío, y asignación a clientes con domicilio de envío.
WITH eligible_customers AS (SELECT c.customer_id,
                                   a.address_id,
                                   row_number() OVER (ORDER BY c.customer_id) AS cust_idx,
                                   count(*) OVER ()                           AS total_custs
                            FROM customers c
                                     JOIN LATERAL (
                                SELECT address_id
                                FROM addresses a
                                WHERE a.customer_id = c.customer_id
                                  AND a.address_type = 'shipping'
                                ORDER BY a.is_default DESC, a.address_id
                                LIMIT 1
                                ) a ON TRUE),
     order_specs AS (SELECT i                                                                                                AS seq,
                            format('ORD-2026-%s', lpad((100 + i)::text, 4, '0'))                                             AS order_number,
                            ec.customer_id,
                            ec.address_id                                                                                    AS shipping_address_id,
                            (ARRAY ['pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled'])[1 + (i % 6)] AS order_status,
                            1 + (i % 3)                                                                                      AS item_count
                     FROM generate_series(1, 150) AS i
                              JOIN eligible_customers ec ON ec.cust_idx = ((i - 1) % ec.total_custs) + 1),
     order_lines AS (SELECT os.seq,
                            os.order_number,
                            os.customer_id,
                            os.shipping_address_id,
                            os.order_status,
                            g.line_no,
                            p.product_id,
                            1 + ((os.seq + g.line_no) % 3) AS quantity,
                            p.unit_price
                     FROM order_specs os
                              CROSS JOIN LATERAL generate_series(1, os.item_count) AS g(line_no)
                              JOIN LATERAL (
                         SELECT product_id, unit_price
                         FROM products
                         ORDER BY product_id
                         OFFSET (((os.seq * 7) + g.line_no - 1) % greatest((SELECT count(*) FROM products), 1)) LIMIT 1
                         ) p ON TRUE),
     order_totals AS (SELECT order_number,
                             min(customer_id)                                       AS customer_id,
                             min(shipping_address_id)                               AS shipping_address_id,
                             min(order_status)                                      AS order_status,
                             round(sum(quantity * unit_price)::numeric, 2)          AS subtotal,
                             round((sum(quantity * unit_price) * 0.16)::numeric, 2) AS tax_amount,
                             120.00::numeric                                        AS shipping_amount
                      FROM order_lines
                      GROUP BY order_number)
INSERT
INTO orders (order_number,
             customer_id,
             shipping_address_id,
             order_status,
             subtotal,
             tax_amount,
             shipping_amount,
             total_amount)
SELECT ot.order_number,
       ot.customer_id,
       ot.shipping_address_id,
       ot.order_status,
       ot.subtotal,
       ot.tax_amount,
       ot.shipping_amount,
       ot.subtotal + ot.tax_amount + ot.shipping_amount
FROM order_totals ot
ON CONFLICT (order_number) DO NOTHING;


-- 8. ORDER_ITEMS
-- Completa los renglones de detalle para toda orden que aún no tenga ítems registrados,
-- consolidando cantidad y precio unitario por (order_id, product_id).
WITH orders_without_items AS (SELECT o.order_id,
                                     o.order_number,
                                     row_number() OVER (ORDER BY o.order_id) AS ord_idx
                              FROM orders o
                              WHERE NOT EXISTS (SELECT 1
                                                FROM order_items oi
                                                WHERE oi.order_id = o.order_id)),
     items_to_insert AS (SELECT owi.order_id,
                                p.product_id,
                                1 + ((owi.ord_idx + g.line_no) % 3) AS quantity,
                                p.unit_price
                         FROM orders_without_items owi
                                  CROSS JOIN LATERAL generate_series(1, 1 + (owi.ord_idx % 3)) AS g(line_no)
                                  JOIN LATERAL (
                             SELECT product_id, unit_price
                             FROM products
                             ORDER BY product_id
                             OFFSET (((owi.ord_idx * 5) + g.line_no - 1) %
                                     greatest((SELECT count(*) FROM products), 1)) LIMIT 1
                             ) p ON TRUE)
INSERT
INTO order_items (order_id,
                  product_id,
                  quantity,
                  unit_price)
SELECT order_id,
       product_id,
       sum(quantity)::int AS quantity,
       max(unit_price)    AS unit_price
FROM items_to_insert
GROUP BY order_id, product_id
ON CONFLICT (order_id, product_id) DO NOTHING;


-- 9. PAYMENTS
-- Sincroniza movimientos de pago según el ciclo de vida de cada orden:
-- 'cancelled' -> 'refunded', 'pending' -> 'pending' sin fecha de liquidación, resto -> 'completed'.
INSERT INTO payments (order_id,
                      payment_reference,
                      payment_method,
                      payment_status,
                      amount,
                      payment_date)
SELECT o.order_id,
       format('PAY-SEED-%s', lpad(o.order_id::text, 5, '0')),
       (ARRAY ['credit_card', 'debit_card', 'bank_transfer'])[1 + (o.order_id % 3)],
       CASE
           WHEN o.order_status = 'cancelled' THEN 'refunded'
           WHEN o.order_status = 'pending' THEN 'pending'
           ELSE 'completed'
           END,
       o.total_amount,
       CASE
           WHEN o.order_status = 'pending' THEN NULL
           ELSE CURRENT_TIMESTAMP - ((o.order_id % 90) || ' days')::interval
           END
FROM orders o
WHERE NOT EXISTS (SELECT 1
                  FROM payments p
                  WHERE p.order_id = o.order_id);