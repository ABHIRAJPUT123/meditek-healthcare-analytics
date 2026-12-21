-- ============================================================
-- Silver Layer: Parsed & Cleaned Parquet Tables (Vitals & Labs)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA SILVER;

-- 1. Clean Device Vitals
CREATE OR REPLACE TABLE CLEAN_DEVICE_VITALS AS
SELECT
    RAW_DATA:device_id::VARCHAR                             AS DEVICE_ID,
    RAW_DATA:patient_id::VARCHAR                            AS PATIENT_ID,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:reading_ts::VARCHAR)      AS READING_TS,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:reading_ts::VARCHAR)::DATE AS READING_DATE,
    TRY_TO_NUMBER(RAW_DATA:heart_rate::VARCHAR, 6, 2)       AS HEART_RATE,
    TRY_TO_NUMBER(RAW_DATA:spo2::VARCHAR, 5, 2)             AS SPO2,
    TRY_TO_NUMBER(RAW_DATA:bp_sys::VARCHAR, 6, 2)           AS BP_SYS,
    TRY_TO_NUMBER(RAW_DATA:bp_dia::VARCHAR, 6, 2)           AS BP_DIA,
    TRY_TO_NUMBER(RAW_DATA:temp_c::VARCHAR, 5, 2)           AS TEMP_C,
    CASE
        WHEN TRY_TO_NUMBER(RAW_DATA:heart_rate::VARCHAR, 6, 2) NOT BETWEEN 60 AND 100
          OR TRY_TO_NUMBER(RAW_DATA:spo2::VARCHAR, 5, 2) < 95
          OR TRY_TO_NUMBER(RAW_DATA:bp_sys::VARCHAR, 6, 2) > 140
          OR TRY_TO_NUMBER(RAW_DATA:temp_c::VARCHAR, 5, 2) > 38.0
        THEN TRUE
        ELSE FALSE
    END                                                     AS IS_ABNORMAL_VITAL
FROM BRONZE.RAW_DEVICE_VITALS
WHERE RAW_DATA:patient_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY RAW_DATA:device_id::VARCHAR, RAW_DATA:patient_id::VARCHAR, RAW_DATA:reading_ts::VARCHAR
    ORDER BY LOADED_AT DESC
) = 1;

-- 2. Clean Lab Results
CREATE OR REPLACE TABLE CLEAN_LAB_RESULTS AS
SELECT
    RAW_DATA:lab_id::VARCHAR                                AS LAB_ID,
    RAW_DATA:visit_id::VARCHAR                              AS VISIT_ID,
    RAW_DATA:patient_id::VARCHAR                            AS PATIENT_ID,
    RAW_DATA:test_code::VARCHAR                             AS TEST_CODE,
    RAW_DATA:test_name::VARCHAR                             AS TEST_NAME,
    TRY_TO_NUMBER(RAW_DATA:result_value::VARCHAR, 10, 2)    AS RESULT_VALUE,
    RAW_DATA:unit::VARCHAR                                  AS UNIT,
    TRY_TO_NUMBER(RAW_DATA:ref_low::VARCHAR, 10, 2)         AS REF_LOW,
    TRY_TO_NUMBER(RAW_DATA:ref_high::VARCHAR, 10, 2)        AS REF_HIGH,
    UPPER(TRIM(RAW_DATA:abnormal_flag::VARCHAR))            AS ABNORMAL_FLAG,
    CASE
        WHEN UPPER(TRIM(RAW_DATA:abnormal_flag::VARCHAR)) <> 'NORMAL' THEN TRUE
        ELSE FALSE
    END                                                     AS IS_ABNORMAL,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:collected_ts::VARCHAR)    AS COLLECTED_TS,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR)      AS UPDATED_AT
FROM BRONZE.RAW_LAB_RESULTS
WHERE RAW_DATA:lab_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY RAW_DATA:lab_id::VARCHAR
    ORDER BY TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR) DESC NULLS LAST
) = 1;