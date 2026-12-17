/*
=========================================================================================================================
Stored Procedure: load Silver layer (Bronze -> Silver)
=========================================================================================================================

Script purpose:
	This stored procedure loads data into Silver layer from Bronze layer.
	It performs the following actions:
		-Cleaning the data before inserting into the silver layer.
		-Truncates the Silver tables before loading data.
		-Inserting the data into the silver layer
	Paramètres: 
		None.
	Usage example:
		EXEC Silver.load_Silver;


*/


CREATE OR ALTER PROCEDURE Silver.load_Silver AS
BEGIN
	DECLARE @start_time DATETIME , @end_time DATETIME,@batch_start_time DATETIME ,@batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '================================================';
		PRINT 'loading Silver layer';
		PRINT '================================================';

		PRINT '------------------------------------------------';
		PRINT 'loading CRM tables';
		PRINT '------------------------------------------------';

		SET @start_time=GETDATE();
		PRINT '>> trancating table: Silver.crm_cust_info';
		TRUNCATE TABLE Silver.crm_cust_info;

		PRINT '>> inserting DATA into: Silver.crm_cust_info';
			INSERT INTO Silver.crm_cust_info(cst_id,
				cst_key,
				cst_firstname,
				cst_lastname,
				cst_gndr,
				cst_marital_status,
				cst_create_data)


			SELECT 
			cst_id,
			cst_key,
			TRIM(cst_firstname) AS cst_firstname,
			TRIM(cst_lastname) AS cst_lastname,
			CASE WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'MALE'
			WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'FEMALE' 
			ELSE 'n/a'
			END
			cst_gndr
			,
			CASE WHEN  UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
			WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
			ELSE 'n/a'
			END
			cst_marital_status
			,cst_create_data
			FROM (SELECT * ,
			ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_data DESC) AS flag_last
			FROM Bronze.crm_cust_info
			WHERE cst_id IS NOT NULL)t WHERE flag_last = 1 
		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'

		------------------------------------------------------
		------------------------------------------------------
		SET @start_time=GETDATE();
		PRINT '>> trancating table: Silver.crm_prd_info';
		TRUNCATE TABLE Silver.crm_prd_info;

		PRINT '>>inserting DATA into: Silver.crm_prd_info'
			INSERT INTO Silver.crm_prd_info(
			prd_id,
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt)



			SELECT 
			prd_id,
			REPLACE(SUBSTRING(prd_key,1,5),'-','_') AS cat_id,
			SUBSTRING(prd_key,7,LEN(prd_key)) AS prd_key,
			prd_nm,
			ISNULL(prd_cost,0) AS prd_cost,
			CASE  TRIM(UPPER(prd_line))
				WHEN  'M' THEN 'Mountain'
				WHEN  'R' THEN 'Road'
				WHEN  'S' THEN 'Other Sales'
				WHEN  'T' THEN 'Touring'
				ELSE 'n/a'
			END AS prd_line
				,
			prd_start_dt,
			DATEADD(DAY,-1,LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)) 
			 AS prd_end_dt

			FROM Bronze.crm_prd_info


		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'


		 --------------------------------------------------
		 --------------------------------------------------
		SET @start_time = GETDATE();
		PRINT '>> trancating table: Silver.crm_sales_details';
		TRUNCATE TABLE Silver.crm_sales_details;

		PRINT '>>inserting DATA into: Silver.crm_sales_details'
			INSERT INTO Silver.crm_sales_details(
				sls_ord_num,
				sls_prd_key,
				sls_cust_id,
				sls_order_dt,
				sls_ship_dt,
				sls_due_dt,
				sls_sales,
				sls_quantity,
				sls_price
				)

				SELECT sls_ord_num,
				sls_prd_key,
				sls_cust_id,
				CASE 
					WHEN sls_order_dt =0 OR LEN(sls_order_dt) !=8 THEN NULL
					ELSE CAST(CAST(sls_order_dt AS NVARCHAR(50)) AS DATE)
				END
				sls_order_dt,
				CASE 
					WHEN sls_ship_dt =0 OR LEN(sls_ship_dt) !=8 THEN NULL
					ELSE CAST(CAST(sls_ship_dt AS NVARCHAR(50)) AS DATE)
				END
				sls_ship_dt,
				CASE 
					WHEN sls_due_dt =0 OR LEN(sls_due_dt) !=8 THEN NULL
					ELSE CAST(CAST(sls_due_dt AS NVARCHAR(50)) AS DATE)
				END
				sls_due_dt,
				CASE WHEN sls_sales IS NULL OR sls_sales <=0 OR sls_sales != ABS(sls_price)*sls_quantity
						THEN ABS(sls_price) * sls_quantity
					ELSE sls_sales
				END 
				sls_sales, --Recalculate sales if the original value is missing or incorrect
				CASE WHEN sls_quantity IS NULL OR sls_quantity <=0	
						THEN sls_sales/ABS(sls_price)
					 ELSE sls_quantity
				END

				sls_quantity, 
				CASE WHEN sls_price <= 0 OR sls_price IS NULL 
						THEN ABS(sls_sales)/sls_quantity
					ELSE sls_price
				END 
				sls_price

				FROM Bronze.crm_sales_details

		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'


		--------------------------------------------------------------
		--------------------------------------------------------------
		PRINT '------------------------------------------------';
		PRINT 'loading ERP tables';
		PRINT '------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> trancating table: Silver.erp_cust_az12';
		TRUNCATE TABLE Silver.erp_cust_az12;

		PRINT '>>inserting DATA into: Silver.erp_cust_az12'
			INSERT INTO Silver.erp_cust_az12(cid,
			bdate,
			gen
			)


			SELECT  
			CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LEN(cid))
				 ELSE cid
			END AS cid,
			CASE WHEN bdate > GETDATE() THEN NULL
				 ELSE bdate
			END
			bdate,
			CASE 
				WHEN TRIM(UPPER(gen)) IN ('F','Female') THEN 'Female'
				WHEN 'M' IN ('M','Male') THEN 'Male'
				ELSE 'n/a'
			END
			gen
			FROM Bronze.erp_cust_az12

		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'


		---------------------------------------------------------------
		---------------------------------------------------------------

		SET @start_time = GETDATE();
		PRINT '>> trancating table: Silver.erp_loc_a101';
		TRUNCATE TABLE Silver.erp_loc_a101;

		PRINT '>>inserting DATA into: Silver.erp_loc_a101'
			INSERT INTO Silver.erp_loc_a101(
			cid,
			cntry
			)

			SELECT  
				replace(cid,'-','') AS cid,
				CASE 
					WHEN cntry IN ('US','USA','United States') THEN 'United States'
					WHEN cntry IN ('DE','Germany') THEN 'Germany'
					WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
					ELSE TRIM(cntry)
				END  cntry 

			FROM Bronze.erp_loc_a101

		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'



		----------------------------------------------------------------
		----------------------------------------------------------------
		SET @start_time=GETDATE();
		PRINT '>> trancating table: Silver.erp_px_cat_g1v2';
		TRUNCATE TABLE Silver.erp_px_cat_g1v2;

		PRINT '>>inserting DATA into: Silver.erp_px_cat_g1v2'
			INSERT INTO Silver.erp_px_cat_g1v2(
			id,
			cat,
			subcat,
			maintenance
			)

			SELECT id,
			cat,
			subcat,
			maintenance
			FROM Bronze.erp_px_cat_g1v2

		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'

		SET @batch_end_time = GETDATE();
		PRINT '==================================================================================='
		PRINT 'Loading Silver layer is completed'
		PRINT 'Total load duration : '+CAST(DATEDIFF(second,@batch_start_time,@batch_end_time) AS NVARCHAR)+'seconds';
		PRINT '==================================================================================='

	END TRY

	BEGIN CATCH
		PRINT '============================================';
		PRINT 'ERROR OCCURED DURING LOADING Silver LAYER';
		PRINT '============================================';
		PRINT 'ERROR MESSAGE'+ERROR_MESSAGE();
		PRINT 'ERROR NUMBER'+ CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'ERROR STATE'+ CAST(ERROR_STATE() AS NVARCHAR);
	END CATCH
END




EXEC Silver.load_Silver;