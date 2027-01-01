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
ls api/src/DDD.Domain/                 # folder tên feature, số nhiều
ls money_app/lib/features/
```

Đọc entity trước khi thiết kế DTO — cột nào có sẵn quyết định phần lớn thiết kế.

## Phía API

Mọi tầng dùng **cùng một namespace** `DDD.<Feature>` với `<Feature>` là tên số nhiều, và mỗi type
một file. Xem `api/CLAUDE.md` cho bản đồ đầy đủ.

1. `Application.Contracts/<Features>/` — DTO (một type một file) trả **số liệu đã tính sẵn**
   (`progressPercent`, `daysUntil`, `statusName`...). Client nào cũng tự tính là các client bắt đầu lệch nhau.
2. `Application.Contracts/<Features>/I<Tên>Service.cs` — **interface nằm ở Contracts**, không phải
   ở Application. Ghi `<exception>` cho từng lỗi nghiệp vụ.
3. `Application/<Features>/<Tên>Service.cs` — toàn bộ nghiệp vụ. Bắt buộc:
   - `_guard.RequireCustomerId()` để lấy chủ sở hữu, `_guard.EnsureCustomer(...)` khi đọc bản ghi cũ.
   - Validate ném `ArgumentException` với thông điệp hai thứ tiếng qua `Lang.Pick` (middleware đổi thành 400).
   - **Trả DTO, không trả entity.** Map ở service, không map ở controller.
   - Trạng thái nên **suy ra** từ dữ liệu thay vì lưu cột riêng — cột lưu sẵn sẽ lệch.
4. `HttpApi/<Features>/<Tên>Controller.cs` — `[Authorize]` ở class, route `{id:guid}`, controller
   chỉ gọi service. **Không `try/catch` để đổi mã lỗi** — middleware đã ánh xạ exception sang HTTP.
   Project này chỉ reference `Application.Contracts`, nên chạm vào entity là không compile được.
5. Đăng ký DI: service ở `HttpApi.Host/Extensions/ApplicationExtensions.cs`, repository ở
   `PersistenceExtensions.cs`. **Quên bước này là 500 lúc chạy.**
6. Đổi entity thì theo skill `ef-migration` — **đọc file migration vừa sinh** trước khi áp. Cột
   không nullable thêm vào bảng đã có dữ liệu sẽ nhận `defaultValue: 0` của EF; sửa thành giá trị
   đúng nghĩa, nếu không thì bản ghi cũ mang giá trị vô lý.
7. `dotnet build`, `dotnet test`, rồi kiểm chứng theo skill `verify-api`.

## Phía Flutter

Sao chép cấu trúc của một feature đã xong (`money_app/lib/features/goal/` là bản mẫu tốt):

```
domain/entities/<tên>.dart                  # fromJson — trường không chắc chắn thì để nullable
domain/requests/create_<tên>_request.dart   # nếu có tạo/sửa; KHÔNG truyền Map<String, dynamic>
domain/repositories/<tên>_repository.dart
data/datasources/<tên>_remote_datasource.dart
data/repositories/<tên>_repository_impl.dart
presentation/cubit/<tên>_cubit.dart         # `part '<tên>_state.dart';`
presentation/cubit/<tên>_state.dart         # `part of '<tên>_cubit.dart';`
presentation/pages/<tên>_list_page.dart, <tên>_form_page.dart
```

Request model đặt **tên trùng DTO cùng nghĩa bên `api/`** để đổi hợp đồng một bên là grep ra bên kia.
Cubit emit `AppException.from(e).message`, **không bao giờ `e.toString()`**.

Rồi:

8. Đăng ký DI ở `lib/core/di/injection.dart`: datasource → repository → cubit.
9. Thêm route ở `lib/core/routes/app_router.dart`. Route thiếu thì `context.push` chỉ nổ lúc người
   dùng bấm.
10. Thêm lối vào thật sự cho người dùng — thường là menu trong tab "Tài khoản"
    (`features/wallet/presentation/pages/wallet_list_page.dart`). **Tính năng không có lối vào coi như chưa làm.**
11. `dart analyze` phải sạch hoàn toàn, `flutter test` phải xanh.

## Chất lượng màn hình

- Trạng thái rỗng phải gợi ý việc nên làm, không chỉ ghi "Chưa có dữ liệu".
- Có trạng thái lỗi kèm nút "Thử lại", có kéo-để-làm-mới.
- Cách tính nào dễ hiểu nhầm thì đặt ô giải thích ngay trong màn hình.
- Xoá: nhấn giữ hoặc nút riêng + hộp thoại nói rõ cái gì **không** bị ảnh hưởng.
- Chữ hiển thị có ở cả `app_vi.arb` lẫn `app_en.arb`.

## Báo cáo

Nêu các quyết định thiết kế đáng chú ý kèm lý do, bảng kiểm chứng thật, và nhắc người dùng **restart API
+ hot restart app** nếu có đổi đăng ký DI.
