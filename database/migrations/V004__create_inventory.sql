CREATE TABLE inventory
(
    inventory_id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id        BIGINT      NOT NULL UNIQUE,
    quantity_on_hand  INTEGER     NOT NULL DEFAULT 0,
    quantity_reserved INTEGER     NOT NULL DEFAULT 0,
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id)
            REFERENCES products (product_id),

    CONSTRAINT chk_inventory_on_hand
        CHECK (quantity_on_hand >= 0),

    CONSTRAINT chk_inventory_reserved
        CHECK (
            quantity_reserved >= 0
                AND quantity_reserved <= quantity_on_hand
            )
);