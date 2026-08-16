# money_app/ — Flutter

Bloc/Cubit cho state, GetIt (`sl`) cho DI, Dio cho HTTP, Drift cho cache offline, go_router cho điều hướng.

## Một feature gồm những gì

```
lib/features/<tên>/
├── domain/entities/<tên>.dart          # entity + fromJson
├── domain/repositories/<tên>_repository.dart
├── data/datasources/<tên>_remote_datasource.dart
├── data/repositories/<tên>_repository_impl.dart
└── presentation/
    ├── cubit/<tên>_cubit.dart          # state + cubit chung một file
    └── pages/<tên>_list_page.dart, <tên>_form_page.dart
```

Thêm feature mới thì phải đăng ký ở `lib/core/di/injection.dart` (datasource → repository → cubit) và
gắn route ở `lib/core/routes/app_router.dart`. Quên đăng ký DI thì lỗi chỉ nổ lúc chạy.

## Lệnh

```bash
flutter run -d chrome                                   # mặc định gọi http://localhost:5177/api
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5399/api
dart analyze lib                                        # phải sạch lỗi trước khi xong việc
```

**Hot reload không đủ** khi đổi đăng ký DI, asset (font, ảnh) hay schema Drift — phải hot **restart**.
Sửa xong mà "không thấy gì thay đổi" thì gần như luôn là lý do này.

## Bốn cái bẫy đã mắc phải

**`fromJson` khai `required` cho trường mà API không trả** → parse ném lỗi → repository nuốt lỗi →
màn hình trắng trơn không báo gì. Trường nào không chắc chắn có thì để nullable, và repository
**đừng nuốt lỗi khi cache rỗng** — cứ ném lên để người dùng thấy màn hình lỗi thay vì danh sách trống.

**Tên trường JSON không phải lúc nào cũng đoán được.** `Category` trả `transactionType` chứ không phải
`type`. Đọc DTO bên `api/src/DDD.Application.Contracts/` thay vì đoán.

**`lib/core/constants/api_constants.dart` là file chết** — còn trỏ về `https://api.supperapp.com`,
`/api/v1` và khái niệm `books` đã bỏ. Base URL thật nằm ở `ApiService.baseUrl`. Đừng import file đó.

**Không hardcode id.** Category, ví, ngân sách đều dùng GUID lấy từ API. Từng có form gửi `'1'`–`'15'`
và nhận 400 từ mọi endpoint.

## Quy ước giao diện

- Chữ hiển thị: **tiếng Việt**, kể cả state rỗng và thông điệp lỗi.
- Tiền: `NumberFormat.decimalPattern()` + đơn vị theo `wallet.currency` (`₫` cho VND, còn lại ghi mã
  tiền tệ). Đừng gắn cứng `₫`.
- Danh sách dài: hiện vài dòng rồi cho `showModalBottomSheet` xem đủ, đừng để thẻ dài vô hạn.
- Màn hình nào có cách tính dễ hiểu nhầm thì đặt một ô giải thích ngay trong form (xem mục tiêu tiết kiệm).
- Xoá bằng nhấn giữ + hộp thoại xác nhận, nói rõ cái gì **không** bị ảnh hưởng.
- Font: Roboto đóng gói trong `assets/fonts/`, khai báo ở `pubspec.yaml`, bật ở `AppTheme.lightTheme`.
  Không có bản SemiBold nên `FontWeight.w600` render ra Bold.

## Cache và làm mới

`TransactionCubit` cache theo khoá (ví + khoảng thời gian) để đổi tab không gọi lại API. Khi đổi dữ
liệu (thêm/sửa/xoá giao dịch) phải `_invalidateCache()`, và mọi response về muộn phải kiểm khoá còn
khớp với trạng thái hiện tại trước khi `emit` — không thì tab A hiện dữ liệu của tab B.
