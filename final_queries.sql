-- Task 1 — from the Finance team

-- "We want to understand how our customers pay. For each payment method, how many orders used it, how much money came through it in total, and what's the average amount per order?"

SELECT op.payment_type,
       COUNT(DISTINCT op.order_id)                                     AS orders_count,
       ROUND(SUM(op.payment_value), 2)                                 AS total_amount,
       ROUND(SUM(op.payment_value) / COUNT(DISTINCT op.order_id), 2)   AS avg_per_order
FROM order_payments op
JOIN orders o ON o.order_id = op.order_id
WHERE o.order_status <> 'canceled'
GROUP BY op.payment_type
ORDER BY total_amount DESC;

-- Task 2 — from the Head of Sales

-- "Which product categories bring in the most money? I need the top 10, with English names, and what percentage of our total revenue each one represents."

select translation.product_category_name_english, sum(oi.price) as sum, round((sum(oi.price)*100)/(sum(sum(oi.price)) over ()),2) as percentage
from order_items oi left join products p on oi.product_id = p.product_id
left join product_category_name_translation translation on p.product_category_name = translation.product_category_name
group by p.product_category_name
order by sum(oi.price) desc
limit 10;

-- Task 3 — from Marketing

-- "Before planning campaigns, I'd like to know when customers shop. On which days of the week and at which hours of the day do we receive the most orders?"

with hourly as (select weekday(order_purchase_timestamp) as num_of_day,          
                       dayname(order_purchase_timestamp) as name_of_day,         
                       hour(order_purchase_timestamp) as hours,                  
                       count(*) as num_of_order
                from orders group by num_of_day, name_of_day, hours),
ranked as (select *, rank() over (partition by num_of_day order by num_of_order desc) as rnk   
           from hourly)
select name_of_day, hours as peak_hour, num_of_order
from ranked
where rnk = 1
order by num_of_day;

-- Task 4 — from Operations

-- "We promise customers a delivery date. How often do we break that promise? Show me the share of late deliveries for each month, so I can see if we're getting better or worse."

with Time as (select date_format(order_delivered_customer_date, '%Y-%m') as month_name,   
case 
when order_delivered_customer_date > order_estimated_delivery_date then 'Late'
else 'In Time'
end as time
from orders
where order_delivered_customer_date is not null)                                       
select month_name,
       round(sum(case when time = 'Late' then 1 else 0 end) * 100 / count(time), 2) as late_share   
from Time
group by month_name                                                                    
order by month_name;

-- Task 5 — from the Seller Relations team

-- "Who are our 10 best sellers by revenue? For each one, tell me which state they're in, how many orders they fulfilled, and how many different products they sell."

with The_whole_table as (select oi.order_id, o.order_status, oi.seller_id, s.seller_state, oi.product_id, oi.price
from order_items oi left join orders o on oi.order_id = o.order_id
left join sellers s on oi.seller_id = s.seller_id)
select seller_id, seller_state, count(distinct order_id) as num_of_orders, count(distinct product_id) as num_of_dis_prod, sum(price) as revenue
from The_whole_table
where order_status = 'delivered'
group by seller_id, seller_state
order by revenue desc limit 10;

-- Task 6 — from Marketing

-- "In which 10 states do we have the most customers? For each state, I also want to know how much a customer spends on average there."

WITH new_table AS (
    SELECT c.customer_unique_id, c.customer_state, oi.price, oi.freight_value
    FROM customers c
    LEFT JOIN orders o       ON c.customer_id = o.customer_id
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
),
Customer_Spend AS (
    SELECT customer_state, customer_unique_id,
           SUM(price + freight_value) AS total_spend
    FROM new_table
    WHERE price IS NOT NULL
    GROUP BY customer_state, customer_unique_id
)
SELECT customer_state,
       COUNT(*)                   AS unique_customers,          
       ROUND(AVG(total_spend), 2) AS avg_spend_per_customer     
FROM Customer_Spend
GROUP BY customer_state                                         
ORDER BY unique_customers DESC                                  
LIMIT 10; 

-- Task 7 — from Customer Experience

-- "I suspect late deliveries are hurting our ratings. Can you compare the average review score of orders delivered on time with those delivered late? If you can, also show how the score changes as the delay gets longer."

with Comparing_Review_Score as (select r.order_id, r.review_score,
case 
when DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date) > 0 then 'late'
else 'on time'
end Delay
from order_reviews r left join orders o on r.order_id = o.order_id
where o.order_delivered_customer_date is not null)                    
select Delay, round(avg(review_score), 2) as avg_score
from Comparing_Review_Score
group by Delay;

-- This one is complete ✅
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

-- Task 8 — from the Product team

-- "Which product categories have the most unhappy customers? Show the categories with the lowest average rating, but only include categories with at least 100 reviewed orders, so small categories don't distort the picture."

select p.product_category_name, round(avg(r.review_score), 2) as avg_score,
       count(distinct r.order_id) as reviewed_orders
from order_reviews r left join order_items oi on r.order_id = oi.order_id
left join products p on oi.product_id = p.product_id
where p.product_category_name is not null
group by p.product_category_name
having count(distinct r.order_id) >= 100                              
order by avg_score;

-- Task 9 — from Logistics

-- "Is shipping more expensive when the seller and the customer are in different states? Compare the average shipping cost for same-state and different-state orders. Do they also take longer to arrive?"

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

-- Task 10 — from the CEO

-- "I need the monthly picture for 2017 and 2018: revenue and number of orders for each month, plus the percentage growth compared with the previous month."

WITH monthly AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS ym,
           SUM(oi.price)                                    AS revenue,
           COUNT(DISTINCT o.order_id)                       AS num_of_orders
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND YEAR(o.order_purchase_timestamp) IN (2017, 2018)
    GROUP BY ym
)
SELECT ym,
       revenue,
       num_of_orders,
       LAG(revenue) OVER (ORDER BY ym) AS prev_revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY ym))
             / LAG(revenue) OVER (ORDER BY ym) * 100, 2) AS growth_pct
FROM monthly
ORDER BY ym;

-- Task 11 — from the Retention team

-- "What percentage of our customers came back and placed a second order? And for those who did, how many days on average passed between their first and second order?"

WITH numbered AS (
    SELECT c.customer_unique_id,
           o.order_purchase_timestamp,
           ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                              ORDER BY o.order_purchase_timestamp) AS order_no
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
),
per_customer AS (
    SELECT customer_unique_id,
           COUNT(*) AS num_orders,
           MAX(CASE WHEN order_no = 1 THEN order_purchase_timestamp END) AS first_order,
           MAX(CASE WHEN order_no = 2 THEN order_purchase_timestamp END) AS second_order
    FROM numbered
    GROUP BY customer_unique_id
)
SELECT COUNT(*)                                                  AS all_customers,
       SUM(CASE WHEN num_orders >= 2 THEN 1 ELSE 0 END)          AS returning_customers,
       ROUND(SUM(CASE WHEN num_orders >= 2 THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS returning_pct,
       ROUND(AVG(DATEDIFF(second_order, first_order)), 1)        AS avg_days_to_2nd_order
FROM per_customer;

-- Task 12 — from the Head of Sales

-- "Who are our 10 most valuable customers? For each, I want their city and state, how many orders they placed, their total spending, and the date of their last order."

with new_table as (select c.customer_unique_id, c.customer_city, c.customer_state, op.payment_value,
       o.order_id, o.order_purchase_timestamp                                       
from customers c left join orders o on c.customer_id = o.customer_id 
left join order_payments op on o.order_id = op.order_id)
select customer_unique_id, customer_city, customer_state,
       count(distinct order_id) as 'Count of orders',                              
       sum(payment_value) as 'Total Spending',
       max(order_purchase_timestamp) as 'Last order date'                          
from new_table
group by customer_unique_id, customer_city, customer_state
order by sum(payment_value) desc
limit 10;
