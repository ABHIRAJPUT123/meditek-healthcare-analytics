# Meditek Healthcare Analytics — End-to-End Data Engineering & BI Project

An end-to-end Healthcare Data Engineering and Business Intelligence pipeline built using **Python, AWS S3, Snowflake (Medallion Architecture), SQL, and Power BI**.

---

## Architecture Overview

```text
Raw Data (CSV / JSON / Parquet)
        │
        ▼  (Python - upload_to_s3.py)
     AWS S3
        │
        ▼  (Snowflake External Stage + COPY INTO)
  Snowflake BRONZE Layer (Raw Ingestion)
        │
        ▼  (Data Cleaning, Type Casting, Deduplication)
  Snowflake SILVER Layer (Cleaned & Standardized)
        │
        ▼  (Star Schema Modeling)
  Snowflake GOLD Layer (Dimensions & Facts)
        │
        ▼  (Direct / Import Connection + DAX)
  Power BI Interactive Dashboard