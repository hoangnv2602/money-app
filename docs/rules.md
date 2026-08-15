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
```
api/src/
├── DDD.Domain/              # Entities, Enums, Interfaces
│   └── Interfaces/Repositories/
│
├── DDD.Domain.Core/       # Base classes
│
├── DDD.Application/       # Services, DTOs (business logic)
│   └── [Module]/Services, DTOs/
│
├── DDD.Infrastructure/   # Data access, EF Core
│   ├── Data/
│   │   ├── AppDbContext.cs
│   │   ├── Configurations/
│   │   └── Repositories/
│   └── Services/
│
└── DDD.Api/               # Entry point, Controllers
    ├── Controllers/
    └── Program.cs
```

### Naming
- Classes: `PascalCase`
- Methods: `PascalCase`
- Private fields: `_camelCase`
- Interfaces: `I` prefix (`IUserRepository`)
- DTOs: `PascalCase` với suffix (`UserDto`, `CreateUserRequest`)
- Project files: `PascalCase.csproj` (`DDD.Api.csproj`)

### REST Conventions
- `GET /api/resource` — Lấy danh sách
- `GET /api/resource/{id}` — Lấy một record
- `POST /api/resource` — Tạo mới
- `PUT /api/resource/{id}` — Cập nhật
- `DELETE /api/resource/{id}` — Xóa

### Service Layer Rules
- Services nằm trong `DDD.Application/[Module]/Services/`
- Interface của service đặt cùng folder với implementation
- DbContext chỉ được access từ Infrastructure layer
- Business logic phải nằm trong Application layer, không trong Controller

---

## Next.js Rules

### Project Structure
```
app/
├── (routes)/
│   └── [feature]/
│       ├── page.tsx
│       └── components/
├── components/
└── lib/
```

### Naming
- Pages/Components: `PascalCase.tsx`
- Utilities: `camelCase.ts`
- Configs: `kebab-case.config.ts`

### Don'ts
- ❌ Không để business logic trong component (dùng Server Actions hoặc tách ra `lib/`)
- ❌ Không dùng `use client` khi không cần thiết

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

_(Sẽ bổ sung khi có test infrastructure)_
