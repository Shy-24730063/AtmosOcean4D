# 6. Hợp đồng dữ liệu và đăng ký bảng

## Nguồn dữ liệu

Hợp đồng được đối chiếu từ sql/01_tables.sql trong repository https://github.com/ThinhNgo96/era5-cyclone-4d. Bucket là era5-lake; catalog Trino là hive; schema là era5. Không sử dụng bảng giả định climate_analytics.storm_observations làm schema chính.

## Bảng Silver

### hive.era5.pressure_levels

Vị trí s3://era5-lake/silver/pressure_levels; Parquet; phân vùng theo date.

| Cột | Kiểu Trino | Ý nghĩa |
|---|---|---|
| time | timestamp(3) | Thời điểm UTC |
| level | integer | Tầng áp suất hPa |
| lat, lon | double | Tọa độ |
| u, v | real | Thành phần gió theo tầng |
| t | real | Nhiệt độ theo tầng |
| q | real | Độ ẩm riêng |
| z | real | Địa thế vị |
| date | varchar | Khóa phân vùng |

### hive.era5.surface

Vị trí s3://era5-lake/silver/surface; Parquet; phân vùng theo date.

| Cột | Kiểu Trino | Ý nghĩa |
|---|---|---|
| time | timestamp(3) | Thời điểm UTC |
| lat, lon | double | Tọa độ |
| msl | real | Áp suất mực nước biển |
| u10, v10 | real | Thành phần gió 10 m |
| t2m | real | Nhiệt độ không khí 2 m |
| sst | real | Nhiệt độ mặt biển |
| date | varchar | Khóa phân vùng |

## Bảng Gold

| Bảng | Các cột | Ý nghĩa |
|---|---|---|
| storm_metrics | time, lat, lon, msl_hpa, vort, max_wind, sst_c, sea_fraction, rmax_km, r17_km | Quỹ đạo tâm bão và chỉ số cường độ |
| radial_profile | time, level, r_bin, v_tan, v_rad, wind, t, q, n, t_anom | Cấu trúc xoáy theo bán kính và tầng |
| sst_change | lat, lon, dist_km, t_pass, side, sst_before, sst_after, dsst | Thay đổi SST quanh đường đi |
| extreme_wind | lat, lon, gale_hours, max_wind, time_of_max, min_msl | Gió mạnh theo ô lưới |

Kiểu dữ liệu chính xác được khai báo trong sql/01_tables.sql của repository xử lý. Hai bảng Silver có cột phân vùng date; các bảng Gold hiện được khai báo không phân vùng.

## Bảng quan trắc

postgres.public.best_track trong PostgreSQL database observations:

| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| time | timestamp | Thời điểm quan trắc, khóa chính |
| lat, lon | double precision | Tọa độ tâm bão |
| jma_wind, jma_pres | double precision | Gió m/s và áp suất hPa từ JMA |
| jtwc_wind, jtwc_pres | double precision | Gió m/s và áp suất hPa từ JTWC |

## Đăng ký bảng

SQL tạo schema và bảng tham chiếu nằm trong sql/01_register_task2_tables.sql. Trong stack tích hợp, lệnh tạo bảng gốc hiện nằm tại sql/01_tables.sql của repository xử lý. Chỉ đăng ký khi bucket/prefix đã tồn tại và Parquet có đúng schema. Sau khi tạo bảng Silver cần đồng bộ metadata phân vùng date.

## Đơn vị và diễn giải

- lat/lon: độ thập phân.
- max_wind, u10, v10, v_tan, v_rad: m/s theo ý nghĩa cột.
- msl_hpa, jma_pres, jtwc_pres: hPa.
- sst_c: °C theo tên cột Gold.
- sst ở bảng Silver là biến gốc; xác nhận quy đổi đơn vị trong pipeline trước khi hiển thị.
- dsst: mức thay đổi SST; báo cáo xử lý diễn giải theo °C.
- side: phía trái/phải theo hướng di chuyển của bão, theo quy ước thuật toán.

## Giới hạn

Các bảng hiện tại không cung cấp thành phần vận tốc dòng chảy đại dương. SST không phải vận tốc hoặc hướng dòng chảy. Không tạo bản đồ vector dòng chảy nếu chưa có dữ liệu thành phần dòng chảy được bổ sung.
