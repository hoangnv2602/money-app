---
name: ef-migration
description: Thêm và áp migration EF Core cho api/, gồm cả bước đọc lại file sinh ra để bắt lệnh xoá index/cột ngoài ý muốn và viết SQL vá dữ liệu cũ. Dùng khi đổi entity, configuration hoặc khi gặp lỗi "relation does not exist".
---

# Thêm migration EF Core

## Lệnh

```bash
cd api
dotnet ef migrations add <TênMôTảThayĐổi> \
  -p src/DDD.EntityFrameworkCore -s src/DDD.HttpApi.Host

dotnet run --project src/DDD.DbMigrator      # áp vào DB
```

Tên migration mô tả **thay đổi nghiệp vụ** (`WalletCentricBudgetsTransfersAndUserCategories`), không
phải `Update1`.

## Bắt buộc: đọc file migration trước khi áp

`migrations add` sinh diff từ *toàn bộ* configuration hiện tại so với snapshot. Nếu một file
configuration đang dở dang hoặc bị xoá nhầm, migration sẽ chứa lệnh drop mà bạn không hề định làm.

Đã xảy ra thật: `CustomerConfiguration.cs` bị làm rỗng → migration sinh ra kèm lệnh xoá
`IX_Customers_Email`. Phải khôi phục file configuration rồi sinh lại migration.

Quét file vừa sinh, tìm: `DropColumn`, `DropIndex`, `DropTable`, `DropForeignKey`. Cái nào không nằm
trong ý định thì **dừng lại và sửa configuration**, đừng sửa tay file migration.

## Dữ liệu cũ cần vá thì viết SQL vào chính migration

Đổi cột `nullable` → `required`, hoặc thêm cột `required`, thì hàng cũ sẽ vi phạm ràng buộc. Chèn
`migrationBuilder.Sql(...)` **trước** lệnh đổi schema để lấp dữ liệu trước — xem
`SoftDeleteTokenHashingAndRecurrenceRework` làm mẫu.

## Gỡ migration chưa áp

```bash
dotnet ef migrations remove -p src/DDD.EntityFrameworkCore -s src/DDD.HttpApi.Host
```

Báo "has already been applied to the database" nghĩa là migration đã vào DB rồi; phải revert trong DB
trước, hoặc viết migration mới đè lên. **Đừng xoá tay file migration đã áp** — snapshot sẽ lệch với DB.

## Sau khi áp

```bash
dotnet test                                             # 104 test
dotnet run --project src/DDD.DbMigrator -- demo         # dựng lại dữ liệu demo
```

Rồi kiểm chứng bằng skill `verify-api`. Lỗi `relation "X" does not exist` lúc chạy app hầu như luôn
nghĩa là có migration chưa được áp.
