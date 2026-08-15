# Patterns

## Flutter Patterns

### 1. BLoC (Business Logic Component)

Dùng để quản lý state trong Flutter.

```dart
// Event
abstract class UserEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadUsers extends UserEvent {}

// State
class UserState extends Equatable {
  final bool isLoading;
  final List<User> users;
  final String? error;
  
  // ... immutable state with Equatable
}

// BLoC
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository repository;
  
  UserBloc({required this.repository}) : super(UserInitial()) {
    on<LoadUsers>(_onLoadUsers);
  }
  
  Future<void> _onLoadUsers(LoadUsers event, Emitter<UserState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      final users = await repository.getUsers();
      emit(state.copyWith(isLoading: false, users: users));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }
}
```

**Nguyên tắc:**
- 1 BLoC = 1 feature/domain
- State là immutable
- Dùng `emit` để thay đổi state
- Xử lý error trong BLoC, không để UI tự xử

---

### 2. Repository Pattern

```dart
abstract class UserRepository {
  Future<List<User>> getUsers();
  Future<User> getUserById(String id);
  Future<User> createUser(CreateUserRequest request);
}

class UserRepositoryImpl implements UserRepository {
  final ApiClient apiClient;
  
  UserRepositoryImpl({required this.apiClient});
  
  @override
  Future<List<User>> getUsers() async {
    final response = await apiClient.get('/users');
    return (response.data as List).map((json) => User.fromJson(json)).toList();
  }
}
```

**Nguyên tắc:**
- Repository là abstraction cho data layer
- UI không bao giờ gọi trực tiếp vào data source
- Có thể swap implementation (local storage ↔ API)

---

### 3. Feature-first Structure

```
lib/features/
├── auth/
│   ├── data/
│   │   ├── models/
│   │   └── repositories/
│   ├── domain/
│   │   └── entities/
│   └── presentation/
│       ├── bloc/
│       ├── pages/
│       └── widgets/
```

---

## .NET Patterns (DDD)

### 1. Repository Pattern

**Interface** (đặt trong DDD.Domain):
```csharp
// DDD.Domain/Interfaces/Repositories/IUserRepository.cs
public interface IUserRepository
{
    Task<IEnumerable<User>> GetAllAsync();
    Task<User?> GetByIdAsync(int id);
    Task<User> CreateAsync(User user);
    Task UpdateAsync(User user);
    Task DeleteAsync(int id);
}
```

**Implementation** (đặt trong DDD.EntityFrameworkCore):
```csharp
// DDD.EntityFrameworkCore/Repositories/UserRepository.cs
public class UserRepository : IUserRepository
{
    private readonly AppDbContext _context;
    
    public UserRepository(AppDbContext context)
    {
        _context = context;
    }
    
    public async Task<IEnumerable<User>> GetAllAsync()
    {
        return await _context.Users.ToListAsync();
    }
}
```

**Registration** (trong Program.cs):
```csharp
builder.Services.AddScoped<IUserRepository, UserRepository>();
```

### 2. Service Layer (DDD.Application)

```csharp
// DDD.Application/User/Services/IUserService.cs
public interface IUserService
{
    Task<IEnumerable<UserDto>> GetAllUsersAsync();
    Task<UserDto?> GetUserByIdAsync(int id);
    Task<UserDto> CreateUserAsync(CreateUserRequest request);
}

// DDD.Application/User/Services/UserService.cs
public class UserService : IUserService
{
    private readonly IUserRepository _repository;
    
    public UserService(IUserRepository repository)
    {
        _repository = repository;
    }
    
    public async Task<IEnumerable<UserDto>> GetAllUsersAsync()
    {
        var users = await _repository.GetAllAsync();
        return users.Select(u => u.ToDto());
    }
}
```

### 3. DTO Pattern

```csharp
// Entity (DDD.Domain) - contains ALL properties including sensitive ones
public class User
{
    public int Id { get; set; }
    public string Email { get; set; }
    public string PasswordHash { get; set; } // ✅ kept private
    public DateTime CreatedAt { get; set; }
}

// DTO (DDD.Application) - only exposed properties
public class UserDto
{
    public int Id { get; set; }
    public string Email { get; set; }
}

// Request (DDD.Application) - for creating/updating
public class CreateUserRequest
{
    public string Email { get; set; }
    public string Password { get; set; }
}
```

**Nguyên tắc:**
- Entity ≠ DTO — Entity chỉ tồn tại trong Domain layer
- KHÔNG bao giờ expose password hash ra ngoài qua API
- DbContext chỉ được access từ Infrastructure layer
- Service layer chứa business logic, không Controller

---

## Next.js Patterns

### 1. Server Components (default)

```tsx
// app/users/page.tsx — Server Component (default)
export default async function UsersPage() {
  const users = await fetchUsers(); // Server-side data fetching
  
  return <UserList users={users} />;
}
```

### 2. Client Components (khi cần interactivity)

```tsx
'use client';

import { useState } from 'react';

export function UserSearch() {
  const [query, setQuery] = useState('');
  
  return <input onChange={(e) => setQuery(e.target.value)} />;
}
```

### 3. Server Actions

```tsx
// app/actions.ts
'use server';

export async function createUser(formData: FormData) {
  const email = formData.get('email');
  // Validate & save to DB
  revalidatePath('/users');
}
```

---

## Shared Patterns

### 1. Result/Response Wrapper

```csharp
// .NET
public class ApiResponse<T>
{
    public bool Success { get; set; }
    public T? Data { get; set; }
    public string? Error { get; set; }
}
```

```dart
// Flutter
class Result<T> {
  final T? data;
  final String? error;
  final bool isSuccess;
}
```

### 2. Error Handling

- Tất cả exceptions phải được wrap thành typed errors
- Dùng `Either` (Flutter) hoặc `Result` pattern để handle errors
- Không `try-catch` rồi bỏ qua — phải handle cụ thể
