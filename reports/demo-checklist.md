# Classroom demonstration checklist

1. Explain the three planes: data, metadata, and query/visualization.
2. Show the architecture diagram and data-flow direction.
3. Show Docker Compose services and explain each role.
4. Open Trino UI and execute `SHOW CATALOGS;`.
5. Show the Hive schema/table and run a SELECT after the sample Parquet table has been registered.
6. Open Superset and demonstrate the Trino database connection.
7. Show dashboard charts and explain storm/time/space fields.
8. State clearly whether displayed data is synthetic or ERA5-derived.
9. Explain replacing local MinIO with the group's Ceph RGW endpoint.
10. Present actual validation results from `validation-results.md`; do not claim unrun tests passed.

## Closing statement
The serving layer separates object storage, table metadata, SQL execution, and visualization. This allows the analytical Parquet output to be queried and visualized without moving the entire dataset into the BI tool.
