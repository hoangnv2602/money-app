# SupperApp - Chi Tiết Tasks & Features

## Project Overview

**SupperApp** là một super-app bao gồm:
- **Backend API** (.NET 10 DDD Pattern) - `api/`
- **Mobile App** (Flutter) - `money_app/`
- **Web Admin** (Next.js) - `web-admin/`

---

## PHẦN 1: BACKEND API (.NET DDD)

### 1.1 Tạo Cấu Trúc Project

#### 1.1.1 Tạo Solution và Thư Mục
```
api/
├── SupperApp.slnx
├── shared/           # 6 shared libraries
│   ├── Shared.Domain.Core/
│   ├── Shared.Domain/
│   ├── Shared.EntityFrameworkCore/
│   ├── Shared.Application.Contracts/
│   ├── Shared.Application/
│   └── Utility/
└── src/              # 9 main projects
    ├── DDD.Domain/
    ├── DDD.Domain.Core/
    ├── DDD.Application/
    ├── DDD.Application.Contracts/
    ├── DDD.EntityFrameworkCore/
    ├── DDD.Infrastructure/
    ├── DDD.HttpApi.Host/
    └── DDD.DbMigrator/
```

**Tasks:**
- [ ] Tạo thư mục `api/`, `shared/`, `src/`
- [ ] Tạo `SupperApp.slnx`
- [ ] Tạo 6 shared projects bằng `dotnet new classlib`
- [ ] Tạo 8 src projects bằng `dotnet new`
- [ ] Thêm tất cả projects vào solution
- [ ] Cấu hình project references
- [ ] Thêm NuGet packages cần thiết

#### 1.1.2 Shared Domain Core
- [ ] `AuditedEntity.cs` - Base entity với CreatedAt, UpdatedAt
- [ ] `CreationAuditedEntity.cs` - Chỉ có CreatedAt
- [ ] `FullAuditedEntity.cs` - Có CreatedAt, UpdatedAt, DeletedAt
- [ ] `Entity.cs` - Base entity class
- [ ] `IRepository.cs` - Base repository interface
- [ ] `ISoftDelete.cs` - Soft delete interface
- [ ] `IMayHaveTenant.cs` - Multi-tenant interface

#### 1.1.3 Shared EntityFrameworkCore
- [ ] `AbpDbContext.cs` - Base DbContext
- [ ] `EntityConfigurationBase.cs` - Base cho EntityTypeConfiguration

---

### 1.2 Domain Layer (DDD.Domain)

#### 1.2.1 Entities
- [ ] `Admin.cs` - Entity cho admin users
- [ ] `Customer.cs` - Entity cho customers (mobile users)
- [ ] `Role.cs` - Entity cho roles
- [ ] `Permission.cs` - Entity cho permissions
- [ ] `CategoryGroup.cs` - Nhóm danh mục
- [ ] `Category.cs` - Danh mục chi tiêu
- [ ] `Book.cs` - Sổ chi tiêu
- [ ] `BookTransaction.cs` - Giao dịch trong sổ
- [ ] `Budget.cs` - Ngân sách
- [ ] `RecurringTransaction.cs` - Giao dịch định kỳ
- [ ] `WalletTransaction.cs` - Giao dịch ví
- [ ] `SubscriptionPlan.cs` - Gói subscription
- [ ] `Subscription.cs` - Subscription của user
- [ ] `RefreshToken.cs` - Refresh token

#### 1.2.2 Enums
- [ ] `UserRole.cs` - Enum vai trò (Admin, Customer)
- [ ] `TransactionType.cs` - Enum loại giao dịch (Income, Expense)
- [ ] `SubscriptionType.cs` - Enum loại subscription (Monthly, Yearly)

#### 1.2.3 Repository Interfaces
- [ ] `IAdminRepository.cs`
- [ ] `ICustomerRepository.cs`
- [ ] `IRoleRepository.cs`
- [ ] `IPermissionRepository.cs`
- [ ] `ICategoryGroupRepository.cs`
- [ ] `ICategoryRepository.cs`
- [ ] `IBookRepository.cs`
- [ ] `IBudgetRepository.cs`
- [ ] `IRecurringTransactionRepository.cs`
- [ ] `IWalletTransactionRepository.cs`
- [ ] `ISubscriptionRepository.cs`
- [ ] `ISubscriptionPlanRepository.cs`
- [ ] `IRefreshTokenRepository.cs`

---

### 1.3 Application Layer (DDD.Application)

#### 1.3.1 Auth Module
**DTOs:**
- [ ] `LoginRequest.cs`
- [ ] `RegisterRequest.cs`
- [ ] `TokenResponse.cs`
- [ ] `RefreshTokenRequest.cs`
- [ ] `ForgotPasswordRequest.cs`
- [ ] `ResetPasswordRequest.cs`

**Services:**
- [ ] `IAuthService.cs` - Interface
- [ ] `AuthService.cs` - Implementation cho Admin
- [ ] `ICustomerAuthService.cs` - Interface
- [ ] `CustomerAuthService.cs` - Implementation cho Customer

#### 1.3.2 Admin Module
**DTOs:**
- [ ] `AdminDto.cs`
- [ ] `CreateAdminRequest.cs`
- [ ] `UpdateAdminRequest.cs`
- [ ] `AdminPagedResult.cs`

**Services:**
- [ ] `IAdminService.cs` - Interface
- [ ] `AdminService.cs` - Implementation

#### 1.3.3 Customer Module
**DTOs:**
- [ ] `CustomerDto.cs`
- [ ] `CreateCustomerRequest.cs`
- [ ] `UpdateCustomerRequest.cs`
- [ ] `CustomerPagedResult.cs`

**Services:**
- [ ] `ICustomerService.cs` - Interface
- [ ] `CustomerService.cs` - Implementation

#### 1.3.4 Role Module
**DTOs:**
- [ ] `RoleDto.cs`
- [ ] `CreateRoleRequest.cs`
- [ ] `UpdateRoleRequest.cs`
- [ ] `SetRolePermissionsRequest.cs`

**Services:**
- [ ] `IRoleService.cs` - Interface
- [ ] `RoleService.cs` - Implementation

#### 1.3.5 Permission Module
**DTOs:**
- [ ] `PermissionDto.cs`

**Services:**
- [ ] `IPermissionService.cs` - Interface
- [ ] `PermissionService.cs` - Implementation

#### 1.3.6 Category Module
**DTOs:**
- [ ] `CategoryGroupDto.cs`
- [ ] `CategoryDto.cs`
- [ ] `CreateCategoryGroupRequest.cs`
- [ ] `UpdateCategoryGroupRequest.cs`
- [ ] `CreateCategoryRequest.cs`
- [ ] `UpdateCategoryRequest.cs`
- [ ] `CategoryPagedResult.cs`
- [ ] `CategoryGroupPagedResult.cs`

**Services:**
- [ ] `ICategoryService.cs` - Interface
- [ ] `CategoryService.cs` - Implementation

#### 1.3.7 Book Module
**DTOs:**
- [ ] `BookDto.cs`
- [ ] `CreateBookRequest.cs`
- [ ] `UpdateBookRequest.cs`

**Services:**
- [ ] `IBookService.cs` - Interface
- [ ] `BookService.cs` - Implementation

#### 1.3.8 BookBudget Module
**DTOs:**
- [ ] `BudgetDto.cs`
- [ ] `CreateBudgetRequest.cs`
- [ ] `UpdateBudgetRequest.cs`

**Services:**
- [ ] `IBudgetService.cs` - Interface
- [ ] `BudgetService.cs` - Implementation

#### 1.3.9 BookTransaction Module
**DTOs:**
- [ ] `BookTransactionDto.cs`
- [ ] `CreateBookTransactionRequest.cs`

#### 1.3.10 Recurring Module
**Services:**
- [ ] `IRecurringTransactionService.cs` - Interface
- [ ] `RecurringTransactionService.cs` - Implementation

#### 1.3.11 Subscription Module
**DTOs:**
- [ ] `SubscriptionPlanDto.cs`
- [ ] `SubscriptionDto.cs`
- [ ] `SubscriptionListRequest.cs`
- [ ] `SubscriptionPagedResult.cs`

**Services:**
- [ ] `ISubscriptionPlanService.cs` - Interface
- [ ] `SubscriptionPlanService.cs` - Implementation
- [ ] `ISubscriptionService.cs` - Interface
- [ ] `SubscriptionService.cs` - Implementation

#### 1.3.12 Payment Module
**DTOs:**
- [ ] `CreatePaymentIntentRequest.cs`
- [ ] `PaymentIntentResponse.cs`
- [ ] `VerifyPaymentRequest.cs`

**Services:**
- [ ] `IPaymentService.cs` - Interface
- [ ] `PaymentService.cs` - Implementation (Stripe integration)

---

### 1.4 Infrastructure Layer (DDD.Infrastructure)

#### 1.4.1 Data Layer
- [ ] `AppDbContext.cs` - Main DbContext
- [ ] `Configurations/` - EntityTypeConfiguration cho từng entity

#### 1.4.2 Repositories
- [ ] `AdminRepository.cs`
- [ ] `CustomerRepository.cs`
- [ ] `RoleRepository.cs`
- [ ] `PermissionRepository.cs`
- [ ] `CategoryGroupRepository.cs`
- [ ] `CategoryRepository.cs`
- [ ] `BookRepository.cs`
- [ ] `BudgetRepository.cs`
- [ ] `RecurringTransactionRepository.cs`
- [ ] `WalletTransactionRepository.cs`
- [ ] `SubscriptionRepository.cs`
- [ ] `SubscriptionPlanRepository.cs`
- [ ] `RefreshTokenRepository.cs`

#### 1.4.3 Auth Infrastructure
- [ ] `PermissionAuthorizationFilter.cs` - Authorization filter
- [ ] `PermissionHandler.cs` - Permission authorization handler
- [ ] `JwtService.cs` - JWT token generation/validation
- [ ] `PasswordHasher.cs` - Password hashing

#### 1.4.4 Services
- [ ] `EmailService.cs` - Email sending (MailKit)

---

### 1.5 HttpApi.Host Layer

#### 1.5.1 Entry Point
- [ ] `Program.cs` - Main entry point với DI setup
- [ ] `appsettings.json` - Configuration
- [ ] `appsettings.Development.json` - Dev configuration

#### 1.5.2 Controllers
- [ ] `AuthController.cs` - `/api/auth/*`
- [ ] `CustomersController.cs` - `/api/customers/*`
- [ ] `CategoriesController.cs` - `/api/categories/*`
- [ ] `RolesController.cs` - `/api/roles/*`
- [ ] `BooksController.cs` - `/api/books/*`
- [ ] `BudgetsController.cs` - `/api/budgets/*`
- [ ] `RecurringController.cs` - `/api/recurring/*`
- [ ] `SubscriptionsController.cs` - `/api/subscriptions/*`
- [ ] `PaymentsController.cs` - `/api/payments/*`

#### 1.5.3 Middleware & Configuration
- [ ] CORS configuration
- [ ] JWT Authentication middleware
- [ ] Permission Authorization filter
- [ ] Error handling middleware
- [ ] Swagger/OpenAPI setup

---

### 1.6 Database & Migrations

- [ ] Tạo PostgreSQL database `supperapp`
- [ ] Set password cho postgres user
- [ ] `dotnet ef migrations add InitialCreate`
- [ ] `dotnet ef database update`
- [ ] Seed data (roles, default categories)

---

## PHẦN 2: FLUTTER MOBILE APP

### 2.1 Project Setup
- [ ] `flutter create money_app`
- [ ] Cấu hình pubspec.yaml (dependencies)
- [ ] Setup folder structure (Clean Architecture)
- [ ] Setup dependency injection (get_it)

### 2.2 Core Layer
- [ ] `core/di/injection.dart` - Dependency injection
- [ ] `core/network/api_client.dart` - HTTP client
- [ ] `core/theme/app_theme.dart` - App theme
- [ ] `core/constants/` - Constants
- [ ] `core/utils/` - Utilities
- [ ] `core/error/` - Error handling

### 2.3 Auth Feature
#### Data Layer
- [ ] `AuthRemoteDataSource.cs`
- [ ] `AuthRepositoryImpl.cs`
- [ ] `UserModel.dart`

#### Domain Layer
- [ ] `User.dart` - Entity
- [ ] `AuthRepository.dart` - Interface

#### Presentation Layer
- [ ] `AuthCubit.dart`
- [ ] `AuthState.dart`
- [ ] `LoginPage.dart`
- [ ] `RegisterPage.dart`

### 2.4 Home/Dashboard Feature
- [ ] `MainPage.dart` - Main dashboard
- [ ] `BalanceCard.dart` - Balance display
- [ ] `MyWalletsSection.dart` - Wallets list
- [ ] `MonthReportSection.dart` - Monthly report
- [ ] `RecentTransactionsSection.dart` - Recent transactions

### 2.5 Wallet Feature
#### Data Layer
- [ ] `WalletRemoteDataSource.dart`
- [ ] `WalletRepositoryImpl.dart`
- [ ] `WalletModel.dart`

#### Domain Layer
- [ ] `Wallet.dart` - Entity
- [ ] `WalletRepository.dart` - Interface
- [ ] `GetWalletsUseCase.dart`

#### Presentation Layer
- [ ] `WalletCubit.dart`
- [ ] `WalletState.dart`
- [ ] `WalletPage.dart`

### 2.6 Category Feature
- [ ] `CategoryRemoteDataSource.dart`
- [ ] `CategoryRepositoryImpl.dart`
- [ ] `CategoryModel.dart`
- [ ] `CategoryEntity.dart`
- [ ] `CategoryCubit.dart`
- [ ] `CategoryState.dart`
- [ ] `CategoryPage.dart`

### 2.7 Book Feature (Sổ Chi Tiêu)
- [ ] `BookRemoteDataSource.dart`
- [ ] `BookRepositoryImpl.dart`
- [ ] `BookModel.dart`
- [ ] `BookEntity.dart`
- [ ] `BookCubit.dart`
- [ ] `BooksPage.dart`
- [ ] `BookDetailPage.dart`

### 2.8 Budget Feature
- [ ] `BudgetRemoteDataSource.dart`
- [ ] `BudgetRepositoryImpl.dart`
- [ ] `BudgetModel.dart`
- [ ] `BudgetCubit.dart`
- [ ] `BudgetPage.dart`

### 2.9 Transaction Feature
- [ ] `TransactionRemoteDataSource.dart`
- [ ] `TransactionRepositoryImpl.dart`
- [ ] `TransactionModel.dart`
- [ ] `TransactionCubit.dart`
- [ ] `AddTransactionPage.dart`
- [ ] `SearchFilterPage.dart`

### 2.10 Recurring Feature
- [ ] `RecurringRemoteDataSource.dart`
- [ ] `RecurringRepositoryImpl.dart`
- [ ] `RecurringModel.dart`
- [ ] `RecurringCubit.dart`
- [ ] `RecurringPage.dart`

### 2.11 Subscription/Payment Feature
- [ ] `SubscriptionRemoteDataSource.dart`
- [ ] `SubscriptionRepositoryImpl.dart`
- [ ] `IapService.dart` - In-App Purchase
- [ ] `StripePaymentService.dart` - Stripe integration
- [ ] `SubscriptionCubit.dart`
- [ ] `ProUpgradePage.dart`

### 2.12 Profile Feature
- [ ] `ProfileRemoteDataSource.dart`
- [ ] `ProfileRepositoryImpl.dart`
- [ ] `ProfileCubit.dart`
- [ ] `ProfilePage.dart`

### 2.13 Reports Feature
- [ ] `ReportsRemoteDataSource.dart`
- [ ] `ReportsRepositoryImpl.dart`
- [ ] `ReportsCubit.dart`
- [ ] `ReportsPage.dart`

### 2.14 Settings Feature
- [ ] `SettingsCubit.dart`
- [ ] `SettingsPage.dart`

### 2.15 Build & Test
- [ ] `flutter pub get`
- [ ] `flutter analyze`
- [ ] `flutter build ios --simulator --no-codesign`
- [ ] Test trên iOS Simulator

---

## PHẦN 3: WEB ADMIN (Next.js)

### 3.1 Project Setup
- [ ] `npx create-next-app@latest web-admin`
- [ ] Cấu hình Tailwind CSS
- [ ] Cấu hình TypeScript
- [ ] Setup folder structure

### 3.2 Layout & Navigation
- [ ] `app/layout.tsx` - Root layout
- [ ] `app/(auth)/layout.tsx` - Auth layout
- [ ] `app/(dashboard)/layout.tsx` - Dashboard layout
- [ ] Sidebar navigation
- [ ] Header component

### 3.3 Auth Pages
- [ ] `app/(auth)/login/page.tsx`
- [ ] Auth API routes
- [ ] JWT token management
- [ ] Protected routes

### 3.4 Dashboard Page
- [ ] `app/(dashboard)/page.tsx`
- [ ] Stats cards
- [ ] Charts (revenue, users)
- [ ] Recent activities

### 3.5 User Management
- [ ] `app/(dashboard)/users/page.tsx` - User list
- [ ] `app/(dashboard)/users/[id]/page.tsx` - User detail
- [ ] User CRUD API routes
- [ ] Search & filter

### 3.6 Transaction Management
- [ ] `app/(dashboard)/transactions/page.tsx`
- [ ] Transaction list
- [ ] Filter by date, type, status
- [ ] Export to CSV/Excel

### 3.7 Category Management
- [ ] `app/(dashboard)/categories/page.tsx`
- [ ] Category CRUD
- [ ] Category group management

### 3.8 Book Management
- [ ] `app/(dashboard)/books/page.tsx`
- [ ] Book list & detail

### 3.9 Subscription Management
- [ ] `app/(dashboard)/subscriptions/page.tsx`
- [ ] Subscription plans
- [ ] User subscriptions

### 3.10 Settings
- [ ] `app/(dashboard)/settings/page.tsx`
- [ ] System settings
- [ ] Email settings

---

## PHẦN 4: TESTING

### 4.1 Backend Testing
- [ ] Unit tests cho Services
- [ ] Integration tests cho Controllers
- [ ] Test database setup

### 4.2 Mobile App Testing
- [ ] Widget tests
- [ ] Integration tests
- [ ] Test trên iOS Simulator
- [ ] Test trên Android Emulator

### 4.3 Web Admin Testing
- [ ] Unit tests
- [ ] E2E tests (Playwright/Cypress)

---

## PHẦN 5: DEPLOYMENT

### 5.1 Backend Deployment
- [ ] Docker container
- [ ] PostgreSQL production setup
- [ ] Environment variables
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] Deploy to cloud (AWS/GCP/Azure)

### 5.2 Mobile App Deployment
- [ ] iOS App Store submission
- [ ] Apple Developer account setup
- [ ] Code signing
- [ ] TestFlight beta

### 5.3 Web Admin Deployment
- [ ] Vercel/Netlify deployment
- [ ] Environment variables
- [ ] CI/CD pipeline

---

## Progress Tracker

### Backend API
| Module | Entities | Services | Controllers | Status |
|--------|----------|----------|-------------|--------|
| Auth | 3 | 3 | 1 | ⬜ |
| Admin | 1 | 1 | 0 | ⬜ |
| Customer | 1 | 1 | 1 | ⬜ |
| Role | 1 | 1 | 1 | ⬜ |
| Permission | 1 | 1 | 0 | ⬜ |
| Category | 2 | 1 | 1 | ⬜ |
| Book | 2 | 1 | 1 | ⬜ |
| Budget | 1 | 1 | 1 | ⬜ |
| Subscription | 2 | 2 | 1 | ⬜ |
| Payment | 0 | 1 | 1 | ⬜ |

### Flutter App
| Feature | Data | Domain | Presentation | Status |
|---------|------|--------|-------------|--------|
| Auth | ⬜ | ⬜ | ⬜ | ⬜ |
| Home | - | - | ⬜ | ⬜ |
| Wallet | ⬜ | ⬜ | ⬜ | ⬜ |
| Category | ⬜ | ⬜ | ⬜ | ⬜ |
| Book | ⬜ | ⬜ | ⬜ | ⬜ |
| Budget | ⬜ | ⬜ | ⬜ | ⬜ |
| Transaction | ⬜ | ⬜ | ⬜ | ⬜ |
| Recurring | ⬜ | ⬜ | ⬜ | ⬜ |
| Subscription | ⬜ | ⬜ | ⬜ | ⬜ |
| Profile | ⬜ | ⬜ | ⬜ | ⬜ |
| Reports | ⬜ | ⬜ | ⬜ | ⬜ |
| Settings | - | - | ⬜ | ⬜ |

### Web Admin
| Feature | Status |
|---------|--------|
| Setup | ⬜ |
| Auth | ⬜ |
| Dashboard | ⬜ |
| Users | ⬜ |
| Transactions | ⬜ |
| Categories | ⬜ |
| Books | ⬜ |
| Subscriptions | ⬜ |
| Settings | ⬜ |

---

## Priority Order (Top → Bottom)

### Phase 1: Backend Foundation
1. Tạo solution và project structure
2. Shared libraries
3. Domain entities
4. Repository interfaces
5. EF Core setup
6. Database migrations

### Phase 2: Core Modules
1. Auth (Admin + Customer)
2. Category (CategoryGroup + Category)
3. Customer profile

### Phase 3: Business Modules
1. Book (sổ chi tiêu)
2. BookTransaction (giao dịch trong sổ)
3. Budget (ngân sách)
4. Recurring (giao dịch định kỳ)

### Phase 4: Payment & Subscription
1. Subscription plans
2. Stripe integration
3. In-App Purchase

### Phase 5: Flutter App
1. Setup & core
2. Auth
3. Home/Dashboard
4. All features (Wallet, Category, Book, etc.)
5. Payment integration

### Phase 6: Web Admin
1. Setup
2. Auth
3. Dashboard
4. User management
5. Transaction management

### Phase 7: Polish & Launch
1. Testing
2. Bug fixes
3. Performance optimization
4. Documentation
5. Deployment

---

## Notes

- **Database:** PostgreSQL (Host: localhost, Port: 5432)
- **JWT Secret:** Cần đặt trong appsettings.json
- **CORS:** Allow all origins cho development
- **Stripe:** Cần API keys từ Stripe dashboard
- **Firebase:** Cần Firebase Admin SDK credentials