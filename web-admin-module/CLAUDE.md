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
├── api/<tên>.api.ts   # gọi HTTP, xuất một object: rolesApi.getAll / .create / ...
├── components/        # component riêng của module
├── hooks/             # useXxx (query) + useXxxMutations (mutation)
├── pages/             # component trang; app/**/page.tsx chỉ render lại nó
├── schemas/           # Zod
├── types/             # khớp DTO bên api/src/DDD.Application.Contracts/
├── utils/             # hàm thuần: format nhãn, màu badge
└── index.ts           # nơi duy nhất module này được import từ bên ngoài
```

**Chỉ tạo folder khi thật sự có nội dung.** `profile` và `settings` từng có sẵn sáu
folder rỗng, làm mọi người tưởng module đó phức tạp hơn thực tế.

**Không có tầng `services/`.** Các `XxxService` cũ chỉ là chỗ chứa hàm format nhãn và
màu badge — không có state, không có phụ thuộc — nên chúng là `utils/`. Bọc chúng trong
class rồi export một singleton chỉ thêm một lớp `xxxService.` phải gõ.

**Tầng `api/` một object cho cả module.** Query string dựng bằng `withQuery` ở
`shared/lib/query.ts`, đừng tự viết lại `URLSearchParams` — mỗi bản viết tay lại quên
một luật khác nhau (giá trị `"all"` của ô lọc, chuỗi rỗng, số 0).

**Import chéo module thì đi qua `index.ts`**, đừng trỏ sâu vào đường dẫn nội bộ. Trong
cùng một module thì trỏ sâu là bình thường.

**`types/` phải khớp DTO bên `api/`.** `RoleDto` từng thiếu `type`/`isAllAccess` và
`PermissionDto` thì bị gán thêm `canView`/`canCreate`/... vốn chưa bao giờ tồn tại —
`yarn typecheck` khi đó hỏng 28 chỗ.

**Module `permissions` chỉ đọc.** API không có `POST`/`PUT`/`DELETE` cho quyền (quyền do
`PermissionDefinitions` bên `api/` khai và seeder ghi vào DB). Đừng thêm lại đường ghi.

## Cần biết

**Response của API bọc trong `{ success, data, error, meta }`** — xem `CLAUDE.md` ở thư mục gốc.

**Admin gọi được các route theo `customerId`** (ví dụ `/api/wallets/customer/{id}`) vì token có role
`Admin`; app người dùng cuối thì không. Đừng bê pattern của app sang đây và ngược lại.

**`shared/lib/http.ts` đọc token từ `@/modules/auth/store`** — tầng shared phụ thuộc vào
một module, ngược chiều mong đợi. Chạy được vì store không import ngược lại http, nhưng
đừng làm cho vòng phụ thuộc đó sâu thêm.
