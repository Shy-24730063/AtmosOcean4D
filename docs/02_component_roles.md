# 2. Vai trò các thành phần

## Ceph Object Storage

Ceph RGW cung cấp giao diện tương thích S3. Spark ghi các tệp Parquet vào bucket era5-lake, gồm hai bảng Silver pressure_levels, surface và bốn bảng Gold storm_metrics, radial_profile, sst_change, extreme_wind. Ceph lưu đối tượng dữ liệu, không trực tiếp cung cấp SQL.

## Apache Hive Metastore

Hive Metastore (HMS) quản lý metadata: schema, bảng, cột, kiểu dữ liệu, phân vùng và vị trí lưu trữ. Metadata được lưu bền vững trong PostgreSQL. HMS cung cấp dịch vụ Thrift nội bộ ở cổng 9083. HMS không lưu các tệp Parquet.

## Trino

Trino là bộ máy truy vấn SQL. Hệ thống tích hợp có hai catalog:
- hive: Hive connector đọc metadata từ HMS và dữ liệu Parquet trên Ceph.
- postgres: PostgreSQL connector đọc bảng public.best_track trong database observations.

Nhờ đó, một câu SQL có thể kết hợp kết quả ERA5 với quỹ đạo quan trắc mà không phải sao chép Parquet vào PostgreSQL.

## Apache Superset

Superset là lớp BI, cung cấp SQL Lab, dataset, chart, bộ lọc và dashboard. Superset kết nối Trino bằng SQLAlchemy. Trong mạng Docker tích hợp, URI tham chiếu là trino://superset@trino:8080/hive/era5.

## PostgreSQL

Cần phân biệt hai vai trò dữ liệu:
1. Database metastore lưu metadata của Hive Metastore.
2. Database observations chứa bảng public.best_track để đối chiếu quỹ đạo IBTrACS/JMA/JTWC.

Metadata ứng dụng Superset là một kho riêng, không phải bảng best_track hay metadata HMS.

## Định dạng

NetCDF/Zarr phục vụ dữ liệu khoa học nhiều chiều ở giai đoạn đầu vào và xử lý. Parquet là định dạng bảng để Trino truy vấn. PostgreSQL lưu dữ liệu quan trắc dạng quan hệ.

## Tổng kết

Ceph giữ dữ liệu; HMS mô tả bảng; Trino đọc metadata và thực thi SQL; PostgreSQL cung cấp quỹ đạo quan trắc; Superset gửi truy vấn và trực quan hóa kết quả.
