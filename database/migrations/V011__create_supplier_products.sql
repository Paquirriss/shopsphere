CREATE TABLE supplier_products
(
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id  BIGINT         NOT NULL REFERENCES suppliers (id),
    product_name VARCHAR(150)   NOT NULL,
    price        NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);