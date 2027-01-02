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

## 2. Tạo dashboard đã có trong hệ thống tích hợp

Repository era5-cyclone-4d có script scripts/setup_superset.py để tạo kết nối Trino, dataset, chart và dashboard qua REST API. Chạy lệnh make dashboard tại thư mục repository đó sau khi đã khởi động stack BI và đăng ký bảng.

Script hiện tạo dashboard Bão Yagi 9/2024 - khí quyển và đại dương 4D với các KPI, bản đồ quỹ đạo, bản đồ gió mạnh, chuỗi thời gian, heatmap cấu trúc xoáy và biểu đồ thay đổi SST theo phía/khoảng cách. Script có bước truy vấn kiểm tra các dataset; nếu có lỗi, lệnh sẽ báo lỗi thay vì coi dashboard đã sẵn sàng. Ảnh dashboard tham khảo được lưu tại [repository tích hợp](https://github.com/ThinhNgo96/era5-cyclone-4d/blob/main/docs/figures/dashboard.jpg).

**Phần cần hoàn thiện thêm trong dashboard:** bổ sung bản đồ không gian SST từ bảng sst_change, vì biểu đồ SST hiện có trong script tập trung vào mức thay đổi theo phía và khoảng cách. Cách tạo bản đồ SST bằng Deck.gl Scatter được hướng dẫn ở mục 6 bên dưới.

## 3. Các bảng dùng trong dashboard

| Bảng | Nội dung | Biểu đồ phù hợp |
|---|---|---|
| hive.era5.storm_metrics | Quỹ đạo tâm bão và chỉ số theo thời gian | Bản đồ đường đi, chuỗi thời gian gió/áp suất |
| postgres.public.best_track | Quỹ đạo quan trắc | Đường đi đối chiếu |
| hive.era5.extreme_wind | Vị trí, thời điểm và cường độ gió mạnh | Bản đồ điểm gió mạnh |
| hive.era5.sst_change | Mức thay đổi SST theo tọa độ | Bản đồ phân bố vùng biển lạnh đi |
| hive.era5.radial_profile | Cấu trúc xoáy theo bán kính và tầng | Heatmap theo bán kính/tầng |
| hive.era5.pressure_levels | Các biến khí quyển theo tầng | Phân tích bổ sung theo tầng |
| hive.era5.surface | Biến bề mặt ERA5 | Truy vấn bổ sung theo không gian/thời gian |

## 4. Bố cục dashboard hoàn chỉnh

### Nhóm A — Tổng quan và quỹ đạo bão
- KPI sai số vị trí trung vị so với IBTrACS.
- KPI áp suất thấp nhất.
- KPI tốc độ gió mạnh nhất.
- Bản đồ quỹ đạo ERA5 và IBTrACS trên cùng hệ tọa độ.

### Nhóm B — Gió
- Bản đồ điểm từ bảng extreme_wind, dùng lat/lon làm tọa độ.
- Màu hoặc kích thước điểm thể hiện max_wind hoặc gale_hours.
- Biểu đồ chuỗi thời gian max_wind từ storm_metrics.

### Nhóm C — Nhiệt độ mặt biển
- Bản đồ điểm từ bảng sst_change, dùng lat/lon làm tọa độ.
- Màu thể hiện dsst; cần ghi chú rõ đây là thay đổi nhiệt độ mặt biển, không phải dòng chảy.
- Biểu đồ so sánh dsst theo side và khoảng cách dist_km.

### Nhóm D — Cấu trúc xoáy
- Heatmap v_tan theo r_bin và level.
- Heatmap t_anom theo r_bin và level.
- Lọc theo thời điểm bão có khí áp thấp nhất.

## 5. Tạo dataset bằng SQL Lab

Có thể tạo dataset trực tiếp từ bảng hoặc dùng SQL tùy chỉnh trong SQL Lab rồi lưu thành dataset. Các truy vấn nền:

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

## 6. Cấu hình biểu đồ

| Biểu đồ | Loại | Cấu hình chính |
|---|---|---|
| Quỹ đạo bão | Deck.gl Path hoặc Scatter | longitude=lon, latitude=lat, màu=nguon, sắp xếp time |
| Gió mạnh | Deck.gl Scatter | lon, lat; màu/kích thước=max_wind hoặc gale_hours |
| SST thay đổi | Deck.gl Scatter | lon, lat; màu=dsst; chú giải °C |
| Gió theo thời gian | Time-series Line | time; metric MAX(max_wind) |
| Áp suất theo thời gian | Time-series Line | time; metric MIN(msl_hpa) |
| Cấu trúc xoáy | Heatmap | trục X=r_bin, nhóm=level, metric=AVG(v_tan) |
| Lõi nóng | Heatmap | trục X=r_bin, nhóm=level, metric=AVG(t_anom) |

Với bản đồ SST, chọn Deck.gl Scatter, đặt lat/lon làm trường không gian, dsst làm metric hoặc trường màu. Chọn thang màu phân kỳ để thể hiện vùng SST giảm/tăng quanh 0. Không dùng màu hoặc chú giải mang ý nghĩa dòng chảy.

Tên loại biểu đồ và một số trường cấu hình có thể khác nhau theo phiên bản Superset. Nếu không có Deck.gl Path, dùng Scatter có phân biệt nguồn và thời gian; không gọi các điểm quan sát rời rạc là đường đi nếu chưa sắp xếp và nối theo thời gian.

## 7. Bộ lọc đề xuất

- Khoảng thời gian: time hoặc t_pass.
- Tầng áp suất: level.
- Phía đường đi: side.
- Khoảng cách tới đường đi: dist_km.


## 8. Thao tác tạo bản đồ SST và bản đồ gió trong giao diện Superset

### Bản đồ thay đổi nhiệt độ mặt biển

1. Mở SQL Lab, chọn kết nối Trino và chạy truy vấn bản đồ SST ở mục 5.
2. Lưu kết quả thành dataset, đặt tên dễ nhận biết, ví dụ sst_change_map.
3. Vào Charts → + Chart, chọn dataset vừa tạo.
4. Chọn biểu đồ Deck.gl Scatter hoặc loại bản đồ điểm có hỗ trợ tọa độ.
5. Chọn longitude là lon và latitude là lat.
6. Chọn dsst làm metric/trường màu; nếu phiên bản hỗ trợ thang màu phân kỳ, đặt điểm giữa ở 0.
7. Giới hạn dist_km < 400 nếu muốn tập trung khu vực gần đường đi của bão.
8. Đặt tiêu đề “Mức thay đổi nhiệt độ mặt biển sau khi bão đi qua (°C)”.
9. Lưu chart và thêm vào dashboard.

### Bản đồ phân bố gió mạnh

1. Trong SQL Lab, chạy truy vấn bản đồ gió mạnh ở mục 5.
2. Lưu thành dataset extreme_wind_map.
3. Tạo chart Deck.gl Scatter.
4. Chọn lon và lat làm tọa độ.
5. Dùng max_wind làm metric màu hoặc kích thước; có thể dùng gale_hours để thể hiện số giờ gió đạt ngưỡng.
6. Đặt đơn vị tốc độ gió là m/s và số giờ là giờ.
7. Lưu chart và thêm vào dashboard.

### Bản đồ quỹ đạo bão

1. Dùng truy vấn kết hợp storm_metrics với best_track ở mục 5.
2. Lưu dataset và chọn Deck.gl Path nếu phiên bản Superset hỗ trợ đường đi; nếu không, dùng Deck.gl Scatter để hiển thị các vị trí theo thời gian.
3. Phân biệt nguồn ERA5 và IBTrACS bằng màu sắc.
4. Dùng time để sắp xếp các điểm trước khi diễn giải thành quỹ đạo.
5. Ghi rõ đường ERA5 là quỹ đạo do thuật toán xác định, IBTrACS là quỹ đạo quan trắc.

## 9. Lưu ý khoa học và chất lượng

- storm_metrics chứa vị trí tâm bão do thuật toán xử lý xác định; best_track là dữ liệu quan trắc để đối chiếu.
- SST và dsst là nhiệt độ mặt biển/thay đổi nhiệt độ, không phải vận tốc dòng chảy.
- Không tạo bản đồ vector dòng chảy khi chưa có các thành phần vận tốc dòng chảy được cung cấp.
- Kiểm tra đơn vị trước khi đặt nhãn trục. Không tự ý chuyển đổi đơn vị nếu chưa xác nhận cách lưu trong pipeline.
- Nếu dùng dữ liệu demo tổng hợp của repository này, phải ghi rõ đó là dữ liệu SYNTHETIC_DEMO.
