# 5. Local deployment

## Prerequisites
- Docker Desktop/Engine with Docker Compose v2.
- At least 8 GB RAM available to Docker; 12–16 GB is preferable for all services.
- Ports 8080, 8088, 9000, 9001, 5432, and 9083 available.
- Internet access to pull images and download the PostgreSQL JDBC driver during the Hive image build.

## Configure
From repository root:

```bash
cp .env.example .env
```
Edit `.env` and replace all `CHANGE_ME` values. Never commit `.env`.

## Build and start
```bash
docker compose --env-file .env -f docker/docker-compose.yml build
docker compose --env-file .env -f docker/docker-compose.yml up -d
docker compose --env-file .env -f docker/docker-compose.yml ps
```
Inspect logs with `docker compose --env-file .env -f docker/docker-compose.yml logs -f hive-metastore`, and likewise for `trino` and `superset`.

## Interfaces
- Trino: http://localhost:8080
- Superset: http://localhost:8088
- MinIO Console (local S3-compatible test service): http://localhost:9001

Login credentials come from `.env`. Change demo passwords before exposing services beyond localhost.

## Stop
`docker compose --env-file .env -f docker/docker-compose.yml down` stops services and keeps named volumes. `docker compose --env-file .env -f docker/docker-compose.yml down -v` also deletes local metadata and object-storage volumes; this is destructive.

## Replace local MinIO with group Ceph
The Compose file includes MinIO only for local S3 API testing. For Ceph RGW, obtain the endpoint, bucket, region (if required), access key, and secret key from the team; configure Trino's catalog with that endpoint and credentials; ensure Trino can reach the RGW endpoint; and register the real Parquet location in HMS. Do not commit real credentials or ERA5 data. Trino documentation advises testing compatibility with S3-compatible systems other than AWS S3 and MinIO against the actual vendor deployment.
