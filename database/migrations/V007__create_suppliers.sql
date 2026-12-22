CREATE TABLE suppliers
(
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL,
    email        VARCHAR(255) NOT NULL UNIQUE,
    phone        VARCHAR(20),
    country_code CHAR(2),
    created_at   TIMESTAMPTZ default now()
);