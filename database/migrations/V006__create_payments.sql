CREATE TABLE payments
(
    payment_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id          BIGINT         NOT NULL,
    payment_reference VARCHAR(100)   NOT NULL UNIQUE,
    payment_method    VARCHAR(30)    NOT NULL,
    payment_status    VARCHAR(20)    NOT NULL DEFAULT 'pending',
    amount            NUMERIC(12, 2) NOT NULL,
    currency          CHAR(3)        NOT NULL DEFAULT 'MXN',
    payment_date      TIMESTAMPTZ,
    created_at        TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
            REFERENCES orders (order_id),

    CONSTRAINT chk_payments_method
        CHECK (
            payment_method IN (
                               'credit_card',
                               'debit_card',
                               'bank_transfer',
                               'cash'
                )
            ),

    CONSTRAINT chk_payments_status
        CHECK (
            payment_status IN (
                               'pending',
                               'completed',
                               'failed',
                               'refunded'
                )
            ),

    CONSTRAINT chk_payments_amount
        CHECK (amount > 0)
);

CREATE INDEX idx_payments_order
    ON payments (order_id);