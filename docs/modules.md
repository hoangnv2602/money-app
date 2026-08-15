# Modules

## Module Structure Overview

```
supper-app/
├── api/               # .NET Web API (DDD Pattern)
├── money_app/         # Flutter Mobile App
└── web-admin/         # Next.js Web Admin
```

---

## API Modules (.NET - DDD Pattern)

### Current Module Structure

```
api/src/
├── DDD.Domain/                    # Entities, Enums, Interfaces
│   ├── Entities/
│   │   ├── Admin.cs
│   │   ├── Book.cs
│   │   ├── Budget.cs
│   │   ├── Category.cs
│   │   ├── CategoryGroup.cs
│   │   ├── Customer.cs
│   │   ├── Permission.cs
│   │   ├── RefreshToken.cs
│   │   ├── Role.cs
│   │   ├── Subscription.cs
│   │   ├── SubscriptionPlan.cs
│   │   ├── RecurringTransaction.cs
│   │   ├── BookTransaction.cs
│   │   └── WalletTransaction.cs
│   ├── Enums/
│   └── Interfaces/Repositories/
│
├── DDD.Domain.Core/              # Base classes
│   └── (AuditedEntity, etc.)
│
├── DDD.Application.Contracts/     # DTO của từng module + abstraction dùng chung
│   ├── Abstractions/              # ICurrentUser, IJwtService, IPasswordHasher, IEmailService
│   ├── Common/                    # ApiResponse, PagedResult
│   ├── Exceptions/                # ForbiddenAccessException
│   └── [Module]/XxxDtos.cs
│
├── DDD.Application/               # Business logic
│   ├── Common/ResourceGuard.cs    # Kiểm tra quyền sở hữu dữ liệu
│   ├── AdminUser/                 # IAdminUserService + AdminUserService
│   ├── Auth/
│   ├── Book/
│   ├── Budget/
│   ├── Category/
│   ├── Customer/
│   ├── Payment/
│   ├── Permission/
│   ├── RecurringRule/
│   ├── Role/
│   ├── Subscription/
│   ├── Transaction/
│   └── Wallet/
│
├── DDD.EntityFrameworkCore/       # Data access, EF Core
│   ├── AppDbContext.cs
│   ├── Configurations/
│   ├── Repositories/
│   └── Migrations/
│
├── DDD.Infrastructure/            # Auth + external services
│   ├── Auth/                      # JwtService, PasswordHasher, PermissionAuthorizationFilter
│   └── Services/                  # EmailService
│
└── DDD.HttpApi.Host/             # Controllers, Entry point
    ├── Controllers/
    │   ├── AuthController.cs
    │   ├── Books/
    │   ├── Budgets/
    │   ├── CategoriesController.cs
    │   ├── CustomersController.cs
    │   ├── PaymentsController.cs
    │   ├── Recurring/
    │   ├── RolesController.cs
    │   └── SubscriptionsController.cs
    └── Program.cs
```

### Implemented Modules

| Module | Entities | Services | Controllers | Status |
|--------|----------|----------|-------------|--------|
| Auth | Admin, Customer, RefreshToken | AuthService, CustomerAuthService | AuthController | ✅ Done |
| Admin | Admin | AdminService | (in AuthController) | ✅ Done |
| Customer | Customer | CustomerService | CustomersController | ✅ Done |
| Role | Role | RoleService | RolesController | ✅ Done |
| Permission | Permission | PermissionService | (in RolesController) | ✅ Done |
| Category | Category, CategoryGroup | CategoryService | CategoriesController | ✅ Done |
| Book | Book, BookTransaction | BookService | BooksController | ✅ Done |
| Budget | Budget | BudgetService | BudgetsController | ✅ Done |
| Recurring | RecurringTransaction | RecurringTransactionService | RecurringController | ✅ Done |
| Subscription | Subscription, SubscriptionPlan | SubscriptionService, SubscriptionPlanService | SubscriptionsController | ✅ Done |
| Payment | - | PaymentService | PaymentsController | ✅ Done |
| Wallet | WalletTransaction | - | (in BooksController) | ✅ Done |

---

## Flutter Modules

### Feature Structure

Mỗi feature trong Flutter tuân theo cấu trúc:

```
lib/features/
└── [feature_name]/
    ├── data/
    │   ├── datasources/      # API calls, local storage
    │   ├── models/           # Data models (JSON serializable)
    │   └── repositories/     # Repository implementations
    ├── domain/
    │   ├── entities/         # Domain entities (pure Dart)
    │   └── repositories/    # Repository interfaces
    ├── presentation/
    │   ├── bloc/             # Cubit/BLoC (states, cubit)
    │   ├── pages/            # Full pages/screens
    │   └── widgets/          # Reusable widgets của feature
    └── [feature_name].dart  # Barrel export file
```

### Implemented Features

| Feature | Status | Notes |
|---------|--------|-------|
| Auth | ✅ Done | Login, register, auth state |
| Home | ✅ Done | Main dashboard |
| Wallet | ✅ Done | Balance, wallet list |
| Book | ✅ Done | Sổ tay chi tiêu |
| BookBudget | ✅ Done | Ngân sách sổ |
| Category | ✅ Done | Danh mục |
| Transaction | ✅ Done | Giao dịch |
| Recurring | ✅ Done | Giao dịch định kỳ |
| Subscription | ✅ Done | Pro upgrade, IAP, Stripe |
| Profile | ✅ Done | User profile |
| Reports | ✅ Done | Báo cáo |
| Settings | ✅ Done | Cài đặt |

---

## Web Admin Modules

### Structure

```
web-admin/
├── app/
│   ├── (auth)/              # Auth routes (login, register)
│   ├── (dashboard)/         # Dashboard layout group
│   │   ├── layout.tsx      # Dashboard layout
│   │   ├── page.tsx        # Dashboard home
│   │   └── users/          # User management
│   ├── api/                # API routes (Route Handlers)
│   └── layout.tsx          # Root layout
├── components/
│   ├── ui/                 # Base UI components
│   └── shared/             # Shared components
└── lib/
    ├── actions/            # Server actions
    ├── utils/              # Utilities
    └── api/                # API client
```

---

## Module Dependencies

```
[Mobile App] ─────┬─────> [Web Admin]
                  │
                  ▼
              [API]
                  │
                  ▼
            [PostgreSQL]
```

**Nguyên tắc:**
- Mobile app và Web admin KHÔNG giao tiếp trực tiếp với nhau
- Tất cả data flow đều qua API
- API là single source of truth