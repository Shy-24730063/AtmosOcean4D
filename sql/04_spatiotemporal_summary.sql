SELECT date_trunc('month', observation_time) AS month_utc,
       COUNT(*) AS observation_count,
       AVG(wind_speed) AS mean_wind_speed_ms,
       MAX(wind_speed) AS maximum_wind_speed_ms,
       AVG(sst) AS mean_sst_kelvin
FROM hive.climate_analytics.storm_observations
GROUP BY 1
ORDER BY 1;
