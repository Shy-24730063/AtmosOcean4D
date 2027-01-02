-- Các vị trí có gió mạnh nhất trong phạm vi dữ liệu đã xử lý.
SELECT lat, lon, gale_hours, max_wind, time_of_max, min_msl
FROM hive.era5.extreme_wind
ORDER BY max_wind DESC
LIMIT 100;

-- Thống kê tổng quát số giờ gió đạt ngưỡng cấp 8 trở lên
-- theo cách tính đã được pipeline xử lý lưu trong gale_hours.
SELECT COUNT(*) AS so_o_luoi,
       SUM(gale_hours) AS tong_o_gio_gio_manh,
       AVG(max_wind) AS toc_do_gio_cuc_dai_tb,
       MAX(max_wind) AS toc_do_gio_cuc_dai_lon_nhat
FROM hive.era5.extreme_wind;
