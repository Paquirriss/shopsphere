# ShopSphere

Base de datos transaccional de comercio electrónico construida con **PostgreSQL**.

## Descripción general

**ShopSphere** es una plataforma simulada de comercio electrónico diseñada para practicar el diseño de bases de datos
relacionales y el desarrollo de consultas SQL.

## Stack tecnológico

- **PostgreSQL 19** — Motor de base de datos relacional
- **DataGrip** — Entorno de desarrollo y administración SQL
- **Git** — Control de versiones
- **GitHub** — Repositorio remoto y colaboración

## Módulos de la base de datos

- **Customers** — Clientes y perfiles de usuario
- **Addresses** — Direcciones de envío y facturación
- **Product Catalog** — Catálogo de productos, categorías y atributos
- **Inventory** — Control de existencias y movimientos de stock
- **Orders** — Cabecera y estado de pedidos
- **Order Items** — Detalle de artículos por pedido
- **Payments** — Transacciones, métodos y estados de pago

## Estructura del repositorio

| Ruta                   | Descripción                                               |
|:-----------------------|:----------------------------------------------------------|
| `docs/`                | Documentación general del proyecto.                       |
| `database/migrations/` | Scripts de evolución y control de esquema.                |
| `database/seeds/`      | Datos iniciales de referencia y datos de prueba.          |
| `database/queries/`    | Consultas SQL orientadas al negocio.                      |
| `database/tests/`      | Pruebas y validaciones de integridad de la base de datos. |
| `database/rollback/`   | Scripts para revertir cambios de esquema.                 |
| `scripts/`             | Utilidades y automatización para levantar el entorno.     |

## Primeros pasos

1. Crear la base de datos `shopsphere`.
2. Ejecutar las migraciones en orden de versión (`database/migrations/`).
3. Ejecutar los *seeds* de referencia (`database/seeds/`).
4. Ejecutar los *seeds* de desarrollo.
5. Correr las pruebas de la base de datos (`database/tests/`). eso.