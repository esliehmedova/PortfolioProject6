use olist;
-- checking customer table
select * from customers;
-- the number of null values of each column 
-- First version
select count(*) - count(customer_id) as null_customer_id,
count(*) - count(customer_unique_id) as nul_customer_unique_id,
count(*) - count(customer_zip_code_prefix) as null_zip_code_prefix,
count(*) - count(customer_city) as null_customer_city,
count(*) - count(customer_state) as null_state
from customers;
-- second version
select 'customer_id' as column_name,
count(*) - count(customer_id) as null_count
from customers
union all 
select 'customer_unique_id',
count(*) - count(customer_unique_id)
from customers
union all
select 'customer_zip_code_prefix',
count(*) - count(customer_zip_code_prefix)
from customers
union all 
select 'customer_city',
count(*) - count(customer_city)
from customers
union all
select 'customer_state',
count(*) - count(customer_state)
from customers; 
-- check unique customer_city and customer_state, if there are some same cities with different spelling we will standardize them 
select distinct customer_city as unique_city from customers order by customer_city; 
select distinct lower(trim(customer_city)) as unique_city from customers order by unique_city;
select distinct customer_state as unique_state from customers; 

-- checking geolocation
select * from geolocation;

-- checking if there is any city name with different spelling
select distinct geolocation_city from geolocation order by geolocation_city;
-- from this query I noticed that there are some city names with unmeaningless simvols, so we are going to find out all of them 
-- then delete

select geolocation_city, count(*) as rows_count,
case 
when geolocation_city REGEXP '^[^[:alnum:] ]' THEN 'start'
WHEN geolocation_city REGEXP '[^[:alnum:] ]$' THEN 'end'
           ELSE 'middle'
       END AS position
FROM geolocation
WHERE geolocation_city REGEXP '[^[:alnum:] ]'
GROUP BY geolocation_city
ORDER BY position, geolocation_city; 
-- names i think we should do some cleaning
-- 'maceia³'
-- '4o. centenario'
-- 'florian&oacute;polis'
-- 'lambari d%26apos%3boeste'
-- 'olho-d agua do borges'
-- 'olho-d\'água do borges'
-- 'olhos d''agua'
-- 'olhos-d agua'
-- 'rio de janeiro, rio de janeiro, brasil'
-- 'sa£o paulo'
-- 'santa bárbara d''oeste'
-- 'santa bárbara d`oeste'
-- 'são joão do pau d%26apos%3balho'
-- '...arraial do cabo'
-- '* cidade'
-- '´teresopolis'

-- with the help of this query, we will find out same cities with different spelling

select distinct geolocation_city collate utf8mb4_bin  as city from geolocation; 

with unique_spellings as (select distinct geolocation_city collate utf8mb4_bin  as city from geolocation)
SELECT GROUP_CONCAT(city SEPARATOR ' | ') AS variants,
       COUNT(*) AS spellings
FROM unique_spellings
GROUP BY city COLLATE utf8mb4_0900_ai_ci
HAVING COUNT(*) > 1;

SET SQL_SAFE_UPDATES = 0;

SELECT DISTINCT geolocation_city AS old_value,
      REPLACE(REPLACE(REPLACE(geolocation_city,
                         '%26apos%3b', ''''),   -- URL kodu  → '
                         '&apos;',     ''''),   -- HTML kodu → '
                         '&oacute;',   'ó')     -- HTML kodu → ó AS new_value
FROM geolocation
WHERE geolocation_city LIKE '%&%' OR geolocation_city LIKE '%\%%';

UPDATE geolocation
SET geolocation_city = REPLACE(REPLACE(REPLACE(geolocation_city,
                         '%26apos%3b', ''''),   -- URL kodu  → '
                         '&apos;',     ''''),   -- HTML kodu → '
                         '&oacute;',   'ó')
WHERE geolocation_city LIKE '%&%' OR geolocation_city LIKE '%\%%'; 


SELECT DISTINCT geolocation_city AS old_value,
       TRIM(SUBSTRING_INDEX(geolocation_city, ',', 1)) AS new_value
FROM geolocation
WHERE geolocation_city LIKE '%,%';

UPDATE geolocation
SET geolocation_city = TRIM(SUBSTRING_INDEX(geolocation_city, ',', 1))
WHERE geolocation_city LIKE '%,%';

SELECT DISTINCT geolocation_city AS old_value,
REGEXP_REPLACE(geolocation_city, '^[^[:alnum:]]+', '') AS new_value
FROM geolocation
WHERE geolocation_city REGEXP '^[^[:alnum:]]'; 

UPDATE geolocation
SET geolocation_city = REGEXP_REPLACE(geolocation_city, '^[^[:alnum:]]+', '')
WHERE geolocation_city REGEXP '^[^[:alnum:]]';

SELECT DISTINCT geolocation_city AS old_value,
REGEXP_REPLACE(geolocation_city, '[`´’]', '''') AS new_value
FROM geolocation
WHERE geolocation_city REGEXP '[`´’]';

UPDATE geolocation
SET geolocation_city = REGEXP_REPLACE(geolocation_city, '[`´’]', '''')
WHERE geolocation_city REGEXP '[`´’]';

-- let's create our own function later we will need it in other tables' cleaning proccess.

DELIMITER $$

CREATE FUNCTION remove_accents(s VARCHAR(255))
RETURNS VARCHAR(255)
DETERMINISTIC NO SQL
BEGIN
    SET s = REPLACE(s, 'á', 'a'); SET s = REPLACE(s, 'à', 'a');
    SET s = REPLACE(s, 'â', 'a'); SET s = REPLACE(s, 'ã', 'a');
    SET s = REPLACE(s, 'ä', 'a');
    SET s = REPLACE(s, 'é', 'e'); SET s = REPLACE(s, 'è', 'e');
    SET s = REPLACE(s, 'ê', 'e'); SET s = REPLACE(s, 'ë', 'e');
    SET s = REPLACE(s, 'í', 'i'); SET s = REPLACE(s, 'ì', 'i');
    SET s = REPLACE(s, 'î', 'i'); SET s = REPLACE(s, 'ï', 'i');
    SET s = REPLACE(s, 'ó', 'o'); SET s = REPLACE(s, 'ò', 'o');
    SET s = REPLACE(s, 'ô', 'o'); SET s = REPLACE(s, 'õ', 'o');
    SET s = REPLACE(s, 'ö', 'o');
    SET s = REPLACE(s, 'ú', 'u'); SET s = REPLACE(s, 'ù', 'u');
    SET s = REPLACE(s, 'û', 'u'); SET s = REPLACE(s, 'ü', 'u');
    SET s = REPLACE(s, 'ç', 'c'); SET s = REPLACE(s, 'ñ', 'n');
    RETURN s;
END$$

DELIMITER ;

UPDATE geolocation
SET geolocation_city = remove_accents(geolocation_city)
WHERE geolocation_city COLLATE utf8mb4_bin
   <> remove_accents(geolocation_city) COLLATE utf8mb4_bin;


SELECT geolocation_city, COUNT(*) AS rows_count
FROM geolocation
WHERE geolocation_city REGEXP '[^a-z0-9 ''-]'
GROUP BY geolocation_city;

UPDATE geolocation SET geolocation_city = 'sao paulo' WHERE geolocation_city = 'sa£o paulo';
UPDATE geolocation SET geolocation_city = 'maceio'    WHERE geolocation_city = 'maceia³'; 

SELECT geolocation_city, COUNT(*) AS rows_count
FROM geolocation
WHERE geolocation_city REGEXP '[^a-z0-9 ''-]'
GROUP BY geolocation_city;

UPDATE geolocation
SET geolocation_city = '4o centenario'
WHERE geolocation_city IN ('4o. centenario', '4º centenario');

select * from geolocation;

select odd.geolocation_city as odd_name, other.geolocation_city, count(*) as rows_count
from geolocation odd left join geolocation other
on odd.geolocation_zip_code_prefix = other.geolocation_zip_code_prefix
WHERE odd.geolocation_city LIKE '%(%'
GROUP BY odd.geolocation_city, other.geolocation_city
ORDER BY odd_name, rows_count DESC; 

update geolocation
set geolocation_city = 'cabo frio'
where geolocation_city ='tamoios (cabo frio)';

update geolocation 
set geolocation_city = replace(geolocation_city, ' - distrito', '')
where geolocation_city like '% - distrito%'; 

UPDATE geolocation
SET geolocation_city = TRIM(SUBSTRING_INDEX(geolocation_city, '(', 1))
WHERE geolocation_city LIKE '%(%';

UPDATE geolocation
SET geolocation_city = 'itabata'
WHERE geolocation_city = 'itabatan';
-- this query gives us zero because we cleaned all!
SELECT geolocation_city, COUNT(*) AS rows_count
FROM geolocation
WHERE geolocation_city REGEXP '[^a-z0-9 ''-]'
GROUP BY geolocation_city;

select * from geolocation;

-- now let's find out the number of nulls for each column

select count(*) - count(geolocation_zip_code_prefix) as zip_code,
count(*) - count(geolocation_lat) as geo_lat,
count(*) - count(geolocation_lng) as geo_lng,
count(*) - count(geolocation_city) as geo_city,
count(*) - count(geolocation_state) as geo_state
from geolocation; 

select 'geolocation_zip_code_prefix' as col_name,
count(*) - count(geolocation_zip_code_prefix) as num_null
from geolocation
union all 
select 'geolocation_lat' as col_name,
count(*) - count(geolocation_lat) as num_null
from geolocation
union all 
select 'geolocation_lng' as col_name,
count(*) - count(geolocation_lng) as num_null
from geolocation
union all 
select 'geolocation_city' as col_name,
count(*) - count(geolocation_city) as num_null
from geolocation
union all 
select 'geolocation_state' as col_name,
count(*) - count(geolocation_state) as num_null
from geolocation;  

-- let's check order_items 

select * from order_items;

-- check null values
select count(*) - count(order_id) as order_id,
count(*) - count(order_item_id) as order_item_id,
count(*) - count(product_id) as product_id,
count(*) - count(seller_id) as seller_id,
count(*) - count(shipping_limit_date) as shipping_limit_date,
count(*) - count(price) as price,
count(*) - count(freight_value) as freight_value
from order_items; 

select 'order_id' as col_name,
count(*) - count(order_id) as null_count
from order_items
union all
select 'order_item_id' as col_name,
count(*) - count(order_item_id) as null_count
from order_items
union all
select 'product_id' as col_name,
count(*) - count(product_id) as null_count
from order_items
union all
select 'seller_id' as col_name,
count(*) - count(seller_id) as null_count
from order_items
union all 
select 'ordshipping_limit_dateer_id' as col_name,
count(*) - count(shipping_limit_date) as null_count
from order_items
union all
select 'price' as col_name,
count(*) - count(price) as null_count
from order_items
union all
select 'freight_value' as col_name,
count(*) - count(freight_value) as null_count
from order_items;
-- delete time in shipping limit_date column, only keep date
select date_format(shipping_limit_date, '%Y-%m-%d') from order_items;
set sql_safe_updates=0;
update order_items
set shipping_limit_date = date_format(shipping_limit_date, '%Y-%m-%d');
select * from order_items;
select * from order_payments;
select * from order_reviews; -- we have some nulls here but in review section but it is okay, i will not use this table commonly
select * from orders;
-- we have some unavailable order_status 
-- we have some nulls in order_approved_at, order_delivered_customer_date, order_delivered_carrier_date columns. 
-- let's have a look to those rows
select * from orders
where order_approved_at is null or order_delivered_customer_date is null or order_delivered_carrier_date; 
select * from product_category_name_translation;
select * from products;
select * from sellers;
-- in these tables we have some nulls but i will decide whether i should delete them 
-- or keep through the process of extracting insights from the date




 

