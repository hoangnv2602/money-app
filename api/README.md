# SupperApp API

.NET 10 Web API theo cấu trúc DDD. Solution: `SupperApp.slnx`.

## Cấu hình secret

`appsettings.json` **không chứa** secret. Các giá trị dưới đây phải nạp từ User Secrets (local)
hoặc biến môi trường (staging/production):

| Khóa | Mô tả |
|------|-------|
| `JWT:Secret` | Khóa ký JWT, tối thiểu 32 ký tự. App sẽ không khởi động nếu thiếu. |
| `ConnectionStrings:DefaultConnection` | Chuỗi kết nối PostgreSQL |
| `Email:Username`, `Email:Password` | Tài khoản SMTP (nếu dùng gửi mail) |
| `Redis:ConnectionString` | Chỉ đặt khi chạy nhiều instance; để trống thì SignalR dùng in-memory |

### Local (User Secrets)

User Secrets chỉ được nạp khi `ASPNETCORE_ENVIRONMENT=Development`.

```bash
cd src/DDD.HttpApi.Host
dotnet user-secrets set "JWT:Secret" "$(openssl rand -base64 48)"
dotnet user-secrets set "ConnectionStrings:DefaultConnection" \
  "Host=localhost;Database=supperapp;Username=postgres;Password=<mật khẩu>"
```

### Production

Dùng biến môi trường (dấu `__` thay cho `:`):

```bash
export JWT__Secret="..."
export ConnectionStrings__DefaultConnection="..."
export Cors__AllowedOrigins__0="https://admin.example.com"
```

## Chạy

```bash
dotnet ef database update --project src/DDD.EntityFrameworkCore --startup-project src/DDD.HttpApi.Host
dotnet run --project src/DDD.HttpApi.Host      # http://localhost:5177
```

Swagger UI ở `/swagger` (chỉ môi trường Development).

## Mô hình phân quyền

- Mặc định **mọi endpoint đều yêu cầu đăng nhập** (fallback policy trong `InfrastructureExtensions`).
  Muốn mở public thì đánh dấu `[AllowAnonymous]` — hiện chỉ có `api/auth/*` và `/health`.
- Quyền sở hữu dữ liệu được kiểm tra ở tầng Application qua `ResourceGuard`, không phải ở controller,
  nên mọi đường gọi tới service đều được bảo vệ. Vi phạm trả về HTTP 403.
- Token của customer mang claim `CustomerId`; token admin thì không. `ICurrentUser.IsAdmin` dựa vào đó.
- `POST api/auth/admin/register` chỉ mở khi hệ thống chưa có admin nào; sau đó phải là admin mới tạo được admin.
