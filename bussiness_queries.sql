create database cust_analysis;
use cust_analysis;
select* from sales_data
limit 20;

-- Tot revenue by gender
select gender,sum(purchase_amount) as revenue from sales_data 
group by gender;  

-- Customers using discount with above average spending
select customer_id , discount_applied, purchase_amount from sales_data
where discount_applied ='yes' and purchase_amount >= (select Avg(purchase_amount) from sales_data);

-- Top 5 hihest rated purchased item
select item_purchased ,ROUND(Avg(review_rating ),2) as avg_rating from sales_data
group by item_purchased 
order by avg_rating desc
limit 5;

-- Avg purchase amount by shipping type
select shipping_type, round(avg(purchase_amount),2) from sales_data
where shipping_type in ("Standard" , "Express")
group by shipping_type;

-- Subscription status analysis
select subscription_status, count(customer_id) as tot_customers,
 round(Avg(purchase_amount),2) as avg_spend ,round(sum(purchase_amount),2) as  avg_spend
 from sales_data
 group by subscription_status
 order by   avg_spend , avg_spend desc;
 
 -- product with highest discount rate
select item_purchased,
 round(100*sum(case when discount_applied = 'Yes' then 1 else 0 end)/count(*),2) as discount_rate
 from sales_data
 group by item_purchased
 order by discount_rate desc
 limit 5;

-- customer segmentatin with previous purchase 
with customer_type as (
select customer_id, previous_purchases, 
case when previous_purchases =1 then "New"
     when previous_purchases between 2 and 10 then "Returning"
     else "loyal"
     end as customer_segment
from sales_data)
select customer_segment, count(*) as "Number of Customers"
from customer_type
group by customer_segment;

-- Repeat buyer based on subscription status
select subscription_status,
count(customer_id) as repeat_buyers 
from sales_data
where previous_purchases>5
group by subscription_status;
  
  -- Total revenue by age group
 select age_group, sum(purchase_amount)  as tot_revenue
 from sales_data
 group by age_group
 order by tot_revenue desc;
 



