# 7. Validation and test plan

## Test sequence
| ID | Check | Action | Expected result |
|---|---|---|---|
| V-01 | Services start | `docker compose ... ps` | Required services running/healthy |
| V-02 | Trino responds | Open http://localhost:8080 | UI loads |
| V-03 | Hive catalog | `SHOW CATALOGS;` | `hive` appears |
| V-04 | HMS schema/table | `SHOW SCHEMAS FROM hive;` | Expected schema appears |
| V-05 | Parquet readable | SELECT from sample table | Rows returned |
| V-06 | Superset connection | Test database connection | Test succeeds |
| V-07 | Dashboard renders | Open saved dashboard | Charts render without query errors |

## Trino smoke tests
```sql
SHOW CATALOGS;
SHOW SCHEMAS FROM hive;
SHOW TABLES FROM hive.climate_analytics;
SELECT * FROM hive.climate_analytics.storm_observations LIMIT 10;
```
The last two statements require the database/table to have been created and registered.

## Troubleshooting
- **Trino cannot connect to HMS:** check service health, network, hostname `hive-metastore`, and port 9083.
- **S3 access denied:** verify endpoint, credentials, bucket policy, path-style access, and region.
- **Table exists but query cannot read files:** check table location, file format, object permissions, and schema compatibility.
- **Superset cannot connect:** check Trino hostname from the Superset container, driver installation, and URI/catalog/schema.
- **Port already in use:** change host-side port mapping, not the internal service port.

## Automated static checks

A GitHub Actions workflow at `.github/workflows/validate.yml` compiles the Python utility scripts and runs `docker compose config --quiet` using the example environment file. This validates Python syntax and Compose configuration only; it does not build images, start containers, query Trino, connect Superset, or test Ceph.

## Evidence policy
Mark a test PASS only after running it and retaining output or screenshot. A planned test is NOT RUN, not PASS. Never fabricate query results, performance metrics, or screenshots.
