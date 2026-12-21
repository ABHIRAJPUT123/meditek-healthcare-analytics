-- ============================================================
-- Silver Layer: Parsed & Cleaned Visits + Diagnoses (JSON)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA SILVER;

-- 1. Clean Visits (Flattened Nested Billing Object)
CREATE OR REPLACE TABLE CLEAN_VISITS AS
SELECT
    RAW_DATA:visit_id::VARCHAR                                  AS VISIT_ID,
    RAW_DATA:patient_id::VARCHAR                                AS PATIENT_ID,
    RAW_DATA:doctor_id::VARCHAR                                 AS DOCTOR_ID,
    RAW_DATA:dept_id::VARCHAR                                   AS DEPT_ID,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:visit_ts::VARCHAR)            AS VISIT_TS,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:visit_ts::VARCHAR)::DATE      AS VISIT_DATE,
    UPPER(TRIM(RAW_DATA:visit_type::VARCHAR))                   AS VISIT_TYPE,
    UPPER(TRIM(RAW_DATA:status::VARCHAR))                       AS STATUS,
    TRY_TO_NUMBER(RAW_DATA:billing:amount::VARCHAR, 12, 2)      AS BILLING_AMOUNT,
    COALESCE(RAW_DATA:billing:currency::VARCHAR, 'INR')         AS BILLING_CURRENCY,
    COALESCE(RAW_DATA:billing:insurance_covered::BOOLEAN, FALSE) AS INSURANCE_COVERED,
    ARRAY_SIZE(RAW_DATA:diagnosis)                              AS DIAGNOSIS_COUNT,
    TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR)          AS UPDATED_AT
FROM BRONZE.RAW_VISITS
WHERE RAW_DATA:visit_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY RAW_DATA:visit_id::VARCHAR
    ORDER BY TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR) DESC NULLS LAST
) = 1;

-- 2. Clean Visit Diagnoses (Exploded Diagnosis Array)
CREATE OR REPLACE TABLE CLEAN_VISIT_DIAGNOSES AS
SELECT
    v.RAW_DATA:visit_id::VARCHAR            AS VISIT_ID,
    v.RAW_DATA:patient_id::VARCHAR          AS PATIENT_ID,
    d.value:icd10::VARCHAR                  AS ICD10_CODE,
    d.value:description::VARCHAR            AS DIAGNOSIS_DESCRIPTION
FROM BRONZE.RAW_VISITS v,
LATERAL FLATTEN(input => v.RAW_DATA:diagnosis) d
WHERE v.RAW_DATA:visit_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY v.RAW_DATA:visit_id::VARCHAR, d.value:icd10::VARCHAR
    ORDER BY TRY_TO_TIMESTAMP_NTZ(v.RAW_DATA:updated_at::VARCHAR) DESC NULLS LAST
) = 1;