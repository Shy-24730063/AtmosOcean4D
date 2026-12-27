# 1. Scope and requirements

## Context
This project explores tropical-cyclone and ocean-atmosphere variables using Copernicus ERA5. The processing work package prepares analysis-ready data; this work package exposes those outputs through SQL and dashboards.

## Responsibilities
1. Define the serving architecture from curated files to dashboards.
2. Explain Hive Metastore, Trino, and Superset roles.
3. Provide a reproducible local reference deployment.
4. Define a proposed table contract and reusable SQL.
5. Explain integration with the group's Ceph endpoint and Parquet output.
6. Specify validation evidence and a classroom demonstration procedure.

## Out of scope
- Downloading the full ERA5 archive or managing Copernicus credentials.
- Replacing the Spark processing pipeline.
- Claiming scientific results from synthetic demo data.
- Operating a production Ceph or highly available Trino cluster.

## Functional requirements
| ID | Requirement | Evidence |
|---|---|---|
| FR-01 | Trino exposes Hive catalog | SHOW CATALOGS |
| FR-02 | HMS metadata is visible | SHOW SCHEMAS FROM hive |
| FR-03 | Trino reads Parquet from object storage | SELECT from registered table |
| FR-04 | Superset connects to Trino | Test Connection succeeds |
| FR-05 | Dashboard supports time, storm and geographic analysis | Charts/dashboard |
| FR-06 | SQL examples are reusable | Files under sql/ |

## Non-functional requirements
Use open-source components, containerized local deployment, environment-based credentials, UTC timestamps, explicit provenance, and strict separation of synthetic data from ERA5-derived data.
