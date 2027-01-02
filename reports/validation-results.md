# Kết quả kiểm chứng

> Trạng thái tại thời điểm cập nhật tài liệu: **NOT RUN trên môi trường tích hợp của người dùng**. Không đánh dấu PASS nếu chưa chạy và lưu bằng chứng.

| Mã | Kiểm tra | Kết quả | Bằng chứng |
|---|---|---|---|
| V-01 | Dịch vụ BI khởi động | NOT RUN | |
| V-02 | Trino phản hồi tại cổng 8081 | NOT RUN | |
| V-03 | Catalog hive và postgres | NOT RUN | |
| V-04 | Schema hive.era5 | NOT RUN | |
| V-05 | Đọc hai bảng Silver | NOT RUN | |
| V-06 | Đọc bốn bảng Gold | NOT RUN | |
| V-07 | Đọc postgres.public.best_track | NOT RUN | |
| V-08 | JOIN và tính sai số quỹ đạo | NOT RUN | |
| V-09 | Superset kết nối Trino | NOT RUN | |
| V-10 | Dashboard hiển thị đầy đủ chart | NOT RUN | |

## Kiểm tra tĩnh

Repository có GitHub Actions workflow kiểm tra cú pháp Python trong scripts và kiểm tra cấu hình Docker Compose. Đây chỉ là kiểm tra tĩnh; không tương đương với build image, khởi chạy container, đọc Parquet từ Ceph, chạy SQL hay render dashboard.

Sau khi chạy thực tế, cập nhật ngày giờ, môi trường, kết quả và đường dẫn ảnh/log tương ứng ở bảng trên.

## Vấn đề và cách khắc phục

Ghi lại chính xác thông báo lỗi, dịch vụ liên quan, nguyên nhân và thay đổi đã thực hiện. Không ghi kết quả dự đoán như kết quả kiểm thử.
