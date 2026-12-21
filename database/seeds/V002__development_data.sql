-- CUSTOMERS

INSERT INTO customers (first_name,
                       last_name,
                       email,
                       phone)
VALUES ('Carlos', 'Ramirez', 'carlos@example.com', '5512345678'),
       ('Maria', 'Lopez', 'maria@example.com', '5523456789'),
       ('Juan', 'Hernandez', 'juan@example.com', '5534567890'),
       ('Ana', 'Martinez', 'ana@example.com', '5545678901'),
       ('Luis', 'Garcia', 'luis@example.com', '5556789012')
ON CONFLICT (email) DO NOTHING;


-- ADDRESSES

INSERT INTO addresses (customer_id,
                       address_type,
                       address_line,
                       city,
                       state,
                       postal_code,
                       country_code,
                       is_default)
SELECT c.customer_id,
       'shipping',
       v.address_line,
       v.city,
       v.state,
       v.postal_code,
       'MX',
       TRUE
FROM (VALUES ('carlos@example.com', 'Av. Reforma 100', 'Ciudad de Mexico', 'CDMX', '06600'),
             ('maria@example.com', 'Av. Insurgentes 200', 'Ciudad de Mexico', 'CDMX', '03100'),
             ('juan@example.com', 'Calle Hidalgo 50', 'Guadalajara', 'Jalisco', '44100'),
             ('ana@example.com', 'Av. Universidad 300', 'Monterrey', 'Nuevo Leon', '64000'),
             ('luis@example.com', 'Calle Juarez 80', 'Puebla', 'Puebla',
              '72000')) AS v(email, address_line, city, state, postal_code)
         JOIN customers c ON c.email = v.email
WHERE NOT EXISTS (SELECT 1
                  FROM addresses a
                  WHERE a.customer_id = c.customer_id
                    AND a.address_type = 'shipping'
                    AND a.is_default = TRUE);


-- PRODUCTS

INSERT INTO products (category_id,
                      sku,
                      product_name,
                      description,
                      unit_price)
SELECT c.category_id,
       v.sku,
       v.product_name,
       v.description,
       v.unit_price
FROM (VALUES ('Electronics', 'ELEC-001', 'Laptop Pro 15', 'Professional laptop', 18500.00::NUMERIC),
             ('Electronics', 'ELEC-002', 'Wireless Mouse', 'Wireless computer mouse', 450.00::NUMERIC),
             ('Electronics', 'ELEC-003', 'Mechanical Keyboard', 'Mechanical keyboard', 1200.00::NUMERIC),
             ('Clothing', 'CLOT-001', 'Basic T-Shirt', 'Cotton t-shirt', 250.00::NUMERIC),
             ('Clothing', 'CLOT-002', 'Denim Jeans', 'Classic denim jeans', 850.00::NUMERIC),
             ('Home', 'HOME-001', 'Coffee Maker', 'Automatic coffee maker', 1500.00::NUMERIC),
             ('Home', 'HOME-002', 'Desk Lamp', 'LED desk lamp', 650.00::NUMERIC),
             ('Sports', 'SPRT-001', 'Yoga Mat', 'Non-slip yoga mat',
              400.00::NUMERIC)) AS v(category_name, sku, product_name, description, unit_price)
         JOIN categories c ON c.category_name = v.category_name
ON CONFLICT (sku) DO NOTHING;


-- INVENTORY

INSERT INTO inventory (product_id, quantity_on_hand)
SELECT p.product_id, v.quantity
FROM (VALUES ('ELEC-001', 15),
             ('ELEC-002', 80),
             ('ELEC-003', 35),
             ('CLOT-001', 120),
             ('CLOT-002', 60),
             ('HOME-001', 25),
             ('HOME-002', 40),
             ('SPRT-001', 70)) AS v(sku, quantity)
         JOIN products p ON p.sku = v.sku
ON CONFLICT (product_id) DO NOTHING;


-- ORDERS

INSERT INTO orders (order_number,
                    customer_id,
                    shipping_address_id,
                    order_status,
                    subtotal,
                    tax_amount,
                    shipping_amount,
                    total_amount)
SELECT v.order_number,
       c.customer_id,
       a.address_id,
       v.order_status,
       v.subtotal,
       v.tax_amount,
       v.shipping_amount,
       v.subtotal + v.tax_amount + v.shipping_amount
FROM (VALUES ('ORD-2026-0001', 'carlos@example.com', 'pending', 19400.00::NUMERIC, 3104.00::NUMERIC, 150.00::NUMERIC),
             ('ORD-2026-0002', 'maria@example.com', 'confirmed', 1100.00::NUMERIC, 176.00::NUMERIC, 100.00::NUMERIC),
             ('ORD-2026-0003', 'juan@example.com', 'processing', 1500.00::NUMERIC, 240.00::NUMERIC, 100.00::NUMERIC),
             ('ORD-2026-0004', 'ana@example.com', 'delivered', 850.00::NUMERIC, 136.00::NUMERIC, 100.00::NUMERIC),
             ('ORD-2026-0005', 'luis@example.com', 'cancelled', 650.00::NUMERIC, 104.00::NUMERIC,
              100.00::NUMERIC)) AS v(order_number, email, order_status, subtotal, tax_amount, shipping_amount)
         JOIN customers c ON c.email = v.email
         JOIN addresses a
              ON a.customer_id = c.customer_id
                  AND a.address_type = 'shipping'
                  AND a.is_default = TRUE
ON CONFLICT (order_number) DO NOTHING;


-- ORDER ITEMS

INSERT INTO order_items (order_id,
                         product_id,
                         quantity,
                         unit_price)
SELECT o.order_id,
       p.product_id,
       v.quantity,
       v.unit_price
FROM (VALUES ('ORD-2026-0001', 'ELEC-001', 1, 18500.00::NUMERIC),
             ('ORD-2026-0001', 'ELEC-002', 2, 450.00::NUMERIC),
             ('ORD-2026-0002', 'CLOT-001', 1, 250.00::NUMERIC),
             ('ORD-2026-0002', 'CLOT-002', 1, 850.00::NUMERIC),
             ('ORD-2026-0003', 'HOME-001', 1, 1500.00::NUMERIC),
             ('ORD-2026-0004', 'CLOT-002', 1, 850.00::NUMERIC),
             ('ORD-2026-0005', 'HOME-002', 1, 650.00::NUMERIC)) AS v(order_number, sku, quantity, unit_price)
         JOIN orders o ON o.order_number = v.order_number
         JOIN products p ON p.sku = v.sku
ON CONFLICT (order_id, product_id) DO NOTHING;


-- PAYMENTS

INSERT INTO payments (order_id,
                      payment_reference,
                      payment_method,
                      payment_status,
                      amount,
                      payment_date)
SELECT o.order_id,
       v.payment_reference,
       v.payment_method,
       v.payment_status,
       v.amount,
       v.payment_date
FROM (VALUES ('ORD-2026-0001', 'PAY-0001', 'credit_card', 'pending', 22654.00::NUMERIC, NULL::TIMESTAMPTZ),
             ('ORD-2026-0002', 'PAY-0002', 'debit_card', 'completed', 1376.00::NUMERIC,
              CURRENT_TIMESTAMP - INTERVAL '5 days'),
             ('ORD-2026-0003', 'PAY-0003', 'bank_transfer', 'completed', 1840.00::NUMERIC,
              CURRENT_TIMESTAMP - INTERVAL '3 days'),
             ('ORD-2026-0004', 'PAY-0004', 'credit_card', 'completed', 1086.00::NUMERIC,
              CURRENT_TIMESTAMP - INTERVAL '10 days'),
             ('ORD-2026-0005', 'PAY-0005', 'debit_card', 'refunded', 854.00::NUMERIC,
              CURRENT_TIMESTAMP - INTERVAL '15 days')) AS v(order_number, payment_reference, payment_method,
                                                            payment_status, amount, payment_date)
         JOIN orders o ON o.order_number = v.order_number
ON CONFLICT (payment_reference) DO NOTHING;