# 8. Tài liệu tham khảo

## Tài liệu dự án

1. Repository xử lý ERA5 Cyclone 4D: https://github.com/ThinhNgo96/era5-cyclone-4d
2. Báo cáo kỹ thuật: https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/docs/BAO_CAO.md
3. Định nghĩa bảng Trino: https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/sql/01_tables.sql
4. Truy vấn phân tích: https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/sql/02_analysis.sql
5. Docker Compose: https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/docker-compose.yml

## Tài liệu công nghệ

6. Trino Hive connector: https://trino.io/docs/current/connector/hive.html
7. Trino S3 filesystem: https://trino.io/docs/current/object-storage/file-system-s3.html
8. Trino PostgreSQL connector: https://trino.io/docs/current/connector/postgresql.html
9. Hive Metastore administration: https://hive.apache.org/docs/latest/admin/adminmanual-metastore-administration/
10. Hive Docker setup: https://hive.apache.org/docs/latest/admin/setting-up-hive-with-docker/
11. Superset database connections: https://superset.apache.org/user-docs/databases/
12. Trino Python client: https://github.com/trinodb/trino-python-client

## Phiên bản

Repository tích hợp được đối chiếu hiện sử dụng Trino 476 và Apache Superset 6.0.0. Khi dùng stack tích hợp, cần theo phiên bản trong repository đó. Không tự nâng cấp phiên bản nếu chưa kiểm tra tương thích.
