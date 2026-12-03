# Kiến trúc ConnectChat

Flutter hiển thị dữ liệu từ SQLite. Serverpod lưu lịch sử chung trong PostgreSQL và phát sự kiện qua WebSocket. Redis chuyển tiếp sự kiện giữa các tiến trình Serverpod. Nginx chuyển cả HTTP lẫn WebSocket về cùng cổng API trong cấu hình phát triển.

![Kiến trúc tổng thể](../images/system-architecture.svg)

## Clean Architecture, MVVM và Riverpod

| Lớp | Mã nguồn | Trách nhiệm |
| --- | --- | --- |
| Presentation | `features/chat/presentation` | ChatScreen, trạng thái đồng bộ và ViewModel. Riverpod cấp phụ thuộc và theo dõi Stream. |
| Domain | `features/chat/domain` | Entity bất biến bằng Freezed và interface ChatRepository. |
| Data | `features/chat/data` | Ánh xạ giao thức, truy vấn Drift, outbox và đồng bộ. |
| Server | `connectchat_server/lib/src/message` | Endpoint định kiểu, validation, PostgreSQL và phát sự kiện. |

![Clean Architecture và Riverpod](../images/Clean%20Architecture%20%2B%20Riverpod.svg)

![Lớp Data](../images/Data%20Layer.svg)

## Luồng một chiều

1. Người dùng bấm gửi. ViewModel yêu cầu repository lưu bản ghi có UUID và `serverId = null`.
2. Drift phát lại kết quả truy vấn. Riverpod cập nhật danh sách và chỉ báo tin đang chờ đồng bộ.
3. Repository gửi outbox qua HTTP. Serverpod ghi PostgreSQL trong transaction, trả bản ghi có ID và phát sự kiện cho các client.
4. Client đã nhận xác nhận hoặc sự kiện sẽ cập nhật Drift. Giao diện chỉ đọc Stream của Drift.

![Luồng dữ liệu một chiều](../images/Unidirectional%20Data%20Flow.svg)

## Real-time và đồng bộ ngoại tuyến

Endpoint `watch` truyền đối tượng `ChatMessage` do Serverpod sinh qua WebSocket. Client dùng sự kiện để kích hoạt tải lịch sử từ checkpoint, đồng thời thử đồng bộ định kỳ 5 giây để bù các sự kiện bị bỏ lỡ lúc mất kết nối.

`history(afterId)` trả tối đa 100 bản ghi, theo thứ tự ID tăng dần. Server tuần tự hóa việc ghi trong transaction để ID phản ánh thứ tự commit. Client ghi cả trang và checkpoint trong cùng transaction SQLite. Chỉ lịch sử đã đọc mới được phép đẩy checkpoint tiến lên.

PostgreSQL dùng unique index trên UUID do client sinh. Retry sau khi mất phản hồi nhận lại bản ghi cũ. Drift cũng dùng UUID làm khóa chính để xác nhận gửi và tải lịch sử cùng cập nhật một hàng. Outbox vẫn còn sau khi đóng ứng dụng.

![Nhắn tin thời gian thực](../images/Real-time%20Messaging.png)

![Đồng bộ ngoại tuyến](../images/Offline-first%20Synchronization.png)

## Stack và phạm vi

| Thành phần | Tích hợp hiện tại | Mở rộng dự kiến |
| --- | --- | --- |
| Flutter | Dart, Material 3, Riverpod cho state và DI, GoRouter, Clean + MVVM/UDF | Profile, nhóm, tìm kiếm và cài đặt |
| Giao tiếp | HTTP và WebSocket định kiểu qua Serverpod Client, Future và Stream | Dio cho API HTTP bên ngoài, web_socket_channel cho WebSocket ngoài giao thức Serverpod |
| Dữ liệu | Drift/SQLite, truy vấn phản ứng, Freezed và json_serializable, PostgreSQL | Phân trang giao diện và xử lý tải lớn |
| Nền tảng | Flutter SDK, worker Drift cho Web và nền tảng SQLite native | Workmanager cho đồng bộ nền, Flutter Secure Storage cho token, cached_network_image cho ảnh đại diện |
| Hạ tầng | Docker Compose, Nginx, Redis, cấu hình MinIO tùy chọn, GitHub Actions | Upload MinIO/S3, Firebase Messaging và credentials Firebase |
| Kiểm thử | flutter_test, mocktail và integration_test | Luồng có đăng nhập, thông báo đẩy và tệp đính kèm |

Bản hiện tại dành cho phòng demo cục bộ với tên hiển thị tự nhập. Các phòng riêng cần xác thực và kiểm tra quyền thành viên trên từng endpoint trước khi triển khai công khai.

Tham khảo [Serverpod Streaming](https://docs.serverpod.dev/concepts/endpoints-and-apis/streaming) và [Drift trên Web](https://drift.simonbinder.eu/platforms/web/).
