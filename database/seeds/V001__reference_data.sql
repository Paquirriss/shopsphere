INSERT INTO categories (category_name, description)
VALUES ('Electronics', 'Electronic devices and accessories'),
       ('Clothing', 'Clothing and fashion products'),
       ('Home', 'Home and household products'),
       ('Sports', 'Sports and fitness products')
ON CONFLICT (category_name) DO NOTHING;