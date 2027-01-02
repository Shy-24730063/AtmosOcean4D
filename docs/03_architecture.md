# 3. Kiến trúc hệ thống

## Các lớp

1. Lưu trữ: Ceph RGW lưu Parquet trong bucket era5-lake.
2. Metadata: Hive Metastore quản lý định nghĩa bảng; PostgreSQL lưu metadata HMS.
3. Dữ liệu quan trắc: PostgreSQL database observations, bảng public.best_track.
4. Truy vấn: Trino đọc hai catalog hive và postgres.
5. Trình bày: Superset kết nối Trino để tạo dashboard.

## Luồng dữ liệu đầu-cuối

1. Spark chuẩn hóa dữ liệu ERA5 và ghi các bảng Silver/Gold thành Parquet.
2. Parquet được lưu trong bucket era5-lake trên Ceph.
3. Các bảng được đăng ký trong Hive Metastore với đường dẫn S3 tương ứng.
4. Dữ liệu quan trắc IBTrACS được nạp vào PostgreSQL, bảng public.best_track.
5. Trino dùng Hive connector đọc Parquet và PostgreSQL connector đọc quan trắc.
6. SQL có thể kết hợp hai nguồn, ví dụ so sánh vị trí tâm bão ERA5 với IBTrACS.
7. Superset dùng Trino làm nguồn dữ liệu để dựng bản đồ và biểu đồ.

## Danh mục bảng

| Catalog | Schema | Bảng |
|---|---|---|
| hive | era5 | pressure_levels |
| hive | era5 | surface |
| hive | era5 | storm_metrics |
| hive | era5 | radial_profile |
| hive | era5 | sst_change |
| hive | era5 | extreme_wind |
| postgres | public | best_track |

## Kết nối mạng Docker

- Trino → HMS: hive-metastore:9083
- Trino → Ceph S3: http://ceph:8080
- Trino → PostgreSQL: postgres:5432
- Superset → Trino: trino:8080

Các hostname trên là tên dịch vụ nội bộ trong mạng Docker của repository tích hợp. Người dùng truy cập từ máy chủ qua Trino 127.0.0.1:8081 và Superset 127.0.0.1:8088.

## Ranh giới tích hợp

Lớp xử lý chịu trách nhiệm tạo dữ liệu Silver/Gold và bảng quan trắc. Lớp truy vấn chịu trách nhiệm đăng ký metadata, viết SQL, kết nối Superset và trực quan hóa. Khi đầu ra thay đổi, hợp đồng dữ liệu, SQL và dataset dashboard phải được cập nhật đồng bộ.
