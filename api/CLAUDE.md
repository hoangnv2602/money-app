# api/ — .NET 10 + PostgreSQL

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
dotnet test                                       # 109 test, chạy ~300ms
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

## Năm cái bẫy đã mắc phải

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

## Quy ước

- Xoá mềm: entity có `DeletedAt`, `AppDbContext` đặt global query filter. Muốn thấy bản ghi đã xoá thì
  `IgnoreQueryFilters()`.
- Kiểm quyền sở hữu bằng `ResourceGuard` trong service, không làm ở controller.
- Enum lưu dạng `int`, **chỉ được thêm giá trị mới**, không đổi số cũ.
- DTO trả sẵn số liệu đã tính (`progressPercent`, `daysUntil`...) để client không phải tự suy — nhiều
  client tự tính là bắt đầu lệch nhau.
- `RelatedId` kiểu trỏ nhiều bảng (như `Reminder`) thì không có khoá ngoại, nên service **phải** tự
  kiểm chủ sở hữu và chịu được trường hợp bản ghi gốc đã bị xoá.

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

## CORS

Lấy từ config `Cors:AllowedOrigins`, không có giá trị mặc định — thiếu là app không khởi động được.
Thêm origin mới (ví dụ cổng Flutter web) vào `appsettings.Development.json`.
