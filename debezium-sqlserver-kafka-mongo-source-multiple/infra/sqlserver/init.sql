-- ==========================
-- CREATE DATABASES
-- ==========================
CREATE DATABASE Common;
GO
CREATE DATABASE Sales;
GO

-- ==========================
-- ENABLE CDC
-- ==========================
USE Common;
EXEC sys.sp_cdc_enable_db;
GO

USE Sales;
EXEC sys.sp_cdc_enable_db;
GO

-- ==========================
-- TABLES
-- ==========================
USE Common;

CREATE TABLE dbo.Product (
  ProductCode VARCHAR(20) PRIMARY KEY,
  ProductName VARCHAR(100),
  CategoryCode VARCHAR(20),
  UpdatedAt DATETIME2 DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.ProductCategory (
  CategoryCode VARCHAR(20) PRIMARY KEY,
  CategoryName VARCHAR(100),
  UpdatedAt DATETIME2 DEFAULT SYSDATETIME()
);

EXEC sys.sp_cdc_enable_table
  @source_schema = 'dbo',
  @source_name = 'Product',
  @role_name = NULL;

EXEC sys.sp_cdc_enable_table
  @source_schema = 'dbo',
  @source_name = 'ProductCategory',
  @role_name = NULL;

-- ==========================
-- SALES
-- ==========================
USE Sales;

CREATE TABLE dbo.TransDetail (
  TransCode VARCHAR(30) PRIMARY KEY,
  TransDate DATE,
  ProductCode VARCHAR(20),
  UpdatedAt DATETIME2 DEFAULT SYSDATETIME()
);

EXEC sys.sp_cdc_enable_table
  @source_schema = 'dbo',
  @source_name = 'TransDetail',
  @role_name = NULL;
