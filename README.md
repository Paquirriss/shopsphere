# 🛒 ShopSphere — Database Architecture

Modelo de datos relacional y transaccional (**OLTP**) sobre **PostgreSQL 19** para gestionar clientes, catálogo,
inventario, órdenes y pagos con consistencia y reglas de integridad en base de datos.

---

## 1. Visión general

**ShopSphere** centraliza las operaciones diarias de e-commerce bajo un modelo relacional normalizado:

* Evita estados inválidos directamente en el motor de base de datos.
* Mantiene trazabilidad entre clientes, órdenes, ítems y pagos.
* Versiona los cambios de esquema con scripts SQL.

---

## 2. Entidades del modelo

- **Base de datos:** `shopsphere`
- **Schema:** `public`

| Tabla         | Responsabilidad                                 |
|:--------------|:------------------------------------------------|
| `customers`   | Datos y contacto de clientes.                   |
| `addresses`   | Direcciones de envío y facturación por cliente. |
| `categories`  | Clasificación de productos.                     |
| `products`    | Catálogo de productos disponibles.              |
| `inventory`   | Stock por producto.                             |
| `orders`      | Órdenes de compra de clientes.                  |
| `order_items` | Productos, cantidades y precios en cada orden.  |
| `payments`    | Transacciones de pago ligadas a una orden.      |

---

## 3. Diagrama Entidad-Relación (ER)

```mermaid
erDiagram
    customers ||--o{ addresses: "tiene"
    customers ||--o{ orders: "realiza"
    categories ||--o{ products: "agrupa"
    products ||--|| inventory: "controla"
    orders ||--o{ order_items: "contiene"
    products ||--o{ order_items: "aparece_en"
    orders ||--o{ payments: "recibe"

    customers {
        bigint id PK
        varchar email UK
        varchar full_name
        varchar phone
        timestamptz created_at
    }

    addresses {
        bigint id PK
        bigint customer_id FK
        varchar address_type
        varchar street
        varchar city
        varchar postal_code
        varchar country
    }

    categories {
        bigint id PK
        varchar name UK
        text description
    }

    products {
        bigint id PK
        bigint category_id FK
        varchar sku UK
        varchar name
        numeric price
        boolean is_active
    }

    inventory {
        bigint id PK
        bigint product_id FK, UK
        integer quantity_on_hand
        timestamptz updated_at
    }

    orders {
        bigint id PK
        bigint customer_id FK
        bigint shipping_address_id FK
        varchar order_number UK
        varchar status
        numeric total_amount
        timestamptz created_at
    }

    order_items {
        bigint id PK
        bigint order_id FK
        bigint product_id FK
        integer quantity
        numeric unit_price
    }

    payments {
        bigint id PK
        bigint order_id FK
        varchar payment_reference UK
        varchar payment_method
        varchar status
        numeric amount
        timestamptz paid_at
    }
```

## 4. Relaciones y cardinalidades

| Tabla padre  | Tabla hija    | Cardinalidad |
|:-------------|:--------------|:-------------|
| `customers`  | `addresses`   | `1:N`        |
| `customers`  | `orders`      | `1:N`        |
| `categories` | `products`    | `1:N`        |
| `products`   | `inventory`   | `1:1`        |
| `orders`     | `order_items` | `1:N`        |
| `products`   | `order_items` | `1:N`        |
| `orders`     | `payments`    | `1:N`        |

---

## 5. Reglas e integridad de datos

* **PK:** Columnas de identidad generadas en cada tabla principal.
* **FK:** Relacionan las tablas e impiden registros huérfanos.
* **UNIQUE:** Correo de cliente, SKU de producto, número de orden y referencia de pago.
* **CHECK:**
    * Precios e inventario mayor o igual a 0.
    * Cantidades en `order_items` mayor a 0.
    * Estados de órdenes y pagos limitados a valores válidos.

---

## 6. Versionamiento y estructura de migraciones

Los cambios de esquema se gestionan con archivos SQL secuenciales en Git y GitHub.

**Convención:** `V001__descripcion_del_cambio.sql`

```text
shopsphere-db/
  migrations/
    V001__create_customers.sql
    V002__create_addresses.sql
    V003__create_catalog.sql
    V004__create_inventory.sql
    V005__create_orders_and_items.sql
    V006__create_payments.sql
  seeds/
    dev_seed.sql
  checks/
    validation_queries.sql
  README.md
```

## 7. Datos de desarrollo (Seeds)

Datos ficticios para pruebas locales y práctica SQL sobre las 8 tablas (clientes, direcciones, catálogo, inventario,
órdenes, ítems y pagos).

> Solo para desarrollo y pruebas; no usar en producción.

---

## 8. Evolución y mejoras planificadas

* Automatización de migraciones con **Flyway**.
* Reserva y liberación de inventario en checkout.
* Transacciones explícitas en flujos multi-tabla.
* Auditoría de clientes y órdenes.
* Ciclo de vida de pagos más detallado.
* Optimización de consultas con `EXPLAIN` y `EXPLAIN ANALYZE`.
* Pruebas automatizadas de integridad.