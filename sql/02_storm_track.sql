-- Quỹ đạo tâm bão do ERA5 tự dò.
SELECT time, lat, lon, msl_hpa, max_wind, vort
FROM hive.era5.storm_metrics
ORDER BY time;

-- Đối chiếu với quỹ đạo quan trắc IBTrACS/JMA/JTWC.
SELECT m.time,
       m.lat AS era5_lat, m.lon AS era5_lon,
       b.lat AS observed_lat, b.lon AS observed_lon,
       great_circle_distance(m.lat, m.lon, b.lat, b.lon) AS position_error_km
FROM hive.era5.storm_metrics m
JOIN postgres.public.best_track b ON m.time = b.time
ORDER BY m.time;
