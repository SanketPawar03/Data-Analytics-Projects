select * from zudio;


--store Level Analysis
-- Q1. Which store locations (city/state/country) generate the highest revenue?
--in india bhopal city generate highest revenue and it located in uttar Pradesh
select country,
state,city,sum(revenue) as total_revenue
from zudio
group by country,state,city
order by  total_revenue desc limit 10;

-- Q2. How does store size (selling_area_size) impact total revenue?
-- yes,store size increases then total_revenue also increases
select selling_area_size,
sum(revenue) as total_revenue
from zudio
group by selling_area_size
order by selling_area_size desc ;

-- Q3.Is there a relationship between staff count and store performance?
-- no there is no relationship between staff count anmd store performance.
select store_number,
staff_count,
sum(revenue) as total_revenue
from zudio 
group by store_number,staff_count
order by total_revenue desc;

-- Q4. Do owned stores perform better than rented ones in terms of revenue?
-- no,rented one perform better but there is no big difference between this two,they both perform same.
select 
store_type,
sum(revenue) as total_revenue,
AVG(revenue) AS avg_transaction_revenue
from zudio
group by store_type
order by total_revenue desc;

-- Q5. How does parking availability affect the number of orders?
--there is no any effect of parking availability on number of order
select parking_availability,
count(order_id) as total_order
from zudio
group by parking_availability
order by total_order desc;

-- Q6. Does the age of the store (based on store_open_date) influence sales?
--no store_open_date does not influence sales
select store_open_date,
count(order_id) as total_order
from zudio
group by store_open_date
order by total_order desc;

-- Manager Performance
-- Q7. Which store managers are associated with the highest performing stores?
select store_number,
sum(revenue) as total_revenue,
store_manager
from zudio
group by store_number,store_manager
order by total_revenue desc;

-- Q8. What is the average sales per manager across different regions?

SELECT
    state,
    AVG(manager_sales) AS avg_sales_per_manager
FROM (
    SELECT
        state,
        store_manager,
        SUM(revenue) AS manager_sales
    FROM zudio
    GROUP BY state, store_manager
) AS manager_data
GROUP BY state
ORDER BY avg_sales_per_manager DESC;

-- Q9. Is there any correlation between manager experience and store success?

-- Product and Sales Analysis
-- Q10. Which product categories (Men, Women, Kids) generate the most revenue?
-- Kids category generate most revenue

select category,
sum(revenue) as total_revenue
from zudio
group by category
order by total_revenue desc;

-- Q11. Which clothing types (T-shirts, Jeans, Dresses) are top selling?
-- Dresses have top selling

select clothing_type,
count(order_id) as total_sell
from zudio
group by clothing_type 
order by total_sell desc;

-- Q12. What is the monthly trend of product sales?
 select
 EXTRACT(YEAR FROM order_date) AS year,
 EXTRACT(MONTH FROM order_date) AS month,
 SUM(quantity) AS total_units_sold,
 sum(revenue) as total_revenue
 from zudio
 group by EXTRACT(year from order_date), EXTRACT(MONTH FROM order_date)
 order by year,month;

-- Q13. Which products have the highest revenue per unit sold?
--so shirts have highest revenue per unit sold

select clothing_type,
sum(revenue) as total_revenue,
sum(quantity) as total_unityt_sold,
sum(revenue)/sum(quantity) as revenue_per_unit
from zudio
group by clothing_type
order by revenue_per_unit  desc;

-- Q14. Are high-priced products sold in higher or lower quantities?
-- no high price product is have equl amount of sell
select clothing_type,
price,sum(quantity) as total_unit_sold
from zudio
group by clothing_type ,price
order by price desc;

-- • Customer Insights
-- 15. Who are the top 10 most valuable customers by total spend?
select 
customer_id,
sum(revenue) as total_spend
from zudio
group by customer_id
order by total_spend desc limit 10;

-- Q16. What is the average spend per customer by region?
select state,
customer_id,
avg(total_spend_per_customer) as average_spend_per_customer
from (
      select
	  state,
	  customer_id,
	  sum(revenue) as total_spend_per_customer
	  from zudio
	  group by state,customer_id
) as customer_data
group by state,customer_id
order by average_spend_per_customer desc;

-- Q17. Are there seasonal patterns in customer purchasing behaviour?

SELECT
    CASE
        WHEN EXTRACT(MONTH FROM order_date) IN (11, 12, 1, 2)
            THEN 'Winter'
        WHEN EXTRACT(MONTH FROM order_date) IN (3, 4, 5, 6)
            THEN 'Summer'
        WHEN EXTRACT(MONTH FROM order_date) IN (7, 8, 9, 10)
            THEN 'Monsoon'
    END AS season,

    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(quantity) AS total_units_sold,
    SUM(revenue) AS total_revenue

FROM zudio

GROUP BY season
 

ORDER BY unique_customers DESC;

-- Q18. How does customer location impact purchase volume?

select state, 
count(distinct(customer_id)) as unique_customers,
sum(quantity) as total_unit_sold
from zudio
group by state
order by total_unit_sold desc ;

-- Security & Operations
-- Q19. Do stores with more security features perform better in terms of sales?

SELECT
    security_features,
    CASE
        WHEN security_features = 'CCTV, Alarm' THEN 2
        WHEN security_features IN ('CCTV', 'Alarm') THEN 1
        ELSE 0
    END AS security_feature_count,
    SUM(quantity) AS total_units_sold,
    SUM(revenue) AS total_sales
FROM zudio
GROUP BY security_features
ORDER BY security_feature_count DESC;

-- Q20. Is there a pattern between operating hours and number of daily orders?


SELECT
    operating_hours,
    COUNT(order_id) AS total_orders
FROM zudio
GROUP BY operating_hours
ORDER BY total_orders DESC;











































































