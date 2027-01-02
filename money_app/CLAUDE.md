# money_app/ — Flutter

Bloc/Cubit cho state, GetIt (`sl`) cho DI, Dio cho HTTP, Drift cho cache offline, go_router cho điều hướng.

## Một feature gồm những gì

```
lib/features/<tên>/
├── domain/entities/<tên>.dart              # entity + fromJson
├── domain/requests/create_<tên>_request.dart   # nếu feature có tạo/sửa
├── domain/requests/update_<tên>_request.dart
├── domain/repositories/<tên>_repository.dart
├── data/datasources/<tên>_remote_datasource.dart
├── data/repositories/<tên>_repository_impl.dart
└── presentation/
    ├── cubit/<tên>_cubit.dart              # `part '<tên>_state.dart';`
    ├── cubit/<tên>_state.dart              # `part of '<tên>_cubit.dart';`
    ├── pages/<tên>_list_page.dart, <tên>_form_page.dart
    └── widgets/                            # nếu có widget riêng của feature
```

**State và cubit tách file bằng `part`/`part of`**, đúng convention của flutter_bloc:
import file cubit là thấy luôn các state, không phải import thêm. Trước đây bảy feature
khai state **hai lần** — một bản trong `*_cubit.dart` (bản đang chạy) và một bản trong
`*_state.dart` không ai import.

**Tên file và tên class phải khớp tên feature.** Feature `recurring_transaction` từng
đặt file/class là `recurring_*`, nên grep theo tên feature không ra gì.

Thêm feature mới thì phải đăng ký ở `lib/core/di/injection.dart` (datasource → repository → cubit) và
gắn route ở `lib/core/routes/app_router.dart`. Quên đăng ký DI thì lỗi chỉ nổ lúc chạy, và quên
đăng ký route thì `context.push` chỉ báo lỗi lúc người dùng bấm — `/wallet-form` từng thiếu route
đúng kiểu đó nên chọn loại ví xong là đứt.

## Không truyền `Map<String, dynamic>` qua các tầng

Tạo/sửa đi bằng request model có kiểu ở `domain/requests/`, **đặt tên trùng DTO cùng nghĩa bên
`api/src/DDD.Application.Contracts/`** để đổi hợp đồng một bên là grep ra ngay bên kia:

```dart
await cubit.addTransaction(CreateTransactionRequest(
  walletId: wallet.id, categoryId: category.id, amount: amount, ...));
```

Map che lỗi rất giỏi: form ví tiết kiệm từng gửi `goalAmount`/`endDate` mà cả `WalletDto` lẫn
`CreateWalletRequest` bên `api/` đều không có hai trường đó, repository lặng lẽ bỏ đi và không
ai biết. Với request model thì chỗ đó là lỗi biên dịch.

Trường nào `null` trong request `Update*` nghĩa là **không đổi**, nên `toJson()` bỏ hẳn khoá đó
ra khỏi payload.

## Lỗi: chỉ có một kiểu, và thông điệp hiện thẳng cho người dùng được

`ApiService` quy mọi `DioException` về `AppException` (`core/errors/app_exception.dart`), lấy
`error.message` mà API trả sẵn trong lớp vỏ. Cubit emit `AppException.from(e).message`,
**không emit `e.toString()`** — làm vậy là đẩy `DioException [bad response]: ...` ra thẳng màn hình
người dùng, đúng như trước đây.

Không có mạng, quá thời gian chờ, hay 4xx/5xx không kèm body thì `AppException` tự chọn câu
tương ứng theo mã HTTP.

## Lệnh

```bash
flutter run -d chrome                                   # mặc định gọi http://localhost:5177/api
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5399/api
dart analyze lib                                        # phải sạch lỗi trước khi xong việc
```

**Hot reload không đủ** khi đổi đăng ký DI, asset (font, ảnh) hay schema Drift — phải hot **restart**.
Sửa xong mà "không thấy gì thay đổi" thì gần như luôn là lý do này.

## Ba cái bẫy đã mắc phải

**`fromJson` khai `required` cho trường mà API không trả** → parse ném lỗi → repository nuốt lỗi →
màn hình trắng trơn không báo gì. Trường nào không chắc chắn có thì để nullable, và repository
**đừng nuốt lỗi khi cache rỗng** — cứ ném lên để người dùng thấy màn hình lỗi thay vì danh sách trống.

**Tên trường JSON không phải lúc nào cũng đoán được.** `Category` trả `transactionType` chứ không phải
`type`. Đọc DTO bên `api/src/DDD.Application.Contracts/` thay vì đoán.

**Không hardcode id.** Category, ví, ngân sách đều dùng GUID lấy từ API. Từng có form gửi `'1'`–`'15'`
và nhận 400 từ mọi endpoint.

## Quy ước giao diện

- Chữ hiển thị: đặt trong `lib/l10n/app_vi.arb` và `app_en.arb`, kể cả state rỗng và thông điệp lỗi, đừng viết cứng
  trong code (`test/english_text_test.dart` bắt lỗi này). Các file `.arb` khác do `i18n/build.mjs` sinh ra. Căn lề dùng
  `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start`. Không có `BuildContext` thì dùng `appText`.
- Tên danh mục, gói, loại tiền có sẵn do server trả bằng tiếng Việt và là khoá để ghi nhanh, nhập file, sổ nợ tìm đúng
  danh mục. Hiện ra thì dùng `category.label` hoặc `systemName(...)`, so sánh thì dùng `category.name`.
- Mặc định theo vùng (ngôn ngữ, loại tiền, kiểu ngày, kiểu số, đầu tuần) lấy từ `DeviceLocale`. Test luôn chạy như máy
  ở Việt Nam (`test/flutter_test_config.dart`).
- Tiền: `NumberFormat.decimalPattern()` + đơn vị theo `wallet.currency` (`₫` cho VND, còn lại ghi mã
  tiền tệ). Đừng gắn cứng `₫`.
- Danh sách dài: hiện vài dòng rồi cho `showModalBottomSheet` xem đủ, đừng để thẻ dài vô hạn.
- Màn hình nào có cách tính dễ hiểu nhầm thì đặt một ô giải thích ngay trong form (xem mục tiêu tiết kiệm).
- Form sửa truyền `delete: FormDelete(...)` cho `FormPage` để có nút xoá: nhấn giữ trong danh sách chỉ là lối tắt, không ai tự đoán ra. Hộp thoại xác nhận
  nói rõ cái gì **không** bị ảnh hưởng.
- Dòng danh mục kèm thanh tỉ lệ dùng `CategoryShareRow`, để các thanh dài bằng nhau.
- Màu: lấy từ `AppTheme` (`cardColor`, `subtleColor`, `borderColor`, `textPrimary`...), **đừng viết
  `Colors.white` hay `Color(0xFF...)` cho nền và viền** — giao diện tối sẽ ra ô trắng. Các màu này là
  getter nên không đặt trong `const`, cũng đừng cất vào `static final`/field: đổi giao diện là kẹt màu cũ. `Colors.white` chỉ dùng cho chữ/icon nằm trên nền màu.
- Kiểu dáng chung nằm trong `AppTheme`, màn hình **đừng khai lại**: thanh tiêu đề, nút, bảng trượt (có sẵn thanh kéo), hộp thoại. Thẻ
  dùng `AppCard` (không viền, không bóng; chạm cả thẻ thì truyền `onTap`, dòng trong thẻ dùng `InkWell`, đừng dùng `GestureDetector` hay `Container` có nền vì không hiện màu lúc chạm), thẻ tổng số dư `AppTheme.heroDecoration`, tiêu đề bảng trượt `SheetHeader`, danh sách
  trống `EmptyState`, lỗi tải `LoadError`, ô chọn ví ở đầu màn `PickerPill`, thanh kỳ `PeriodBar`/`PeriodStepper`, nút tròn `CircleIconButton`.
- Mọi form tạo/sửa dựng bằng `FormPage` (`core/widgets/form_page.dart`): "Huỷ" ở góc, nút "Lưu" ở đáy, lỗi lưu hiện ngay trên nút (`error`), bàn phím số (`keypad`).
  Bên trong là các `FormCard`, mỗi dòng dùng `FormFieldRow`, `FormTextField`, `FormDateRow`, `FormStepper` (giá trị giữa hai nút lùi/tiến), `FormNoteRow`, `FormSwitchRow`, `CategoryFormRow`; chọn loại ở đầu form dùng
  `FormSegments`, câu giải thích dùng `FormHelpText` (trong thẻ) hoặc `FormNote` (ngoài thẻ). Số tiền chính của form để `AmountField(prominent: true)` ở dòng đầu. Dòng mở sang màn khác dùng `FormLinkRow`. Đừng vẽ dòng riêng.
- Trong danh sách giao dịch chỉ tiền vào có màu xanh, tiền ra để màu chữ thường: gần như dòng nào cũng là chi, tô đỏ hết thì không còn gì nổi bật.
- Icon và màu danh mục lấy qua `CategoryLook.of` ở chỗ đọc dữ liệu: danh mục nhập từ app khác chưa có hình thì đoán theo tên.
  Vẽ bằng `CategoryIconTile` (hoặc `CategoryAvatar`), đừng bọc thêm ô nền: hình đã có nền tròn sẵn. Màu đi theo icon nên form không cho chọn màu.
- Khối nào ở Tổng quan chưa có dữ liệu thì ẩn hẳn, đừng để ô trống. Nút cộng mở thẳng form ghi giao dịch, nhấn giữ mới ra menu.
- Icon đứng đầu dòng (form, menu, bảng chọn, màn trống) là hình nhiều màu cùng bộ với danh mục: `AppIconTile(AppIcon.…)`, đã chọn một ví cụ thể thì `WalletIconTile` (hình của đúng ví đó). Form có chọn hình thì dùng `IconPickerButton`.
  Vẽ thêm ở `icons/app-icons.mjs`. `Icon(Icons.…)` nét đơn chỉ dành cho nút bấm, mũi tên và menu ba chấm. Thanh dưới dùng `NavGlyph` (`icons/nav-icons.mjs`).
- Nút nào cũng phải có nền, đừng để chữ trơn: người dùng không biết là bấm được. `TextButton` đã có nền nhạt từ theme; nút trong hộp thoại dùng
  `SoftButton` (Huỷ/Đóng để mặc định, việc chính `ButtonTone.primary`, xoá `ButtonTone.danger`), "Xem tất cả" cạnh tiêu đề khối dùng `SectionLink`. Chọn một trong
  vài tab thì dùng `FormSegments`, hàng lọc dài dùng `FilterChipBar`, đừng tự vẽ tab.
- Nút và đường dẫn chỉ dùng `primaryColor`. Xanh lá và đỏ chỉ dành cho tiền vào, tiền ra (đỏ thêm cho việc xoá); cột biểu đồ dùng `chartIncome`/`chartExpense` cho đỡ chói. Nhãn viết hoa chữ đầu câu, không viết hoa từng từ.
- Font: Roboto đóng gói trong `assets/fonts/`, khai báo ở `pubspec.yaml`, bật ở `AppTheme.theme`.
  Không có bản SemiBold nên `FontWeight.w600` render ra Bold.

## Báo kết quả thao tác

**Không dùng `showSnackBar`.** Mọi thông báo đi qua `core/utils/app_log.dart`:
`AppLog.info(...)` khi thành công, `AppLog.error(...)` khi hỏng — ra thẳng debug console.
Snackbar tự tắt sau vài giây, cắt cụt thông điệp dài và chồng lên nội dung, đúng lúc cần
đọc kỹ một lỗi thì nó đã biến mất.

Gom về một chỗ chứ không rải `debugPrint`: muốn đổi cách hiển thị sau này thì chỉ sửa
trong `AppLog`.

## Widget dùng chung

`core/widgets/app_date_picker.dart` — **mọi chỗ chọn ngày phải dùng `showAppDatePicker`**,
đừng gọi `showDatePicker` của Material: nó bắt đầu tuần từ Chủ Nhật và giao diện lạc lõng
với phần còn lại của app.

## Mốc thời gian gửi lên API phải là UTC

`toJson()` của mọi request model tự gọi `.toUtc()`, **không tin chỗ gọi**. Postgres lưu
`timestamp with time zone` và Npgsql từ chối `DateTime` có `Kind=Unspecified`: gửi giờ địa phương
là API nổ `DbUpdateException` với thông điệp "An error occurred while saving the entity changes",
không nói được gì thêm.

Đã xảy ra thật: màn chuyển tiền lấy ngày thẳng từ `DateTime.now()` (giờ địa phương) nên **mọi** lần
chuyển tiền đều hỏng. Chuẩn hoá ở chỗ gọi thì sớm muộn cũng có màn hình quên.

Tạo giao dịch còn tệ hơn: nó đi qua hàng đợi ngoại tuyến nên lỗi rơi vào lượt đồng bộ và người dùng
không thấy gì — giao dịch nằm trong máy mãi mà server không có.

## Sổ giao dịch: phần tổng phải giải thích được danh sách

**Chuyển ví không phải thu nhập cũng không phải chi tiêu**, nên không cộng vào tiền vào/ra. Nhưng
danh sách **có** hiện những dòng đó, nên `Totals` mang thêm `transferIn`/`transferOut` và phần tóm
tắt có dòng "Chuyển ví". Thiếu dòng đó thì ví tiết kiệm hiện "Tiền vào 0" ngay trên một dòng
`+5.000.000` và trông như hỏng — đây là lỗi đã xảy ra thật.

**Hai tổng chỉ cộng trong một loại tiền** (app không có tỷ giá), lấy theo ví đang lọc hoặc ví mặc
định khi xem gộp. Xem gộp mà có ví khác loại tiền thì danh sách hiện cả hai còn tổng chỉ tính một —
phải nói ra bằng dòng "Chỉ tính giao dịch bằng VND...".

**Đừng gắn cứng `đ`** ở phần tổng: ví USD từng hiện "-65 đ" cho 65 đô.

**Kỳ "Tương lai" có `endDate = null`** ("từ bây giờ trở đi"). Mọi chỗ lọc theo ngày phải xử lý **từng
mốc độc lập** — datasource từng chỉ gửi ngày khi có *cả hai* mốc, nên tab Tương lai không gửi mốc nào
và API trả về 50 giao dịch mới nhất của mọi thời điểm.

`_refresh` của repository đọc lại từ SQLite sau khi lưu, không trả thẳng kết quả API: chỗ gọi hỏi một
phạm vi thì phải nhận đúng phạm vi đó.

## Ghi offline-first nuốt mất lỗi của server

Ví, giao dịch và **ngân sách** ghi vào SQLite rồi xếp hàng đồng bộ, repository trả về ngay. Nghĩa là
form **không bao giờ thấy** lỗi 4xx của server: nó rơi vào lượt đồng bộ sau. Bản ghi cục bộ ở lại
mãi, người dùng tưởng đã lưu xong, còn server thì không có gì.

Luật nào server kiểm được mà client cũng kiểm được thì **kiểm luôn ở client trước khi ghi** — xem
`_duplicateMessage` trong `budget_form_page.dart` cho luật "mỗi nhóm một ngân sách một tháng".
Kiểm này đọc cache cục bộ nên vẫn sót trường hợp bản ghi do thiết bị khác tạo; đó là lý do vẫn cần
một chỗ hiển thị lượt đồng bộ hỏng.

Sửa ví, sửa ngân sách và chuyển tiền thì khác: chúng đi qua `OfflineWriter`, có mạng là gọi thẳng API nên
form bắt được lỗi bình thường, chỉ mất mạng mới xếp hàng.

## Hạn mức theo gói

`core/plan/plan_limits.dart` giữ bản lưu của `GET /subscriptions/limits`. Ví ghi vào SQLite trước rồi mới gửi lên, nên
form phải tự chặn: để server từ chối sau thì ví nằm lại trong máy mãi. Màn mới nào tạo ví thì nghe `watchWalletLimit()`,
tạo danh mục chi thì xem `canCreateExpenseCategory`. Câu báo hết hạn mức dùng `PlanLimitBox` (`FormPage.planLimit`), có sẵn nút sang màn gói, đừng hiện như lỗi. Đổi hạn mức ở `FreePlan` bên API thì đổi cả `PlanLimits.free`.

Mua gói đi qua `PlanPurchaseCubit` (singleton, vì kết quả mua có thể tới ở lần mở app sau). Chỉ gọi `complete()` khi server đã mở gói: gọi sớm mà
server hỏng thì khách mất tiền và cửa hàng không báo lại nữa. Plugin chỉ nằm trong `GooglePlayStore`, test dùng `FakePlanStore`.

Đổi gói tháng sang gói năm (`change`) chỉ mở cho gói mua qua Google Play, và luôn phải báo cửa hàng gói nào bị thay: bán như gói mới là khách bị
thu tiền cả hai. Đang đổi dở thì nhớ ở `plan_changing_to`, vì người có Premium bình thường không được hỏi lại cửa hàng lúc mở app.

## Thiết bị đăng nhập

`core/device/device_identity.dart` giữ danh tính máy này: `deviceId` là UUID sinh một lần rồi lưu
trong `SharedPreferences`. **Mọi lần đăng nhập và đăng ký đều phải gửi kèm** — API trả 400 nếu thiếu,
vì không có id thì không đếm được thiết bị theo gói.

Tên thiết bị hiện chỉ tới mức nền tảng ("Android", "Web (macOS)") vì lấy tên máy thật cần thêm
`device_info_plus`. Ghi "Android" còn hơn đoán sai một cái tên.

Đăng nhập khi đã đủ hạn mức thì API trả 403 `DEVICE_LIMIT_REACHED`; `AppException.from` bóc nó thành
`DeviceLimitException` **kèm danh sách thiết bị**, `AuthCubit` emit `AuthDeviceLimitReached`, và màn
đăng nhập mở `showDeviceLimitSheet` để người dùng chọn máy muốn đăng xuất rồi đăng nhập lại với
`revokeDeviceId`. Đừng tự chọn hộ — đăng xuất nhầm là người dùng mất phiên đang dùng.

`FcmToken` chỉ có khi build kèm `--dart-define-from-file=firebase.json` (xem `docs/phat-hanh.md`). Firebase đổi token ngoài luồng
đăng nhập, nên mỗi lần đổi phải gọi `DeviceRepository.updateFcmToken`.

## Lưu trữ cục bộ (SQLite qua Drift)

**Tiền lưu bằng số nguyên phần trăm đơn vị** — 10.000 đ là `1000000`. Quy đổi qua
`core/utils/money.dart`, đừng tự nhân chia tại chỗ gọi. Nhân 100 cho mọi loại tiền để
khớp đúng `decimal(18,2)` của server, không tra bảng số lẻ theo ISO.

**Từ schema v4 trở đi, migration phải giữ nguyên dữ liệu.** Bước v2→v3 còn được xoá
bảng dựng lại vì lúc đó bảng local mới chỉ là cache đọc. Khi đường ghi đã đi qua outbox,
bảng local giữ giao dịch người dùng tạo lúc không có mạng và chưa từng lên server — xoá
bảng là mất trắng, không rollback được. Migration có test thật ở
`test/schema_migration_test.dart`, thêm bước mới thì thêm test theo.

**Ba cột đồng bộ** có ở mọi bảng nghiệp vụ: `remoteUpdatedAt` (mốc do server đóng dấu,
không dùng giờ máy), `isDeleted` (bia mộ — xoá thẳng dòng thì lần đồng bộ sau server gửi
lại), `isSynced`.

## Tính tiền tại máy

`core/finance/finance_calculator.dart` là **bản sao có chủ đích** của
`TransactionRepository` bên API — số dư ví, tổng thu/chi, số đã tiêu của ngân sách.
Hai bản phải ra đúng cùng một con số; lệch nhau thì app và web-admin hiện hai số khác
nhau cho cùng một tháng mà không ai biết bên nào sai.

**"Tiền vào" gồm cả khoản vay**, không chỉ thu nhập: khoản vay làm số dư ví tăng thật
(`balanceSign` dương), bỏ ra ngoài thì phần tóm tắt mâu thuẫn với số dư hiện ngay bên
trên. Hai vế chuyển tiền thì vẫn nằm ngoài cả tiền vào lẫn tiền ra — chúng chỉ dời tiền
giữa hai ví của cùng một người.

Màn hiện lúc mở app **không được gọi `getRows`**: dựng cả sổ 8.500 giao dịch mất hơn một giây trên máy yếu. Hỏi theo kỳ thì dùng `getRowsIn`,
hỏi số dư thì `getBalanceRows` (SQLite cộng sẵn), luật tính vẫn nằm ở `FinanceCalculator`.

`FinanceLocalDataSource.getRows` giữ lại kết quả tới khi SQLite báo có thay đổi (`total_changes()`), nên cứ gọi cho từng con số.
Đọc danh sách dài ra màn hình thì qua `mapInChunks`: dựng vài nghìn đối tượng một hơi là máy yếu đứng hình.

Hàm ở đây là hàm thuần, nhận và trả số nguyên phần trăm đơn vị, không đụng database.
Sửa quy tắc ở một bên thì phải sửa cả bên kia, chụp lại fixture bằng
`test/fixtures/capture_snapshot.py`, rồi chạy `test/finance_parity_test.dart` — bộ test
đó đối chiếu từng con số với API trên dữ liệu demo (5 ví, 4 kỳ, 5 ngân sách, có cả ví
USD và giao dịch ghi cho tương lai).

## Chiều đọc dữ liệu

Ví và giao dịch đọc **từ máy trước, gọi mạng sau**: repository trả ngay dữ liệu trong
SQLite rồi làm mới ở nền. Máy trống mà mạng cũng hỏng thì **ném lỗi** — nuốt đi là màn
hình hiện "Chưa có dữ liệu", vừa sai sự thật vừa giấu lỗi thật.

Nút tải lại phải truyền `forceRefresh: true` xuống repository, không thì nó chỉ nhận
lại đúng dữ liệu vừa xem.

Số dư ví, tổng thu/chi và số đã tiêu của ngân sách **tính tại máy** qua `FinanceService`,
không hỏi API. Nhắc nhở, định kỳ, sự kiện, gói đăng ký, nhóm danh mục và loại tiền nằm ở `RecordCache`: hiện bản
trong máy ngay (`getSaved...`, null là máy chưa từng tải), rồi mới hỏi server. Màn mới cũng làm vậy, đừng chờ server rồi mới hiện.

**Không có entity Goal riêng.** Một ví tiết kiệm (`WalletType.savings`) đặt số tiền mục
tiêu (`targetAmount`) CHÍNH LÀ một mục tiêu — lưu riêng thành bảng khác thì nó lệch với
số dư thật của chính ví đó ngay lần đầu người dùng gửi tiền vào. Nhờ vậy mục tiêu cũng đọc
từ máy trước như mọi ví khác; tiến độ (`FinanceCalculator.goalProgressPercent` và các hàm
`goal*` khác) tính tại máy từ số dư đã đọc, không hỏi API — xem `SavingsGoalListPage`.

**Đọc là đọc thuần — không gọi mạng.** Repository chỉ đọc SQLite; kéo dữ liệu về là việc
của `SyncEngine`. Trước đây mỗi lượt đọc bắn kèm một lượt làm mới nền, và đó chính là thứ
khiến không thể nghe `watchChanges` (đọc → làm mới → ghi → báo đổi → đọc lại, vô tận).
Đừng thêm lại lời gọi mạng vào đường đọc.

`TransactionCubit` và `WalletCubit` nghe `FinanceService.watchChanges()` để nạp lại sau
mỗi lượt đồng bộ.

Tổng quan, hồ sơ và gói đang dùng cũng có sẵn trong máy. Màn đầu tiên lúc mở app **không được chờ mạng**: hỏi server trước thì mất server là
đứng hơn nửa phút. `ServerReachability` (gắn vào Dio) nhớ là đang mất server để các lần gọi sau báo hỏng ngay, và báo `onRestored` khi có lại.

Không tới được server (`AppException.isOffline`) không phải là bị từ chối: không xoá phiên đăng nhập, không đếm vào số lần thử của hàng đợi.

## Ghi nhanh

`features/quick_entry/` đọc câu "cà phê 35k hôm qua" ngay tại máy, không gọi mạng. Nó nhận ra danh mục
có sẵn bằng **tên** (`CategoryGuesser._keywords`, và "Thu nợ"/"Trả nợ" ở sổ nợ), nên đổi tên danh mục hệ
thống bên `api/` thì phải đổi theo ở đây, không thì nó thôi đoán mà không báo gì.
Đọc cả câu tiếng Anh ("coffee $4.50 yesterday", "lent Ann 20"), và câu của thứ tiếng đang chọn nếu có trong
`i18n/quick-entry/` (`LocalEntryRules`, bản web là `compile` trong `quickEntry.ts`). Bản web có bản sao ở `web-app/src/modules/transactions/`
(`quickEntry.ts`, `guessCategory.ts`) và `shared/utils/systemNames.ts`, cùng bộ câu thử.

## Sự kiện và chế độ du lịch

`TravelModeCubit` (singleton) giữ id sự kiện đang bật, lưu theo **máy**. Chỗ nào tạo giao dịch mới thì hỏi
`activeEvent()`, đừng đọc thẳng `state`: hàm đó tự tắt khi sự kiện đã kết thúc hoặc bị xoá ở máy khác.

Sửa giao dịch mà máy chưa tải được sự kiện của nó thì gửi `eventId` null (giữ nguyên), không gửi giá trị "bỏ".

Phí chuyển tiền là một khoản chi riêng, ghi sau khi chuyển xong; sửa hay xoá lần chuyển không kéo theo khoản phí.

## Nhập từ file

`features/transaction_import/`: `TableReader` (CSV/xlsx thành bảng) → `ImportTable` (đoán cột) →
`ImportRowParser` (từng dòng) → `ImportPlan` (ví, danh mục, trùng). Bốn bước đều là hàm thuần.

- Đổi tên cột hay nhãn loại giao dịch trong `TransactionCsvExporter` thì sửa cả `ImportField` và
  `_typeOf`: file app xuất ra phải nhập lại được mà không sinh thêm giao dịch.
- Chuyển ví trong file được ghi thành **điều chỉnh số dư**, vì hai vế phải do server ghép.
- File Money Lover (UTF-16, ngăn bằng tab) không có cột loại giao dịch: chuyển ví nhận ra bằng tên danh mục
  (`_transferCategories`, bản web là `TRANSFER_CATEGORIES`).
- File không ghi danh mục cha, nên danh mục tạo lúc nhập được gắn cha theo tên (`ImportCategoryParent`, bản web là `importCategoryParent.ts`).
- Bản web có bản sao của bốn bước này ở `web-app/src/modules/data-files/`, sửa quy tắc thì sửa cả hai.
- Tên người gần giống người đã có (`ImportPersonMatch`, bản web là `importPeople.ts`) thì hỏi ở bước xem trước, mặc định giữ nguyên tên trong file.
- Ghi nhiều bản ghi một lượt thì dùng `SyncDao.queueNew` trong một database transaction.

## Ngày bắt đầu tháng

Người dùng chọn được ngày 1-28 ở Cài Đặt, lưu theo **máy**. Đừng tự viết `DateTime(năm, tháng)` để ra "tháng này": gọi
`MonthStart.of(ngày)`, `TransactionPeriod` hoặc `BudgetPeriodCalculator`. Web truyền `monthStartDay`
cho server. Ngân sách đã tạo giữ nguyên kỳ của nó. Bản web có cài đặt riêng, không theo máy này.

## Hoá đơn

Chung bảng, cubit và form với giao dịch định kỳ (`features/recurring_transaction/`), phân biệt bằng `isBill`. Trả hoá đơn mở form
Thêm giao dịch điền sẵn (`AddTransactionSheet(bill: ...)`). `RecurringTransaction.completeOccurrence` phải ra cùng ngày với
`RecurringRule.CompleteOccurrence` bên API, vì lúc mất mạng app tự chuyển kỳ.

## Xuất file

`TransactionCsvExporter.rows` là bảng chung cho cả CSV lẫn Excel (`XlsxWriter`). `ExportPage` lấy cả sổ một lần rồi lọc tại máy bằng
`ExportFilter`.

## Widget màn hình chính

`core/home_screen_widget/` tính sẵn rồi ghi **chữ** xuống cho hệ điều hành; phần native (`MonthWidgetProvider.kt`,
`ios/MonthWidget/`) chỉ vẽ, không tính tiền. Đổi tên khoá thì phải sửa cả ba nơi. Bật khoá app thì số tiền bị che, đăng xuất
thì xoá trắng: widget nằm ngoài màn khoá nên ai cầm máy cũng thấy.

Trên iOS, địa chỉ mở app phải có `?homeWidget`, thiếu nó thì plugin bỏ qua lượt bấm. App và widget dùng chung App Group
`group.com.supperapp.moneyApp`; đổi bundle id thì đổi cả nhóm này.

## Khoá app

`features/app_lock/`. Lớp che (`AppLockGate`) nằm **trên** Navigator, gắn ở `builder` của `MaterialApp`, nên
che được cả hộp thoại và thông báo mở màn mới cũng không chen lên trên. Hệ quả: trong `LockScreen` không
gọi được `showDialog` hay `Navigator`.

Mã PIN 4 hoặc 6 số, độ dài lưu kèm mã; mã đặt từ bản cũ không ghi độ dài là mã 6 số.

Mã PIN là của tài khoản, không phải của máy: đăng xuất hoặc người khác đăng nhập thì phải xoá
(`onSessionEnded`, `LocalDataOwner.onWiped`), không thì người sau bị khoá bằng mã của người trước.

`MainActivity` phải là `FlutterFragmentActivity` và theme phải là `Theme.AppCompat`, đổi lại là vân tay
trên Android hỏng.

## Ví người khác chia sẻ

- `WalletLoaded.wallets` **chỉ có ví của mình**; ví dùng chung nằm ở `sharedWallets`, cần cả hai thì
  dùng `allWallets`. Tách như vậy để màn mới viết sau mặc định là đúng.
- `getCategories()` trả cả danh mục riêng của người chia sẻ (báo cáo cần tên của chúng). Màn chọn danh
  mục phải lọc qua `.mine` hoặc `.ofWalletOwner(...)`.
- `sharedWallets` của `/sync/changes` là **toàn bộ** danh sách, không phải phần thay đổi. Có ví mới thì
  `SyncEngine` tải lại từ đầu, vì giao dịch cũ của ví đó nằm trước mốc đồng bộ; ví nào không còn trong
  danh sách thì xoá khỏi máy.
- Hiện nút sửa/xoá giao dịch theo `Transaction.canEdit`.
- Push có `type` mới thì thêm màn cần mở vào `PushNotificationService.routeOf`, không thì bấm vào chỉ mở app.
- Nhắc nhở do server gửi push, hoặc do máy tự đặt lịch khi máy không nhận được push. Hỏi `PushNotificationService.canReceive` (có mã nhận thật),
  đừng suy ra từ việc Firebase khởi tạo được: iPhone ký bằng tài khoản miễn phí từng mất nhắc nhở ở cả hai đường vì vậy.

## Ghi khi không có mạng

Tạo/xoá giao dịch **không chờ server**: ghi vào SQLite với id sinh tại máy (`uuid`),
đánh dấu `isSynced = false`, rồi xếp vào `SyncQueue`. `SyncEngine.syncNow()` đẩy hàng đợi
lên trước rồi mới kéo thay đổi về — kéo trước thì bản server (cũ hơn) ghi đè lên thứ
người dùng vừa tạo mà chưa kịp gửi.

Khi áp dữ liệu server về, bản ghi có `isSynced = false` **bị bỏ qua**: đó là thay đổi tại
máy chưa gửi đi, đè lên là mất trắng và im lặng.

Giao dịch, ví và ngân sách đều ghi qua hàng đợi. Danh mục thì không — chủ yếu do server
cấp sẵn.

`MainPage` đồng bộ một lượt lúc vào app và mỗi khi mạng có lại (`ConnectivityService`),
có cờ chặn hai lượt chạy chồng nhau. Lúc app đang hiện thì thêm một lượt mỗi phút, và một lượt ngay khi có
push `own_activity` hoặc `shared_wallet`.

`ApiService` gửi kèm header `X-Device-Id` ở mọi request: server dựa vào đó để báo cho **các máy khác** của cùng
người dùng mà không báo lại chính máy vừa ghi.

Chuyển tiền lúc mất mạng nằm trong hàng đợi dưới tên `transfer`, với id hai vế sinh tại máy; mã nhóm chính là
id vế đi, ở cả app lẫn `TransactionService.CreateTransferAsync`.

## Danh mục theo ví và gộp danh mục

Màn nào cho chọn danh mục thì lọc qua `usableIn(wallet, keep: ...)`; `keep` là danh mục giao dịch đang sửa, thiếu nó thì
mở giao dịch cũ ra là mất danh mục.

Gộp danh mục cần có mạng: server chuyển giao dịch, ngân sách và danh mục con trong một transaction. Trước đó app đẩy hết
hàng đợi lên; còn bản ghi chưa gửi nhắc tới danh mục nguồn thì không cho gộp, vì gửi sau sẽ trỏ vào danh mục đã xoá.

`WalletLoaded.wallets` không có ví đã lưu trữ (nằm ở `archivedWallets`). Tra tên ví của giao dịch cũ thì dùng `allWallets`.

Thêm cột vào `wallets_table` thì phải thêm cả vào `newColumns` của bước v3→v4 trong `app_database.dart`.

## Cache và làm mới

`TransactionCubit` cache theo khoá (ví + khoảng thời gian) để đổi tab không gọi lại API. Khi đổi dữ
liệu (thêm/sửa/xoá giao dịch) phải `_invalidateCache()`, và mọi response về muộn phải kiểm khoá còn
khớp với trạng thái hiện tại trước khi `emit` — không thì tab A hiện dữ liệu của tab B.

## Ảnh đính kèm

`photos_table` giữ ảnh trong SQLite, nên đính kèm được lúc mất mạng; `transactions_table.photo_ids` là danh sách server biết.
Muốn biết giao dịch có ảnh nào thì gọi `TransactionPhotoRepository.idsOf`, đừng đọc thẳng cột đó: nó thiếu ảnh chưa gửi và còn
ảnh vừa bỏ. Vì vậy `Transaction` cũng không có trường ảnh.

Ảnh vào hàng đợi sau giao dịch của nó. Ảnh đã gửi thì máy chỉ giữ 100 ảnh gần nhất, ảnh cũ hơn tải lại khi mở.

Thêm plugin có bản web mà lúc chạy báo `MissingPluginException` thì xoá `.dart_tool/flutter_build` rồi build lại.

## Sổ giao dịch, lịch và tìm kiếm

Ba màn dùng chung `TransactionDayCard`. Số dư cuối ngày (`FinanceService.balanceHistory`) phải khớp `periodBalance`, và ẩn đi khi
đang lọc: danh sách lúc đó không còn giải thích được con số.

Trong sổ, khối tổng nằm trong trang của từng kỳ và cuộn theo danh sách; số dư và thanh kỳ vẽ đè bên trên (`_buildFloatingHeader`), số dư trôi
theo tay cuộn còn thanh kỳ dừng ở mép trên.

Nhấn giữ một giao dịch ở danh sách nào cũng mở `showTransactionMenu`. Việc sửa, sao chép, xoá nằm ở `transaction_actions.dart`, màn chi tiết dùng chung.

## Trợ lý AI và quét hoá đơn

Mọi chỗ gửi dữ liệu cho AI phải qua `ensureAiAccess(context)`: nó kiểm gói và hỏi đồng ý trước khi gửi. Lối vào ẩn theo
`AssistantStatusCubit.isAvailable`. Hoá đơn khác loại tiền với mọi ví thì để trống số tiền, ghi số gốc vào ghi chú.

## Giao dịch từ ngân hàng

Hai nguồn, gộp ở `BankInbox.merge`: máy chủ (ngân hàng liên kết qua SePay) và thông báo trên máy (chỉ Android,
`BankNotificationService.kt`). Thông báo **không được gửi lên máy chủ**, nằm ở `noBackupFilesDir`, xoá khi đăng xuất, và
không bao giờ giữ tin có OTP. Danh sách app ngân hàng nằm ở cả file Kotlin lẫn `BankNotificationParser.bankNames`, sửa thì sửa cả hai.

`BankNotificationParser` thà bỏ sót còn hơn đọc sai: thêm mẫu tin mới thì thêm câu thử vào `test/bank_inbox_test.dart`, cả câu phải bỏ qua.

Gradle 8.14 không chạy với JDK 25 đi kèm Android Studio mới. Build Android thì đặt
`GRADLE_OPTS="-Dorg.gradle.java.home=$(/usr/libexec/java_home -v 17)"`.
