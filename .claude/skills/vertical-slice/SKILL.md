---
name: vertical-slice
description: Dựng một tính năng xuyên suốt từ API xuống Flutter — DTO, service, controller, DI, rồi entity/datasource/repository/cubit/màn hình bên app. Dùng khi người dùng yêu cầu "làm phần X đi" với X là một tính năng người dùng cuối nhìn thấy được.
---

# Dựng một tính năng xuyên tầng

Thứ tự dưới đây có lý do: mỗi bước kiểm chứng được ngay bằng bước trước, nên lỗi lộ ra sớm thay vì dồn
hết vào lúc mở app.

## Trước khi viết: kiểm tra cái gì đã có

Entity và repository thường **đã tồn tại sẵn** từ đợt dựng khung ban đầu, chỉ thiếu service trở lên.

```bash
ls api/src/DDD.Domain/Entities/ api/src/DDD.Domain/Interfaces/Repositories/
ls money_app/lib/features/
```

Đọc entity trước khi thiết kế DTO — cột nào có sẵn quyết định phần lớn thiết kế.

## Phía API

1. `Application.Contracts/<Tên>/<Tên>Dtos.cs` — DTO trả **số liệu đã tính sẵn**
   (`progressPercent`, `daysUntil`, `statusName`...). Client nào cũng tự tính là các client bắt đầu lệch nhau.
2. `Application/<Tên>/I<Tên>Service.cs` + `<Tên>Service.cs` — toàn bộ nghiệp vụ. Bắt buộc:
   - `_guard.RequireCustomerId()` để lấy chủ sở hữu, `_guard.EnsureCustomer(...)` khi đọc bản ghi cũ.
   - Validate ném `ArgumentException` với **thông điệp tiếng Việt** (middleware đổi thành 400).
   - Trạng thái nên **suy ra** từ dữ liệu thay vì lưu cột riêng — cột lưu sẵn sẽ lệch.
3. `HttpApi.Host/Controllers/<Tên>Controller.cs` — `[Authorize]` ở class, route `{id:guid}`,
   controller chỉ gọi service.
4. Đăng ký DI ở `HttpApi.Host/Extensions/ApplicationExtensions.cs`. **Quên bước này là 500 lúc chạy.**
5. `dotnet build` rồi kiểm chứng theo skill `verify-api`.

## Phía Flutter

Sao chép cấu trúc của một feature đã xong (`money_app/lib/features/goal/` là bản mẫu tốt):

```
domain/entities/<tên>.dart            # fromJson — trường không chắc chắn thì để nullable
domain/repositories/<tên>_repository.dart
data/datasources/<tên>_remote_datasource.dart
data/repositories/<tên>_repository_impl.dart
presentation/cubit/<tên>_cubit.dart   # Initial/Loading/Loaded/Error trong cùng file
presentation/pages/<tên>_list_page.dart, <tên>_form_page.dart
```

Rồi:

6. Đăng ký DI ở `lib/core/di/injection.dart`: datasource → repository → cubit.
7. Thêm route ở `lib/core/routes/app_router.dart`.
8. Thêm lối vào thật sự cho người dùng — thường là menu trong tab "Tài khoản"
   (`features/wallet/presentation/pages/wallet_list_page.dart`). **Tính năng không có lối vào coi như chưa làm.**
9. `dart analyze lib` phải sạch lỗi.

## Chất lượng màn hình

- Trạng thái rỗng phải gợi ý việc nên làm, không chỉ ghi "Chưa có dữ liệu".
- Có trạng thái lỗi kèm nút "Thử lại", có kéo-để-làm-mới.
- Cách tính nào dễ hiểu nhầm thì đặt ô giải thích ngay trong form.
- Xoá: nhấn giữ + hộp thoại nói rõ cái gì **không** bị ảnh hưởng.
- Toàn bộ chữ hiển thị bằng tiếng Việt.

## Báo cáo

Nêu các quyết định thiết kế đáng chú ý kèm lý do, bảng kiểm chứng thật, và nhắc người dùng **restart API
+ hot restart app** nếu có đổi đăng ký DI.
