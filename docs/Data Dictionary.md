# 📖 ShopSphere — Diccionario de Datos

Documentación de columnas, tipos de dato, restricciones y descripciones para las **8 tablas** del esquema `public` en la
base de datos `shopsphere` (**PostgreSQL 19**).

---

## Tabla de contenidos

- [1. `customers`](#1-customers)
- [2. `addresses`](#2-addresses)
- [3. `categories`](#3-categories)
- [4. `products`](#4-products)
- [5. `inventory`](#5-inventory)
- [6. `orders`](#6-orders)
- [7. `order_items`](#7-order_items)
- [8. `payments`](#8-payments)

---

## 1. `customers`

Almacena la información principal y de contacto de los clientes.

| Columna      | Tipo de dato  | Restricciones / Claves               | Descripción                                                                    |
|:-------------|:--------------|:-------------------------------------|:-------------------------------------------------------------------------------|
| `id`         | `bigint`      | `PK`, `GENERATED ALWAYS AS IDENTITY` | Identificador único del cliente.                                               |
| `email`      | `varchar`     | `NOT NULL`, `UNIQUE`                 | Correo electrónico del cliente; se usa como identificador de negocio y acceso. |
| `full_name`  | `varchar`     | `NOT NULL`                           | Nombre completo del cliente.                                                   |
| `phone`      | `varchar`     | `NULL`                               | Teléfono de contacto del cliente.                                              |
| `created_at` | `timestamptz` | `NOT NULL`, `DEFAULT now()`          | Fecha y hora de registro del cliente con zona horaria.                         |

---

## 2. `addresses`

Registra las direcciones de envío y facturación asociadas a cada cliente.

| Columna        | Tipo de dato | Restricciones / Claves               | Descripción                                           |
|:---------------|:-------------|:-------------------------------------|:------------------------------------------------------|
| `id`           | `bigint`     | `PK`, `GENERATED ALWAYS AS IDENTITY` | Identificador único de la dirección.                  |
| `customer_id`  | `bigint`     | `FK -> customers(id)`, `NOT NULL`    | Cliente propietario de la dirección.                  |
| `address_type` | `varchar`    | `NOT NULL`, `CHECK`                  | Tipo de dirección (por ejemplo: envío o facturación). |
| `street`       | `varchar`    | `NOT NULL`                           | Calle y número de la dirección.                       |
| `city`         | `varchar`    | `NOT NULL`                           | Ciudad o alcaldía/municipio.                          |
| `postal_code`  | `varchar`    | `NOT NULL`                           | Código postal.                                        |
| `country`      | `varchar`    | `NOT NULL`                           | País de la dirección.                                 |

---

## 3. `categories`

Clasifica los productos del catálogo en categorías.

| Columna       | Tipo de dato | Restricciones / Claves               | Descripción                          |
|:--------------|:-------------|:-------------------------------------|:-------------------------------------|
| `id`          | `bigint`     | `PK`, `GENERATED ALWAYS AS IDENTITY` | Identificador único de la categoría. |
| `name`        | `varchar`    | `NOT NULL`, `UNIQUE`                 | Nombre de la categoría.              |
| `description` | `text`       | `NULL`                               | Descripción general de la categoría. |

---

## 4. `products`

Almacena los productos disponibles en el catálogo de la tienda.

| Columna       | Tipo de dato | Restricciones / Claves               | Descripción                                                      |
|:--------------|:-------------|:-------------------------------------|:-----------------------------------------------------------------|
| `id`          | `bigint`     | `PK`, `GENERATED ALWAYS AS IDENTITY` | Identificador único del producto.                                |
| `category_id` | `bigint`     | `FK -> categories(id)`, `NOT NULL`   | Categoría a la que pertenece el producto.                        |
| `sku`         | `varchar`    | `NOT NULL`, `UNIQUE`                 | Código único de referencia de inventario (*Stock Keeping Unit*). |
| `name`        | `varchar`    | `NOT NULL`                           | Nombre comercial del producto.                                   |
| `price`       | `numeric`    | `NOT NULL`, `CHECK (price >= 0)`     | Precio unitario del producto; no puede ser negativo.             |
| `is_active`   | `boolean`    | `NOT NULL`, `DEFAULT true`           | Indica si el producto está activo y disponible para venta.       |

---

## 5. `inventory`

Controla el stock disponible por producto en una relación uno a uno (`1:1`) con `products`.

| Columna            | Tipo de dato  | Restricciones / Claves                      | Descripción                                                            |
|:-------------------|:--------------|:--------------------------------------------|:-----------------------------------------------------------------------|
| `id`               | `bigint`      | `PK`, `GENERATED ALWAYS AS IDENTITY`        | Identificador único del registro de inventario.                        |
| `product_id`       | `bigint`      | `FK -> products(id)`, `UNIQUE`, `NOT NULL`  | Producto asociado; único por producto para mantener la relación `1:1`. |
| `quantity_on_hand` | `integer`     | `NOT NULL`, `CHECK (quantity_on_hand >= 0)` | Unidades disponibles en existencia; no puede ser negativo.             |
| `updated_at`       | `timestamptz` | `NOT NULL`, `DEFAULT now()`                 | Última fecha y hora en que se actualizó el stock.                      |

---

## 6. `orders`

Registra las órdenes de compra generadas por los clientes.

| Columna               | Tipo de dato  | Restricciones / Claves                  | Descripción                                                 |
|:----------------------|:--------------|:----------------------------------------|:------------------------------------------------------------|
| `id`                  | `bigint`      | `PK`, `GENERATED ALWAYS AS IDENTITY`    | Identificador único de la orden.                            |
| `customer_id`         | `bigint`      | `FK -> customers(id)`, `NOT NULL`       | Cliente que realizó la orden.                               |
| `shipping_address_id` | `bigint`      | `FK -> addresses(id)`, `NOT NULL`       | Dirección de envío asignada a la orden.                     |
| `order_number`        | `varchar`     | `NOT NULL`, `UNIQUE`                    | Folio o código único legible de la orden.                   |
| `status`              | `varchar`     | `NOT NULL`, `CHECK`                     | Estado actual de la orden dentro de los valores permitidos. |
| `total_amount`        | `numeric`     | `NOT NULL`, `CHECK (total_amount >= 0)` | Monto total de la orden.                                    |
| `created_at`          | `timestamptz` | `NOT NULL`, `DEFAULT now()`             | Fecha y hora de creación de la orden.                       |

---

## 7. `order_items`

Detalla cada producto incluido dentro de una orden, junto con su cantidad y precio al momento de la compra.

| Columna      | Tipo de dato | Restricciones / Claves                | Descripción                                            |
|:-------------|:-------------|:--------------------------------------|:-------------------------------------------------------|
| `id`         | `bigint`     | `PK`, `GENERATED ALWAYS AS IDENTITY`  | Identificador único del renglón o ítem de la orden.    |
| `order_id`   | `bigint`     | `FK -> orders(id)`, `NOT NULL`        | Orden a la que pertenece el ítem.                      |
| `product_id` | `bigint`     | `FK -> products(id)`, `NOT NULL`      | Producto incluido en la orden.                         |
| `quantity`   | `integer`    | `NOT NULL`, `CHECK (quantity > 0)`    | Cantidad de unidades compradas; debe ser mayor a cero. |
| `unit_price` | `numeric`    | `NOT NULL`, `CHECK (unit_price >= 0)` | Precio unitario registrado al momento de la compra.    |

---

## 8. `payments`

Registra las transacciones y movimientos de pago asociados a una orden.

| Columna             | Tipo de dato  | Restricciones / Claves               | Descripción                                                 |
|:--------------------|:--------------|:-------------------------------------|:------------------------------------------------------------|
| `id`                | `bigint`      | `PK`, `GENERATED ALWAYS AS IDENTITY` | Identificador único del registro de pago.                   |
| `order_id`          | `bigint`      | `FK -> orders(id)`, `NOT NULL`       | Orden asociada al pago.                                     |
| `payment_reference` | `varchar`     | `NOT NULL`, `UNIQUE`                 | Referencia o folio único de la transacción de pago.         |
| `payment_method`    | `varchar`     | `NOT NULL`                           | Método utilizado para pagar (tarjeta, transferencia, etc.). |
| `status`            | `varchar`     | `NOT NULL`, `CHECK`                  | Estado del pago dentro de los valores permitidos.           |
| `amount`            | `numeric`     | `NOT NULL`, `CHECK (amount >= 0)`    | Monto del pago registrado.                                  |
| `paid_at`           | `timestamptz` | `NULL`                               | Fecha y hora en que se concretó el pago.                    |