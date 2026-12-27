"""Upload generated synthetic Parquet to local MinIO (or a compatible S3 endpoint)."""
import os
from pathlib import Path
import boto3

endpoint = os.getenv("S3_ENDPOINT", "http://localhost:9000")
bucket = os.getenv("S3_BUCKET", "era5-analytics")
access = os.getenv("AWS_ACCESS_KEY_ID", "demoaccess")
secret = os.getenv("AWS_SECRET_ACCESS_KEY")
if not secret:
    raise SystemExit("Set AWS_SECRET_ACCESS_KEY to the MinIO/Ceph secret key")

client = boto3.client("s3", endpoint_url=endpoint, region_name=os.getenv("AWS_DEFAULT_REGION", "us-east-1"), aws_access_key_id=access, aws_secret_access_key=secret)
try:
    client.head_bucket(Bucket=bucket)
except Exception:
    client.create_bucket(Bucket=bucket)

files = list(Path("data/generated/storm_observations").glob("*.parquet"))
if not files:
    raise SystemExit("No Parquet found. Run scripts/generate_sample_data.py first.")
for path in files:
    key = f"curated/storm_observations/{path.name}"
    client.upload_file(str(path), bucket, key)
    print(f"Uploaded s3://{bucket}/{key}")
