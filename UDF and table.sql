--UDF

create table reviews (review varchar (200));
insert into reviews values('I love this product! It ;works perfectly');
insert into reviews values('This product is okay, but it could be better.');
insert into reviews values('I hate this product. It stopped working after a week.');
insert into reviews values('This product is okay.Not that great');
insert into reviews values('This product is not good. But I can use');

select review,analyze_sentiment(review) from reviews

create or replace function analyze_sentiment(text STRING)
returns string
language python
runtime_version = '3.11'
packages = ('textblob')
handler = 'sentiment_analyzer'
AS $$
from textblob import TextBlob
def sentiment_analyzer(text):
    analysis = TextBlob(text)
    if analysis.sentiment.polarity > 0:
        return 'Positive'
    elif analysis.sentiment.polarity == 0:
        return 'Neutral'
    else:
        return 'Negative'
$$;

--Yelp reviews table
create or replace table yelp_reviews (review_text variant)

select * from yelp_reviews
limit 10

create or replace table tbl_yelp_reviews as
select review_text:business_id::string as business_id,
review_text:date::date as review_date,
review_text:stars::string as review_stars,
review_text:text::string as review_text,
review_text:user_id::string as user_id,
analyze_sentiment(review_text) as sentiments
from yelp_reviews



select * from tbl_yelp_reviews
limit 100

--Yelp Business table
create or replace table yelp_businesses (business_text variant)

select * from yelp_businesses
limit 10

create table tbl_yelp_businesses as
select business_text:business_id::string as business_id, 
business_text:review_count::number as review_count,
business_text:stars::number as stars,
business_text:state::string as state,
business_text:city::string as city,
business_text:categories::string as categories
from yelp_businesses

select * from tbl_yelp_businesses
limit 100