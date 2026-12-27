# 8. Technical references

1. Trino Hive connector: https://trino.io/docs/current/connector/hive.html
2. Trino S3 filesystem support: https://trino.io/docs/current/object-storage/file-system-s3.html
3. Trino Docker deployment: https://trino.io/docs/current/installation/containers.html
4. Apache Hive Metastore administration: https://hive.apache.org/docs/latest/admin/adminmanual-metastore-administration/
5. Apache Hive Docker setup: https://hive.apache.org/docs/latest/admin/setting-up-hive-with-docker/
6. Apache Superset database connections: https://superset.apache.org/user-docs/databases/
7. Trino Python client / SQLAlchemy dialect: https://github.com/trinodb/trino-python-client
8. Apache Superset 6.1.0 release: https://github.com/apache/superset/releases/tag/6.1.0
7. Copernicus Climate Data Store: https://cds.climate.copernicus.eu/

## Version note
The repository pins Trino 484 based on the current release available at project setup. Hive's Docker reference uses 4.0.1. Superset is pinned to 6.1.0 in its Dockerfile based on the official quickstart documentation available at project setup. Upgrade deliberately after validating the Trino SQLAlchemy driver.
