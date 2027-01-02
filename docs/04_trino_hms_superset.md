# 4. Tích hợp Trino, Hive Metastore và Superset

## Catalog Trino

Hệ thống tích hợp dùng hai catalog:
- hive: Hive connector, lấy metadata từ HMS và đọc Parquet trên Ceph.
- postgres: PostgreSQL connector, đọc dữ liệu quan trắc.

Ví dụ truy vấn:

~~~sql
SELECT * FROM hive.era5.storm_metrics LIMIT 10;
SELECT * FROM postgres.public.best_track LIMIT 10;
~~~

Repository này có cấu hình tham chiếu tại trino/catalog. File postgres.properties.example là mẫu catalog PostgreSQL; file hive-ceph.properties.example là mẫu Hive catalog dùng Ceph RGW. Các tệp có hậu tố .example không được Trino tự nạp. Khi triển khai cần đặt đúng tên catalog .properties, cập nhật thông tin xác thực từ biến môi trường và bảo đảm hostname truy cập được trong mạng Docker.

## Hive Metastore

HMS cung cấp metadata qua Thrift cổng 9083. PostgreSQL lưu metadata HMS. Trino Hive connector kết nối HMS và sử dụng S3 native filesystem để truy cập Ceph tại endpoint nội bộ http://ceph:8080. Khóa S3 lấy từ biến môi trường.

Trong môi trường demo độc lập của repository này, catalog hive.properties dùng MinIO tại http://minio:9000. Không nhầm cấu hình demo này với endpoint Ceph trong stack tích hợp.

## Kết nối Superset

URI SQLAlchemy trong mạng Docker tích hợp:

~~~text
trino://superset@trino:8080/hive/era5
~~~

Thao tác trên Superset:
1. Mở Settings → Data → Database Connections.
2. Chọn + DATABASE.
3. Chọn Trino hoặc nhập URI SQLAlchemy ở trên.
4. Chọn Test Connection rồi lưu.
5. Mở SQL Lab và chạy SELECT 1.
6. Tạo dataset từ catalog hive, schema era5. Với truy vấn kết hợp quan trắc, SQL tham chiếu thêm catalog postgres.

URI trên dùng hostname nội bộ Docker, không dùng nguyên trạng từ một container ở mạng khác.

## Phân biệt metadata

- PostgreSQL metastore: metadata bảng Hive.
- PostgreSQL observations: bảng quan trắc public.best_track.
- Superset metadata: người dùng, vai trò, dataset, chart và dashboard.
