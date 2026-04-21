DROP TABLE IF EXISTS order_detail;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS customer;

CREATE TABLE customer (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    region VARCHAR(50)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date DATE,
    status VARCHAR(20)
);

CREATE TABLE product (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    category VARCHAR(50)
);

CREATE TABLE order_detail (
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES product(product_id),
    quantity INT
);

INSERT INTO customer (full_name, region) VALUES 
('Vũ Đức Cường', 'Hanoi'),
('Nguyen Van A', 'Hanoi'),
('Tran Thi B', 'Danang'),
('Le Van C', 'HCM'),
('Pham Thi D', 'HCM'),
('Hoang Van E', 'Can Tho');

INSERT INTO orders (customer_id, total_amount, order_date, status) VALUES 
(1, 5000000, '2026-04-01', 'Completed'),
(2, 3000000, '2026-04-02', 'Completed'),
(3, 4500000, '2026-04-03', 'Completed'),
(4, 8000000, '2026-04-04', 'Completed'),
(5, 2000000, '2026-04-05', 'Completed'),
(6, 1500000, '2026-04-06', 'Completed');

CREATE OR REPLACE VIEW v_revenue_by_region AS
SELECT c.region, SUM(o.total_amount) AS total_revenue
FROM customer c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.region;

SELECT * FROM v_revenue_by_region 
ORDER BY total_revenue DESC 
LIMIT 3;

CREATE OR REPLACE VIEW v_revenue_above_avg AS
SELECT region, total_revenue
FROM v_revenue_by_region
WHERE total_revenue > (SELECT AVG(total_revenue) FROM v_revenue_by_region);

SELECT * FROM v_revenue_above_avg;