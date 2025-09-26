/*
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS stores;
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS warranty;
*/

CREATE TABLE category
(category_id	VARCHAR(10),
category_name	VARCHAR(20),
PRIMARY KEY (category_id)
);

CREATE TABLE products
(product_id		VARCHAR(10),
product_name	VARCHAR(35),
category_id		VARCHAR(10),
launch_date		date,
price			DECIMAL(10,2),
PRIMARY KEY	(product_id),
FOREIGN KEY (category_id) REFERENCES category(category_id)
);

CREATE TABLE stores
(store_id	VARCHAR(10),
store_name	VARCHAR(30),
city	VARCHAR(25),
country	VARCHAR(25),
PRIMARY KEY (store_id)


);

CREATE TABLE sales
(sale_id	VARCHAR(15),
sale_date	DATE,
store_id	VARCHAR(10),
product_id	VARCHAR(10),
quantity	Integer,
PRIMARY KEY (sale_id),
FOREIGN KEY (store_id)	REFERENCES	stores(store_id),
FOREIGN KEY (product_id) REFERENCES products(product_id)

);

CREATE TABLE warranty
(claim_id	VARCHAR(10),
claim_date	DATE,
sale_id		VARCHAR(15),
repair_status	VARCHAR(15),
PRIMARY KEY (claim_id),
FOREIGN KEY(sale_id)REFERENCES sales(sale_id)

);

-------------------------------------------------------------------
-- 1. Category
INSERT INTO category (category_id, category_name) VALUES
('C001', 'Electronics'),
('C002', 'Appliances'),
('C003', 'Furniture'),
('C004', 'Sports'),
('C005', 'Toys');

-- 2. Products
INSERT INTO products (product_id, product_name, category_id, launch_date, price) VALUES
('P001', 'Smartphone X', 'C001', '2023-01-15', 799.99),
('P002', '4K TV 55"', 'C001', '2022-10-01', 1199.50),
('P003', 'Microwave Oven', 'C002', '2021-07-10', 150.00),
('P004', 'Recliner Chair', 'C003', '2022-05-25', 320.75),
('P005', 'Laptop Pro', 'C001', '2024-03-18', 1450.00),
('P006', 'Gaming Console Z', 'C001', '2023-08-12', 499.00),
('P007', 'Blender Max', 'C002', '2022-11-05', 89.99),
('P008', 'Office Desk', 'C003', '2021-12-01', 210.00),
('P009', 'Treadmill Runner', 'C004', '2022-02-20', 999.00),
('P010', 'RC Car Turbo', 'C005', '2023-09-30', 59.95);

-- 3. Stores
INSERT INTO stores (store_id, store_name, city, country) VALUES
('S001', 'TechWorld', 'New York', 'USA'),
('S002', 'Home Essentials', 'Chicago', 'USA'),
('S003', 'MegaMart', 'Los Angeles', 'USA'),
('S004', 'Urban Sports', 'San Francisco', 'USA'),
('S005', 'ToyPlanet', 'Seattle', 'USA');

-- 4. Sales
INSERT INTO sales (sale_id, sale_date, store_id, product_id, quantity) VALUES
('SA001', '2024-04-05', 'S001', 'P001', 3),
('SA002', '2024-04-06', 'S001', 'P005', 2),
('SA003', '2024-04-07', 'S002', 'P003', 5),
('SA004', '2024-04-08', 'S003', 'P002', 1),
('SA005', '2024-04-08', 'S003', 'P004', 2),
('SA006', '2024-04-09', 'S004', 'P009', 1),
('SA007', '2024-04-09', 'S005', 'P010', 4),
('SA008', '2024-04-10', 'S001', 'P006', 3),
('SA009', '2024-04-10', 'S002', 'P007', 2),
('SA010', '2024-04-11', 'S003', 'P008', 1),
('SA011', '2024-04-11', 'S004', 'P009', 2),
('SA012', '2024-04-12', 'S005', 'P010', 5),
('SA013', '2024-04-12', 'S001', 'P001', 1),
('SA014', '2024-04-13', 'S002', 'P003', 3),
('SA015', '2024-04-14', 'S003', 'P004', 1);

-- 5. Warranty
INSERT INTO warranty (claim_id, claim_date, sale_id, repair_status) VALUES
('W001', '2024-05-01', 'SA001', 'Repaired'),
('W002', '2024-05-15', 'SA002', 'Pending'),
('W003', '2024-05-20', 'SA003', 'Rejected'),
('W004', '2024-05-25', 'SA006', 'Repaired'),
('W005', '2024-05-27', 'SA007', 'Pending'),
('W006', '2024-05-28', 'SA008', 'Repaired'),
('W007', '2024-05-30', 'SA009', 'Pending'),
('W008', '2024-06-01', 'SA010', 'Rejected'),
('W009', '2024-06-02', 'SA011', 'Repaired'),
('W010', '2024-06-03', 'SA012', 'Pending');

-- Easy to Medium (10 Questions)

-- 1. Find the number of stores in each country.
SELECT country , COUNT (distinct store_id)
FROM stores
GROUP BY country;
-- 2. Calculate the total number of units sold by each store.
SELECT store_id, SUM(quantity)
FROM sales
GROUP BY store_id;
-- 3. Identify how many sales occurred in December 2023.
SELECT sale_date,COUNT( sale_id)
FROM sales
WHERE sale_date LIKE '2024-04-__'
GROUP BY sale_date;
-- 4. Determine how many stores have never had a warranty claim filed.
SELECT DISTINCT store_id
FROM stores
WHERE store_id not in (
SELECT store_id
FROM warranty as w
JOIN sales as s
ON w.sale_id = s.sale_id);



-- 5. Calculate the percentage of warranty claims marked as "Warranty Void".
--repair
WITH cnt_table AS (SELECT repair_status,count(*) as cnt
FROM warranty
GROUP BY repair_status) SELECT repair_status , cast (cnt*100.0/(select count(*) from warranty) as DECIMAL (5,2)) AS percentage
FROM cnt_table;



-- 6. Identify which store had the highest total units sold in the last year.
SELECT store_id,count(*) as unit_sold
FROM sales
WHERE sale_date LIKE'2024______'
GROUP BY store_id;

-- 7. Count the number of unique products sold in the last year.
SELECT DISTINCT product_id
FROM sales
WHERE year(sale_date) = 2024;

-- 8. Find the average price of products in each category.
select category_id, AVG(price)
from products
GROUP BY category_id;
-- 9. How many warranty claims were filed in 2020?
select * from warranty
WHERE year(claim_date) = 2024;
-- 10. For each store, identify the best-selling day based on highest quantity sold.

WITH weekday_sales AS (
    SELECT 
        store_id,
        DATENAME(WEEKDAY, sale_date) AS day_name,
        SUM(quantity) AS tot_unit_sold
    FROM sales
    GROUP BY store_id, DATENAME(WEEKDAY, sale_date)
)
SELECT
    store_id,
    day_name,
    tot_unit_sold,
    RANK() OVER (
        PARTITION BY store_id 
        ORDER BY tot_unit_sold DESC
    ) AS weekday_rank
FROM weekday_sales
ORDER BY store_id, weekday_rank;

-- Medium to Hard (5 Questions)

-- 11. Identify the least selling product in each country for each year based on total units sold.
SELECT * FROM sales;
SEleCT * FROM products;

SELECT * from stores;

WITH sales_n_country as (
SELECT s.*, st.country 
FROM sales as s
JOIN stores as st
ON s.store_id = st.store_id) SELECT  country, year(sale_date) as year, SUM(quantity)
FROM sales_n_country
GROUP BY country, year(sale_date)
ORDER by SUM(quantity);

WITH product_rank AS (
SELECT st.country,
p.product_name,
SUM(s.quantity) as total_qty_sold,
RANK() OVER(partition by st.country ORDER BY SUM (s.quantity)) as rank
FROM sales as s
JOIN stores as st
ON s.store_id = st.store_id
JOIN products as p
ON s.product_id = p.product_id
GROUP BY st.country,p.product_name
) SELECT * FROM product_rank WHERE rank =1;


-- 12. Calculate how many warranty claims were filed within 180 days of a product sale.
SELECT * FROM warranty;
SELECT * FROM sales;
SELECT * FROM products;

SELECT s.sale_id,sale_date, claim_date, DATEDIFF(day,sale_date,claim_date) as diff
FROM sales as s
JOIN warranty as w
ON s.sale_id = w.sale_id
WHERE DATEDIFF(day,sale_date,claim_date) <180;
-- 13. Determine how many warranty claims were filed for products launched in the last two years.

SELECT count(w.claim_id)
FROM sales as s
JOIN warranty as w
ON s.sale_id = w.sale_id
JOIN products as p
ON s.product_id = p.product_id
WHERE DATEDIFF(year,launch_date,GETDATE())<2;

-- 14. List the months in the last three years where sales exceeded 5,000 units in the USA.
SELECT month(sale_date),st.country,SUM(quantity)
FROM sales as s
JOIN stores as st
ON s.store_id = st.store_id
WHERE st.country = 'USA'
GROUP BY st.country, month(sale_date);

-- 15. Identify the product category with the most warranty claims filed in the last two years.
SELECT category_id, count(*)
FROM warranty as w
JOIN sales as s
ON w.sale_id = s.sale_id
JOIN products as p
ON s.product_id = p.product_id
WHERE DATEDIFF(YEAR,claim_date,getdate())<2
GROUP BY category_id;
--last 2 year


-- 16. Determine the percentage chance of receiving warranty claims after each purchase for each country.
SELECT country,CAST ((count(claim_id)*100.0/count(*)) as decimal(5,2)) as perc
FROM sales as s
JOIN stores as st
ON s.store_id = st.store_id
LEFT JOIN warranty as w
ON s.sale_id = w.sale_id
GROUP BY country;


-- 17. Analyze the year-by-year growth ratio for each store.
WITH yearly_sale as (
select s.store_id ,
st.store_name,
    year(sale_date) as year,
    sum((s.quantity *p.price)) as tot_sale
FROM sales as s
JOIN products as p
ON s.product_id = p.product_id
JOIN stores as st
ON st.store_id = s.store_id
GROUP BY s.store_id,st.store_name,year(sale_date)
)
SELECT store_id,
    store_name,
    year,
    tot_sale,
    lag(tot_sale) OVER (PARTITION BY store_id ORDER BY year) as prev_year_sale,
    CASE
        WHEN lag(tot_sale) OVER (PARTITION BY store_id ORDER BY year)=0 then null
        ELSE ROUND(
                (tot_sale-lag(tot_sale) OVER (PARTITION BY store_id ORDER BY year))*1.0/lag(tot_sale) OVER (PARTITION BY store_id ORDER BY year),2)
    END AS growth_ratio
FROM yearly_sale
ORDER BY store_name, year;
-- 18. Calculate the correlation between product price and warranty claims for products sold in the last five years, segmented by price range.
--expensive price getting more claim or less claim
SELECT 

    CASE
        WHEN p.price < 500 THEN 'Less Expenses product'
        WHEN p.price BETWEEN 500 AND 1000 THEN 'Mid Range Product'
        ELSE 'Expensive product'
    END AS price_segment,

    count(W.CLAIM_ID) AS TOTAL_CLAIM
FROM warranty AS w
LEFT JOIN sales AS s
    ON w.sale_id = s.sale_id
JOIN products AS p
    ON p.product_id = s.product_id
WHERE w.claim_date >= DATEADD(YEAR, -5, GETDATE())
GROUP BY ( CASE
        WHEN p.price < 500 THEN 'Less Expenses product'
        WHEN p.price BETWEEN 500 AND 1000 THEN 'Mid Range Product'
        ELSE 'Expensive product'
    END );

-- 19. Identify the store with the highest percentage of "Paid Repaired" claims relative to total claims filed.
WITH paid_repair AS (
SELECT s.store_id,
COUNT(w.claim_id) as paid_repaired
FROM sales as s
JOIN warranty as w
ON w.sale_id = s.sale_id
WHERE w.repair_status = 'Repaired'
GROUP BY s.store_id) ,
total_repaired as (
SELECT s.store_id,
COUNT(w.claim_id) as total_repaired
FROM sales as s
JOIN warranty as w
ON w.sale_id = s.sale_id
GROUP BY s.store_id) SELECT pr.store_id,
paid_repaired,
total_repaired,
ROUND((paid_repaired*100.0/total_repaired),2) as perc
FROM paid_repair as pr
JOIN 
total_repaired tr ON pr.store_id = tr.store_id

select * from warranty;
-- 20. Write a query to calculate the monthly running total of sales for each store over the past four years and compare trends during this period.
WITH monthly_sales AS (
    SELECT
        s.store_id,
        YEAR(s.sale_date) AS year,
        MONTH(s.sale_date) AS month,
        SUM(p.price * s.quantity) AS total_rev
    FROM sales AS s
    JOIN products AS p
        ON s.product_id = p.product_id
    WHERE s.sale_date >= DATEADD(YEAR, -4, GETDATE())   -- last 4 years only
    GROUP BY 
        s.store_id,
        YEAR(s.sale_date),
        MONTH(s.sale_date)
)
SELECT 
    store_id,
    year,
    month,
    total_rev,
    SUM(total_rev) OVER (
        PARTITION BY store_id 
        ORDER BY year, month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM monthly_sales
ORDER BY store_id, year, month;


-- Bonus Question

-- 21. Analyze product sales trends over time, segmented into key periods: from launch to 6 months, 6-12 months, 12-18 months, and beyond 18 months.
SELECT 
    p.product_name,
    CASE
        WHEN s.sale_date BETWEEN p.launch_date 
             AND DATEADD(MONTH, 6, p.launch_date) 
            THEN '0-6 MONTH'
        WHEN s.sale_date BETWEEN DATEADD(MONTH, 6, p.launch_date) 
             AND DATEADD(MONTH, 12, p.launch_date) 
            THEN '6-12 MONTH'
        WHEN s.sale_date BETWEEN DATEADD(MONTH, 12, p.launch_date) 
             AND DATEADD(MONTH, 18, p.launch_date) 
            THEN '12-18 MONTH'
        ELSE '18+ MONTH'
    END AS plc,
    SUM(s.quantity) AS total_qty_sale
FROM sales AS s
JOIN products AS p
    ON s.product_id = p.product_id
GROUP BY 
    p.product_name,
    CASE
        WHEN s.sale_date BETWEEN p.launch_date 
             AND DATEADD(MONTH, 6, p.launch_date) 
            THEN '0-6 MONTH'
        WHEN s.sale_date BETWEEN DATEADD(MONTH, 6, p.launch_date) 
             AND DATEADD(MONTH, 12, p.launch_date) 
            THEN '6-12 MONTH'
        WHEN s.sale_date BETWEEN DATEADD(MONTH, 12, p.launch_date) 
             AND DATEADD(MONTH, 18, p.launch_date) 
            THEN '12-18 MONTH'
        ELSE '18+ MONTH'
    END
ORDER BY 
    p.product_name,
    total_qty_sale DESC;