# Script SQL de pedidos

Este archivo contiene el script SQL completo

Está hecho en sintaxis de **PostgreSQL** y sirve para:
1. Crear la estructura relacional.
2. Meter datos de prueba.
3. Probar funcionalidades avanzadas (Triggers, Índices y CTEs).

---

## 1. Estructura y Relaciones

Se crean tres tablas con sus respectivas conexiones (`REFERENCES`):

| Tabla | Contenido | Conexión |
| :--- | :--- | :--- |
| **USERS** | Los clientes. | `id` (Clave Primaria). |
| **ORDERS** | Las órdenes que han hecho. | Se conecta a `USERS` por `user_id`. |
| **ORDER_ITEMS** | El detalle de los productos en cada orden. | Se conecta a `ORDERS` por `order_id`. |

**Dato:** Se usa `ON DELETE CASCADE`, así si borras una orden, se borran automáticamente todos sus ítems. También se añade la columna `total` a `ORDERS`.

## 2. Lo Avanzado (Funciones de Prueba)

El script no solo arma las tablas, sino que incluye ejemplos de código avanzado:

### a) Top 5 de Clientes (Usando CTEs)

Una consulta compleja al final te saca un ranking:

* **Objetivo:** Obtener el Top 5 de usuarios que más plata gastaron en el año **2024**.
* **Método:** Se usa la cláusula `WITH` (CTEs) para hacer la consulta por pasos (filtrar por año, sumar totales, agrupar por usuario), lo cual hace el código mucho más limpio que usar `subqueries` anidadas.

### b) Trigger para el Total de la Orden

Esto automatiza el cálculo.

* Se crea una función y un **Trigger** (`trg_update_order_total`).
* **Lo que hace:** Cada vez que metes un `ORDER_ITEM`, el trigger se dispara y automáticamente recalcula y actualiza el campo `total` de la tabla `ORDERS` a la que pertenece ese ítem.

### c) Índice Compuesto para Optimizar

Se incluye un índice para acelerar las búsquedas comunes.

* **Índice:** `idx_orders_user_date` sobre las columnas `ORDERS (user_id, created_at)`.
* **Para qué sirve:** Acelera muchísimo cuando buscas órdenes de un `user_id` específico en un rango de `created_at` (fecha).
* El `EXPLAIN ANALYZE` que está al final te permite verificar que el sistema está usando este índice para esa consulta.
