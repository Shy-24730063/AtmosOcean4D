# Báo cáo kỹ thuật — Lớp truy vấn và trực quan hóa AtmosOcean4D

## Tóm tắt

Báo cáo trình bày lớp truy vấn và trực quan hóa cho đề tài phân tích dữ liệu khí quyển – đại dương 4D ERA5. Dữ liệu sau xử lý được lưu dưới dạng Parquet trong Ceph. Hive Metastore quản lý metadata, Trino cung cấp truy vấn SQL trên Ceph và PostgreSQL, còn Apache Superset xây dựng dashboard.

Nội dung được đối chiếu với repository https://github.com/ThinhNgo96/era5-cyclone-4d. Lược đồ dữ liệu sử dụng các bảng Silver/Gold đã được định nghĩa trong pipeline, không dùng bảng tổng hợp giả định làm nguồn chính.

## 1. Bài toán

Dữ liệu ERA5 có cấu trúc nhiều chiều và được xử lý bằng Spark. Lớp phục vụ dữ liệu cần cho phép truy vấn theo thời gian, tọa độ, tầng áp suất và chỉ số bão, đồng thời kết hợp kết quả ERA5 với quỹ đạo quan trắc.

## 2. Kiến trúc

- Ceph RGW lưu Parquet trong bucket era5-lake.
- Hive Metastore lưu metadata bảng và vị trí dữ liệu; PostgreSQL làm backend.
- Trino dùng catalog hive để đọc Parquet và catalog postgres để đọc dữ liệu quan trắc.
- PostgreSQL database observations chứa bảng public.best_track.
- Superset kết nối Trino để tạo dataset, chart và dashboard.

## 3. Hợp đồng dữ liệu

Các bảng chính:
- hive.era5.pressure_levels: time, level, lat, lon, u, v, t, q, z, date.
- hive.era5.surface: time, lat, lon, msl, u10, v10, t2m, sst, date.
- hive.era5.storm_metrics: time, lat, lon, msl_hpa, vort, max_wind, sst_c, sea_fraction, rmax_km, r17_km.
- hive.era5.radial_profile: time, level, r_bin, v_tan, v_rad, wind, t, q, n, t_anom.
- hive.era5.sst_change: lat, lon, dist_km, t_pass, side, sst_before, sst_after, dsst.
- hive.era5.extreme_wind: lat, lon, gale_hours, max_wind, time_of_max, min_msl.
- postgres.public.best_track: time, lat, lon, jma_wind, jma_pres, jtwc_wind, jtwc_pres.

Kiểu dữ liệu, vị trí Parquet và quy ước đơn vị được mô tả trong docs/06_data_contract.md.

## 4. Truy vấn phân tích

Các truy vấn trong sql/ minh họa việc đăng ký bảng, xem quỹ đạo tâm bão, thống kê gió, phân tích cấu trúc xoáy, biểu diễn thay đổi SST và đối chiếu với quỹ đạo quan trắc. Truy vấn liên hợp giữa hai catalog cho phép so sánh vị trí tâm bão ERA5 với IBTrACS theo thời gian.

## 5. Dashboard

Dashboard dự kiến gồm:
- Bản đồ quỹ đạo tâm bão ERA5 và quỹ đạo quan trắc.
- Bản đồ phân bố gió mạnh và số giờ gió đạt ngưỡng.
- Bản đồ thay đổi nhiệt độ mặt biển dsst quanh đường đi.
- Chuỗi thời gian khí áp và tốc độ gió ERA5 so với quan trắc.
- Heatmap gió tiếp tuyến theo bán kính và tầng áp suất.
- Heatmap dị thường nhiệt độ lõi xoáy.
- Các chỉ số tổng hợp về sai số vị trí, gió mạnh nhất và áp suất thấp nhất.

Các biểu đồ chỉ được xem là hoàn thiện khi kết nối dữ liệu thật và truy vấn thành công. Đơn vị hiển thị phải khớp với định nghĩa cột.

## 6. Giới hạn khoa học

SST và sst_change biểu diễn nhiệt độ mặt biển và mức thay đổi nhiệt độ, không phải vận tốc dòng chảy. Các bảng đã đối chiếu chưa có thành phần vận tốc dòng chảy đại dương, vì vậy chưa thể dựng bản đồ vector dòng chảy. storm_metrics là quỹ đạo do thuật toán xử lý ERA5 xác định; best_track là quỹ đạo quan trắc dùng để đối chiếu.

## 7. Triển khai và kiểm thử

Repository tích hợp đã cung cấp Docker Compose cho Ceph, Spark, PostgreSQL, Hive Metastore, Trino và Superset. Các lệnh phục vụ lớp BI gồm make up-bi, make tables, make queries và make dashboard, chạy từ thư mục repository tích hợp sau khi dữ liệu đã được chuẩn bị.

Trạng thái kiểm thử trên môi trường thực tế được ghi trong reports/validation-results.md. Không đánh dấu đạt nếu chưa có log, kết quả SQL hoặc ảnh chụp.

## Kết luận

Trino, Hive Metastore và Superset tạo thành lớp truy vấn và trực quan hóa cho các bảng Parquet ERA5 đã xử lý. Việc sử dụng đúng schema era5 và bảng quan trắc best_track giúp truy vấn, đối chiếu và trình bày kết quả nhất quán với pipeline dữ liệu.

## Tài liệu tham khảo

- https://github.com/ThinhNgo96/era5-cyclone-4d
- https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/sql/01_tables.sql
- https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/sql/02_analysis.sql
- https://trino.io/docs/current/connector/hive.html
- https://trino.io/docs/current/connector/postgresql.html
- https://superset.apache.org/user-docs/databases/
