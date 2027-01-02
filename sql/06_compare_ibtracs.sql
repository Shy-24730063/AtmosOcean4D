-- Đối chiếu quỹ đạo tâm bão ERA5 với IBTrACS.
-- Hai bảng phải có cùng quy ước timestamp UTC.
SELECT COUNT(*) AS so_moc_trung,
       ROUND(AVG(great_circle_distance(m.lat, m.lon, b.lat, b.lon)), 1) AS sai_so_trung_binh_km,
       ROUND(approx_percentile(great_circle_distance(m.lat, m.lon, b.lat, b.lon), 0.5), 1) AS sai_so_trung_vi_km,
       ROUND(MAX(great_circle_distance(m.lat, m.lon, b.lat, b.lon)), 1) AS sai_so_lon_nhat_km
FROM hive.era5.storm_metrics m
JOIN postgres.public.best_track b ON m.time = b.time;

-- Bảng chi tiết theo từng mốc thời gian.
SELECT m.time,
       m.lat AS era5_lat, m.lon AS era5_lon,
       b.lat AS quan_trac_lat, b.lon AS quan_trac_lon,
       ROUND(great_circle_distance(m.lat, m.lon, b.lat, b.lon), 2) AS sai_so_km,
       m.msl_hpa, m.max_wind, b.jma_pres, b.jma_wind, b.jtwc_pres, b.jtwc_wind
FROM hive.era5.storm_metrics m
JOIN postgres.public.best_track b ON m.time = b.time
ORDER BY m.time;
