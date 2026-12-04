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

Chọn **Tạo tài khoản**, nhập email và lấy mã xác minh trong log phát triển bằng `docker compose -f infrastructure/docker-compose.yml logs server`. Nhập mã, đặt mật khẩu và chọn username duy nhất. Dùng email và mật khẩu để đăng nhập lại. Khi mở lại ứng dụng, Serverpod kiểm tra phiên đã lưu trước khi mở phòng chat.

Sau khi đăng nhập, gửi một tin nhắn khi mất kết nối để kiểm tra trạng thái chờ. Khi kết nối trở lại, ứng dụng gửi lại hàng đợi của tài khoản và tải lịch sử mới. Dữ liệu SQLite từ bản chat ẩn danh vẫn nằm trong tệp cũ. Mỗi tài khoản có tệp SQLite riêng và tải lại lịch sử đã đồng bộ từ máy chủ.

Ở staging và production, cấu hình dịch vụ gửi email của Serverpod Cloud hoặc tích hợp dịch vụ email riêng. Đặt giá trị riêng cho `emailSecretHashPepper`, `jwtRefreshTokenHashPepper` và `jwtHmacSha512PrivateKey` trong cấu hình bí mật của môi trường.

## Kiểm thử và sinh mã

### Đăng nhập Google trên Android

Tạo hai OAuth client trong cùng một dự án Google Cloud. Client Android dùng package `com.example.connectchat_flutter` và SHA‑1 của chứng chỉ ký APK. Client loại Web application dùng cho Serverpod. Đặt nội dung JSON tải từ client Web vào biến môi trường `SERVERPOD_PASSWORD_googleClientSecret` trên máy chạy Docker Compose, rồi khởi động lại dịch vụ server.

Ứng dụng dùng Web Client ID đã cấu hình làm `serverClientId` mặc định. Khi dùng OAuth client Web khác, truyền `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>` khi build. ID này phải trùng với `client_id` trong JSON phía máy chủ.

Nếu lưu biến môi trường trong tệp cục bộ `infrastructure/.google-oauth.env`, dùng `docker compose --env-file infrastructure/.google-oauth.env -f infrastructure/docker-compose.yml up --build -d`. Git bỏ qua tệp này để giữ client secret ngoài repository.

Từ thư mục `connectchat_flutter`, build APK debug cho Android Emulator bằng `flutter build apk --debug --dart-define=CONNECTCHAT_SERVER_URL=http://10.0.2.2:8080/`. Khi đăng nhập bằng Google lần đầu, ứng dụng yêu cầu chọn username trước khi vào phòng chat.

### Lệnh kiểm thử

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
