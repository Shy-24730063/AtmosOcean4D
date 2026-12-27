SELECT storm_id, storm_name, COUNT(*) AS observation_count,
       AVG(wind_speed) AS mean_wind_speed_ms,
       MAX(wind_speed) AS maximum_wind_speed_ms
FROM hive.climate_analytics.storm_observations
WHERE wind_speed IS NOT NULL
GROUP BY storm_id, storm_name
ORDER BY maximum_wind_speed_ms DESC;
