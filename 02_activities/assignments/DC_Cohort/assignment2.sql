/* ASSIGNMENT 2 */
--Please write responses between the QUERY # and END QUERY blocks
/* SECTION 2 */

-- COALESCE
/* 1. Our favourite manager wants a detailed long list of products, but is afraid of tables! 
We tell them, no problem! We can produce a list with all of the appropriate details. 

Using the following syntax you create our super cool and not at all needy manager a list:

SELECT 
product_name || ', ' || product_size|| ' (' || product_qty_type || ')'
FROM product


But wait! The product table has some bad data (a few NULL values). 
Find the NULLs and then using COALESCE, replace the NULL with a blank for the first column with
nulls, and 'unit' for the second column with nulls. 

**HINT**: keep the syntax the same, but edited the correct components with the string. 
The `||` values concatenate the columns into strings. 
Edit the appropriate columns -- you're making two edits -- and the NULL rows will be fixed. 
All the other rows will remain the same. */
--QUERY 1

SELECT 
product_name || ', ' || COALESCE(product_size,"")|| ' (' || COALESCE(product_qty_type,"unit") || ')'
FROM product;




--END QUERY


--Windowed Functions
/* 1. Write a query that selects from the customer_purchases table and numbers each customer’s  
visits to the farmer’s market (labeling each market date with a different number). 
Each customer’s first visit is labeled 1, second visit is labeled 2, etc. 

You can either display all rows in the customer_purchases table, with the counter changing on
each new market date for each customer, or select only the unique market dates per customer 
(without purchase details) and number those visits. 
HINT: One of these approaches uses ROW_NUMBER() and one uses DENSE_RANK(). 
Filter the visits to dates before April 29, 2022. */
--QUERY 2
SELECT 
 customer_id, market_date,   
ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY market_date) as visit_num
FROM customer_purchases
WHERE market_date < "2022-04-29"
ORDER BY customer_id;



--END QUERY


/* 2. Reverse the numbering of the query so each customer’s most recent visit is labeled 1, 
then write another query that uses this one as a subquery (or temp table) and filters the results to 
only the customer’s most recent visit.
HINT: Do not use the previous visit dates filter. */
--QUERY 3
DROP TABLE IF EXISTS temp.purchase_ranker;
CREATE TEMP TABLE IF NOT EXISTS temp.purchase_ranker AS
	SELECT 
	 customer_id, market_date 
	,ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY market_date) as recent
	FROM customer_purchases
	;


SELECT customer_id, market_date, recent as most_recent_visit FROM purchase_ranker
WHERE recent= 1  ;
--END QUERY


/* 3. Using a COUNT() window function, include a value along with each row of the 
customer_purchases table that indicates how many different times that customer has purchased that product_id. 

You can make this a running count by including an ORDER BY within the PARTITION BY if desired.
Filter the visits to dates before April 29, 2022. */
--QUERY 4

SELECT DISTINCT product_id, customer_id
,COUNT() OVER (PARTITION BY product_id, customer_id ORDER BY product_id) as count_of_purchases
FROM customer_purchases
WHERE market_date < "2022-04-29";

--END QUERY


-- String manipulations
/* 1. Some product names in the product table have descriptions like "Jar" or "Organic". 
These are separated from the product name with a hyphen. 
Create a column using SUBSTR (and a couple of other commands) that captures these, but is otherwise NULL. 
Remove any trailing or leading whitespaces. Don't just use a case statement for each product! 

| product_name               | description |
|----------------------------|-------------|
| Habanero Peppers - Organic | Organic     |

Hint: you might need to use INSTR(product_name,'-') to find the hyphens. INSTR will help split the column. */
--QUERY 5

SELECT *, 
CASE WHEN INSTR(product_name, '-') = 0 THEN Null
				ELSE substr(product_name, INSTR(product_name, '-') + 1)
				END
				as product_class
FROM product
;



--END QUERY


/* 2. Filter the query to show any product_size value that contain a number with REGEXP. */
--QUERY 6

SELECT *, 
CASE WHEN INSTR(product_name, '-') = 0 THEN Null
				ELSE substr(product_name, INSTR(product_name, '-') + 1)
				END
				as product_class
FROM product
WHERE product_size REGEXP "[0-9]"
;





--END QUERY


-- UNION
/* 1. Using a UNION, write a query that displays the market dates with the highest and lowest total sales.

HINT: There are a possibly a few ways to do this query, but if you're struggling, try the following: 
1) Create a CTE/Temp Table to find sales values grouped dates; 
2) Create another CTE/Temp table with a rank windowed function on the previous query to create 
"best day" and "worst day"; 
3) Query the second temp table twice, once for the best day, once for the worst day, 
with a UNION binding them. */
--QUERY 7

DROP TEMP TABLE IF EXISTS temp.sales1;
CREATE TEMP TABLE IF NOT EXISTS temp.sales1 AS
	SELECT  market_date
	,SUM(quantity * cost_to_customer_per_qty) as amt
	FROM customer_purchases
	GROUP BY market_date

	

SELECT market_date, max(amt) FROM  temp.sales1
UNION
SELECT market_date, min(amt) FROM  temp.sales1


--END QUERY



/* SECTION 3 */

-- Cross Join
/*1. Suppose every vendor in the `vendor_inventory` table had 5 of each of their products to sell to **every** 
customer on record. How much money would each vendor make per product? 
Show this by vendor_name and product name, rather than using the IDs.

HINT: Be sure you select only relevant columns and rows. 
Remember, CROSS JOIN will explode your table rows, so CROSS JOIN should likely be a subquery. 
Think a bit about the row counts: how many distinct vendors, product names are there (x)?
How many customers are there (y). 
Before your final group by you should have the product of those two queries (x*y).  */
--QUERY 8

SELECT 
v.vendor_name, p.product_name
,  SUM(original_price*5)
FROM vendor_inventory as i 
LEFT JOIN vendor as v on i.vendor_id = v.vendor_id
LEFT JOIN product as p on i.product_id = p.product_id
LEFT JOIN (
	SELECT p.product_id as product_id, c.customer_id
	FROM product as p
	CROSS JOIN customer as c
	) as crosstab
	on p.product_id = crosstab.product_id
	GROUP BY vendor_name, product_name
	
	





--END QUERY


-- INSERT
/*1.  Create a new table "product_units". 
This table will contain only products where the `product_qty_type = 'unit'`. 
It should use all of the columns from the product table, as well as a new column for the `CURRENT_TIMESTAMP`.  
Name the timestamp column `snapshot_timestamp`. */
--QUERY 9

DROP TABLE IF EXISTS temp.product_units;
CREATE TEMP TABLE IF NOT EXISTS temp.product_units AS
	SELECT *
	,datetime('now') as snapshot_timestamp
	FROM product
	WHERE product_qty_type = 'unit'



--END QUERY


/*2. Using `INSERT`, add a new row to the product_units table (with an updated timestamp). 
This can be any product you desire (e.g. add another record for Apple Pie). */
--QUERY 10

INSERT INTO temp.product_units
values(24, "Maple Syrup Donut","Box",3, "Dozen", datetime('now'))


--END QUERY


-- DELETE
/* 1. Delete the older record for the whatever product you added. 

HINT: If you don't specify a WHERE clause, you are going to have a bad time.*/
--QUERY 11

DELETE 
FROM temp.product_units
WHERE product_id=24


--END QUERY


-- UPDATE
/* 1.We want to add the current_quantity to the product_units table. 
First, add a new column, current_quantity to the table using the following syntax.

ALTER TABLE product_units
ADD current_quantity INT;

Then, using UPDATE, change the current_quantity equal to the last quantity value from the vendor_inventory details.

HINT: This one is pretty hard. 
First, determine how to get the "last" quantity per product. 
Second, coalesce null values to 0 (if you don't have null values, figure out how to rearrange your query so you do.) 
Third, SET current_quantity = (...your select statement...), remembering that WHERE can only accommodate one column. 
Finally, make sure you have a WHERE statement to update the right row, 
	you'll need to use product_units.product_id to refer to the correct row within the product_units table. 
When you have all of these components, you can run the update statement. */
--QUERY 12


ALTER TABLE temp.product_units
ADD current_quantity INT;

SELECT
product_name, u.product_id
,COALESCE(i.quantity, 0) as recent_inventory
FROM product_units as u
LEFT JOIN
	(
	SELECT product_id, quantity, max(market_date)
	FROM vendor_inventory 
	GROUP BY product_id
	ORDER BY product_id
	) as i
	on u.product_id = i.product_id
	;


--END QUERY



