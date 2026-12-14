use berlinairbnb;
select * from berlin_listings_lite;
select * from berlin_reviews_lite;
select distinct district
from berlin_listings_lite
order by district;
select distinct room_type 
from berlin_listings_lite;
select distinct	is_superhost
from berlin_listings_lite;

select listing_id, count(*) as Duplicte_Count
from berlin_listings_lite
group by listing_id
having count(*) >1;
select review_id, count(*) as Duplicate_Count
from berlin_reviews_lite
group by review_id
having count(*) >1
limit 20;
select count(*) as Missing_listing_id
from berlin_listings_lite
where listing_id is Null;
select count(*) as Missing_District
from berlin_listings_lite
where district is null;
select count(*) as Missing_Room_Type
from berlin_listings_lite
where room_type is null;
select count(*) as Missing_Availability 
from berlin_listings_lite
where availability_365 is null;
select count(*) as Missing_prices
from berlin_listings_lite
where price is null;
select count(*) as Missing_Rating
from berlin_listings_lite
where rating is null;

select * from berlin_listings_lite
where availability_365<0
or availability_365>365;

select * from berlin_listings_lite
where min_nights<=0;

show columns from berlin_listings_lite like "price";
select distinct price
from berlin_listings_lite
limit 20;
create or replace view vw_clean_listings as 
select listing_id,
name ,
host_id,
is_superhost,
host_listings,
district,
room_type,
cast(replace(price,'$','') as
decimal	(10,2)) as clean_price,
min_nights,
availability_365,
num_reviews,
rating,
latitude,
longitude
from berlin_listings_lite;

  select * from vw_clean_listings
limit 10;

select * from vw_clean_listings
where clean_price>1000
order by clean_price desc;
select * from vw_clean_listings
where min_nights>365
order by min_nights desc; 

select district,
count(*) as total_listings
from vw_clean_listings
group by district
order by total_listings desc;
select room_type,
count(*) as total_listings
from vw_clean_listings
group by room_type
order by total_listings desc;
select is_superhost,
count(*) as total_listings
from vw_clean_listings
group by is_superhost;
select district,room_type,
count(*) as total_listings
from vw_clean_listings
group by district,room_type
order by district, total_listings desc;

select district,
count(*) as total_listings,
round(count(*)*100/
(select count(*)from vw_clean_listings),2)
as market_share_percentage
from vw_clean_listings
group by district
order by market_share_percentage desc;

select district,
round(avg(clean_price), 2) as average_price
from vw_clean_listings
where clean_price>0
group by district
order by average_price desc;

select is_superhost,
count(*)as total_listings,
round(avg(clean_price), 2) as average_price,
round(avg(rating),2) as average_rating
from vw_clean_listings
where clean_price>0
group by is_superhost;

select
L.district,
count(R.review_id) as total_review
from berlin_listings_lite as L
left join berlin_reviews_lite as R
on L.listing_id = R.listing_id
group by L.district
order by total_review desc;

select	listing_id ,
count(*)as total_review
from berlin_reviews_lite	
group by listing_id
order by total_review  desc
limit 10;

select 
case
when clean_price<50 then "Budget"
when clean_price<100 then"Mid"
when clean_price<200 then "Premium"
else "luxury"
end as price_category,
count(*)as total_listings
from vw_clean_listings
where clean_price >0
group by price_category
order by total_listings desc;

with ranked_listings as
 (select
 listing_id,
 district,
 room_type,
 clean_price,
 rank() over(partition by district
 order by clean_price desc)
 as price_ranked 
 from vw_clean_listings
 where clean_price >0 
 )
 select * from 
 ranked_listings
 where price_ranked<=3;
 
select count(*) as total_rows 
from vw_clean_listings;

