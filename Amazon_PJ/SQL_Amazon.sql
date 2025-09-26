
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS shippings;

DROP TABLE IF EXISTS payments;

DROP TABLE IF EXISTS shippings;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS sellers;

DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS category;

------------------------------------------------------------------------------------------
CREATE TABLE category(
category_id INT	PRIMARY KEY,
category_name VARCHAR(20)
);

CREATE TABLE customers (
customer_id INT PRIMARY KEY,
first_name VARCHAR(20),
last_name	VARCHAR(20),
state VARCHAR(20),
address VARCHAR(5) DEFAULT ('xxxx')
);

CREATE TABLE sellers (
seller_id INT PRIMARY KEY,
seller_name VARCHAR(25),
origin VARCHAR(5)
);
----products table
CREATE TABLE products (
product_id	INT PRIMARY KEY,
product_name	VARCHAR(50),
price	FLOAT,
cogs	FLOAT,
category_id		INT,	-- FK
FOREIGN KEY (category_id) REFERENCES category(category_id)
);

CREATE TABLE orders (
order_id INT	PRIMARY KEY,
order_date DATE,
customer_id INT, --FK,
seller_id INT, --FK,
order_status VARCHAR(15),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
FOREIGN KEY	(seller_id) REFERENCES sellers(seller_id)
);

CREATE TABLE order_items (
order_item_id	INT PRIMARY KEY,
order_id	INT,
product_id	INT,
quantity	INT,
price_per_unit	FLOAT,
FOREIGN KEY (order_id) REFERENCES orders(order_id),
FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments(
payment_id	INT PRIMARY KEY,
order_id INT,
payment_date DATE,
payment_status VARCHAR(20),
FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE shippings(
shipping_id	INT PRIMARY KEY,
order_id INT,
shipping_date DATE,
return_date	DATE,
shipping_providers	VARCHAR(15),
delivery_status	VARCHAR(15),
FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE inventory
(
inventory_id	INT PRIMARY KEY,
product_id	INT,
stock	INT,
warehouse_id	INT,
last_stock_date	DATE,
FOREIGN KEY (product_id) REFERENCES products(product_id)
);
-----------------------------------------------
INSERT INTO category VALUES
(1, 'Electronics'),
(2, 'Clothing'),
(3, 'Home'),
(4, 'Pet Supplies'),
(5, 'Toys'),
(6,'Sports');

INSERT INTO customers VALUES
(101, 'John', 'Doe', 'Texas', 'A123'),
(102, 'Jane', 'Smith', 'California', 'B456'),
(103, 'Alice', 'Johnson', 'Texas', 'C789'),
(104, 'Bob', 'Brown', 'Florida', 'D012'),
(105, 'Emma', 'Davis', 'Nevada', 'E345');

INSERT INTO customers (customer_id, first_name, last_name, state)
VALUES (106, 'Bobby', 'Darius', 'Nevada');


INSERT INTO sellers VALUES
(201, 'BestBuy', 'UK'),
(202, 'Amazon', 'China'),
(203, 'Walmart', 'US'),
(204, 'Target', 'US');


INSERT INTO products VALUES
(301, 'iPhone 14', 999.99, 600.00, 1),
(302, 'T-shirt', 19.99, 5.00, 2),
(303, 'Vacuum Cleaner', 120.00, 70.00, 3),
(304, 'Basketball', 25.00, 10.00, 4),
(305, 'Harry Potter', 15.00, 3.00, 5);


INSERT INTO orders VALUES
(401, '2023-01-10', 101, 201, 'Delivered'),
(402, '2023-01-12', 102, 202, 'Cancelled'),
(403, '2023-02-15', 103, 202, 'Delivered'),
(404, '2023-03-01', 104, 203, 'Shipped'),
(405, '2023-04-01', 105, 204, 'Returned');


INSERT INTO order_items VALUES
(501, 401, 301, 1, 999.99),
(502, 401, 305, 2, 15.00),
(503, 402, 302, 3, 19.99),
(504, 403, 303, 1, 120.00),
(505, 404, 304, 2, 25.00),
(506, 405, 301, 1, 999.99);


INSERT INTO payments VALUES
(601, 401, '2023-01-11', 'Paid'),
(602, 402, '2023-01-13', 'Failed'),
(603, 403, '2023-02-16', 'Paid'),
(604, 404, '2023-03-02', 'Pending'),
(605, 405, '2023-04-02', 'Refunded');


INSERT INTO shippings VALUES
(701, 401, '2023-01-12', NULL, 'FedEx', 'Delivered'),
(702, 402, NULL, NULL, NULL, 'Cancelled'),
(703, 403, '2023-02-17', NULL, 'UPS', 'Delivered'),
(704, 404, '2023-03-03', NULL, 'USPS', 'In Transit'),
(705, 405, '2023-04-03', '2023-04-10', 'DHL', 'Returned');


INSERT INTO inventory VALUES
(801, 301, 10, 1, '2023-04-01'),
(802, 302, 50, 2, '2023-04-05'),
(803, 303, 30, 1, '2023-03-20'),
(804, 304, 20, 3, '2023-03-15'),
(805, 305, 100, 2, '2023-04-10');

--------------------------------------------------
SELECT * FROM category;
SELECT * FROM customers;
SELECT * FROM inventory;
SELECT * FROM order_items;
SELECT * FROM orders;
SELECT * FROM payments;
SELECT * FROM products;
SELECT * FROM shippings;
SELECT * FROM sellers;

SELECT DISTINCT payment_status
FROM  payments;

SELECT * FROM shippings
WHERE return_date IS NOT NULL;

-----405
SELECT *
FROM orders
WHERE order_id = 405;

SELECT *
FROM payments
WHERE order_id = 405;
--------------------------------------------------------------
--1. TOP Selling Products	Query the top 10 products by total sales value.
-- Challenge: Include product name, total quantity sold and total sales value


SELECT * FROM order_items;

WITH pid_table AS (
	SELECT product_id, SUM(quantity) as totq ,SUM(quantity *price_per_unit) as tot
	FROM order_items 
	GROUP BY product_id
) SELECT product_name, p.product_id, p.totq,p.tot
FROM pid_table as p, products as pr
WHERE p.product_id = pr.product_id;

SELECT* FROM order_items;
SELECT * FROM orders;

---------------------------
ALTER TABLE order_items
ADD total_sale FLOAT;
UPDATE order_items
SET total_sale = quantity * price_per_unit;

SELECT * FROM order_items;



SELECT 
	oi.product_id,
	p.product_name,
	SUM(quantity) AS tot_quantity,
	SUM(oi.total_sale) as total_sale,
	COUNT(o.order_id) as total_orders
FROM orders as o
JOIN
order_items as oi
ON oi.order_id = o.order_id
JOIN
products as p
ON p.product_id =oi.product_id
GROUP BY oi.product_id,p.product_name
ORDER BY SUM(oi.total_sale) DESC;

--2. Revenue by Category
--Calculate total_revenue generated by each product category,
--Include percentage contribution of each categor to total_revenue.


SELECT p.category_id,c.category_name, SUM(oi.total_sale) as revenue
FROM
products as p 
JOIN category AS c
ON p.category_id = c.category_id
JOIN order_items as oi
ON p.product_id = oi.product_id
GROUP BY p.category_id, c.category_name;

SELECT * FROM order_items;
SELECT * FROM orders;

--Q3. Average Order Value
--compute the average order value for each customer.
--challenge: Include only customers with more than 5 orders.
--customer name , cus_id, 

SELECT c.customer_id,
	CONCAT(c.first_name,' ',c.last_name) as full_name,
	SUM (total_sale)/ COUNT(o.order_id),
	COUNT (o.order_id) as total_orders -- filters
FROM orders as o
JOIN customers as c
ON c.customer_id = o.customer_id
JOIN order_items as oi
ON oi.order_id = o.order_id
GROUP BY c.customer_id, CONCAT(c.first_name,' ',c.last_name);
--HAVING COUNT (o.order_id)>=5;

--Q4. Monthly Sales Trend
--Query monthly total_sales over the past year,
--Challenge: Display the sales trend, grouping by month, return current_month sale, last monthsale;
select * from orders

SELECT 
year,
month,
tot_sale as current_month_sale,
LAG(tot_sale,1) OVER (ORDER BY year,month) as last_month_sale
FROM
(
SELECT 
	MONTH(order_date) AS month,
	YEAR (order_date) AS year,
	ROUND(SUM(total_sale),2) as tot_sale
FROM orders as o
JOIN order_items as oi
ON o.order_id = oi.order_id
WHERE order_date >= DATEADD(YEAR,-3,GETDATE())
GROUP BY YEAR (order_date),MONTH(order_date)

) AS t1
ORDER BY year,month;

---Q5. customers with no purchases
---find customers who have registered but never placed an order.
---List customer details and the time since their registration.

SELECT * FROM orders;
SELECT * FROM customers;

SELECT c.customer_id
FROM customers as c
WHERE customer_id not in (
	SELECT customer_id
	from orders
);

--or
SElECT *
FROM customers as c
LEFT JOIN
orders as o
ON o.customer_id = c.customer_id
WHERE o.customer_id IS NULL;



---Q6. Best_Selling Categories by State
--Identify the best-selling product category for each state.
--Challenge: Include the total sales for that category within each state.
SELECT state,category_id,SUM(total_sale)as tot,
RANK() OVER(PARTITION BY state order by SUM(total_sale) DESC) as rank
FROM customers AS o
JOIN orders as od
ON o.customer_id = od.customer_id
JOIN order_items as oi
ON od.order_id = oi.order_id
JOIN products as p
ON oi.product_id = p.product_id
GROUP BY state,category_id
order by state ;

---7. customer lifetime value(CLTV)
---calculate the total value of orders placed by each customer over their lifetime,
---challenge: Rank customers based on their CLTV.
SELECT c.customer_id, SUM(total_sale) as tot,
RANK() OVER(order by SUM(total_sale)DESC) as rank
FROM orders as od
JOIN customers as c
ON od.customer_id = c.customer_id
JOIN order_items as oi
ON od.order_id = oi.order_id
GROUP BY c.customer_id;


----8 Inventory Stock Alerts
--Query products with stock levels below a certain threshold (e.g. less than 10 units).
--challenge: include last restock date and warehouse information.
SELECT * FROM inventory
WHERE stock <= 10;

----9. Shipping Delays
---Identify orders where the shipping date is later than 7 days after the order date.
---Challeng: include customer, order details, and delivery provider.
SELECT * FROM shippings;
SELECT * FROM orders;

SELECT * ,
DATEDIFF(DAY,order_date,shipping_date ) as diff
FROM orders as o
JOIN shippings as s
ON o.order_id = s.order_id
JOIN customers as c
ON c.customer_id = o.customer_id
WHERE DATEDIFF(DAY,order_date,shipping_date )>1;


----10. Payment Success Rate
--Calculate the percentage of successful payments across all orders.
--Challenge: Include breakdowns by paymentstatus (e.g. failed,pending).
SELECT p.payment_status,
	COUNT(*) AS TOTAL_CNT,
	CAST(COUNT(*)AS DECIMAL(10,2))/CAST((SELECT COUNT(*) FROM payments)AS decimal(10,2)) as proportion
FROM orders as o
JOIN payments as p
ON o.order_id = p.order_id
group by p.payment_status;

--11. TOP perfoming Sellers
--Find the top 5 sellers based on total sales value.
--challenge: Include both successful and failed orders, and display their percentage of successful orders.
SELECT * FROM sellers;

SELECT* FROM orders;

--top 5
WITH top_sellers AS(
SELECT s.seller_id,
	s.seller_name,
	SUM(total_sale) as tot_s
FROM orders as o
JOIN sellers as s
ON o.seller_id = s.seller_id
JOIN order_items as oi
ON o.order_id = oi.order_id
WHERE order_status NOT IN ('cancelled','returned')
GROUP BY s.seller_id, s.seller_name

),seller_report as(
SELECT 
	s.seller_id,
	ts.seller_name,
	order_status,
	COUNT(*) as seller_stat_cnt
FROM orders as o1
JOIN sellers as s
on o1.seller_id = s.seller_id
JOIN top_sellers as ts
ON ts.seller_id = o1.seller_id
GROUP BY s.seller_id, ts.seller_name,order_status
) SELECT 
	seller_id,
	seller_name,
	SUM (CASE WHEN order_status ='Delivered'THEN seller_stat_cnt ELSE 0  END) as completed_orders,
	SUM (CASE WHEN order_status ='Cancelled'THEN seller_stat_cnt ELSE 0  END) as camcelled_orders,
	SUM (seller_stat_cnt) as tot_orders,
	ROUND(
	100*SUM (CASE WHEN order_status ='Delivered'THEN seller_stat_cnt ELSE 0  END) 
	/NULLIF(SUM (seller_stat_cnt) ,0),2) AS completed_percent

FROM seller_report
GROUP BY seller_id,
	seller_name;

--12. Product profit Margin
--Calculate the profit margin for each product (diffrerence between price and cost of goods sold).
--Challenge: Rank products by their profit margin, showing highest to lowest.
SELECT product_id,
	(price - cogs) as profit,
	RANK() OVER(ORDER by (price - cogs)DESC)
FROM products;

--13. Most Returned Porducts
--Query the top 10 products by the number of returns.
--Challenge_ Display the return rate as a percentage of total unit sold for each product.

SELECT 
	p.product_id,
	p.product_name,
	COUNT(*) as tot_unit_sold,
	sum(CASE WHEN o.order_status = 'Returned' THEN 1 ELSE 0 END) as total_returned,
	ROUND(100*sum(CASE WHEN o.order_status = 'Returned' THEN 1 ELSE 0 END) /COUNT(*)  ,2)as return_percent
FROM order_items as oi
JOIN 
products as p
ON oi.product_id = p.product_id
JOIN orders as o
ON oi.order_id = o.order_id
group by p.product_id,p.product_name;
---COUNT FROM oi means tot orders sold


--Q15 Inactive Sellers
--Identify sellers who haven't made any sales in the last 6 months.
--Challenge: Show the last sale date and total sales from those sellers.
SELECT * FROM sellers;
SELECT * FROM orders;
SELECT * FROM order_items;

SELECT *
FROM orders as o
WHERE order_date < DATEADD(month,-6,GETDATE());

--Q16 Identify customers into returning or new
--if the customer has done more than 5 return categorize them as returning otherwise new
--Challenge: List customers id, name, total orders, total returns
SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM order_items;

SELECT 
	CONCAT(c.first_name,' ',c.last_name) as c_full_name,
	COUNT(o.order_id) as total_orders,
	SUM(CASE WHEN o.order_status = 'Returned' THEN 1 ELSE 0 END) as total_return
FROM customers as c
JOIN orders as o
ON c.customer_id = o.customer_id
JOIN order_items as oi
ON o.order_id = oi.order_id
GROUP BY CONCAT(c.first_name,' ',c.last_name);

--17. TOP 5 customers by Orders in Each State
--Identify the top 5 customers with the highest number of orders for each state,
--Challenge: Include the number of orders and total sales for each customer.

SELECT state, c.customer_id,COUNT(order_id)as num_orders
FROM customers as c
JOIN orders as o
ON o.customer_id = c.customer_id
GROUP BY state,c.customer_id
ORDER BY COUNT(order_id)DESC;

--18 Revenue by Shipping Provier
--Calculate the total revenue handled by aech shipping provider,
--Challenge : include the total number of orders handled and the average delivery time for each provider.
SELECT * FROM shippings;

SELECT 
shipping_id, SUM(total_sale) as tot_s, count(o.order_id) as num_orders, AVG(DATEDIFF(day,shipping_date,return_date))
FROM orders as o
JOIN order_items as oi
ON o.order_id = oi.order_id
JOIN shippings as s
ON o.order_id = s.order_id
GROUP BY shipping_id;

--19. TOP 10 product with highest decreasing revenue ratio compare to last year(2022) and current_year(2023)
--Challenge: Return product_id, product_name, category_name, 2022 revenue and 2023 revenue decrease ratio at end Round the result
-- Note: Decrease tatio = cr-ls/ls*100 ()

SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;



WITH last_year_sale as(
SELECT 
	p.product_id,
	p.product_name,
	SUM(oi.total_sale) as revenue
FROM orders as o
JOIN
order_items as oi
ON oi.order_id = o.order_id
JOIN
products as p
ON
p.product_id = oi.product_id
where YEAR(o.order_date) = 2022
GROUP BY p.product_id,p.product_name
), current_year_sale as (

SELECT 
	p.product_id,
	p.product_name,
	SUM(oi.total_sale) as revenue
FROM orders as o
JOIN
order_items as oi
ON oi.order_id = o.order_id
JOIN
products as p
ON
p.product_id = oi.product_id
where YEAR(o.order_date) = 2023
GROUP BY p.product_id,p.product_name
) SELECT cs.product_id,
	ls.revenue as last_year_rev,
	cs.revenue as current_year_rev,
	cs.revenue - ls.revenue as rev_diff,
	(cs.revenue - ls.revenue)/ls.revenue * 100 as reveneue_dec_ratio
FROM last_year_sale as ls
JOIN current_year_sale as cs
ON ls.product_id = cs.product_id
WHERE 
	ls.revenue > cs.revenue;


--Final 
--store procedure
--create a function as soon as the product is sold the same quantity should reduced from inventory table
--after adding any sales records it should update the stock in the invetory table based on the product and qty purchased

SELECT * FROM products
---product_id 301 iphone 13
---product_id 302 tshirt
SELECT * FROM inventory;
SELECT * FROM orders;

----------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE add_sales(
	p_order_id INT,
	p_customer_id INT,
	p_seller_id INT,
	p_order_item_id INT,
	p_product_id INT,
	p_quantity INT
)
LANGUAGE PLPGSQL
AS $$
DECLARE
	v_count INT;
	v_price FLOAT;
	v_product VARCHAR(50);
BEGIN
	-- Get product price and name
	SELECT price, product_name
	INTO v_price, v_product
	FROM products
	WHERE product_id = p_product_id;

	-- Check if sufficient stock is available
	SELECT COUNT(*)
	INTO v_count
	FROM inventory
	WHERE product_id = p_product_id AND stock >= p_quantity;

	IF v_count > 0 THEN
		-- Insert into orders table
		INSERT INTO orders(order_id, order_date, customer_id, seller_id)
		VALUES (p_order_id, CURRENT_DATE, p_customer_id, p_seller_id);

		-- Insert into order_items table
		INSERT INTO order_items(order_item_id, order_id, product_id, quantity, price_per_unit, total_sale)
		VALUES (p_order_item_id, p_order_id, p_product_id, p_quantity, v_price, v_price * p_quantity);

		-- Update inventory stock
		UPDATE inventory
		SET stock = stock - p_quantity
		WHERE product_id = p_product_id;

		RAISE NOTICE 'Thank you. Product "%" has been sold and inventory updated.', v_product;
	ELSE
		RAISE NOTICE 'Product "%" is not available or stock is insufficient.', v_product;
	END IF;
END;
$$;
-----------------------------------------------------------------------------------
CREATE PROCEDURE add_sales
	@p_order_id INT,
	@p_customer_id INT,
	@p_seller_id INT,
	@p_order_item_id INT,
	@p_product_id INT,
	@p_quantity INT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @v_count INT;
	DECLARE @v_price FLOAT;
	DECLARE @v_product VARCHAR(50);

	-- Get product price and name
	SELECT @v_price = price, @v_product = product_name
	FROM products
	WHERE product_id = @p_product_id;

	-- Check inventory
	SELECT @v_count = COUNT(*)
	FROM inventory
	WHERE product_id = @p_product_id AND stock >= @p_quantity;

	IF @v_count > 0
	BEGIN
		-- Insert into orders
		INSERT INTO orders(order_id, order_date, customer_id, seller_id)
		VALUES (@p_order_id, GETDATE(), @p_customer_id, @p_seller_id);

		-- Insert into order_items
		INSERT INTO order_items(order_item_id, order_id, product_id, quantity, price_per_unit, total_sale)
		VALUES (@p_order_item_id, @p_order_id, @p_product_id, @p_quantity, @v_price, @v_price * @p_quantity);

		-- Update inventory
		UPDATE inventory
		SET stock = stock - @p_quantity
		WHERE product_id = @p_product_id;

		PRINT 'Thank you. Product "' + @v_product + '" has been added and inventory updated.';
	END
	ELSE
	BEGIN
		PRINT 'Product "' + @v_product + '" is not available or stock is insufficient.';
	END
END;