-- Run in Trino CLI or Superset SQL Lab.
SHOW CATALOGS;
SHOW SCHEMAS FROM hive;
SHOW TABLES FROM hive.climate_analytics;

-- Create the schema only after the target bucket/prefix is available.
-- CREATE SCHEMA IF NOT EXISTS hive.climate_analytics
-- WITH (location = 's3://era5-analytics/curated/');
