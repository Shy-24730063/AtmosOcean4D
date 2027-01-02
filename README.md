# AtmosOcean4D — Truy vấn và trực quan hóa

**Học phần:** Phân tích dữ liệu lớn  
**Đề tài:** Khai phá cấu trúc xoáy thuận và dòng chảy từ dữ liệu khí quyển – đại dương 4D.

## 1. Mục tiêu

Repository này phụ trách lớp truy vấn và trực quan hóa sau xử lý: Ceph lưu Parquet, Hive Metastore quản lý metadata, Trino truy vấn dữ liệu và Superset xây dựng dashboard.

Thiết kế được đối chiếu trực tiếp với repository xử lý dữ liệu [era5-cyclone-4d](https://github.com/ThinhNgo96/era5-cyclone-4d), gồm báo cáo, SQL tạo bảng, Docker Compose và cấu hình Trino.

## 2. Lược đồ dữ liệu tích hợp

Dữ liệu Parquet nằm trong bucket era5-lake:

| Lớp | Bảng | Đường dẫn |
|---|---|---|
| Silver | pressure_levels | s3://era5-lake/silver/pressure_levels |
| Silver | surface | s3://era5-lake/silver/surface |
| Gold | storm_metrics | s3://era5-lake/gold/storm_metrics |
| Gold | radial_profile | s3://era5-lake/gold/radial_profile |
| Gold | sst_change | s3://era5-lake/gold/sst_change |
| Gold | extreme_wind | s3://era5-lake/gold/extreme_wind |
| Quan trắc | postgres.public.best_track | PostgreSQL |

Catalog Trino là hive, schema là era5. Bảng quan trắc nằm trong catalog postgres, schema public. Chi tiết cột và kiểu dữ liệu ở docs/06_data_contract.md.

## 3. Kiến trúc

~~~mermaid
flowchart LR
 A[ERA5 và IBTrACS] --> B[Spark / PySpark]
 B --> C[Parquet Silver và Gold]
 C --> D[Ceph RGW: era5-lake]
 D --> E[Trino: Hive connector]
 F[PostgreSQL: best_track] --> G[Trino: PostgreSQL connector]
 H[Hive Metastore] --> E
 E --> I[Apache Superset]
 I --> J[Bản đồ bão, gió, SST và biểu đồ phân tích]
~~~

## 4. Nội dung repository

| Thư mục | Nội dung |
|---|---|
| docs | Lý thuyết, kiến trúc, cài đặt, hợp đồng dữ liệu, kiểm thử |
| architecture | Sơ đồ hệ thống và luồng dữ liệu |
| trino | Cấu hình catalog tham chiếu |
| sql | SQL đăng ký bảng và truy vấn đúng schema |
| dashboard | Hướng dẫn xây dựng dashboard |
| docker | Môi trường độc lập để kiểm tra cấu hình |
| scripts | Công cụ sinh và tải dữ liệu demo tổng hợp |
| reports | Báo cáo và trạng thái kiểm chứng |

## 5. Cách triển khai ưu tiên

Repository xử lý era5-cyclone-4d đã có Docker Compose gồm Ceph, PostgreSQL, Hive Metastore, Trino và Superset. Để tránh tạo hai cụm lưu trữ/truy vấn độc lập, hãy dùng stack tích hợp đó khi kiểm tra dữ liệu ERA5 thật.

Chạy trong thư mục era5-cyclone-4d theo README của repository đó. Các bước liên quan tới lớp BI:

~~~bash
make up-bi
make tables
make queries
make dashboard
~~~

Các lệnh trên cần được thực hiện sau khi dữ liệu đã được tải, nạp lên Ceph và Spark đã tạo các bảng Gold.

## 6. Giao diện trong stack tích hợp

| Thành phần | Địa chỉ |
|---|---|
| Trino | http://127.0.0.1:8081 |
| Superset | http://127.0.0.1:8088 |
| Ceph RGW | http://127.0.0.1:7480 |
| Hive Metastore | Cổng nội bộ 9083 |

Mật khẩu Superset lấy từ tệp .env trong repository tích hợp. Không đưa khóa hoặc mật khẩu thật lên GitHub.

## 7. Môi trường demo độc lập

Thư mục docker giữ cấu hình tham chiếu MinIO để thử riêng luồng S3–HMS–Trino–Superset. Môi trường này không tự động truy cập bucket Ceph hoặc dữ liệu ERA5 thật. Script sinh dữ liệu và SQL synthetic chỉ dùng smoke test, không dùng làm kết quả khoa học.

## 8. Giới hạn

- SST là nhiệt độ mặt biển, không phải vận tốc dòng chảy.
- Các bảng đã đối chiếu chưa có thành phần vận tốc dòng chảy đại dương; không tạo bản đồ vector dòng chảy khi chưa có dữ liệu phù hợp.
- storm_metrics là quỹ đạo tâm bão do thuật toán xử lý tạo ra; best_track là quỹ đạo quan trắc dùng để đối chiếu.
- Chỉ đánh dấu kiểm thử đạt khi đã chạy truy vấn và xác nhận dashboard thực tế.

