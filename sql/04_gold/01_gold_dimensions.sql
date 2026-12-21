-- ============================================================
-- Gold Layer: Dimension Tables (Star Schema)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA GOLD;

-- 1. Date Dimension
CREATE OR REPLACE TABLE DIM_DATE AS
WITH date_spine AS (
    SELECT DATEADD(DAY, SEQ4(), '2026-01-01'::DATE) AS FULL_DATE
    FROM TABLE(GENERATOR(ROWCOUNT => 365))
)
SELECT
    TO_NUMBER(TO_CHAR(FULL_DATE, 'YYYYMMDD')) AS DATE_KEY,
    FULL_DATE,
    YEAR(FULL_DATE)                           AS YEAR,
    MONTH(FULL_DATE)                          AS MONTH,
    MONTHNAME(FULL_DATE)                      AS MONTH_NAME,
    DAY(FULL_DATE)                            AS DAY,
    DAYNAME(FULL_DATE)                        AS DAY_NAME
FROM date_spine;

-- 2. Departments Dimension
CREATE OR REPLACE TABLE DIM_DEPARTMENTS AS
SELECT
    DEPT_ID,
    DEPT_NAME,
    LOCATION
FROM SILVER.CLEAN_DEPARTMENTS;

-- 3. Doctors Dimension
CREATE OR REPLACE TABLE DIM_DOCTORS AS
SELECT
    DOCTOR_ID,
    DOCTOR_NAME,
    DEPT_ID,
    SPECIALITY,
    EXPERIENCE_YEARS
FROM SILVER.CLEAN_DOCTORS;

-- 4. Patients Dimension (Includes Fallback Rows for Unregistered Patient IDs)
CREATE OR REPLACE TABLE DIM_PATIENTS AS
WITH all_fact_patients AS (
    SELECT DISTINCT PATIENT_ID FROM SILVER.CLEAN_VISITS WHERE PATIENT_ID IS NOT NULL
    UNION
    SELECT DISTINCT PATIENT_ID FROM SILVER.CLEAN_DEVICE_VITALS WHERE PATIENT_ID IS NOT NULL
    UNION
    SELECT DISTINCT PATIENT_ID FROM SILVER.CLEAN_LAB_RESULTS WHERE PATIENT_ID IS NOT NULL
),
missing_patients AS (
    SELECT
        f.PATIENT_ID,
        'Unknown'                          AS FIRST_NAME,
        'Patient'                          AS LAST_NAME,
        'Unknown (' || f.PATIENT_ID || ')' AS PATIENT_NAME,
        NULL::DATE                         AS DOB,
        NULL::NUMBER                       AS AGE_YEARS,
        'UNKNOWN'                          AS GENDER,
        NULL::VARCHAR                      AS PHONE,
        NULL::VARCHAR                      AS EMAIL,
        NULL::VARCHAR                      AS NATIONAL_ID,
        'Unknown'                          AS CITY,
        'Unknown'                          AS INSURANCE_PLAN
    FROM all_fact_patients f
    WHERE NOT EXISTS (
        SELECT 1
        FROM SILVER.CLEAN_PATIENTS p
        WHERE p.PATIENT_ID = f.PATIENT_ID
    )
)
SELECT
    PATIENT_ID,
    FIRST_NAME,
    LAST_NAME,
    PATIENT_NAME,
    DOB,
    AGE_YEARS,
    GENDER,
    PHONE,
    EMAIL,
    NATIONAL_ID,
    CITY,
    INSURANCE_PLAN
FROM SILVER.CLEAN_PATIENTS
UNION ALL
SELECT * FROM missing_patients;