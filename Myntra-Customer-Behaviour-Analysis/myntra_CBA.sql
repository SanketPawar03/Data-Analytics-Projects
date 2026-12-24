
--Brand Performance Analysis:
-- Analyse the performance of different brands by evaluaƟng customer raƟngs and reviews.
select brandname,
rouavg(ratings),2) as average_rating,
sum(review) as total_review,
count(product_id) as total_product
from customers
group by brandname
order by average_rating desc,total_review desc limit 10;
