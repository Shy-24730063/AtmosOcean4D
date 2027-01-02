-- DEMONSTRATION ONLY: these rows are synthetic, not Copernicus ERA5.
-- Run after scripts/upload_sample_to_s3.py has uploaded the Parquet file.
CREATE SCHEMA IF NOT EXISTS hive.climate_analytics
WITH (location = 's3://era5-analytics/curated/');

CREATE TABLE IF NOT EXISTS hive.climate_analytics.storm_observations (
  observation_time timestamp(3),
  storm_id varchar,
  storm_name varchar,
  latitude double,
  longitude double,
  u10 double,
  v10 double,
  wind_speed double,
  msl double,
  sst double,
  source_dataset varchar
)
WITH (
  format = 'PARQUET',
  external_location = 's3://era5-analytics/curated/storm_observations/'
);

SELECT source_dataset, COUNT(*) AS rows
FROM hive.climate_analytics.storm_observations
GROUP BY source_dataset;
