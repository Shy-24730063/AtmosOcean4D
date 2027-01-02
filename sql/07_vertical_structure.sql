-- Xác định thời điểm có khí áp mực biển thấp nhất trong storm_metrics,
-- sau đó truy vấn cấu trúc xoáy tại thời điểm đó.
WITH peak AS (
  SELECT MIN_BY(time, msl_hpa) AS time
  FROM hive.era5.storm_metrics
)
SELECT r.level,
       ROUND(MAX(r.v_tan), 1) AS gio_tiep_tuyen_cuc_dai_ms,
       MAX_BY(r.r_bin, r.v_tan) AS ban_kinh_cuc_dai_km,
       ROUND(MIN(r.v_rad), 1) AS gio_huong_tam_lon_nhat_ms,
       ROUND(MAX(r.v_rad), 1) AS gio_huong_tam_nho_nhat_ms,
       ROUND(MAX_BY(r.t_anom, -r.r_bin), 2) AS di_thuong_nhiet_do_c
FROM hive.era5.radial_profile r
JOIN peak p ON r.time = p.time
GROUP BY r.level
ORDER BY r.level;
