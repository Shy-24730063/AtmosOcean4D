# 7. Kiểm thử và xác nhận

## Trình tự kiểm thử tích hợp

| Mã | Nội dung | Thao tác | Kết quả mong đợi |
|---|---|---|---|
| V-01 | Dịch vụ BI khởi động | docker compose ps trong repository tích hợp | PostgreSQL, HMS, Trino, Superset hoạt động |
| V-02 | Trino phản hồi | Mở http://127.0.0.1:8081 | Trino phản hồi |
| V-03 | Catalog | SHOW CATALOGS | Có hive và postgres |
| V-04 | Schema | SHOW SCHEMAS FROM hive | Có era5 |
| V-05 | Bảng | SHOW TABLES FROM hive.era5 | Có 2 bảng Silver và 4 bảng Gold |
| V-06 | Đọc Parquet | SELECT từ các bảng Gold | Có dữ liệu |
| V-07 | Quan trắc | SELECT từ postgres.public.best_track | Có dữ liệu |
| V-08 | JOIN | storm_metrics JOIN best_track theo time | Có các mốc trùng thời gian |
| V-09 | Superset | Test Connection, SQL Lab | Kết nối và chạy SELECT 1 |
| V-10 | Dashboard | Mở dashboard Yagi | Các biểu đồ hiển thị |

## Truy vấn kiểm tra

~~~sql
SHOW CATALOGS;
SHOW SCHEMAS FROM hive;
SHOW TABLES FROM hive.era5;

SELECT * FROM hive.era5.storm_metrics ORDER BY time LIMIT 10;
SELECT * FROM hive.era5.radial_profile LIMIT 10;
SELECT * FROM hive.era5.sst_change LIMIT 10;
SELECT * FROM hive.era5.extreme_wind LIMIT 10;
SELECT * FROM postgres.public.best_track ORDER BY time LIMIT 10;
~~~

Kiểm tra liên hợp:

~~~sql
SELECT COUNT(*) AS so_moc,
       ROUND(AVG(great_circle_distance(m.lat, m.lon, b.lat, b.lon)), 1) AS sai_so_tb_km,
       ROUND(approx_percentile(great_circle_distance(m.lat, m.lon, b.lat, b.lon), 0.5), 1) AS trung_vi_km
FROM hive.era5.storm_metrics m
JOIN postgres.public.best_track b ON m.time = b.time;
~~~

## Lỗi thường gặp

- Không thấy hive: kiểm tra file catalog và log Trino.
- Không thấy schema/bảng: kiểm tra HMS, lệnh tạo bảng và prefix Parquet.
- S3 Access Denied: kiểm tra endpoint Ceph, access key, secret key, bucket và quyền.
- Không đọc được Parquet: kiểm tra external_location, định dạng và schema.
- Không thấy postgres: kiểm tra PostgreSQL connector và catalog.
- JOIN không có kết quả: kiểm tra kiểu timestamp, múi giờ và các mốc thời gian giao nhau.
- Superset không kết nối: kiểm tra URI trong mạng Docker, driver và log.

## Chính sách kiểm chứng

Chỉ đánh dấu PASS khi có log, kết quả SQL hoặc ảnh chụp thực tế. Kiểm tra cấu hình tĩnh không chứng minh container đã chạy hoặc dashboard đã hiển thị.
