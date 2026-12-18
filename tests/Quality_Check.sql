/*
====================================================================================================
Quality Checks
====================================================================================================
Script Purpose:

    This script performs various quality checks for data consistency, accuracy,
    and standardization across the 'silver' schemas. It includes checks for:
    - Null or duplicate primary keys.
    - Unwanted spaces in string fields.
    - Data standardization and consistency.
    - Invalid date ranges and orders.
    - Data consistency between related fields.


Usage Notes:

    - Run these checks after data loading Silver Layer.
    - Investigate and resolve any discrepancies found during the checks.
====================================================================================================
*/


	
SELECT * FROM Silver.crm_sales_details

-- Check for nulls or duplicates in  Primary Key
--Expectation no result

SELECT cid,count(*)
	  FROM Bronze.erp_cust_az12
	  GROUP BY cid
	  HAVING COUNT(*) > 1 OR cid IS NULL

-- Check for unwanted sspaces
-- Expectation: no result
	SELECT cid FROM Bronze.erp_cust_az12
	WHERE cid !=TRIM(cid)

-- Data standardization & consistency
	SELECT DISTINCT prd_line FROM Silver.crm_sales_details

	SELECT DISTINCT cst_marital_status FROM 

	SELECT * FROM Silver.crm_sales_details

--Check for nulls and negative numbers
--Expectation : no result
	SELECT *
	FROM Silver.crm_sales_details
	WHERE prd_cost < 0 or prd_cost IS NULL;


--Check for invalid date orders
SELECT *
FROM Silver.crm_sales_details
WHERE sls_order_dt > sls_due_dt or   sls_order_dt > sls_ship_dt


--Check for invalid dates
SELECT NULLIF(sls_order_dt,0), sls_order_dt
FROM Silver.crm_sales_details
WHERE sls_order_dt <=0

--check for invalid integers
SELECT sls_sales 
FROM Silver.crm_sales_details
WHERE sls_sales < 0


--Check Data Consistency: Between Sales, Quantity, and Price
-- >> Sales = Quantity * Price
-- >> Values must not be  NULL, zero, or negative.

SELECT sls_sales, sls_quantity,sls_price
FROM Silver.crm_sales_details
WHERE sls_price != sls_sales*sls_quantity OR
sls_sales IS NULL OR sls_sales<=0 OR
sls_quantity IS NULL OR sls_quantity<=0 OR
sls_price IS NULL OR sls_price <=0
ORDER BY sls_sales, sls_quantity,sls_price

SELECT * FROM Silver.crm_sales_details*

--------------------------------------erp_cust_az12-------------------------------------------------------------------

--Identify out of range dates
SELECT DISTINCT * 
FROM Silver.erp_cust_az12
WHERE bdate > GETDATE()

--Data standardization and consistency
SELECT DISTINCT gen
FROM Silver.erp_cust_az12

--------------------------------------erp_cust_az12-------------------------------------------------------------------
--Data standardization and consistency
SELECT DISTINCT cntry
FROM Bronze.erp_loc_a101
ORDER BY cntry


--------------------------------------erp_px_cat_g1v2-------------------------------------------------------------------
--Data standardization and consistency
SELECT DISTINCT maintenance
FROM Bronze.erp_px_cat_g1v2
WHERE maintenance = TRIM(maintenance)

SELECT * FROM Silver.erp_px_cat_g1v2
