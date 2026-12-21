-- ============================================================
-- Step 1: Create Warehouse, Database, and Medallion Schemas
-- ============================================================

CREATE WAREHOUSE IF NOT EXISTS MEDITEK_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE;

CREATE DATABASE IF NOT EXISTS MEDITEK_DB;

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;

-- Medallion Architecture Schemas
CREATE SCHEMA IF NOT EXISTS BRONZE;
CREATE SCHEMA IF NOT EXISTS SILVER;
CREATE SCHEMA IF NOT EXISTS GOLD;