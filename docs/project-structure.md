# Cấu trúc dự án ConnectChat

Thư mục workspace hiện tại là thư mục gốc của dự án. Cây bên dưới tập trung vào mã nguồn và cấu hình của ConnectChat. Flutter cũng tạo các thư mục nền tảng `android/`, `ios/`, `web/` và `windows/`.

```text
<thư mục gốc>/
├── connectchat_flutter/
│   ├── lib/
│   │   ├── app/
│   │   │   ├── app.dart
│   │   │   ├── router.dart
│   │   │   └── theme.dart
│   │   ├── core/
│   │   │   ├── constants/
│   │   │   ├── errors/
│   │   │   ├── network/
│   │   │   ├── database/
│   │   │   ├── security/
│   │   │   ├── notification/
│   │   │   ├── utils/
│   │   │   └── widgets/
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   ├── conversation/
│   │   │   ├── chat/
│   │   │   │   ├── presentation/
│   │   │   │   │   ├── screens/
│   │   │   │   │   │   └── chat_screen.dart
│   │   │   │   │   ├── widgets/
│   │   │   │   │   ├── providers/
│   │   │   │   │   └── states/
│   │   │   │   ├── domain/
│   │   │   │   │   ├── entities/
│   │   │   │   │   ├── repositories/
│   │   │   │   │   └── usecases/
│   │   │   │   └── data/
│   │   │   │       ├── datasources/
│   │   │   │       ├── models/
│   │   │   │       ├── mappers/
│   │   │   │       └── repositories/
│   │   │   ├── group/
│   │   │   ├── profile/
│   │   │   ├── search/
│   │   │   └── settings/
│   │   └── main.dart
│   ├── test/
│   │   └── widget_test.dart
│   ├── integration_test/
│   └── pubspec.yaml
├── connectchat_server/
│   ├── bin/
│   │   └── server.dart
│   ├── lib/
│   │   └── src/
│   │       ├── auth/
│   │       ├── user/
│   │       ├── conversation/
│   │       ├── message/
│   │       ├── presence/
│   │       ├── storage/
│   │       ├── notification/
│   │       └── generated/
│   ├── migrations/
│   ├── test/
│   └── pubspec.yaml
├── connectchat_client/
│   ├── lib/
│   │   ├── connectchat_client.dart
│   │   └── src/
│   │       └── protocol/
│   └── pubspec.yaml
├── infrastructure/
│   ├── docker-compose.yml
│   └── nginx.conf
├── docs/
│   ├── architecture/
│   ├── database/
│   ├── api/
│   └── project-structure.md
└── README.md
```

## Vai trò các phần

- `connectchat_flutter` chứa giao diện. `app/` quản lý định tuyến và giao diện chung, còn `core/` dành cho mã dùng chung giữa các tính năng.
- Trong `features/chat`, `presentation` dành cho màn hình và trạng thái, `domain` dành cho nghiệp vụ và giao diện kho dữ liệu, còn `data` dành cho nguồn dữ liệu và triển khai kho dữ liệu.
- `connectchat_server` chứa điểm khởi chạy HTTP và các thư mục cho từng mô-đun máy chủ. `connectchat_client` là gói Dart dành cho giao thức giữa ứng dụng và máy chủ.
- Các thư mục dự kiến phát triển tiếp có tệp `.gitkeep` để Git giữ lại cấu trúc.

## Chạy thử

Chạy Flutter trên thiết bị đã cấu hình. Các lệnh sau bắt đầu từ thư mục gốc.

```powershell
cd connectchat_flutter
flutter pub get
flutter run
```

Chạy máy chủ Dart trong một terminal khác, từ thư mục gốc.

```powershell
dart connectchat_server/bin/server.dart
```

Gọi `GET http://localhost:8080/health` để kiểm tra máy chủ. Kết quả là `{"status":"ok"}`. Cổng HTTP mặc định là `8080` và có thể đặt qua biến môi trường `PORT`.

Để chạy máy chủ qua Nginx bằng Docker Compose, chạy lệnh sau từ thư mục gốc. Endpoint kiểm tra qua Nginx là `http://localhost:8081/health`.

```powershell
docker compose -f infrastructure/docker-compose.yml up
```

Khung hiện có màn hình mở đầu và endpoint kiểm tra máy chủ. Đăng nhập, gửi nhận tin nhắn thời gian thực và lưu trữ dữ liệu vẫn cần triển khai.
