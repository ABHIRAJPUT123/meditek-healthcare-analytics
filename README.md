# Meditek Healthcare Analytics

### End-to-End Healthcare Data Engineering & Business Intelligence Project

Meditek is a healthcare data engineering and analytics project designed to process hospital data in multiple file formats — CSV, JSON, and Parquet — using Python, AWS S3, Snowflake, and Power BI.

The project follows the **Medallion Architecture**, organizing data into Bronze, Silver, and Gold layers to demonstrate data ingestion, transformation, dimensional modeling, and business intelligence reporting.

---

## Architecture Overview

```mermaid
<img width="3466" height="196" alt="image" src="https://github.com/user-attachments/assets/b5b81597-c083-46de-b6d9-2be40e22663a" />

```

## Technology Stack

| Category | Technologies |
|---|---|
| Programming | Python |
| Data Processing | Pandas, PyArrow |
| Cloud Storage | AWS S3 |
| Cloud Access | AWS IAM |
| Data Warehouse | Snowflake |
| Data Transformation | SQL |
| Architecture | Medallion Architecture |
| Data Modeling | Star Schema |
| Visualization | Microsoft Power BI |
| Version Control | Git & GitHub |

## Dataset Overview

The project works with three different data formats.

### 1. CSV Files — Structured Data

| File | Description |
|---|---|
| `departments.csv` | Hospital department information |
| `doctors.csv` | Doctor details, department and specialization |
| `patients_2026-11-01.csv` | Patient demographic and insurance information |

### 2. JSON Files — Semi-Structured Data

Five daily visit files covering November 1–5, 2026.

The JSON datasets contain:

- Visit identification and patient details.
- Doctor and department references.
- Visit date, time and type.
- Diagnosis information stored as an array.
- Billing information stored as a nested object.
- Visit status and update timestamps.

The dataset also contains updates to previously recorded visit IDs.

### 3. Parquet Files — Columnar Data

| Dataset | Files | Description |
|---|---:|---|
| Device Vitals | 5 | Patient device readings |
| Lab Results | 5 | Laboratory test results |

Parquet schemas are inspected using Python and PyArrow before defining transformations.

## Data Engineering Workflow

### 1. Source Data Inspection

The `scripts/inspect_schemas.py` script inspects the supplied datasets.

- Reads CSV columns and sample records using Pandas.
- Identifies JSON structure and sample records.
- Reads Parquet schemas using PyArrow.
- Helps understand source fields before defining Snowflake transformations.

### 2. Data Upload to AWS S3

The `scripts/upload_to_s3.py` script uploads source files to an AWS S3 bucket.

The script organizes uploaded data into separate folders:

```text
s3://<bucket-name>/
├── csv/
├── json/
└── parquet/
```

The CSV upload is restricted to the configured departments, doctors, and November 1 patient file. JSON and Parquet files are uploaded from their respective folders.

AWS IAM permissions and Snowflake storage integration are used to provide controlled access to S3 data.

### 3. Snowflake Setup

The SQL scripts define the Snowflake database, warehouse, schemas, file formats, and external stage.

The repository's SQL scripts use:

- Database: `MEDITEK_DB`
- Schemas: `BRONZE`, `SILVER`, `GOLD`
- File formats: CSV, JSON, Parquet
- External stage: `MEDITEK_S3_STAGE`

The external stage is configured to connect Snowflake to the S3 bucket through a storage integration.

### 4. Bronze Layer — Raw Data Ingestion

The Bronze layer defines raw tables for source data.

| Source | Bronze Table |
|---|---|
| Departments CSV | `RAW_DEPARTMENTS` |
| Doctors CSV | `RAW_DOCTORS` |
| Patients CSV | `RAW_PATIENTS` |
| Visits JSON | `RAW_VISITS` |
| Device Vitals Parquet | `RAW_DEVICE_VITALS` |
| Lab Results Parquet | `RAW_LAB_RESULTS` |

Data loading is defined through Snowflake `COPY INTO` commands using the external stage.

JSON and Parquet records are stored in `VARIANT` columns for semi-structured data processing.

### 5. Silver Layer — Data Cleaning and Transformation

The Silver SQL scripts define cleaning and standardization transformations.

| Silver Table | Transformation Logic |
|---|---|
| `CLEAN_DEPARTMENTS` | Trimming and duplicate removal |
| `CLEAN_DOCTORS` | Standardization and numeric conversion |
| `CLEAN_PATIENTS` | Date conversion, age calculation and deduplication |
| `CLEAN_VISITS` | JSON field extraction, timestamp conversion and latest-record selection |
| `CLEAN_DEVICE_VITALS` | Metric extraction and abnormal-vital flagging |
| `CLEAN_LAB_RESULTS` | Lab field extraction and abnormal-result flagging |

Key SQL techniques used in the scripts include:

- `TRIM()` and `UPPER()` for standardization.
- `TRY_TO_NUMBER()` and `TRY_TO_DATE()` for safe type conversion.
- `ROW_NUMBER()` for duplicate handling.
- `QUALIFY` for selecting records.
- `VARIANT` field extraction for JSON and Parquet data.
- `CASE` expressions for abnormal-result classification.

**Implementation note:** The current Silver SQL scripts require source-column and JSON-path alignment before execution. In particular, the patient CSV column structure and nested visit JSON fields must be matched with their corresponding Bronze and Silver definitions. Parquet field mappings should also be verified against the actual source schemas.

### 6. Gold Layer — Analytics-Ready Data Modeling

The Gold SQL scripts define dimensions and fact tables for analytical reporting.

**Dimension Tables**

| Table | Purpose |
|---|---|
| `DIM_DATE` | Calendar attributes |
| `DIM_DEPARTMENTS` | Department details |
| `DIM_DOCTORS` | Doctor details |
| `DIM_PATIENTS` | Patient details |

**Fact Tables**

| Table | Purpose |
|---|---|
| `FACT_VISITS` | Visit and billing information |
| `FACT_DEVICE_VITALS` | Patient device readings |
| `FACT_LAB_RESULTS` | Laboratory results |

The Gold layer follows a Star Schema-style dimensional modeling approach and provides a foundation for Power BI analytics.

## Power BI Dashboard

The project repository includes a Power BI report file and dashboard screenshots.

**Dashboard File:** `PowerBi/Meditek_Analytics_Dashboard.pbix`

### Executive Overview

![Executive Overview](Screenshots/executive_overview.png)

### Clinical Vitals

![Clinical Vitals](Screenshots/clinical_vitals.png)

The dashboard is intended to present healthcare analytics using the Gold-layer data model. Actual Snowflake connection, data loading, and refresh status should be verified in Power BI Desktop.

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

## How to Run

### 1. Clone the Repository

```bash
git clone https://github.com/ABHIRAJPUT123/meditek-healthcare-analytics.git
cd meditek-healthcare-analytics
```

### 2. Install Python Dependencies

```bash
pip install boto3 pandas pyarrow
```

### 3. Inspect the Source Data

```bash
python scripts/inspect_schemas.py
```

### 4. Configure AWS Credentials

Configure valid AWS credentials or an authorized AWS SSO session. Update the bucket configuration in the upload script if required.

### 5. Upload Source Files to S3

```bash
python scripts/upload_to_s3.py
```

### 6. Configure Snowflake

Configure the warehouse, database, schemas, storage integration, file formats, and external stage according to the SQL scripts and your Snowflake account.

### 7. Execute SQL Scripts

Execute the setup, Bronze, Silver, and Gold SQL scripts in the appropriate order after aligning source-column definitions, JSON paths, and integration settings with your environment.

### 8. Open the Power BI Report

Open the `.pbix` file in Power BI Desktop and configure a valid Snowflake connection before refreshing the report.

**Note:** These steps describe the intended workflow. Successful execution and live connectivity should be verified in the respective AWS, Snowflake, and Power BI environments.

## Key Learning Outcomes

- Working with structured and semi-structured datasets.
- Inspecting CSV, JSON, and Parquet schemas using Python.
- Uploading data to AWS S3 using Boto3.
- Understanding AWS IAM and Snowflake storage integrations.
- Loading raw data into Snowflake using external stages and `COPY INTO`.
- Understanding and applying the Medallion Architecture.
- Transforming data using Snowflake SQL.
- Creating dimension and fact tables using Star Schema modeling.
- Preparing analytics-ready data for Power BI.

## Repository

[Meditek Healthcare Analytics — GitHub](https://github.com/ABHIRAJPUT123/meditek-healthcare-analytics)

---

**Author:** Abhishek Singh Shekhawat
