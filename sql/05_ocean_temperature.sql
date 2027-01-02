-- Phân bố mức thay đổi nhiệt độ mặt biển quanh đường đi của bão.
-- dsst được báo cáo xử lý diễn giải theo độ C.
SELECT lat, lon, dist_km, t_pass, side,
       sst_before, sst_after, dsst
FROM hive.era5.sst_change
WHERE dist_km < 600
ORDER BY dist_km;

-- So sánh mức thay đổi SST bên trái và bên phải đường đi.
SELECT side,
       COUNT(*) AS so_o_luoi,
       AVG(dsst) AS dsst_trung_binh_c,
       MIN(dsst) AS dsst_nho_nhat_c,
       MAX(dsst) AS dsst_lon_nhat_c
FROM hive.era5.sst_change
WHERE dist_km < 300
GROUP BY side
ORDER BY side;

-- Lưu ý: SST là nhiệt độ mặt biển, không phải vận tốc dòng chảy đại dương.
