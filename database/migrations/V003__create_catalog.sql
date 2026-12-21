CREATE TABLE categories
(
    category_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description   TEXT,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products
(
    product_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id    BIGINT         NOT NULL,
    sku            VARCHAR(50)    NOT NULL UNIQUE,
    product_name   VARCHAR(200)   NOT NULL,
    description    TEXT,
    unit_price     NUMERIC(12, 2) NOT NULL,
    product_status VARCHAR(20)    NOT NULL DEFAULT 'active',
    created_at     TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id)
            REFERENCES categories (category_id),

    CONSTRAINT chk_products_price
        CHECK (unit_price >= 0),

    CONSTRAINT chk_products_status
        CHECK (product_status IN ('active', 'inactive', 'discontinued'))
);

CREATE INDEX idx_products_category
    ON products (category_id);

CREATE INDEX idx_products_name
    ON products (product_name);