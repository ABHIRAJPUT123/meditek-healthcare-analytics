-- ============================================================
-- Silver Layer: Parsed & Cleaned Visits (JSON)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE CLEAN_VISITS AS
SELECT
    RAW_DATA:visit_id::VARCHAR                           AS VISIT_ID,
    RAW_DATA:patient_id::VARCHAR                         AS PATIENT_ID,
    RAW_DATA:doctor_id::VARCHAR                          AS DOCTOR_ID,
    RAW_DATA:dept_id::VARCHAR                            AS DEPT_ID,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:visit_ts::VARCHAR)     AS VISIT_TS,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:visit_ts::VARCHAR)::DATE AS VISIT_DATE,
    UPPER(TRIM(RAW_DATA:visit_type::VARCHAR))            AS VISIT_TYPE,
    UPPER(TRIM(RAW_DATA:status::VARCHAR))                AS STATUS,
    TRY_TO_NUMBER(RAW_DATA:billing_amount::VARCHAR, 12, 2) AS BILLING_AMOUNT,
    COALESCE(RAW_DATA:billing_currency::VARCHAR, 'USD')  AS BILLING_CURRENCY,
    COALESCE(RAW_DATA:insurance_covered::BOOLEAN, FALSE) AS INSURANCE_COVERED,
    ARRAY_SIZE(RAW_DATA:diagnoses)                       AS DIAGNOSIS_COUNT,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR)   AS UPDATED_AT
FROM BRONZE.RAW_VISITS
WHERE RAW_DATA:visit_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY RAW_DATA:visit_id::VARCHAR
    ORDER BY TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR) DESC NULLS LAST
) = 1;