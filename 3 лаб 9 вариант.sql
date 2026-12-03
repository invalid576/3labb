
-- Лабораторная работа №3
-- Межтабличные связи
-- Вариант №9. Клиенты и заказы


-- ==========================================
-- 1. Проверка ссылочной целостности
-- ==========================================

SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'public'
AND table_name = 'orders';


-- ==========================================
-- 2. Нарушение ссылочной целостности
-- ==========================================

BEGIN;

ALTER TABLE orders
DROP CONSTRAINT fk_client;

INSERT INTO orders
(client_id, order_date, assembly_period,
 additional_info, delivery_address)
VALUES
(99, '2026-11-11', 3,
 'Проверочный заказ', 'Москва, ул. Новая, 1'),

(100, '2026-11-12', 5,
 'Проверочный заказ', 'Казань, ул. Мира, 2');

SELECT * FROM orders
ORDER BY order_id;

COMMIT;


-- ==========================================
-- 3. Левостороннее соединение (LEFT JOIN)
-- ==========================================

SELECT clients.*, orders.*
FROM clients
LEFT JOIN orders
ON clients.client_id = orders.client_id
ORDER BY clients.client_id, orders.order_id;


-- ==========================================
-- 4. Правостороннее соединение (RIGHT JOIN)
-- ==========================================

SELECT clients.*, orders.*
FROM clients
RIGHT JOIN orders
ON clients.client_id = orders.client_id
ORDER BY orders.order_id;


-- ==========================================
-- 5. Симметричное соединение (INNER JOIN)
-- ==========================================

SELECT clients.*, orders.*
FROM clients
INNER JOIN orders
ON clients.client_id = orders.client_id
ORDER BY orders.order_id;


-- ==========================================
-- 6. Выявление нарушения целостности
-- ==========================================

SELECT orders.*
FROM clients
RIGHT JOIN orders
ON clients.client_id = orders.client_id
WHERE clients.client_id IS NULL;


-- ==========================================
-- 7. Восстановление ссылочной целостности
-- ==========================================

BEGIN;

DELETE FROM orders
WHERE client_id IN (99, 100);

ALTER TABLE orders
ADD CONSTRAINT fk_client
FOREIGN KEY (client_id)
REFERENCES clients(client_id)
ON UPDATE CASCADE
ON DELETE CASCADE;

COMMIT;


-- ==========================================
-- 8. Проверка отсутствия нарушений
-- ==========================================

SELECT orders.*
FROM clients
RIGHT JOIN orders
ON clients.client_id = orders.client_id
WHERE clients.client_id IS NULL;


-- ==========================================
-- 9. Проверка восстановления внешнего ключа
-- ==========================================

SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'public'
AND table_name = 'orders'
AND constraint_type = 'FOREIGN KEY';


-- ==========================================
-- 10. Проверка количества записей
-- ==========================================

SELECT
    (SELECT COUNT(*) FROM clients) AS clients_count,
    (SELECT COUNT(*) FROM orders) AS orders_count;
