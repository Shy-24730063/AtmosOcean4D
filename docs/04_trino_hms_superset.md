# 4. Trino, Hive Metastore, and Superset integration

## Trino Hive catalog
A Trino catalog is configured by a properties file under `etc/catalog`; its filename becomes the catalog name. The Hive connector requires an HMS service and a supported filesystem configuration.

## Hive Metastore
HMS exposes metadata over Thrift, normally port 9083. PostgreSQL stores HMS metadata, not the Parquet objects.

## Superset connection
The Superset image must include the Trino SQLAlchemy driver. A local connection URI is:

```text
trino://superset@trino:8080/hive/climate_analytics
```

In Superset, open **Settings → Data → Database Connections**, choose **+ DATABASE**, select Trino or enter the SQLAlchemy URI, test the connection, and save. For secured deployments, configure authentication, TLS, and secret management rather than using this local demo URI.

## Separate metadata stores
- HMS PostgreSQL: databases, tables, partitions, and locations.
- Superset metadata database: Superset users, roles, saved queries, datasets, charts, and dashboards.

Keep these services and credentials separate in production.
