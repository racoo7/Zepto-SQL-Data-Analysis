select * 
from zepto_data;

-- Changed the names of the columns
alter table zepto_data
rename column name to Name,
rename column mrp to MRP,
rename column discountPercent to Disc_Percent,
rename column availableQuantity to Avail_Qty,
rename column discountedSellingPrice to Disc_SP,
rename column weightInGms to Weight_in_gms,
rename column outOfStock to Stock_Out,
rename column quantity to Qty;

-- DATA EXPLORATION

-- Total count of rows
Select count(*) as Total_rows
from zepto_data;

-- Finding Null Values
select * 
from zepto_data
where category is null
or name is null
or mrp is null
or Disc_Percent is null
or Avail_Qty is null
or Disc_SP is null
or Weight_in_gms is null
or Stock_Out is null
or qty is null;
-- there is no null values in the dataset

-- Different product categories available in the dataset
select distinct category
from zepto_data
order by category;

-- count of products in stock vs out of stock
select stock_out, count(*) as Total_count
from zepto_data
group by stock_out
order by stock_out desc;

-- Product names present multiple times
select name, count(*) as Occurences
from zepto_data
group by name
order by occurences desc;

-- DATA CLEANING

-- Checking any product whose MRP could be zero
select *
from zepto_data
where MRP = 0 or Disc_SP = 0;
-- Here, I found a single product whose MRP and Discounted Selling Price is 0. Hence, I am gonna delete this row as MRP could never be zero.

-- Deleting the 0 price row
delete
from zepto_data
where mrp = 0;
-- Now I have 3731 rows only.

-- Just noticed that the MRP is in paise and not in Rupees. Have to convert it now!
update zepto_data
set MRP = MRP / 100.0,
disc_sp = disc_sp / 100.0;

select * 
from zepto_data;

-- Replaced the `"` sign from the start and end of the name
update zepto_data
set name = replace(name, '"','');
-- Done with cleaning, Now, Lets answer some business questions.

-- Q1. Find the top 10 best-value products based on the discount percentage.
select distinct name, mrp, Disc_Percent
from zepto_data
order by Disc_Percent desc
limit 10;

-- Q2. What are the Products with High MRP but Out of Stock
select distinct name, MRP, stock_out
from zepto_data
where Stock_Out = 'True'
order by MRP desc;
/* If we see MRP above 300, then there are 4 products which are out of stock 
	and should be in stock if customer buy them frequently 
*/
    
-- Q3. Calculate Estimated Revenue for each category
select category,
	sum(Disc_SP * Avail_Qty) as Estimated_Revenue
from zepto_data
group by category
order by estimated_revenue;

-- Q4. Find all products where MRP is greater than ₹500 and discount is less than 10%.
select distinct name, MRP, Disc_Percent
from zepto_data
where MRP > 500 and Disc_Percent < 10
order by mrp desc, Disc_Percent desc;

-- Q5. Identify the top 5 categories offering the highest average discount percentage.
select category, round(avg(Disc_Percent),2) as avg_Disc_Percent
from zepto_data
group by category
order by avg_Disc_Percent desc
limit 5;
/* Fruits & Vegetables category have the highest average discount percentage - 15.46%, 
	followed by Meats, Fish & Eggs category with 11.03% 
*/

-- Q6. Find the price per gram for products above 100g and sort by best value.
select 
	distinct name, 
    Weight_in_gms, 
    Disc_SP,
    round(Disc_SP/Weight_in_gms,2) as Price_per_gm
from zepto_data
where Weight_in_gms > 100
order by Price_per_gm;

-- Q7. Group the products into categories like Low, Medium, Bulk.
select distinct name, Weight_in_gms,
	case
		when Weight_in_gms > 5000 then "Bulk"
        when Weight_in_gms > 1000 then "Medium"
        else "Low"
	end as Weight_Category
from zepto_data;

-- Q8. What is the Total Inventory Weight Per Category
select category, 
	concat(round(sum(Avail_Qty * Weight_in_gms)/1000,2), ' Kgs') as Total_Weight_in_KGs
from zepto_data
group by category
order by Total_Weight_in_KGs desc;