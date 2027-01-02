# SupperApp API

.NET 11 Web API theo cấu trúc DDD. Solution: `SupperApp.slnx`.

## Cấu hình

### Development (mặc định khi chạy local)

`appsettings.Development.json` đã có sẵn giá trị chạy được ngay sau khi clone:
connection string tới Postgres localhost và một JWT secret **chỉ dùng cho dev**.
Không cần cấu hình gì thêm.

Yêu cầu: một Postgres chạy ở `localhost:5432`, database `supperapp`,
user `postgres` / password `Password123!`. Muốn dùng thông tin khác thì đè bằng
User Secrets (không đụng vào file trong repo):

```bash
cd src/DDD.HttpApi.Host
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Host=...;Database=...;Username=...;Password=..."
```

> Giá trị trong `appsettings.Development.json` là credential dev thuần tuý, chỉ trỏ
> vào localhost. Tuyệt đối không dùng lại cho staging/production.

### Email (Mailpit khi chạy local)

Quên mật khẩu, mã xác minh email và lời mời dùng chung ví gửi mail qua SMTP. Ở Development, cấu hình sẵn trỏ vào
**Mailpit** — mail bị giữ lại trong hộp thư ảo, không đi ra internet.

```bash
docker run -d --name mailpit -p 1026:1025 -p 8026:8025 axllent/mailpit
```

- SMTP: `localhost:1026` &nbsp;·&nbsp; Giao diện đọc mail: <http://localhost:8026>
- Cổng trong `appsettings.Development.json` đang đặt là **1026/8026** cho khớp
  container sẵn có trên máy dev. Mailpit mặc định là 1025/8025 — nếu bạn chạy
  container mới theo mặc định thì sửa lại `Email:SmtpPort`.
- Mailpit mặc định **không yêu cầu đăng nhập**, nên `Email:Username`/`Email:Password`
  để trống. Nếu instance của bạn bật `MP_SMTP_AUTH`, đặt thêm:

```bash
cd src/DDD.HttpApi.Host
dotnet user-secrets set "Email:Username" "<user>"
dotnet user-secrets set "Email:Password" "<pass>"
```

Nội dung thư nằm ở `src/DDD.Infrastructure/Emails/EmailTemplates.cs`, khung chung ở `EmailLayout.cs`. Chữ do
người dùng tự gõ (tên, tên ví) phải qua `Encode`/`Unlinked` trước khi đưa vào thư.

Link đặt lại mật khẩu của quản trị viên trỏ tới `JWT:ResetPasswordUrl` (web-admin, `:3000`), của khách hàng trỏ tới
`JWT:CustomerResetPasswordUrl` (web-app, `:3001`).

### Staging / Production

`appsettings.json` **không chứa** secret nào. Các khoá dưới đây phải nạp qua biến
môi trường, thiếu là app không khởi động được (báo lỗi rõ ràng lúc start):

| Biến môi trường | Mô tả |
|-----------------|-------|
| `JWT__Secret` | Khoá ký JWT, tối thiểu 32 ký tự |
| `ConnectionStrings__DefaultConnection` | Chuỗi kết nối PostgreSQL |
| `Email__SmtpHost`, `Email__SmtpPort` | Máy chủ SMTP. Cổng mặc định 587 (STARTTLS); 465 dùng TLS từ đầu |
| `Email__Username`, `Email__Password` | Tài khoản SMTP |
| `Email__FromAddress` | Địa chỉ gửi, thuộc tên miền đã xác thực SPF/DKIM với nhà cung cấp mail |
| `JWT__ResetPasswordUrl` | Trang đặt lại mật khẩu của web-admin, bắt buộc `https` |
| `JWT__CustomerResetPasswordUrl` | Trang đặt lại mật khẩu của web-app. Bỏ trống thì khách hàng cũng dùng trang của web-admin |
| `Storage__PhotoPath` | Thư mục giữ ảnh đính kèm giao dịch. Phải là ổ đĩa còn lại sau khi triển khai bản mới, và phải sao lưu cùng DB. Chạy nhiều instance thì các instance phải dùng chung thư mục này |
| `Ai__ApiKey` | Khoá Claude API cho quét hoá đơn và trợ lý AI. Bỏ trống thì hai chức năng này tắt và client tự ẩn |
| `Ai__ReceiptsPerDay`, `Ai__QuestionsPerDay` | Số lượt mỗi người mỗi ngày, mặc định 20 và 30 |
| `Redis__ConnectionString` | Chỉ đặt khi chạy nhiều instance; để trống thì SignalR dùng in-memory |
| `Cors__AllowedOrigins__0` | Origin của web-admin |

```bash
export JWT__Secret="$(openssl rand -base64 48)"
export ConnectionStrings__DefaultConnection="Host=...;Database=...;Username=...;Password=..."
export Cors__AllowedOrigins__0="https://admin.example.com"
export Email__SmtpHost="smtp.example.com"
export Email__Username="..."
export Email__Password="..."
export Email__FromAddress="no-reply@example.com"
export Storage__PhotoPath="/var/lib/supperapp/photos"
export JWT__ResetPasswordUrl="https://admin.example.com/reset-password"
```

## Chạy

```bash
# 1. Tạo/cập nhật schema (mặc định Development nên dùng luôn appsettings.Development.json)
dotnet ef database update --project src/DDD.EntityFrameworkCore --startup-project src/DDD.HttpApi.Host

# 2. Chạy API
dotnet run --project src/DDD.HttpApi.Host      # http://localhost:5177
```

Kiểm tra nhanh: `curl http://localhost:5177/health` -> 200.

Swagger UI ở `/swagger` (chỉ môi trường Development).

## Xác minh email

Đăng ký có hai bước, **đúng mã thì mới tạo tài khoản**. Gõ nhầm email thì người lạ chỉ nhận một thư mã,
không có tài khoản nào đứng tên họ nên không có thư nào khác.

- `POST /api/auth/register/code` với `{ "email": "..." }` gửi mã 6 số: hiệu lực 15 phút, nhập tối đa 5
  lần, cách nhau 60 giây, mỗi địa chỉ tối đa 10 thư/ngày.
- `POST /api/auth/register` gửi kèm `code`.

Lời mời dùng chung ví gửi được tới cả người chưa có tài khoản. Họ đăng ký bằng đúng email đó là thấy lời
mời ngay.

Tài khoản tạo từ trang quản trị, hoặc có từ trước khi có bước nhập mã, thì chưa xác minh: các endpoint
mời / xem / nhận lời mời trả 403 `EMAIL_NOT_VERIFIED`, và app cho xác minh bù qua
`POST /api/auth/email-verification` rồi `.../confirm`.

Đặt lại mật khẩu qua thư và đăng nhập Google cũng tính là đã xác minh. Đăng nhập Google vào tài khoản
**chưa** xác minh thì mật khẩu và mọi phiên cũ bị huỷ, vì người tạo ra nó chưa từng chứng minh giữ email.

## Mô hình phân quyền

- Mặc định **mọi endpoint đều yêu cầu đăng nhập** (fallback policy trong `InfrastructureExtensions`).
  Muốn mở public thì đánh dấu `[AllowAnonymous]` — hiện chỉ có `api/auth/*` và `/health`.
- Quyền sở hữu dữ liệu được kiểm tra ở tầng Application qua `ResourceGuard`, không phải ở controller,
  nên mọi đường gọi tới service đều được bảo vệ. Vi phạm trả về HTTP 403.
- Token của customer mang claim `CustomerId`; token admin thì không. `ICurrentUser.IsAdmin` dựa vào đó.
- Quản trị viên đầu tiên tạo bằng `dotnet run --project src/DDD.DbMigrator -- admin <email>`; sau đó thêm ở trang quản trị.
- Token quản trị gọi endpoint không khai `[RequirePermission]` hay `[AllowAnyAdmin]` thì phải có vai trò toàn quyền.
- Quản trị viên không gán hay sửa được vai trò có quyền mà mình không có (`IPermissionChecker.EnsureCanManageAsync`).

## Luồng quên mật khẩu

```
POST /api/auth/forgot-password   { email }
  -> luôn trả 200 (không lộ email nào đã đăng ký)
  -> nếu email tồn tại: huỷ vé cũ, tạo vé mới, gửi mail kèm link

POST /api/auth/reset-password    { token, newPassword }
  -> đổi mật khẩu, đánh dấu vé đã dùng, xoá refresh token của customer đó
```

- Vé lưu ở bảng `PasswordResetTokens`, **chỉ lưu SHA-256 của token** — lộ DB cũng
  không đổi được mật khẩu ai.
- Dùng một lần, mặc định hết hạn sau 60 phút (`JWT:PasswordResetTokenLifetimeMinutes`).
- Áp dụng cho cả tài khoản admin lẫn customer (tra theo email).
