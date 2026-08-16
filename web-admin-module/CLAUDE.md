@AGENTS.md

# web-admin-module/ — Next.js 16 + React 19

Trang quản trị. TanStack Query cho dữ liệu server, Zustand cho state client, react-hook-form + Zod cho
form, Tailwind + shadcn/Radix cho giao diện, SignalR cho thông báo realtime.

## Lệnh

```bash
yarn dev          # Yarn 4, đừng dùng npm/pnpm — lockfile là yarn.lock
yarn typecheck    # tsc --noEmit
yarn lint
yarn build
```

API mặc định ở `http://localhost:5177`, đổi bằng `NEXT_PUBLIC_API_URL` (xem `src/configs/constants.ts`).

## Một module gồm những gì

```
src/modules/<tên>/
├── components/    # component riêng của module
├── hooks/         # useXxx (query) + useXxxMutations (mutation)
├── schemas/       # Zod
├── types/
├── utils/
└── index.ts       # nơi duy nhất module này được import từ bên ngoài
```

Import chéo module thì đi qua `index.ts`, đừng trỏ sâu vào đường dẫn nội bộ.

## Cần biết

**Response của API bọc trong `{ success, data, error, meta }`** — xem `CLAUDE.md` ở thư mục gốc.

**Admin gọi được các route theo `customerId`** (ví dụ `/api/wallets/customer/{id}`) vì token có role
`Admin`; app người dùng cuối thì không. Đừng bê pattern của app sang đây và ngược lại.

**Còn sót khái niệm `Book` đã bị xoá:** `src/modules/dashboard/types/index.ts` vẫn khai `totalBooks` và
`DashboardPage.tsx` vẫn hiển thị nó. API không còn trả trường này nên ô đó luôn hiện `0`. Sửa khi nào
động tới dashboard.
