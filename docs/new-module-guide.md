# New Module Guide

Hướng dẫn tạo một module mới cho supper-app. Áp dụng cho cả Flutter mobile app và .NET API.

---

## Tạo Module mới cho Flutter (Mobile App)

### Bước 1: Tạo cấu trúc thư mục

```
lib/features/[module_name]/
├── data/
│   ├── datasources/
│   │   └── [module_name]_datasource.dart
│   ├── models/
│   │   └── [module_name]_model.dart
│   └── repositories/
│       └── [module_name]_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── [module_name]_entity.dart
│   └── repositories/
│       └── [module_name]_repository.dart
├── presentation/
│   ├── bloc/
│   │   ├── [module_name]_state.dart
│   │   └── [module_name]_cubit.dart
│   ├── pages/
│   │   └── [module_name]_page.dart
│   └── widgets/
│       └── [module_name]_widget.dart
└── [module_name].dart    # Barrel file
```

### Bước 2: Tạo Domain Entity

```dart
// lib/features/wallet/domain/entities/wallet.dart

class Wallet {
  final String id;
  final String name;
  final double balance;
  final String currency;
  final DateTime createdAt;
  
  const Wallet({
    required this.id,
    required this.name,
    required this.balance,
    required this.currency,
    required this.createdAt,
  });
  
  Wallet copyWith({
    String? id,
    String? name,
    double? balance,
    String? currency,
    DateTime? createdAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
```

### Bước 3: Tạo Repository Interface

```dart
// lib/features/wallet/domain/repositories/wallet_repository.dart

abstract class WalletRepository {
  Future<List<Wallet>> getWallets();
  Future<Wallet> getWalletById(String id);
  Future<Wallet> createWallet(CreateWalletRequest request);
  Future<void> deleteWallet(String id);
}
```

### Bước 4: Tạo Data Model

```dart
// lib/features/wallet/data/models/wallet_model.dart

class WalletModel extends Wallet {
  const WalletModel({
    required super.id,
    required super.name,
    required super.balance,
    required super.currency,
    required super.createdAt,
  });
  
  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'],
      name: json['name'],
      balance: (json['balance'] as num).toDouble(),
      currency: json['currency'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'balance': balance,
      'currency': currency,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
```

### Bước 5: Tạo Repository Implementation

```dart
// lib/features/wallet/data/repositories/wallet_repository_impl.dart

class WalletRepositoryImpl implements WalletRepository {
  final ApiClient apiClient;
  
  WalletRepositoryImpl({required this.apiClient});
  
  @override
  Future<List<Wallet>> getWallets() async {
    final response = await apiClient.get('/wallets');
    return (response.data['data'] as List)
        .map((json) => WalletModel.fromJson(json))
        .toList();
  }
  
  // ... implement other methods
}
```

### Bước 6: Tạo Cubit

```dart
// lib/features/wallet/presentation/cubit/wallet_state.dart

abstract class WalletState extends Equatable {
  const WalletState();
  
  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final List<Wallet> wallets;
  
  const WalletLoaded(this.wallets);
  
  @override
  List<Object?> get props => [wallets];
}

class WalletError extends WalletState {
  final String message;
  
  const WalletError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// lib/features/wallet/presentation/cubit/wallet_cubit.dart

class WalletCubit extends Cubit<WalletState> {
  final WalletRepository repository;
  
  WalletCubit({required this.repository}) : super(WalletInitial());
  
  Future<void> loadWallets() async {
    emit(WalletLoading());
    try {
      final wallets = await repository.getWallets();
      emit(WalletLoaded(wallets));
    } catch (e) {
      emit(WalletError(e.toString()));
    }
  }
}
```

### Bước 7: Sử dụng trong UI

```dart
// lib/features/wallet/presentation/pages/wallet_page.dart

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WalletCubit(
        repository: context.read<WalletRepository>(),
      )..loadWallets(),
      child: const WalletView(),
    );
  }
}

class WalletView extends StatelessWidget {
  const WalletView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Wallets')),
      body: BlocBuilder<WalletCubit, WalletState>(
        builder: (context, state) {
          if (state is WalletLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is WalletError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is WalletLoaded) {
            return ListView.builder(
              itemCount: state.wallets.length,
              itemBuilder: (context, index) {
                return WalletCard(wallet: state.wallets[index]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
```

### Bước 8: Đăng ký Dependency Injection

```dart
// lib/core/di/injection.dart

getIt.registerFactory<WalletCubit>(
  () => WalletCubit(repository: getIt<WalletRepository>()),
);

getIt.registerLazySingleton<WalletRepository>(
  () => WalletRepositoryImpl(apiClient: getIt<ApiClient>()),
);
```

---

## Tạo Module mới cho .NET (API - DDD Pattern)

### Cấu trúc thư mục DDD

```
api/src/
├── DDD.Domain/                    # Entities, Enums, Interfaces
│   ├── Entities/
│   │   └── Wallet.cs
│   └── Interfaces/Repositories/
│       └── IWalletRepository.cs
│
├── DDD.Application/               # Business logic, Services, DTOs
│   └── Wallet/
│       ├── DTOs/
│       │   ├── WalletDto.cs
│       │   └── CreateWalletRequest.cs
│       └── Services/
│           ├── IWalletService.cs
│           └── WalletService.cs
│
├── DDD.EntityFrameworkCore/       # Data access, EF Core
│   ├── Repositories/
│   │   └── WalletRepository.cs
│   ├── Configurations/
│   │   └── WalletConfiguration.cs
│   └── AppDbContext.cs            # Thêm DbSet<Wallet>
│
└── DDD.HttpApi.Host/              # Controllers, Entry point
    └── Controllers/
        └── WalletsController.cs
```

### Bước 1: Tạo Entity (DDD.Domain)

```csharp
// DDD.Domain/Entities/Wallet.cs

public class Wallet : AuditedEntity
{
    public int CustomerId { get; set; }
    
    [Required]
    [MaxLength(100)]
    public string Name { get; set; }
    
    [Column(TypeName = "decimal(18,2)")]
    public decimal Balance { get; set; }
    
    [Required]
    [MaxLength(3)]
    public string Currency { get; set; } = "VND";
    
    [MaxLength(7)]
    public string Color { get; set; } = "#2563EB";
    
    public bool IsDefault { get; set; } = false;
    
    public bool IsActive { get; set; } = true;
    
    // Navigation
    public Customer Customer { get; set; }
}
```

### Bước 2: Tạo Repository Interface (DDD.Domain)

```csharp
// DDD.Domain/Interfaces/Repositories/IWalletRepository.cs

public interface IWalletRepository : IRepository<Wallet>
{
    Task<IEnumerable<Wallet>> GetAllByCustomerIdAsync(int customerId);
    Task<Wallet?> GetByIdAsync(int id, int customerId);
}
```

### Bước 3: Tạo DTOs (DDD.Application)

```csharp
// DDD.Application/Wallet/DTOs/WalletDto.cs

public class WalletDto
{
    public int Id { get; set; }
    public int CustomerId { get; set; }
    public string Name { get; set; }
    public decimal Balance { get; set; }
    public string Currency { get; set; }
    public string Color { get; set; }
    public bool IsDefault { get; set; }
}

// DDD.Application/Wallet/DTOs/CreateWalletRequest.cs

using System.ComponentModel.DataAnnotations;

public class CreateWalletRequest
{
    [Required]
    [MaxLength(100)]
    public string Name { get; set; }
    
    [MaxLength(3)]
    public string Currency { get; set; } = "VND";
    
    [MaxLength(7)]
    public string Color { get; set; } = "#2563EB";
}
```

### Bước 4: Tạo Service (DDD.Application)

```csharp
// DDD.Application/Wallet/Services/IWalletService.cs

public interface IWalletService
{
    Task<IEnumerable<WalletDto>> GetWalletsAsync(int customerId);
    Task<WalletDto?> GetWalletByIdAsync(int id, int customerId);
    Task<WalletDto> CreateWalletAsync(int customerId, CreateWalletRequest request);
    Task<bool> DeleteWalletAsync(int id, int customerId);
}

// DDD.Application/Wallet/Services/WalletService.cs

public class WalletService : IWalletService
{
    private readonly IWalletRepository _repository;
    
    public WalletService(IWalletRepository repository)
    {
        _repository = repository;
    }
    
    public async Task<IEnumerable<WalletDto>> GetWalletsAsync(int customerId)
    {
        var wallets = await _repository.GetAllByCustomerIdAsync(customerId);
        return wallets.Select(w => new WalletDto
        {
            Id = w.Id,
            CustomerId = w.CustomerId,
            Name = w.Name,
            Balance = w.Balance,
            Currency = w.Currency,
            Color = w.Color,
            IsDefault = w.IsDefault
        });
    }
    
    public async Task<WalletDto?> GetWalletByIdAsync(int id, int customerId)
    {
        var wallet = await _repository.GetByIdAsync(id, customerId);
        return wallet == null ? null : new WalletDto { ... };
    }
    
    public async Task<WalletDto> CreateWalletAsync(int customerId, CreateWalletRequest request)
    {
        var wallet = new Wallet
        {
            CustomerId = customerId,
            Name = request.Name,
            Currency = request.Currency,
            Color = request.Color,
            Balance = 0,
            IsDefault = false,
            IsActive = true
        };
        
        await _repository.CreateAsync(wallet);
        return new WalletDto { ... };
    }
    
    public async Task<bool> DeleteWalletAsync(int id, int customerId)
    {
        var wallet = await _repository.GetByIdAsync(id, customerId);
        if (wallet == null) return false;
        
        wallet.IsActive = false;
        await _repository.UpdateAsync(wallet);
        return true;
    }
}
```

### Bước 5: Tạo Repository Implementation (DDD.EntityFrameworkCore)

```csharp
// DDD.EntityFrameworkCore/Repositories/WalletRepository.cs

public class WalletRepository : Repository<Wallet>, IWalletRepository
{
    public WalletRepository(AppDbContext context) : base(context) { }
    
    public async Task<IEnumerable<Wallet>> GetAllByCustomerIdAsync(int customerId)
    {
        return await _dbSet
            .Where(w => w.CustomerId == customerId && w.IsActive)
            .ToListAsync();
    }
    
    public async Task<Wallet?> GetByIdAsync(int id, int customerId)
    {
        return await _dbSet
            .FirstOrDefaultAsync(w => w.Id == id && w.CustomerId == customerId);
    }
}
```

### Bước 6: Thêm DbSet vào AppDbContext (DDD.EntityFrameworkCore)

```csharp
// DDD.EntityFrameworkCore/AppDbContext.cs

public DbSet<Wallet> Wallets { get; set; }
```

### Bước 7: Tạo Controller (DDD.HttpApi.Host)

```csharp
// DDD.HttpApi.Host/Controllers/WalletsController.cs

[ApiController]
[Route("api/wallets")]
[Authorize]
public class WalletsController : ControllerBase
{
    private readonly IWalletService _walletService;
    
    public WalletsController(IWalletService walletService)
    {
        _walletService = walletService;
    }
    
    [HttpGet]
    public async Task<ActionResult<IEnumerable<WalletDto>>> GetWallets()
    {
        var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userIdClaim)) return Unauthorized();
        
        var userId = int.Parse(userIdClaim);
        var wallets = await _walletService.GetWalletsAsync(userId);
        return Ok(wallets);
    }
    
    [HttpGet("{id}")]
    public async Task<ActionResult<WalletDto>> GetWallet(int id)
    {
        var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userIdClaim)) return Unauthorized();
        
        var userId = int.Parse(userIdClaim);
        var wallet = await _walletService.GetWalletByIdAsync(id, userId);
        if (wallet == null) return NotFound();
        
        return Ok(wallet);
    }
    
    [HttpPost]
    public async Task<ActionResult<WalletDto>> CreateWallet([FromBody] CreateWalletRequest request)
    {
        var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userIdClaim)) return Unauthorized();
        
        var userId = int.Parse(userIdClaim);
        var wallet = await _walletService.CreateWalletAsync(userId, request);
        return CreatedAtAction(nameof(GetWallet), new { id = wallet.Id }, wallet);
    }
    
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteWallet(int id)
    {
        var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userIdClaim)) return Unauthorized();
        
        var userId = int.Parse(userIdClaim);
        var result = await _walletService.DeleteWalletAsync(id, userId);
        if (!result) return NotFound();
        
        return NoContent();
    }
}
```

### Bước 8: Đăng ký Services

Đăng ký tách theo tầng trong `DDD.HttpApi.Host/Extensions/`, không nhét hết vào `Program.cs`:

```csharp
// DDD.HttpApi.Host/Extensions/PersistenceExtensions.cs
services.AddScoped<IWalletRepository, WalletRepository>();

// DDD.HttpApi.Host/Extensions/ApplicationExtensions.cs
services.AddScoped<IWalletService, WalletService>();
```

### Bước 9: Chặn truy cập chéo dữ liệu

Service phải kiểm tra quyền sở hữu qua `ResourceGuard` — controller không được tin
`customerId` client gửi lên:

```csharp
public async Task<List<WalletDto>> GetByCustomerIdAsync(Guid customerId)
{
    _guard.EnsureCustomer(customerId);   // admin đi qua, customer khác -> 403
    ...
}
```

### Bước 10: Viết test

```csharp
// tests/DDD.Application.Tests/Wallet/WalletServiceTests.cs
[Fact]
public async Task GetByCustomerId_refuses_to_list_another_customers_wallets()
{
    await Assert.ThrowsAsync<ForbiddenAccessException>(
        () => CreateService().GetByCustomerIdAsync(OtherCustomerId));
}
```

---

## Quick Reference

### Layer Responsibilities

| Layer | Responsibility |
|-------|---------------|
| DDD.Domain | Entities, Enums, Repository Interfaces (không có logic) |
| DDD.Domain.Core | Base classes như AuditedEntity, IRepository |
| DDD.Application | Business logic, Services, DTOs (không access DB trực tiếp) |
| DDD.Application.Contracts | DTO, ICurrentUser, ApiResponse, PagedResult |
| DDD.EntityFrameworkCore | Repository implementations, DbContext, Migrations |
| DDD.Infrastructure | JWT, hash mật khẩu, email |
| DDD.HttpApi.Host | Controllers, Middleware, Filters, Entry point |

### Nguyên tắc quan trọng

1. **Entity chỉ tồn tại trong DDD.Domain** - không có business logic
2. **DTO nằm trong DDD.Application.Contracts** - cho API response/request
3. **DbContext chỉ được access từ DDD.EntityFrameworkCore** - không từ Application
4. **Business logic phải nằm trong Application layer Services**
5. **Controller chỉ handle HTTP** - gọi Service, không viết logic