```
Task 1 — from the Finance team

"We want to understand how our customers pay. For each payment method, how many orders used it, how much money came through it in total, and what's the average amount per order?"

Task 2 — from the Head of Sales

"Which product categories bring in the most money? I need the top 10, with English names, and what percentage of our total revenue each one represents."

Task 3 — from Marketing

"Before planning campaigns, I'd like to know when customers shop. On which days of the week and at which hours of the day do we receive the most orders?"

Task 4 — from Operations

"We promise customers a delivery date. How often do we break that promise? Show me the share of late deliveries for each month, so I can see if we're getting better or worse."

Task 5 — from the Seller Relations team

"Who are our 10 best sellers by revenue? For each one, tell me which state they're in, how many orders they fulfilled, and how many different products they sell."

Task 6 — from Marketing

"In which 10 states do we have the most customers? For each state, I also want to know how much a customer spends on average there."

Task 7 — from Customer Experience

"I suspect late deliveries are hurting our ratings. Can you compare the average review score of orders delivered on time with those delivered late? If you can, also show how the score changes as the delay gets longer."

Task 8 — from the Product team

"Which product categories have the most unhappy customers? Show the categories with the lowest average rating, but only include categories with at least 100 reviewed orders, so small categories don't distort the picture."

Task 9 — from Logistics

"Is shipping more expensive when the seller and the customer are in different states? Compare the average shipping cost for same-state and different-state orders. Do they also take longer to arrive?"

Task 10 — from the CEO

"I need the monthly picture for 2017 and 2018: revenue and number of orders for each month, plus the percentage growth compared with the previous month."

Task 11 — from the Retention team

"What percentage of our customers came back and placed a second order? And for those who did, how many days on average passed between their first and second order?"

Task 12 — from the Head of Sales

"Who are our 10 most valuable customers? For each, I want their city and state, how many orders they placed, their total spending, and the date of their last order."
```

-- "We want to understand how our customers pay. For each payment method, how many orders used it, 
-- how much money came through it in total, and what's the average amount per order?"
use olist;
-- Tables; order_payments(payment_method, order_id, payment_value), orders(order_status) 
-- join tables
select op.payment_type, op.order_id, op.payment_value, o.order_status
from order_payments op left join orders o
on op.order_id= o.order_id; 

select count(*) as total_rows, count(distinct payment_type, order_id, payment_value, order_status) as unique_rows
from (select op.payment_type, op.order_id, op.payment_value, o.order_status
from order_payments op left join orders o
on op.order_id= o.order_id) as new_data; 

-- new table 
create table new_table as select distinct op.payment_type, op.order_id, op.payment_value, o.order_status
from order_payments op left join orders o
on op.order_id= o.order_id; 

select * from new_table;
-- For each payment method, how many orders used it
select payment_type, count(order_id) 
from new_table
group by payment_type;
-- how much money came through it in total
select distinct order_status from new_table;
-- without 'canceled', 'created', 'invoiced', 'processing', 'unavailable'
select sum(payment_value) from new_table
where order_status not IN('canceled', 'created', 'invoiced', 'processing', 'unavailable');
-- without 'canceled', 'created', 'unavailable'
select sum(payment_value) from new_table
where order_status not IN('canceled', 'created', 'unavailable');
-- without 'canceled', 'created'
select sum(payment_value) from new_table
where order_status not IN('canceled', 'created');

-- what's the average amount per order
select order_id, avg(payment_value)
from new_table
group by order_id;

-- for more details
-- without 'canceled', 'created', 'invoiced', 'processing', 'unavailable'
select order_id, avg(payment_value)
from new_table
where order_status not IN('canceled', 'created', 'invoiced', 'processing', 'unavailable')
group by order_id;
-- without 'canceled', 'created', 'unavailable'
select order_id, avg(payment_value)
from new_table
where order_status not IN('canceled', 'created', 'unavailable')
group by order_id;
-- without 'canceled', 'created'
select order_id, avg(payment_value)
from new_table
where order_status not IN('canceled', 'created')
group by order_id;


-- Which product categories bring in the most money? 
-- I need the top 10, with English names, and what percentage of our total revenue each one represents
-- products; product_category_name, product_id (product_id)(product_category_name)
-- product_category_name_translation; product_category_name_english (product_category_name)
-- order_items; order_id, order_item_id, price, freight_value (order_id)
use olist;

select oi.order_id, oi.order_item_id, oi.price, oi.freight_value, p.product_category_name, p.product_id, 
translation.product_category_name_english
from order_items oi left join products p on oi.product_id = p.product_id
left join product_category_name_translation translation on p.product_category_name = translation.product_category_name;

select sum(oi.price)
from order_items oi left join products p on oi.product_id = p.product_id
left join product_category_name_translation translation on p.product_category_name = translation.product_category_name;
-- '13591643.70'

select translation.product_category_name_english, sum(oi.price) as sum, round(((sum(oi.price)*100)/13591643.70),2) as percentage
from order_items oi left join products p on oi.product_id = p.product_id
left join product_category_name_translation translation on p.product_category_name = translation.product_category_name
group by p.product_category_name
order by sum(oi.price) desc
limit 10; 

select translation.product_category_name_english, sum(oi.price) as sum, round((sum(oi.price)*100)/(sum(sum(oi.price)) over ()),2) as percentage
from order_items oi left join products p on oi.product_id = p.product_id
left join product_category_name_translation translation on p.product_category_name = translation.product_category_name
group by p.product_category_name
order by sum(oi.price) desc
limit 10;

-- "Before planning campaigns, I'd like to know when customers shop. 
-- On which days of the week and at which hours of the day do we receive the most orders?" 
-- we need only orders table and order_approved_at column. 

-- Pick Days
select 
case weekday(order_approved_at)
when 0 then 'Monday'
when 1 then 'Tuesday'
when 2 then 'Wednesday'
when 3 then 'Thursday'
when 4 then 'Friday'
when 5 then 'Saturday'
when 6 then 'Sunday'
end 'Days', count(order_id) as num_order
from orders
group by Days
order by num_order desc;

-- Pick Hours

select hour(order_approved_at) as hours, count(order_id) as num_orders
from orders group by hours order by num_orders desc; 

-- Both 

select 
case weekday(order_approved_at)
when 0 then 'Monday'
when 1 then 'Tuesday'
when 2 then 'Wednesday'
when 3 then 'Thursday'
when 4 then 'Friday'
when 5 then 'Saturday'
when 6 then 'Sunday'
end 'Days', hour(order_approved_at) as hours, count(order_id) as num_order
from orders
group by Days, hours
order by num_order desc;

with hourly as (select weekday(order_approved_at) as num_of_day,
				       dayname(order_approved_at) as name_of_day,
					   hour(order_approved_at) as hours,
                       count(*) as num_of_order
			    from orders group by num_of_day, name_of_day, hours),
ranked as (select *, rank () over (partition by num_of_day order by num_of_order) as rnk 
           from hourly)
select name_of_day, hours, num_of_order 
from ranked
where rnk = 1 
order by num_of_day;

-- "We promise customers a delivery date. How often do we break that promise? 
-- Show me the share of late deliveries for each month, so I can see if we're getting better or worse."
-- month, share
-- we only need orders table

select * from orders;

select order_delivered_customer_date, order_estimated_delivery_date from orders; 

select order_delivered_customer_date, order_estimated_delivery_date from orders
where order_delivered_customer_date > order_estimated_delivery_date; 

select order_delivered_customer_date, order_estimated_delivery_date,
case 
when order_delivered_customer_date > order_estimated_delivery_date then 'Late'
else 'In Time'
end as time
from orders; 

select monthname(order_delivered_customer_date), 
case 
when order_delivered_customer_date > order_estimated_delivery_date then 'Late'
else 'In Time'
end as time, count(time)
from orders;          

with Time as (select monthname(order_delivered_customer_date) as month_name, 
case 
when order_delivered_customer_date > order_estimated_delivery_date then 'Late'
else 'In Time'
end as time
from orders)
select *, count(time) from Time
where time = 'Late'
group by month_name, time; 

with Time as (select monthname(order_delivered_customer_date) as month_name, month(order_delivered_customer_date) as month_num, 
case 
when order_delivered_customer_date > order_estimated_delivery_date then 'Late'
else 'In Time'
end as time
from orders)
select *, (count(time)*100)/sum(count(time)) over () as Shares from Time
where time = 'Late'
group by month_name, month_num, time
order by month_num; 

with Time as (select monthname(order_delivered_customer_date) as month_name, month(order_delivered_customer_date) as month_num, 
case 
when order_delivered_customer_date > order_estimated_delivery_date then 'Late'
else 'In Time'
end as time
from orders)
select month_name, (count(time)*100)/sum(count(time)) over () as Shares from Time
where time = 'Late'
group by month_name, month_num
order by month_num; 

-- "Who are our 10 best sellers by revenue? 
-- For each one, tell me which state they're in, how many orders they fulfilled, and how many different products they sell."
-- tables; 
-- orders (order_status), 
-- sellers (seller_state), 
-- order_items (price, order_id, product_id, seller_id)  

use olist;

select oi.order_id, o.order_status, oi.seller_id, s.seller_state, oi.product_id, oi.price
from order_items oi left join orders o on oi.order_id = o.order_id
left join sellers s on oi.seller_id = s.seller_id; 

select oi.order_id, o.order_status, oi.seller_id, s.seller_state, oi.product_id, oi.price
from order_items oi left join orders o on oi.order_id = o.order_id
left join sellers s on oi.seller_id = s.seller_id; 

with The_whole_table as (select oi.order_id, o.order_status, oi.seller_id, s.seller_state, oi.product_id, oi.price
from order_items oi left join orders o on oi.order_id = o.order_id
left join sellers s on oi.seller_id = s.seller_id)
select seller_id, seller_state, count(order_id) as num_od_orders, count(distinct product_id) as num_of_dis_prod
from The_whole_table
where order_status = 'delivered'
group by seller_id, seller_state; 

with The_whole_table as (select oi.order_id, o.order_status, oi.seller_id, s.seller_state, oi.product_id, oi.price
from order_items oi left join orders o on oi.order_id = o.order_id
left join sellers s on oi.seller_id = s.seller_id)
select seller_id, seller_state, count(distinct order_id) as num_of_orders, count(distinct product_id) as num_of_dis_prod, sum(price) as revenue
from The_whole_table
where order_status = 'delivered'
group by seller_id, seller_state
order by revenue desc limit 10; 

-- "In which 10 states do we have the most customers? 
-- For each state, I also want to know how much a customer spends on average there."
-- we should consider some facts; 
-- 1. if order_status is canseled i will not consider it as price, 
-- 2. i will show both price which is with shipping and without it.   
-- customers (customer_unique_id, customer_state)
-- order_items (price) 

select c.customer_unique_id, c.customer_state, oi.price, oi.freight_value 
from customers c left join orders o on c.customer_id = o.customer_id
left join order_items oi on o.order_id = oi.order_id;

with new_table as (select c.customer_unique_id, c.customer_state, oi.price, oi.freight_value 
from customers c left join orders o on c.customer_id = o.customer_id
left join order_items oi on o.order_id = oi.order_id)
select customer_state, count(customer_unique_id)
from new_table 
group by customer_state; 

with new_table as (select c.customer_unique_id, c.customer_state, oi.price, oi.freight_value 
from customers c left join orders o on c.customer_id = o.customer_id
left join order_items oi on o.order_id = oi.order_id) 
select customer_state, count(customer_unique_id)
from new_table 
group by customer_state; 

WITH new_table AS (
    SELECT 
        c.customer_unique_id,
        c.customer_state,
        oi.price,
        oi.freight_value
    FROM customers c
    LEFT JOIN orders o 
        ON c.customer_id = o.customer_id
    LEFT JOIN order_items oi 
        ON o.order_id = oi.order_id
),
Customer_Spend AS (
    SELECT
        customer_state,
        customer_unique_id,
        SUM(price + freight_value) AS total_spend
    FROM new_table
    GROUP BY customer_state, customer_unique_id
)
SELECT
    customer_state,
    COUNT(*) OVER (PARTITION BY customer_state) AS unique_customers,
    customer_unique_id,
    total_spend,
    AVG(total_spend) OVER (PARTITION BY customer_state) AS avg_spend_per_customer
FROM Customer_Spend
ORDER BY customer_state;

WITH new_table AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        oi.price,
        oi.freight_value
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id
),
Customer_Spend AS (
    SELECT
        customer_state,
        customer_unique_id,
        SUM(price + freight_value) AS total_spend,
        COUNT(*) AS purchase_count
    FROM new_table
    WHERE price IS NOT NULL
    GROUP BY customer_state, customer_unique_id
)
SELECT
    customer_state,
    COUNT(*) OVER (PARTITION BY customer_state) AS unique_customers,
    customer_unique_id,
    total_spend,
    purchase_count,
    total_spend / purchase_count AS avg_spend_per_customer
FROM Customer_Spend
ORDER BY customer_state;

-- "I suspect late deliveries are hurting our ratings. 
-- Can you compare the average review score of orders delivered on time with those delivered late? 
-- If you can, also show how the score changes as the delay gets longer."
-- order_reviews (review_score)
-- orders (order_status, order_estimated_delivery_date, order_delivered_customer_date)

select r.order_id, r.review_score, o.order_status, o.order_estimated_delivery_date, o.order_delivered_customer_date 
from order_reviews r left join orders o on r.order_id = o.order_id; 

select r.order_id, r.review_score, o.order_status, o.order_estimated_delivery_date, o.order_delivered_customer_date,
case 
when DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date) > 0 then 'late'
else 'on time'
end Delay
from order_reviews r left join orders o on r.order_id = o.order_id; 

with Comparing_Review_Score as (select r.order_id, r.review_score, o.order_status, o.order_estimated_delivery_date, o.order_delivered_customer_date,
case 
when DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date) > 0 then 'late'
else 'on time'
end Delay
from order_reviews r left join orders o on r.order_id = o.order_id)
select Delay, avg(review_score) from Comparing_Review_Score
group by Delay; 

select r.order_id, r.review_score, o.order_status, o.order_estimated_delivery_date, o.order_delivered_customer_date, DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) as days,
case 
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) > 0 then 'Earlier'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) = 0 then 'On time'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) >= -3 then '1–3 days late'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) >= -7 then '4–7 days late'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) >= -14 then '8–14 days late'
else 'More than 14 days late' 
end Delay_category
from order_reviews r left join orders o on r.order_id = o.order_id
where order_delivered_customer_date is not null; 

with Comparing_Score_Average as (select r.order_id, r.review_score, o.order_status, o.order_estimated_delivery_date, o.order_delivered_customer_date, DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) as days,
case 
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) > 0 then 'Earlier'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) = 0 then 'On time'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) >= -3 then '1–3 days late'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) >= -7 then '4–7 days late'
when DATEDIFF(order_estimated_delivery_date, order_delivered_customer_date) >= -14 then '8–14 days late'
else 'More than 14 days late' 
end Delay_category
from order_reviews r left join orders o on r.order_id = o.order_id
where order_delivered_customer_date is not null)
select Delay_category, avg(review_score) as avg_score from Comparing_Score_Average group by Delay_category order by avg_score;

-- "Which product categories have the most unhappy customers? 
-- Show the categories with the lowest average rating, but only include categories with at least 100 reviewed orders, 
-- so small categories don't distort the picture."
-- products (product_category_name)
-- order_reviews (review_score, review_id)
-- order_items for joinin two tables above

select p.product_category_name, r.review_score, r.review_id 
from order_reviews r left join order_items oi on r.order_id = oi.order_id
left join products p on oi.product_id = p.product_id;

-- we have categories with null values, so i am no considering them;
select p.product_category_name, r.review_score, r.review_id 
from order_reviews r left join order_items oi on r.order_id = oi.order_id
left join products p on oi.product_id = p.product_id
where p.product_category_name is not null;

use olist;

select p.product_category_name, avg(r.review_score) as avg_score, count(distinct r.order_id)
from order_reviews r left join order_items oi on r.order_id = oi.order_id
left join products p on oi.product_id = p.product_id
where p.product_category_name is not null 
group by p.product_category_name 
having count(r.order_id) > 100
order by avg_score; 

-- "Is shipping more expensive when the seller and the customer are in different states? 
-- Compare the average shipping cost for same-state and different-state orders. 
-- Do they also take longer to arrive?"
-- sellers (seller_state)
-- customers (customer_state)
-- order_items (freight_value) 
-- orders (order_approved_at, order_delivered_customer_date, order_estimated_delivery_date) 
-- order_items - sellers - orders - customers 
use olist;

select s.seller_state, c.customer_state, oi.freight_value, o.order_approved_at, o.order_delivered_customer_date, o.order_estimated_delivery_date
from order_items oi left join sellers s on oi.seller_id = s.seller_id
left join orders o on oi.order_id = o.order_id
left join customers c on o.customer_id = c.customer_id;

select s.seller_state, c.customer_state, oi.freight_value, o.order_approved_at, o.order_delivered_customer_date, o.order_estimated_delivery_date,
case 
when s.seller_state = c.customer_state then 'same-state'
else 'different-state'
end state_category
from order_items oi left join sellers s on oi.seller_id = s.seller_id
left join orders o on oi.order_id = o.order_id
left join customers c on o.customer_id = c.customer_id;

with Comparing_Shipping_Cost as (select s.seller_state, c.customer_state, oi.freight_value, o.order_approved_at, o.order_delivered_customer_date, o.order_estimated_delivery_date,
case 
when s.seller_state = c.customer_state then 'same-state'
else 'different-state'
end state_category
from order_items oi left join sellers s on oi.seller_id = s.seller_id
left join orders o on oi.order_id = o.order_id
left join customers c on o.customer_id = c.customer_id)
select state_category, avg(freight_value) cost_of_shipping
from Comparing_Shipping_Cost
group by state_category;

with Comparing_Shipping_Cost as (select s.seller_state, c.customer_state, oi.freight_value, o.order_approved_at, o.order_delivered_customer_date, o.order_estimated_delivery_date,
case 
when s.seller_state = c.customer_state then 'same-state'
else 'different-state'
end state_category
from order_items oi left join sellers s on oi.seller_id = s.seller_id
left join orders o on oi.order_id = o.order_id
left join customers c on o.customer_id = c.customer_id)
select state_category, avg(freight_value) cost_of_shipping
from Comparing_Shipping_Cost
group by state_category; 

-- orders (order_approved_at, order_delivered_customer_date, order_estimated_delivery_date) 

with Comparing_Shipping_Cost as (select s.seller_state, c.customer_state, oi.freight_value, o.order_approved_at, o.order_delivered_customer_date, o.order_estimated_delivery_date,
case 
when s.seller_state = c.customer_state then 'same-state'
else 'different-state'
end state_category
from order_items oi left join sellers s on oi.seller_id = s.seller_id
left join orders o on oi.order_id = o.order_id
left join customers c on o.customer_id = c.customer_id)
select state_category, avg(freight_value) cost_of_shipping, avg(datediff(order_delivered_customer_date, order_approved_at)) as avg_delivery_time
from Comparing_Shipping_Cost
group by state_category; 

-- "I need the monthly picture for 2017 and 2018: 
-- revenue and number of orders for each month, 
-- plus the percentage growth compared with the previous month."
-- orders_payments (order_id, payment_value)
-- orders (order_delivered_customer_date) 
use olist;

select op.order_id, op.payment_value, o.order_delivered_customer_date 
from order_payments op left join orders o on op.order_id=o.order_id; 

select date_format(o.order_delivered_customer_date, '%Y') as years, 
date_format(o.order_delivered_customer_date, '%M') as months, sum(op.payment_value) revenue, count(op.order_id) num_of_orders 
from order_payments op left join orders o on op.order_id=o.order_id
group by years, months
having years IN('2017', '2018');  

-- "What percentage of our customers came back and placed a second order? 
-- And for those who did, how many days on average passed between their first and second order?"
-- customers (customer_id, customer_unique_id)
-- orders (order_id, order_approved_at) 

select c.customer_id, c.customer_unique_id, o.order_id, o.order_approved_at 
from customers c left join orders o on c.customer_id = o.customer_id; 

with Percentage as (select c.customer_id, c.customer_unique_id, o.order_id, o.order_approved_at 
from customers c left join orders o on c.customer_id = o.customer_id)
select customer_unique_id, count(customer_id)
from Percentage
group by customer_unique_id;

with Percentage as (select c.customer_id, c.customer_unique_id, o.order_id, o.order_approved_at 
from customers c left join orders o on c.customer_id = o.customer_id),
(select customer_unique_id, count(customer_id)
from Percentage) as new_table,
select count(customer_id)
from Percentage 
having count(customer_unique_id) >= 2; 

with Percentage as (select c.customer_id, c.customer_unique_id, o.order_id, o.order_approved_at 
from customers c left join orders o on c.customer_id = o.customer_id)
select (99441*100)/count(customer_id) from Percentage;

-- "Who are our 10 most valuable customers? 
-- For each, I want their city and state, how many orders they placed, their total spending, 
-- and the date of their last order."
-- customers (customer_id, customer_unique_id, customer_city, customer_state)
-- order_payments (payment_value)
-- orders for joining these two tables above

select c.customer_id, c.customer_unique_id, c.customer_city, c.customer_state, op.payment_value
from customers c left join orders o on c.customer_id = o.customer_id 
left join order_payments op on o.order_id = op.order_id;

with new_table as (select c.customer_id, c.customer_unique_id, c.customer_city, c.customer_state, op.payment_value
from customers c left join orders o on c.customer_id = o.customer_id 
left join order_payments op on o.order_id = op.order_id)
select customer_unique_id, customer_city, customer_state, count(customer_id) as 'Count of orders', sum(payment_value) as 'Total Spending' from new_table
group by customer_unique_id, customer_city, customer_state
order by sum(payment_value) desc
limit 10;	  






