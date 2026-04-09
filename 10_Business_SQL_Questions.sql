--10 questions
-- select * from tbl_yelp_businesses limit 10
-- select * from tbl_yelp_reviews limit 10

--1 find number of businesses in each category
with cte as(
select business_id, trim(A.value) as Category
from tbl_yelp_businesses
,lateral split_to_table(categories, ',') A
)
select category, count(*) as no_of_businesses
from cte
group by Category
order by no_of_businesses desc

-- 2 Find the top 10 users who have reviewed the most businesses in the 'Restaurants' category
select r.user_id, count(distinct b.business_id) 
from tbl_yelp_reviews r
inner join tbl_yelp_businesses b
on r.BUSINESS_ID= b.BUSINESS_ID
where categories ilike '%Restaurants%'
group by r.user_id
order by 2 desc
limit 10

--3 Find the most popular categories of businesses( based on number of reviews)
with cte as(
select business_id, trim(A.value) as Category
from tbl_yelp_businesses
,lateral split_to_table(categories, ',') A
)
select cte.Category, count(*) as no_of_reviews from cte
inner join tbl_yelp_reviews r
on cte.business_id = r.business_id
group by Category
order by no_of_reviews desc

--4- Find the top 3 most recent reviews for each business
 with cte as(
 select business_id, review_date, 
row_number() over(partition by business_id order by review_date desc) as rnk
from tbl_yelp_reviews)

select * from cte 
where rnk <=3

--5 Find the month with the highest number of reviews
select extract(month from review_date) as month, count(*) as no_of_reviews
from tbl_yelp_reviews
group by month
order by no_of_reviews desc
limit 1

--6 Find the percentage of 5_star reviews for each business
select business_id,
round(sum(case when review_stars = '5' then 1 else 0 end) * 100 / count(*),2) as percen_5_star_reviews
from tbl_yelp_reviews
group by business_id

--7 Find the top 5 most reviewed businesses in each city
select * from(
select b.city, b.business_id, count(*) as no_of_reviews,
row_number() over(partition by b.city order by count(*) desc) as rnk
from tbl_yelp_reviews r
inner join tbl_yelp_businesses b
on r.business_id = b.business_id
group by b.city, b.business_id)
where rnk <= 5

--8 Find the average rating of businesses that have atleast 100 reviews
select b.business_id, count(*) as no_of_reviews, avg(r.review_stars) as avg_rating
from tbl_yelp_businesses b
inner join tbl_yelp_reviews r 
on b.business_id = r.BUSINESS_ID
group by 1
having no_of_reviews >= 100

--9 List the top 10 users who have written the most reviews. along with the businesses they reviewed
with cte as(select r.user_id, count(*) as no_of_reviews
from tbl_yelp_reviews r
inner join tbl_yelp_businesses b
on b.business_id = r.BUSINESS_ID
group by r.USER_ID
order by no_of_reviews desc
limit 10)

select user_id, business_id 
from tbl_yelp_reviews
where user_id in (select user_id from cte)
group by 1, 2
order by user_id

--10 Find the top 10 business with highest positive sentiment reviews
select business_id, count(*) as positive_sentiments
from tbl_yelp_reviews
where sentiments = 'Positive'
group by business_id
order by positive_sentiments desc
limit 10

