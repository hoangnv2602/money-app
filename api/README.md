# SupperApp API

.NET 10 Web API theo cấu trúc DDD. Solution: `SupperApp.slnx`.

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

### Staging / Production

`appsettings.json` **không chứa** secret nào. Các khoá dưới đây phải nạp qua biến
môi trường, thiếu là app không khởi động được (báo lỗi rõ ràng lúc start):

| Biến môi trường | Mô tả |
|-----------------|-------|
| `JWT__Secret` | Khoá ký JWT, tối thiểu 32 ký tự |
| `ConnectionStrings__DefaultConnection` | Chuỗi kết nối PostgreSQL |
| `Email__Username`, `Email__Password` | Tài khoản SMTP (nếu dùng gửi mail) |
| `Redis__ConnectionString` | Chỉ đặt khi chạy nhiều instance; để trống thì SignalR dùng in-memory |
| `Cors__AllowedOrigins__0` | Origin của web-admin |

```bash
export JWT__Secret="$(openssl rand -base64 48)"
export ConnectionStrings__DefaultConnection="Host=...;Database=...;Username=...;Password=..."
export Cors__AllowedOrigins__0="https://admin.example.com"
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

## Mô hình phân quyền

- Mặc định **mọi endpoint đều yêu cầu đăng nhập** (fallback policy trong `InfrastructureExtensions`).
  Muốn mở public thì đánh dấu `[AllowAnonymous]` — hiện chỉ có `api/auth/*` và `/health`.
- Quyền sở hữu dữ liệu được kiểm tra ở tầng Application qua `ResourceGuard`, không phải ở controller,
  nên mọi đường gọi tới service đều được bảo vệ. Vi phạm trả về HTTP 403.
- Token của customer mang claim `CustomerId`; token admin thì không. `ICurrentUser.IsAdmin` dựa vào đó.
- `POST api/auth/admin/register` chỉ mở khi hệ thống chưa có admin nào; sau đó phải là admin mới tạo được admin.
