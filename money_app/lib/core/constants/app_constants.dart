/// App-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = 'Chi Gọn';
  static const String appVersion = '1.0.0';

  /// Địa chỉ nhận góp ý hiện ở màn Hỗ trợ. Để trống thì màn đó ẩn mục liên hệ, còn hơn
  /// hiện một địa chỉ không ai đọc. Đặt bằng `--dart-define=SUPPORT_EMAIL=...`.
  static const String supportEmail = String.fromEnvironment('SUPPORT_EMAIL');

  /// Địa chỉ bản web, nơi có trang điều khoản và chính sách bảo mật. Để trống thì ẩn các đường
  /// dẫn đó; bản gửi lên cửa hàng bắt buộc phải có. Đặt bằng `--dart-define=WEB_URL=...`.
  static const String webUrl = String.fromEnvironment('WEB_URL');
}

/// Route names
class RouteNames {
  RouteNames._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String transactionList = '/transactions';
  static const String addTransaction = '/transactions/add';
  static const String editTransaction = '/transactions/edit';
  static const String walletList = '/wallets';
  static const String addWallet = '/wallets/add';
  static const String walletDetail = '/wallets/:id';
  static const String budgetList = '/budgets';
  static const String addBudget = '/budgets/add';
  static const String subscriptionList = '/subscriptions';
  static const String recurringList = '/recurring';
  static const String categoryList = '/categories';
}

/// Storage keys
class StorageKeys {
  StorageKeys._();

  static const String authToken = 'auth_token';

  /// Vé làm mới phiên; API trả kèm ở cả /auth/login lẫn /auth/register.
  static const String refreshToken = 'refresh_token';
  static const String user = 'user';

  /// Khoá app: mã PIN đã băm, có dùng vân tay/khuôn mặt không, số lần nhập sai.
  static const String appLockPin = 'app_lock_pin';
  static const String appLockBiometric = 'app_lock_biometric';
  static const String appLockFailures = 'app_lock_failures';

  /// Id khách hàng sở hữu dữ liệu đang nằm trong SQLite.
  static const String localDataOwner = 'local_data_owner';

  /// Hạn mức của gói đang dùng, lấy từ server lần gần nhất.
  static const String planLimits = 'plan_limits';

  /// Cách xếp danh mục trong màn chọn ('frequency'); vắng mặt = theo tên.
  static const String categorySort = 'category_sort';

  /// Mã ngôn ngữ người dùng tự chọn ('vi'/'en'); vắng mặt = theo hệ điều hành.
  static const String languageCode = 'language_code';

  /// Giao diện ('light'/'dark'/'system'); vắng mặt = sáng.
  static const String themeMode = 'theme_mode';

  /// Ngày đầu tuần ('monday'/'sunday'); vắng mặt = Thứ 2 (mặc định của app).
  static const String firstWeekday = 'first_weekday';
  static const String monthStartDay = 'month_start_day';

  /// Kiểu phân cách nghìn/thập phân khi hiển thị số tiền; vắng mặt = kiểu chấm
  /// (VD: 1.000.000,50). Tên hằng giữ nguyên dù enum đã đổi tên, để không mất giá trị
  /// người dùng đã lưu từ trước — xem `MoneyFormatCubit._readSeparatorStyle`.
  static const String moneyDisplayStyle = 'money_display_style';

  /// Cách đánh dấu số âm ('defaultColor'/'plusMinusSign'/'parentheses'); vắng mặt =
  /// chỉ dựa vào màu chữ.
  static const String moneyNegativeStyle = 'money_negative_style';

  /// Rút gọn số tiền lớn (2.300.000 → "2,3 triệu"); vắng mặt = tắt.
  static const String moneyAbbreviate = 'money_abbreviate';

  /// Có gắn đơn vị tiền (₫, USD...) sau số hay không; vắng mặt = có.
  static const String moneyShowCurrencyUnit = 'money_show_currency_unit';

  /// Luôn hiện phần thập phân dù bằng 0 (19.00 thay vì 19); vắng mặt = tắt.
  static const String moneyAlwaysShowDecimals = 'money_always_show_decimals';

  /// Định dạng ngày hiển thị; vắng mặt = dd/MM/yyyy.
  static const String dateFormatPattern = 'date_format_pattern';

  /// Giá trị mặc định điền sẵn cho "Không tính vào báo cáo" lúc thêm giao dịch mới.
  static const String excludeFromReportDefault = 'exclude_from_report_default';

  /// Id sự kiện đang bật chế độ du lịch; vắng mặt = tắt.
  static const String travelEventId = 'travel_event_id';

  /// Bật/tắt nhắc thêm giao dịch hàng ngày.
  static const String dailyReminderEnabled = 'daily_reminder_enabled';

  /// Giờ nhắc hàng ngày, lưu dạng "HH:mm".
  static const String dailyReminderTime = 'daily_reminder_time';

  /// Cách hiển thị tóm tắt mỗi kỳ trong sổ giao dịch ('moneyInOut'/'balance'); vắng mặt
  /// = tiền vào/tiền ra (mặc định của app từ trước tới nay).
  static const String overviewDisplayMode = 'overview_display_mode';
}