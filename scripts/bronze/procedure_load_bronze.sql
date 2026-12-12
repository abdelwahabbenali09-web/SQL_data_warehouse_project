/*
=========================================================================================================================
Stored Procedure: load Bronze layer (Source -> Bronze)
=========================================================================================================================

Script purpose:
	This stored procedure loads data into the 'bronze' from external csv files.
	It performs the following actions:
		-Truncates the bronze tables before loading data.
		-Uses the 'BLUK INSERT' command to load data from csv files into bronze tables.
	Paramètres: 
		None.
	Usage example:
		EXEC Bronze.load_bronze;


*/



CREATE OR ALTER PROCEDURE Bronze.load_bronze AS
BEGIN
	DECLARE @start_time DATETIME , @end_time DATETIME,@batch_start_time DATETIME ,@batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '================================================';
		PRINT 'loading Bronze layer';
		PRINT '================================================';

		PRINT '------------------------------------------------';
		PRINT 'loading CRM tables';
		PRINT '------------------------------------------------';

		SET @start_time=GETDATE();
		PRINT '>> trancating table: Bronze.crm_cust_info';
		TRUNCATE TABLE Bronze.crm_cust_info;

		PRINT '>> inserting DATA into: Bronze.crm_cust_info';
		BULK INSERT Bronze.crm_cust_info 
		FROM 'C:\Users\BENALI\Desktop\abdelwahab\abdelwahab\data_warehouse\source_crm\cust_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'

		------------------------------------------------------
		------------------------------------------------------
		SET @start_time=GETDATE();
		PRINT '>> trancating table: Bronze.crm_prd_info';
		TRUNCATE TABLE Bronze.crm_prd_info;

		PRINT '>>inserting DATA into: Bronze.crm_prd_info'
		BULK INSERT Bronze.crm_prd_info
		FROM 'C:\Users\BENALI\Desktop\abdelwahab\abdelwahab\data_warehouse\source_crm\prd_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'


		 --------------------------------------------------
		 --------------------------------------------------
		SET @start_time = GETDATE();
		PRINT '>> trancating table: Bronze.crm_sales_details';
		TRUNCATE TABLE Bronze.crm_sales_details;

		PRINT '>>inserting DATA into: Bronze.crm_sales_details'
		BULK INSERT Bronze.crm_sales_details
		FROM 'C:\Users\BENALI\Desktop\abdelwahab\abdelwahab\data_warehouse\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'


		--------------------------------------------------------------
		--------------------------------------------------------------
		PRINT '------------------------------------------------';
		PRINT 'loading ERP tables';
		PRINT '------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> trancating table: Bronze.erp_cust_az12';
		TRUNCATE TABLE Bronze.erp_cust_az12;

		PRINT '>>inserting DATA into: Bronze.erp_cust_az12'
		BULK INSERT Bronze.erp_cust_az12
		FROM 'C:\Users\BENALI\Desktop\abdelwahab\abdelwahab\data_warehouse\source_erp\CUST_AZ12.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'


		---------------------------------------------------------------
		---------------------------------------------------------------

		SET @start_time = GETDATE();
		PRINT '>> trancating table: Bronze.erp_loc_a101';
		TRUNCATE TABLE Bronze.erp_loc_a101;

		PRINT '>>inserting DATA into: Bronze.erp_loc_a101'
		BULK INSERT Bronze.erp_loc_a101
		FROM 'C:\Users\BENALI\Desktop\abdelwahab\abdelwahab\data_warehouse\source_erp\LOC_A101.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'



		----------------------------------------------------------------
		----------------------------------------------------------------
		SET @start_time=GETDATE();
		PRINT '>> trancating table: Bronze.erp_px_cat_g1v2';
		TRUNCATE TABLE Bronze.erp_px_cat_g1v2;

		PRINT '>>inserting DATA into: Bronze.erp_px_cat_g1v2'
		BULK INSERT Bronze.erp_px_cat_g1v2
		FROM 'C:\Users\BENALI\Desktop\abdelwahab\abdelwahab\data_warehouse\source_erp\PX_CAT_G1V2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
		PRINT '>>--------------------------------'

		SET @batch_end_time = GETDATE();
		PRINT '==================================================================================='
		PRINT 'Loading bronze layer is completed'
		PRINT 'Total load duration : '+CAST(DATEDIFF(second,@batch_start_time,@batch_end_time) AS NVARCHAR)+'seconds';
		PRINT '==================================================================================='

	END TRY

	BEGIN CATCH
		PRINT '============================================';
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER';
		PRINT '============================================';
		PRINT 'ERROR MESSAGE'+ERROR_MESSAGE();
		PRINT 'ERROR NUMBER'+ CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'ERROR STATE'+ CAST(ERROR_STATE() AS NVARCHAR);
	END CATCH
END