-- ============================================================
-- Bronze Layer: Raw Parquet Ingestion (Device Vitals & Lab Results)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA BRONZE;

-- 1. Raw Device Vitals Table
CREATE OR REPLACE TABLE RAW_DEVICE_VITALS (
    RAW_DATA  VARIANT,
    LOADED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO RAW_DEVICE_VITALS (RAW_DATA)
FROM (
    SELECT $1
    FROM @MEDITEK_S3_STAGE/parquet/
)
PATTERN = '.*device_vitals.*\.parquet'
FILE_FORMAT = (FORMAT_NAME = FF_PARQUET)
ON_ERROR = 'CONTINUE';

-- 2. Raw Lab Results Table
CREATE OR REPLACE TABLE RAW_LAB_RESULTS (
    RAW_DATA  VARIANT,
    LOADED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO RAW_LAB_RESULTS (RAW_DATA)
FROM (
    SELECT $1
    FROM @MEDITEK_S3_STAGE/parquet/
)
PATTERN = '.*lab_results.*\.parquet'
FILE_FORMAT = (FORMAT_NAME = FF_PARQUET)
ON_ERROR = 'CONTINUE';