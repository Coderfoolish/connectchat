# Chạy dự án ConnectChat

## Yêu cầu

- Flutter 3.50 với Dart 3.14.
- Docker đang chạy với Docker Compose.
- Thiết bị Flutter đã cấu hình, chẳng hạn Windows hoặc Android Emulator. Bản Windows dùng plugin native nên cần Windows Developer Mode để Flutter tạo symlink.

Mọi lệnh trong tài liệu bắt đầu từ thư mục gốc dự án, trừ khi có lệnh `cd`.

## Khởi động máy chủ

```powershell
docker compose -f infrastructure/docker-compose.yml up --build
```

Compose khởi động PostgreSQL, Redis, Serverpod và Nginx. Serverpod áp dụng migration khi khởi động. API và WebSocket dùng chung địa chỉ `http://localhost:8080/` trên máy phát triển. Cấu hình dùng mật khẩu mẫu và chỉ mở cổng Nginx trên loopback.

Dùng thêm `--profile storage` trước `up` để khởi động MinIO cho phát triển tính năng đính kèm.

Kiểm tra máy chủ đã sẵn sàng bằng `curl.exe -fsS http://localhost:8080/readyz`.

## Khởi động Flutter

```powershell
cd connectchat_flutter
flutter pub get
flutter run -d windows
```

Với Android Emulator, dùng `flutter run --dart-define=CONNECTCHAT_SERVER_URL=http://10.0.2.2:8080/`. Với Web, lấy `sqlite3.wasm` và worker tương thích với phiên bản Drift trong `pubspec.lock` từ [Drift Releases](https://github.com/simolus3/drift/releases), đặt trong `connectchat_flutter/web/` với tên `sqlite3.wasm` và `drift_worker.dart.js`, rồi chạy `flutter run -d chrome`.

Nhập tên hiển thị và gửi tin. Tin xuất hiện từ SQLite ngay khi lưu. Dừng kết nối máy chủ và gửi một tin nữa để kiểm tra trạng thái chờ. Khi máy chủ hoạt động trở lại, ứng dụng gửi lại outbox và kéo lịch sử mới.

## Kiểm thử và sinh mã

```powershell
cd connectchat_flutter
flutter analyze
flutter test
flutter test integration_test/offline_chat_test.dart -d flutter-tester
dart run build_runner build
```

Khi sửa model `.spy.yaml` hoặc endpoint, cài CLI cùng phiên bản rồi chạy từ `connectchat_server`.

```powershell
dart pub global activate serverpod_cli 4.1.2
dart pub get
dart pub global run serverpod_cli:serverpod generate
dart pub global run serverpod_cli:serverpod create-migration
dart analyze
```

Lệnh tạo migration chỉ cần khi schema PostgreSQL thay đổi. Đưa mã sinh và migration vào cùng thay đổi với model.

## Cấu trúc mã nguồn

```text
connectchat/
├── connectchat_flutter/
│   ├── lib/
│   │   ├── app/
│   │   ├── core/database/
│   │   └── features/chat/
│   │       ├── presentation/
│   │       ├── domain/
│   │       └── data/
│   ├── test/
│   └── integration_test/
├── connectchat_server/
│   ├── bin/server.dart
│   ├── config/
│   ├── lib/src/message/
│   ├── lib/src/generated/
│   └── migrations/
├── connectchat_client/lib/src/protocol/
├── infrastructure/
├── .github/workflows/
└── docs/
    ├── architecture/
    ├── images/
    └── project-structure.md
```

Các thư mục tính năng còn lại giữ cấu trúc đã tạo trước đó. Xem [kiến trúc và sơ đồ đồng bộ](architecture/connectchat.md) để biết trách nhiệm từng tầng và phạm vi hiện tại.
