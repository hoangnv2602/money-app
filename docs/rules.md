# Rules

## Coding Rules

### General

- ✅ Viết code sạch, có ý nghĩa — không phải để máy đọc mà để người đọc
- ✅ Đặt tên biến, hàm phải tự giải thích được (không cần comment cho những thứ obvious)
- ✅ Mỗi hàm/chức năng nên làm **một việc duy nhất**
- ✅ Xóa code thừa, comment thừa trước khi commit
- ❌ Không hardcode strings/numbers — dùng constants/config
- ❌ Không commit `TODO` hay `FIXME` nếu không có ticket/tracking

---

## Flutter Rules

### Project Structure
```
lib/
├── core/              # Shared utilities
│   ├── constants/
│   ├── theme/
│   └── utils/
├── features/          # Mỗi feature là một module độc lập
│   └── [feature_name]/
│       ├── data/
│       │   ├── models/
│       │   └── repositories/
│       ├── domain/
│       │   └── entities/
│       └── presentation/
│           ├── bloc/
│           ├── pages/
│           └── widgets/
└── shared/
    └── widgets/
```

### BLoC Pattern
- Mỗi feature có `BLoC` riêng
- States phải là **immutable**
- Events phải có documentation rõ ràng
- Dùng `equatable` cho state comparison

### Naming
- Files: `snake_case.dart`
- Classes: `PascalCase`
- Variables & functions: `camelCase`
- Constants: `SCREAMING_SNAKE_CASE`

### Don'ts
- ❌ Không gọi API trực tiếp trong UI — phải qua BLoC
- ❌ Không dùng `setState` trong feature code
- ❌ Không mix business logic vào widget

---

## .NET Rules (DDD Pattern)

### Project Structure

Xem sơ đồ đầy đủ trong [conventions.md](./conventions.md). Tóm tắt trách nhiệm:

| Project | Chứa gì |
|---------|---------|
| `DDD.Domain` | Entity, Enum, interface repository |
| `DDD.Domain.Core` | Base class dùng chung cho entity |
| `DDD.Application.Contracts` | DTO, `ICurrentUser`, `ApiResponse`, `PagedResult`, exception |
| `DDD.Application` | Service + interface service, `ResourceGuard` |
| `DDD.EntityFrameworkCore` | `AppDbContext`, Configuration, Repository, Migration |
| `DDD.Infrastructure` | JWT, hash mật khẩu, email |
| `DDD.HttpApi.Host` | Controller, Program.cs, filter, middleware, SignalR hub |
| `DDD.DbMigrator` | Chạy migration độc lập |
| `tests/DDD.Application.Tests` | Unit test |

### Naming
- Classes: `PascalCase`
- Methods: `PascalCase`
- Private fields: `_camelCase`
- Interfaces: `I` prefix (`IUserRepository`)
- DTOs: `PascalCase` với suffix (`UserDto`, `CreateUserRequest`)
- Project files: `PascalCase.csproj` (`DDD.HttpApi.Host.csproj`)

### REST Conventions
- `GET /api/resource` — Lấy danh sách
- `GET /api/resource/{id}` — Lấy một record
- `POST /api/resource` — Tạo mới
- `PUT /api/resource/{id}` — Cập nhật
- `DELETE /api/resource/{id}` — Xóa

### Service Layer Rules
- Service nằm trong `DDD.Application/[Module]/`
- Interface của service đặt cùng folder với implementation (`IWalletService.cs` cạnh `WalletService.cs`)
- Controller và DI đều dùng interface, không dùng class cụ thể
- DbContext chỉ được access từ `DDD.EntityFrameworkCore`
- Business logic phải nằm trong Application layer, không trong Controller

### Authorization Rules
- ❌ Không tin `customerId` do client gửi lên (route/query/body) — lấy từ token qua
  `ICurrentUser` hoặc `BaseApiController.CurrentCustomerId`
- ✅ Kiểm tra quyền sở hữu bằng `ResourceGuard` **trong service**, không phải trong controller,
  để mọi đường gọi đều được chắn
- ✅ Mặc định mọi endpoint yêu cầu đăng nhập (fallback policy). Muốn public phải khai báo
  `[AllowAnonymous]` và nêu lý do
- ✅ Dữ liệu dùng chung (category, subscription plan) chỉ admin được sửa: `_guard.EnsureAdmin()`
- ❌ Không commit secret vào `appsettings.json` — dùng User Secrets (local) hoặc biến môi trường

### Response Rules
- Controller trả DTO trần (`return Ok(dto)`), `ApiResponseWrapperFilter` tự bọc envelope
- Endpoint danh sách có phân trang trả `PagedResult<T>`
- Lỗi thì `throw` exception cho middleware xử lý, không tự dựng response lỗi

---

## Next.js Rules

### Project Structure
```
src/
├── app/                    # Next.js App Router — chỉ routing/layout
│   ├── (auth)/
│   └── (dashboard)/
├── modules/                # Mỗi nghiệp vụ một module
│   └── [feature]/
│       ├── api/            # gọi API qua http client dùng chung
│       ├── components/
│       ├── hooks/
│       ├── pages/
│       ├── schemas/        # zod
│       ├── store/
│       └── types/
├── core/                   # providers, layouts, guards
├── shared/                 # ui/, lib/, hooks/, services/, utils/
└── configs/
```

### Naming
- Pages/Components: `PascalCase.tsx`
- Utilities: `camelCase.ts`
- Configs: `kebab-case.config.ts`

### Don'ts
- ❌ Không để business logic trong component (tách ra `modules/[feature]/hooks` hoặc `shared/lib`)
- ❌ Không dùng `use client` khi không cần thiết
- ❌ Không gọi `fetch` trực tiếp trong component — đi qua `http` trong `shared/lib/http.ts`
  (nơi này gắn token, bóc envelope và xử lý 401)
- ✅ Endpoint danh sách dùng `http.getPaged<T>()` để lấy kèm `total`/`page`

---

## Git Rules

- Branch naming: `feature/ticket-description` hoặc `fix/bug-description`
- Commit message format:
  ```
  <type>(<scope>): <description>
  
  Examples:
  feat(api): add user authentication endpoint
  fix(flutter): resolve double-tap on login button
  refactor(web): extract shared button component
  ```
- **Mỗi commit phải chạy được**, không break build
- PR/merge request phải có mô tả rõ ràng

---

## Testing Rules

### .NET
- Test project: `api/tests/DDD.Application.Tests` (xUnit + NSubstitute)
- Chạy: `dotnet test api/SupperApp.slnx`
- Tên test mô tả hành vi, không mô tả hàm: `GetById_refuses_a_wallet_owned_by_someone_else`
- Test phân quyền dùng `ResourceGuard` thật (không mock) — mock guard thì test sẽ pass kể cả
  khi logic phân quyền sai
- Mọi thay đổi liên quan tới quyền truy cập phải kèm test cho cả nhánh cho phép và nhánh từ chối

### Flutter
- Test project: `money_app/test`, chạy bằng `flutter test`
- Ưu tiên unit test cho logic thuần (mapping, tính toán) trước khi viết widget test

### Trước khi commit
```bash
dotnet build api/SupperApp.slnx && dotnet test api/SupperApp.slnx
cd money_app && flutter analyze && flutter test
cd web-admin-module && npx tsc --noEmit && npx eslint
```
