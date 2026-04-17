   use ecommerce
   select * from payments;

-- Q1. To simplify its financial reports, Amazon India needs to standardize 
-- payment values. Round the average payment values to integer (no decimal) 
-- for each payment type and display the results sorted in ascending order.

    select payment_type , round(avg(payment_value)) as rounded_avg_payment
	from payments 
    group by payment_type
	order by payment_type asc
    
-- Q2. To refine its payment strategy, Amazon India wants to know the
--     distribution of orders by payment type. Calculate the percentage of 
--     total orders for each payment type,rounded to one decimal place, and 
--     display them in descending order
 
 
      select payment_type,
      round(count(distinct order_id) * 100/ 
       (select count(distinct order_id) from payments) ,1) as Percentage
      from payments 
      group by payment_type
      order by percentage desc

-- Q3. Amazon India seeks to create targeted promotions for products within specific price ranges. 
-- Identify all products priced between 100 and 500 BRL that contain the word 'Smart' in their name. 
-- Display these products, sorted by price in descending order.

-- select * from product
select  p.product_id
from 
product  p
left join order_items o
on p.product_id = o.product_id
where (price between 100 and 500) and  product_category_name like "%smart%"


 -- Q4 To identify seasonal sales patterns, Amazon India needs to focus on the most
 -- successful months. Determine the top 3 months with the highest total sales value, rounded to the nearest integer.
 
 select monthname(order_purchase_timestamp) as month_name , sum(i.price) as Total_price
 from orders o
 left join order_items i
 on o.order_id = i. order_id
 group by month_name
 order by Total_price desc
 limit 3
 
 -- Q5 Amazon India is interested in product categories with significant price variations. 
 -- Find categories where the difference between the maximum and minimum product prices is greater than 500 BRL.

select 
    p.product_category_name,
    MAX(o.price) AS max_price, MIN(o.price) AS min_price,
    MAX(o.price) - MIN(o.price) AS difference
from product p
join order_items o
on p.product_id = o.product_id
group by p.product_category_name
HAVING MAX(o.price) - MIN(o.price) > 500;


-- Q6 To enhance the customer experience, Amazon India wants to find which payment types have the most
 -- consistent transaction amounts. Identify the payment types with the least variance in transaction amounts,
 -- sorting by the smallest standard deviation first.
 
 select stddev(payment_value) as std
 , payment_type
 from payments
 group by payment_type
 order by std asc
 
 -- Q7 Amazon India wants to identify products that may have incomplete name in order to fix it from their end.
 -- Retrieve the list of products where the 
 -- product category name is missing or contains only a single character.
  
  select product_id, product_category_name
  from product
  where product_category_name is null
  or char_length(product_category_name) = 1
 
 -- --------------------------------------------------------------------------------------------------------------------
-- Q1. Amazon India wants to understand which payment types are most popular across different order value segments 
-- (e.g., low, medium, high). Segment order values into three ranges: orders less than 200 BRL, 
-- between 200 and 1000 BRL, and over 1000 BRL. Calculate the count of each payment type within these ranges and
--  display the results in descending order of count

select count(order_id) as count,
(case when price < 200 then "low" 
     when price between 200 and 1000 then "medimum"
     when price >1000 then "high"
end) category 
from order_items
group by category

-- Q2 Amazon India wants to analyse the price range and average price for each product category. Calculate the minimum,
--  maximum, and average price for each category, and list them in descending order by the average price.

select p.product_category_name,min(o.price), max(o.price), avg(o.price)
from product as p
left join order_items as o
on p.product_id = o.product_id
group by product_category_name
order by avg(o.price) desc

-- Q3 Amazon India wants to identify the customers who have placed multiple orders over time. Find all customers with
-- more than one order, and display their customer unique IDs along with the total number of orders they have placed.

select customer_id , count(order_id) x
from orders
group by customer_id 
having x>1


-- Q4 Amazon India wants to categorize customers into different types ('New – order qty. = 1' ;  'Returning' –order qty.
-- 2 to 4;  'Loyal' – order qty. >4) based on their purchase history. Use
-- a temporary table to define these categories and join it with the customers table to update and display the customer types.
select * from customers c
left join 
(select customer_id , count(order_id) x,
(case when count(order_id)=1 then "New" 
when count(order_id) >1 and count(order_id)< 4 then "Returning"
when count(order_id)> 4 then "Loyal"
end) as type
from orders
group by customer_id ) t
on c.customer_id = t.customer_id;


-- Q5 Amazon India wants to know which product categories generate the most revenue. Use joins between
--  the tables to calculate the total revenue for each product category. Display the top 5 categories.

select product_category_name , sum(o.price) x from product p
join order_items o
on p.product_id = o.product_id
group by product_category_name 
order by x desc
limit 5

-- -------------------------------------------------------------------------------------------------------------------------

-- Q1. The marketing team wants to compare the total sales between different seasons. Use a subquery to calculate total sales for each season 
-- (Spring, Summer, Autumn, Winter) based on order purchase dates, and display the results. Spring is in the months of 
-- March, April and May. Summer is from June to August and Autumn is between September and November and rest months are Winter. 

SELECT 
    season,
    SUM(price) AS total_sales
FROM
(
    SELECT 
        o.order_id,
        i.price,
        CASE
            WHEN MONTH(o.order_purchase_timestamp) IN (3,4,5) THEN 'Spring'
            WHEN MONTH(o.order_purchase_timestamp) IN (6,7,8) THEN 'Summer'
            WHEN MONTH(o.order_purchase_timestamp) IN (9,10,11) THEN 'Autumn'
            ELSE 'Winter'
        END AS season
    FROM orders o
    JOIN order_items i
    ON o.order_id = i.order_id
) AS seasonal_sales
GROUP BY season;

-- Q2. The inventory team is interested in identifying products that have sales volumes above the overall average.
-- Write a query that uses a subquery to filter products with a total quantity sold above the average quantity.

SELECT 
    product_id,
    SUM(order_item_id) AS total_quantity_sold
FROM order_items
GROUP BY product_id
HAVING SUM(order_item_id) >
(
    SELECT 
        AVG(total_qty)
    FROM
    (
        SELECT 
            product_id,
            COUNT(*) AS total_qty
        FROM order_items
        GROUP BY product_id
    ) AS avg_table
); 

-- Q3 To understand seasonal sales patterns, the finance team is analysing the monthly revenue trends over the past year 
-- (year 2018). Run a query to calculate total revenue generated each month and identify periods of peak
-- and low sales. Export the data to Excel and create a graph to visually represent revenue changes across the months. 

SELECT 
    MONTH(order_purchase_timestamp) AS month,
    SUM(price) AS total_revenue
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE YEAR(order_purchase_timestamp) = 2018
GROUP BY MONTH(order_purchase_timestamp)
ORDER BY month;

-- Q4 A loyalty program is being designed  for Amazon India. Create a segmentation based on purchase frequency: ‘Occasional’
-- for customers with 1-2 orders, ‘Regular’ for 3-5 orders, and ‘Loyal’ for more than 5 
-- orders. Use a CTE to classify customers and their count and generate a chart in Excel to show the proportion of each segment.

WITH customer_orders AS
(
    SELECT 
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
)

SELECT 
    CASE
        WHEN total_orders BETWEEN 1 AND 2 THEN 'Occasional'
        WHEN total_orders BETWEEN 3 AND 5 THEN 'Regular'
        ELSE 'Loyal'
    END AS customer_segment,
    COUNT(*) AS customer_count
FROM customer_orders
GROUP BY customer_segment;

-- Q5 Amazon wants to identify high-value customers to target for an exclusive rewards  program. You are required to rank customers based on their average order value 
-- (avg_order_value) to find the top 20 customers.

WITH customer_aov AS
(
    SELECT 
        o.customer_id,
        AVG(oi.price) AS avg_order_value
    FROM orders o
    JOIN order_items oi
    ON o.order_id = oi.order_id
    GROUP BY o.customer_id
)

SELECT 
    customer_id,
    avg_order_value,
    RANK() OVER (ORDER BY avg_order_value DESC) AS customer_rank
FROM customer_aov
LIMIT 20;



-- Q6 To understand how different payment methods affect monthly sales growth, Amazon wants to compute the total sales for each payment method and calculate the month-over-month growth rate for the past year (year 2018). Write query to first calculate total monthly sales for each payment method, then compute the percentage change from the previous month.

WITH monthly_sales AS
(
    SELECT 
        p.payment_type,
        YEAR(o.order_purchase_timestamp) AS yr,
        MONTH(o.order_purchase_timestamp) AS mn,
        SUM(oi.price) AS total_sales
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN payments p
        ON o.order_id = p.order_id
    WHERE YEAR(o.order_purchase_timestamp) = 2018
    GROUP BY p.payment_type, yr, mn
)

SELECT 
    payment_type,
    mn AS month,
    total_sales,
    ROUND(
        (total_sales - LAG(total_sales) OVER (PARTITION BY payment_type ORDER BY mn)) 
        / LAG(total_sales) OVER (PARTITION BY payment_type ORDER BY mn) * 100,
        2
    ) AS mom_growth_percent
FROM monthly_sales
ORDER BY payment_type, month;