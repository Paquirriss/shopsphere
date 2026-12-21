CREATE TABLE addresses
(
    address_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id  BIGINT       NOT NULL,
    address_type VARCHAR(20)  NOT NULL,
    address_line VARCHAR(255) NOT NULL,
    city         VARCHAR(100) NOT NULL,
    state        VARCHAR(100),
    postal_code  VARCHAR(20),
    country_code CHAR(2)      NOT NULL,
    is_default   BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_addresses_customer
        FOREIGN KEY (customer_id)
            REFERENCES customers (customer_id),

    CONSTRAINT chk_addresses_type
        CHECK (address_type IN ('billing', 'shipping'))
);

CREATE INDEX idx_addresses_customer
    ON addresses (customer_id);