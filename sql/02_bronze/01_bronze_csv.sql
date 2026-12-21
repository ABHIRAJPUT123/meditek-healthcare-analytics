-- ============================================================
-- Bronze Layer: Raw CSV Ingestion (Departments, Doctors, Patients)
-- ============================================================

USE WAREHOUSE MEDITEK_WH;
USE DATABASE MEDITEK_DB;
USE SCHEMA BRONZE;

-- 1. Raw Departments Table
CREATE OR REPLACE TABLE RAW_DEPARTMENTS (
    DEPT_ID     VARCHAR,
    DEPT_NAME   VARCHAR,
    LOCATION    VARCHAR
);

COPY INTO RAW_DEPARTMENTS
FROM @MEDITEK_S3_STAGE/csv/
PATTERN = '.*departments.*\.csv'
FILE_FORMAT = (FORMAT_NAME = FF_CSV)
ON_ERROR = 'CONTINUE';

-- 2. Raw Doctors Table
CREATE OR REPLACE TABLE RAW_DOCTORS (
    DOCTOR_ID        VARCHAR,
    DOCTOR_NAME      VARCHAR,
    DEPT_ID          VARCHAR,
    SPECIALITY       VARCHAR,
    EXPERIENCE_YEARS VARCHAR
);

COPY INTO RAW_DOCTORS
FROM @MEDITEK_S3_STAGE/csv/
PATTERN = '.*doctors.*\.csv'
FILE_FORMAT = (FORMAT_NAME = FF_CSV)
ON_ERROR = 'CONTINUE';

-- 3. Raw Patients Table (All 11 CSV Columns)
CREATE OR REPLACE TABLE RAW_PATIENTS (
    PATIENT_ID     VARCHAR,
    FIRST_NAME     VARCHAR,
    LAST_NAME      VARCHAR,
    DOB            VARCHAR,
    GENDER         VARCHAR,
    PHONE          VARCHAR,
    EMAIL          VARCHAR,
    NATIONAL_ID    VARCHAR,
    CITY           VARCHAR,
    INSURANCE_PLAN VARCHAR,
    UPDATED_AT     VARCHAR
);

COPY INTO RAW_PATIENTS
FROM @MEDITEK_S3_STAGE/csv/
PATTERN = '.*patients.*\.csv'
FILE_FORMAT = (FORMAT_NAME = FF_CSV)
ON_ERROR = 'CONTINUE';