# SupperApp API - DDD Project Structure Guide

Hướng dẫn tạo dự án API từ đầu với cấu trúc DDD.

## Mục tiêu

Tạo một giải pháp `.NET` theo mô hình **Domain-Driven Design (DDD)** với cấu trúc tách biệt rõ ràng giữa các tầng, phù hợp cho ứng dụng SupperApp (mobile app + web admin).

---

## Cấu trúc Thư mục Tổng Quan

```
api/
├── SupperApp.slnx                    # Solution file
│
├── shared/                           # Shared libraries (có thể share giữa nhiều services)
│   ├── Shared.Application.Contracts/  # Contracts/DTOs dùng chung
│   ├── Shared.Application/            # Application services dùng chung
│   ├── Shared.Domain.Core/            # Base classes, interfaces core
│   ├── Shared.Domain/                 # Domain entities dùng chung
│   ├── Shared.EntityFrameworkCore/    # EF Core extensions, base DbContext
│   └── Utility/                       # Helpers, extensions
│
└── src/                              # Các microservices / projects
    ├── DDD.Domain/                   # Domain entities, enums, repository interfaces
    ├── DDD.Domain.Core/              # Base classes (AuditedEntity, etc.)
    ├── DDD.Application/              # Application services, DTOs
    ├── DDD.Application.Contracts/    # Service interfaces (for client reference)
    ├── DDD.Infrastructure/           # JWT, hash mật khẩu, email
    ├── DDD.EntityFrameworkCore/      # DbContext, Configurations, Repositories, Migrations
    ├── DDD.DbMigrator/               # Database migrations console app
    └── DDD.HttpApi.Host/             # Web API host (entry point, controllers, middleware)
```

> Trạng thái hiện tại: dự án dùng đúng danh sách trên. `DDD.HttpApi` và
> `DDD.HttpApi.Client` trong bản hướng dẫn gốc chưa được tạo — controller nằm
> luôn trong `DDD.HttpApi.Host`.

---

## Bước 1: Tạo Solution và Cấu trúc Thư mục

```bash
# Di chuyển vào thư mục api (giả sử đang ở supper-app/)
cd api

# Tạo thư mục
mkdir -p shared src

# Tạo solution file
dotnet new sln -n SupperApp

# Tạo solution folder groups (hiển thị đẹp trong IDE)
dotnet new sln -n SupperApp --force
```

---

## Bước 2: Tạo Shared Projects

### 2.1 Shared.Domain.Core

```bash
cd shared
dotnet new classlib -n Shared.Domain.Core -f net10.0
```

**File cần tạo:**
```
Shared.Domain.Core/
├── AbpDomainCoreModule.cs           # Module attribute
├── AuditedEntity.cs                  # Base entity với CreatedAt, UpdatedAt
├── CreationAuditedEntity.cs         # Chỉ có CreatedAt
├── Entity.cs                         # Base entity class
├── FullAuditedEntity.cs             # Có Deleted flag
├── IAuditedObject.cs               # Interface cho auditing
├── IMayHaveTenant.cs               # Interface cho multi-tenant
├── ISoftDelete.cs                  # Interface cho soft delete
├── IHasConcurrencyToken.cs         # Concurrency control
└── Shared.Domain.Core.csproj
```

### 2.2 Shared.Domain

```bash
dotnet new classlib -n Shared.Domain -f net10.0
```

**File cần tạo:**
```
Shared.Domain/
├── SharedDomainModule.cs
├── IRepository.cs                    # Base repository interface
├── IPagedResult.cs                   # Pagination result interface
├── PagedResult.cs                    # Pagination implementation
└── Shared.Domain.csproj
```

**Reference:** `Shared.Domain.Core`

### 2.3 Shared.EntityFrameworkCore

```bash
dotnet new classlib -n Shared.EntityFrameworkCore -f net10.0
```

**File cần tạo:**
```
Shared.EntityFrameworkCore/
├── AbpDbContext.cs                   # Base DbContext
├── AbpDbContextConfiguration.cs     # Configuration helper
├── EntityConfigurationBase.cs       # Entity type configuration base
├── IAbpDbContext.cs                 # Interface để get DbSet
├── DbContextModelCreatingOptions.cs
└── Shared.EntityFrameworkCore.csproj
```

**References:** `Shared.Domain.Core`, `Shared.Domain`

### 2.4 Shared.Application.Contracts

```bash
dotnet new classlib -n Shared.Application.Contracts -f net10.0
```

**File cần tạo:**
```
Shared.Application.Contracts/
├── DTOs/                             # Shared DTOs
│   ├── PagedResultRequestDto.cs
│   └── PagedResultResponseDto.cs
├── Models/                           # Shared models
└── Shared.Application.Contracts.csproj
```

### 2.5 Shared.Application

```bash
dotnet new classlib -n Shared.Application -f net10.0
```

**File cần tạo:**
```
Shared.Application/
├── Services/                         # Shared application services
├── Common/                           # Common utilities
│   └── Result.cs                     # Result pattern
└── Shared.Application.csproj
```

**References:** `Shared.Domain.Core`, `Shared.Domain`, `Shared.Application.Contracts`

### 2.6 Utility

```bash
dotnet new classlib -n Utility -f net10.0
```

**File cần tạo:**
```
Utility/
├── Extensions/
│   ├── StringExtensions.cs
│   ├── DateTimeExtensions.cs
│   └── EnumExtensions.cs
├── Helpers/
│   ├── JsonHelper.cs
│   └── ValidationHelper.cs
└── Utility.csproj
```

---

## Bước 3: Tạo Main Source Projects

### 3.1 DDD.Domain

```bash
cd ../src
dotnet new classlib -n DDD.Domain -f net10.0
```

**File cần tạo:**
```
DDD.Domain/
├── Entities/                        # Domain entities
│   ├── Admin.cs
│   ├── Customer.cs
│   ├── Book.cs
│   ├── BookTransaction.cs
│   ├── Budget.cs
│   ├── Category.cs
│   ├── CategoryGroup.cs
│   ├── Permission.cs
│   ├── RefreshToken.cs
│   ├── Role.cs
│   ├── Subscription.cs
│   ├── SubscriptionPlan.cs
│   ├── RecurringTransaction.cs
│   └── WalletTransaction.cs
├── Enums/
│   ├── UserRole.cs
│   ├── TransactionType.cs
│   └── SubscriptionType.cs
├── Interfaces/
│   └── Repositories/
│       ├── IAdminRepository.cs
│       ├── ICustomerRepository.cs
│       ├── IBookRepository.cs
│       └── ... (interfaces cho từng entity)
└── DDD.Domain.csproj
```

**References:** `Shared.Domain.Core`, `Shared.Domain`

### 3.2 DDD.Domain.Core

```bash
dotnet new classlib -n DDD.Domain.Core -f net10.0
```

**File cần tạo:**
```
DDD.Domain.Core/
├── DDDDomainCoreModule.cs
├── Attributes/
│   └── MultiTenantAttribute.cs
└── DDD.Domain.Core.csproj
```

### 3.3 DDD.Application.Contracts

```bash
dotnet new classlib -n DDD.Application.Contracts -f net10.0
```

**File cần tạo:**
```
DDD.Application.Contracts/
├── DTOs/
│   ├── Auth/
│   │   ├── LoginRequest.cs
│   │   ├── RegisterRequest.cs
│   │   └── TokenResponse.cs
│   ├── Customer/
│   ├── Book/
│   ├── Subscription/
│   └── ...
├── Interfaces/
│   ├── IAuthService.cs
│   ├── ICustomerService.cs
│   └── ...
└── DDD.Application.Contracts.csproj
```

**References:** `Shared.Application.Contracts`, `DDD.Domain`

### 3.4 DDD.Application

```bash
dotnet new classlib -n DDD.Application -f net10.0
```

**File cần tạo:**
```
DDD.Application/
├── Auth/
│   ├── Services/
│   │   ├── AuthService.cs
│   │   └── CustomerAuthService.cs
│   └── DTOs/
├── Admin/
├── Customer/
├── Book/
├── BookBudget/
├── Category/
├── Payment/
├── Permission/
├── Recurring/
├── Role/
├── Subscription/
├── Wallet/
└── DDD.Application.csproj
```

**References:** `DDD.Domain`, `DDD.Application.Contracts`, `Shared.Application`, `DDD.Domain.Core`

### 3.5 DDD.EntityFrameworkCore

```bash
dotnet new classlib -n DDD.EntityFrameworkCore -f net10.0
```

**File cần tạo:**
```
DDD.EntityFrameworkCore/
├── Configurations/
│   ├── AdminConfiguration.cs
│   ├── CustomerConfiguration.cs
│   ├── BookConfiguration.cs
│   └── ... (EntityTypeConfiguration cho từng entity)
├── Repositories/
│   ├── AdminRepository.cs
│   ├── CustomerRepository.cs
│   └── ...
└── DDD.EntityFrameworkCore.csproj
```

**References:** `DDD.Domain`, `Shared.EntityFrameworkCore`

### 3.6 DDD.Infrastructure

> Chỉ chứa dịch vụ hạ tầng (JWT, hash mật khẩu, email). Repository và DbContext
> nằm ở `DDD.EntityFrameworkCore`.

```bash
dotnet new classlib -n DDD.Infrastructure -f net10.0
```

**File cần tạo:**
```
DDD.Infrastructure/
├── Auth/
│   ├── PermissionAuthorizationFilter.cs
│   ├── PasswordHasher.cs
│   └── JwtService.cs
├── Services/
│   └── EmailService.cs
└── DDD.Infrastructure.csproj
```

**References:** `DDD.EntityFrameworkCore`, `DDD.Application.Contracts`

### 3.7 DDD.HttpApi.Host

```bash
cd DDD.HttpApi.Host
dotnet new webapi -n DDD.HttpApi.Host -f net10.0 --no-openapi
```

**File cần tạo:**
```
DDD.HttpApi.Host/
├── Program.cs                        # Entry point
├── appsettings.json
├── appsettings.Development.json
├── Controllers/
│   ├── AuthController.cs
│   ├── CustomersController.cs
│   ├── CategoriesController.cs
│   └── ...
└── DDD.HttpApi.Host.csproj
```

**References:** `DDD.Application`, `DDD.Infrastructure`, `DDD.EntityFrameworkCore`

### 3.8 DDD.DbMigrator

```bash
cd ..
dotnet new console -n DDD.DbMigrator -f net10.0
```

**File cần tạo:**
```
DDD.DbMigrator/
├── Program.cs                        # Migration runner
└── DDD.DbMigrator.csproj
```

**References:** `DDD.EntityFrameworkCore`, `DDD.Infrastructure`

### 3.9 DDD.HttpApi (Host project đã bao gồm controllers, có thể bỏ qua)

---

## Bước 4: Thêm Projects vào Solution

```bash
cd ../..

# Thêm tất cả shared projects
dotnet sln add shared/Shared.Domain.Core/Shared.Domain.Core.csproj
dotnet sln add shared/Shared.Domain/Shared.Domain.csproj
dotnet sln add shared/Shared.EntityFrameworkCore/Shared.EntityFrameworkCore.csproj
dotnet sln add shared/Shared.Application.Contracts/Shared.Application.Contracts.csproj
dotnet sln add shared/Shared.Application/Shared.Application.csproj
dotnet sln add shared/Utility/Utility.csproj

# Thêm tất cả src projects
dotnet sln add src/DDD.Domain/DDD.Domain.csproj
dotnet sln add src/DDD.Domain.Core/DDD.Domain.Core.csproj
dotnet sln add src/DDD.Application.Contracts/DDD.Application.Contracts.csproj
dotnet sln add src/DDD.Application/DDD.Application.csproj
dotnet sln add src/DDD.EntityFrameworkCore/DDD.EntityFrameworkCore.csproj
dotnet sln add src/DDD.Infrastructure/DDD.Infrastructure.csproj
dotnet sln add src/DDD.HttpApi.Host/DDD.HttpApi.Host.csproj
dotnet sln add src/DDD.DbMigrator/DDD.DbMigrator.csproj
```

---

## Bước 5: Cấu hình Project References

### Shared Projects

```xml
<!-- Shared.Domain.Core.csproj -->
<ProjectReference Include="..\Shared.Domain\Shared.Domain.csproj" />

<!-- Shared.EntityFrameworkCore.csproj -->
<ProjectReference Include="..\Shared.Domain.Core\Shared.Domain.Core.csproj" />
<ProjectReference Include="..\Shared.Domain\Shared.Domain.csproj" />

<!-- Shared.Application.csproj -->
<ProjectReference Include="..\Shared.Domain.Core\Shared.Domain.Core.csproj" />
<ProjectReference Include="..\Shared.Domain\Shared.Domain.csproj" />
<ProjectReference Include="..\Shared.Application.Contracts\Shared.Application.Contracts.csproj" />
```

### Main Projects

```xml
<!-- DDD.Domain.csproj -->
<ProjectReference Include="..\..\shared\Shared.Domain.Core\Shared.Domain.Core.csproj" />
<ProjectReference Include="..\..\shared\Shared.Domain\Shared.Domain.csproj" />

<!-- DDD.Application.Contracts.csproj -->
<ProjectReference Include="..\..\shared\Shared.Application.Contracts\Shared.Application.Contracts.csproj" />
<ProjectReference Include="..\DDD.Domain\DDD.Domain.csproj" />

<!-- DDD.Application.csproj -->
<ProjectReference Include="..\DDD.Domain\DDD.Domain.csproj" />
<ProjectReference Include="..\DDD.Application.Contracts\DDD.Application.Contracts.csproj" />
<ProjectReference Include="..\..\shared\Shared.Application\Shared.Application.csproj" />
<ProjectReference Include="..\..\shared\Shared.Domain.Core\Shared.Domain.Core.csproj" />

<!-- DDD.EntityFrameworkCore.csproj -->
<ProjectReference Include="..\DDD.Domain\DDD.Domain.csproj" />
<ProjectReference Include="..\..\shared\Shared.EntityFrameworkCore\Shared.EntityFrameworkCore.csproj" />

<!-- DDD.Infrastructure.csproj -->
<ProjectReference Include="..\DDD.EntityFrameworkCore\DDD.EntityFrameworkCore.csproj" />
<ProjectReference Include="..\DDD.Application.Contracts\DDD.Application.Contracts.csproj" />

<!-- DDD.HttpApi.Host.csproj -->
<ProjectReference Include="..\DDD.Application\DDD.Application.csproj" />
<ProjectReference Include="..\DDD.Infrastructure\DDD.Infrastructure.csproj" />
<ProjectReference Include="..\DDD.EntityFrameworkCore\DDD.EntityFrameworkCore.csproj" />
```

---

## Bước 6: Thêm NuGet Packages cần thiết

### DDD.HttpApi.Host (Web API)

```xml
<PackageReference Include="Microsoft.AspNetCore.OpenApi" Version="10.0.7" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Design" Version="10.0.0">
  <PrivateAssets>all</PrivateAssets>
  <IncludeAssets>runtime; build; native; contentfiles; analyzers; buildtransitive</IncludeAssets>
</PackageReference>
<PackageReference Include="Microsoft.EntityFrameworkCore.Proxies" Version="10.0.0" />
<PackageReference Include="FluentValidation" Version="11.9.0" />
<PackageReference Include="System.IdentityModel.Tokens.Jwt" Version="8.0.1" />
<PackageReference Include="Microsoft.AspNetCore.Authentication.JwtBearer" Version="10.0.0" />
<PackageReference Include="FirebaseAdmin" Version="3.0.0" />
<PackageReference Include="Stripe.net" Version="47.0.0" />
<PackageReference Include="MailKit" Version="4.8.0" />
<PackageReference Include="MimeKit" Version="4.9.0" />
<PackageReference Include="Npgsql.EntityFrameworkCore.PostgreSQL" Version="10.0.0" />
<PackageReference Include="Swashbuckle.AspNetCore" Version="6.5.0" />
```

### DDD.Infrastructure

```xml
<PackageReference Include="Microsoft.EntityFrameworkCore" Version="10.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.ChangeTracking" Version="10.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Relational" Version="10.0.0" />
<PackageReference Include="Npgsql.EntityFrameworkCore.PostgreSQL" Version="10.0.0" />
<PackageReference Include="BCrypt.Net-Next" Version="4.0.3" />
<PackageReference Include="MailKit" Version="4.8.0" />
<PackageReference Include="MimeKit" Version="4.9.0" />
<PackageReference Include="System.IdentityModel.Tokens.Jwt" Version="8.0.1" />
```

### DDD.EntityFrameworkCore

```xml
<PackageReference Include="Microsoft.EntityFrameworkCore" Version="10.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Relational" Version="10.0.0" />
<PackageReference Include="Npgsql.EntityFrameworkCore.PostgreSQL" Version="10.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Design" Version="10.0.0">
  <PrivateAssets>all</PrivateAssets>
</PackageReference>
```

---

## Bước 7: Program.cs cho DDD.HttpApi.Host

```csharp
// DDD.HttpApi.Host/Program.cs

using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using Microsoft.AspNetCore.Authorization;
using System.Text;
using DDD.EntityFrameworkCore;
using DDD.Infrastructure.Data;
using DDD.Infrastructure.Data.Repositories;
using DDD.Domain.Interfaces.Repositories;
using DDD.Application.Auth.Services;
using DDD.Application.Permission.Services;
using DDD.Infrastructure.Services;
using DDD.Infrastructure.Auth;
using Shared.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// Add services
builder.Services.AddControllers(options =>
{
    options.Filters.Add<PermissionAuthorizationFilter>();
});

// Configure CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowFrontend", policy =>
    {
        policy
            .SetIsOriginAllowed(_ => true)
            .AllowAnyMethod()
            .AllowAnyHeader()
            .AllowCredentials();
    });
});

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddOpenApi();

// Add DbContext
builder.Services.AddDbContext<AppDbContext>(options =>
{
    var connectionString = builder.Configuration.GetConnectionString("DefaultConnection");
    options.UseNpgsql(connectionString);
    options.UseLazyLoadingProxies(false);
});

// Configure JWT Authentication
var jwtSecret = builder.Configuration["Jwt:Secret"] ?? "DefaultSecretKey12345678901234567890";
var jwtIssuer = builder.Configuration["Jwt:Issuer"] ?? "SupperApp";
var jwtAudience = builder.Configuration["Jwt:Audience"] ?? "SupperApp";

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecret)),
        ValidateIssuer = true,
        ValidIssuer = jwtIssuer,
        ValidateAudience = true,
        ValidAudience = jwtAudience,
        ValidateLifetime = true,
        ClockSkew = TimeSpan.Zero
    };
});

builder.Services.AddAuthorization();
builder.Services.AddSingleton<IAuthorizationHandler, PermissionHandler>();

// Register Repositories
builder.Services.AddScoped<IAdminRepository, AdminRepository>();
builder.Services.AddScoped<ICustomerRepository, CustomerRepository>();
builder.Services.AddScoped<ICategoryRepository, CategoryRepository>();
// ... thêm các repository khác

// Register Services
builder.Services.AddScoped<JwtService>();
builder.Services.AddScoped<IPasswordHasher, PasswordHasher>();
builder.Services.AddScoped<IEmailService, EmailService>();
builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddScoped<ICustomerAuthService, CustomerAuthService>();
builder.Services.AddScoped<IPermissionService, PermissionService>();
// ... thêm các service khác

var app = builder.Build();

// Auto-migrate database
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    db.Database.EnsureCreated();
}

app.UseHttpsRedirection();
app.UseCors("AllowFrontend");
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();
```

---

## Bước 8: appsettings.json cho DDD.HttpApi.Host

```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*",
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Port=5432;Database=supperapp;Username=postgres;Password=YourPassword"
  },
  "Jwt": {
    "Secret": "YourSuperSecretKey123456789012345678901234567890",
    "Issuer": "SupperApp",
    "Audience": "SupperApp",
    "ExpiryInDays": 7
  },
  "Email": {
    "Enabled": false,
    "SmtpHost": "",
    "SmtpPort": 587,
    "Username": "",
    "Password": "",
    "UseSsl": true,
    "FromEmail": "",
    "FromName": "Supper App"
  },
  "App": {
    "ClientUrl": "http://localhost:3000"
  }
}
```

---

## Build và Chạy

```bash
# Restore packages
dotnet restore

# Build solution
dotnet build

# Run migrations (nếu có)
dotnet ef migrations add InitialCreate --project src/DDD.EntityFrameworkCore/DDD.EntityFrameworkCore.csproj

# Run API
dotnet run --project src/DDD.HttpApi.Host/DDD.HttpApi.Host.csproj
```

---

## Lệnh DotNet New tổng hợp

```bash
# === SHARED PROJECTS ===
dotnet new classlib -n Shared.Domain.Core -f net10.0 -o shared/Shared.Domain.Core
dotnet new classlib -n Shared.Domain -f net10.0 -o shared/Shared.Domain
dotnet new classlib -n Shared.EntityFrameworkCore -f net10.0 -o shared/Shared.EntityFrameworkCore
dotnet new classlib -n Shared.Application.Contracts -f net10.0 -o shared/Shared.Application.Contracts
dotnet new classlib -n Shared.Application -f net10.0 -o shared/Shared.Application
dotnet new classlib -n Utility -f net10.0 -o shared/Utility

# === SRC PROJECTS ===
dotnet new classlib -n DDD.Domain -f net10.0 -o src/DDD.Domain
dotnet new classlib -n DDD.Domain.Core -f net10.0 -o src/DDD.Domain.Core
dotnet new classlib -n DDD.Application.Contracts -f net10.0 -o src/DDD.Application.Contracts
dotnet new classlib -n DDD.Application -f net10.0 -o src/DDD.Application
dotnet new classlib -n DDD.EntityFrameworkCore -f net10.0 -o src/DDD.EntityFrameworkCore
dotnet new classlib -n DDD.Infrastructure -f net10.0 -o src/DDD.Infrastructure
dotnet new webapi -n DDD.HttpApi.Host -f net10.0 --no-openapi -o src/DDD.HttpApi.Host
dotnet new console -n DDD.DbMigrator -f net10.0 -o src/DDD.DbMigrator
```

---

## Entity Framework Core Migration Commands

```bash
# Add initial migration
dotnet ef migrations add InitialCreate \
  --project src/DDD.EntityFrameworkCore/DDD.EntityFrameworkCore.csproj \
  --startup-project src/DDD.HttpApi.Host/DDD.HttpApi.Host.csproj

# Update database
dotnet ef database update \
  --project src/DDD.EntityFrameworkCore/DDD.EntityFrameworkCore.csproj \
  --startup-project src/DDD.HttpApi.Host/DDD.HttpApi.Host.csproj

# Remove last migration
dotnet ef migrations remove \
  --project src/DDD.EntityFrameworkCore/DDD.EntityFrameworkCore.csproj \
  --startup-project src/DDD.HttpApi.Host/DDD.HttpApi.Host.csproj
```

---

## Database Setup (PostgreSQL)

```bash
# Kiểm tra PostgreSQL container
docker ps | grep postgres

# Tạo database nếu chưa có
docker exec postgres psql -U postgres -c "CREATE DATABASE supperapp;"

# Set password cho postgres user
docker exec postgres psql -U postgres -c "ALTER USER postgres PASSWORD 'YourPassword';"
```