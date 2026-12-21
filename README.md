# Meditek Healthcare Analytics

### End-to-End Healthcare Data Engineering & Business Intelligence Project

Meditek Healthcare Analytics is a healthcare data engineering and business intelligence project built to work with hospital datasets in multiple formats — CSV, JSON, and Parquet.

The project uses Python, AWS S3, Snowflake, SQL, and Microsoft Power BI to demonstrate how healthcare data can be inspected, stored, ingested, transformed, organized, and prepared for analytical reporting.

It follows the **Medallion Architecture**, dividing the Snowflake data warehouse into three layers:

- **Bronze:** Raw data ingestion.
- **Silver:** Data cleaning and transformation.
- **Gold:** Dimensional modeling using fact and dimension tables.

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
          +------------------+
          |   BRONZE LAYER   |
          |    Raw Data      |
          +------------------+
                   |
                   v
          +------------------+
          |   SILVER LAYER   |
          | Cleaning and     |
          | Transformation  |
          +------------------+
                   |
                   v
          +------------------+
          |    GOLD LAYER    |
          | Dimensions and   |
          | Fact Tables      |
          +------------------+
                   |
                   v
              POWER BI
         Analytics Dashboard
```

---

## Technology Stack

| Category | Technologies |
|---|---|
| Programming Language | Python |
| Data Processing | Pandas, PyArrow |
| Cloud Storage | AWS S3 |
| Cloud Access | AWS IAM |
| Data Warehouse | Snowflake |
| Query Language | SQL |
| Data Ingestion | Snowflake External Stage, COPY INTO |
| Data Architecture | Medallion Architecture |
| Data Modeling | Star Schema |
| Business Intelligence | Microsoft Power BI |
| Version Control | Git, GitHub |

---

## Project Dataset

The project contains three types of healthcare datasets.

### 1. CSV — Structured Data

CSV files contain structured hospital information.

| File Name | Description |
|---|---|
| `departments.csv` | Hospital department details |
| `doctors.csv` | Doctor information, department and specialization |
| `patients_2026-11-01.csv` | Patient demographic and insurance information |

**Dataset details:**
- 5 hospital departments.
- 8 doctor records.
- 10 patient records.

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

- Visit ID and patient ID.
- Doctor and department references.
- Visit timestamp and visit type.
- Diagnosis information stored as an array.
- Billing information stored as a nested object.
- Visit status.
- Record update timestamps.

The daily files also contain updates to previously recorded visit IDs, making the dataset useful for understanding changing records and latest-record selection.

The files use the JSON Lines (NDJSON) format, with one JSON object per line.

### 3. Parquet — Columnar Data

The project contains two Parquet datasets, with five daily files each.

| Dataset | Number of Files | Description |
|---|---:|---|
| Device Vitals | 5 | Patient device readings |
| Lab Results | 5 | Laboratory test records |

Parquet files are inspected using Python and PyArrow to understand their schemas and sample records before defining transformations.

---

## Data Engineering Workflow

### 1. Source Data Inspection Using Python

The project includes:

`scripts/inspect_schemas.py`

This script is used to inspect selected source files before loading them into Snowflake.

**Operations performed:**

- Reads CSV columns and sample records using Pandas.
- Identifies the structure of a JSON file.
- Handles JSON Array and NDJSON formats.
- Reads Parquet schemas using PyArrow.
- Displays sample records from selected datasets.

This inspection helps understand source data structures before defining Snowflake tables and transformations.

**Note:** The current inspection script checks the configured CSV files, the November 1 JSON file, and the November 1 Parquet files. It does not scan every daily file.

### 2. Uploading Data to AWS S3

The project includes:

`scripts/upload_to_s3.py`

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

AWS credentials and IAM permissions are required to access the S3 bucket.

### 3. Snowflake Environment Setup

The Snowflake setup scripts are stored in:

`sql/01_setup/`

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
| Storage Integration Reference | `MEDITEK_S3_INT` |

The external stage is configured to access the AWS S3 bucket through a Snowflake storage integration.

The file formats define how Snowflake reads CSV, JSON, and Parquet files.

### 4. Bronze Layer — Raw Data Ingestion

The Bronze layer is designed to store source data in raw tables before applying cleaning and transformation logic.

SQL directory:

`sql/02_bronze/`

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
- Snowflake `COPY INTO` statements define the loading operations.
- A `LOADED_AT` timestamp is maintained for the semi-structured Bronze tables.

This layer provides the raw-data foundation for downstream transformations.

### 5. Silver Layer — Data Cleaning and Transformation

The Silver layer contains SQL transformations designed to clean, standardize, and prepare the Bronze data.

SQL directory:

`sql/03_silver/`

| Silver Table | Transformation Logic |
|---|---|
| `CLEAN_DEPARTMENTS` | Trimming and duplicate removal |
| `CLEAN_DOCTORS` | Standardization and numeric conversion |
| `CLEAN_PATIENTS` | Date conversion, age calculation and deduplication |
| `CLEAN_VISITS` | JSON field extraction, timestamp conversion and latest-record selection |
| `CLEAN_DEVICE_VITALS` | Metric extraction and abnormal-vital classification |
| `CLEAN_LAB_RESULTS` | Lab field extraction and abnormal-result classification |

**SQL techniques used:**

- `TRIM()` — removes unwanted spaces.
- `UPPER()` — standardizes text values.
- `TRY_TO_NUMBER()` — safely converts numeric values.
- `TRY_TO_DATE()` — converts date values.
- `TRY_TO_TIMESTAMP_NTZ()` — converts timestamp values.
- `ROW_NUMBER()` — assigns row numbers for duplicate handling.
- `QUALIFY` — filters records using window-function results.
- `VARIANT` — processes semi-structured JSON and Parquet data.
- `CASE` — classifies abnormal readings and results.
- `DATEDIFF()` — calculates patient age in years.

**Source alignment note:** The current SQL scripts contain source-column and JSON-path differences that need correction before successful execution. The patient CSV has separate `FIRST_NAME` and `LAST_NAME` fields, while the current patient SQL expects `PATIENT_NAME`. The visit JSON contains nested `billing` fields and a singular `diagnosis` array, while the current Silver SQL uses top-level billing fields and `diagnoses`. Parquet field mappings also need validation against the actual source schemas.

### 6. Gold Layer — Dimensional Modeling

The Gold layer is designed to organize the transformed Silver data into dimension and fact tables for analytical reporting.

SQL directory:

`sql/04_gold/`

#### Dimension Tables

| Table | Purpose |
|---|---|
| `DIM_DATE` | Calendar attributes such as year, month and day |
| `DIM_DEPARTMENTS` | Hospital department information |
| `DIM_DOCTORS` | Doctor details and specialization |
| `DIM_PATIENTS` | Patient demographic information |

#### Fact Tables

| Table | Purpose |
|---|---|
| `FACT_VISITS` | Patient visits and billing information |
| `FACT_DEVICE_VITALS` | Patient device readings |
| `FACT_LAB_RESULTS` | Laboratory test results |

The Gold SQL scripts follow a Star Schema-style dimensional modeling approach.

Dimension tables provide descriptive information, while fact tables contain measurable healthcare events and readings.

This layer is intended to provide a foundation for business intelligence and analytical reporting.

---

## Power BI Dashboard

The repository includes a Power BI report file:

`PowerBi/Meditek_Analytics_Dashboard.pbix`

The repository also contains dashboard screenshots.

### Executive Overview

![Executive Overview](Screenshots/executive_overview.png)

### Clinical Vitals

![Clinical Vitals](Screenshots/clinical_vitals.png)

The report is intended to present healthcare analytics using the project's analytical data model.

The actual Snowflake connection, data loading, and report refresh status must be verified in Power BI Desktop.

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

Configure valid AWS credentials or an authorized AWS SSO session with the necessary S3 permissions.

### 5. Upload Data to AWS S3

```bash
python scripts/upload_to_s3.py
```

### 6. Configure Snowflake

Execute the setup SQL scripts after configuring the required Snowflake warehouse, database, schemas, storage integration, file formats, and external stage.

### 7. Execute Bronze, Silver and Gold SQL

Run the SQL scripts in the appropriate order.

Before execution, align the source-column definitions, JSON paths, Parquet field mappings, and storage integration settings with the actual datasets and Snowflake environment.

### 8. Open the Power BI Report

Open `PowerBi/Meditek_Analytics_Dashboard.pbix` in Power BI Desktop, configure a valid Snowflake connection, and verify the report refresh.

**Important:** These instructions describe the intended project workflow. Successful execution and live connectivity must be verified in AWS, Snowflake, and Power BI separately.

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
- Understanding raw data ingestion using `COPY INTO`.
- Applying the Medallion Architecture.
- Cleaning and transforming data using Snowflake SQL.
- Working with `VARIANT` data.
- Handling duplicate and updated records using window functions.
- Creating dimension and fact tables.
- Understanding Star Schema dimensional modeling.
- Preparing healthcare datasets for business intelligence reporting.

---

## Repository

**GitHub:** [Meditek Healthcare Analytics](https://github.com/ABHIRAJPUT123/meditek-healthcare-analytics)

---

**Author:** Abhishek Singh Shekhawat
