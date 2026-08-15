# Next.js Modular Architecture Guide

> Kiến trúc tổ chức source code theo hướng Module/Feature dành cho dự án sử dụng Next.js App Router.

---

# Mục tiêu của kiến trúc này

Kiến trúc module giúp:

- Dễ mở rộng dự án lớn
- Tách biệt business logic
- Dễ maintain
- Dễ onboarding team
- Tránh code bị phân tán
- Giảm coupling giữa các feature
- Tăng khả năng tái sử dụng

Phù hợp với:

- SaaS
- Admin Dashboard
- CRM
- ERP
- Workflow System
- E-commerce
- Large Scale Frontend

---

# Cấu trúc thư mục đề xuất

```bash
src/
│
├── app/
│
├── modules/
│
├── shared/
│
├── core/
│
├── styles/
│
├── configs/
│
├── types/
│
└── middleware.ts
```

---

# 1. app/

Chỉ chứa routing của Next.js App Router.

```bash
app/
├── layout.tsx
├── page.tsx
│
├── login/
│   └── page.tsx
│
├── dashboard/
│   └── page.tsx
│
└── api/
```

## Quy tắc

app chỉ nên chứa:

- route
- layout
- loading
- error
- template
- metadata

KHÔNG nên chứa:

- business logic
- api logic
- form validation
- state management
- reusable component lớn

---

## Ví dụ

```tsx
// app/login/page.tsx

import { LoginPage } from '@/modules/auth';

export default function Page() {
  return <LoginPage />;
}
```

---

# 2. modules/

Đây là phần quan trọng nhất.

Mỗi module đại diện cho:

- 1 business domain
- 1 feature
- 1 bounded context

Ví dụ:

```bash
modules/
├── auth/
├── users/
├── products/
├── orders/
└── payments/
```

---

# Cấu trúc bên trong module

Ví dụ module auth:

```bash
modules/
└── auth/
    │
    ├── api/
    │
    ├── components/
    │
    ├── hooks/
    │
    ├── schemas/
    │
    ├── services/
    │
    ├── store/
    │
    ├── types/
    │
    ├── utils/
    │
    ├── pages/
    │
    ├── constants/
    │
    ├── index.ts
    │
    └── README.md
```

---

# 2.1 api/

Chứa các hàm gọi API.

```bash
api/
├── login.api.ts
├── register.api.ts
└── refresh-token.api.ts
```

Ví dụ:

```ts
import { http } from '@/shared/lib/http';

export async function loginApi(payload: LoginPayload) {
  return http.post('/auth/login', payload);
}
```

---

# 2.2 components/

Component chỉ thuộc module này.

```bash
components/
├── LoginForm.tsx
├── LoginButton.tsx
└── SocialLogin.tsx
```

Không dùng chung ngoài module.

---

# 2.3 hooks/

Custom hooks của module.

```bash
hooks/
├── useLogin.ts
├── useRegister.ts
└── useRefreshToken.ts
```

Ví dụ:

```ts
export function useLogin() {
  const mutation = useMutation({
    mutationFn: loginApi,
  });

  return mutation;
}
```

---

# 2.4 schemas/

Validation schema.

Khuyến nghị dùng:

- Zod

```bash
schemas/
└── login.schema.ts
```

Ví dụ:

```ts
import { z } from 'zod';

export const loginSchema = z.object({
  email: z.email(),
  password: z.string().min(6),
});
```

---

# 2.5 services/

Business logic.

Ví dụ:

```bash
services/
├── auth.service.ts
└── token.service.ts
```

Service sẽ xử lý:

- mapping data
- token
- permission
- transform response
- business rules

---

# 2.6 store/

State management.

Khuyến nghị:

- Zustand
- Redux Toolkit

Ví dụ:

```bash
store/
└── auth.store.ts
```

---

# 2.7 types/

Typescript types.

```bash
types/
├── auth.type.ts
└── login.type.ts
```

---

# 2.8 utils/

Helper chỉ dùng trong module.

Ví dụ:

```bash
utils/
├── format-user.ts
└── validate-token.ts
```

---

# 2.9 pages/

UI page thực tế.

```bash
pages/
└── LoginPage.tsx
```

Ví dụ:

```tsx
export function LoginPage() {
  return (
    <div>
      <LoginForm />
    </div>
  );
}
```

---

# 2.10 constants/

Các constant nội bộ module.

```bash
constants/
├── auth-role.ts
└── auth-permission.ts
```

---

# 2.11 index.ts

Public API của module.

```ts
export * from './pages/LoginPage';
```

=> giúp import clean hơn.

---

# 3. shared/

Code dùng chung toàn hệ thống.

```bash
shared/
│
├── components/
├── ui/
├── hooks/
├── lib/
├── utils/
├── types/
└── constants/
```

---

# 3.1 shared/components/

Reusable component.

Ví dụ:

```bash
components/
├── DataTable/
├── Modal/
├── Form/
└── EmptyState/
```

---

# 3.2 shared/ui/

Design System.

Ví dụ:

```bash
ui/
├── button.tsx
├── input.tsx
├── dialog.tsx
└── card.tsx
```

Thường kết hợp:

- shadcn/ui
- Radix UI

---

# 3.3 shared/lib/

Library wrapper.

Ví dụ:

```bash
lib/
├── axios.ts
├── react-query.ts
├── dayjs.ts
└── socket.ts
```

---

# 3.4 shared/hooks/

Hook global.

Ví dụ:

```bash
hooks/
├── useDebounce.ts
├── usePagination.ts
└── useDisclosure.ts
```

---

# 4. core/

Phần nền tảng hệ thống.

```bash
core/
│
├── providers/
├── guards/
├── layouts/
├── middleware/
├── auth/
├── permissions/
└── i18n/
```

---

# 4.1 providers/

Global providers.

Ví dụ:

```tsx
<QueryClientProvider>
<ThemeProvider>
<AuthProvider>
```

---

# 4.2 guards/

Permission guard.

Ví dụ:

```tsx
<AuthGuard>
<RoleGuard>
```

---

# 4.3 layouts/

Application layouts.

Ví dụ:

```bash
layouts/
├── DashboardLayout.tsx
└── AuthLayout.tsx
```

---

# 5. configs/

Cấu hình hệ thống.

```bash
configs/
├── env.ts
├── app.ts
└── navigation.ts
```

---

# 6. styles/

Global styles.

```bash
styles/
├── globals.css
├── variables.css
└── tailwind.css
```

---

# 7. types/

Global types.

```bash
types/
├── api.ts
├── pagination.ts
└── response.ts
```

---

# Best Practices

---

# 1. Không import chéo module

❌ BAD

```ts
modules/auth -> import modules/user
```

Nên:

- dùng shared
- hoặc abstraction

---

# 2. Module phải độc lập

Mỗi module nên có thể:

- tách riêng
- refactor riêng
- test riêng

---

# 3. Không để business logic trong component

❌ BAD

```tsx
const handleSubmit = async () => {
  // api call
  // token logic
  // mapping
};
```

✅ GOOD

```tsx
const { login } = useLogin();
```

---

# 4. Không để API call trực tiếp trong page

❌ BAD

```tsx
await axios.post(...)
```

✅ GOOD

```tsx
authService.login()
```

---

# 5. Dùng barrel export

```ts
export * from './components';
export * from './hooks';
```

---

# 6. Tách rõ:

| Layer | Responsibility |
|---|---|
| UI | Render |
| Hook | State/UI Logic |
| Service | Business Logic |
| API | HTTP Request |
| Store | Global State |

---

# Recommended Stack

---

# Form

- React Hook Form

# Validation

- Zod

# State Management

- Zustand

# Server State

- TanStack Query

# HTTP Client

- Axios

# UI

- shadcn/ui
- TailwindCSS

# Table

- TanStack Table

---

# Ví dụ luồng hoạt động

```text
Page
 ↓
Component
 ↓
Hook
 ↓
Service
 ↓
API
 ↓
Backend
```

---

# Ví dụ thực tế

```text
LoginPage
 ↓
LoginForm
 ↓
useLogin
 ↓
authService.login
 ↓
loginApi
 ↓
POST /auth/login
```

---

# Khi nào KHÔNG nên dùng kiến trúc này

Không phù hợp nếu:

- landing page nhỏ
- blog đơn giản
- MVP cực nhỏ
- project demo

Vì sẽ bị over-engineering.

---

# Kết luận

Kiến trúc Modular Feature-Based giúp:

- scale tốt
- maintain dễ
- clean code hơn
- tách business rõ ràng
- team work hiệu quả hơn

Đây là kiến trúc rất phổ biến trong:

- enterprise frontend
- SaaS system
- dashboard lớn
- production application hiện đại

---