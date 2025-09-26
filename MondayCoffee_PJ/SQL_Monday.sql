SELECT TOP 5 * FROM city;
SELECT TOP 5 * FROM customers;
SELECT TOP 5 * FROM products;
SELECT TOP 5 * FROM sales;

--1. Coffee Consumers Count
--How many people in each city are estimated to consume coffee, given that 25% of the population does?
SELECT * ,
0.25*population as estimated_customers
FROM city;

--2. Total Revenue from Coffee Sales
--What is the total revenue generated from coffee sales across all cities in the last quarter of 2023?

SELECT year(sale_date) as sale_year, DATEPART(QUARTER,sale_date) as sale_quarter, SUM (total) as tot
FROM sales
WHERE  year(sale_date)= 2023 AND  DATEPART(QUARTER,sale_date) = 4
GROUP BY  year(sale_date) , DATEPART(QUARTER,sale_date);

--3. Sales Count for Each Product
--How many units of each coffee product have been sold?
SELECT s.product_id, p.product_name,SUM (total) as tot
FROM sales as s
JOIN products as p 
ON s.product_id = p.product_id
GROUP BY s.product_id, p.product_name;

--4. Average Sales Amount per City
--What is the average sales amount per customer in each city?

select ci.city_name, c.customer_name, avg(total) as tot
from customers as c
JOIN city as ci
ON c.city_id = ci.city_id
join sales as s
ON s.customer_id = c.customer_id
GROUP BY ci.city_name,c.customer_name;

--5. City Population and Coffee Consumers
--Provide a list of cities along with their populations and estimated coffee consumers.
WITH city_rev as(SELECT ci.city_name, SUM(s.total) as tot_rev
from sales as s
join customers as c
ON s.customer_id = c.customer_id
JOIN city as ci 
ON c.city_id = ci.city_id
GROUP BY ci.city_name)SELECT ci.city_name , tot_rev,0.25*ci.population as estimate_pop, tot_rev/(0.25*ci.population) as avg_per
						FROM city_rev as cr
						JOIN city as ci
						ON ci.city_name = cr.city_name;

--6. Top Selling Products by City
--What are the top 3 selling products in each city based on sales volume?

with city_pro as (SELECT ci.city_name, p.product_name, SUM(total) as tot
FROM sales as s 
JOIN customers as c 
ON s.customer_id = c.customer_id
JOIN city as ci
ON c.city_id = ci.city_id
JOIN products as p 
ON s.product_id = p.product_id
GROUP BY ci.city_name, p.product_name) ,
city_rank as (
select city_name, product_name, tot, RANK() over(partition by city_name ORDER BY tot DESC)as rank
FROM city_pro as cp)
SELECT * FROM city_rank
WHERE rank<=3;

--7. Customer Segmentation by City
--How many unique customers are there in each city who have purchased coffee products?

SELECT ci.city_name,COUNT(DISTINCT c.customer_name) as cnt
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city as ci
ON c.city_id = ci.city_id
GROUP BY ci.city_name;
										
--8. Average Sale vs Rent 
--Find each city and their average sale per customer and avg rent per customer
WITH city_cus_cnt as (
SELECT ci.city_name,COUNT(DISTINCT c.customer_name) as cnt
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city as ci
ON c.city_id = ci.city_id
GROUP BY ci.city_name),
city_tot_rev as (
SELECT ci.city_name, SUM (total) as tot_rev
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city as ci
ON ci.city_id = c.city_id
GROUP BY ci.city_name
)
SELECT ctr.city_name, cnt,tot_rev,tot_rev/cnt as avg_sale ,estimated_rent/cnt as avg_rent
FROM city_cus_cnt as ccc
JOIN city_tot_rev as ctr
ON ccc.city_name =ctr.city_name
JOIN city as c
on c.city_name = ctr.city_name;

--9. Monthly Sales Growth
--Sales growth rate: Calculate the percentage growth (or decline) in sales over different time periods (monthly).
WITH month_sale as (
SELECT YEAR(sale_date) as year, MONTH(sale_date)as month, SUM(total) as monthly_sales
FROM sales
GROUP BY YEAR(sale_date),MONTH(sale_date)
) SELECT year,month,monthly_sales , lag(monthly_sales) over(ORDER BY year,month),ROUND(100.00*(monthly_sales-lag(monthly_sales) over(ORDER BY year,month))/ lag(monthly_sales) over(ORDER BY year,month),2) as percent_rate
FROM month_sale;

--10. Market Potential Analysis
--Identify top 3 city based on highest sales, return city name, total sale, total rent, total customers, estimated coffee consumer

WITH city_rev as (SELECT ci.city_name, SUM(total) as tot_rev,COUNT(distinct s.customer_id)as cnt
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city as ci
ON c.city_id = ci.city_id
GROUP BY ci.city_name)
SELECT ci.city_name,tot_rev,estimated_rent,cnt,0.25*population as estimated_cus
FROM city_rev as cr
JOIN city as ci 
ON ci.city_name = cr.city_name