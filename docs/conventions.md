# Conventions

## Naming Conventions

---

## Flutter Conventions

### Files
- Tên file: `snake_case.dart`
- Mỗi file chỉ chứa 1 class/function chính (trừ shared utilities nhỏ)

```
lib/
├── core/
│   └── constants.dart
├── features/
│   └── auth/
│       └── presentation/
│           └── bloc/
│               ├── auth_bloc.dart
│               ├── auth_event.dart
│               └── auth_state.dart
```

### Classes & Types
- Class names: `PascalCase`
- Enum values: `PascalCase`
- Type aliases: `PascalCase`

```dart
class UserProfile { }        // ✅
enum UserRole { admin }      // ✅
typedef UserList = List<User>; // ✅
```

### Variables & Functions
- Variables: `camelCase`
- Functions: `camelCase`
- Private members: `_camelCase`

```dart
final String userName = 'Hoang';  // ✅
void calculateTotal() { }          // ✅
String _internalId = '123';         // ✅
```

### Constants
- Compile-time constants: `SCREAMING_SNAKE_CASE`
- App-wide constants: `camelCase` trong class

```dart
const int MAX_RETRY_COUNT = 3;  // ✅
class ApiConstants {
  static const String baseUrl = '...';  // ✅
}
```

### BLoC Conventions
- File: `bloc_name_bloc.dart`, `bloc_name_event.dart`, `bloc_name_state.dart`
- BLoC class: `BlocNameBloc`
- Event class: `BlocNameEvent` (abstract) + specific events
- State class: `BlocNameState` (abstract) + specific states

```dart
abstract class AuthEvent extends Equatable { }
class LoginRequested extends AuthEvent { }

abstract class AuthState extends Equatable { }
class AuthInitial extends AuthState { }

class AuthBloc extends Bloc<AuthEvent, AuthState> { }
```

---

## .NET Conventions (DDD Pattern)

### Project Structure
```
api/src/
├── DDD.Domain/              # Entities, Enums, Repository Interfaces
│   ├── Entities/
│   ├── Enums/
│   └── Interfaces/Repositories/
│
├── DDD.Domain.Core/        # Base classes (AuditedEntity, etc.)
│
├── DDD.Application/         # Business logic, Services, DTOs
│   ├── [Module]/           # e.g., Auth, Category, Customer
│   │   ├── Services/
│   │   └── DTOs/
│
├── DDD.Infrastructure/      # Data access, EF Core, Auth
│   ├── Auth/               # PermissionAuthorizationFilter, PermissionHandler
│   ├── Data/
│   │   ├── AppDbContext.cs
│   │   ├── Configurations/
│   │   └── Repositories/
│   └── Services/           # JwtService, PasswordHasher, EmailService
│
└── DDD.Api/                # Entry point, Controllers
    ├── Controllers/
    ├── Program.cs
    └── appsettings.json
```

### Files & Folders
- File names: `PascalCase.cs`
- Folder names: `PascalCase/`

```
Controllers/
├── AuthController.cs
└── UserController.cs
```

### Classes & Interfaces
- Classes: `PascalCase`
- Interfaces: `I` prefix — `IUserRepository`, `IEmailService`
- Abstract classes: `Base` prefix hoặc `Abstract` suffix

```csharp
public class UserService : IUserService { }  // ✅
public interface IUserRepository { }         // ✅
public abstract class BaseController { }       // ✅
```

### Methods & Properties
- Methods: `PascalCase`
- Public properties: `PascalCase`
- Private fields: `_camelCase`
- Method parameters: `camelCase`

```csharp
public class UserService
{
    private readonly IUserRepository _userRepository;  // ✅
    
    public async Task<UserDto> GetUserByIdAsync(int id)  // ✅
    {
        var user = await _userRepository.GetByIdAsync(id);
        return user.ToDto();
    }
}
```

### Naming Guidelines

| Element | Convention | Example |
|---------|-----------|---------|
| Solution | `PascalCase.slnx` | `SupperApp.slnx` |
| Project | `PascalCase.csproj` | `DDD.Api.csproj` |
| Class | `PascalCase` | `UserService` |
| Interface | `I` + `PascalCase` | `IUserRepository` |
| Method | `PascalCase` | `GetUserByIdAsync` |
| Property | `PascalCase` | `UserName` |
| Private field | `_camelCase` | `_userRepository` |
| Parameter | `camelCase` | `userId` |
| Enum | `PascalCase` | `UserRole` |
| Enum value | `PascalCase` | `UserRole.Admin` |

---

## Next.js Conventions

### Files
- Pages/Components: `PascalCase.tsx`
- Utilities: `camelCase.ts`
- Configs: `kebab-case.config.ts`
- CSS modules: `PascalCase.module.css`

```
app/
├── users/
│   ├── UserList.tsx      // ✅ component
│   └── user-utils.ts     // ✅ utility
├── page.tsx              // ✅ page
└── layout.tsx            // ✅ layout
```

### Functions
- React components: `PascalCase`
- Regular functions: `camelCase`
- Server actions: `camelCase`

```tsx
// ✅ Component
export default function UserProfile() { }

// ✅ Server action
export async function createUser(formData: FormData) { }
```

---

## Git Conventions

### Branch Naming
```
feature/add-user-auth
feature/user-wallet-module
fix/login-redirect-loop
hotfix/security-patch
chore/update-dependencies
```

### Commit Messages
```
<type>(<scope>): <description>

[optional body]

Types:
- feat:     New feature
- fix:      Bug fix
- refactor: Code refactoring (no behavior change)
- style:    Formatting, missing semicolons, etc.
- docs:     Documentation changes
- test:     Adding or updating tests
- chore:    Build process, tooling, dependencies
```

**Examples:**
```
feat(auth): add JWT authentication
fix(wallet): resolve incorrect balance calculation
refactor(api): extract repository interface
docs(readme): update installation instructions
```

---

## API Conventions

### REST Endpoints
- URL: `lowercase-with-hyphens`
- HTTP Method: UPPERCASE

```
GET    /api/users           → Get all users
GET    /api/users/{id}      → Get user by ID
POST   /api/users           → Create user
PUT    /api/users/{id}      → Update user
DELETE /api/users/{id}      → Delete user
```

### Response Format
```json
{
  "success": true,
  "data": { },
  "error": null,
  "meta": {
    "page": 1,
    "total": 100
  }
}
```

### HTTP Status Codes
| Code | Meaning |
|------|---------|
| 200 | OK |
| 201 | Created |
| 204 | No Content |
| 400 | Bad Request |
| 401 | Unauthorized |
| 403 | Forbidden |
| 404 | Not Found |
| 500 | Internal Server Error |
