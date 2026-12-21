from pathlib import Path
import json
import pandas as pd
import pyarrow.parquet as pq

base = Path(__file__).resolve().parent.parent / "data"

print("=== CSV FILES ===")
for name in ["departments.csv", "doctors.csv", "patients_2026-11-01.csv"]:
    df = pd.read_csv(base / "csv" / name)
    print(f"\n-- {name} (rows={len(df)}) --")
    print("Columns:", list(df.columns))
    print(df.head(3).to_string(index=False))

print("\n=== JSON FILE ===")
json_path = base / "json" / "visits_2026-11-01.json"
raw = json_path.read_text(encoding="utf-8").strip()
print("Starts with:", repr(raw[:20]))
if raw.startswith("["):
    data = json.loads(raw)
    print(f"Format: JSON Array (records={len(data)})")
    print("Sample:", json.dumps(data[0], indent=2))
else:
    lines = [json.loads(line) for line in raw.splitlines() if line.strip()]
    print(f"Format: NDJSON / JSON Lines (records={len(lines)})")
    print("Sample:", json.dumps(lines[0], indent=2))

print("\n=== PARQUET FILES ===")
for name in ["device_vitals_2026-11-01.parquet", "lab_results_2026-11-01.parquet"]:
    p = base / "parquet" / name
    schema = pq.read_schema(p)
    df = pd.read_parquet(p)
    print(f"\n-- {name} (rows={len(df)}) --")
    print(schema)
    print(df.head(2).to_string(index=False))