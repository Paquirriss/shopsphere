ALTER TABLE supplier_products
    ADD CONSTRAINT uq_supplier_product
        UNIQUE (supplier_id, product_name);