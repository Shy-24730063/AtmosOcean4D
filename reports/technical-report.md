# Technical report — Task 3: System architecture and visualization

## Abstract
This work package designs the query-serving and visualization layer for a Big Data Analytics project studying tropical-cyclone and ocean-atmosphere variables from Copernicus ERA5. The proposed architecture stores curated Parquet data in S3-compatible object storage, manages table metadata through Apache Hive Metastore backed by PostgreSQL, exposes data through Trino SQL, and builds interactive dashboards with Apache Superset.

## 1. Problem statement
Scientific reanalysis data is multidimensional and may be large. Direct exploration of NetCDF/GRIB source files is not always convenient for interactive dashboard users. The project therefore needs a serving layer that exposes curated data with a consistent schema and supports analytical SQL and visualization.

## 2. Proposed architecture
The architecture has three layers:
- **Storage:** Ceph RGW (S3-compatible) stores Parquet objects produced by Spark.
- **Metadata/query:** Hive Metastore records table definitions and locations; Trino reads HMS metadata and scans Parquet objects.
- **Visualization:** Superset connects to Trino and presents maps, time series, and summary indicators.

PostgreSQL is the persistent relational backend for Hive Metastore. Superset's application metadata is logically separate.

## 3. Component rationale
### 3.1 Ceph Object Storage
Ceph RGW provides an S3-compatible interface and stores analytical objects without requiring the dashboard layer to ingest or duplicate the files. Credentials must be managed outside source control.
### 3.2 Hive Metastore
HMS centralizes metadata such as databases, tables, columns, partitions, and storage locations. It does not store the large Parquet files.
### 3.3 Trino
Trino is the distributed SQL engine. Its Hive connector uses HMS to discover table metadata and the configured filesystem to read data. It does not require Hive MapReduce/Tez execution.
### 3.4 Apache Superset
Superset provides SQL Lab, datasets, charts, filters, and dashboards. It queries Trino rather than reading object files directly.

## 4. Data contract
The reference SQL expects a normalized `storm_observations` table with UTC observation time, storm identifier, geographic coordinates, 10 m wind components/speed, and optional pressure and sea-surface temperature fields. The final schema must match the actual Task 2 Parquet output. A field must not be included in a production dashboard unless it exists and its unit is documented.

## 5. Analytical visualization
The proposed dashboard includes storm position/track visualization using ordered latitude-longitude observations; wind-intensity time series and maximum-wind summaries; sea-surface temperature time series/spatial views; mean sea-level pressure evolution if available; and observation counts over time. A plotted coordinate is an observation location, not automatically a detected cyclone center. SST is not ocean current velocity.

## 6. Implementation and reproduction
The repository provides Docker Compose configuration, Trino catalog configuration, SQL templates, a synthetic sample-data generator/uploader, deployment instructions, and a validation checklist. The local Compose environment uses MinIO as a temporary S3-compatible test service. In the group environment, replace its endpoint with the actual Ceph RGW values and register the real Task 2 Parquet output.

## 7. Testing and limitations
At repository initialization, validation checks are marked NOT RUN. Container startup, actual Trino reads, Superset connectivity, and dashboard rendering must be tested in the target environment. Synthetic data only verifies the demo workflow; it is not ERA5 data and cannot support scientific conclusions.

## 8. Conclusion
The proposed design provides a modular path from Spark-generated Parquet files to SQL analytics and dashboards. Separating storage, metadata, query execution, and visualization makes the analytical output reusable by SQL clients and BI tools.

## References
- Trino Hive connector: https://trino.io/docs/current/connector/hive.html
- Trino S3 filesystem: https://trino.io/docs/current/object-storage/file-system-s3.html
- Hive Metastore administration: https://hive.apache.org/docs/latest/admin/adminmanual-metastore-administration/
- Hive Docker setup: https://hive.apache.org/docs/latest/admin/setting-up-hive-with-docker/
- Superset database connections: https://superset.apache.org/user-docs/databases/
