-- Tham chiếu theo sql/01_tables.sql của era5-cyclone-4d.
-- Chạy trong Trino sau khi dữ liệu Parquet đã có trong bucket era5-lake.

CREATE SCHEMA IF NOT EXISTS hive.era5
WITH (location = 's3://era5-lake/');

CREATE TABLE IF NOT EXISTS hive.era5.pressure_levels (
  time timestamp(3), level integer, lat double, lon double,
  u real, v real, t real, q real, z real, date varchar
)
WITH (
  external_location = 's3://era5-lake/silver/pressure_levels',
  format = 'PARQUET',
  partitioned_by = ARRAY['date']
);

CREATE TABLE IF NOT EXISTS hive.era5.surface (
  time timestamp(3), lat double, lon double,
  msl real, u10 real, v10 real, t2m real, sst real, date varchar
)
WITH (
  external_location = 's3://era5-lake/silver/surface',
  format = 'PARQUET',
  partitioned_by = ARRAY['date']
);

CALL hive.system.sync_partition_metadata('era5', 'pressure_levels', 'FULL');
CALL hive.system.sync_partition_metadata('era5', 'surface', 'FULL');

CREATE TABLE IF NOT EXISTS hive.era5.storm_metrics (
  time timestamp(3), lat double, lon double, msl_hpa double, vort double,
  max_wind double, sst_c double, sea_fraction double, rmax_km double, r17_km double
)
WITH (external_location = 's3://era5-lake/gold/storm_metrics', format = 'PARQUET');

CREATE TABLE IF NOT EXISTS hive.era5.radial_profile (
  time timestamp(3), level integer, r_bin double, v_tan double, v_rad double,
  wind double, t double, q double, n bigint, t_anom double
)
WITH (external_location = 's3://era5-lake/gold/radial_profile', format = 'PARQUET');

CREATE TABLE IF NOT EXISTS hive.era5.sst_change (
  lat double, lon double, dist_km double, t_pass timestamp(3), side varchar,
  sst_before double, sst_after double, dsst double
)
WITH (external_location = 's3://era5-lake/gold/sst_change', format = 'PARQUET');

CREATE TABLE IF NOT EXISTS hive.era5.extreme_wind (
  lat double, lon double, gale_hours bigint, max_wind double,
  time_of_max timestamp(3), min_msl real
)
WITH (external_location = 's3://era5-lake/gold/extreme_wind', format = 'PARQUET');

-- Bảng quan trắc best_track được tạo và nạp trong PostgreSQL database observations.
-- Truy vấn bằng catalog postgres, không tạo bảng này trong Hive.
