// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Chào mừng trở lại';

  @override
  String get loginCreateAccount => 'Tạo tài khoản mới';

  @override
  String get loginSubtitleLogin => 'Đăng nhập để quản lý tài chính';

  @override
  String get loginSubtitleRegister => 'Đăng ký để bắt đầu sử dụng';

  @override
  String get fullName => 'Họ và tên';

  @override
  String get pleaseEnterFullName => 'Vui lòng nhập họ tên';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Vui lòng nhập email';

  @override
  String get pleaseEnterValidEmail => 'Vui lòng nhập email hợp lệ';

  @override
  String get password => 'Mật khẩu';

  @override
  String get pleaseEnterPassword => 'Vui lòng nhập mật khẩu';

  @override
  String get passwordTooShort => 'Mật khẩu phải có ít nhất 6 ký tự';

  @override
  String get login => 'Đăng nhập';

  @override
  String get createAccount => 'Tạo tài khoản';

  @override
  String get or => 'Hoặc';

  @override
  String get continueWithGoogle => 'Tiếp tục với Google';

  @override
  String get noAccountYetRegister => 'Chưa có tài khoản? Đăng ký';

  @override
  String get alreadyHaveAccountLogin => 'Đã có tài khoản? Đăng nhập';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get chooseLanguage => 'Chọn ngôn ngữ';

  @override
  String get chooseWallet => 'Chọn ví';

  @override
  String get noWalletsYetCreateOne => 'Chưa có ví nào. Hãy tạo ví trước!';

  @override
  String get note => 'Ghi chú';

  @override
  String get enterNote => 'Nhập ghi chú';

  @override
  String get chooseCategory => 'Chọn danh mục';

  @override
  String get tabExpense => 'Khoản chi';

  @override
  String get tabIncome => 'Khoản thu';

  @override
  String get tabDebt => 'Vay/Nợ';

  @override
  String get otherGroup => 'Khác';

  @override
  String get noCategoriesForThisType => 'Chưa có danh mục nào cho loại này';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Không tìm thấy danh mục nào khớp \"$keyword\"';
  }

  @override
  String get search => 'Tìm kiếm';

  @override
  String get account => 'Tài khoản';

  @override
  String get reload => 'Tải lại';

  @override
  String get manageAccount => 'Quản lý tài khoản';

  @override
  String get savingsGoals => 'Mục tiêu tiết kiệm';

  @override
  String get reminders => 'Nhắc nhở';

  @override
  String get loggedInDevices => 'Thiết bị đã đăng nhập';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get theme => 'Giao diện';

  @override
  String get themeLight => 'Sáng';

  @override
  String get support => 'Hỗ trợ';

  @override
  String get aboutUs => 'Về ứng dụng';

  @override
  String get logout => 'Đăng xuất';

  @override
  String appVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get defaultUserName => 'Người dùng';

  @override
  String get freeAccountUpgrade => 'Tài khoản miễn phí';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · đến $until';
  }

  @override
  String get myWallets => 'Ví của tôi';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ví',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Thông tin tài khoản';

  @override
  String fullNameValue(String name) {
    return 'Họ tên: $name';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get close => 'Đóng';

  @override
  String get currentPassword => 'Mật khẩu hiện tại';

  @override
  String get newPasswordMinLength => 'Mật khẩu mới (tối thiểu 6 ký tự)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Đổi xong, bạn có thể chọn đăng xuất khỏi các thiết bị khác đang đăng nhập.';

  @override
  String get logoutAllDevicesTitle => 'Đăng xuất khỏi thiết bị khác?';

  @override
  String get logoutAllDevicesQuestion =>
      'Bạn có muốn đăng xuất khỏi tất cả các thiết bị khác đang đăng nhập không?';

  @override
  String get keepAllDevicesLoggedIn => 'Không, giữ nguyên';

  @override
  String get logoutAllDevicesConfirm => 'Đăng xuất tất cả';

  @override
  String get cancel => 'Huỷ';

  @override
  String get change => 'Đổi';

  @override
  String get logoutConfirmMessage => 'Thoát khỏi tài khoản trên thiết bị này?';

  @override
  String get registerTitle => 'Đăng ký';

  @override
  String get confirmPassword => 'Xác nhận mật khẩu';

  @override
  String get pleaseConfirmPassword => 'Vui lòng xác nhận mật khẩu';

  @override
  String get passwordsDoNotMatch => 'Mật khẩu không khớp';

  @override
  String get navOverview => 'Tổng quan';

  @override
  String get navTransactions => 'Sổ giao dịch';

  @override
  String get navBudget => 'Ngân sách';

  @override
  String get navTransactionSingular => 'Giao dịch';

  @override
  String get transfer => 'Chuyển tiền';

  @override
  String get recurringShort => 'Định kỳ';

  @override
  String get addNew => 'Thêm mới';

  @override
  String get couldNotLoadOverview => 'Không tải được dữ liệu tổng quan';

  @override
  String get retry => 'Thử lại';

  @override
  String get totalBalance => 'Tổng số dư';

  @override
  String totalBalanceExcluding(int count) {
    return 'Tổng số dư (chưa gồm $count ví ẩn)';
  }

  @override
  String get totalBalanceHelpText =>
      'Đây là tổng số dư của tất cả các ví của bạn.';

  @override
  String viewAllCount(int count) {
    return 'Xem tất cả ($count)';
  }

  @override
  String get noWalletsYet => 'Chưa có ví nào';

  @override
  String get notEnoughDataThisMonth => 'Chưa đủ dữ liệu để phân tích tháng này';

  @override
  String get totalExpense => 'Tổng chi tiêu';

  @override
  String totalSpentValue(String amount) {
    return 'Tổng đã chi: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Tháng $month/$year';
  }

  @override
  String get average => 'Trung bình';

  @override
  String perDayValue(String amount) {
    return '$amount/ngày';
  }

  @override
  String get viewDetails => 'Xem chi tiết';

  @override
  String get noPreviousMonthToCompare => 'chưa có tháng trước để so';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% so với tháng trước';
  }

  @override
  String get spendingInsight => 'Nhận xét tháng này';

  @override
  String get previousPeriod => 'Kỳ trước';

  @override
  String get nextPeriod => 'Kỳ sau';

  @override
  String get choosePeriod => 'Chọn kỳ';

  @override
  String get spendingInsightHelpText =>
      'Danh mục bạn chi nhiều nhất trong tháng, mức chi trung bình mỗi ngày và so sánh với tháng trước.';

  @override
  String get reportThisMonth => 'Báo cáo tháng này';

  @override
  String reportForMonth(int month, int year) {
    return 'Báo cáo tháng $month/$year';
  }

  @override
  String get viewReport => 'Xem báo cáo';

  @override
  String get totalSpentLabel => 'Tổng đã chi';

  @override
  String get totalIncome => 'Tổng thu';

  @override
  String get reportPageTitle => 'Báo cáo';

  @override
  String get netIncomeLabel => 'Thu nhập ròng';

  @override
  String get viewDetailsAction => 'Xem chi tiết';

  @override
  String get netIncomeDetailTitle => 'Chi tiết thu nhập ròng';

  @override
  String get expenseDetailTitle => 'Chi tiết khoản chi';

  @override
  String get incomeDetailTitle => 'Chi tiết khoản thu';

  @override
  String reportExcludedNote(int count) {
    return 'Số dư không gồm $count ví đã loại khỏi tổng. Thu chi vẫn tính đủ mọi ví.';
  }

  @override
  String get incomeShortLabel => 'Khoản thu';

  @override
  String get expenseShortLabel => 'Khoản chi';

  @override
  String get reportByGroupLabel => 'Báo cáo theo nhóm';

  @override
  String get viewGroupReportAction => 'Xem báo cáo theo nhóm';

  @override
  String get debtLabel => 'Nợ';

  @override
  String get lendLabel => 'Cho vay';

  @override
  String get otherShortLabel => 'Khác';

  @override
  String get chooseWalletScopeTitle => 'Chọn phạm vi xem';

  @override
  String get reportHelpMessage =>
      'Số liệu tính từ giao dịch đã ghi trong máy, theo kỳ và phạm vi ví đang chọn ở trên. Khoản vay được tính vào Khoản thu, trả nợ/cho vay được tính vào Khoản chi vì cả hai đều làm đổi số dư ví thật.';

  @override
  String get noDataForPeriod => 'Chưa có giao dịch nào trong kỳ này';

  @override
  String get chooseGroupLabel => 'Chọn nhóm';

  @override
  String get chooseGroupToViewReport => 'Chọn 1 nhóm để xem báo cáo';

  @override
  String get dailyAverageLabel => 'Trung bình hàng ngày';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'So sánh với trung bình 3 tháng trước';

  @override
  String get showAction => 'Hiện';

  @override
  String get hideAction => 'Ẩn';

  @override
  String get detailsTabLabel => 'Chi tiết';

  @override
  String get trendTabLabel => 'Xu hướng';

  @override
  String get transactionListLink => 'Danh sách giao dịch';

  @override
  String get overspent => 'Tiêu quá thu';

  @override
  String get remainingThisMonth => 'Còn lại trong tháng';

  @override
  String get noIncomeRecordedThisMonth =>
      'Chưa ghi nhận khoản thu nào trong tháng';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Đã tiêu $percent% số tiền thu được';
  }

  @override
  String get quickActions => 'Thao tác nhanh';

  @override
  String get goals => 'Mục tiêu';

  @override
  String get proPlan => 'Gói Pro';

  @override
  String get recentTransactions => 'Giao dịch gần đây';

  @override
  String get viewAll => 'Xem tất cả';

  @override
  String get noTransactionsYet => 'Chưa có giao dịch';

  @override
  String get topSpending => 'Chi tiêu nhiều nhất';

  @override
  String get noExpensesThisMonth => 'Tháng này chưa có khoản chi nào';

  @override
  String get countedTowardTotal => 'Tính vào tổng';

  @override
  String get notCountedTowardTotal => 'Không tính vào tổng';

  @override
  String get done => 'Xong';

  @override
  String get edit => 'Sửa';

  @override
  String get grandTotal => 'Tổng cộng';

  @override
  String get grandTotalHelpText =>
      'Tổng số dư của các ví được tính vào tổng, không gồm ví bạn đã chọn loại khỏi tổng. Ví ngoại tệ hiện riêng vì app không quy đổi tỷ giá.';

  @override
  String get addWallet => 'Thêm ví';

  @override
  String get linkService => 'Liên kết dịch vụ';

  @override
  String deleteWalletTitle(String name) {
    return 'Xoá \"$name\"?';
  }

  @override
  String get deleteWalletMessage =>
      'Mọi giao dịch trong ví này cũng bị xoá theo và không khôi phục được. Khoản đã chuyển sang ví khác vẫn còn ở ví kia.';

  @override
  String get delete => 'Xoá';

  @override
  String get addWalletTitle => 'Thêm ví';

  @override
  String get chooseWalletType => 'Chọn loại ví';

  @override
  String get walletTypeCash => 'Tiền mặt';

  @override
  String get walletTypeCashSubtitle => 'Tiền mặt cầm tay';

  @override
  String get walletTypeBank => 'Ngân hàng';

  @override
  String get walletTypeBankSubtitle => 'Tài khoản, thẻ ATM';

  @override
  String get walletTypeEWallet => 'Ví điện tử';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Ví tiết kiệm';

  @override
  String get walletTypeSavingsSubtitle => 'Tiền tiết kiệm';

  @override
  String get later => 'Để sau';

  @override
  String get currencyLabel => 'Đơn vị tiền tệ';

  @override
  String get currencyListLoadError =>
      'Không tải được danh sách đơn vị tiền tệ. Kiểm tra mạng rồi thử lại.';

  @override
  String get linkedBank => 'Ngân hàng liên kết';

  @override
  String get notLinked => 'Chưa liên kết';

  @override
  String get noNoteYet => 'Chưa có ghi chú';

  @override
  String get excludeFromTotal => 'Không tính vào tổng';

  @override
  String get excludeFromTotalHelpText =>
      'Loại trừ ví này khỏi tổng số dư ở trang chủ';

  @override
  String get action => 'Thao tác';

  @override
  String get transferToAnotherWallet => 'Chuyển tiền đến ví khác';

  @override
  String get deleteWallet => 'Xoá ví';

  @override
  String get currencyVnd => 'Việt Nam Đồng';

  @override
  String get currencyUsd => 'US Dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Không tải được mục tiêu';

  @override
  String get addGoal => 'Thêm mục tiêu';

  @override
  String get noGoalsYet => 'Chưa có mục tiêu nào';

  @override
  String get goalExplanation =>
      'Một mục tiêu là một ví tiết kiệm có đặt số tiền cần đạt — bỏ tiền vào ví đó là mục tiêu tự nhích lên, không cần thao tác riêng.';

  @override
  String get createGoal => 'Tạo mục tiêu';

  @override
  String get goalReached => 'Đã đạt mục tiêu 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'còn thiếu $amount';
  }

  @override
  String goalOverdueBy(int days) {
    return 'quá hạn $days ngày';
  }

  @override
  String goalDaysLeft(int days) {
    return 'còn $days ngày';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'cần $amount/tháng';
  }

  @override
  String get goalStatusCompleted => 'Hoàn thành';

  @override
  String get goalStatusOverdue => 'Quá hạn';

  @override
  String get goalStatusInProgress => 'Đang thực hiện';

  @override
  String get editWallet => 'Sửa ví';

  @override
  String addWalletTypeTitle(String type) {
    return 'Thêm $type';
  }

  @override
  String get walletName => 'Tên ví';

  @override
  String get walletNameHint => 'VD: Tiền mặt';

  @override
  String get currentAmount => 'Số tiền hiện có';

  @override
  String get initialBalance => 'Số dư ban đầu';

  @override
  String get chooseBank => 'Chọn ngân hàng';

  @override
  String get goalTarget => 'Mục tiêu';

  @override
  String get endDate => 'Ngày kết thúc';

  @override
  String get noDeadlineSet => 'Không đặt hạn';

  @override
  String get excludeFromTotalHelpTextShort => 'Loại trừ ví này khỏi tổng số dư';

  @override
  String get save => 'Lưu';

  @override
  String get keypadDone => 'XONG';

  @override
  String get needAtLeastTwoWallets =>
      'Cần ít nhất 2 ví để chuyển tiền.\nHãy tạo thêm ví trước.';

  @override
  String get fromWallet => 'Từ ví';

  @override
  String get transferFromWalletTitle => 'Chuyển từ ví';

  @override
  String get toWallet => 'Đến ví';

  @override
  String get transferToWalletTitle => 'Chuyển đến ví';

  @override
  String get transferAmount => 'Số tiền chuyển';

  @override
  String get receivedAmount => 'Số tiền nhận';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Hai ví khác loại tiền ($from → $to) nên phải tự nhập số tiền thực nhận.';
  }

  @override
  String get transferDate => 'Ngày chuyển';

  @override
  String get afterTransfer => 'Sau khi chuyển';

  @override
  String get balanceAdjustmentTitle => 'Điều chỉnh số dư';

  @override
  String get currentBalanceLabel => 'Số dư hiện tại';

  @override
  String get actualBalanceLabel => 'Số dư thực tế';

  @override
  String get chooseWalletToAdjustTitle => 'Chọn ví cần điều chỉnh';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Số dư đã khớp, không cần điều chỉnh.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Số dư sẽ tăng thêm $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Số dư sẽ giảm $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Đã điều chỉnh số dư';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Không điều chỉnh được: $message';
  }

  @override
  String get duplicate => 'Sao chép';

  @override
  String get deleteTransactionAction => 'Xoá giao dịch';

  @override
  String get deleteTransferConfirmMessage =>
      'Xoá lần chuyển tiền này? Cả hai vế ở hai ví đều bị xoá.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Xoá \"$title\"? Số dư ví sẽ được tính lại.';
  }

  @override
  String get editTransaction => 'Sửa giao dịch';

  @override
  String get addTransaction => 'Thêm giao dịch';

  @override
  String get chooseAccount => 'Chọn tài khoản';

  @override
  String get amount => 'Số tiền';

  @override
  String get category => 'Danh mục';

  @override
  String get allWallets => 'Tất cả ví';

  @override
  String get selectedWalletFallback => 'Ví đã chọn';

  @override
  String get searchTransactionsTooltip => 'Tìm giao dịch';

  @override
  String get searchByNameNoteCategoryHint => 'Tìm theo tên, ghi chú, danh mục';

  @override
  String get closeSearchTooltip => 'Đóng tìm kiếm';

  @override
  String get optionsTooltip => 'Tuỳ chọn';

  @override
  String get fromDate => 'Từ ngày';

  @override
  String get toDate => 'Đến ngày';

  @override
  String get moneyIn => 'Tiền vào';

  @override
  String get moneyOut => 'Tiền ra';

  @override
  String get walletTransferRow => 'Chuyển ví';

  @override
  String get transferMovedInsideTooltip =>
      'Tiền chuyển qua lại giữa các ví của bạn.\nKhông phải thu nhập hay chi tiêu nên không tính vào hai dòng trên.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Tiền chuyển từ ví khác của bạn sang.\nKhông phải thu nhập hay chi tiêu nên không tính vào hai dòng trên.';

  @override
  String get balanceAdjustmentRow => 'Điều chỉnh số dư';

  @override
  String get balanceAdjustmentTooltip =>
      'Số dư ví được vá lại cho khớp thực tế.\nKhông phải thu nhập hay chi tiêu nên không tính vào hai dòng trên.';

  @override
  String get viewByGroupMenuItem => 'Xem theo nhóm';

  @override
  String get bulkDeleteMenuItem => 'Xoá nhiều giao dịch';

  @override
  String get adjustBalanceMenuItem => 'Điều chỉnh số dư';

  @override
  String get syncWalletMenuItem => 'Đồng bộ ví';

  @override
  String get syncWalletSuccessLog => 'Đã đồng bộ';

  @override
  String syncWalletFailedLog(String message) {
    return 'Đồng bộ thất bại: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Đã chọn $count';
  }

  @override
  String get cancelSelectionTooltip => 'Huỷ chọn';

  @override
  String get deleteSelectedAction => 'Xoá';

  @override
  String deleteSelectedConfirmTitle(int count) {
    return 'Xoá $count giao dịch?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Số dư ví sẽ được tính lại. Giao dịch chuyển tiền được chọn sẽ xoá luôn vế đối ứng ở ví kia.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Xoá $failed/$total giao dịch không thành công: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    return 'Đã xoá $count giao dịch';
  }

  @override
  String get selectModeEnterTooltip => 'Chọn nhiều';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Không có giao dịch nào đã tải khớp \"$keyword\"';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '$count giao dịch đã tải khớp \"$keyword\"';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Chỉ tính giao dịch bằng $currency. Ví $walletNames không cộng vào đây.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Số dư $name';
  }

  @override
  String get balanceLabel => 'Số dư';

  @override
  String balanceIncludingHidden(int count) {
    return 'Số dư (gồm cả $count ví ẩn)';
  }

  @override
  String get couldNotLoadTransactions => 'Không thể tải giao dịch';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Không có giao dịch nào trong kỳ \"$period\"';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Không tìm thấy giao dịch nào khớp \"$keyword\"';
  }

  @override
  String transferToWalletName(String name) {
    return 'Đến $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Từ $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Đã hiển thị toàn bộ $count giao dịch';
  }

  @override
  String get noWalletsShort => 'Chưa có ví nào';

  @override
  String get allWalletsSubtitle => 'Gộp giao dịch của mọi ví của bạn';

  @override
  String get budgetTitle => 'Ngân sách';

  @override
  String get previousMonth => 'Tháng trước';

  @override
  String get nextMonth => 'Tháng sau';

  @override
  String monthSlashYear(int month, int year) {
    return 'Tháng $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Không thể tải ngân sách';

  @override
  String get noBudgetsYet => 'Chưa có ngân sách';

  @override
  String get createBudgetToTrackSpending =>
      'Tạo ngân sách để theo dõi chi tiêu';

  @override
  String get createBudget => 'Tạo ngân sách';

  @override
  String get spentLabel => 'Đã chi';

  @override
  String get overLimit => 'Vượt';

  @override
  String get remaining => 'Còn lại';

  @override
  String get deleteBudgetTitle => 'Xoá ngân sách';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Xoá hạn mức \"$name\"?';
  }

  @override
  String get overallTotal => 'Tổng cộng';

  @override
  String get editBudget => 'Sửa ngân sách';

  @override
  String get addBudget => 'Thêm ngân sách';

  @override
  String get lockedFieldsNote =>
      'Không đổi được danh mục và kỳ áp dụng sau khi tạo. Muốn đổi thì xoá ngân sách này rồi tạo lại.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Đã có ngân sách tổng cho kỳ $range. Hãy sửa ngân sách đó thay vì tạo mới.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Đã có ngân sách cho danh mục $category trùng kỳ $range.';
  }

  @override
  String get budgetCalculationTitle => 'Cách tính ngân sách';

  @override
  String get budgetCalculationExplanation =>
      'Số đã tiêu chỉ tính giao dịch chi trong đúng kỳ và ở ví cùng loại tiền. Giao dịch ghi trước cho kỳ sau chưa được tính vào. Mỗi danh mục chỉ có một ngân sách trong một kỳ, hai kỳ không được chồng lấp ngày lên nhau.';

  @override
  String get periodTypeLabel => 'Loại kỳ';

  @override
  String get choosePeriodType => 'Chọn loại kỳ';

  @override
  String get periodTypeDay => 'Ngày';

  @override
  String get periodTypeWeek => 'Tuần';

  @override
  String get periodTypeMonth => 'Tháng';

  @override
  String get periodTypeQuarter => 'Quý';

  @override
  String get periodTypeYear => 'Năm';

  @override
  String get periodTypeAll => 'Tất cả';

  @override
  String get periodTypeCustom => 'Tuỳ chỉnh';

  @override
  String get timeRangeSheetTitle => 'Khoảng thời gian';

  @override
  String get periodAppliedLabel => 'Kỳ áp dụng';

  @override
  String get customStartDateLabel => 'Từ ngày';

  @override
  String get customEndDateLabel => 'Đến ngày';

  @override
  String get repeatBudgetLabel => 'Lặp lại';

  @override
  String get repeatBudgetHelpText =>
      'Hết kỳ này, hệ thống tự tạo kỳ kế tiếp cùng độ dài và cùng hạn mức.';

  @override
  String get editRecurringTransactionTitle => 'Sửa giao dịch định kỳ';

  @override
  String get recurringTransactionTitle => 'Giao dịch định kỳ';

  @override
  String get descriptionLabel => 'Nội dung';

  @override
  String get walletLabel => 'Ví';

  @override
  String get loadingEllipsis => 'Đang tải...';

  @override
  String get repeatLabel => 'Lặp lại';

  @override
  String get startFrom => 'Bắt đầu từ';

  @override
  String get endLabel => 'Kết thúc';

  @override
  String get noLimit => 'Không giới hạn';

  @override
  String get dayOfMonthLabel => 'Ngày trong tháng';

  @override
  String followStartDate(int day) {
    return 'Theo ngày bắt đầu ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Ngày $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' vào ngày $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, tự ghi $amount ($category) vào ví $wallet.';
  }

  @override
  String get couldNotLoadList => 'Không tải được danh sách';

  @override
  String get addRule => 'Thêm quy tắc';

  @override
  String get noRecurringTransactionsYet => 'Chưa có giao dịch định kỳ';

  @override
  String get recurringTransactionExplanation =>
      'Tạo quy tắc cho những khoản lặp lại như tiền nhà, lương, phí thuê bao — app sẽ tự ghi giao dịch khi đến hạn.';

  @override
  String nextOccurrence(String date) {
    return 'Lần tới: $date';
  }

  @override
  String get paused => 'Đã tạm dừng';

  @override
  String get holdToDelete => 'Giữ để xoá';

  @override
  String get deleteRuleTitle => 'Xoá quy tắc';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Xoá \"$description\"? Các giao dịch đã sinh trước đó vẫn được giữ lại.';
  }

  @override
  String get editReminder => 'Sửa nhắc nhở';

  @override
  String get newReminder => 'Nhắc nhở mới';

  @override
  String get whatToRemind => 'Nhắc việc gì';

  @override
  String get whatToRemindHint => 'VD: Đóng tiền nhà';

  @override
  String get reminderTypeLabel => 'Loại nhắc nhở';

  @override
  String get typeBill => 'Hoá đơn';

  @override
  String get typeCustom => 'Tự đặt';

  @override
  String get reminderDateLabel => 'Ngày nhắc';

  @override
  String get reminderTimeLabel => 'Giờ nhắc';

  @override
  String get relatedBudgetLabel => 'Ngân sách liên quan';

  @override
  String get relatedGoalLabel => 'Mục tiêu liên quan';

  @override
  String get notAttached => 'Không gắn';

  @override
  String get reminderHintText =>
      'Tới giờ nhắc, điện thoại sẽ hiện thông báo, kể cả khi đang mất mạng.';

  @override
  String get noBudgetsToAttach => 'Chưa có ngân sách nào để gắn.';

  @override
  String get noGoalsToAttach => 'Chưa có mục tiêu nào để gắn.';

  @override
  String get reminderHintWeb =>
      'Bản web không gửi thông báo, hãy mở mục Nhắc nhở để xem việc đến hạn. Dùng app trên điện thoại để được báo đúng giờ.';

  @override
  String get remindersTitle => 'Nhắc nhở';

  @override
  String get couldNotLoadReminders => 'Không tải được nhắc nhở';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Cần làm';

  @override
  String get doneSection => 'Đã xong';

  @override
  String get addReminder => 'Thêm nhắc nhở';

  @override
  String get noRemindersYet => 'Chưa có nhắc nhở nào';

  @override
  String get reminderListExplanation =>
      'Ghi lại những việc đến hạn như đóng tiền nhà, trả nợ, xem lại ngân sách để không bỏ lỡ.';

  @override
  String get unmark => 'Bỏ đánh dấu';

  @override
  String get markDone => 'Đánh dấu đã xong';

  @override
  String get holdToDeleteMultiline => 'Giữ để\nxoá';

  @override
  String dueNow(String time) {
    return 'Đã tới hạn — $time';
  }

  @override
  String overdueDays(int days, String time) {
    return 'Quá hạn $days ngày — $time';
  }

  @override
  String todayAt(String time) {
    return 'Hôm nay $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Ngày mai $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    return 'Còn $days ngày — $time';
  }

  @override
  String get deleteReminderTitle => 'Xoá nhắc nhở';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Xoá \"$title\"?';
  }

  @override
  String get upgradePlanPageTitle => 'Gói nâng cấp';

  @override
  String get upgradeAccountHeading => 'Nâng cấp tài khoản';

  @override
  String get inUse => 'Đang dùng';

  @override
  String expiresOn(String date) {
    return 'Hết hạn $date';
  }

  @override
  String get logoutDeviceTooltip => 'Đăng xuất thiết bị này';

  @override
  String get logoutDeviceTitle => 'Đăng xuất thiết bị?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName sẽ bị đăng xuất và phải đăng nhập lại.\n\nDữ liệu của bạn không bị ảnh hưởng: ví, giao dịch và ngân sách vẫn còn nguyên trên máy chủ.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Đang dùng $used/$max thiết bị';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Đã đủ hạn mức. Đăng nhập thêm máy mới thì phải đăng xuất một máy.';

  @override
  String freePlanWalletLimit(int max) {
    return 'Gói miễn phí tạo được tối đa $max ví. Cần gói Premium để tạo thêm.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Gói miễn phí không tự tạo được danh mục chi. Bạn vẫn dùng được các danh mục có sẵn.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Gói miễn phí không tự tạo được danh mục chi. Hãy chọn danh mục có sẵn cho: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Số thiết bị tối đa phụ thuộc gói đăng ký của bạn.';

  @override
  String get deviceCalculationTitle => 'Cách tính thiết bị';

  @override
  String get deviceCalculationExplanation =>
      'Mỗi máy được tính một lần, kể cả khi bạn đăng nhập lại nhiều lần trên chính máy đó. Đăng xuất sẽ nhả lại chỗ ngay. Cài lại app được tính là một máy mới.';

  @override
  String get noDevicesRecordedYet => 'Chưa ghi nhận thiết bị nào';

  @override
  String get pullToReloadHint =>
      'Kéo xuống để tải lại. Nếu vẫn trống, hãy đăng nhập lại một lần.';

  @override
  String get currentDeviceBadge => 'Thiết bị này';

  @override
  String lastActive(String label) {
    return 'Hoạt động: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    return 'Đã đủ $maxDevices thiết bị';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Chọn một thiết bị để đăng xuất, rồi thiết bị này sẽ được đăng nhập.';

  @override
  String get phoneNumberLabel => 'Số điện thoại';

  @override
  String get phoneNumberHint => 'VD: 0912345678';

  @override
  String get dateOfBirthLabel => 'Ngày sinh';

  @override
  String get notSetYet => 'Chưa đặt';

  @override
  String get addressLabel => 'Địa chỉ';

  @override
  String get addressHint => 'VD: Số 1, đường ABC, Quận 1, TP.HCM';

  @override
  String get convertCurrencyTooltip => 'Quy đổi từ tiền khác';

  @override
  String get convertCurrencyTitle => 'Quy đổi tỉ giá';

  @override
  String get convertFromLabel => 'Từ';

  @override
  String get convertAmountHint => 'Nhập số tiền';

  @override
  String get applyAction => 'Áp dụng';

  @override
  String get checkRateAction => 'Xem tỉ giá';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Quy đổi từ $amount theo tỉ giá tham khảo.';
  }

  @override
  String get convertHelperNote =>
      'Chỉ để gợi ý số tiền lúc nhập, không tự quy đổi vào số dư hay tổng.';

  @override
  String get insightWeekTitle => 'Tuần này so với tuần trước';

  @override
  String get insightMonthTitle => 'Tháng này so với tháng trước';

  @override
  String get thisWeekLabel => 'Tuần này';

  @override
  String get lastWeekLabel => 'Tuần trước';

  @override
  String get thisMonthLabel => 'Tháng này';

  @override
  String get noPreviousPeriodToCompare => 'Chưa có dữ liệu kỳ trước để so sánh';

  @override
  String get insightHelpText =>
      'So sánh tiền vào và tiền ra giữa hai kỳ liền nhau, chỉ mang tính tham khảo — không ảnh hưởng tới số dư hay các tổng đã lưu.';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get displaySection => 'Hiển thị';

  @override
  String get systemSection => 'Hệ thống';

  @override
  String get databaseSection => 'Cơ sở dữ liệu';

  @override
  String get firstDayOfWeekLabel => 'Chọn ngày đầu tuần';

  @override
  String get weekdayMonday => 'Thứ hai';

  @override
  String get weekdaySunday => 'Chủ nhật';

  @override
  String get moneyDisplayStyleLabel => 'Kiểu hiển thị số tiền';

  @override
  String get moneyAbbreviateLabel => 'Rút gọn số tiền';

  @override
  String get moneyShowCurrencyUnitLabel => 'Hiển thị đơn vị tiền tệ';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Luôn hiện phần thập phân';

  @override
  String get moneyDecimalSeparatorSection => 'Phân cách phần thập phân';

  @override
  String get moneyNegativeStyleSection => 'Kiểu số dương/âm';

  @override
  String get moneyNegativeStyleDefault => 'Màu sắc mặc định';

  @override
  String get moneyNegativeStyleSign => 'Sử dụng dấu +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Sử dụng dấu ( )';

  @override
  String get dateFormatLabel => 'Định dạng thời gian';

  @override
  String get overviewDisplayModeLabel => 'Chế độ hiển thị Tổng quan';

  @override
  String get chooseOverviewDisplayMode => 'Chọn chế độ hiển thị';

  @override
  String get overviewModeMoneyInOut => 'Tiền vào/Tiền ra';

  @override
  String get overviewModeBalance => 'Số dư đầu/cuối';

  @override
  String get openingBalanceLabel => 'Số dư đầu kỳ';

  @override
  String get closingBalanceLabel => 'Số dư cuối kỳ';

  @override
  String get todayAllowance => 'Hôm nay còn được chi';

  @override
  String get todayAllowanceOver => 'Đã vượt ngân sách tháng';

  @override
  String todayAllowanceBasis(int days) {
    return 'Theo ngân sách tháng, còn $days ngày';
  }

  @override
  String get monthlyLimitTitle => 'Hạn mức các kỳ tháng';

  @override
  String periodLimitTitle(String period) {
    return 'Hạn mức kỳ $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    return 'Còn $days ngày, mỗi ngày $amount';
  }

  @override
  String daysLeftOnly(int days) {
    return 'Còn $days ngày';
  }

  @override
  String get budgetGroupMonthly => 'Theo tháng';

  @override
  String get budgetGroupOther => 'Kỳ khác';

  @override
  String budgetOverBy(String amount) {
    return 'Vượt $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Còn $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Hạn mức $amount';
  }

  @override
  String get budgetProjected => 'Dự kiến';

  @override
  String get noBudgetsForFilter => 'Không có ngân sách nào thuộc loại kỳ này';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Ngân sách $name còn $left, sau khoản này còn $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Ngân sách $name còn $left, khoản này làm vượt $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Ngân sách $name đã vượt $over';
  }

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterExpense => 'Chi tiêu';

  @override
  String get filterIncome => 'Thu nhập';

  @override
  String get filterDebt => 'Vay/Nợ';

  @override
  String get filterTransfer => 'Chuyển ví';

  @override
  String get noTransactionsOfType =>
      'Không có giao dịch nào thuộc loại này trong kỳ';

  @override
  String get moneyDifference => 'Chênh lệch';

  @override
  String get otherCategory => 'Khác';

  @override
  String get accountGroupMoney => 'Tiền của tôi';

  @override
  String get accountGroupSecurity => 'Bảo mật và cài đặt';

  @override
  String get freePlanShort => 'Miễn phí';

  @override
  String get yesterdayShort => 'Hôm qua';

  @override
  String get todayShort => 'Hôm nay';

  @override
  String get themeDark => 'Tối';

  @override
  String get themeSystem => 'Theo hệ thống';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get forgotPasswordTitle => 'Quên mật khẩu';

  @override
  String get forgotPasswordIntro =>
      'Nhập email bạn dùng để đăng ký. Chúng tôi sẽ gửi liên kết để bạn đặt mật khẩu mới.';

  @override
  String get sendResetLink => 'Gửi liên kết';

  @override
  String get backToLogin => 'Về màn đăng nhập';

  @override
  String get resendResetLink => 'Chưa nhận được? Gửi lại';

  @override
  String get resetLinkSentTitle => 'Kiểm tra hộp thư';

  @override
  String resetLinkSentMessage(String email) {
    return 'Nếu $email đã đăng ký, bạn sẽ nhận được liên kết đặt lại mật khẩu trong vài phút. Nhớ xem cả mục thư rác.';
  }

  @override
  String get deleteAccount => 'Xoá tài khoản';

  @override
  String get deleteForever => 'Xoá vĩnh viễn';

  @override
  String get deleteAccountWarningTitle => 'Không thể khôi phục';

  @override
  String get deleteAccountWarning =>
      'Toàn bộ ví, giao dịch, ngân sách, mục tiêu, nhắc nhở và gói đang dùng sẽ bị xoá khỏi máy chủ và máy này. Nếu cần giữ lại, hãy xuất file CSV trước.';

  @override
  String get deleteAccountPasswordHint => 'Nhập mật khẩu để xác nhận';

  @override
  String get deleteAccountGoogleHint =>
      'Đăng ký bằng Google nên không có mật khẩu?';

  @override
  String get confirmWithGoogle => 'Xác nhận bằng Google';

  @override
  String get deleteAccountConfirmTitle => 'Xoá tài khoản này?';

  @override
  String get deleteAccountConfirmMessage =>
      'Mọi dữ liệu sẽ mất ngay và không lấy lại được.';

  @override
  String get newCategory => 'Danh mục mới';

  @override
  String get parentCategoryLabel => 'Danh mục cha';

  @override
  String get noParentCategory => 'Không có';

  @override
  String get futureTransactionHint =>
      'Ghi trước: số dư chỉ thay đổi khi tới ngày này.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Tính cả khoản chi ở danh mục con: $names';
  }

  @override
  String get addCategory => 'Thêm danh mục';

  @override
  String get editCategory => 'Sửa danh mục';

  @override
  String get categoryNameHint => 'Tên danh mục';

  @override
  String get categoryGroupLabel => 'Nhóm';

  @override
  String get chooseCategoryGroup => 'Chọn nhóm';

  @override
  String get chooseIcon => 'Chọn biểu tượng';

  @override
  String get iconGroupFamily => 'Gia đình';

  @override
  String get iconGroupMoney => 'Tiền bạc';

  @override
  String get iconLabel => 'Biểu tượng';

  @override
  String get myCategoriesSection => 'Của bạn';

  @override
  String get systemCategoriesSection => 'Có sẵn';

  @override
  String get noCustomCategories => 'Bạn chưa tạo danh mục nào. Chạm để thêm.';

  @override
  String get categoryHidden => 'Đang ẩn';

  @override
  String get hideCategory => 'Ẩn';

  @override
  String get showCategory => 'Hiện lại';

  @override
  String deleteCategoryTitle(String name) {
    return 'Xoá danh mục $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Giao dịch và ngân sách của bạn không bị ảnh hưởng. Danh mục đang được dùng thì chỉ ẩn được, không xoá được.';

  @override
  String get accountGroupInfo => 'Thông tin';

  @override
  String get contactUs => 'Liên hệ';

  @override
  String get registerAgreement =>
      'Tạo tài khoản là bạn đồng ý với [Điều khoản sử dụng] và [Chính sách bảo mật].';

  @override
  String get termsOfUse => 'Điều khoản sử dụng';

  @override
  String get privacyPolicy => 'Chính sách bảo mật';

  @override
  String get openSourceLicenses => 'Giấy phép mã nguồn mở';

  @override
  String get aboutDescription =>
      'Ghi chép thu chi, theo dõi ví, ngân sách và mục tiêu tiết kiệm của riêng bạn.';

  @override
  String get faqCurrencyQ => 'Vì sao ví USD không được cộng vào tổng?';

  @override
  String get faqCurrencyA =>
      'Mỗi loại tiền được tính riêng, app không tự quy đổi. Tỉ giá thay đổi hằng ngày nên cộng chung sẽ cho ra số dư không có thật.';

  @override
  String get faqFutureQ =>
      'Giao dịch của tháng sau có bị trừ vào ngân sách không?';

  @override
  String get faqFutureA =>
      'Chưa. Giao dịch ghi trước chỉ được tính vào số đã chi khi tới đúng ngày của nó.';

  @override
  String get faqAllowanceQ => '\"Hôm nay còn được chi\" tính thế nào?';

  @override
  String get faqAllowanceA =>
      'Lấy phần còn lại của ngân sách tháng chia đều cho số ngày còn lại, tính cả hôm nay. Chưa đặt ngân sách tháng thì thẻ này không hiện.';

  @override
  String get faqOfflineQ => 'Mất mạng có ghi được không?';

  @override
  String get faqOfflineA =>
      'Ví, giao dịch và ngân sách vẫn ghi được, app tự gửi lên khi có mạng lại. Danh mục, nhắc nhở và giao dịch định kỳ thì cần có mạng.';

  @override
  String get faqCategoryQ => 'Vì sao không xoá được danh mục?';

  @override
  String get faqCategoryA =>
      'Danh mục đang có giao dịch, ngân sách hoặc lịch định kỳ dùng tới thì chỉ ẩn được. Ẩn rồi nó không hiện khi chọn nữa, còn lịch sử vẫn giữ nguyên.';

  @override
  String get faqDeviceQ => 'Đổi điện thoại thì dữ liệu có mất không?';

  @override
  String get faqDeviceA =>
      'Không. Đăng nhập cùng tài khoản trên máy mới là dữ liệu tự tải về. Nhớ mở app khi có mạng trên máy cũ trước, để những gì ghi lúc mất mạng được gửi lên.';

  @override
  String get comingSoon => 'Sắp ra mắt';

  @override
  String get plansComingSoonMessage =>
      'Các gói dưới đây đang được hoàn thiện, hiện chưa đăng ký được. Mọi tính năng của bản miễn phí vẫn dùng bình thường.';

  @override
  String get transactionTypeLabel => 'Loại giao dịch';

  @override
  String get categoryTypeLabel => 'Loại danh mục';

  @override
  String get clearFilter => 'Bỏ lọc';

  @override
  String get shareWallet => 'Chia sẻ ví';

  @override
  String get inviteByEmail => 'Mời bằng email';

  @override
  String get shareWalletExplanation =>
      'Người được mời phải bấm Đồng ý mới thấy ví. Họ xem được toàn bộ giao dịch và tên các danh mục bạn tự tạo. Chỉ bạn mới sửa, xoá ví và mời thêm người.';

  @override
  String get shareWaiting => 'Đang chờ đồng ý';

  @override
  String get permissionView => 'Chỉ xem';

  @override
  String get permissionWrite => 'Được ghi giao dịch';

  @override
  String get permissionViewDescription =>
      'Xem số dư và giao dịch, không thay đổi được gì.';

  @override
  String get permissionWriteDescription =>
      'Ghi giao dịch mới, và sửa, xoá những giao dịch do chính họ ghi.';

  @override
  String get removeMember => 'Gỡ khỏi ví';

  @override
  String get cancelInvitation => 'Huỷ lời mời';

  @override
  String get shareEmptyTitle => 'Chưa chia sẻ ví này với ai';

  @override
  String get shareEmptyHint =>
      'Mời người thân bằng email để cùng theo dõi một ví.';

  @override
  String get inviteEmailHint => 'Email người muốn chia sẻ';

  @override
  String get inviteExplanation =>
      'Người đó nhận được một email, và thấy lời mời trong app khi đăng nhập bằng đúng email này. Chưa có tài khoản thì họ đăng ký bằng email này là thấy.';

  @override
  String get sendInvitation => 'Gửi lời mời';

  @override
  String get walletInvitations => 'Lời mời chia sẻ ví';

  @override
  String get noInvitationsTitle => 'Không có lời mời nào';

  @override
  String get noInvitationsHint =>
      'Khi có người mời bạn dùng chung ví, lời mời sẽ hiện ở đây.';

  @override
  String get declineInvitation => 'Từ chối';

  @override
  String get acceptInvitation => 'Đồng ý';

  @override
  String get sharedWithMe => 'Ví được chia sẻ với bạn';

  @override
  String get walletOwnerLabel => 'Chủ ví';

  @override
  String get yourPermissionLabel => 'Quyền của bạn';

  @override
  String get leaveWallet => 'Rời ví này';

  @override
  String get readOnlyTransactionNote => 'Bạn chỉ xem được giao dịch này.';

  @override
  String changePermissionTo(String permission) {
    return 'Đổi thành $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name sẽ không còn thấy ví này. Những giao dịch người đó đã ghi vẫn được giữ lại.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Lời mời gửi tới $email sẽ không còn hiệu lực.';
  }

  @override
  String invitedBy(String name, String email) {
    return '$name ($email) mời bạn';
  }

  @override
  String invitationCount(int count) {
    return '$count lời mời';
  }

  @override
  String get walletEventsShared =>
      'Ai dùng chung ví cũng thấy các sự kiện gắn với ví đó.';

  @override
  String walletOfOwner(String name) {
    return 'Của $name';
  }

  @override
  String recordedBy(String name) {
    return '$name ghi';
  }

  @override
  String get recordedByMe => 'Bạn ghi';

  @override
  String get recorder => 'Người ghi';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Bạn sẽ không còn thấy ví $wallet. Giao dịch bạn đã ghi vẫn ở lại ví của $owner.';
  }

  @override
  String get verifyEmail => 'Xác minh email';

  @override
  String get emailNotVerified => 'Chưa xác minh';

  @override
  String get wrongEmailGoBack => 'Sai email? Quay lại sửa';

  @override
  String get verifyEmailReason =>
      'Lời mời dùng chung ví gửi theo email, nên app cần chắc email này là của bạn.';

  @override
  String get verifyEmailToSeeInvitations => 'Xác minh email để xem lời mời';

  @override
  String verificationCodeSent(String email) {
    return 'Đã gửi mã 6 số tới $email. Mã có hiệu lực trong 15 phút. Nhớ xem cả mục thư rác.';
  }

  @override
  String get resendCode => 'Gửi lại mã';

  @override
  String resendCodeIn(int seconds) {
    return 'Gửi lại mã sau $seconds giây';
  }

  @override
  String get confirmCode => 'Xác minh';

  @override
  String get appLock => 'Khoá app';

  @override
  String get appLockWithPin => 'Khoá bằng mã PIN';

  @override
  String get appLockOn => 'Đang bật';

  @override
  String get appLockOff => 'Đang tắt';

  @override
  String get appLockExplain =>
      'App tự khoá khi mở lại, hoặc khi bạn rời app từ 30 giây trở lên. Đăng xuất thì khoá app cũng tắt.';

  @override
  String get unlockWithBiometrics => 'Mở bằng vân tay hoặc khuôn mặt';

  @override
  String get biometricReason => 'Xác nhận là bạn để mở app';

  @override
  String get changePin => 'Đổi mã PIN';

  @override
  String get createPin => 'Đặt mã PIN';

  @override
  String get createPinHint => 'Chọn những số chỉ mình bạn biết';

  @override
  String get repeatPin => 'Nhập lại mã PIN';

  @override
  String get repeatPinHint => 'Nhập lại đúng những số vừa chọn';

  @override
  String get useFourDigitPin => 'Dùng mã 4 số';

  @override
  String get useSixDigitPin => 'Dùng mã 6 số';

  @override
  String get enterPin => 'Nhập mã PIN';

  @override
  String get enterCurrentPin => 'Nhập mã PIN hiện tại';

  @override
  String get wrongPin => 'Mã PIN không đúng';

  @override
  String get pinMismatch =>
      'Hai lần nhập không giống nhau. Hãy đặt lại từ đầu.';

  @override
  String get pinTooEasy => 'Mã này quá dễ đoán. Hãy chọn mã khác.';

  @override
  String get pinErase => 'Xoá một số';

  @override
  String get forgotPin => 'Quên mã PIN';

  @override
  String get forgotPinExplain =>
      'Bạn sẽ được đăng xuất. Đăng nhập lại là vào được và đặt mã PIN mới. Dữ liệu trong máy vẫn còn nguyên.';

  @override
  String pinTryAgainIn(int seconds) {
    return 'Nhập sai quá nhiều. Thử lại sau $seconds giây.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Đã nhập $count trên $total số';
  }

  @override
  String get debtBook => 'Sổ nợ';

  @override
  String get addDebt => 'Ghi khoản vay/nợ';

  @override
  String get debtOwedToMe => 'Người khác nợ mình';

  @override
  String get debtIOwe => 'Mình nợ người khác';

  @override
  String get debtSettled => 'Đã trả xong';

  @override
  String get debtTheyOweMe => 'Còn nợ mình';

  @override
  String get debtIOweThem => 'Mình còn nợ';

  @override
  String get debtCollect => 'Ghi thu nợ';

  @override
  String get debtRepay => 'Ghi trả nợ';

  @override
  String get debtSetReminder => 'Đặt nhắc';

  @override
  String get debtPerson => 'Người vay/cho vay';

  @override
  String get debtPersonHint => 'Nhập tên';

  @override
  String debtSamePerson(String name) {
    return 'Dùng tên đã có trong sổ nợ: $name';
  }

  @override
  String get debtRename => 'Đổi tên hoặc gộp';

  @override
  String debtMergeWith(String target) {
    return 'Gộp với $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Đổi tên $source thành $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Mọi khoản vay nợ của $source sẽ mang tên mới.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Mọi khoản vay nợ của $source sẽ chuyển sang $target. Chỉ gộp khi đây là cùng một người, vì gộp rồi không tách lại được.';
  }

  @override
  String get debtDueDate => 'Hạn trả';

  @override
  String get debtNoDueDate => 'Không đặt hạn';

  @override
  String get debtClearDueDate => 'Bỏ hạn trả';

  @override
  String get debtDueToday => 'Hạn trả hôm nay';

  @override
  String get debtUnnamed => 'Chưa ghi tên';

  @override
  String get debtUnnamedHint => 'Thêm tên để khoản này được tính vào sổ nợ';

  @override
  String get debtNotCountedYet => 'chưa tới ngày, chưa tính';

  @override
  String get debtPersonEmpty => 'Không còn khoản nào ở đây.';

  @override
  String get debtBookEmpty =>
      'Chưa có khoản vay nợ nào. Ghi một khoản cho vay hoặc đi vay kèm tên người, app sẽ theo dõi còn lại bao nhiêu.';

  @override
  String get debtBookExplain =>
      'Số còn nợ được tính từ các giao dịch Vay/Nợ có ghi tên. Khi trả bớt, ghi thêm khoản thu nợ hoặc trả nợ cùng tên. Tiền lãi thì ghi thành khoản thu hoặc chi riêng.';

  @override
  String debtDueOn(String date) {
    return 'Hạn trả $date';
  }

  @override
  String debtOverdue(int days) {
    return 'Quá hạn $days ngày';
  }

  @override
  String debtUnnamedCount(int count) {
    return '$count khoản chưa ghi tên người';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Thu nợ $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Trả nợ $name: $amount';
  }

  @override
  String get quickEntry => 'Ghi nhanh';

  @override
  String get quickEntryHint => 'Ví dụ: cà phê 35k';

  @override
  String get quickEntryExamples =>
      'Gõ một câu có số tiền, app tự chọn danh mục:\n• ăn trưa 45k hôm qua\n• đổ xăng 80k tiền mặt\n• cho Lan vay 1tr5';

  @override
  String get quickEntryNoAmount => 'Chưa thấy số tiền';

  @override
  String get quickEntryEditMore => 'Sửa thêm';

  @override
  String get quickEntryDate => 'Ngày';

  @override
  String get importFile => 'Nhập từ file CSV/Excel';

  @override
  String get importIntro =>
      'Chuyển giao dịch từ app khác hoặc bảng tính vào đây.';

  @override
  String get importHelp =>
      'File .xlsx hoặc .csv, cần có cột ngày và cột số tiền. Nếu có thêm cột danh mục, ví, ghi chú thì app cũng nhận.\n\nBạn xem trước toàn bộ rồi mới nhập, và có thể hoàn tác ngay sau đó.';

  @override
  String get importChooseFile => 'Chọn file';

  @override
  String get importOtherFile => 'Chọn file khác';

  @override
  String get importNeedWallet => 'Bạn cần tạo ít nhất một ví trước khi nhập.';

  @override
  String get importColumns => 'Cột trong file';

  @override
  String get importColumnsMissing =>
      'Hãy cho biết cột nào là ngày và cột nào là số tiền.';

  @override
  String get importColumnNone => 'Không có';

  @override
  String get importFieldDate => 'Ngày';

  @override
  String get importFieldAmount => 'Số tiền';

  @override
  String get importFieldMoneyIn => 'Tiền vào';

  @override
  String get importFieldMoneyOut => 'Tiền ra';

  @override
  String get importFieldType => 'Loại (thu/chi)';

  @override
  String get importFieldCategory => 'Danh mục';

  @override
  String get importFieldWallet => 'Ví';

  @override
  String get importFieldCurrency => 'Loại tiền';

  @override
  String get importFieldNote => 'Ghi chú';

  @override
  String get importFieldPerson => 'Người vay/cho vay';

  @override
  String get importFieldDueDate => 'Hạn trả';

  @override
  String get importWallets => 'Nhập vào ví';

  @override
  String get importWalletUnnamed => 'Tất cả giao dịch';

  @override
  String get importCategories => 'Danh mục chưa có trong app';

  @override
  String get importCategoryUnnamed => 'Không ghi danh mục';

  @override
  String get importSimilarNames => 'Tên gần giống nhau';

  @override
  String get importSimilarNamesHelp =>
      'Bật nếu đây là cùng một người, để sổ nợ không tách thành hai.';

  @override
  String importRecordAs(String name, String target) {
    return 'Ghi $name thành $target';
  }

  @override
  String get importKeepBalance => 'Giữ nguyên số dư ví';

  @override
  String get importKeepBalanceHelp =>
      'Bật khi số dư ví đang đúng với thực tế: app thêm một khoản điều chỉnh trước giao dịch đầu tiên để bù lại. Tắt khi ví mới, chưa có tiền.';

  @override
  String get importBalanceAfter => 'Số dư sau khi nhập';

  @override
  String get importSample => 'Xem trước';

  @override
  String get importNothing => 'Không có giao dịch nào mới để nhập.';

  @override
  String get importTransfersNote =>
      'Khoản chuyển ví được ghi thành điều chỉnh số dư, không tính là thu hay chi.';

  @override
  String get importUndo => 'Hoàn tác';

  @override
  String get importUndone => 'Đã hoàn tác. Danh mục mới tạo vẫn được giữ lại.';

  @override
  String get importFinish => 'Xong';

  @override
  String get importNoGroup =>
      'Chưa tải được nhóm danh mục. Hãy kết nối mạng rồi thử lại.';

  @override
  String importCategoryNew(String name) {
    return 'Tạo mới \"$name\"';
  }

  @override
  String importCategoryDetail(String name, int count) {
    return '$name · $count giao dịch';
  }

  @override
  String importIssues(int count) {
    return '$count dòng không nhập được';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Dòng $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    return '$count giao dịch đã có trong app nên bỏ qua';
  }

  @override
  String importButton(int count) {
    return 'Nhập $count giao dịch';
  }

  @override
  String importDone(int count) {
    return 'Đã nhập $count giao dịch';
  }

  @override
  String importRange(int count, String from, String to) {
    return '$count giao dịch, từ $from đến $to';
  }

  @override
  String get events => 'Sự kiện';

  @override
  String get eventAdd => 'Thêm sự kiện';

  @override
  String get eventNew => 'Sự kiện mới';

  @override
  String get eventEdit => 'Sửa sự kiện';

  @override
  String get eventEmpty => 'Chưa có sự kiện nào';

  @override
  String get eventExplanation =>
      'Gom các khoản thu chi của một dịp riêng, như chuyến du lịch hay đám cưới, để biết dịp đó tốn bao nhiêu.';

  @override
  String get eventRunning => 'Đang diễn ra';

  @override
  String get eventFinished => 'Đã kết thúc';

  @override
  String get eventLoadFailed => 'Không tải được sự kiện';

  @override
  String get eventName => 'Tên sự kiện';

  @override
  String get eventNameHint => 'Ví dụ: Du lịch Đà Nẵng';

  @override
  String get eventStart => 'Ngày bắt đầu';

  @override
  String get eventEnd => 'Ngày kết thúc';

  @override
  String get eventNoEnd => 'Chưa đặt';

  @override
  String get eventWallet => 'Ví áp dụng';

  @override
  String get eventAllWallets => 'Tất cả ví của tôi';

  @override
  String get eventEndBeforeStart =>
      'Ngày kết thúc phải từ ngày bắt đầu trở đi.';

  @override
  String eventFromDate(String date) {
    return 'Từ $date';
  }

  @override
  String get eventSpent => 'Đã chi';

  @override
  String get eventReceived => 'Đã thu';

  @override
  String get eventNothingYet => 'Chưa có giao dịch';

  @override
  String get eventNoTransactions =>
      'Chưa có giao dịch nào. Khi thêm giao dịch, chọn sự kiện này trong phần chi tiết, hoặc bật chế độ du lịch để app tự chọn.';

  @override
  String get eventNone => 'Không thuộc sự kiện nào';

  @override
  String get eventChoose => 'Chọn sự kiện';

  @override
  String get eventDeleteTitle => 'Xoá sự kiện';

  @override
  String eventDeleteMessage(String name) {
    return 'Xoá \"$name\"? Các giao dịch của sự kiện vẫn còn nguyên trong sổ.';
  }

  @override
  String get travelMode => 'Chế độ du lịch';

  @override
  String get travelModeHelp =>
      'Giao dịch mới tự được xếp vào sự kiện này. App tự tắt khi sự kiện kết thúc.';

  @override
  String get travelModeOn => 'Đang bật';

  @override
  String get moreDetails => 'Thêm chi tiết';

  @override
  String get excludeFromReport => 'Không tính vào báo cáo';

  @override
  String get excludeFromReportHelp =>
      'Vẫn trừ vào số dư ví, nhưng không tính vào thu chi, ngân sách và báo cáo.';

  @override
  String get excludedIncomeRow => 'Thu không tính vào báo cáo';

  @override
  String get excludedExpenseRow => 'Chi không tính vào báo cáo';

  @override
  String get transferFee => 'Phí chuyển tiền';

  @override
  String get transferFeeAdd => 'Thêm phí';

  @override
  String get transferFeeHelp =>
      'Phí được ghi thành một khoản chi riêng ở ví nguồn.';

  @override
  String get transferFeeCategory => 'Danh mục của phí';

  @override
  String get transferFeeNote => 'Phí chuyển tiền';

  @override
  String suggestedCategory(String name) {
    return 'Gợi ý: $name';
  }

  @override
  String get walletTypeCredit => 'Thẻ tín dụng';

  @override
  String get walletTypeCreditSubtitle => 'Theo dõi hạn mức, số nợ và ngày trả';

  @override
  String get creditLimit => 'Hạn mức';

  @override
  String get creditOwed => 'Đang nợ';

  @override
  String get creditOwedAtStart => 'Số nợ ban đầu';

  @override
  String get creditOwedHelp =>
      'Nhập số nợ của kỳ sao kê gần nhất. Mỗi khoản chi bằng thẻ làm số nợ tăng lên, chuyển tiền từ ví khác vào thẻ là trả nợ.';

  @override
  String get creditAvailable => 'Còn dùng được';

  @override
  String get statementDay => 'Ngày sao kê';

  @override
  String get paymentDueDay => 'Ngày trả nợ';

  @override
  String dayOfEveryMonth(int day) {
    return 'Ngày $day hằng tháng';
  }

  @override
  String get dayOfMonthNote =>
      'Tháng không có ngày này thì tính vào ngày cuối tháng.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'sau $days ngày',
      one: 'ngày mai',
      zero: 'hôm nay',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'hạn trả sau $days ngày',
      one: 'hạn trả ngày mai',
      zero: 'hạn trả hôm nay',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Đang nợ $amount';
  }

  @override
  String get nextDueDate => 'Hạn trả tới';

  @override
  String get payCredit => 'Trả nợ thẻ';

  @override
  String get archived => 'Đã lưu trữ';

  @override
  String get archiveWallet => 'Lưu trữ ví';

  @override
  String get unarchiveWallet => 'Dùng lại ví';

  @override
  String archiveWalletTitle(String name) {
    return 'Lưu trữ ví $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Ví sẽ không còn trong danh sách chọn khi ghi giao dịch và không tính vào tổng số dư. Giao dịch cũ vẫn giữ nguyên trong sổ và báo cáo.\n\nGiao dịch định kỳ của ví này sẽ tắt. Khi dùng lại ví, bạn phải tự bật lại chúng.';

  @override
  String get archivedWalletNote =>
      'Ví này đã lưu trữ nên không ghi thêm giao dịch được.';

  @override
  String get walletEditHint =>
      'Kéo biểu tượng bên trái để đổi thứ tự. Tắt công tắc để không tính ví vào tổng.';

  @override
  String get walletCategories => 'Danh mục của ví';

  @override
  String get walletCategoriesAll => 'Dùng mọi danh mục';

  @override
  String walletCategoriesOff(int count) {
    return 'Đã tắt $count danh mục';
  }

  @override
  String get walletCategoriesHelp =>
      'Danh mục đã tắt không hiện ra khi ghi giao dịch vào ví này. Giao dịch cũ và báo cáo không thay đổi.';

  @override
  String get turnAllOn => 'Bật tất cả';

  @override
  String get turnAllOff => 'Tắt tất cả';

  @override
  String get categoryWallets => 'Dùng ở ví nào';

  @override
  String get categoryWalletsHelp =>
      'Tắt ở ví nào thì danh mục không hiện ra khi ghi giao dịch vào ví đó. Giao dịch cũ và báo cáo không thay đổi.';

  @override
  String get mergeCategory => 'Gộp vào danh mục khác';

  @override
  String get mergeAction => 'Gộp';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Gộp $source vào $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    return '$count giao dịch chuyển sang $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    return '$count danh mục con chuyển sang $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    return '$count ngân sách chuyển sang $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    return '$count ngân sách bị bỏ vì $target đã có ngân sách trong kỳ đó.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Danh mục $source sẽ bị xoá. Không hoàn tác được.';
  }

  @override
  String get noMergeTarget => 'Chưa có danh mục cùng loại nào để gộp vào.';

  @override
  String get sortCategories => 'Sắp xếp';

  @override
  String get sortByName => 'Theo tên';

  @override
  String get sortByFrequency => 'Hay dùng nhất';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString giao dịch';
  }

  @override
  String get endOfDayBalance => 'Số dư cuối ngày';

  @override
  String get viewMode => 'Cách hiển thị';

  @override
  String get viewByTransaction => 'Theo giao dịch';

  @override
  String get viewByCategory => 'Theo danh mục';

  @override
  String get viewCalendar => 'Xem theo lịch';

  @override
  String get calendarTitle => 'Lịch giao dịch';

  @override
  String get calendarDayEmpty => 'Không có giao dịch trong ngày này.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Ô ngày chỉ hiện số bằng $currency. Bấm vào ngày để xem đủ các khoản.';
  }

  @override
  String get advancedSearch => 'Tìm kiếm nâng cao';

  @override
  String get searchResults => 'Kết quả tìm kiếm';

  @override
  String get searchResetFilters => 'Xoá điều kiện';

  @override
  String get allCategoriesOption => 'Tất cả danh mục';

  @override
  String get amountFrom => 'Số tiền từ';

  @override
  String get amountTo => 'Số tiền đến';

  @override
  String get anyDate => 'Bất kỳ';

  @override
  String get amountRangeInvalid =>
      'Số tiền từ phải nhỏ hơn hoặc bằng số tiền đến.';

  @override
  String get searchNothingFound =>
      'Không có giao dịch nào khớp. Thử bỏ bớt điều kiện.';

  @override
  String get searchTotalsNote =>
      'Tiền vào và tiền ra không gồm chuyển ví, điều chỉnh số dư và khoản không tính vào báo cáo.';

  @override
  String get duplicateTitle => 'Sao chép giao dịch';

  @override
  String get duplicateNotCopied =>
      'Ảnh đính kèm và hạn trả không được sao chép.';

  @override
  String get duplicateEditFirst => 'Sửa trước khi lưu';

  @override
  String get duplicateDone => 'Đã sao chép giao dịch';

  @override
  String duplicateDoneOn(String date) {
    return 'Khoản mới được ghi vào $date.';
  }

  @override
  String get viewAction => 'Xem';

  @override
  String get previousDay => 'Ngày trước';

  @override
  String get nextDay => 'Ngày sau';

  @override
  String get photos => 'Ảnh';

  @override
  String photosHelp(int max) {
    return 'Hoá đơn, biên lai... tối đa $max ảnh.';
  }

  @override
  String get addPhoto => 'Thêm ảnh';

  @override
  String get removePhoto => 'Bỏ ảnh';

  @override
  String get takePhoto => 'Chụp ảnh';

  @override
  String get chooseFromLibrary => 'Chọn từ thư viện';

  @override
  String get photoOpenFailed =>
      'Không mở được máy ảnh hoặc thư viện ảnh. Kiểm tra quyền của app trong cài đặt máy.';

  @override
  String photoUnsupported(int size) {
    return 'Ảnh này không dùng được. Hãy chọn ảnh JPG, PNG hoặc WebP nhẹ hơn $size MB.';
  }

  @override
  String get photoLoadFailed => 'Chưa tải được ảnh';

  @override
  String photoCounter(int index, int total) {
    return 'Ảnh $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Ngân sách áp dụng cho';

  @override
  String get budgetScopeTotalHelp => 'Mọi khoản chi trong kỳ';

  @override
  String get budgetScopeCategoriesHelp =>
      'Một hoặc nhiều danh mục dùng chung một hạn mức';

  @override
  String get remainingCategories => 'Các danh mục còn lại';

  @override
  String get budgetScopeRemainingHelp =>
      'Mọi khoản chi ở danh mục chưa có ngân sách riêng trong cùng kỳ';

  @override
  String doneWithCount(int count) {
    return 'Xong ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Đã gồm trong $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Đã có ngân sách \"$name\" cho kỳ $range. Hãy sửa ngân sách đó hoặc chọn danh mục, kỳ khác.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names và $count danh mục khác';
  }

  @override
  String get finishedBudgets => 'Ngân sách đã kết thúc';

  @override
  String get noFinishedBudgets =>
      'Chưa có ngân sách nào kết thúc. Ngân sách hết kỳ sẽ nằm ở đây để xem lại.';

  @override
  String get firstDayOfMonthLabel => 'Ngày bắt đầu tháng';

  @override
  String get firstDayOfMonthHelp =>
      'Chọn ngày nhận lương để \"tháng này\" tính từ ngày đó tới trước ngày đó của tháng sau. Áp dụng cho tổng quan, sổ giao dịch, báo cáo và ngân sách tạo mới trên máy này. Ngân sách đã có giữ nguyên kỳ.';

  @override
  String averageOfPreviousMonths(int count) {
    return 'Trung bình $count tháng trước';
  }

  @override
  String get averageOfPreviousMonth => 'Tháng trước';

  @override
  String get byMemberTitle => 'Theo người ghi';

  @override
  String get byMemberMe => 'Bạn';

  @override
  String get bills => 'Hoá đơn';

  @override
  String get billAdd => 'Thêm hoá đơn';

  @override
  String get billEdit => 'Sửa hoá đơn';

  @override
  String get billEmpty => 'Chưa có hoá đơn';

  @override
  String get billExplanation =>
      'Điện, nước, internet, học phí... Tới hạn app sẽ nhắc, và chỉ ghi vào sổ khi bạn bấm Trả.';

  @override
  String get billOverdue => 'Quá hạn';

  @override
  String get billDueSoon => 'Đến hạn trong 7 ngày';

  @override
  String get billLater => 'Sắp tới';

  @override
  String get billFinished => 'Đã kết thúc';

  @override
  String get billPay => 'Trả';

  @override
  String get billSkip => 'Bỏ qua kỳ này';

  @override
  String billSkipTitle(String date) {
    return 'Bỏ qua kỳ $date?';
  }

  @override
  String get billSkipMessage =>
      'Hoá đơn chuyển sang kỳ sau và không ghi khoản chi nào.';

  @override
  String get billFinish => 'Kết thúc hoá đơn';

  @override
  String get billResume => 'Dùng lại hoá đơn';

  @override
  String get billDeleteTitle => 'Xoá hoá đơn?';

  @override
  String billDeleteMessage(String name) {
    return 'Xoá \"$name\"? Các khoản đã trả vẫn còn trong sổ.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Hạn $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    return 'quá hạn $days ngày';
  }

  @override
  String billLastPaid(String date) {
    return 'Kỳ gần nhất đã xong: $date';
  }

  @override
  String get billFirstDue => 'Hạn trả đầu tiên';

  @override
  String billsToPay(int count) {
    return '$count hoá đơn cần trả';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, nhắc trả $amount ($category) từ ví $wallet. Số tiền sửa được mỗi lần trả.';
  }

  @override
  String billActionFailed(String message) {
    return 'Chưa thực hiện được: $message';
  }

  @override
  String get exportFile => 'Xuất ra file CSV/Excel';

  @override
  String get exportTitle => 'Xuất giao dịch';

  @override
  String get exportRange => 'Khoảng thời gian';

  @override
  String get exportAllTime => 'Toàn bộ';

  @override
  String get exportLastMonth => 'Tháng trước';

  @override
  String get exportThisYear => 'Năm nay';

  @override
  String get exportCustomRange => 'Tuỳ chọn';

  @override
  String get exportType => 'Loại giao dịch';

  @override
  String get exportAllTypes => 'Tất cả';

  @override
  String get exportFormat => 'Định dạng';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    return 'Sẽ xuất $count giao dịch.';
  }

  @override
  String get exportNothing => 'Không có giao dịch nào khớp với lựa chọn này.';

  @override
  String get exportTypeNote =>
      'Chuyển ví và điều chỉnh số dư chỉ có khi chọn \"Tất cả\".';

  @override
  String get exportOfflineNote =>
      'Đang không có mạng, file chỉ gồm dữ liệu đã có trong máy.';

  @override
  String get exportAction => 'Xuất file';

  @override
  String exportFailed(String message) {
    return 'Chưa xuất được file: $message';
  }

  @override
  String get widgetAdd => 'Ghi giao dịch';

  @override
  String get agree => 'Đồng ý';

  @override
  String get send => 'Gửi';

  @override
  String get skip => 'Bỏ qua';

  @override
  String get viewPlans => 'Xem các gói';

  @override
  String get aiUnavailable =>
      'Chức năng này chưa dùng được. Kiểm tra mạng rồi thử lại sau.';

  @override
  String get aiNeedsPremium => 'Quét hoá đơn và trợ lý AI cần gói Premium.';

  @override
  String get aiConsentTitle => 'Gửi dữ liệu cho dịch vụ AI';

  @override
  String get aiConsentBody =>
      'Để dùng chức năng này, app gửi ảnh hoá đơn bạn quét, câu hỏi của bạn và những số liệu trong sổ liên quan tới câu hỏi (số tiền, danh mục, ghi chú, tên ví, tên người vay nợ) tới dịch vụ AI Claude của công ty Anthropic ở Mỹ.\n\nMáy chủ của app không lưu cuộc trò chuyện. Anthropic có thể giữ dữ liệu tới 30 ngày.\n\nBạn tắt được bất cứ lúc nào ở Cài đặt.';

  @override
  String get aiConsentSetting => 'Gửi dữ liệu cho AI';

  @override
  String get aiConsentOn => 'Đang cho phép';

  @override
  String get aiConsentOff => 'Chưa cho phép';

  @override
  String get aiConsentRevoke =>
      'Tắt thì không quét hoá đơn và hỏi trợ lý được nữa, tới khi bạn đồng ý lại.';

  @override
  String get turnOff => 'Tắt';

  @override
  String get scanReceipt => 'Quét hoá đơn';

  @override
  String get readingReceipt => 'Đang đọc hoá đơn...';

  @override
  String get receiptNoAmount =>
      'Không đọc rõ số tiền trên hoá đơn. Bạn nhập giúp số tiền nhé.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Hoá đơn tính bằng $currency nhưng bạn không có ví $currency. Số gốc nằm ở ghi chú, bạn nhập số đã quy đổi nhé.';
  }

  @override
  String get assistant => 'Trợ lý AI';

  @override
  String get assistantIntro =>
      'Hỏi về thu chi của bạn bằng câu bình thường. Trợ lý chỉ xem sổ, không thêm hay sửa gì.';

  @override
  String get assistantSampleTop => 'Tháng này tôi chi nhiều nhất vào việc gì?';

  @override
  String get assistantSampleCompare =>
      'So với tháng trước tôi chi nhiều hơn ở đâu?';

  @override
  String get assistantSampleBudget => 'Ngân sách nào sắp hết?';

  @override
  String get assistantHint => 'Nhập câu hỏi';

  @override
  String get assistantThinking => 'Đang xem sổ...';

  @override
  String get assistantDisclaimer =>
      'AI có thể trả lời sai, hãy kiểm tra lại số quan trọng.';

  @override
  String questionsLeft(int count) {
    return 'Còn $count câu hôm nay.';
  }

  @override
  String get bankInbox => 'Giao dịch từ ngân hàng';

  @override
  String bankItemsWaiting(int count) {
    return '$count khoản ngân hàng báo chưa ghi vào sổ';
  }

  @override
  String get bankInboxEmpty =>
      'Không có khoản nào chờ ghi. Khi ngân hàng báo tiền vào hoặc ra, khoản đó hiện ở đây để bạn xác nhận.';

  @override
  String get bankRecord => 'Ghi vào sổ';

  @override
  String get bankMaybeRecorded =>
      'Sổ đã có một khoản cùng số tiền trong ngày này.';

  @override
  String get bankNeedsVndWallet => 'Bạn cần có một ví VND chưa liên kết.';

  @override
  String get bankReadTitle => 'Đọc thông báo ngân hàng';

  @override
  String get bankReadSubtitle => 'Xử lý ngay trên máy này';

  @override
  String get bankReadDisclosure =>
      'App sẽ đọc thông báo của các app ngân hàng và ví điện tử để tìm khoản tiền vào, tiền ra, kể cả khi app đang đóng.\n\nThông báo chỉ nằm trên máy này, không gửi lên máy chủ. App không giữ thông báo có mã OTP và không đọc thông báo của app khác.\n\nỞ màn hình tiếp theo, hãy bật app này trong danh sách của Android.';

  @override
  String get bankReadOffTitle => 'Ngừng đọc thông báo';

  @override
  String get bankReadOffBody =>
      'Các khoản chưa ghi lấy từ thông báo sẽ bị xoá. Giao dịch đã ghi vào sổ vẫn còn nguyên.';

  @override
  String get bankLinks => 'Liên kết ngân hàng';

  @override
  String get bankLinksSubtitle => 'Nhận giao dịch tự động qua SePay';

  @override
  String get bankLinkIntro =>
      'SePay là dịch vụ theo dõi biến động số dư, bạn tự mở tài khoản và nối ngân hàng ở đó. App không hỏi và không biết mật khẩu ngân hàng của bạn.';

  @override
  String get bankLinkAdd => 'Liên kết một ví';

  @override
  String get bankLinkPickWallet => 'Ví của tài khoản ngân hàng';

  @override
  String get bankLinkWaiting => 'Chưa nhận được giao dịch nào';

  @override
  String bankLinkLast(String date) {
    return 'Nhận gần nhất: $date';
  }

  @override
  String get bankLinkNewKey => 'Tạo khoá mới';

  @override
  String get bankLinkNewKeyConfirm =>
      'Khoá cũ sẽ hết hiệu lực. Bạn phải dán khoá mới vào SePay thì giao dịch mới tiếp tục về.';

  @override
  String get bankLinkRemove => 'Huỷ liên kết';

  @override
  String get bankLinkRemoveConfirm =>
      'Các khoản chưa ghi của ví này sẽ bị xoá. Giao dịch đã ghi vào sổ vẫn còn nguyên.';

  @override
  String get bankLinkStep1 =>
      'Mở tài khoản ở sepay.vn rồi thêm tài khoản ngân hàng của bạn.';

  @override
  String get bankLinkStep2 =>
      'Vào mục WebHooks, bấm Thêm webhook, chọn sự kiện \"Có tiền vào\" và \"Có tiền ra\".';

  @override
  String get bankLinkStep3 => 'Dán địa chỉ bên dưới vào ô gọi tới URL.';

  @override
  String get bankLinkStep4 =>
      'Chọn kiểu chứng thực API Key rồi dán khoá bên dưới.';

  @override
  String get bankLinkUrl => 'Địa chỉ nhận';

  @override
  String get bankLinkKey => 'Khoá';

  @override
  String get bankLinkKeyOnce =>
      'Khoá chỉ hiện một lần. Ai có khoá này gửi được giao dịch giả vào danh sách chờ của bạn, nên đừng chia sẻ.';

  @override
  String get bankNeedsWallet => 'Bạn cần có một ví VND để ghi khoản này.';

  @override
  String get errorUnexpected =>
      'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.';

  @override
  String get errorTimeout =>
      'Kết nối tới máy chủ quá lâu. Kiểm tra mạng rồi thử lại.';

  @override
  String get errorOffline =>
      'Không kết nối được tới máy chủ. Kiểm tra mạng rồi thử lại.';

  @override
  String get errorCancelled => 'Yêu cầu đã bị huỷ.';

  @override
  String get errorInsecure => 'Kết nối tới máy chủ không an toàn.';

  @override
  String get errorDeviceLimit => 'Bạn đã dùng hết số thiết bị của gói.';

  @override
  String get errorBadRequest => 'Dữ liệu gửi lên không hợp lệ.';

  @override
  String get errorSessionExpired =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get errorForbidden => 'Bạn không có quyền thực hiện thao tác này.';

  @override
  String get errorNotFound => 'Không tìm thấy dữ liệu.';

  @override
  String get errorConflict => 'Dữ liệu đã tồn tại.';

  @override
  String get errorServer => 'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.';

  @override
  String get typeDebt => 'Vay/Nợ';

  @override
  String get typeTransferOut => 'Chuyển đi';

  @override
  String get typeTransferIn => 'Nhận về';

  @override
  String get transferInTitle => 'Nhận tiền';

  @override
  String transferTo(String wallet) {
    return 'Đến $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Từ $wallet';
  }

  @override
  String get periodFuture => 'Tương lai';

  @override
  String get periodThisQuarter => 'Quý này';

  @override
  String get periodLastQuarter => 'Quý trước';

  @override
  String get periodLastYear => 'Năm trước';

  @override
  String get modeDay => 'Theo ngày';

  @override
  String get modeWeek => 'Theo tuần';

  @override
  String get modeMonth => 'Theo tháng';

  @override
  String get modeQuarter => 'Theo quý';

  @override
  String get modeYear => 'Theo năm';

  @override
  String get modeCustom => 'Khoảng thời gian tuỳ chọn';

  @override
  String get periodAll => 'Tất cả';

  @override
  String get freqDaily => 'Hàng ngày';

  @override
  String get freqWeekly => 'Hàng tuần';

  @override
  String get freqBiweekly => 'Hai tuần một lần';

  @override
  String get freqMonthly => 'Hàng tháng';

  @override
  String get freqQuarterly => 'Hàng quý';

  @override
  String get freqYearly => 'Hàng năm';

  @override
  String get reminderTypeGoal => 'Mục tiêu';

  @override
  String get unknownDevice => 'Thiết bị không rõ tên';

  @override
  String daysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String monthsAgo(int count) {
    return '$count tháng trước';
  }

  @override
  String get walletTypeBankLabel => 'Tài khoản ngân hàng';

  @override
  String get walletTypeSavingsLabel => 'Ví tiết kiệm';

  @override
  String get allWalletsScope => 'Mọi ví';

  @override
  String get transactionsLoadFailed => 'Không tải được giao dịch';

  @override
  String get notificationChannel => 'Thông báo';

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get noNotificationsYet => 'Chưa có thông báo nào';

  @override
  String get notificationsExplanation =>
      'Nhắc nhở, hoá đơn, ngân sách và thay đổi ở ví dùng chung sẽ hiện ở đây.';

  @override
  String get couldNotLoadNotifications => 'Không tải được thông báo';

  @override
  String get unreadLabel => 'Chưa đọc';

  @override
  String get csvType => 'Loại giao dịch';

  @override
  String get csvCurrency => 'Đơn vị tiền';

  @override
  String get importBadDate => 'Không đọc được ngày';

  @override
  String get importBadAmount => 'Không đọc được số tiền';

  @override
  String get importZeroAmount => 'Số tiền bằng 0';

  @override
  String get importAmountTooLarge => 'Số tiền quá lớn';

  @override
  String get importEmptyFile => 'File trống.';

  @override
  String get importFileTooLarge =>
      'File quá lớn (tối đa 10 MB). Hãy tách thành nhiều file.';

  @override
  String get importNoData => 'File không có dữ liệu.';

  @override
  String get importBadEncoding =>
      'Không đọc được chữ trong file. Hãy lưu lại thành .xlsx hoặc \"CSV UTF-8\".';

  @override
  String get importOldExcel =>
      'File Excel đời cũ (.xls) hoặc có đặt mật khẩu thì chưa đọc được. Hãy mở bằng Excel rồi lưu lại thành .xlsx hoặc .csv.';

  @override
  String get importBadExcel =>
      'Không đọc được file Excel này. Hãy mở bằng Excel rồi lưu lại.';

  @override
  String get importExcelTooLarge =>
      'File Excel quá lớn. Hãy tách thành nhiều file.';

  @override
  String get importExcelNoData => 'File Excel không có dữ liệu.';

  @override
  String importColumn(int number) {
    return 'Cột $number';
  }

  @override
  String get uncategorized => 'Chưa phân loại';

  @override
  String get importBalanceNote => 'Bù số dư khi nhập từ file';

  @override
  String importWrongCurrency(String from, String to) {
    return 'Tiền $from không nhập được vào ví $to';
  }

  @override
  String get categoryInUse =>
      'Danh mục đang được dùng nên không xoá được. Bạn có thể ẩn danh mục này thay vì xoá.';

  @override
  String get categoryPendingSync =>
      'Còn giao dịch của danh mục này chưa gửi lên được. Hãy kiểm tra mạng rồi thử lại.';

  @override
  String get googleNotConfigured =>
      'Đăng nhập Google chưa được cấu hình trên nền tảng web.';

  @override
  String get googleNoToken =>
      'Google không trả về idToken — không xác thực được với server.';

  @override
  String get reminderNotFound => 'Không tìm thấy nhắc nhở.';

  @override
  String get recurringNeedsWallet => 'Hãy chọn ví cho giao dịch định kỳ.';

  @override
  String get recurringNotFound => 'Không tìm thấy giao dịch định kỳ.';

  @override
  String get walletNotFound => 'Không tìm thấy ví trên máy này.';

  @override
  String get budgetNotFound => 'Không tìm thấy ngân sách trên máy này.';

  @override
  String get perkWallets => 'Ví';

  @override
  String get perkDevices => 'Thiết bị';

  @override
  String get perkCategories => 'Tự tạo danh mục chi';

  @override
  String get perkAi => 'Quét hoá đơn và trợ lý AI';

  @override
  String get upgradeToPremium => 'Nâng cấp Premium';

  @override
  String get premiumPlan => 'Gói Premium';

  @override
  String get purchaseFailed =>
      'Chưa mua được gói. Bạn chưa bị trừ tiền thì hãy thử lại.';

  @override
  String get purchasePending =>
      'Google Play đang chờ thanh toán. Gói sẽ tự mở khi thanh toán xong.';

  @override
  String get purchaseNotConfirmed =>
      'Không kết nối được máy chủ. Nếu bạn đã trả tiền, gói sẽ tự mở khi có mạng lại.';

  @override
  String get noPurchaseToRestore =>
      'Không tìm thấy gói nào đã mua bằng tài khoản Google này.';

  @override
  String get subscribePlan => 'Đăng ký';

  @override
  String pricePerMonth(String price) {
    return '$price mỗi tháng';
  }

  @override
  String pricePerYear(String price) {
    return '$price mỗi năm';
  }

  @override
  String get planAutoRenews =>
      'Gói tự gia hạn qua Google Play tới khi bạn huỷ. Bạn huỷ lúc nào cũng được trong Google Play.';

  @override
  String get restorePurchase => 'Khôi phục gói đã mua';

  @override
  String get manageInGooglePlay => 'Quản lý gói trong Google Play';

  @override
  String get changePlan => 'Đổi gói';

  @override
  String get changePlanNote =>
      'Google Play thu tiền gói mới ngay và cộng phần còn lại của gói đang dùng vào hạn dùng. Gói đang dùng sẽ không gia hạn nữa.';

  @override
  String get planOnOtherGoogleAccount =>
      'Gói đang dùng không nằm trong tài khoản Google này. Hãy chuyển sang tài khoản Google đã mua gói rồi thử lại.';

  @override
  String get deleteAccountKeepsPlan =>
      'Xoá tài khoản không huỷ gói trên Google Play. Hãy huỷ gói ở đó trước để không bị thu tiền tiếp.';
}
