--Brand Performance Analysis:
--Q1.  Analyse the performance of different brands by evaluaƟng customer raƟngs and reviews.
select brandname,
round(avg(ratings)::numeric,2) as average_rating,
sum(reviews) as total_review,
count(product_id) as total_product
from customers
group by brandname
order by average_rating desc,total_review desc limit 10;

--Q2. IdenƟfy top performing brands based on customer feedback and sales data
select brandname,
round(avg(ratings)::numeric,2) as average_rating,
sum(reviews) as total_review,
count(product_id) as total_product,rank() over(order by avg(ratings) desc ,sum(reviews) desc) as brand_rank
from customers
group by brandname
order by brand_rank limit 10

--Q3. Determine which brands offer the best discounts and how these discounts correlate with customer ratings.
SELECT 
    brandname,
    ROUND(AVG(
        CAST(
            REGEXP_REPLACE(discountoffer, '[^0-9]', '', 'g')
            AS NUMERIC
        )
    ), 2) AS avg_discount_percentage,
    
    ROUND(AVG(ratings)::numeric, 2) AS avg_rating,
    
    COUNT(product_id) AS total_products
FROM customers
WHERE discountoffer IS NOT NULL
  AND discountoffer <> '0% OFF'

GROUP BY brandname
ORDER BY avg_discount_percentage DESC
LIMIT 10;

-- Category and Subcategory Analysis:
-- Q1.  Evaluate the distribuƟon of products across various categories and subcategories

select category,
individual_category as sub_category,
count(product_id ) as total_product,round(count(product_id)*100/sum(count(product_id)) over(),2) as percsentage_distribution
from customers
group by category,sub_category
order by total_product desc;

-- Q.2 IdenƟfy the most popular categories based on customer reviews and ratings
select category,round(avg(ratings)::numeric,2) as rating,
sum(reviews) as review,
count(product_id) as total_product
from customers
group by category
order by rating desc,review desc limit 10;


--Q3. Analyse how gender specific categories perform compared to general categories.
select category_by_gender,
count(product_id) as total_product ,
ROUND(AVG(ratings)::numeric, 2) AS avg_rating,
sum(reviews) as total_review
from customers
group by category_by_gender
order by avg_rating desc,total_review desc;

-- Price Analysis:
--Q1.  Analyse the pricing strategies by comparing Original Price and Discount Price.
SELECT 
    brandname,
    
    ROUND(AVG(originalprice::numeric), 2) AS avg_original_price,
    
    ROUND(AVG(discountprice::numeric), 2) AS avg_discount_price,
    
    ROUND(
        AVG(
            REGEXP_REPLACE(discountoffer, '[^0-9.]', '', 'g')::numeric
        ), 
        2
    ) AS avg_discount_percentage

FROM customers

GROUP BY brandname

ORDER BY avg_discount_percentage DESC;


-- Q2. Evaluate the effecƟveness of discount offers in driving customer engagement and sales

select discountoffer,
count(product_id) as total_product,
round(avg(reviews)::numeric,2) as avg_review,
round(avg(ratings)::numeric,2) as avg_rating
from customers
group by discountoffer
order by avg_review desc;

--Q3. IdenƟfy the price range that receives the highest customer raƟngs.
select 
case when discountprice::numeric < 500 then 'Below 500'
     when discountprice::numeric between 500 and 1000 then 'Between 500-1000'
	 when discountprice::numeric between 1000 and 2000 then 'Between 1000-200'
	 when discountprice::numeric between 2000 and 5000 then 'Betwwn 2000-5000'
	 else 'Above 5000'
	 end
	 as price_range,
count(product_id) as total_product,	 
round(avg(reviews)::numeric,2) as avg_review,
round(avg(ratings)::numeric,2) as avg_rating
from customers
group by price_range
order by avg_review desc;

--Customer RaƟngs and Reviews Analysis:
--Q1.  Analyse the correlaƟon between product raƟngs and reviews.
select
round(corr(discountprice::numeric,reviews::numeric)::numeric,3) as price_review_correlation
from customers
	 -- negative correlation -lower priced product get more reviews

--Q2. Determine the impact of product description and discount offers on customer ratings
SELECT 
    CASE 
        WHEN LENGTH(description) < 100 THEN 'Short Description'
        WHEN LENGTH(description) BETWEEN 100 AND 300 THEN 'Medium Description'
        ELSE 'Long Description'
    END AS description_type,

    CASE 
        WHEN REGEXP_REPLACE(discountoffer, '[^0-9]', '', 'g')::numeric = 0 
            THEN 'No Discount'
        WHEN REGEXP_REPLACE(discountoffer, '[^0-9]', '', 'g')::numeric BETWEEN 1 AND 20 
            THEN 'Low Discount (1-20%)'
        WHEN REGEXP_REPLACE(discountoffer, '[^0-9]', '', 'g')::numeric BETWEEN 21 AND 40 
            THEN 'Medium Discount (21-40%)'
        ELSE 'High Discount (Above 40%)'
    END AS discount_category,

    COUNT(product_id) AS total_products,
    
    ROUND(AVG(ratings)::numeric, 2) AS avg_rating

FROM customers

WHERE description IS NOT NULL 
AND ratings IS NOT NULL

GROUP BY  discount_category,description_type

ORDER BY avg_rating DESC;

--Q3. Identify any patterns in customer feedback related to specific brands, categories, or price ranges.

select
brandname,category,
case when discountprice::numeric < 500 then 'Below 500'
     when discountprice::numeric between 500 and 1000 then 'Between 500-1000'
	 when discountprice::numeric between 1000 and 2000 then 'Between 1000-200'
	 when discountprice::numeric between 2000 and 5000 then 'Betwwn 2000-5000'
	 else 'Above 5000'
	 end
	 as price_range,
ROUND(AVG(ratings)::numeric, 2) AS avg_rating,
ROUND(sum(reviews)::numeric, 2) AS total_review
from customers
group by brandname,category,price_range
order by total_review desc;

-- Size Option Analysis:
-- Q1.  Analyse the availability of size options and their impact on customer satisfaction.
select
case
    when array_length(string_to_array(sizeoption,','),1) <= 3 then 'Limited Size (1-3)'
	when array_length(string_to_array(sizeoption,','),1) between 4 and 5 then 'Moderate Size (4-5)'
	else 'Wide Range of Size(6+)'
	end
	as size_availability,
count(*) as total_product,
ROUND(AVG(ratings::numeric), 2) AS avg_rating,
ROUND(sum(reviews::numeric), 2) AS total_review
from customers1
where sizeoption is not null
group by size_availability
order by avg_rating desc;

-- Q2. Identify which size options are most popular among customers.
select
trim(size) as size_option,
count(*) as total_product,
ROUND(AVG(ratings::numeric), 2) AS avg_rating,
ROUND(sum(reviews::numeric), 2) AS total_review
from customers1
cross join 
unnest(string_to_array(sizeoption,',')) as size
--where sizeoption is not null
group by trim(size)
order by total_review desc;

-- Q3. Evaluate how the variety of size options affects product ratings and reviews

select
case
    when array_length(string_to_array(sizeoption,','),1) <= 2 then 'Low Variety (1-3)'
	when array_length(string_to_array(sizeoption,','),1) between 3 and 4 then 'Medium Variety(4-5)'
	else 'High variety(5+)'
	end
	as size_variety,
count(*) as total_product,
ROUND(AVG(ratings::numeric), 2) AS avg_rating,
ROUND(sum(reviews::numeric), 2) AS total_review
from customers1
where sizeoption is not null
group by size_variety
order by avg_rating desc;


	 




  







