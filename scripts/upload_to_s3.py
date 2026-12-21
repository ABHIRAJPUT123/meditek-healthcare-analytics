from pathlib import Path
import boto3

BUCKET_NAME = "meditek-snowflake-project-gm2026-final"
REGION = "ap-southeast-2"
BASE_DIR = Path(__file__).resolve().parent.parent / "data"

ALLOWED_CSVS = {
    "departments.csv",
    "doctors.csv",
    "patients_2026-11-01.csv",
}

s3 = boto3.client("s3", region_name=REGION)

files_to_upload = []

for csv_file in sorted((BASE_DIR / "csv").glob("*.csv")):
    if csv_file.name in ALLOWED_CSVS:
        files_to_upload.append((csv_file, f"csv/{csv_file.name}"))
    else:
        print(f"Skipped: {csv_file.name}")

for json_file in sorted((BASE_DIR / "json").glob("*.json")):
    files_to_upload.append((json_file, f"json/{json_file.name}"))

for parquet_file in sorted((BASE_DIR / "parquet").glob("*.parquet")):
    files_to_upload.append((parquet_file, f"parquet/{parquet_file.name}"))

for local_path, s3_key in files_to_upload:
    s3.upload_file(str(local_path), BUCKET_NAME, s3_key)
    print(f"Uploaded: {s3_key}")

print(f"\nTotal files uploaded: {len(files_to_upload)}")