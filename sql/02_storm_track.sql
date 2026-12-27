-- Replace the identifier with a real storm_id from the registered dataset.
SELECT storm_id, storm_name, observation_time, latitude, longitude, wind_speed, msl
FROM hive.climate_analytics.storm_observations
WHERE storm_id = 'STORM_ID_TO_REPLACE'
ORDER BY observation_time;
