# money-app

App quản lý chi tiêu cá nhân. Một repo, ba dự án con:

| Thư mục | Là gì | Chạy |
|---|---|---|
| `api/` | .NET 10 + PostgreSQL, phân tầng DDD | `dotnet run --project src/DDD.HttpApi.Host` → `:5177` |
| `money_app/` | Flutter — app người dùng cuối | `flutter run -d chrome` |
| `web-admin-module/` | Next.js 16 — trang quản trị | `yarn dev` |

## Chạy thử

```bash
docker start postgres                                 # database: supperapp
cd api && dotnet run --project src/DDD.DbMigrator -- demo   # migration + dữ liệu mẫu
cd api && dotnet run --project src/DDD.HttpApi.Host
cd money_app && flutter run -d chrome
```

Tài khoản demo: `demo@supperapp.com` / `Demo@12345`.

## Tài liệu

- `CLAUDE.md` ở thư mục gốc — các giao kèo cắt ngang ba dự án.
- `CLAUDE.md` trong từng thư mục con — chi tiết của stack đó.
- `docs/` — tài liệu thiết kế ban đầu, **một phần đã lạc hậu** (còn mô tả khái niệm `Book` đã bị thay
  bằng `Wallet` + `Transaction`). Code là nguồn đúng.

## Trạng thái

Đang phát triển. `api/` và `money_app/` build sạch, `dotnet test` 104/104 pass.
Module phân quyền/vai trò bên `web-admin-module/` đang làm dở và chưa qua `yarn typecheck`.
