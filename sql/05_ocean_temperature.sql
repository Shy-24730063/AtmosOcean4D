-- Convert Kelvin to Celsius for display: Celsius = Kelvin - 273.15.
SELECT storm_id, date_trunc('day', observation_time) AS day_utc,
       AVG(sst) AS mean_sst_kelvin,
       AVG(sst) - 273.15 AS mean_sst_celsius
FROM hive.climate_analytics.storm_observations
WHERE sst IS NOT NULL
GROUP BY storm_id, date_trunc('day', observation_time)
ORDER BY storm_id, day_utc;
