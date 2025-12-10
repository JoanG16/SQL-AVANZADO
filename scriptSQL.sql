create table USERS(id SERIAL PRIMARY KEY, name VARCHAR(100) NOT NULL);

create table ORDERS(
id serial primary key,
user_id bigint not null references users(id) on delete cascade,
created_at timestamptz not null default now());

create table order_items (
id serial primary key,
order_id bigint not null references orders(id) on delete cascade,
product_name text not null,
qty int not null check (qty > 0),
price numeric(12,2) not null check (price>=0.00)

);

ALTER TABLE orders
ADD COLUMN total NUMERIC(12,2) NOT NULL DEFAULT 0.00;


INSERT INTO users (name) VALUES
('Ana'), ('Bruno'), ('Carla'), ('Diego'), ('Elena'), ('Fernando');

select * from  order_items
-- Órdenes en 2024 y en otros años para probar filtros por año
INSERT INTO orders (user_id, total, created_at) VALUES
(13, 0.00, '2024-01-15 10:00:00+00'),
(13, 0.00, '2024-03-22 12:30:00+00'),
(14, 0.00, '2024-06-05 09:15:00+00'),
(15, 0.00, '2023-11-11 14:20:00+00'),
(16, 0.00, '2024-09-01 18:00:00+00'),
(17, 0.00, '2024-12-02 08:45:00+00'),
(18, 0.00, '2022-07-07 07:00:00+00');


INSERT INTO order_items (order_id, product_name, qty, price) VALUES
(15, 'Producto A', 2, 10.00),
(15, 'Producto B', 1, 25.50),
(16, 'Producto C', 3, 5.00),
(17, 'Producto A', 1, 10.00),
(18, 'Producto D', 4, 12.00),
(19, 'Producto E', 2, 50.00),
(20, 'Producto F', 1, 100.00),
(21, 'Producto G', 1, 130.00);


WITH orders_2024 AS (
    SELECT
        o.id AS order_id,
        o.user_id,
        o.created_at
    FROM orders o
    WHERE EXTRACT(YEAR FROM o.created_at) = 2024
),
order_totals AS (
    SELECT
        oi.order_id,
        SUM(oi.qty * oi.price) AS amount,
        SUM(oi.qty) AS total_items
    FROM order_items oi
    GROUP BY oi.order_id
),
user_summary AS (
    SELECT
        u.id AS user_id,
        u.name,
        COUNT(o.order_id) AS total_orders,
        COALESCE(SUM(ot.amount), 0) AS total_spent,
        COALESCE(SUM(ot.total_items), 0) AS total_items
    FROM users u
    LEFT JOIN orders_2024 o     ON u.id = o.user_id
    LEFT JOIN order_totals ot   ON o.order_id = ot.order_id
    GROUP BY u.id, u.name
)

SELECT *
FROM user_summary
ORDER BY total_spent DESC
LIMIT 5;



CREATE OR REPLACE FUNCTION update_order_total()
RETURNS TRIGGER AS $$
BEGIN
    -- Volver a calcular el total de la orden
    UPDATE orders
    SET total = (
        SELECT SUM(oi.qty * oi.price)
        FROM order_items oi
        WHERE oi.order_id = NEW.order_id
    )
    WHERE id = NEW.order_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_order_total
AFTER INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_order_total();


INSERT INTO order_items (order_id, product_name, qty, price)
VALUES (15, 'Producto Extra', 2, 20.00);


SELECT id, total FROM orders;



--indice
CREATE INDEX idx_orders_user_date
ON orders (user_id, created_at);



EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE user_id = 13
AND created_at BETWEEN '2024-01-01' AND '2024-12-31';




