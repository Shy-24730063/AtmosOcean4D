# Danh sách kiểm tra trình diễn

1. Giới thiệu ba lớp chính: lưu trữ dữ liệu, metadata và truy vấn/trực quan hóa.
2. Trình bày sơ đồ kiến trúc và luồng dữ liệu.
3. Giải thích Ceph lưu Parquet, Hive Metastore quản lý metadata, Trino thực thi SQL, PostgreSQL lưu quỹ đạo quan trắc và Superset trực quan hóa.
4. Mở Trino tại http://127.0.0.1:8081 và chạy SHOW CATALOGS.
5. Chạy SHOW TABLES FROM hive.era5 để trình bày các bảng Silver/Gold.
6. Truy vấn storm_metrics, radial_profile, sst_change và extreme_wind.
7. Truy vấn postgres.public.best_track.
8. Chạy câu JOIN storm_metrics với best_track để giải thích việc đối chiếu quỹ đạo.
9. Mở Superset tại http://127.0.0.1:8088 và trình bày dashboard Yagi.
10. Giải thích bản đồ quỹ đạo, phân bố gió mạnh, thay đổi SST, chuỗi thời gian và cấu trúc xoáy.
11. Nêu rõ SST là nhiệt độ mặt biển, không phải vận tốc dòng chảy.
12. Trình bày kết quả kiểm thử thực tế trong validation-results.md; không khẳng định các bước chưa chạy đã thành công.

## Câu kết

Lớp truy vấn tách biệt lưu trữ, metadata, thực thi SQL và trực quan hóa. Nhờ vậy, các bảng Parquet do Spark tạo ra có thể được truy vấn trực tiếp trên Ceph và kết hợp với dữ liệu quan trắc PostgreSQL để phục vụ phân tích và trình bày.
