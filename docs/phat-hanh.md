# Phát hành

Đưa server lên mạng: `docs/trien-khai.md`. Nội dung và khai báo để nộp cửa hàng: `docs/cua-hang.md`.

## Biến phải đặt lúc build

| Dự án | Biến | Thiếu thì sao |
|---|---|---|
| App (`--dart-define`) | `API_BASE_URL` | gọi vào localhost, app không chạy |
| App (`--dart-define`) | `WEB_URL` | ẩn điều khoản và chính sách bảo mật, cửa hàng từ chối duyệt |
| App (`--dart-define`) | `SUPPORT_EMAIL` | ẩn mục liên hệ ở màn Hỗ trợ |
| Web | `NEXT_PUBLIC_API_URL` | gọi vào localhost |
| Web | `NEXT_PUBLIC_COMPANY_NAME`, `NEXT_PUBLIC_CONTACT_EMAIL` | trang chính sách tự ghi là bản nháp |
| Web | `NEXT_PUBLIC_COMPANY_ADDRESS` | không hiện địa chỉ |
| Web | `NEXT_PUBLIC_FIREBASE_API_KEY`, `_PROJECT_ID`, `_SENDER_ID`, `_APP_ID` | ẩn mục bật thông báo ở Cài đặt |
| Web | `NEXT_PUBLIC_FIREBASE_VAPID_KEY` | dùng khoá Web Push chung của Firebase |

Địa chỉ khai với cửa hàng: `<WEB_URL>/privacy` và `<WEB_URL>/terms`. Nội dung nằm ở `web-app/src/modules/legal/`, cần người rành
luật xem lại trước khi đăng.

## Quản trị viên đầu tiên

Chạy trên máy chủ, mật khẩu nhập từ bàn phím: `dotnet run --project src/DDD.DbMigrator -- admin <email>`. Không có đường tạo
quản trị viên qua mạng; người tiếp theo thêm ở trang "Tài khoản quản trị".

## Firebase

Repo công khai nên khoá Firebase không nằm trong code. App đọc từ `money_app/firebase.json` (git bỏ qua), truyền bằng
`--dart-define-from-file=firebase.json`; giá trị lấy từ `GoogleService-Info.plist` và `google-services.json` tải ở Firebase:

```json
{
  "FIREBASE_PROJECT_ID": "...",
  "FIREBASE_SENDER_ID": "...",
  "FIREBASE_IOS_API_KEY": "...",
  "FIREBASE_IOS_APP_ID": "...",
  "FIREBASE_ANDROID_API_KEY": "...",
  "FIREBASE_ANDROID_APP_ID": "..."
}
```

Bản web lấy giá trị ở mục ứng dụng Web trong Firebase, khi chạy ở máy thì đặt trong `web-app/.env.local` (git bỏ qua). Web chỉ nhận được
thông báo khi chạy trên https hoặc localhost.

Máy chủ gửi thông báo bằng khoá riêng, đặt ở biến môi trường `Firebase__ServiceAccountJson`. iPhone chỉ nhận được push khi app ký bằng tài
khoản Apple Developer trả phí, có bật Push Notifications và đã đưa khoá APNs lên Firebase.

## Khoá ký Android

Tạo một lần, để **ngoài repo** và sao lưu ở ít nhất hai nơi:

```bash
keytool -genkeypair -v -keystore ~/chigon-release.jks -alias release -keyalg RSA -keysize 4096 -validity 10000
```

Ghi `money_app/android/key.properties` (git đã bỏ qua file này):

```properties
storeFile=/đường/dẫn/đầy/đủ/chigon-release.jks
storePassword=...
keyAlias=release
keyPassword=...
```

Rồi build:

```bash
cd money_app
export GRADLE_OPTS="-Dorg.gradle.java.home=$(/usr/libexec/java_home -v 17)"
flutter build appbundle --release --dart-define=API_BASE_URL=... --dart-define=WEB_URL=... --dart-define=SUPPORT_EMAIL=...
```

Thiếu `key.properties` thì bản build vẫn ra nhưng ký bằng khoá thử, Google Play không nhận.
