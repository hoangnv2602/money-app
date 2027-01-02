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
- **Ghi xong thì làm mới mọi query** (`useWrite`), vì một giao dịch đổi cả số dư, ngân sách lẫn báo cáo.
- Form trong hộp thoại dùng `FormDialog` + `FormLayout` + `DeleteButton`. Id bản ghi mới sinh một lần lúc mở form, để bấm Lưu
  lại khi mạng chập chờn không ra hai bản. Câu hỏi xoá phải nói đúng thứ sẽ mất: xoá ví là API xoá luôn giao dịch trong ví.
- Hạn mức gói lấy từ `usePlanLimits`, chỉ để báo sớm trong form; API mới là chỗ chặn thật.
- Ngày của kỳ ngân sách gửi bằng 0 giờ UTC, vì server cắt ngày theo UTC. Ngày giao dịch thì gửi mốc giờ thật.
- Ô số tiền: phím chấm với VND là ngăn hàng nghìn, với tiền khác là phần lẻ. Xem `parseAmountInput`.
- Màu lấy từ `styles/globals.css`, khớp `AppTheme` của app. Thẻ dùng `Card` (bóng nhẹ, không viền), mục có tiêu đề nằm ngoài thẻ dùng `Section`. Hình danh mục vẽ bằng `CategoryIcon`, truyền cả `name` để danh mục chưa có hình thì đoán theo tên; màu lấy từ `categoryLook`, đừng dùng màu đã lưu.
- Chữ hiển thị viết `t("câu tiếng Việt", "English text")` (`shared/lib/i18n.ts`). Câu tiếng Anh có kèm giá trị thì viết
  ``en`${plural(n, "day")} left` ``, thiếu `en` là không tra được bản dịch. Căn lề dùng `ms-`/`me-`/`start-`/`end-`. Tiêu đề trang dùng `pageTitle`, chữ dựng ở server dùng
  `serverText`. Ngôn ngữ theo cookie `lang`, chưa chọn thì theo trình duyệt. Nội dung trang chỉ vẽ ở trình duyệt (`BrowserOnly`), nên
  gọi `t` ở hằng số cấp module được. Lỗi hiện nguyên `error.message` của API.
- Tên danh mục, nhóm, gói, loại tiền có sẵn là khoá bằng tiếng Việt: hiện ra thì bọc `systemName(...)`/`currencyName(...)`, so sánh thì
  dùng tên gốc.
- Ngày và số: `formatDay`, `shortDay`, `monthLabel`, `formatMoney`, hoặc `Intl` với `LOCALE`. Đừng viết cứng `vi-VN` hay tự ghép ngày/tháng:
  người Mỹ viết tháng trước.

- Callback đưa vào `mutate(..., { onSuccess })` không chạy nếu component đã gỡ. Ghi xong là mọi query tải lại, nên đừng đặt
  `key` theo dữ liệu vừa ghi lên form đang gọi.
- Hộp thoại xoá phải nằm **ngoài** phần dựng từ danh sách: xoá xong là mọi query tải lại, hộp thoại nằm trong đó sẽ mất
  trước khi `onSuccess` kịp chạy (xem `EventPage`).
- Hoá đơn và giao dịch định kỳ chung module `recurring` và form `RuleDialog`, phân biệt bằng `isBill`.
- Mở form thêm giao dịch điền sẵn (trả hoá đơn, thu nợ) thì gọi `openNew(draft)`.
- `Month` mang theo `startDay` (ngày bắt đầu tháng, lưu theo trình duyệt): lấy tháng từ `useUrlFilters()` hoặc
  `currentMonth(useMonthStart())`, đừng tự dựng. Riêng lịch giao dịch luôn là tháng trên lịch.
- `modules/data-files/` là bản sao của phần nhập/xuất bên app: file bên này xuất thì bên kia phải nhập lại được. File ở đó trừ
  trang và `files.api.ts` là hàm thuần, import bằng đường dẫn tương đối có đuôi `.ts` để `yarn test` chạy được.
- Lịch gom ngày ở server theo múi giờ máy (`X-Time-Zone`), nên danh sách của một ngày cắt bằng `dayStart`/`dayEnd`.
- Module sự kiện không import module giao dịch, vì form giao dịch đã cần danh sách sự kiện. Trang chi tiết ghép hai bên ở `app/`.

- Ô chọn danh mục lấy danh sách qua `useCategoryOptions()`, để theo đúng cách xếp người dùng chọn.
- Tỉ giá (`shared/lib/exchangeRate.ts`) chỉ để điền sẵn ô số tiền, không dùng để cộng số đã lưu.
- Từ khoá đoán danh mục nằm ở `transactions/guessCategory.ts`, dùng chung cho form và nhập file.
- Trang báo cáo: client chỉ tính **mốc ngày** (`reportPeriod.ts`), số tiền lấy từ `/transactions/report` và `/transactions/cash-flow`.
  Biểu đồ vẽ thu hướng lên, chi hướng xuống vì xanh và đỏ của app không phân biệt được với người mù màu.

Ảnh của giao dịch cần kèm token nên tải qua `http.getBlob`, không đặt thẳng địa chỉ API vào `<img>`. Ảnh gửi lên
phải qua `resizePhoto`. Giao dịch mới thì gửi ảnh sau khi giao dịch đã lưu; ảnh hỏng thì báo riêng, không báo là chưa lưu.

Mã QR chuyển khoản do server dựng sẵn (`qrContent`), ở đây chỉ vẽ. Đừng dùng dịch vụ tạo QR bên ngoài.

- Mọi chỗ gửi dữ liệu cho AI phải qua `useAiGate()`: nó kiểm gói và hỏi đồng ý trước. Máy chủ chưa bật AI thì mọi lối vào tự ẩn.
- Khoản ngân hàng báo (`modules/bank/`) chỉ thành giao dịch khi người dùng bấm Ghi vào sổ: `openNew({ bankTransactionId })`, lưu xong mới
  gỡ khỏi danh sách chờ. Đọc thông báo của app ngân hàng chỉ có ở app Android.
- `/privacy` và `/terms` vẽ ở server để máy duyệt của cửa hàng đọc được. Trang khác nằm trong `BrowserOnly` (layout của `(main)` và `(auth)`),
  nhóm trang mới dùng `t()` thì cũng phải bọc.
- Thông báo đẩy (`modules/notifications/`) nhận ở `public/push-sw.js`, file này chạy riêng nên không import được gì. Máy chủ thêm `type` mới thì
  thêm trang cần mở vào `routeOf` ở đó. Thiếu biến `NEXT_PUBLIC_FIREBASE_*` thì mục bật thông báo tự ẩn.
- Đừng viết `useEffect(() => el.scrollIntoView())`: trình duyệt mới trả về Promise, React tưởng là hàm dọn dẹp và trang vỡ.
