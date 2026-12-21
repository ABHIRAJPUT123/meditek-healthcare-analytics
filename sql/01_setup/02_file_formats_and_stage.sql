-- ============================================================
-- Step 2: Create File Formats (CSV, JSON, Parquet) & S3 Stage
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA BRONZE;

-- 1. CSV File Format (Departments, Doctors, Patients)
CREATE OR REPLACE FILE FORMAT FF_CSV
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    NULL_IF = ('NULL', 'null', '');

-- 2. JSON File Format (NDJSON / JSON Lines for Visits)
CREATE OR REPLACE FILE FORMAT FF_JSON
    TYPE = 'JSON';

-- 3. Parquet File Format (Device Vitals, Lab Results)
CREATE OR REPLACE FILE FORMAT FF_PARQUET
    TYPE = 'PARQUET';

-- External S3 Stage
CREATE OR REPLACE STAGE MEDITEK_S3_STAGE
    STORAGE_INTEGRATION = MEDITEK_S3_INTEGRATION
    URL = 's3://meditek-snowflake-project-gm2026-final/';