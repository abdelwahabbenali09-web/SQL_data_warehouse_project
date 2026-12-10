/*
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
Create databases and shemas 
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
the script purpose :
this script will drop the database DataWarehouse if it exists if not he will create the database ,
then create three shemas bronze , silver, gold

Warning: Runing this script will drop the entire 'DataWarehouse' database if it exists.
all data in the database will permently deleted.Proceed with caution and ensure you have proper 
backups before running this script.
*/
Use master;
GO
  
--Drop and recreate the 'DataWarehouse' database
IF EXISTS ( SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE DataWarehouse
END;
GO

--Create the 'DataWarehouse' database
CREATE  DATABASE DataWarehouse;
GO



USE DataWarehouse;
GO

--Create SHEMAS

CREATE SCHEMA Bronze;
GO

CREATE SCHEMA Silver;
GO

CREATE SCHEMA Gold;
GO
