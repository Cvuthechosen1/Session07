DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customer;

CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date DATE
);

INSERT INTO customer (full_name, email, phone) VALUES 
('Vũ Đức Cường', 'cuong.vd240064@sis.hust.edu.vn', '0123456789'),
('Nguyen Van A', 'a@gmail.com', '0987654321'),
('Tran Thi B', 'b@gmail.com', '0111222333');

INSERT INTO orders (customer_id, total_amount, order_date) VALUES 
(1, 1500000, '2026-04-01'),
(2, 500000, '2026-04-05'),
(3, 2500000, '2026-04-10'),
(1, 1200000, '2026-05-01');

CREATE OR REPLACE VIEW v_order_summary AS
SELECT c.full_name, o.total_amount, o.order_date
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id;

SELECT * FROM v_order_summary;

CREATE OR REPLACE VIEW v_high_value_orders AS
SELECT order_id, customer_id, total_amount, order_date
FROM orders
WHERE total_amount >= 1000000;

UPDATE v_high_value_orders 
SET total_amount = 1300000 
WHERE order_id = 1;

SELECT * FROM v_high_value_orders;

CREATE OR REPLACE VIEW v_monthly_sales AS
SELECT 
    TO_CHAR(order_date, 'YYYY-MM') AS month,
    SUM(total_amount) AS total_revenue
FROM orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;

SELECT * FROM v_monthly_sales;

DROP VIEW IF EXISTS v_order_summary;