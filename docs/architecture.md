# Architecture

## Overview

`supper-app` là một hệ thống multi-platform gồm:

- REST API backend bằng .NET
- Mobile app bằng Flutter
- Web admin bằng Next.js

```text
supper-app/
├── api/          # .NET 10 Backend API
├── money_app/    # Flutter Mobile Application
└── web-admin/    # Next.js Admin Dashboard
```

---

# System Architecture

```text
┌─────────────────────┐
│   Flutter Mobile    │
└──────────┬──────────┘
           │ REST API
           ▼
┌─────────────────────┐
│     .NET API        │
│  Authentication     │
│  Business Logic     │
│  Authorization      │
└──────────┬──────────┘
           │ EF Core
           ▼
┌─────────────────────┐
│    PostgreSQL       │
└─────────────────────┘

┌─────────────────────┐
│   Next.js Admin     │
└──────────┬──────────┘
           │ REST API
           ▼
        .NET API
```

---

# Backend Architecture (.NET)

## Architecture Pattern

Backend sử dụng:

- Domain-Driven Design (DDD)
- Layered Architecture
- Repository Pattern
- Dependency Injection

---

## Project Structure

```text
api/
├── SupperApp.slnx
├── appsettings.json
├── appsettings.Development.json
│
├── src/
│
│   ├── DDD.Domain/
│   │   ├── Entities/
│   │   ├── Enums/
│   │   └── Interfaces/
│   │       └── Repositories/
│   │
│   ├── DDD.Domain.Core/
│   │
│   ├── DDD.Application/
│   │   ├── Auth/
│   │   ├── Admin/
│   │   ├── Category/
│   │   ├── Customer/
│   │   ├── Subscription/
│   │   ├── Book/
│   │   ├── BookBudget/
│   │   ├── Payment/
│   │   ├── Permission/
│   │   ├── Recurring/
│   │   ├── Role/
│   │   └── Wallet/
│   │
│   ├── DDD.EntityFrameworkCore/
│   │   ├── AppDbContext.cs
│   │   ├── Configurations/
│   │   ├── Repositories/
│   │   └── Migrations/
│   │
│   ├── DDD.Infrastructure/
│   │   ├── Auth/
│   │   └── Services/
│   │
│   ├── DDD.HttpApi.Host/
│   │   ├── Auth/
│   │   ├── Controllers/
│   │   ├── Extensions/
│   │   ├── Filters/
│   │   ├── Hubs/
│   │   ├── Middleware/
│   │   ├── Program.cs
│   │   └── appsettings.json
│   │
│   └── DDD.DbMigrator/
│
└── shared/
```

---

# Backend Layer Responsibilities

## DDD.Domain

Chứa core business domain:

- Entities
- Enums
- Repository interfaces
- Domain contracts
- Business rules

```text
DDD.Domain/
├── Entities/
├── Enums/
└── Interfaces/
    └── Repositories/
```

Ví dụ:

- User
- Role
- Permission
- Wallet
- Subscription

---

## DDD.Domain.Core

Chứa base abstractions dùng chung:

```text
DDD.Domain.Core/
├── AuditedEntity
├── IEntity
├── AggregateRoot
└── BaseEntity
```

Mục tiêu:

- tránh duplicate logic
- chuẩn hóa entity behavior

---

## DDD.Application

Chứa application business logic:

- Application Services
- DTOs
- Use cases
- Validation
- Mapping
- Authorization orchestration

```text
DDD.Application/
├── Auth/
├── Admin/
├── Category/
├── Customer/
├── Payment/
├── Permission/
├── Role/
└── Subscription/
```

Ví dụ:

```text
Auth/
├── DTOs/
├── Services/
└── Validators/
```

---

## DDD.EntityFrameworkCore

Toàn bộ phần truy cập dữ liệu:

- `AppDbContext`
- Entity configuration (Fluent API)
- Repository implementation
- Migration

```text
DDD.EntityFrameworkCore/
├── AppDbContext.cs
├── Configurations/
├── Repositories/
└── Migrations/
```

---

## DDD.Infrastructure

Dịch vụ hạ tầng không liên quan tới database:

```text
DDD.Infrastructure/
├── Auth/       # JwtService, PasswordHasher, PermissionAuthorizationFilter
└── Services/   # EmailService
```

---

## DDD.HttpApi.Host

Entry point của hệ thống:

- Controllers
- Middleware (`ExceptionHandlingMiddleware`)
- Filters (`ApiResponseWrapperFilter`)
- SignalR hub
- `CurrentUser` — đọc danh tính người gọi từ claim của JWT
- Đăng ký DI, chia theo tầng trong `Extensions/`
- Swagger, Program.cs

```text
DDD.HttpApi.Host/
├── Auth/
├── Controllers/
├── Extensions/     # AddPersistence / AddInfrastructure / AddApplication / AddPresentation
├── Filters/
├── Hubs/
├── Middleware/
├── Program.cs
└── appsettings.json
```

---

# Dependency Direction

Các dependency chỉ được đi theo hướng:

```text
DDD.HttpApi.Host
    ↓
DDD.Application ──→ DDD.Application.Contracts
    ↓
DDD.Domain

DDD.EntityFrameworkCore ──→ DDD.Domain
DDD.Infrastructure      ──→ DDD.Application.Contracts
```

## Important Rules

- Domain KHÔNG được phụ thuộc Infrastructure
- Application KHÔNG được phụ thuộc Api
- Infrastructure implement interfaces từ Domain/Application

---

# Mobile Architecture (Flutter)

## Architecture Pattern

Mobile app sử dụng:

- Clean Architecture
- Feature-first structure
- BLoC state management

---

## Structure

```text
lib/
├── core/
├── features/
└── shared/
```

---

## core/

Shared system-level code:

```text
core/
├── constants/
├── themes/
├── network/
├── storage/
└── utils/
```

---

## features/

Mỗi feature là một module độc lập:

```text
features/
├── auth/
├── wallet/
├── subscription/
└── payment/
```

Mỗi feature thường gồm:

```text
auth/
├── data/
├── domain/
├── presentation/
└── bloc/
```

---

## shared/

Reusable UI và widgets:

```text
shared/
├── widgets/
├── components/
└── dialogs/
```

---

# Web Admin Architecture (Next.js)

## Architecture Pattern

Web admin sử dụng:

- Feature-based architecture
- App Router
- Modular frontend structure

---

## Structure

```text
src/
├── app/
├── modules/
├── shared/
├── core/
├── configs/
├── styles/
└── types/
```

---

## app/

Chỉ chứa routing layer:

```text
app/
├── dashboard/
├── customers/
├── subscriptions/
└── settings/
```

Không chứa business logic.

---

## modules/

Mỗi module là một business domain:

```text
modules/
├── auth/
├── customer/
├── payment/
└── subscription/
```

Mỗi module gồm:

```text
auth/
├── api/
├── components/
├── hooks/
├── services/
├── schemas/
├── store/
├── types/
└── pages/
```

---

## shared/

Code reusable toàn hệ thống:

```text
shared/
├── ui/
├── components/
├── hooks/
└── lib/
```

---

## core/

System-level code:

```text
core/
├── providers/
├── guards/
├── layouts/
├── permissions/
└── middleware/
```

---

# Communication

## API Communication

- Mobile app giao tiếp qua REST API
- Web admin giao tiếp qua REST API
- JSON là response format chính

---

## Authentication Flow

```text
Client
   ↓
Login API
   ↓
JWT Access Token
   ↓
Authorization Header
   ↓
Protected API
```

Authentication sử dụng:

- JWT Access Token
- Role-based authorization
- Permission-based authorization

---

# Database

## Database Engine

Sử dụng:

- PostgreSQL
- Entity Framework Core

---

## ORM Responsibilities

Entity Framework Core chịu trách nhiệm:

- migrations
- entity mapping
- database queries
- repository implementations

---

# Infrastructure

## API Hosting

`DDD.HttpApi.Host` là startup project chính.

---

## CORS

### Development

```csharp
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy
            .AllowAnyOrigin()
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});
```

### Production

Production nên giới hạn domain cụ thể:

```csharp
builder.Services.AddCors(options =>
{
    options.AddPolicy("Production", policy =>
    {
        policy
            .WithOrigins(
                "https://admin.example.com",
                "https://app.example.com"
            )
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});
```

Không nên dùng `AllowAnyOrigin()` ở production.

---

# Security

## Authentication

- JWT Access Token
- Password hashing
- Refresh token strategy (future)
- Secure API authorization

---

## Authorization

Hệ thống hỗ trợ:

- Role-based authorization
- Permission-based authorization

Ví dụ:

```text
Admin
 ├── User.Create
 ├── User.Update
 └── User.Delete
```

---

# Scalability Notes

Kiến trúc hiện tại hỗ trợ:

- feature modularization
- scalable frontend
- maintainable backend
- independent development
- multi-platform clients

---

# Future Improvements

Có thể mở rộng thêm:

- Redis caching
- Background jobs
- Event-driven architecture
- Message queue
- API Gateway
- gRPC internal communication
- Microservices separation
- Distributed logging
- Monitoring & tracing

---