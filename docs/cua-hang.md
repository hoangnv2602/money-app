# Nộp lên App Store và Google Play

Quy định tra ngày 02/01/2027, xem lại ngay trước khi nộp.

## Mở tài khoản

Nên mở cả hai dưới tên **công ty**. Apple muốn app quản lý tiền và dịch vụ tài chính do pháp nhân nộp, nộp bằng tên cá nhân dễ bị từ chối.
Google bắt tài khoản cá nhân mới phải có 12 người thử liên tục 14 ngày trước khi phát hành; trang đó chỉ nói về tài khoản cá nhân.

| | Apple Developer | Google Play Console |
|---|---|---|
| Cần | Mã D-U-N-S, website và email theo tên miền công ty, người có quyền ký thay công ty | Giấy tờ công ty, Google hỏi trong lúc đăng ký |
| Phí | 99 USD mỗi năm | Xem ở trang đăng ký |
| Đăng ký | <https://developer.apple.com/programs/enroll/> | <https://play.google.com/console/signup> |

## Có tài khoản Apple rồi thì làm

1. Đổi Team trong Xcode sang đội mới ở cả `Runner` và `MonthWidgetExtension`, giữ nguyên App Group `group.com.supperapp.moneyApp`.
2. Bật Push Notifications cho `Runner`, tạo khoá APNs và đưa lên Firebase.
3. Build bằng lệnh ở `docs/phat-hanh.md` với `flutter build ipa`, rồi tải lên.

Nút đăng nhập Google đang ẩn trên iPhone: muốn bật thì phải thêm Sign in with Apple (quy định 4.8).

## Bán gói trong app Android

Code đã xong, chưa thử được lần mua thật nào vì cần tài khoản Play Console. Chưa làm đủ các bước dưới đây thì app vẫn hiện "Sắp ra mắt".

1. Play Console: tạo app với mã `com.supperapp.money_app`, khai tài khoản nhận tiền, tải bản build đã ký lên kênh thử nội bộ. Google chỉ cho tạo gói khi
   đã có bản build chứa quyền thanh toán.
2. Tạo hai gói đăng ký (Subscriptions), ví dụ `premium_monthly` và `premium_yearly`. Mỗi gói **một** base plan tự gia hạn, đúng một tháng và một năm, rồi kích hoạt.
   Khuyến mãi dùng thử chưa hỗ trợ: app chỉ hiện và bán giá gốc.
3. Google Cloud: bật "Google Play Android Developer API", tạo service account và tải khoá JSON. Vào Play Console, mục Users and permissions, mời email của
   service account với quyền xem dữ liệu tài chính và quản lý đơn hàng, gói đăng ký.
4. Dán nội dung file JSON vào `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` ở `deploy/.env` (chạy ở máy thì là `GooglePlay__ServiceAccountJson`) rồi khởi động lại API. Không đưa file này vào repo.
5. Trang quản trị, mục Gói đăng ký: điền mã gói ở bước 2 vào ô "Mã gói trên Google Play".
6. Play Console, mục License testing: thêm email Google của người thử. Người này mua không mất tiền và gói gia hạn rất nhanh. Cài app **từ kênh thử nội bộ**, mua,
   thử huỷ, thử khôi phục trên máy khác, thử đổi gói tháng sang gói năm (Google phải thu đủ tiền gói năm và gói tháng phải dừng).

Muốn xem luồng mua khi chưa có Play Console: chạy API ở Development với `GooglePlay__FakeStore=true`, điền mã gói như bước 5, build app với
`--dart-define=FAKE_STORE=true`. Bấm Đăng ký sẽ hiện bảng thanh toán giả. **Không đưa `FAKE_STORE` vào bản nộp cửa hàng.**

Giá trong app lấy từ Google Play theo nước của người mua, không theo giá ở trang quản trị. Hoàn tiền làm trong Play Console, chọn thu hồi gói thì app tự về miễn phí.

## Nội dung trang app

**Tên:** Chi Gọn

**Câu phụ (tối đa 30 ký tự):** Ghi chép thu chi mỗi ngày / Simple expense tracker

**Mô tả ngắn cho Google (tối đa 80 ký tự):** Ghi thu chi trong vài giây, biết tiền đi đâu, kể cả khi mất mạng. /
Log spending in seconds and see where your money goes, even offline.

**Mô tả, tiếng Việt:**

> Gõ "cà phê 35k hôm qua" là xong một khoản chi. Chi Gọn tự nhận ra số tiền, ngày và danh mục.
>
> • Nhiều ví, nhiều loại tiền: tiền mặt, ngân hàng, thẻ tín dụng, tiết kiệm
> • Ngân sách theo danh mục, báo khi sắp vượt
> • Báo cáo theo tuần, tháng, năm
> • Hoá đơn, khoản định kỳ và nhắc nhở
> • Sổ nợ: ai nợ ai, còn bao nhiêu
> • Dùng chung ví với gia đình, mỗi khoản đều ghi rõ ai ghi
> • Ghi được khi mất mạng, có mạng lại thì tự đồng bộ
> • Nhập từ Excel, CSV và file xuất của app khác; xuất ra bất cứ lúc nào
> • Khoá app bằng mã PIN, vân tay hoặc khuôn mặt
>
> Không quảng cáo, không bán dữ liệu. Bạn xoá tài khoản và toàn bộ dữ liệu ngay trong app.

**Mô tả, tiếng Anh:**

> Type "coffee $4.50 yesterday" and you're done. Chi Gọn picks out the amount, date and category for you.
>
> • Multiple wallets and currencies: cash, bank, credit cards, savings
> • Budgets by category, with a warning before you go over
> • Weekly, monthly and yearly reports
> • Bills, recurring transactions and reminders
> • Debt book: who owes whom, and how much is left
> • Share a wallet with family and see who added each entry
> • Works offline and syncs when you're back online
> • Import from Excel, CSV or another app's export, and export any time
> • Lock the app with a PIN, fingerprint or face
>
> No ads, and we don't sell your data. Delete your account and all its data right in the app.

**Từ khoá cho Apple (tối đa 100 ký tự):** `expense,budget,money,spending,tracker,bills,debt,wallet,savings,finance,thu chi,chi tiêu`

**Nhóm:** Tài chính / Finance

## Ảnh chụp

- iPhone: bắt buộc 1179×2556 hoặc 1206×2622. Thêm cỡ 6,9 inch, hoặc 1284×2778 nếu không có. JPEG hay PNG không có nền trong suốt, tối đa 10 ảnh mỗi cỡ.
- iPad: không cần, bản đầu chỉ cho iPhone.
- Chụp bằng tài khoản demo, đừng dùng dữ liệu thật.

## Khai báo dữ liệu

Phải khớp `web-app/src/modules/legal/privacy.ts` và `money_app/ios/Runner/PrivacyInfo.xcprivacy`. Tất cả đều gắn với danh tính người dùng, dùng cho
chức năng của app, không dùng để theo dõi, không bán.

| Dữ liệu | Apple | Google |
|---|---|---|
| Email, tên, số điện thoại | Contact Info | Personal info |
| Ví, giao dịch, sổ nợ | Other Financial Info | Other financial info |
| Gói đã mua | Purchase History | Purchase history |
| Ảnh hoá đơn | Photos or Videos | Photos |
| Ghi chú | Other User Content | Other user-generated content |
| Mã tài khoản, mã thiết bị | User ID, Device ID | User IDs, Device or other IDs |

Khi bật trợ lý AI, ảnh hoá đơn và số liệu được gửi cho Anthropic sau khi người dùng đồng ý trong app; phải nói rõ ở cả hai cửa hàng.

Google còn bắt mọi app khai Financial features. App chỉ ghi chép, không cho vay, không giữ hay chuyển tiền. Tới phần quyền đọc thông báo thì giải thích:
người dùng tự bật, app chỉ đọc tin của ngân hàng ngay trên máy, bỏ qua tin có mã OTP và không gửi lên server. Yêu cầu riêng của Google cho quyền này **chưa tra được**.

## Ghi chú cho người duyệt

> Personal expense tracker. The app only keeps records: it doesn't hold, move or lend money.
> The only payment is the optional Premium plan, sold through Google Play billing on Android. The iPhone version sells nothing yet.
> Sign in with the demo account provided; it already has sample data. New accounts need a 6-digit code sent by email.
> Account deletion: Account tab > Manage account > Delete account.

Phải tạo một tài khoản demo riêng trên server thật, mật khẩu không trùng tài khoản demo ở máy vì mật khẩu đó đang công khai trong repo.
