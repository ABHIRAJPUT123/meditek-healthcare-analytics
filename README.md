# Meditek Healthcare Analytics

### End-to-End Healthcare Data Engineering & Business Intelligence Project

Meditek Healthcare Analytics is an end-to-end healthcare data engineering and business intelligence project built using CSV, JSON, and Parquet datasets.

The project demonstrates how healthcare data can be inspected using Python, uploaded to AWS S3, ingested into Snowflake, transformed through the Medallion Architecture, and organized for analytical reporting using Microsoft Power BI.

**Technologies:** Python, Pandas, PyArrow, Boto3, AWS S3, AWS IAM, Snowflake SQL, and Power BI.

---

## Architecture Overview

```text
                 SOURCE DATA
             CSV | JSON | PARQUET
                      |
                      v
               PYTHON SCRIPTS
          Schema Inspection & S3 Upload
                      |
                      v
                   AWS S3
              Data Landing Zone
                      |
                      v
           SNOWFLAKE EXTERNAL STAGE
                  COPY INTO
                      |
                      v
             +----------------+
             |  BRONZE LAYER  |
             |   Raw Data     |
             +----------------+
                      |
                      v
             +----------------+
             |  SILVER LAYER  |
             | Cleaning and   |
             | Transformation|
             +----------------+
                      |
                      v
             +----------------+
             |   GOLD LAYER   |
             | Fact and       |
             | Dimension      |
             | Tables         |
             +----------------+
                      |
                      v
                  POWER BI
             Analytics Dashboard
```

The project follows the **Medallion Architecture**:

- **Bronze:** Stores raw source data.
- **Silver:** Cleans, standardizes, and transforms data.
- **Gold:** Organizes data into fact and dimension tables for analytics.

---

## Technology Stack

| Category | Technologies |
|---|---|
| Programming Language | Python |
| Data Processing | Pandas, PyArrow |
| Cloud Storage | AWS S3 |
| Cloud Access | AWS IAM |
| Cloud SDK | Boto3 |
| Data Warehouse | Snowflake |
| Query Language | SQL |
| Data Ingestion | External Stage, COPY INTO |
| Data Architecture | Medallion Architecture |
| Data Modeling | Star Schema |
| Business Intelligence | Microsoft Power BI |
| Version Control | Git, GitHub |

---

## Project Dataset

The project uses three types of healthcare datasets.

### 1. CSV — Structured Data

CSV files contain structured hospital information.

| File Name | Description |
|---|---|
| `departments.csv` | Hospital department details |
| `doctors.csv` | Doctor information, department and specialization |
| `patients_2026-11-01.csv` | Patient demographic and insurance information |

Dataset details:

- 5 department records.
- 8 doctor records.
- 10 patient records.

The patient dataset includes patient ID, first name, last name, date of birth, gender, phone, email, national ID, city, insurance plan, and update timestamp.

### 2. JSON — Semi-Structured Data

The project contains five daily patient visit files covering November 1–5, 2026.

| File Name | Description |
|---|---|
| `visits_2026-11-01.json` | Day 1 visit records |
| `visits_2026-11-02.json` | Day 2 visit records and updates |
| `visits_2026-11-03.json` | Day 3 visit records and updates |
| `visits_2026-11-04.json` | Day 4 visit records and updates |
| `visits_2026-11-05.json` | Day 5 visit records and updates |

JSON records contain:

- Visit ID, patient ID, doctor ID, and department ID.
- Visit timestamp and visit type.
- Diagnosis information stored in an array.
- Billing information stored in a nested object.
- Visit status.
- Record update timestamps.

The files use the JSON Lines (NDJSON) format, with one JSON object per line.

The daily files include updates to previously recorded visit IDs, which are used for latest-record selection.

### 3. Parquet — Columnar Data

The project contains two Parquet datasets, with five daily files each.

| Dataset | Number of Files | Description |
|---|---:|---|
| Device Vitals | 5 | Patient device readings |
| Lab Results | 5 | Laboratory test records |

Parquet files are inspected using Python and PyArrow before defining Snowflake transformations.

**Total source data files: 18**

- 3 CSV files
- 5 JSON files
- 10 Parquet files

---

## Data Engineering Workflow

### 1. Source Data Inspection Using Python

File: `scripts/inspect_schemas.py`

Python is used to inspect source datasets before loading them into Snowflake.

Operations performed:

- Reads CSV columns and sample records using Pandas.
- Identifies the structure of JSON data.
- Handles JSON Array and NDJSON formats.
- Reads Parquet schemas using PyArrow.
- Displays sample records from selected datasets.

The script currently inspects the configured CSV files, the November 1 JSON file, and the November 1 Parquet files.

### 2. Uploading Data to AWS S3

File: `scripts/upload_to_s3.py`

Python Boto3 is used to upload the source datasets to AWS S3.

**S3 Configuration**

| Property | Value |
|---|---|
| Bucket | `meditek-snowflake-project-gm2026-final` |
| Region | `ap-southeast-2` |
| Upload Library | Boto3 |

**S3 Folder Structure**

```text
s3://meditek-snowflake-project-gm2026-final/
│
├── csv/
│   ├── departments.csv
│   ├── doctors.csv
│   └── patients_2026-11-01.csv
│
├── json/
│   ├── visits_2026-11-01.json
│   ├── visits_2026-11-02.json
│   ├── visits_2026-11-03.json
│   ├── visits_2026-11-04.json
│   └── visits_2026-11-05.json
│
└── parquet/
    ├── device_vitals_2026-11-01.parquet
    ├── device_vitals_2026-11-02.parquet
    ├── device_vitals_2026-11-03.parquet
    ├── device_vitals_2026-11-04.parquet
    ├── device_vitals_2026-11-05.parquet
    ├── lab_results_2026-11-01.parquet
    ├── lab_results_2026-11-02.parquet
    ├── lab_results_2026-11-03.parquet
    ├── lab_results_2026-11-04.parquet
    └── lab_results_2026-11-05.parquet
```

The upload script is configured to upload:

- 3 selected CSV files.
- 5 JSON files.
- 10 Parquet files.

**Total configured upload: 18 files.**

AWS credentials and appropriate IAM permissions are required to access the S3 bucket.

### 3. Snowflake Environment Setup

SQL directory: `sql/01_setup/`

The repository defines the following Snowflake objects:

| Object | Name |
|---|---|
| Warehouse | `MEDITEK_WH` |
| Database | `MEDITEK_DB` |
| Bronze Schema | `BRONZE` |
| Silver Schema | `SILVER` |
| Gold Schema | `GOLD` |
| CSV File Format | `FF_CSV` |
| JSON File Format | `FF_JSON` |
| Parquet File Format | `FF_PARQUET` |
| External Stage | `MEDITEK_S3_STAGE` |
| Storage Integration | `MEDITEK_S3_INT` |

The external stage connects Snowflake to the AWS S3 bucket through a storage integration.

File formats define how Snowflake reads CSV, JSON, and Parquet files.

### 4. Bronze Layer — Raw Data Ingestion

SQL directory: `sql/02_bronze/`

The Bronze layer stores source data in raw tables before applying cleaning and transformation logic.

| Source Dataset | Bronze Table |
|---|---|
| Departments CSV | `RAW_DEPARTMENTS` |
| Doctors CSV | `RAW_DOCTORS` |
| Patients CSV | `RAW_PATIENTS` |
| Visits JSON | `RAW_VISITS` |
| Device Vitals Parquet | `RAW_DEVICE_VITALS` |
| Lab Results Parquet | `RAW_LAB_RESULTS` |

**Ingestion approach:**

- CSV data is loaded into structured columns.
- JSON data is stored in a `VARIANT` column.
- Parquet data is stored in a `VARIANT` column.
- Snowflake `COPY INTO` statements perform data loading.
- `LOADED_AT` timestamps are maintained for semi-structured Bronze tables.

The patient Bronze table includes all 11 columns from the source CSV.

### 5. Silver Layer — Data Cleaning and Transformation

SQL directory: `sql/03_silver/`

The Silver layer cleans, standardizes, and transforms the raw Bronze data.

| Silver Table | Transformation Logic |
|---|---|
| `CLEAN_DEPARTMENTS` | Trimming and duplicate removal |
| `CLEAN_DOCTORS` | Standardization, numeric conversion, and deduplication |
| `CLEAN_PATIENTS` | Name construction, date conversion, age calculation, standardization, and deduplication |
| `CLEAN_VISITS` | Nested JSON extraction, billing transformation, timestamp conversion, and latest-record selection |
| `CLEAN_VISIT_DIAGNOSES` | Flattening the diagnosis array into individual diagnosis records |
| `CLEAN_DEVICE_VITALS` | Metric extraction and abnormal-vital classification |
| `CLEAN_LAB_RESULTS` | Lab field extraction and abnormal-result classification |

**Important transformations:**

- Patient first and last names are combined into `PATIENT_NAME`.
- Patient email addresses are standardized to lowercase.
- Empty city and insurance values are handled using default values.
- Nested JSON billing fields are extracted from the `billing` object.
- Diagnosis arrays are expanded using `LATERAL FLATTEN`.
- Latest visit records are selected using update timestamps.
- Device vitals and lab results are converted into analytical columns.

**SQL techniques used:**

| SQL Function / Feature | Purpose |
|---|---|
| `TRIM()` | Removes unwanted spaces |
| `UPPER()` | Standardizes text |
| `LOWER()` | Standardizes email addresses |
| `COALESCE()` | Handles NULL values |
| `TRY_TO_NUMBER()` | Converts numeric values safely |
| `TRY_TO_DATE()` | Converts date values |
| `TRY_TO_TIMESTAMP_NTZ()` | Converts timestamp values |
| `ROW_NUMBER()` | Assigns row numbers for deduplication |
| `QUALIFY` | Filters window-function results |
| `VARIANT` | Handles semi-structured data |
| `LATERAL FLATTEN` | Expands JSON arrays into rows |
| `CASE` | Classifies abnormal readings |
| `DATEDIFF()` | Calculates patient age |

### 6. Gold Layer — Dimensional Modeling

SQL directory: `sql/04_gold/`

The Gold layer organizes transformed Silver data into fact and dimension tables for analytical reporting.

#### Dimension Tables

| Table | Purpose |
|---|---|
| `DIM_DATE` | Calendar attributes such as year, month, and day |
| `DIM_DEPARTMENTS` | Hospital department information |
| `DIM_DOCTORS` | Doctor details and specialization |
| `DIM_PATIENTS` | Patient demographic information |

#### Fact Tables

| Table | Purpose |
|---|---|
| `FACT_VISITS` | Patient visits and billing information |
| `FACT_VISIT_DIAGNOSES` | Individual patient visit diagnosis records |
| `FACT_DEVICE_VITALS` | Patient device readings |
| `FACT_LAB_RESULTS` | Laboratory test results |

The Gold layer follows a Star Schema-style dimensional modeling approach.

Dimension tables provide descriptive information, while fact tables contain measurable healthcare events and readings.

The Gold layer is designed to support business intelligence and analytical reporting.

---

## Power BI Dashboard

The repository includes a Power BI report:

`PowerBi/Meditek_Analytics_Dashboard.pbix`

The dashboard screenshots are available in the `Screenshots/` folder.

### Executive Overview

![Executive Overview](Screenshots/executive_overview.png)

### Clinical Vitals

![Clinical Vitals](Screenshots/clinical_vitals.png)

The dashboard presents healthcare analytics through an executive overview and clinical vitals reporting.

The actual Snowflake connection and report refresh should be verified in Power BI Desktop.

---

## Repository Structure

```text
meditek-healthcare-analytics/
│
├── data/
│   ├── csv/
│   │   ├── departments.csv
│   │   ├── doctors.csv
│   │   └── patients_2026-11-01.csv
│   │
│   ├── json/
│   │   ├── visits_2026-11-01.json
│   │   ├── visits_2026-11-02.json
│   │   ├── visits_2026-11-03.json
│   │   ├── visits_2026-11-04.json
│   │   └── visits_2026-11-05.json
│   │
│   └── parquet/
│       ├── device_vitals_2026-11-01.parquet
│       ├── device_vitals_2026-11-02.parquet
│       ├── device_vitals_2026-11-03.parquet
│       ├── device_vitals_2026-11-04.parquet
│       ├── device_vitals_2026-11-05.parquet
│       ├── lab_results_2026-11-01.parquet
│       ├── lab_results_2026-11-02.parquet
│       ├── lab_results_2026-11-03.parquet
│       ├── lab_results_2026-11-04.parquet
│       └── lab_results_2026-11-05.parquet
│
├── scripts/
│   ├── inspect_schemas.py
│   └── upload_to_s3.py
│
├── sql/
│   ├── 01_setup/
│   │   ├── 01_database_and_schemas.sql
│   │   └── 02_file_formats_and_stage.sql
│   │
│   ├── 02_bronze/
│   │   ├── 01_bronze_csv.sql
│   │   ├── 02_bronze_json.sql
│   │   └── 03_bronze_parquet.sql
│   │
│   ├── 03_silver/
│   │   ├── 01_silver_csv.sql
│   │   ├── 02_silver_json.sql
│   │   └── 03_silver_parquet.sql
│   │
│   └── 04_gold/
│       ├── 01_gold_dimensions.sql
│       └── 02_gold_facts.sql
│
├── PowerBi/
│   └── Meditek_Analytics_Dashboard.pbix
│
├── Screenshots/
│   ├── executive_overview.png
│   └── clinical_vitals.png
│
├── .gitignore
└── README.md
```

---

## How to Run the Project

### 1. Clone the Repository

```bash
git clone https://github.com/ABHIRAJPUT123/meditek-healthcare-analytics.git

cd meditek-healthcare-analytics
```

### 2. Install Python Dependencies

```bash
pip install boto3 pandas pyarrow
```

### 3. Inspect Source Data

```bash
python scripts/inspect_schemas.py
```

### 4. Configure AWS Credentials

Configure valid AWS credentials or an authorized AWS SSO session with the required S3 permissions.

### 5. Upload Data to AWS S3

```bash
python scripts/upload_to_s3.py
```

### 6. Configure Snowflake

Execute the setup SQL scripts after configuring the required warehouse, database, schemas, storage integration, file formats, and external stage.

### 7. Execute Bronze, Silver, and Gold SQL

Run the SQL scripts in the appropriate order:

1. Database, schemas, file formats, and external stage setup.
2. Bronze layer ingestion.
3. Silver layer cleaning and transformation.
4. Gold layer dimensional modeling.

### 8. Open the Power BI Report

Open `PowerBi/Meditek_Analytics_Dashboard.pbix` in Power BI Desktop, configure the required Snowflake connection, and refresh the report.

---

## Key Learning Outcomes

Through this project, the following data engineering and analytics concepts are explored:

- Working with structured and semi-structured healthcare datasets.
- Understanding CSV, JSON, and Parquet file formats.
- Inspecting data schemas using Python, Pandas, and PyArrow.
- Uploading datasets to AWS S3 using Boto3.
- Understanding AWS IAM permissions.
- Configuring Snowflake storage integrations and external stages.
- Defining Snowflake file formats.
- Loading data using `COPY INTO`.
- Applying the Medallion Architecture.
- Cleaning and transforming data using Snowflake SQL.
- Working with Snowflake `VARIANT` data.
- Extracting nested JSON objects.
- Flattening JSON arrays using `LATERAL FLATTEN`.
- Handling duplicate and updated records using window functions.
- Creating fact and dimension tables.
- Understanding Star Schema dimensional modeling.
- Preparing healthcare datasets for business intelligence reporting.

---

## Repository

**GitHub:** [Meditek Healthcare Analytics](https://github.com/ABHIRAJPUT123/meditek-healthcare-analytics)

**Author:** Abhishek Singh Shekhawat
