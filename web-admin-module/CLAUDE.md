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

## Chữ hiển thị

Viết **tiếng Việt**. Hai giá trị là dữ liệu chứ không phải chữ, đừng dịch: `"All"`/`"Custom"` của vai trò, và tên `module` của
quyền (ô lọc gửi lại đúng tên đó; muốn hiện thì qua `moduleLabel()`).

## Form

**Ô nhập sai thì `aria-invalid` lo phần hiển thị.** `Input`, `SelectTrigger` và
`NativeSelect` đều có sẵn class `aria-invalid:` cho viền đỏ + vầng đỏ, nên field chỉ cần
truyền `aria-invalid={!!form.formState.errors.<field>}`. Đừng tự thêm class đỏ tại chỗ:
class `focus-visible` sẽ ghi đè và bấm vào ô là viền đỏ biến mất.

**`<select>` thô dùng `NativeSelect` ở `shared/ui/native-select.tsx`**, đừng tự viết class.
Ba form từng mỗi form một chuỗi class riêng — cái `h-9`, cái `h-10`, ring lúc 1px lúc 2px.

**Form nào có nhiều field thì dùng react-hook-form + Zod**, một schema cho cả tạo và sửa.
Hai schema với hai hình dạng khác nhau buộc component nhận union của hai kiểu, và trên
union thì `errors.<field>` của field chỉ có ở một nhánh sẽ không tồn tại — đó là lỗi type
đã xảy ra ở cả `RoleForm` và `AdminUserDialog`.

**Form trong hộp thoại phải nằm bên trong `DialogContent`, ở một component riêng** (xem `CategoryDialog`). Gọi `useForm` ngay ở
component chứa `<Dialog>` thì `defaultValues` chỉ được đọc lúc mở trang: bấm Sửa ra form trống. Bốn form từng hỏng kiểu đó.

**Ô số không bắt buộc đừng dùng `valueAsNumber`**: để trống thành `NaN`, Zod chặn mà không hiện lỗi. Dùng `setValueAs`.

`ForgotPasswordForm`, `ResetPasswordForm` và `ProfilePage` vẫn dùng `useState` với một
biến `error` chung, chưa chuyển sang react-hook-form.

## Giao diện giống app

Màu, font Roboto và kiểu thẻ (bo 16px, bóng nhẹ, không viền) lấy theo `AppTheme` bên `money_app/`, khai ở
`src/styles/globals.css`. Dùng token (`bg-card`, `text-primary`, `text-success`, `text-warning`,
`text-destructive`), **đừng viết `bg-white`, `text-gray-500`, `bg-green-100`**: giao diện tối sẽ ra ô trắng.
Nhãn trạng thái là chữ màu trên nền cùng màu 10%. Trang chưa đăng nhập dùng chung `AuthShell`.

## Cần biết

**Trang mới thì khai `permission` trong `NAV_ITEMS`** và thêm vào `src/proxy.ts`. Ẩn menu chỉ cho gọn, việc chặn nằm ở server.

**API trả cho quản trị cả danh mục riêng của từng khách hàng**, nên trang danh mục phải lọc `isSystem`. Hình danh mục vẽ bằng `CategoryIcon`.

**Khoá khách hàng gọi `PUT /customers/{id}/status`**, không đi chung với sửa hồ sơ. Máy đang đăng nhập bị đẩy ra khi phiên hết hạn (tối đa 60 phút).

**Response của API bọc trong `{ success, data, error, meta }`** — xem `CLAUDE.md` ở thư mục gốc.

**Admin gọi được các route theo `customerId`** (ví dụ `/api/wallets/customer/{id}`) vì token có role
`Admin`; app người dùng cuối thì không. Đừng bê pattern của app sang đây và ngược lại.

**`shared/lib/http.ts` đọc token từ `@/modules/auth/store`** — tầng shared phụ thuộc vào
một module, ngược chiều mong đợi. Chạy được vì store không import ngược lại http, nhưng
đừng làm cho vòng phụ thuộc đó sâu thêm.
