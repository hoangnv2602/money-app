# supper-app

App quản lý chi tiêu cá nhân, tên hiện cho người dùng là **Chi Gọn** (`supperapp`, `money_app` chỉ còn là tên kỹ thuật, đừng đổi theo: bundle id, khoá JWT và dữ liệu trên máy gắn với chúng). Logo gốc: `docs/logo.svg`. **Một git repo, bốn dự án con** — sửa nhiều dự án trong cùng một commit là chuyện bình thường:

| Thư mục | Là gì | Chạy bằng |
|---|---|---|
| `api/` | .NET 11 + PostgreSQL, phân tầng DDD | `dotnet run --project src/DDD.HttpApi.Host` → `:5177` |
| `money_app/` | Flutter (Bloc + GetIt + Dio), app người dùng cuối | `flutter run -d chrome` |
| `web-admin-module/` | Next.js + Yarn 4, trang quản trị | `yarn dev` → `:3000` |
| `web-app/` | Next.js + Yarn 4, bản web cho người dùng cuối | `yarn dev` → `:3001` |

Mỗi thư mục có `CLAUDE.md` riêng với chi tiết của stack đó, tự nạp khi bạn động vào file trong đó. File này chỉ giữ những gì **cắt ngang các dự án**.

## Chạy thử nhanh

```bash
docker start postgres                                    # DB tên supperapp
cd api && dotnet run --project src/DDD.HttpApi.Host      # :5177
cd money_app && flutter run -d chrome                    # trỏ sẵn vào :5177
```

Tài khoản demo: **demo@supperapp.com / Demo@12345**. Dữ liệu mẫu tạo lại bằng
`dotnet run --project src/DDD.DbMigrator -- demo` (7 ví — 3 trong đó có đặt mục tiêu tiết
kiệm, xem mục "Ba quy tắc về tiền" — giao dịch, ngân sách, nhắc nhở).

## Giao kèo giữa API và client

**Mọi response đều bọc trong một lớp vỏ:**

```json
{ "success": true, "data": { ... }, "error": null, "meta": null }
```

Ngoại lệ duy nhất là ảnh đính kèm của giao dịch: gửi và nhận thẳng nội dung ảnh.

Danh sách có phân trang thì `data` là mảng và `meta` giữ thông tin trang. Client tự bóc lớp vỏ này
(`ApiService` bên Flutter làm sẵn) — đừng bóc lại lần nữa ở tầng repository.

**Login trả `data.accessToken`**, không phải `data.token`. Nhầm chỗ này là nhận `KeyError` chứ không
phải lỗi 401, nên rất dễ đi tìm nhầm hướng.

**Lỗi không bao giờ trả 200.** Middleware ánh xạ exception sang HTTP: `ArgumentException` → 400,
`InvalidCredentialsException` → 401, `ForbiddenAccessException` → 403, `KeyNotFoundException` → 404.
Thông điệp trong `error.message` theo ngôn ngữ của client và hiển thị thẳng cho người dùng được.

## Ba quy tắc về tiền, vi phạm là ra số sai

**Không cộng hai loại tiền với nhau.** Ví USD và ví VND tồn tại song song, và **không phép tính lưu
trữ nào** (số dư, tổng thu/chi, ngân sách...) được quy đổi qua tỷ giá — mọi phép cộng phải lọc theo
`Currency` trước. Trước đây 40 USD từng bị cộng thẳng vào ngân sách VND thành `10.235.040` — sai kiểu
này không crash, chỉ âm thầm ra số vô lý.

Có một API tỉ giá (`GET /api/exchange-rates`, xem `DDD.ExchangeRates`) nhưng nó **chỉ để gợi ý số
tiền lúc nhập liệu** (`showCurrencyConverterSheet` bên app) — người dùng gõ một loại tiền khác, app
điền sẵn số đã quy đổi vào ô Số tiền để họ tự sửa tiếp. Ghi nhanh cũng dùng nó khi câu nói loại tiền mà người
dùng không có ví ("40 €"): hiện số đã quy đổi để xem trước, chưa có tỉ giá thì không cho lưu. Không nơi nào khác được gọi API này để tính
lại số dư/tổng đã lưu; quy tắc "không cộng hai loại tiền" ở trên vẫn giữ nguyên.

**Giao dịch tương lai không tính vào "đã chi".** Người dùng ghi trước giao dịch của tháng sau là
chuyện thường. Mọi query tính số đã tiêu phải có `TransactionDate <= now`.

**Số dư ví = `InitialBalance` + tổng phát sinh tới hết hôm nay** (theo múi giờ của người dùng, xem mục "Ngày và múi giờ").
Khoản ghi trước cho ngày sau chưa trừ: từng trừ luôn, và "Tổng số dư" lệch 8.799.000 đ so với báo cáo. Không có cột `Balance` để cập nhật dần — cột như
vậy sẽ lệch với giao dịch ngay lần sửa/xoá đầu tiên. Mục tiêu tiết kiệm cũng lấy tiến độ từ số dư ví
theo đúng lý do đó.

**Khoản "không tính vào báo cáo" (`ExcludeFromReport`) vẫn nằm trong số dư ví**, chỉ đứng ngoài thu chi, ngân
sách và báo cáo. Sổ nợ và tổng của sự kiện vẫn tính nó. Danh sách nào hiện khoản này mà phần tổng không tính thì
phải có dòng giải thích (`totalExcludedIncome/Expense`).

**Ngân sách danh mục cha tính cả khoản chi ở danh mục con**, ở cả `SpentQuery` bên API lẫn
`FinanceCalculator.spent` bên app. Vì vậy không cộng hạn mức của ngân sách cha với ngân sách con.

**Một ngân sách có thể gồm nhiều danh mục** (`CategoryId` + `ExtraCategoryIds`), hoặc "các danh mục còn lại"
(`IsRemaining`): mọi khoản chi trừ danh mục có ngân sách riêng cùng ví, cùng tiền, **cùng hai mốc ngày**. `CategoryId` null
chưa chắc là ngân sách tổng, phải xem cả `IsRemaining`. Trùng phạm vi thì hỏi `SharesScopeWith`, đừng tự so `CategoryId`.

**Hoá đơn là `RecurringRule` có `IsBill`.** Job nền không tự ghi khoản này, chỉ nhắc. Trả hoá đơn là tạo giao dịch thường có
`BillId` + `BillDueDate`; server chuyển kỳ trong cùng lần lưu. Hoá đơn đã bị xoá hay kỳ đó đã trả thì vẫn ghi giao dịch, vì
tiền đã chi thật.

**Sổ nợ cũng không lưu số còn nợ.** Khoản vay/nợ chỉ ghi thêm `Counterparty` và `DueDate`; ai nợ ai bao
nhiêu tính từ các giao dịch cùng tên, cùng loại tiền (`DebtBalance.Of` bên API và `FinanceCalculator.debts` bên app, hai bản phải ra cùng số).
Tên gần giống người đã có ("Анне" và "Анна", "Hung" và "Hùng") thì chỉ gợi ý dùng tên cũ, không tự gộp: có thể là hai người thật. Luật so tên là
`similarPerson` ở app và web, câu thử chung ở `i18n/quick-entry/person-cases.json`.
Đổi tên hay gộp người là đổi tên ở mọi khoản của người đó, đủ các loại tiền: web gọi `PUT /transactions/debts/person`, app sửa từng khoản qua
hàng đợi (`renameDebtPerson`) để gộp được cả lúc mất mạng.

## Ngày và múi giờ

App nhắm người dùng toàn cầu, nên "hôm nay", "tháng này" là theo máy của họ, không phải giờ Việt Nam. Mọi client gửi header
`X-Time-Zone` (tên IANA); trong request thì lấy `_guard.Zone`, việc chạy nền thì lấy `Customer.TimeZone` (client báo lần gần nhất).
Cắt ngày luôn qua `DayZone`, đừng cộng trừ số giờ cố định: nhiều nước đổi giờ hai lần một năm. Đừng đưa tên múi giờ vào SQL: Chrome ở
Việt Nam báo `Asia/Saigon`, Postgres trong Docker không có tên đó và trả lỗi.

Ngày lịch (kỳ ngân sách, hạn nợ, hạn mục tiêu, ngày sự kiện) lưu thành 00:00 UTC của đúng ngày, không quy đổi múi giờ.

## Loại tiền mặc định

Đừng viết cứng `VND`. Chưa biết loại tiền thì lấy của ví mặc định, không có thì ví lâu nhất (`GetMainCurrencyAsync` bên API,
`FinanceService.resolveCurrency` bên app, hai bản phải ra cùng kết quả). Chưa có ví nào thì đoán theo nước trên máy
(`DeviceCurrency` bên app, `guessCurrency` bên web). Thêm loại tiền ở `CurrencySeeder` thì thêm cả hai bảng đó.

## Danh sách thông báo

Cái chuông ở Tổng quan mở danh sách mọi thông báo app đã gửi (bảng `Notifications`), không phải màn Nhắc nhở. Mọi push có chữ đi qua
`PushDispatchService.SendToDevicesAsync`, chỗ đó tự lưu, kể cả khi không máy nào nhận được. Push báo ngầm (`SendSignalAsync`) thì không lưu.
Thêm `type` mới thì sửa `routeOf` ở app, `push-sw.js` và `notificationRoute.ts` ở web.

## Quyền sở hữu dữ liệu

Không endpoint nào của người dùng cuối nhận `customerId` từ client. Danh tính lấy từ JWT qua
`ICurrentUser`, và `ResourceGuard` trong tầng Application kiểm tra bản ghi có thuộc về người gọi không.
Thấy route kiểu `/api/wallets/customer/{customerId}` thì đó là route cho admin, app không được gọi.

**Ví có thể dùng chung** (`WalletShares`), nên "của tôi" và "tôi xem được" là hai câu hỏi khác nhau.
`ResourceGuard` có ba mức: `EnsureWalletAsync` (chỉ chủ ví — mặc định, dùng khi không chắc),
`RequireViewableWalletAsync`, `RequireWritableWalletAsync`. Người được chia sẻ chỉ sửa/xoá được giao
dịch do chính họ ghi. **Mọi tổng gộp nhiều ví phải bỏ ví người khác chia sẻ**, cả ở API lẫn ở app; chỉ
khi xem riêng đúng ví đó mới tính.

**Lời mời gửi theo email nên phải có `Customer.EmailVerified`.** Đăng ký mới thì nhập đúng mã gửi qua
email mới tạo tài khoản, nên cờ này luôn bật. Nhưng tài khoản tạo từ trang quản trị thì chưa ai chứng
minh giữ email đó; chỗ nào cho quyền dựa vào email khớp nhau mà quên kiểm tra cờ này là lộ dữ liệu. Chưa
xác minh thì API trả 403 `EMAIL_NOT_VERIFIED` và app mở `VerifyEmailPage`.

## Thẻ tín dụng, lưu trữ ví và danh mục theo ví

Số đang nợ của thẻ là phần âm của số dư, không có cột riêng. Trả nợ là chuyển tiền vào thẻ, nên không thành khoản chi
lần nữa. Ngày trả nợ mà tháng không có (31) thì tính vào ngày cuối tháng, ở cả `CreditCycle` lẫn `Wallet.nextDueDate`.

`IsActive = false` là ví đã lưu trữ: đứng ngoài tổng số dư và mọi ô chọn ví, nhưng giao dịch cũ vẫn nằm trong sổ và
báo cáo. Danh mục tắt ở một ví (`HiddenCategoryIds`) chỉ ẩn khi ghi giao dịch mới, không được lọc ở báo cáo.

`Wallet.Icon` null là chưa chọn hình: hiện theo tên rồi tới loại ví, luật nằm ở `walletLook` bên app và web, hai bản phải ra cùng hình.

## Sự kiện

`Event` chỉ có tên, ngày và ví; không lưu tổng, vì một chuyến đi có thể tiêu nhiều loại tiền nên tổng luôn tách theo
loại tiền. Xoá sự kiện thì giao dịch vẫn còn, chỉ gỡ `EventId`.

Sự kiện gắn với một ví thì mọi người dùng chung ví đó đều thấy, ghi khoản vào được và bật được chế độ du lịch; chỉ chủ ví sửa, xoá.
Sự kiện cho mọi ví (`WalletId` null) thì chỉ mình chủ thấy. `OwnerName` có giá trị là sự kiện của người khác, và tổng của nó chỉ tính
khoản nằm trong đúng ví được chia sẻ. Gắn sự kiện không dùng được với ví thì server lặng lẽ bỏ `EventId`, không báo lỗi, để lượt
đồng bộ không bị kẹt.

## Bán gói

App chỉ bán qua Google Play và Apple (phần Apple chưa làm). Web bán bằng chuyển khoản vào tài khoản công ty, số tài khoản đặt ở
trang `/payments` của web admin. **Trong app không được nhắc tới việc mua trên web**, hai cửa hàng từ chối duyệt vì
chuyện đó.

Khách bấm "Tôi đã chuyển khoản" không mở gì cả; gói chỉ mở khi quản trị xác nhận (`PaymentService.ConfirmAsync`). Lúc khách báo thì email tới mọi quản trị có quyền `payments.confirm`; lúc mở gói thì email cho khách. Mã
đơn trong nội dung chuyển khoản là thứ duy nhất nối khoản tiền với khách. Mã QR do API dựng (`VietQr`) từ mã ngân hàng chọn ở
trang `/payments`; không chọn ngân hàng trong danh sách thì khách chỉ thấy thông tin dạng chữ.

Gói Google Play: app chỉ gửi mã mua hàng, server hỏi lại Google rồi mới mở (`StorePurchaseService`), và hỏi lại định kỳ để biết gia hạn, huỷ,
hoàn tiền. Mỗi kỳ đã trả là một dòng `Subscription`. Chưa có `GooglePlay__ServiceAccountJson` hoặc gói chưa có `GooglePlayProductId` thì app hiện
"Sắp ra mắt". Các bước mở bán: `docs/cua-hang.md`.

## Chính sách bảo mật và phát hành

`web-app/src/modules/legal/` là lời hứa với người dùng: thêm loại dữ liệu thu thập, nơi nhận dữ liệu hay đổi cách xoá thì sửa ở đó cùng
lúc. Chỉ có tiếng Việt và tiếng Anh, không đi qua `i18n/`. App mở trang này nên trong đó cũng không được nhắc mua trên web. Biến lúc build và
khoá ký Android: `docs/phat-hanh.md`. Đưa server lên mạng (`deploy/`): `docs/trien-khai.md`. Nộp cửa hàng: `docs/cua-hang.md`.

## Trợ lý AI và giao dịch từ ngân hàng

Dữ liệu người dùng chỉ được gửi cho AI sau khi họ đồng ý (`Customer.AiConsentAt`), và server tự chặn chứ không tin client. Trợ lý chỉ
đọc sổ, không ghi. Không có `Ai__ApiKey` thì mọi lối vào ẩn.

Khoản ngân hàng báo (`BankTransaction`, hoặc thông báo trên máy Android) **chưa phải giao dịch**: không tính vào số dư hay báo cáo tới khi
người dùng bấm ghi vào sổ. Đừng tự ghi hộ: ngân hàng báo cả lần chuyển giữa hai ví của mình, tự ghi là thành khoản chi giả.

## Ngôn ngữ

Người dùng chọn được 29 thứ tiếng (bằng Money Lover). Trong code chỉ viết **tiếng Việt và tiếng Anh** (app, thông điệp lỗi, thông báo,
email); trang quản trị và email cho quản trị chỉ có tiếng Việt. 27 thứ tiếng còn lại nằm ở `i18n/<mã>.json`, khoá là câu tiếng Anh, chung
cho cả ba dự án. Thêm hay đổi một câu tiếng Anh thì `node i18n/build.mjs missing es` liệt kê câu thiếu, dịch vào cả 27 file, rồi
`node i18n/build.mjs` sinh lại `web-app/src/messages`, `app_<mã>.arb`, `translated_names.dart` và `Localization/Messages` bên API (đừng
sửa tay các file đó), cuối cùng `flutter gen-l10n`. Thiếu câu nào thì câu đó hiện tiếng Anh và `yarn test` bên web báo đỏ.

Ghi nhanh hiểu đủ 29 thứ tiếng và ký hiệu tiền của mọi loại tiền app hỗ trợ. Từ vựng (trừ Việt, Anh) và bảng ký hiệu tiền nằm ở
`i18n/quick-entry/languages.json`, câu thử ở `cases.json` và `currency-cases.json` (chọn ví theo loại tiền) cạnh đó; app và web đọc chung.
Từ khoá kết thúc bằng `*` là gốc từ, dùng cho tiếng có biến đuôi; đừng để gốc quá ngắn ("gr*" trúng cả "gruszki"). Sửa từ vựng thì thêm câu thử,
chạy `node i18n/build.mjs`, và đổi câu ví dụ trong `i18n/<mã>.json` sang thứ tiếng đó.

Câu xin quyền của iPhone (camera, ảnh, Face ID) nằm ở `i18n/ios/permissions.json`, cũng sinh bằng `node i18n/build.mjs`.

Mỗi câu phải viết trọn, đừng ghép từ mảnh đã dịch ("hạn " + "sau 2 ngày"): tiếng khác đảo trật tự và chia từ khác. Câu có số đếm thì
dùng dạng số nhiều. Ả Rập và Do Thái viết từ phải sang trái: canh lề dùng `start`/`end`, không dùng trái/phải.
Client gửi `Accept-Language` theo ngôn ngữ đang chọn. Bên API viết
`Lang.Pick("câu tiếng Việt", "English text")`; gửi cho người khác người đang gọi thì bọc trong `Lang.Use(ngôn ngữ người nhận)`
(`Customer.Language`, client báo lần gần nhất).

Danh mục dùng chung nằm ở `CategorySeeder`, tự thêm mỗi lần chạy `DbMigrator`: chỉ thêm cái còn thiếu, không ghi đè cái quản trị đã sửa hay xoá.
Ai đã tự tạo danh mục trùng tên với cái vừa thêm thì được gộp vào. Mỗi danh mục chung một hình riêng (`systemCategories.test.ts` bắt lỗi trùng).

Danh mục, gói có sẵn vẫn lưu và trả về bằng tên tiếng Việt vì client dùng tên làm khoá, chỉ dịch lúc hiện ra. Thêm hay đổi tên
thì sửa cả ba bảng: `SystemNames` (api), `system_names.dart` (app), `systemNames.ts` (web).

Tên biến, tên class, tên endpoint viết tiếng Anh. Comment viết tiếng Việt, và chỉ viết khi giải thích **vì sao** — cái
"làm gì" thì đọc code là ra.

## Icon

Bộ icon tự vẽ nằm ở `icons/`, app, web và trang quản trị dùng chung: danh mục ở `category-icons.mjs`, tính năng (ví, chuyển tiền, lịch...) ở `app-icons.mjs`, menu chính (một màu, không nền) ở `nav-icons.mjs`. Sửa hay thêm icon thì chạy `node icons/build.mjs` để sinh lại
`category_icon_set.dart` và hai file `categoryIconSet.ts`, đừng sửa tay các file đó. Luật đoán icon theo tên danh mục nằm ở `icons/icon-rules.mjs` cạnh đó. Tên icon được lưu trong dữ liệu nên đừng đổi hay xoá tên cũ.

## Cảnh báo về `docs/`

`docs/` là tài liệu thiết kế viết **trước** khi code, và 6/12 file còn mô tả khái niệm `Book` — mô
hình đã bị thay hoàn toàn bằng `Wallet` + `Transaction`. Đọc để hiểu ý đồ ban đầu thì được, nhưng
**đừng lấy làm nguồn xác thực về cấu trúc hiện tại**; code và các `CLAUDE.md` mới là nguồn đúng.

## Kỹ năng có sẵn

Tất cả nằm trong `.claude/skills/`, gõ `/` để xem danh sách. Hai nhóm:

**Viết riêng cho repo này** — dùng trước, vì chúng ghi lại đúng những gì đã sai ở đây:
`verify-api`, `vertical-slice`, `ef-migration`, `money-correctness`.

**Tải từ GitHub** (24 skill, quản lý qua `skills-lock.json`) — kiến thức chung về .NET, Flutter, Next.js,
SQLite... Hữu ích để tra cứu, nhưng **quy ước của repo này thắng** khi hai bên mâu thuẫn: skill ngoài
không biết gì về lớp vỏ response, `ResourceGuard` hay các quy tắc về tiền ở trên.

> Skill ngoài được cài bằng công cụ khác và trước đây nằm ở `.agents/skills/` — nơi Claude Code không
> đọc. Đã chuyển hết sang `.claude/skills/`; nếu chạy lại trình cài đặt, kiểm tra xem nó có ghi ngược
> về `.agents/` không.
