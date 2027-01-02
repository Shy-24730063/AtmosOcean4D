# 1. Phạm vi và yêu cầu

## Bối cảnh

Đề tài phân tích dữ liệu ERA5, tập trung vào bão Yagi tháng 9/2024. Lớp truy vấn tiếp nhận các bảng Parquet do Spark tạo trên Ceph và kết hợp với dữ liệu quỹ đạo quan trắc IBTrACS trong PostgreSQL.

Căn cứ đối chiếu: repository https://github.com/ThinhNgo96/era5-cyclone-4d, đặc biệt là docs/BAO_CAO.md, sql/01_tables.sql, sql/02_analysis.sql, docker-compose.yml và cấu hình Trino.

## Phạm vi thực hiện

1. Trình bày vai trò Trino, Hive Metastore và Superset.
2. Thiết kế kiến trúc và luồng dữ liệu từ Ceph/PostgreSQL tới dashboard.
3. Cấu hình catalog Hive và PostgreSQL trong Trino.
4. Đăng ký đúng các bảng Silver/Gold theo schema thực tế.
5. Viết SQL truy vấn quỹ đạo, gió, cấu trúc xoáy, SST và đối chiếu quan trắc.
6. Kết nối Superset với Trino và xây dựng dashboard.
7. Kiểm thử và ghi nhận bằng chứng chạy thực tế.

## Ngoài phạm vi

- Tải và xử lý toàn bộ kho ERA5.
- Thay thế pipeline Spark.
- Tự suy diễn cột hoặc đơn vị chưa được xác nhận.
- Khẳng định hệ thống đã chạy thành công khi chưa kiểm thử.
- Tạo bản đồ dòng chảy đại dương khi chưa có thành phần vận tốc dòng chảy.

## Yêu cầu chức năng

| Mã | Yêu cầu | Bằng chứng |
|---|---|---|
| FR-01 | Trino hiển thị catalog hive và postgres | SHOW CATALOGS |
| FR-02 | HMS cung cấp schema era5 | SHOW SCHEMAS FROM hive |
| FR-03 | Trino đọc Parquet từ Ceph | SELECT bảng Silver/Gold |
| FR-04 | Trino kết hợp ERA5 với quan trắc | JOIN storm_metrics và best_track |
| FR-05 | Superset kết nối Trino | Test Connection |
| FR-06 | Dashboard có bản đồ bão, gió, SST | Chart chạy trên dữ liệu thật |
| FR-07 | SQL khớp lược đồ | Các tệp trong sql/ |

## Yêu cầu phi chức năng

Dùng Parquet; thời gian UTC; tọa độ độ thập phân; ghi rõ đơn vị; không lưu thông tin xác thực trong mã nguồn; tách biệt dữ liệu tổng hợp với dữ liệu ERA5.
