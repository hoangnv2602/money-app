# Roadmap

## Phase 1: Foundation (Tuần 1-2) ✅

### Infrastructure Setup
- [ ] Setup project structure cho cả 3 apps
- [ ] Setup .NET project với DDD pattern
- [ ] Setup Entity Framework Core + PostgreSQL
- [ ] Setup Authentication (JWT)
- [ ] Setup global error handling middleware
- [ ] Setup CI/CD pipeline (GitHub Actions) - chưa làm
- [ ] Setup logging & monitoring - chưa làm

**Status:** ✅ Hoàn thành infrastructure cơ bản

---

## Phase 2: Auth Module (Tuần 3-4) ✅

### API
- [ ] `POST /api/customersauth/register` — Đăng ký tài khoản customer
- [ ] `POST /api/customersauth/login` — Đăng nhập, trả về JWT
- [ ] `POST /api/auth/refresh-token` — Refresh token
- [ ] `POST /api/auth/logout` — Đăng xuất
- [ ] `POST /api/auth/forgot-password` — Quên mật khẩu
- [ ] `POST /api/auth/verify-otp` — Xác thực OTP

### Mobile App (Flutter)
- [ ] Setup Auth feature structure (Cubit pattern)
- [ ] Login screen + validation
- [ ] Register screen + validation
- [ ] Auth state management

**Status:** ✅ Hoàn thành Auth module cơ bản

---

## Phase 3: User Profile Module (Tuần 5-6) ✅

### API
- [ ] `GET /api/customers/{id}` — Get customer profile
- [ ] `PUT /api/customers/{id}` — Update profile
- [ ] `PUT /api/customers/{id}/password` — Đổi mật khẩu
- [ ] `PUT /api/customers/{id}/avatar` — Upload avatar

### Mobile App (Flutter)
- [ ] Profile screen
- [ ] Edit profile screen
- [ ] Avatar upload with image picker
- [ ] Change password screen (trong settings)

**Status:** ✅ Hoàn thành phần lớn profile module

---

## Phase 4: Wallet Module (Tuần 7-8) ✅

### API
- [ ] `GET /api/wallets` — Get user's wallets
- [ ] `GET /api/wallets/{id}` — Get wallet details
- [ ] `POST /api/wallets` — Create new wallet
- [ ] `PUT /api/wallets/{id}` — Update wallet (name, etc.)

### Mobile App (Flutter)
- [ ] Wallet list screen
- [ ] Wallet detail screen
- [ ] Create wallet flow
- [ ] Wallet balance display

**Status:** ✅ Hoàn thành Wallet module

---

## Phase 5: Transaction Module (Tuần 9-10) ✅

### API
- [ ] `GET /api/transactions` — List transactions (with pagination & filter)
- [ ] `GET /api/transactions/{id}` — Transaction detail
- [ ] `POST /api/transactions` — Create transaction (expense/income)
- [ ] Transaction categories

### Mobile App (Flutter)
- [ ] Transaction history screen
- [ ] Transaction detail screen
- [ ] Add transaction flow
- [ ] Search & filter transactions
- [ ] QR code generation for payment - chưa làm
- [ ] QR code scanning for payment - chưa làm

**Status:** 🟡 Core transaction hoàn thành, QR payment chưa làm

---

## Phase 6: Subscription & Payment Module (Tuần 11-12) ✅

### API
- [ ] `GET /api/subscriptions/plans` — Get subscription plans
- [ ] `GET /api/subscriptions/current` — Get current subscription
- [ ] `POST /api/subscriptions/stripe/create-intent` — Stripe payment intent
- [ ] `POST /api/subscriptions/stripe/webhook` — Stripe webhook

### Mobile App (Flutter)
- [ ] Pro upgrade page
- [ ] Stripe payment integration
- [ ] In-app purchase (IAP) integration
- [ ] Subscription status display

**Status:** ✅ Hoàn thành Subscription & Payment

---

## Phase 7: Book & Budget Module (Tuần 13-14) ✅

### API
- [ ] `GET /api/books` — Get user's books (sổ chi tiêu)
- [ ] `POST /api/books` — Create book
- [ ] `GET /api/books/{id}/budgets` — Get budgets for book
- [ ] `POST /api/books/{id}/budgets` — Create budget

### Mobile App (Flutter)
- [ ] Books list screen
- [ ] Book detail screen
- [ ] Budget screen
- [ ] Recurring transactions

**Status:** ✅ Hoàn thành Book & Budget

---

## Phase 8: Reports & Analytics (Tuần 15-16) 🟡

### API
- [ ] Report endpoints (tích hợp trong existing APIs)
- [ ] Advanced analytics API

### Mobile App (Flutter)
- [ ] Reports screen
- [ ] Charts & visualizations - cần cải thiện
- [ ] Export report to PDF - chưa làm

**Status:** 🟡 Reports cơ bản có, charts cần cải thiện

---

## Phase 9: Web Admin Dashboard (Tuần 17-18) 🔴

### Web Admin Features
- [ ] Dashboard với stats overview
- [ ] User management (CRUD + search + filter + pagination)
- [ ] Transaction management (view, filter, export)
- [ ] Wallet management (view, manual adjust)
- [ ] System settings
- [ ] Audit logs

**Status:** 🔴 Chưa bắt đầu

---

## Phase 10: Polish & Launch (Tuần 19-20) 🔴

### Final Tasks
- [ ] Code review toàn bộ codebase
- [ ] Performance optimization
- [ ] Security audit
- [ ] UAT (User Acceptance Testing)
- [ ] Bug fixes
- [ ] Documentation finalization
- [ ] App store submission (iOS + Android)
- [ ] Production deployment

**Status:** 🔴 Chưa bắt đầu

---

## Current Status Summary

| Module | API | Mobile App | Web Admin |
|--------|-----|-----------|----------|
| Auth | ✅ | ✅ | 🔴 |
| Customer/Profile | ✅ | ✅ | 🔴 |
| Wallet | ✅ | ✅ | 🔴 |
| Transaction | ✅ | ✅ | 🔴 |
| Category | ✅ | ✅ | 🔴 |
| Subscription/Payment | ✅ | ✅ | 🔴 |
| Book/Budget | ✅ | ✅ | 🔴 |
| Reports | 🟡 | 🟡 | 🔴 |
| Settings | ✅ | ✅ | 🔴 |

**Legend:** ✅ Done | 🟡 Partial | 🔴 Not started

---

## Priority Tasks

1. **Web Admin Dashboard** - Cần thiết để quản lý hệ thống
2. **QR Payment** - Thanh toán QR rất phổ biến ở Việt Nam
3. **Charts & Visualizations** - Cải thiện báo cáo
4. **Security Audit** - Kiểm tra bảo mật trước launch
5. **Performance Optimization** - Tối ưu truy vấn, cache

---

## Activity Log

| Date | Action |
|------|--------|
| 2026-05-07 | Tạo project structure (api, money_app, web-admin) |
| 2026-05-09 | Hoàn thành DDD restructure cho API |
| 2026-05-09 | Flutter iOS build thành công |
| 2026-05-09 | Update documentation files |