-- E-Commerce Sales, Customer Behaviour & Business Intelligence Analytics
-- Database: MySQL 8.0+
-- SQL-only portfolio project
-- WARNING: This script drops and recreates the four project tables.

CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(60),
    region VARCHAR(60),
    customer_segment VARCHAR(40)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60),
    brand VARCHAR(60),
    unit_price DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    payment_mode VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_details (
    order_detail_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers VALUES
(1,'Aisha Khan','Nagpur','West','Consumer'),
(2,'Rahul Sharma','Pune','West','Corporate'),
(3,'Priya Patel','Mumbai','West','Consumer'),
(4,'Arjun Mehta','Delhi','North','Home Office'),
(5,'Neha Verma','Bengaluru','South','Corporate');

INSERT INTO products VALUES
(101,'Laptop','Electronics','TechNova',55000.00),
(102,'Wireless Mouse','Accessories','ClickPro',800.00),
(103,'Office Chair','Furniture','ComfortLine',6500.00),
(104,'Smartphone','Electronics','TechNova',22000.00),
(105,'Notebook Pack','Stationery','WriteWell',250.00);

INSERT INTO orders VALUES
(1001,1,'2026-01-05','Delivered','UPI'),
(1002,2,'2026-01-08','Delivered','Card'),
(1003,1,'2026-02-11','Shipped','UPI'),
(1004,3,'2026-02-18','Delivered','Cash'),
(1005,4,'2026-03-02','Cancelled','Card'),
(1006,5,'2026-03-15','Delivered','UPI');

INSERT INTO order_details VALUES
(1,1001,101,1,55000.00),
(2,1001,102,2,800.00),
(3,1002,103,2,6500.00),
(4,1002,105,5,250.00),
(5,1003,104,1,22000.00),
(6,1004,102,3,800.00),
(7,1005,101,1,55000.00),
(8,1006,104,2,22000.00);

-- 1. View all customers
SELECT * FROM customers;

-- 2. Total sales across all order statuses
SELECT SUM(od.quantity * od.unit_price) AS total_sales
FROM order_details od;

-- 3. Delivered sales only
SELECT SUM(od.quantity * od.unit_price) AS delivered_sales
FROM order_details od
JOIN orders o ON o.order_id = od.order_id
WHERE o.order_status = 'Delivered';

-- 4. Top-selling products by quantity
SELECT p.product_name, SUM(od.quantity) AS units_sold
FROM products p
JOIN order_details od ON od.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC;

-- 5. Highest-value customers
SELECT c.customer_name, SUM(od.quantity * od.unit_price) AS customer_revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_details od ON od.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY customer_revenue DESC;

-- 6. Sales by product category
SELECT p.category, SUM(od.quantity * od.unit_price) AS category_revenue
FROM products p
JOIN order_details od ON od.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- 7. Delivered orders
SELECT * FROM orders WHERE order_status = 'Delivered';

-- 8. Product revenue ranking within each category
WITH product_revenue AS (
    SELECT p.category, p.product_name,
           SUM(od.quantity * od.unit_price) AS revenue
    FROM products p
    JOIN order_details od ON od.product_id = p.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT category, product_name, revenue,
       RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_revenue;

-- 9. Monthly sales trend
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       SUM(od.quantity * od.unit_price) AS monthly_revenue
FROM orders o
JOIN order_details od ON od.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- 10. Average order value
SELECT AVG(order_total) AS average_order_value
FROM (
    SELECT o.order_id, SUM(od.quantity * od.unit_price) AS order_total
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY o.order_id
) x;

-- 11. Customers spending above the average customer spend
WITH customer_spend AS (
    SELECT c.customer_id, c.customer_name,
           SUM(od.quantity * od.unit_price) AS spend
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT *
FROM customer_spend
WHERE spend > (SELECT AVG(spend) FROM customer_spend);

-- 12. KPI summary
SELECT COUNT(DISTINCT o.order_id) AS total_orders,
       COUNT(DISTINCT o.customer_id) AS ordering_customers,
       SUM(od.quantity * od.unit_price) AS gross_revenue,
       SUM(od.quantity) AS units_sold
FROM orders o
JOIN order_details od ON od.order_id = o.order_id;

-- 13. Revenue by region
SELECT c.region, SUM(od.quantity * od.unit_price) AS revenue
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_details od ON od.order_id = o.order_id
GROUP BY c.region
ORDER BY revenue DESC;

-- 14. Customer order frequency and segment
SELECT c.customer_name, c.customer_segment,
       COUNT(DISTINCT o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.customer_segment
ORDER BY order_count DESC;

-- 15. Customer value segmentation
WITH spend AS (
    SELECT c.customer_id, c.customer_name,
           COALESCE(SUM(od.quantity * od.unit_price), 0) AS revenue
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    LEFT JOIN order_details od ON od.order_id = o.order_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT customer_name, revenue,
       CASE WHEN revenue >= 50000 THEN 'High Value'
            WHEN revenue >= 10000 THEN 'Medium Value'
            ELSE 'Low Value' END AS value_segment
FROM spend;

-- 16. Dense rank of products by revenue
WITH product_revenue AS (
    SELECT p.product_name,
           SUM(od.quantity * od.unit_price) AS revenue
    FROM products p
    JOIN order_details od ON od.product_id = p.product_id
    GROUP BY p.product_id, p.product_name
)
SELECT product_name, revenue,
       DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM product_revenue;

-- 17. Month-over-month revenue change
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
           SUM(od.quantity * od.unit_price) AS revenue
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT sales_month, revenue,
       LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue,
       revenue - LAG(revenue) OVER (ORDER BY sales_month) AS revenue_change
FROM monthly;

-- 18. Cumulative revenue by month
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
           SUM(od.quantity * od.unit_price) AS revenue
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT sales_month, revenue,
       SUM(revenue) OVER (ORDER BY sales_month) AS cumulative_revenue
FROM monthly;

-- 19. Products with revenue above average product revenue
WITH product_revenue AS (
    SELECT p.product_id, p.product_name,
           SUM(od.quantity * od.unit_price) AS revenue
    FROM products p
    JOIN order_details od ON od.product_id = p.product_id
    GROUP BY p.product_id, p.product_name
)
SELECT *
FROM product_revenue
WHERE revenue > (SELECT AVG(revenue) FROM product_revenue);

-- 20. Order status summary
SELECT order_status, COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 21. Repeat customers (more than one order)
SELECT c.customer_name, COUNT(DISTINCT o.order_id) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT o.order_id) > 1;

-- 22. Product contribution to total revenue
WITH product_revenue AS (
    SELECT p.product_name,
           SUM(od.quantity * od.unit_price) AS revenue
    FROM products p
    JOIN order_details od ON od.product_id = p.product_id
    GROUP BY p.product_id, p.product_name
)
SELECT product_name, revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (), 2) AS revenue_contribution_pct
FROM product_revenue
ORDER BY revenue DESC;

-- 23. Customers with no delivered orders
SELECT c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.order_status = 'Delivered'
);

-- Note: Profit/margin cannot be calculated because product cost data is not included.
