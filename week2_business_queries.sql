USE SQLDEMO4;
GO
/*
SQL Practice – Week 2
Topics:
- JOIN
- GROUP BY
- Aggregations

Dataset: E-commerce sample dataset
Total queries: ~20
*/
--Tính tổng số orders của mỗi customer
SELECT c.customer_name,
		COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
	ON c.customer_id = o.customer_id
GROUP BY c.customer_name
GO
-- Cách 1: dùng DISTINCT
SELECT c.customer_name,
		COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o
	ON c.customer_id = o.customer_id
LEFT JOIN order_items oi
	ON o.order_id = oi.order_id
GROUP BY c.customer_name
GO
-- Cách 2: Aggregate trước rồi mới join
SELECT c.customer_name,
		o.total_orders
FROM customers c
LEFT JOIN (
	SELECT customer_id,
			COUNT(*) AS total_orders
	FROM orders
	GROUP BY customer_id
) o
	ON c.customer_id = o.customer_id
-- Tính tổng revenue của mỗi customer
SELECT c.customer_name,
		ISNULL(SUM(oi.quantity*oi.unit_price),0) AS total_revenue
FROM customers c
LEFT JOIN orders o
	ON c.customer_id = o.customer_id
LEFT JOIN order_items oi
	ON o.order_id = oi.order_id
GROUP BY c.customer_name
ORDER BY c.customer_name
GO
-- Tính số khách hàng đã mua hàng
SELECT COUNT(DISTINCT o.customer_id) AS total_customers
FROM customers c
LEFT JOIN orders o
	ON c.customer_id= o.customer_id
GO
-- Tính tổng số sản phẩm đã bán
SELECT SUM(quantity) AS total_quantity
FROM order_items
GO

-- Tính revenue mỗi order
SELECT order_id,
		SUM(quantity*unit_price) AS total_revenue
FROM order_items
GROUP BY order_id
ORDER BY total_revenue DESC;
GO

-- Tính revenue theo tháng
SELECT YEAR(o.order_date) AS year,
		MONTH(o.order_date) AS month,
		SUM(oi.quantity*oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi
	ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_date) ,
		MONTH(o.order_date)
ORDER BY year,
		month

-- Tính số khách mua mỗi category
SELECT c.category_name,
       COUNT(DISTINCT o.customer_id) AS total_customers
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
JOIN categories c
    ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_customers DESC;

-- Tính số orders chứa mỗi category
SELECT cte.category_name,
		COUNT(DISTINCT oi.order_id) AS total_orders
FROM order_items oi
JOIN products p
	ON oi.product_id = p.product_id
JOIN categories cte
	ON p.category_id = cte.category_id
GROUP BY cte.category_name;

-- Tính số sản phẩm khác nhau mỗi customer đã mua
SELECT o.customer_id,
		COUNT(DISTINCT p.product_id) AS total_products
FROM order_items oi
JOIN orders o
	ON oi.order_id = o.order_id
JOIN products p
	ON oi.product_id = p.product_id
GROUP BY o.customer_id

-- Tính số customers mua trong mỗi tháng
SELECT YEAR(order_date) AS year,
		MONTH(order_date) AS month,
		COUNT(DISTINCT customer_id) AS total_customers
FROM orders 
GROUP BY  YEAR(order_date),
		MONTH(order_date)
ORDER BY year,month
GO

-- Tính revenue theo category
SELECT cte.category_name,
		SUM(oi.quantity*oi.unit_price) AS revenue
FROM order_items oi
JOIN products p 
	ON oi.product_id = p.product_id
JOIN categories cte
	ON p.category_id = cte.category_id
GROUP BY cte.category_name
ORDER BY revenue DESC;
GO
--Tính TOP 5 customers theo revenue
SELECT TOP 5 o.customer_id,
		SUM(oi.quantity*oi.unit_price) AS revenue
FROM order_items oi
JOIN orders o
	ON oi.order_id = o.order_id
GROUP BY o.customer_id
ORDER BY revenue DESC;
GO
-- Tính số order trung bình mỗi customer
SELECT CAST(COUNT(*) * 1.0 / COUNT(DISTINCT customer_id) AS DECIMAL(5,2)) 
       AS avg_order_per_customer
FROM orders;
GO

-- Tính conversion rate
-- = customers có order / tổng customer
SELECT 
CAST(
    COUNT(DISTINCT customer_id) * 1.0 /
    (SELECT COUNT(*) FROM customers)
AS DECIMAL(5,2)) AS conversion_rate
FROM orders; -- cái này chuẩn, sài subquery hay

-- Tính revenue của order đầu tiên của mỗi customer
WITH first_orders AS (
    SELECT order_id,
           customer_id,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY order_date
           ) AS rn
    FROM orders
)

SELECT fo.order_id,
       fo.customer_id,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM first_orders fo
JOIN order_items oi
     ON fo.order_id = oi.order_id
WHERE fo.rn = 1
GROUP BY fo.order_id, fo.customer_id;
-- Dùng window function ROW_NUMBER()

-- Tính số ngày active của mỗi customer
-- MAX(order_date) - MIN(order_date)
SELECT customer_id,
		DATEDIFF(DAY, MIN(order_date), MAX(order_date)) AS active_days
FROM orders
GROUP BY customer_id
ORDER BY customer_id,active_days;
GO
--DATEDIFF(): tính khoảng cách các mốc tgian, 
--DATEDIFF(UNIT, start_date, end_date)

-- Tính avg number of products per order
SELECT CAST(SUM(quantity)*1.0 / COUNT(DISTINCT order_id) AS DECIMAL(5,2)) AS avg_products_per_order
FROM order_items
