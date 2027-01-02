# Hướng dẫn xây dựng dashboard Superset

## 1. Kết nối Superset với Trino

Trong stack tích hợp, mở Superset tại http://127.0.0.1:8088. Tài khoản được tạo từ tệp .env của repository era5-cyclone-4d.

Trong Superset:
1. Mở Settings → Data → Database Connections.
2. Chọn + DATABASE.
3. Chọn Trino hoặc nhập URI SQLAlchemy.
4. Dùng URI nội bộ Docker:

~~~text
trino://superset@trino:8080/hive/era5
~~~

5. Nhấn Test Connection rồi lưu.
6. Mở SQL Lab, chạy SELECT 1.

Không thay hostname trino bằng localhost trong URI được nhập từ bên trong container Superset. Hostname trino là tên dịch vụ trong mạng Docker tích hợp.

## 2. Các bảng dùng trong dashboard

| Bảng | Nội dung | Biểu đồ phù hợp |
|---|---|---|
| hive.era5.storm_metrics | Quỹ đạo tâm bão và chỉ số theo thời gian | Bản đồ đường đi, chuỗi thời gian gió/áp suất |
| postgres.public.best_track | Quỹ đạo quan trắc | Đường đi đối chiếu |
| hive.era5.extreme_wind | Vị trí, thời điểm và cường độ gió mạnh | Bản đồ điểm gió mạnh |
| hive.era5.sst_change | Mức thay đổi SST theo tọa độ | Bản đồ phân bố vùng biển lạnh đi |
| hive.era5.radial_profile | Cấu trúc xoáy theo bán kính và tầng | Heatmap theo bán kính/tầng |
| hive.era5.pressure_levels | Các biến khí quyển theo tầng | Phân tích bổ sung theo tầng |
| hive.era5.surface | Biến bề mặt ERA5 | Truy vấn bổ sung theo không gian/thời gian |

## 3. Bố cục dashboard đề xuất

### Nhóm A — Tổng quan và quỹ đạo bão
- KPI sai số vị trí trung vị so với IBTrACS.
- KPI áp suất thấp nhất.
- KPI tốc độ gió mạnh nhất.
- Bản đồ quỹ đạo ERA5 và IBTrACS trên cùng hệ tọa độ.

### Nhóm B — Gió
- Bản đồ điểm từ bảng extreme_wind, dùng lat/lon làm tọa độ.
- Kích thước hoặc màu điểm thể hiện max_wind hoặc gale_hours.
- Biểu đồ chuỗi thời gian max_wind từ storm_metrics.

### Nhóm C — Nhiệt độ mặt biển
- Bản đồ từ bảng sst_change, dùng lat/lon làm tọa độ.
- Màu thể hiện dsst; cần ghi chú rõ đây là thay đổi nhiệt độ mặt biển, không phải dòng chảy.
- Biểu đồ so sánh dsst theo side và khoảng cách dist_km.

### Nhóm D — Cấu trúc xoáy
- Heatmap v_tan theo r_bin và level.
- Heatmap t_anom theo r_bin và level.
- Lọc theo thời điểm bão có khí áp thấp nhất.

## 4. Tạo dataset

Có thể tạo dataset trực tiếp từ bảng hoặc dùng SQL tùy chỉnh trong SQL Lab rồi lưu thành dataset. Một số truy vấn nền:

### Quỹ đạo kết hợp ERA5 và quan trắc

~~~sql
SELECT 'ERA5 (tự dò)' AS nguon, time, lat, lon, max_wind AS toc_do_gio
FROM hive.era5.storm_metrics
UNION ALL
SELECT 'IBTrACS (quan trắc)' AS nguon, time, lat, lon,
       COALESCE(jma_wind, jtwc_wind) AS toc_do_gio
FROM postgres.public.best_track
~~~

### Bản đồ gió mạnh

~~~sql
SELECT lat, lon, gale_hours, max_wind, time_of_max
FROM hive.era5.extreme_wind
~~~

### Bản đồ thay đổi nhiệt độ mặt biển

~~~sql
SELECT lat, lon, dsst, dist_km, side, t_pass
FROM hive.era5.sst_change
WHERE dist_km < 400
~~~

### Cấu trúc xoáy tại thời điểm áp suất thấp nhất

~~~sql
WITH peak AS (
  SELECT MIN_BY(time, msl_hpa) AS time
  FROM hive.era5.storm_metrics
)
SELECT r.time, r.level, r.r_bin, r.v_tan, r.v_rad, r.t_anom
FROM hive.era5.radial_profile r
JOIN peak p ON r.time = p.time
~~~

## 5. Cấu hình biểu đồ

| Biểu đồ | Loại | Cấu hình chính |
|---|---|---|
| Quỹ đạo bão | Deck.gl Path hoặc Scatter | longitude=lon, latitude=lat, màu=nguon, sắp xếp time |
| Gió mạnh | Deck.gl Scatter | lon, lat; màu/kích thước=max_wind hoặc gale_hours |
| SST thay đổi | Deck.gl Scatter | lon, lat; màu=dsst; chú giải °C |
| Gió theo thời gian | Time-series Line | time; metric MAX(max_wind) |
| Áp suất theo thời gian | Time-series Line | time; metric MIN(msl_hpa) |
| Cấu trúc xoáy | Heatmap | trục X=r_bin, nhóm=level, metric=AVG(v_tan) |
| Lõi nóng | Heatmap | trục X=r_bin, nhóm=level, metric=AVG(t_anom) |

Tên loại biểu đồ và một số trường cấu hình có thể khác nhau theo phiên bản Superset. Nếu không có Deck.gl Path, dùng Scatter có phân biệt nguồn và thời gian; không được gọi các điểm quan sát rời rạc là đường đi nếu chưa sắp xếp và nối theo thời gian.

## 6. Bộ lọc đề xuất

- Khoảng thời gian: time hoặc t_pass.
- Tầng áp suất: level.
- Phía đường đi: side.
- Khoảng cách tới đường đi: dist_km.

## 7. Lưu ý khoa học và chất lượng

- storm_metrics chứa vị trí tâm bão do thuật toán xử lý xác định; best_track là dữ liệu quan trắc để đối chiếu.
- SST và dsst là nhiệt độ mặt biển/thay đổi nhiệt độ, không phải vận tốc dòng chảy.
- Không tạo bản đồ vector dòng chảy khi chưa có các thành phần vận tốc dòng chảy được cung cấp.
- Kiểm tra đơn vị trước khi đặt nhãn trục. Không tự ý chuyển đổi đơn vị nếu chưa xác nhận cách lưu trong pipeline.
- Nếu dùng dữ liệu demo tổng hợp của repository này, phải ghi rõ đó là dữ liệu SYNTHETIC_DEMO.
