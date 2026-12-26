use tata1mg_db;

-- Task 1 --total orders, delivered orders, revenue and AOV of oct 2026

select count(*) from orders;

-- Delivered orders

select count(order_id) delivered_orders
from orders
where order_status = "Delivered" and year(order_datetime) = 2026 and month(order_datetime) = 10;

-- Total revenue

select sum(order_value) revenue from orders
where order_status = "Delivered" and year(order_datetime) = 2026 and month(order_datetime) = 10;

-- AOV

select round(sum(order_value)/count(order_id),2) AOV 
from orders
where year(order_datetime) = 2026 and month(order_datetime) = 10;

select * from customers;
select * from cities; 
select * from orders;

-- Task 2 top 10 cities by total orders , % share of these cities to total orders

select cities.city_name,
count(orders.order_id) total_orders,
concat(round((count(orders.order_id) / (select count(order_id) from orders))* 100,2), "%")
from cities 
join customers
on cities.city_id = customers.city_id
join orders
on customers.customer_id = orders.customer_id
group by cities.city_name
order by total_orders desc limit 10;

-- Task 3 -for each express cities find the percent of express orders delivered after 60 mins

with cte as (select cities.city_name, 
timestampdiff(minute, orders.order_datetime, orders.delivered_datetime) min_taken
from cities
join customers
on cities.city_id = customers.city_id 
join orders
on customers.customer_id = orders.customer_id 
where orders.delivery_type = "Express")

select city_name,
round((sum(min_taken > 60) / count(min_taken))* 100,2) percent_of_late_express_orders
from cte
group by city_name
order by percent_of_late_express_orders desc;

-- Task 4 compare fever and cold sales in spt-oct 2026 with sep-oct 2025, YOY growth

select * from products;
select * from orders;
select * from order_items;

with cte as (select cities.region,
orders.order_datetime,
order_items.quantity * order_items.unit_price as sales 
from cities join customers
using(city_id)
join orders
using(customer_id)
join order_items
using (order_id)
join products
using(product_id)
where products.category = "Fever & Cold"
and order_items.item_status = "fulfilled"),

cte2025 as (select region, sum(sales) sales_25
from cte
where order_datetime >= "2025-09-01" and order_datetime <= "2025-10-31"
group by region ),

cte2026 as (select region, sum(sales) sales_26
from cte
where order_datetime >= "2026-09-01" and order_datetime <= "2026-10-31"
group by region)

select cte2025.region, cte2025.sales_25, cte2026.sales_26,
round(((cte2026.sales_26-cte2025.sales_25)/cte2025.sales_25) * 100,2) yoy
from cte2025 join cte2026
using(region)
order by yoy desc;

-- Task 5 - Sep–Oct 2026, list Fever & Cold products marked Out of Stock, with orders affected and units lost, by city.

SELECT
    c.city_name,
    p.product_name,
    COUNT(DISTINCT oi.order_id) AS orders_affected,
    SUM(oi.quantity) AS units_lost
FROM order_items oi
JOIN orders o
    ON o.order_id = oi.order_id
JOIN products p
    ON p.product_id = oi.product_id
JOIN customers cu
    ON cu.customer_id = o.customer_id
JOIN cities c
    ON c.city_id = cu.city_id
WHERE oi.item_status = 'Out of Stock'
    AND p.category = 'Fever & Cold'
    AND o.order_datetime >= '2026-09-01'
    AND o.order_datetime < '2026-11-01'
GROUP BY
    c.city_name,
    p.product_name
HAVING COUNT(DISTINCT oi.order_id) >= 5
ORDER BY orders_affected DESC;


