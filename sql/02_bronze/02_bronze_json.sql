-- ============================================================
-- Bronze Layer: Raw JSON Ingestion (Patient Visits)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA BRONZE;

-- Raw Visits Table (VARIANT preserves full semi-structured JSON)
CREATE OR REPLACE TABLE RAW_VISITS (
    RAW_DATA  VARIANT,
    LOADED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

COPY INTO RAW_VISITS (RAW_DATA)
FROM (
    SELECT $1
    FROM @MEDITEK_S3_STAGE/json/
)
PATTERN = '.*visits.*\.json'
FILE_FORMAT = (FORMAT_NAME = FF_JSON)
ON_ERROR = 'CONTINUE';