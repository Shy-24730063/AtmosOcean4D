# 9. Synthetic end-to-end smoke test

This optional workflow verifies that a small Parquet object can be uploaded to the local S3-compatible service and queried through Trino/HMS. It does not use ERA5 data and is not a scientific experiment.

## 1. Install Python dependencies
From the repository root, use a virtual environment if desired:

```bash
python -m pip install -r scripts/requirements.txt
```

## 2. Generate synthetic Parquet

```bash
python scripts/generate_sample_data.py
```

This creates `data/generated/storm_observations/part-00000.parquet`.

## 3. Upload to local MinIO
Set the same secret value used in `.env`:

```bash
# PowerShell
$env:AWS_ACCESS_KEY_ID="demoaccess"
$env:AWS_SECRET_ACCESS_KEY="YOUR_MINIO_ROOT_PASSWORD"
$env:S3_ENDPOINT="http://localhost:9000"
$env:S3_BUCKET="era5-analytics"
python scripts/upload_sample_to_s3.py
```

The MinIO initialization service creates the bucket. If it has not finished, wait until MinIO is ready and retry.

## 4. Register and query the table
Open Trino at http://localhost:8080 or connect with a Trino SQL client. Run `sql/06_register_synthetic_demo.sql`. Then run:

```sql
SELECT * FROM hive.climate_analytics.storm_observations;
```

## 5. Connect Superset
Use the connection URI in [dashboard/README.md](../dashboard/README.md), create a dataset from the table, and build the charts described there.

## Important
All sample rows use `source_dataset = 'SYNTHETIC_DEMO'`. Do not merge these rows into the real ERA5 dataset or present the sample charts as findings.
