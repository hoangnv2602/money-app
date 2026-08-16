# api/ — .NET 10 + PostgreSQL

Phân tầng DDD. Phụ thuộc chỉ đi một chiều: `HttpApi.Host` → `Application` → `Domain`, còn
`EntityFrameworkCore` cài đặt các interface mà `Domain` khai báo.

| Project | Chứa gì | Không được chứa gì |
|---|---|---|
| `DDD.Domain` | Entity, enum, interface repository | EF Core, DTO, HTTP |
| `DDD.Application.Contracts` | DTO request/response | Logic |
| `DDD.Application` | Service — toàn bộ nghiệp vụ | SQL, `DbContext` |
| `DDD.EntityFrameworkCore` | `AppDbContext`, configuration, repository, seeder | Nghiệp vụ |
| `DDD.HttpApi.Host` | Controller, middleware, DI | Nghiệp vụ (controller chỉ gọi service) |
| `DDD.DbMigrator` | Chạy migration + seed | |

## Lệnh hay dùng

```bash
dotnet run --project src/DDD.HttpApi.Host        # :5177, tự lấy Development
dotnet test                                       # 104 test, chạy ~100ms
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

## Bốn cái bẫy đã mắc phải

**Route `{id}` nuốt mất literal.** `[HttpGet("{id}")]` bắt luôn `/transactions/overview` và trả 400
"The value 'overview' is not valid". Mọi route có tham số id phải viết `{id:guid}`.

**`[AllowAnonymous]` đặt ở cấp class đè lên `[Authorize]` của từng action.** Controller nào vừa có
endpoint công khai vừa có endpoint cần đăng nhập thì khai báo `[Authorize]` ở class và
`[AllowAnonymous]` cho từng action, không làm ngược lại.

**LINQ không dịch được `GroupBy` trên cột của navigation property.** Phải `GroupBy` theo khoá trước
rồi `.Join` sang bảng kia — xem `TransactionRepository.GetTopSpendingAsync`.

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
