# 9. Kiểm tra demo tổng hợp (tùy chọn)

## Mục đích

Quy trình này chỉ kiểm tra kỹ thuật tải Parquet lên MinIO và đọc qua Trino/Hive Metastore trong môi trường độc lập. Đây không phải quy trình tích hợp dữ liệu ERA5 và không tạo kết quả khoa học.

## Khi nào sử dụng?

Chỉ dùng khi muốn kiểm tra cấu hình riêng của repository này mà chưa kết nối Ceph và các bảng ERA5 thật. Khi tích hợp, ưu tiên truy vấn hive.era5.* và postgres.public.best_track.

## Quy trình

1. Cài thư viện trong scripts/requirements.txt.
2. Chạy scripts/generate_sample_data.py để tạo dữ liệu tổng hợp.
3. Khởi động môi trường độc lập trong docker/.
4. Tải Parquet lên MinIO bằng scripts/upload_sample_to_s3.py.
5. Chạy sql/06_register_synthetic_demo.sql trên Trino.
6. Kiểm tra bảng hive.climate_analytics.storm_observations.

## Cảnh báo

Dữ liệu demo có nguồn SYNTHETIC_DEMO. Không gộp vào schema era5, không dùng làm dữ liệu đầu vào dashboard nghiên cứu và không trình bày như số liệu ERA5.
