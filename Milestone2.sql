--ANALYSIS 1


------1
select p.payment_type,round(avg(p.payment_value)::numeric,0) as answer
from n_payments p
group by p.payment_type
order by answer asc;
-------2


select p.payment_type,
round((count(p.order_id)*100.0/(select count(*) from n_payments))::numeric,1) as percentage
from n_payments p
group by p.payment_type
order by percentage desc
-------3


select oi.product_id,oi.price
from n_order_items oi
left join n_products p on oi.product_id = p.product_id
where p.product_category_name like '%smart%' and oi.price between 100 and 500
order by oi.price desc;
--------4



SELECT EXTRACT(MONTH FROM o.order_purchase_timestamp) AS month,
       ROUND(SUM(oi.price)::integer,0) AS total_price
FROM n_order_items oi
left join n_orders o on oi.order_id = o.order_id
GROUP BY month
ORDER BY total_price desc
limit 3;

--------5

with cte as (
select p.product_category_name,max(oi.price)-min(oi.price) as price_diff
from n_products p 
left join n_order_items oi on p.product_id = oi.product_id
group by p.product_category_name
)
select c.product_category_name,c.price_diff
from cte c 
where c.price_diff > 500
order by c.price_diff desc




---------6
SELECT 
    payment_type, 
    STDDEV(payment_value) AS std_dev_amount
FROM n_payments
GROUP BY payment_type
ORDER BY std_dev_amount ASC;



----------7
select product_id,product_category_name
from n_products
where product_category_name is null or length(product_category_name) = 1;




-----------------Analysis II------------------------------

---------1
with cte as (
	select
	p.order_id,
	case 
		when p.payment_value < 200 then 'Low'
		when p.payment_value <= 1000 then 'Medium'
		when p.payment_value > 1000 then 'High'
		else 'NA'
		end as order_payment_value,
		p.payment_type,p.payment_value
	from n_payments p
)
select order_payment_value,payment_type,count(order_id) as cnt
from cte 
group by order_payment_value,payment_type
order by cnt desc;

----------2
select p.product_category_name,max(o.price) as maxi,min(o.price) as mini,round(avg(o.price)::numeric,2) as avgg
from n_products p
left join n_order_items o on p.product_id = o.product_id
group by p.product_category_name
order by avgg desc;

------------3


select customer_id,count(order_id) as order_count
from n_orders
group by customer_id
order by order_count desc;
------------4

with cte1 as 
(
	select customer_id,count(order_id) as order_count
    from n_orders
	group by customer_id
)
,
cte2 as
( 
	select * ,
		case 
			when order_count = 1 then 'New'
			when order_count <=4 then 'Returning'
			when order_count >4  then 'Loyal'
			else 'NA'
			end as customer_type
	from cte1
)
select customer_id,customer_type
from cte2;

---------------5
with cte as (
	select product_id,sum(price) as revenue
	from n_order_items
	group by product_id
)
select p.product_category_name,round(sum(c.revenue)::numeric,2) as total
from cte c
left join n_products p on c.product_id = p.product_id
group by p.product_category_name
order by total desc
limit 5;


-----------------------Analysis III----------------


with cte as (
	select o.order_id,extract(month from o.order_purchase_timestamp) as month,oi.price
	from n_orders o
	left join n_order_items oi on o.order_id = oi.order_id
)
select case
			when month between 3 and 5 then 'Spring'
			when month between 6 and 8 then 'Summer'
			when month between 9 and 11 then 'Autumn'
			else 'Winter'
			end as season,
round(sum(price)::numeric,2) as revenue
from cte 
group by season



------------------------3

select extract(month from o.order_purchase_timestamp) as month,sum(oi.price) as total
from n_order_items oi
left join n_orders o on o.order_id = oi.order_id
where extract(year from o.order_purchase_timestamp) = 2018
group by month
order by month

------------------------4


with cte as
(
select customer_id,count(order_id) as cnt 
from n_orders
group by customer_id
order by cnt desc
)
select *,dense_rank() over(order by cnt desc) as rnk
from cte 


-----------------------5






