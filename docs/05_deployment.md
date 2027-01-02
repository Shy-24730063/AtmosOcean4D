# 5. Cài đặt và triển khai

## Công cụ cần chuẩn bị

- Docker Desktop với Docker Compose v2.
- Git để tải repository.
- Visual Studio Code để đọc/chỉnh sửa SQL, YAML, Properties và Markdown.
- DBeaver Community (không bắt buộc) để chạy SQL bằng giao diện.
- Tối thiểu 8 GB RAM dành cho Docker theo cấu hình tham chiếu; cần thêm dung lượng đĩa cho image và dữ liệu.

Không cần cài riêng Trino, Hive Metastore hoặc Superset khi dùng Docker Compose của hệ thống tích hợp.

## Triển khai ưu tiên

Repository https://github.com/ThinhNgo96/era5-cyclone-4d đã có Docker Compose gồm Ceph, Spark, PostgreSQL, Hive Metastore, Trino và Superset. Không khởi chạy thêm Ceph/Trino độc lập từ repository này khi đang kiểm thử dữ liệu thật.

Làm theo README của repository tích hợp. Các lệnh cho lớp BI, chạy tại thư mục repository đó:

~~~bash
make up-bi
make tables
make queries
make dashboard
~~~

Chỉ chạy sau khi dữ liệu đã được tải, nạp lên Ceph và Spark đã tạo các bảng Gold. up-bi chuyển sang nhóm dịch vụ BI; tables đăng ký bảng và nạp quỹ đạo quan trắc; queries chạy SQL; dashboard tạo dashboard Superset.

## Địa chỉ

| Thành phần | Địa chỉ |
|---|---|
| Trino | http://127.0.0.1:8081 |
| Superset | http://127.0.0.1:8088 |
| Ceph RGW | http://127.0.0.1:7480 |
| Hive Metastore | cổng nội bộ 9083 |

Tài khoản Superset lấy từ .env trong repository tích hợp.

## Môi trường độc lập

Thư mục docker trong repository này là môi trường tham chiếu dùng MinIO để thử S3, HMS, Trino và Superset riêng. Nó không tự động truy cập bucket era5-lake trên Ceph tích hợp. Không chạy hai môi trường cùng lúc nếu trùng cổng máy chủ.

## An toàn

Không commit .env, access key, secret key hoặc mật khẩu. Chỉ ánh xạ dịch vụ ra localhost khi trình diễn. Không xóa volume Docker khi chưa sao lưu dữ liệu cần giữ.
