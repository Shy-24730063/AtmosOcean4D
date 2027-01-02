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

## 5. Thiết kế dashboard

Dashboard Superset cần thể hiện các nhóm nội dung:

- **Bản đồ quỹ đạo bão:** so sánh đường đi tâm bão ERA5 với quỹ đạo quan trắc IBTrACS.
- **Bản đồ gió mạnh:** hiển thị các vị trí có gió mạnh, dùng max_wind và gale_hours.
- **Bản đồ nhiệt độ mặt biển:** hiển thị phân bố dsst trong bảng sst_change theo lat/lon.
- **Biểu đồ thời gian:** diễn biến max_wind và msl_hpa theo time, có thể đối chiếu với JMA.
- **Cấu trúc xoáy:** heatmap v_tan và t_anom theo r_bin và level.
- **Chỉ số tổng hợp:** sai số vị trí, gió mạnh nhất và áp suất thấp nhất.

Repository xử lý hiện có script setup_superset.py để tạo dashboard qua REST API. Hướng dẫn mở rộng biểu đồ bản đồ SST được trình bày trong dashboard/README.md.

## 6. Kết quả tham chiếu từ báo cáo xử lý

Các số liệu dưới đây được trích từ tài liệu kết quả xử lý ERA5, dùng làm giá trị tham chiếu để đối chiếu khi truy vấn và trình bày dashboard. Đây không phải bằng chứng rằng lớp truy vấn trong repository này đã được chạy lại thành công.

| Chỉ tiêu | Giá trị được báo cáo |
|---|---|
| Số dòng ERA5 đã chuyển sang Parquet | Khoảng 26,5 triệu dòng |
| Độ dài quỹ đạo bão Yagi do thuật toán xác định | 180 giờ |
| Sai số vị trí trung vị so với IBTrACS | 26,5 km |
| Gió 10 m cực đại trong phạm vi phân tích | 28,2 m/s |
| Gió tiếp tuyến cực đại trong cấu trúc xoáy | 36,9 m/s tại 925 hPa |
| SST giảm trung bình trong phạm vi 100 km quanh đường đi | 0,9 °C |
| SST giảm lúc bão mạnh nhất, bên phải / bên trái | 1,39 °C / 1,07 °C |

Các giá trị cần được đọc cùng điều kiện không gian, thời gian và phương pháp trong báo cáo xử lý gốc. ERA5 có độ phân giải lưới hữu hạn và có thể đánh giá thấp sức gió cực đại so với quan trắc.

## 7. Giới hạn khoa học

SST và sst_change biểu diễn nhiệt độ mặt biển và mức thay đổi nhiệt độ, không phải vận tốc dòng chảy. Các bảng đã đối chiếu chưa có thành phần vận tốc dòng chảy đại dương, vì vậy chưa thể dựng bản đồ vector dòng chảy. storm_metrics là quỹ đạo do thuật toán xử lý ERA5 xác định; best_track là quỹ đạo quan trắc dùng để đối chiếu.

## 8. Triển khai và kiểm thử

Repository tích hợp đã cung cấp Docker Compose cho Ceph, Spark, PostgreSQL, Hive Metastore, Trino và Superset. Các lệnh phục vụ lớp BI gồm make up-bi, make tables, make queries và make dashboard, chạy từ thư mục repository tích hợp sau khi dữ liệu đã được chuẩn bị.

Trạng thái kiểm thử trên môi trường thực tế được ghi trong reports/validation-results.md. Không đánh dấu đạt nếu chưa có log, kết quả SQL hoặc ảnh chụp.

## Kết luận

Trino, Hive Metastore và Superset tạo thành lớp truy vấn và trực quan hóa cho các bảng Parquet ERA5 đã xử lý. Việc sử dụng đúng schema era5 và bảng quan trắc best_track giúp truy vấn, đối chiếu và trình bày kết quả nhất quán với pipeline dữ liệu.

## Tài liệu tham khảo

- https://github.com/ThinhNgo96/era5-cyclone-4d
- https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/docs/BAO_CAO.md
- https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/sql/01_tables.sql
- https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/sql/02_analysis.sql
- https://trino.io/docs/current/connector/hive.html
- https://trino.io/docs/current/connector/postgresql.html
- https://superset.apache.org/user-docs/databases/
