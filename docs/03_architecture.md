# 3. System architecture

## Layers
1. **Data plane:** Spark writes curated Parquet to Ceph RGW.
2. **Metadata plane:** HMS stores table definitions and locations; PostgreSQL persists HMS metadata.
3. **Query/presentation plane:** Trino reads metadata and objects; Superset sends SQL and renders charts.

See [system_architecture.mmd](../architecture/system_architecture.mmd) and [data_flow.mmd](../architecture/data_flow.mmd).

## End-to-end flow
1. Task 1 obtains ERA5 data in NetCDF/GRIB.
2. Task 2 computes/normalizes variables and writes curated Parquet.
3. The output is placed in the agreed Ceph bucket/prefix.
4. A Hive table is created or registered in HMS with the matching schema, Parquet format, and S3 location.
5. Trino's Hive connector contacts HMS over Thrift and reads the referenced objects.
6. Superset connects to Trino and uses datasets/SQL Lab to create charts and dashboards.

## Network
Trino must reach HMS on `hive-metastore:9083` and the S3 endpoint. Superset must reach Trino on `trino:8080`. Browser access uses host-mapped ports 8080 and 8088. In the team's environment, use reachable DNS names/IPs and configure firewall rules.

## Ownership boundary
Task 2 owns scientific processing and the production schema. This task owns SQL serving and visualization. The data contract is a proposed integration contract, not proof that every field is already available.
