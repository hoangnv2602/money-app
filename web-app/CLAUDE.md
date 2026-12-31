@AGENTS.md

# web-app/ — Next.js 16 + React 19

Bản web cho **người dùng cuối**, dùng chung API và tài khoản với app `money_app/`. Trang quản trị là
`web-admin-module/`, đừng lẫn hai bên: ở đây không gọi được route theo `customerId`.

## Lệnh

```bash
yarn dev          # :3001, API mặc định http://localhost:5177 (đổi bằng NEXT_PUBLIC_API_URL)
yarn typecheck && yarn lint && yarn test && yarn build
```

Đổi cổng hay tên miền thì phải thêm vào `Cors:AllowedOrigins` bên `api/`, không thì mọi lời gọi đều hỏng.

## Web không tự tính tiền

Số dư, tổng thu chi, số đã tiêu, phần trăm đều **lấy nguyên từ API**. App phải có bản tính riêng vì chạy
được lúc mất mạng; web thì không, nên thêm một bản tính ở đây chỉ là thêm một chỗ để lệch. Màn nào cần con
số API chưa trả thì thêm vào API.

Loại tiền của giao dịch nằm ở **ví**, không có trong `TransactionDto`. Chưa biết thì để trống, đừng đoán VND.

## Tổ chức

- `src/modules/<tên>/`: `<tên>.api.ts` (kiểu dữ liệu khớp DTO, hook query/mutation), component, trang.
  Import chéo module thì đi qua `index.ts`. File có hook phải khai `"use client"`: `index.ts` được trang ở
  server import vào.
- `src/shared/`: `lib/http.ts`, `lib/session.ts`, component và hàm dùng chung.
- `src/app/**/page.tsx` chỉ đặt tiêu đề và dựng component trang.

## Cần biết

- **Refresh token dùng một lần.** Hai lời gọi (kể cả ở hai tab) cùng gửi một token là lời gọi sau mất phiên,
  nên `refresh()` khoá bằng `navigator.locks`. Đừng gọi `/auth/refresh` ở chỗ khác.
- **Bộ lọc nằm trên địa chỉ trang** (`useUrlFilters`), để tải lại và nút Back ra đúng thứ đang xem.
- **Ghi xong thì làm mới mọi query**, vì một giao dịch đổi cả số dư, ngân sách lẫn báo cáo.
- Ô số tiền: phím chấm với VND là ngăn hàng nghìn, với tiền khác là phần lẻ. Xem `parseAmountInput`.
- Màu lấy từ `styles/globals.css`, khớp `AppTheme` của app. Thẻ dùng `Card` (bóng nhẹ, không viền), mục có tiêu đề nằm ngoài thẻ dùng `Section`. Icon danh mục khớp `category_icons.dart`.
- Chữ hiển thị bằng tiếng Việt. Lỗi hiện nguyên `error.message` của API.
