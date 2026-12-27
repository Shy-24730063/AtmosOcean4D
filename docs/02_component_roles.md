# 2. Component roles

## Ceph RGW
Ceph Object Gateway exposes an S3-compatible API. It stores curated Parquet objects written by Spark. A typical layout is `s3://era5-analytics/curated/storm_observations/year=2020/month=08/part-....parquet`. The real endpoint, bucket, credentials, and prefixes must come from the team; never commit access keys.

## Apache Hive Metastore
HMS stores table metadata: databases, tables, columns, partitions, and object locations. In this design PostgreSQL is its persistent relational backend and HMS exposes the Thrift service, normally on port 9083. HMS does not store the Parquet data files.

## Trino
Trino is the distributed SQL query engine. Its Hive connector reads metadata from HMS and files from the configured filesystem. It does not execute Hive MapReduce/Tez jobs. The catalog file is `trino/catalog/hive.properties`, so identifiers use `hive.schema.table`.

## Apache Superset
Superset is the BI layer for SQL Lab, datasets, charts, filters, and dashboards. It queries Trino through a SQLAlchemy driver. Superset's own metadata database is logically separate from the Hive Metastore database.

## Why separate components?
Ceph stores large objects; HMS centralizes metadata; Trino provides SQL access without duplicating the dataset into a separate warehouse; Superset presents results to dashboard users.

## Formats
NetCDF and GRIB are common scientific source formats. The processing layer should normalize required variables and write Parquet for analytical serving. Parquet's columnar layout can reduce I/O when queries select only a subset of columns.
