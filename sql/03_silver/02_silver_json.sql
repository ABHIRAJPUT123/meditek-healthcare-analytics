-- ============================================================
-- Silver Layer: Parsed & Cleaned Visits + Diagnoses (JSON)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA SILVER;

-- 1. Clean Visits (Standardized IDs + Flattened Nested Billing)
CREATE OR REPLACE TABLE CLEAN_VISITS AS
SELECT
    TRIM(RAW_DATA:visit_id::VARCHAR)                            AS VISIT_ID,
    TRIM(RAW_DATA:patient_id::VARCHAR)                          AS PATIENT_ID,
    CASE
        WHEN REGEXP_LIKE(TRIM(RAW_DATA:doctor_id::VARCHAR), '^DR[0-9]{2}$')
            THEN 'DOC0' || SUBSTR(TRIM(RAW_DATA:doctor_id::VARCHAR), 3)
        ELSE TRIM(RAW_DATA:doctor_id::VARCHAR)
    END                                                         AS DOCTOR_ID,
    CASE
        WHEN REGEXP_LIKE(TRIM(RAW_DATA:dept_id::VARCHAR), '^D[0-9]{2}$')
            THEN 'D0' || SUBSTR(TRIM(RAW_DATA:dept_id::VARCHAR), 2)
        ELSE TRIM(RAW_DATA:dept_id::VARCHAR)
    END                                                         AS DEPT_ID,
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
    PARTITION BY TRIM(RAW_DATA:visit_id::VARCHAR)
    ORDER BY TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR) DESC NULLS LAST
) = 1;

-- 2. Clean Visit Diagnoses (Select Latest Visit First, Then Flatten)
CREATE OR REPLACE TABLE CLEAN_VISIT_DIAGNOSES AS
WITH latest_visits AS (
    SELECT
        TRIM(RAW_DATA:visit_id::VARCHAR)                   AS VISIT_ID,
        TRIM(RAW_DATA:patient_id::VARCHAR)                 AS PATIENT_ID,
        RAW_DATA:diagnosis                                 AS DIAGNOSIS_ARRAY,
        TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR) AS UPDATED_AT
    FROM BRONZE.RAW_VISITS
    WHERE RAW_DATA:visit_id IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY TRIM(RAW_DATA:visit_id::VARCHAR)
        ORDER BY TRY_TO_TIMESTAMP_NTZ(RAW_DATA:updated_at::VARCHAR) DESC NULLS LAST
    ) = 1
)
SELECT
    v.VISIT_ID,
    v.PATIENT_ID,
    d.value:icd10::VARCHAR       AS ICD10_CODE,
    d.value:description::VARCHAR AS DIAGNOSIS_DESCRIPTION
FROM latest_visits v,
LATERAL FLATTEN(input => v.DIAGNOSIS_ARRAY) d
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY v.VISIT_ID, d.value:icd10::VARCHAR
    ORDER BY v.UPDATED_AT DESC NULLS LAST
) = 1;