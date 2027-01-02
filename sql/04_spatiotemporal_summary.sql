-- Diễn biến các chỉ số tâm bão theo thời gian.
SELECT time, lat, lon, msl_hpa, max_wind, sst_c, rmax_km, r17_km
FROM hive.era5.storm_metrics
ORDER BY time;

-- Tổng hợp theo ngày UTC.
SELECT CAST(time AS date) AS ngay_utc,
       COUNT(*) AS so_moc_thoi_gian,
       AVG(max_wind) AS gio_tb_ms,
       MAX(max_wind) AS gio_lon_nhat_ms,
       MIN(msl_hpa) AS khi_ap_thap_nhat_hpa,
       AVG(sst_c) AS nhiet_do_mat_bien_tb_c
FROM hive.era5.storm_metrics
GROUP BY CAST(time AS date)
ORDER BY ngay_utc;
