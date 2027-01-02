# api/ — .NET 11 + PostgreSQL

Phân tầng DDD theo cách tổ chức của ABP (không dùng framework ABP, chỉ theo cấu trúc).
Phụ thuộc chỉ đi một chiều, `SupperApp.slnx` là solution duy nhất:

```
Domain.Shared  ←  Domain  ←  EntityFrameworkCore
      ↑             ↑              ↑
 Application.Contracts  ←  Application     │
      ↑          ↑                  ↑      │
   HttpApi   Infrastructure    HttpApi.Host ┘ ← DbMigrator
```

| Project | Chứa gì | Không được chứa gì |
|---|---|---|
| `DDD.Domain.Shared` | Enum lưu dạng int, hằng số là hợp đồng với client (`RoleType`, `PermissionDefinitions`) | Entity, logic |
| `DDD.Domain` | Entity, interface repository | EF Core, DTO, HTTP |
| `DDD.Application.Contracts` | DTO + **interface của application service** | Logic, entity |
| `DDD.Application` | Cài đặt service — toàn bộ nghiệp vụ | SQL, `DbContext` |
| `DDD.EntityFrameworkCore` | `AppDbContext`, configuration, repository, seeder | Nghiệp vụ |
| `DDD.HttpApi` | Controller | Nghiệp vụ, truy cập DB |
| `DDD.HttpApi.Host` | `Program.cs`, DI, middleware, filter, hub, cấu hình | Controller, nghiệp vụ |
| `DDD.Infrastructure` | JWT, hash mật khẩu, email | Truy cập DB |
| `DDD.DbMigrator` | Chạy migration + seed | |

**Tổ chức theo feature, không theo kỹ thuật.** Trong mỗi project, folder là tên feature ở dạng
**số nhiều** và namespace là `DDD.<Feature>` — *không* mang tên tầng:

```
src/DDD.Domain/Wallets/Wallet.cs                        namespace DDD.Wallets;
src/DDD.Domain/Wallets/IWalletRepository.cs             namespace DDD.Wallets;
src/DDD.Application.Contracts/Wallets/WalletDto.cs      namespace DDD.Wallets;
src/DDD.Application.Contracts/Wallets/IWalletService.cs namespace DDD.Wallets;
src/DDD.Application/Wallets/WalletService.cs            namespace DDD.Wallets;
src/DDD.EntityFrameworkCore/Wallets/WalletRepository.cs namespace DDD.Wallets;
src/DDD.HttpApi/Wallets/WalletController.cs             namespace DDD.Wallets;
```

Số nhiều là bắt buộc, không phải thẩm mỹ: namespace số ít trùng tên entity, và trước đây
điều đó buộc hơn 20 file phải viết `using WalletEntity = DDD.Domain.Entities.Wallet;` để
gỡ nhập nhằng. Namespace cắt ngang tầng nên thêm một feature là thêm một folder ở mỗi project,
không phải rải file vào `Entities/`, `Repositories/`, `Configurations/`.

Namespace cắt ngang khác feature nào: `DDD.Common` (`ApiResponse`, `PagedResult`,
`PaginatedResult`, `ISoftDelete`, `ISyncable`, `ResourceGuard`), `DDD.Abstractions`
(`ICurrentUser`), `DDD.Exceptions`, `DDD.Authorization` (attribute), `DDD.Notifications`.

**Một type một file.** DTO không gộp vào `XDtos.cs`.

**Interface của service ở Contracts, cài đặt ở Application.** `DDD.HttpApi` chỉ reference
`Application.Contracts`, nên controller không compile được nếu gọi repository hay chạm entity.

**Application service trả DTO, không trả entity.** Controller không map, không `try/catch`
để đổi mã lỗi — middleware đã ánh xạ exception sang HTTP.

**Version package khai ở `Directory.Packages.props`**, `.csproj` chỉ ghi tên. Thuộc tính
chung (`TargetFramework`, `Nullable`...) ở `Directory.Build.props`.

## Lệnh hay dùng

```bash
dotnet run --project src/DDD.HttpApi.Host        # :5177, tự lấy Development
dotnet test                                       # 123 test, chạy ~300ms
dotnet run --project src/DDD.DbMigrator           # áp migration
dotnet run --project src/DDD.DbMigrator -- demo   # + dữ liệu demo
```

**Chạy thêm một instance thứ hai để test mà không đụng vào instance của người dùng:**

```bash
ASPNETCORE_ENVIRONMENT=Development dotnet run --project src/DDD.HttpApi.Host \
  --no-launch-profile --urls http://localhost:5399
```

Thiếu `--no-launch-profile` thì `launchSettings.json` vẫn ép về `:5177` và bạn nhận
"address already in use". Thiếu `ASPNETCORE_ENVIRONMENT=Development` thì app chết ngay lúc khởi động
vì không có connection string. Đã mất thời gian vì cả hai, đừng lặp lại.

## Sáu cái bẫy đã mắc phải

**Route `{id}` nuốt mất literal.** `[HttpGet("{id}")]` bắt luôn `/transactions/overview` và trả 400
"The value 'overview' is not valid". Mọi route có tham số id phải viết `{id:guid}`.

**`[AllowAnonymous]` đặt ở cấp class đè lên `[Authorize]` của từng action.** Controller nào vừa có
endpoint công khai vừa có endpoint cần đăng nhập thì khai báo `[Authorize]` ở class và
`[AllowAnonymous]` cho từng action, không làm ngược lại.

**LINQ không dịch được `GroupBy` trên cột của navigation property.** Phải `GroupBy` theo khoá trước
rồi `.Join` sang bảng kia — xem `TransactionRepository.GetTopSpendingAsync`.

**Đổi namespace của entity là đổi cả migration snapshot.** `AppDbContextModelSnapshot.cs` và
mỗi `*.Designer.cs` nhúng tên CLR đầy đủ (`DDD.Wallets.Wallet`). Đổi namespace mà quên sửa các
file này thì `migrations add` lần sau sinh ra migration xoá sạch bảng rồi tạo lại.

**Migration có thể âm thầm xoá index.** `dotnet ef migrations add` sinh diff từ *toàn bộ* configuration
hiện tại; nếu một file configuration đang dở dang thì migration sẽ chứa lệnh drop ngoài ý muốn.
**Luôn đọc file migration vừa sinh trước khi áp.**

**`string.Normalize` không tách được dấu tiếng Việt.** Dự án bật `InvariantGlobalization` nên hàm đó trả lại nguyên chữ, không
báo lỗi. Bỏ dấu thì dùng `VietnameseText.Fold`.

## Quy ước

- Xoá mềm: entity có `DeletedAt`, `AppDbContext` đặt global query filter. Muốn thấy bản ghi đã xoá thì
  `IgnoreQueryFilters()`.
- Kiểm quyền sở hữu bằng `ResourceGuard` trong service, không làm ở controller.
- `ResourceGuard` bỏ qua quản trị viên, nên route không khai `[RequirePermission]` chỉ cho vai trò toàn quyền (`PermissionAuthorizationFilter`).
  Route mà quản trị viên nào cũng cần thì gắn `[AllowAnyAdmin]`. Gán hay sửa vai trò phải qua `EnsureCanManageAsync`, không thì tự nâng quyền được.
- Enum lưu dạng `int`, **chỉ được thêm giá trị mới**, không đổi số cũ.
- DTO trả sẵn số liệu đã tính (`progressPercent`, `daysUntil`...) để client không phải tự suy — nhiều
  client tự tính là bắt đầu lệch nhau.
- `RelatedId` kiểu trỏ nhiều bảng (như `Reminder`) thì không có khoá ngoại, nên service **phải** tự
  kiểm chủ sở hữu và chịu được trường hợp bản ghi gốc đã bị xoá.

## Thiết bị đăng nhập và hạn mức theo gói

Bảng `CustomerDevices`: **một dòng cho mỗi cặp (khách hàng, deviceId), tồn tại mãi**. Đăng xuất là
đặt `RevokedAt`, đăng nhập lại trên đúng thiết bị đó thì xoá dấu trên chính dòng cũ. Tạo dòng mới
mỗi lần đăng nhập sẽ khiến người dùng mở lại app vài lần là hết hạn mức dù chỉ có một cái điện thoại.

`deviceId` **do client sinh** và lưu trong máy, không phải id phần cứng: iOS/Android không cho đọc,
và định danh không xoá được thì người dùng cũng không dứt được khỏi thiết bị cũ.

Hạn mức = `SubscriptionPlan.MaxDevices` của gói đang hiệu lực, không có gói thì
`FreePlan.MaxDevices`. Phải kiểm **cả `EndDate`**, không chỉ `Status == "Active"`:
`ISubscriptionRepository.GetActiveByCustomerIdAsync` chỉ lọc theo Status, nên gói hết hạn chưa kịp đổi
Status sẽ âm thầm cho thêm thiết bị.

Hạn mức còn lại của gói miễn phí nằm ở `FreePlan` và `PlanLimitService`: tối đa 2 ví (không tính ví người khác
chia sẻ), không tự tạo được danh mục **chi**. Chỉ chặn lúc **tạo**: thứ có sẵn từ trước hay còn lại sau khi gói
hết hạn vẫn dùng và sửa bình thường. Kiểm **sau** bước nhận lại lệnh gửi trùng, không thì app gửi lại lệnh tạo ví
thứ hai sẽ bị báo hết hạn mức. Admin không bị giới hạn. Lỗi là 403 `PLAN_LIMIT_REACHED`; client hỏi trước bằng
`GET /api/subscriptions/limits`.

**Đăng nhập của khách hàng bắt buộc có `device`** — thiếu là 400. Cho qua thì hạn mức thành vô nghĩa.
Tài khoản quản trị không bị ảnh hưởng: nhánh admin trả về trước khi tới đoạn kiểm thiết bị.

Hết hạn mức thì trả **403 `DEVICE_LIMIT_REACHED` kèm `error.devices` và `error.maxDevices`**. Danh sách
phải đi cùng lỗi chứ không để client gọi `GET /api/devices`: lúc đó người dùng chưa có token nào.
Vì lý do tương tự, `LoginRequest` có `revokeDeviceId` — "đăng nhập và đăng xuất giúp tôi thiết bị này",
server kiểm mật khẩu trước rồi mới thu hồi.

**Thu hồi thiết bị phải thu hồi luôn refresh token của nó** (`RefreshToken.CustomerDeviceId`). Thiếu
bước đó thì thiết bị vừa bị "đăng xuất" vẫn tự làm mới token và sống tới khi vé hết hạn. Đăng xuất
cũng nhả chỗ trong hạn mức, nếu không thì tự đăng xuất rồi đăng nhập lại vẫn bị chặn.

`FcmToken` xoay vòng ngoài luồng đăng nhập, nên có endpoint riêng `PUT /api/devices/fcm-token`.

## Ngày giờ nhận từ client phải kèm múi giờ

Cột là `timestamp with time zone`; Npgsql từ chối `DateTime` có `Kind=Unspecified`. Để nó xuống tới
DB thì lỗi trả về là `DbUpdateException: An error occurred while saving the entity changes` — client
không biết đường nào mà sửa. Vì vậy service chặn ngay: `EnsureHasTimeZone` trả 400 nói rõ phải gửi
dạng `2026-08-22T10:00:00Z`. Server không đoán hộ được — "17:00" không kèm múi giờ là 17:00 ở đâu?

Tương tự, độ dài chuỗi kiểm ở service (`EnsureTextFits`) chứ không để Postgres chặn: lỗi 22001 chỉ
nói "value too long", không nói trường nào.

**Test dùng repository giả không phát hiện được nhóm lỗi này** — không có DB thật thì `Kind` của
`DateTime` và độ dài cột chẳng ai kiểm. Test nào dựng request phải dùng `DateTime.UtcNow`, đúng
hình dạng client thật gửi.

## Tổng thu/chi trả về cả hai vế chuyển ví

`TransactionTotalsDto` có `totalTransferIn`/`totalTransferOut` **nằm ngoài** `totalIncome`/
`totalExpense`. Chuyển tiền giữa hai ví của cùng một người không phải thu nhập cũng không phải chi
tiêu, nhưng sổ giao dịch bên app vẫn hiện những dòng đó — không trả hai số này thì app hiện
"tiền vào 0" ngay trên một dòng cộng tiền và người dùng kết luận là phần tổng hỏng.

Client có bản tính song song trong `money_app/lib/core/finance/finance_calculator.dart`. Đổi quy tắc
ở đây thì phải đổi cả bên đó và chụp lại fixture:
`python3 money_app/test/fixtures/capture_snapshot.py` rồi chạy `flutter test test/finance_parity_test.dart`.

`GET /api/transactions` lọc **từng mốc ngày độc lập** (chỉ `startDate`, chỉ `endDate`, hoặc cả hai) —
kỳ "Tương lai" bên app là `startDate` không kèm `endDate`. Riêng `GET /api/transactions/wallet/{id}`
(route cho admin) vẫn chỉ lọc khi có đủ hai mốc; app không dùng route đó.

## Đồng bộ cho thiết bị

`GET /api/sync/changes?since=` trả gói thay đổi của ví, giao dịch, danh mục, ngân sách kể từ mốc
client gửi lên, **kèm bản ghi đã xoá** dưới dạng bia mộ (`isDeleted: true`, `data: null`). Không gửi
bia mộ thì máy khác không bao giờ biết bản ghi đã bị xoá.

Client giữ `serverTime` trong response làm mốc cho lần hỏi sau. Khi `hasMore` bật, `serverTime`
**không** phải giờ hiện tại mà là mốc của bản ghi cuối cùng đã gửi — đẩy con trỏ tới hiện tại lúc
còn dữ liệu chưa gửi là mất chúng vĩnh viễn.

`UpdatedAt` là mốc phiên bản của dòng và được `AppDbContext.SaveChanges` đóng dấu tự động cho mọi
entity `ISyncable`. **Đừng tự set trong service** — và nếu thêm entity mới vào luồng đồng bộ thì phải
cho nó implement `ISyncable`, không thì nó vô hình với client mãi mãi.

Endpoint tạo (`POST` ví/giao dịch/ngân sách) nhận `id` do client sinh. Gửi lại cùng id thì trả về
chính bản ghi cũ thay vì báo lỗi — hàng đợi ngoại tuyến có thể gửi trùng, và với ngân sách thì kiểm
tra idempotent phải nằm **trước** bước báo trùng, không thì hàng đợi kẹt vĩnh viễn.

Xoá là xoá mềm cho cả bốn bảng này. Unique index nào liên quan phải có
`HasFilter("\"DeletedAt\" IS NULL")`, nếu không xoá xong tạo lại y hệt sẽ bị chính bản đã xoá chặn.

## Tháng và nhập nhiều giao dịch

Cắt tháng thì dùng `FinancialMonth`, đừng so `TransactionDate.Month`: cột lưu giờ UTC nên khoản ghi lúc 6 giờ sáng ngày 1 ở Việt Nam
bị tính sang tháng trước.

`POST /api/transactions/import` ghi cả file trong một lần lưu, chỉ vào ví của mình, và không báo cho người dùng chung ví.

## CORS

Lấy từ config `Cors:AllowedOrigins`, không có giá trị mặc định — thiếu là app không khởi động được.
Thêm origin mới (ví dụ cổng Flutter web) vào `appsettings.Development.json`.

## Thông báo ví dùng chung

Service nào ghi, sửa, xoá giao dịch thì **sau khi lưu xong** phải xếp vào `WalletActivityQueue`; thiếu là
người dùng chung ví không được báo. Đừng gửi push thẳng trong request: người dùng phải chờ Firebase, và
máy vừa có mạng lại đẩy lên 30 giao dịch thì người kia nhận 30 thông báo. Job nền gom theo (ví, người
làm) mỗi phút. Người nhận lấy **lúc gửi**, nên ai vừa bị gỡ khỏi ví thì không nhận nữa.

## Cột mảng `uuid[]`

EF không dịch được `HiddenCategoryIds.Contains(id)` trên cột mảng của Postgres, và test dùng repository giả không bắt
được: nó chỉ nổ lúc chạy. Dùng SQL thô với toán tử `&&` như `CategoryRepository.ShowMergedCategoryAsync`.

## Ảnh đính kèm

Ảnh nằm trên đĩa ở `Storage:PhotoPath`, sau `IPhotoStorage`; database chỉ giữ `Transaction.PhotoIds`. Đổi sang dịch vụ lưu
trữ thì viết một `IPhotoStorage` khác, app không phải sửa. Thư mục này phải bền và được sao lưu, thiếu cấu hình là không
khởi động được.

`/transactions/{id}/photos/{photoId}` gửi và nhận **thẳng nội dung ảnh, không có lớp vỏ**; lỗi thì vẫn có. Id ảnh do client
sinh để gửi lại không thành hai ảnh.

Thêm và bỏ ảnh bằng SQL (`array_append`/`array_remove`) và `UpdateAsync` không ghi cột `PhotoIds`: sửa giao dịch cùng lúc với
thêm ảnh ở máy khác thì không đè mất ảnh. SQL thô không qua `SaveChanges` nên phải tự đóng dấu `UpdatedAt`.

## Trợ lý AI và quét hoá đơn

`Ai__ApiKey` trống là tắt. Chỉ gói Premium dùng được, và phải có `Customer.AiConsentAt` **trước khi** gửi bất cứ gì ra ngoài.
Ảnh và câu hỏi không lưu, không ghi log. Lượt dùng trừ bằng một câu SQL nguyên tử (`AiUsageRepository.TryTakeAsync`), trừ
trước khi gọi; đừng tách thành đọc rồi ghi.

`AssistantTools` chỉ đọc, và chỉ đọc dữ liệu của người gọi. AI không tự tính tiền: mọi con số lấy từ service có sẵn. Đừng thêm
công cụ ghi: ghi chú giao dịch là chữ người khác có thể viết (ví dùng chung), nên AI có thể bị dẫn dụ.

Thử mà không có khoá thật: đặt `Ai__ApiKey` bất kỳ và trỏ `Ai__BaseUrl` vào một máy chủ giả.

## Liên kết ngân hàng

Nhận qua webhook của SePay (`POST /api/bank-links/sepay`). Khoá trong header `Authorization: Apikey` là thứ duy nhất nói
khoản này của ví nào; DB chỉ giữ SHA-256 của nó nên khoá chỉ hiện một lần. SePay gửi lại nhiều lần, chống trùng bằng chỉ mục
(`BankLinkId`, `ExternalId`) và khoản đã xử lý thì giữ nguyên `HandledAt`.

Khoản nhận về **không tự thành giao dịch**: người dùng xác nhận ở app hoặc web, lúc đó mới ghi vào sổ.
