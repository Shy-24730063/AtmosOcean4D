# AtmosOcean4D — Task 3: System Architecture & Visualization

**Course:** Big Data Analytics  
**Project:** Mining Cyclone Vortex Structure and Ocean Currents from 4D Atmosphere–Ocean Data (Copernicus ERA5)  
**Scope of this repository:** system architecture, metadata/query layer, and interactive visualization.

## 1. Objective

This work package documents and provides a reproducible reference implementation for the serving and visualization layer:

- **Ceph Object Storage (S3-compatible):** stores curated analytical files produced by the data-processing work package.
- **Apache Hive Metastore (HMS):** stores table metadata and locations.
- **Trino:** provides distributed SQL access to the Parquet datasets through the Hive connector.
- **Apache Superset:** connects to Trino and presents analytical charts and dashboards.

The implementation is designed to integrate with the group's ERA5 processing output. It does not download or process the full ERA5 archive; those responsibilities belong to the data collection and processing work packages.

## 2. Architecture

```mermaid
flowchart LR
  A[ERA5 NetCDF / GRIB] --> B[Processing with Spark]
  B --> C[Parquet datasets]
  C --> D[Ceph RGW / S3 bucket]
  D --> E[Trino Hive connector]
  F[PostgreSQL metadata DB] --> G[Hive Metastore]
  G --> E
  E --> H[Apache Superset]
  H --> I[Maps, time series, KPI dashboards]
```

## 3. Repository map

| Path | Purpose |
|---|---|
| `docs/` | Concepts, architecture, setup, operations, test plan, report |
| `docker/` | Local reference deployment configuration |
| `trino/` | Trino catalog and server configuration |
| `sql/` | Reusable SQL for cyclone, wind, and ocean analysis |
| `dashboard/` | Superset connection and dashboard build guide |
| `architecture/` | Mermaid architecture and data-flow diagrams |
| `scripts/` | Synthetic Parquet generation and S3 upload utilities |
| `data/sample/` | Location for sample data documentation |
| `reports/` | Submission report and demo checklist |
| `screenshots/` | Placeholders for screenshots captured from a real run |

## 4. Important data contract

The SQL examples use a normalized table named `climate_analytics.storm_observations`. Its expected columns are:

| Column | Type | Meaning |
|---|---|---|
| `observation_time` | timestamp | UTC observation time |
| `storm_id` | varchar | Stable storm identifier |
| `storm_name` | varchar | Name, if available |
| `latitude`, `longitude` | double | Geographic position |
| `u10`, `v10` | double | 10 m wind components (m/s) |
| `wind_speed` | double | Wind speed (m/s), normally derived as sqrt(u10² + v10²) |
| `msl` | double | Mean sea-level pressure (Pa), if included |
| `sst` | double | Sea-surface temperature (K), if included |
| `source_dataset` | varchar | Dataset/version provenance |

The actual schema must be reconciled with the output produced by Task 2 before running the analytical SQL. Missing variables must not be fabricated. See [the data contract](docs/06_data_contract.md).

## 5. Quick start

1. Install Docker Desktop with Docker Compose v2.
2. Copy `.env.example` to `.env` and change all sample passwords.
3. Follow [the deployment guide](docs/05_deployment.md).
4. Build the custom images with `docker compose --env-file .env -f docker/docker-compose.yml build`.
5. Start the services with `docker compose --env-file .env -f docker/docker-compose.yml up -d`.
6. Open Trino at `http://localhost:8080` and Superset at `http://localhost:8088`.
7. Follow [the validation guide](docs/07_validation.md) and [the Superset dashboard guide](dashboard/README.md).
8. For a full synthetic Parquet-to-SQL smoke test, follow [the sample demo guide](docs/09_sample_demo.md).

> **Important:** The local stack uses MinIO as its S3-compatible demo service. To use the group's Ceph RGW, replace the endpoint and credentials as described in the deployment guide. The optional sample-data generator creates synthetic observations for smoke testing; these are not Copernicus ERA5 measurements.

## 6. Current verification status

This repository contains configuration and test instructions. A successful GitHub upload does **not** prove that containers start or that the group's Ceph/ERA5 data is queryable. Record actual Docker startup, Trino query, and Superset connection results in `reports/validation-results.md` after running the stack in the target environment.

## 7. References

- [Trino Hive connector](https://trino.io/docs/current/connector/hive.html)
- [Trino S3 filesystem support](https://trino.io/docs/current/object-storage/file-system-s3.html)
- [Apache Hive Metastore administration](https://hive.apache.org/docs/latest/admin/adminmanual-metastore-administration/)
- [Apache Hive Docker setup](https://hive.apache.org/docs/latest/admin/setting-up-hive-with-docker/)
- [Apache Superset database connections](https://superset.apache.org/user-docs/databases/)
