import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bg.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bg'),
    Locale('ca'),
    Locale('cs'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('he'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sr'),
    Locale('sv'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Tên app, hiện trên tab trình duyệt/task switcher
  ///
  /// In vi, this message translates to:
  /// **'Chi Gọn'**
  String get appTitle;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại'**
  String get loginWelcomeBack;

  /// No description provided for @loginCreateAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản mới'**
  String get loginCreateAccount;

  /// No description provided for @loginSubtitleLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để quản lý tài chính'**
  String get loginSubtitleLogin;

  /// No description provided for @loginSubtitleRegister.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký để bắt đầu sử dụng'**
  String get loginSubtitleRegister;

  /// No description provided for @fullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get fullName;

  /// No description provided for @pleaseEnterFullName.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ tên'**
  String get pleaseEnterFullName;

  /// No description provided for @email.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email hợp lệ'**
  String get pleaseEnterValidEmail;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu'**
  String get pleaseEnterPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 6 ký tự'**
  String get passwordTooShort;

  /// No description provided for @login.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get login;

  /// No description provided for @createAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get createAccount;

  /// No description provided for @or.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc'**
  String get or;

  /// No description provided for @continueWithGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Google'**
  String get continueWithGoogle;

  /// No description provided for @noAccountYetRegister.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Đăng ký'**
  String get noAccountYetRegister;

  /// No description provided for @alreadyHaveAccountLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập'**
  String get alreadyHaveAccountLogin;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ'**
  String get chooseLanguage;

  /// No description provided for @chooseWallet.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ví'**
  String get chooseWallet;

  /// No description provided for @noWalletsYetCreateOne.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ví nào. Hãy tạo ví trước!'**
  String get noWalletsYetCreateOne;

  /// No description provided for @note.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get note;

  /// No description provided for @enterNote.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ghi chú'**
  String get enterNote;

  /// No description provided for @chooseCategory.
  ///
  /// In vi, this message translates to:
  /// **'Chọn danh mục'**
  String get chooseCategory;

  /// No description provided for @tabExpense.
  ///
  /// In vi, this message translates to:
  /// **'Khoản chi'**
  String get tabExpense;

  /// No description provided for @tabIncome.
  ///
  /// In vi, this message translates to:
  /// **'Khoản thu'**
  String get tabIncome;

  /// No description provided for @tabDebt.
  ///
  /// In vi, this message translates to:
  /// **'Vay/Nợ'**
  String get tabDebt;

  /// No description provided for @otherGroup.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get otherGroup;

  /// No description provided for @noCategoriesForThisType.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh mục nào cho loại này'**
  String get noCategoriesForThisType;

  /// No description provided for @noCategoriesMatching.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy danh mục nào khớp \"{keyword}\"'**
  String noCategoriesMatching(String keyword);

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get search;

  /// No description provided for @account.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get account;

  /// No description provided for @reload.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại'**
  String get reload;

  /// No description provided for @manageAccount.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý tài khoản'**
  String get manageAccount;

  /// No description provided for @savingsGoals.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu tiết kiệm'**
  String get savingsGoals;

  /// No description provided for @reminders.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get reminders;

  /// No description provided for @loggedInDevices.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đã đăng nhập'**
  String get loggedInDevices;

  /// No description provided for @changePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get changePassword;

  /// No description provided for @theme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// No description provided for @support.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get support;

  /// No description provided for @aboutUs.
  ///
  /// In vi, this message translates to:
  /// **'Về ứng dụng'**
  String get aboutUs;

  /// No description provided for @logout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get logout;

  /// No description provided for @appVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version}'**
  String appVersion(String version);

  /// No description provided for @defaultUserName.
  ///
  /// In vi, this message translates to:
  /// **'Người dùng'**
  String get defaultUserName;

  /// No description provided for @freeAccountUpgrade.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản miễn phí'**
  String get freeAccountUpgrade;

  /// No description provided for @planActiveUntil.
  ///
  /// In vi, this message translates to:
  /// **'{planName} · đến {until}'**
  String planActiveUntil(String planName, String until);

  /// No description provided for @myWallets.
  ///
  /// In vi, this message translates to:
  /// **'Ví của tôi'**
  String get myWallets;

  /// No description provided for @walletCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{{count} ví}}'**
  String walletCount(int count);

  /// No description provided for @accountInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin tài khoản'**
  String get accountInfo;

  /// No description provided for @fullNameValue.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên: {name}'**
  String fullNameValue(String name);

  /// No description provided for @emailValue.
  ///
  /// In vi, this message translates to:
  /// **'Email: {email}'**
  String emailValue(String email);

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @currentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get currentPassword;

  /// No description provided for @newPasswordMinLength.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới (tối thiểu 6 ký tự)'**
  String get newPasswordMinLength;

  /// No description provided for @changePasswordLogsOutOtherDevices.
  ///
  /// In vi, this message translates to:
  /// **'Đổi xong, bạn có thể chọn đăng xuất khỏi các thiết bị khác đang đăng nhập.'**
  String get changePasswordLogsOutOtherDevices;

  /// No description provided for @logoutAllDevicesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất khỏi thiết bị khác?'**
  String get logoutAllDevicesTitle;

  /// No description provided for @logoutAllDevicesQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có muốn đăng xuất khỏi tất cả các thiết bị khác đang đăng nhập không?'**
  String get logoutAllDevicesQuestion;

  /// No description provided for @keepAllDevicesLoggedIn.
  ///
  /// In vi, this message translates to:
  /// **'Không, giữ nguyên'**
  String get keepAllDevicesLoggedIn;

  /// No description provided for @logoutAllDevicesConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tất cả'**
  String get logoutAllDevicesConfirm;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get cancel;

  /// No description provided for @change.
  ///
  /// In vi, this message translates to:
  /// **'Đổi'**
  String get change;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thoát khỏi tài khoản trên thiết bị này?'**
  String get logoutConfirmMessage;

  /// No description provided for @registerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get registerTitle;

  /// No description provided for @confirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu'**
  String get confirmPassword;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác nhận mật khẩu'**
  String get pleaseConfirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu không khớp'**
  String get passwordsDoNotMatch;

  /// No description provided for @navOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navOverview;

  /// No description provided for @navTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Sổ giao dịch'**
  String get navTransactions;

  /// No description provided for @navBudget.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách'**
  String get navBudget;

  /// No description provided for @navTransactionSingular.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get navTransactionSingular;

  /// No description provided for @transfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển tiền'**
  String get transfer;

  /// No description provided for @recurringShort.
  ///
  /// In vi, this message translates to:
  /// **'Định kỳ'**
  String get recurringShort;

  /// No description provided for @addNew.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mới'**
  String get addNew;

  /// No description provided for @couldNotLoadOverview.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được dữ liệu tổng quan'**
  String get couldNotLoadOverview;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @totalBalance.
  ///
  /// In vi, this message translates to:
  /// **'Tổng số dư'**
  String get totalBalance;

  /// No description provided for @totalBalanceExcluding.
  ///
  /// In vi, this message translates to:
  /// **'Tổng số dư (chưa gồm {count} ví ẩn)'**
  String totalBalanceExcluding(int count);

  /// No description provided for @totalBalanceHelpText.
  ///
  /// In vi, this message translates to:
  /// **'Đây là tổng số dư của tất cả các ví của bạn.'**
  String get totalBalanceHelpText;

  /// No description provided for @viewAllCount.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả ({count})'**
  String viewAllCount(int count);

  /// No description provided for @noWalletsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ví nào'**
  String get noWalletsYet;

  /// No description provided for @notEnoughDataThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ dữ liệu để phân tích tháng này'**
  String get notEnoughDataThisMonth;

  /// No description provided for @totalExpense.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi tiêu'**
  String get totalExpense;

  /// No description provided for @totalSpentValue.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đã chi: {amount}'**
  String totalSpentValue(String amount);

  /// No description provided for @monthYear.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String monthYear(int month, int year);

  /// No description provided for @average.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình'**
  String get average;

  /// No description provided for @perDayValue.
  ///
  /// In vi, this message translates to:
  /// **'{amount}/ngày'**
  String perDayValue(String amount);

  /// No description provided for @viewDetails.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get viewDetails;

  /// No description provided for @noPreviousMonthToCompare.
  ///
  /// In vi, this message translates to:
  /// **'chưa có tháng trước để so'**
  String get noPreviousMonthToCompare;

  /// No description provided for @percentVsLastMonth.
  ///
  /// In vi, this message translates to:
  /// **'{percent}% so với tháng trước'**
  String percentVsLastMonth(String percent);

  /// No description provided for @spendingInsight.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xét tháng này'**
  String get spendingInsight;

  /// No description provided for @previousPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ trước'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ sau'**
  String get nextPeriod;

  /// No description provided for @choosePeriod.
  ///
  /// In vi, this message translates to:
  /// **'Chọn kỳ'**
  String get choosePeriod;

  /// No description provided for @spendingInsightHelpText.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục bạn chi nhiều nhất trong tháng, mức chi trung bình mỗi ngày và so sánh với tháng trước.'**
  String get spendingInsightHelpText;

  /// No description provided for @reportThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo tháng này'**
  String get reportThisMonth;

  /// No description provided for @reportForMonth.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo tháng {month}/{year}'**
  String reportForMonth(int month, int year);

  /// No description provided for @viewReport.
  ///
  /// In vi, this message translates to:
  /// **'Xem báo cáo'**
  String get viewReport;

  /// No description provided for @totalSpentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đã chi'**
  String get totalSpentLabel;

  /// No description provided for @totalIncome.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thu'**
  String get totalIncome;

  /// No description provided for @reportPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get reportPageTitle;

  /// No description provided for @netIncomeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhập ròng'**
  String get netIncomeLabel;

  /// No description provided for @viewDetailsAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get viewDetailsAction;

  /// No description provided for @netIncomeDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thu nhập ròng'**
  String get netIncomeDetailTitle;

  /// No description provided for @expenseDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết khoản chi'**
  String get expenseDetailTitle;

  /// No description provided for @incomeDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết khoản thu'**
  String get incomeDetailTitle;

  /// No description provided for @reportExcludedNote.
  ///
  /// In vi, this message translates to:
  /// **'Số dư không gồm {count} ví đã loại khỏi tổng. Thu chi vẫn tính đủ mọi ví.'**
  String reportExcludedNote(int count);

  /// No description provided for @incomeShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khoản thu'**
  String get incomeShortLabel;

  /// No description provided for @expenseShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khoản chi'**
  String get expenseShortLabel;

  /// No description provided for @reportByGroupLabel.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo theo nhóm'**
  String get reportByGroupLabel;

  /// No description provided for @viewGroupReportAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem báo cáo theo nhóm'**
  String get viewGroupReportAction;

  /// No description provided for @debtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nợ'**
  String get debtLabel;

  /// No description provided for @lendLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cho vay'**
  String get lendLabel;

  /// No description provided for @otherShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get otherShortLabel;

  /// No description provided for @chooseWalletScopeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn phạm vi xem'**
  String get chooseWalletScopeTitle;

  /// No description provided for @reportHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Số liệu tính từ giao dịch đã ghi trong máy, theo kỳ và phạm vi ví đang chọn ở trên. Khoản vay được tính vào Khoản thu, trả nợ/cho vay được tính vào Khoản chi vì cả hai đều làm đổi số dư ví thật.'**
  String get reportHelpMessage;

  /// No description provided for @noDataForPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào trong kỳ này'**
  String get noDataForPeriod;

  /// No description provided for @chooseGroupLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhóm'**
  String get chooseGroupLabel;

  /// No description provided for @chooseGroupToViewReport.
  ///
  /// In vi, this message translates to:
  /// **'Chọn 1 nhóm để xem báo cáo'**
  String get chooseGroupToViewReport;

  /// No description provided for @dailyAverageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình hàng ngày'**
  String get dailyAverageLabel;

  /// No description provided for @compareToThreeMonthsAvgLabel.
  ///
  /// In vi, this message translates to:
  /// **'So sánh với trung bình 3 tháng trước'**
  String get compareToThreeMonthsAvgLabel;

  /// No description provided for @showAction.
  ///
  /// In vi, this message translates to:
  /// **'Hiện'**
  String get showAction;

  /// No description provided for @hideAction.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn'**
  String get hideAction;

  /// No description provided for @detailsTabLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get detailsTabLabel;

  /// No description provided for @trendTabLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xu hướng'**
  String get trendTabLabel;

  /// No description provided for @transactionListLink.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách giao dịch'**
  String get transactionListLink;

  /// No description provided for @overspent.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu quá thu'**
  String get overspent;

  /// No description provided for @remainingThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại trong tháng'**
  String get remainingThisMonth;

  /// No description provided for @noIncomeRecordedThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận khoản thu nào trong tháng'**
  String get noIncomeRecordedThisMonth;

  /// No description provided for @percentOfIncomeSpent.
  ///
  /// In vi, this message translates to:
  /// **'Đã tiêu {percent}% số tiền thu được'**
  String percentOfIncomeSpent(String percent);

  /// No description provided for @quickActions.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác nhanh'**
  String get quickActions;

  /// No description provided for @goals.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu'**
  String get goals;

  /// No description provided for @proPlan.
  ///
  /// In vi, this message translates to:
  /// **'Gói Pro'**
  String get proPlan;

  /// No description provided for @recentTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch gần đây'**
  String get recentTransactions;

  /// No description provided for @viewAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get viewAll;

  /// No description provided for @noTransactionsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch'**
  String get noTransactionsYet;

  /// No description provided for @topSpending.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu nhiều nhất'**
  String get topSpending;

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này chưa có khoản chi nào'**
  String get noExpensesThisMonth;

  /// No description provided for @countedTowardTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tính vào tổng'**
  String get countedTowardTotal;

  /// No description provided for @notCountedTowardTotal.
  ///
  /// In vi, this message translates to:
  /// **'Không tính vào tổng'**
  String get notCountedTowardTotal;

  /// No description provided for @done.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get done;

  /// No description provided for @edit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get edit;

  /// No description provided for @grandTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng cộng'**
  String get grandTotal;

  /// No description provided for @grandTotalHelpText.
  ///
  /// In vi, this message translates to:
  /// **'Tổng số dư của các ví được tính vào tổng, không gồm ví bạn đã chọn loại khỏi tổng. Ví ngoại tệ hiện riêng vì app không quy đổi tỷ giá.'**
  String get grandTotalHelpText;

  /// No description provided for @addWallet.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ví'**
  String get addWallet;

  /// No description provided for @linkService.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết dịch vụ'**
  String get linkService;

  /// No description provided for @deleteWalletTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá \"{name}\"?'**
  String deleteWalletTitle(String name);

  /// No description provided for @deleteWalletMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mọi giao dịch trong ví này cũng bị xoá theo và không khôi phục được. Khoản đã chuyển sang ví khác vẫn còn ở ví kia.'**
  String get deleteWalletMessage;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get delete;

  /// No description provided for @addWalletTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ví'**
  String get addWalletTitle;

  /// No description provided for @chooseWalletType.
  ///
  /// In vi, this message translates to:
  /// **'Chọn loại ví'**
  String get chooseWalletType;

  /// No description provided for @walletTypeCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get walletTypeCash;

  /// No description provided for @walletTypeCashSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt cầm tay'**
  String get walletTypeCashSubtitle;

  /// No description provided for @walletTypeBank.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get walletTypeBank;

  /// No description provided for @walletTypeBankSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản, thẻ ATM'**
  String get walletTypeBankSubtitle;

  /// No description provided for @walletTypeEWallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví điện tử'**
  String get walletTypeEWallet;

  /// No description provided for @walletTypeEWalletSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Momo, ZaloPay...'**
  String get walletTypeEWalletSubtitle;

  /// No description provided for @walletTypeSavings.
  ///
  /// In vi, this message translates to:
  /// **'Ví tiết kiệm'**
  String get walletTypeSavings;

  /// No description provided for @walletTypeSavingsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiền tiết kiệm'**
  String get walletTypeSavingsSubtitle;

  /// No description provided for @later.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get later;

  /// No description provided for @currencyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị tiền tệ'**
  String get currencyLabel;

  /// No description provided for @currencyListLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách đơn vị tiền tệ. Kiểm tra mạng rồi thử lại.'**
  String get currencyListLoadError;

  /// No description provided for @linkedBank.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng liên kết'**
  String get linkedBank;

  /// No description provided for @notLinked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa liên kết'**
  String get notLinked;

  /// No description provided for @noNoteYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú'**
  String get noNoteYet;

  /// No description provided for @excludeFromTotal.
  ///
  /// In vi, this message translates to:
  /// **'Không tính vào tổng'**
  String get excludeFromTotal;

  /// No description provided for @excludeFromTotalHelpText.
  ///
  /// In vi, this message translates to:
  /// **'Loại trừ ví này khỏi tổng số dư ở trang chủ'**
  String get excludeFromTotalHelpText;

  /// No description provided for @action.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác'**
  String get action;

  /// No description provided for @transferToAnotherWallet.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển tiền đến ví khác'**
  String get transferToAnotherWallet;

  /// No description provided for @deleteWallet.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ví'**
  String get deleteWallet;

  /// No description provided for @currencyVnd.
  ///
  /// In vi, this message translates to:
  /// **'Việt Nam Đồng'**
  String get currencyVnd;

  /// No description provided for @currencyUsd.
  ///
  /// In vi, this message translates to:
  /// **'US Dollar'**
  String get currencyUsd;

  /// No description provided for @currencyEur.
  ///
  /// In vi, this message translates to:
  /// **'Euro'**
  String get currencyEur;

  /// No description provided for @couldNotLoadGoals.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được mục tiêu'**
  String get couldNotLoadGoals;

  /// No description provided for @addGoal.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mục tiêu'**
  String get addGoal;

  /// No description provided for @noGoalsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mục tiêu nào'**
  String get noGoalsYet;

  /// No description provided for @goalExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Một mục tiêu là một ví tiết kiệm có đặt số tiền cần đạt — bỏ tiền vào ví đó là mục tiêu tự nhích lên, không cần thao tác riêng.'**
  String get goalExplanation;

  /// No description provided for @createGoal.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mục tiêu'**
  String get createGoal;

  /// No description provided for @goalReached.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt mục tiêu 🎉'**
  String get goalReached;

  /// No description provided for @goalStillNeeds.
  ///
  /// In vi, this message translates to:
  /// **'còn thiếu {amount}'**
  String goalStillNeeds(String amount);

  /// No description provided for @goalOverdueBy.
  ///
  /// In vi, this message translates to:
  /// **'quá hạn {days} ngày'**
  String goalOverdueBy(int days);

  /// No description provided for @goalDaysLeft.
  ///
  /// In vi, this message translates to:
  /// **'còn {days} ngày'**
  String goalDaysLeft(int days);

  /// No description provided for @goalMonthlyNeeded.
  ///
  /// In vi, this message translates to:
  /// **'cần {amount}/tháng'**
  String goalMonthlyNeeded(String amount);

  /// No description provided for @goalStatusCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành'**
  String get goalStatusCompleted;

  /// No description provided for @goalStatusOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get goalStatusOverdue;

  /// No description provided for @goalStatusInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang thực hiện'**
  String get goalStatusInProgress;

  /// No description provided for @editWallet.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ví'**
  String get editWallet;

  /// No description provided for @addWalletTypeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm {type}'**
  String addWalletTypeTitle(String type);

  /// No description provided for @walletName.
  ///
  /// In vi, this message translates to:
  /// **'Tên ví'**
  String get walletName;

  /// No description provided for @walletNameHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Tiền mặt'**
  String get walletNameHint;

  /// No description provided for @currentAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền hiện có'**
  String get currentAmount;

  /// No description provided for @initialBalance.
  ///
  /// In vi, this message translates to:
  /// **'Số dư ban đầu'**
  String get initialBalance;

  /// No description provided for @chooseBank.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngân hàng'**
  String get chooseBank;

  /// No description provided for @goalTarget.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu'**
  String get goalTarget;

  /// No description provided for @endDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc'**
  String get endDate;

  /// No description provided for @noDeadlineSet.
  ///
  /// In vi, this message translates to:
  /// **'Không đặt hạn'**
  String get noDeadlineSet;

  /// No description provided for @excludeFromTotalHelpTextShort.
  ///
  /// In vi, this message translates to:
  /// **'Loại trừ ví này khỏi tổng số dư'**
  String get excludeFromTotalHelpTextShort;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @keypadDone.
  ///
  /// In vi, this message translates to:
  /// **'XONG'**
  String get keypadDone;

  /// No description provided for @needAtLeastTwoWallets.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất 2 ví để chuyển tiền.\nHãy tạo thêm ví trước.'**
  String get needAtLeastTwoWallets;

  /// No description provided for @fromWallet.
  ///
  /// In vi, this message translates to:
  /// **'Từ ví'**
  String get fromWallet;

  /// No description provided for @transferFromWalletTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển từ ví'**
  String get transferFromWalletTitle;

  /// No description provided for @toWallet.
  ///
  /// In vi, this message translates to:
  /// **'Đến ví'**
  String get toWallet;

  /// No description provided for @transferToWalletTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển đến ví'**
  String get transferToWalletTitle;

  /// No description provided for @transferAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền chuyển'**
  String get transferAmount;

  /// No description provided for @receivedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền nhận'**
  String get receivedAmount;

  /// No description provided for @differentCurrencyWarning.
  ///
  /// In vi, this message translates to:
  /// **'Hai ví khác loại tiền ({from} → {to}) nên phải tự nhập số tiền thực nhận.'**
  String differentCurrencyWarning(String from, String to);

  /// No description provided for @transferDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chuyển'**
  String get transferDate;

  /// No description provided for @afterTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi chuyển'**
  String get afterTransfer;

  /// No description provided for @balanceAdjustmentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư'**
  String get balanceAdjustmentTitle;

  /// No description provided for @currentBalanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư hiện tại'**
  String get currentBalanceLabel;

  /// No description provided for @actualBalanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư thực tế'**
  String get actualBalanceLabel;

  /// No description provided for @chooseWalletToAdjustTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ví cần điều chỉnh'**
  String get chooseWalletToAdjustTitle;

  /// No description provided for @balanceAlreadyMatchesMessage.
  ///
  /// In vi, this message translates to:
  /// **'Số dư đã khớp, không cần điều chỉnh.'**
  String get balanceAlreadyMatchesMessage;

  /// No description provided for @balanceAdjustmentIncreasePreview.
  ///
  /// In vi, this message translates to:
  /// **'Số dư sẽ tăng thêm {amount}'**
  String balanceAdjustmentIncreasePreview(String amount);

  /// No description provided for @balanceAdjustmentDecreasePreview.
  ///
  /// In vi, this message translates to:
  /// **'Số dư sẽ giảm {amount}'**
  String balanceAdjustmentDecreasePreview(String amount);

  /// No description provided for @balanceAdjustmentSavedLog.
  ///
  /// In vi, this message translates to:
  /// **'Đã điều chỉnh số dư'**
  String get balanceAdjustmentSavedLog;

  /// No description provided for @balanceAdjustmentFailedLog.
  ///
  /// In vi, this message translates to:
  /// **'Không điều chỉnh được: {message}'**
  String balanceAdjustmentFailedLog(String message);

  /// No description provided for @duplicate.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get duplicate;

  /// No description provided for @deleteTransactionAction.
  ///
  /// In vi, this message translates to:
  /// **'Xoá giao dịch'**
  String get deleteTransactionAction;

  /// No description provided for @deleteTransferConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xoá lần chuyển tiền này? Cả hai vế ở hai ví đều bị xoá.'**
  String get deleteTransferConfirmMessage;

  /// No description provided for @deleteTransactionConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xoá \"{title}\"? Số dư ví sẽ được tính lại.'**
  String deleteTransactionConfirmMessage(String title);

  /// No description provided for @editTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Sửa giao dịch'**
  String get editTransaction;

  /// No description provided for @addTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Thêm giao dịch'**
  String get addTransaction;

  /// No description provided for @chooseAccount.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tài khoản'**
  String get chooseAccount;

  /// No description provided for @amount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get category;

  /// No description provided for @allWallets.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ví'**
  String get allWallets;

  /// No description provided for @selectedWalletFallback.
  ///
  /// In vi, this message translates to:
  /// **'Ví đã chọn'**
  String get selectedWalletFallback;

  /// No description provided for @searchTransactionsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tìm giao dịch'**
  String get searchTransactionsTooltip;

  /// No description provided for @searchByNameNoteCategoryHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên, ghi chú, danh mục'**
  String get searchByNameNoteCategoryHint;

  /// No description provided for @closeSearchTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Đóng tìm kiếm'**
  String get closeSearchTooltip;

  /// No description provided for @optionsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn'**
  String get optionsTooltip;

  /// No description provided for @fromDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get toDate;

  /// No description provided for @moneyIn.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vào'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ra'**
  String get moneyOut;

  /// No description provided for @walletTransferRow.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển ví'**
  String get walletTransferRow;

  /// No description provided for @transferMovedInsideTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tiền chuyển qua lại giữa các ví của bạn.\nKhông phải thu nhập hay chi tiêu nên không tính vào hai dòng trên.'**
  String get transferMovedInsideTooltip;

  /// No description provided for @transferFromOtherWalletTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tiền chuyển từ ví khác của bạn sang.\nKhông phải thu nhập hay chi tiêu nên không tính vào hai dòng trên.'**
  String get transferFromOtherWalletTooltip;

  /// No description provided for @balanceAdjustmentRow.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư'**
  String get balanceAdjustmentRow;

  /// No description provided for @balanceAdjustmentTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Số dư ví được vá lại cho khớp thực tế.\nKhông phải thu nhập hay chi tiêu nên không tính vào hai dòng trên.'**
  String get balanceAdjustmentTooltip;

  /// No description provided for @viewByGroupMenuItem.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo nhóm'**
  String get viewByGroupMenuItem;

  /// No description provided for @bulkDeleteMenuItem.
  ///
  /// In vi, this message translates to:
  /// **'Xoá nhiều giao dịch'**
  String get bulkDeleteMenuItem;

  /// No description provided for @adjustBalanceMenuItem.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư'**
  String get adjustBalanceMenuItem;

  /// No description provided for @syncWalletMenuItem.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ ví'**
  String get syncWalletMenuItem;

  /// No description provided for @syncWalletSuccessLog.
  ///
  /// In vi, this message translates to:
  /// **'Đã đồng bộ'**
  String get syncWalletSuccessLog;

  /// No description provided for @syncWalletFailedLog.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ thất bại: {message}'**
  String syncWalletFailedLog(String message);

  /// No description provided for @selectedCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã chọn {count}'**
  String selectedCountLabel(int count);

  /// No description provided for @cancelSelectionTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ chọn'**
  String get cancelSelectionTooltip;

  /// No description provided for @deleteSelectedAction.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get deleteSelectedAction;

  /// No description provided for @deleteSelectedConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá {count} giao dịch?'**
  String deleteSelectedConfirmTitle(int count);

  /// No description provided for @deleteSelectedConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Số dư ví sẽ được tính lại. Giao dịch chuyển tiền được chọn sẽ xoá luôn vế đối ứng ở ví kia.'**
  String get deleteSelectedConfirmMessage;

  /// No description provided for @deleteSelectedFailedLog.
  ///
  /// In vi, this message translates to:
  /// **'Xoá {failed}/{total} giao dịch không thành công: {message}'**
  String deleteSelectedFailedLog(int failed, int total, String message);

  /// No description provided for @deleteSelectedSuccessLog.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá {count} giao dịch'**
  String deleteSelectedSuccessLog(int count);

  /// No description provided for @selectModeEnterTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhiều'**
  String get selectModeEnterTooltip;

  /// No description provided for @noMatchingLoadedTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào đã tải khớp \"{keyword}\"'**
  String noMatchingLoadedTransactions(String keyword);

  /// No description provided for @matchingLoadedTransactionsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} giao dịch đã tải khớp \"{keyword}\"'**
  String matchingLoadedTransactionsCount(int count, String keyword);

  /// No description provided for @onlyCountingCurrencyNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tính giao dịch bằng {currency}. Ví {walletNames} không cộng vào đây.'**
  String onlyCountingCurrencyNote(String currency, String walletNames);

  /// No description provided for @balanceOfWallet.
  ///
  /// In vi, this message translates to:
  /// **'Số dư {name}'**
  String balanceOfWallet(String name);

  /// No description provided for @balanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư'**
  String get balanceLabel;

  /// No description provided for @balanceIncludingHidden.
  ///
  /// In vi, this message translates to:
  /// **'Số dư (gồm cả {count} ví ẩn)'**
  String balanceIncludingHidden(int count);

  /// No description provided for @couldNotLoadTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải giao dịch'**
  String get couldNotLoadTransactions;

  /// No description provided for @noTransactionsInPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào trong kỳ \"{period}\"'**
  String noTransactionsInPeriod(String period);

  /// No description provided for @noTransactionsMatchingKeyword.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy giao dịch nào khớp \"{keyword}\"'**
  String noTransactionsMatchingKeyword(String keyword);

  /// No description provided for @transferToWalletName.
  ///
  /// In vi, this message translates to:
  /// **'Đến {name}'**
  String transferToWalletName(String name);

  /// No description provided for @transferFromWalletName.
  ///
  /// In vi, this message translates to:
  /// **'Từ {name}'**
  String transferFromWalletName(String name);

  /// No description provided for @allTransactionsShownCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiển thị toàn bộ {count} giao dịch'**
  String allTransactionsShownCount(int count);

  /// No description provided for @noWalletsShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ví nào'**
  String get noWalletsShort;

  /// No description provided for @allWalletsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Gộp giao dịch của mọi ví của bạn'**
  String get allWalletsSubtitle;

  /// No description provided for @budgetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách'**
  String get budgetTitle;

  /// No description provided for @previousMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get nextMonth;

  /// No description provided for @monthSlashYear.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String monthSlashYear(int month, int year);

  /// No description provided for @couldNotLoadBudgets.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải ngân sách'**
  String get couldNotLoadBudgets;

  /// No description provided for @noBudgetsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ngân sách'**
  String get noBudgetsYet;

  /// No description provided for @createBudgetToTrackSpending.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ngân sách để theo dõi chi tiêu'**
  String get createBudgetToTrackSpending;

  /// No description provided for @createBudget.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ngân sách'**
  String get createBudget;

  /// No description provided for @spentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi'**
  String get spentLabel;

  /// No description provided for @overLimit.
  ///
  /// In vi, this message translates to:
  /// **'Vượt'**
  String get overLimit;

  /// No description provided for @remaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get remaining;

  /// No description provided for @deleteBudgetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ngân sách'**
  String get deleteBudgetTitle;

  /// No description provided for @deleteBudgetConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xoá hạn mức \"{name}\"?'**
  String deleteBudgetConfirmMessage(String name);

  /// No description provided for @overallTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng cộng'**
  String get overallTotal;

  /// No description provided for @editBudget.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ngân sách'**
  String get editBudget;

  /// No description provided for @addBudget.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ngân sách'**
  String get addBudget;

  /// No description provided for @lockedFieldsNote.
  ///
  /// In vi, this message translates to:
  /// **'Không đổi được danh mục và kỳ áp dụng sau khi tạo. Muốn đổi thì xoá ngân sách này rồi tạo lại.'**
  String get lockedFieldsNote;

  /// No description provided for @duplicateBudgetTotalMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã có ngân sách tổng cho kỳ {range}. Hãy sửa ngân sách đó thay vì tạo mới.'**
  String duplicateBudgetTotalMessage(String range);

  /// No description provided for @duplicateBudgetCategoryMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã có ngân sách cho danh mục {category} trùng kỳ {range}.'**
  String duplicateBudgetCategoryMessage(String range, String category);

  /// No description provided for @budgetCalculationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách tính ngân sách'**
  String get budgetCalculationTitle;

  /// No description provided for @budgetCalculationExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Số đã tiêu chỉ tính giao dịch chi trong đúng kỳ và ở ví cùng loại tiền. Giao dịch ghi trước cho kỳ sau chưa được tính vào. Mỗi danh mục chỉ có một ngân sách trong một kỳ, hai kỳ không được chồng lấp ngày lên nhau.'**
  String get budgetCalculationExplanation;

  /// No description provided for @periodTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại kỳ'**
  String get periodTypeLabel;

  /// No description provided for @choosePeriodType.
  ///
  /// In vi, this message translates to:
  /// **'Chọn loại kỳ'**
  String get choosePeriodType;

  /// No description provided for @periodTypeDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get periodTypeDay;

  /// No description provided for @periodTypeWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get periodTypeWeek;

  /// No description provided for @periodTypeMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get periodTypeMonth;

  /// No description provided for @periodTypeQuarter.
  ///
  /// In vi, this message translates to:
  /// **'Quý'**
  String get periodTypeQuarter;

  /// No description provided for @periodTypeYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm'**
  String get periodTypeYear;

  /// No description provided for @periodTypeAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get periodTypeAll;

  /// No description provided for @periodTypeCustom.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chỉnh'**
  String get periodTypeCustom;

  /// No description provided for @timeRangeSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng thời gian'**
  String get timeRangeSheetTitle;

  /// No description provided for @periodAppliedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ áp dụng'**
  String get periodAppliedLabel;

  /// No description provided for @customStartDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get customStartDateLabel;

  /// No description provided for @customEndDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get customEndDateLabel;

  /// No description provided for @repeatBudgetLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại'**
  String get repeatBudgetLabel;

  /// No description provided for @repeatBudgetHelpText.
  ///
  /// In vi, this message translates to:
  /// **'Hết kỳ này, hệ thống tự tạo kỳ kế tiếp cùng độ dài và cùng hạn mức.'**
  String get repeatBudgetHelpText;

  /// No description provided for @editRecurringTransactionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa giao dịch định kỳ'**
  String get editRecurringTransactionTitle;

  /// No description provided for @recurringTransactionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch định kỳ'**
  String get recurringTransactionTitle;

  /// No description provided for @descriptionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get descriptionLabel;

  /// No description provided for @walletLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get walletLabel;

  /// No description provided for @loadingEllipsis.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải...'**
  String get loadingEllipsis;

  /// No description provided for @repeatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại'**
  String get repeatLabel;

  /// No description provided for @startFrom.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu từ'**
  String get startFrom;

  /// No description provided for @endLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get endLabel;

  /// No description provided for @noLimit.
  ///
  /// In vi, this message translates to:
  /// **'Không giới hạn'**
  String get noLimit;

  /// No description provided for @dayOfMonthLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trong tháng'**
  String get dayOfMonthLabel;

  /// No description provided for @followStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngày bắt đầu ({day})'**
  String followStartDate(int day);

  /// No description provided for @dayNumber.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}'**
  String dayNumber(int day);

  /// No description provided for @recurringSummaryAnchor.
  ///
  /// In vi, this message translates to:
  /// **' vào ngày {day}'**
  String recurringSummaryAnchor(int day);

  /// No description provided for @recurringSummary.
  ///
  /// In vi, this message translates to:
  /// **'{frequency}{anchor}, tự ghi {amount} ({category}) vào ví {wallet}.'**
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  );

  /// No description provided for @couldNotLoadList.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách'**
  String get couldNotLoadList;

  /// No description provided for @addRule.
  ///
  /// In vi, this message translates to:
  /// **'Thêm quy tắc'**
  String get addRule;

  /// No description provided for @noRecurringTransactionsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch định kỳ'**
  String get noRecurringTransactionsYet;

  /// No description provided for @recurringTransactionExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Tạo quy tắc cho những khoản lặp lại như tiền nhà, lương, phí thuê bao — app sẽ tự ghi giao dịch khi đến hạn.'**
  String get recurringTransactionExplanation;

  /// No description provided for @nextOccurrence.
  ///
  /// In vi, this message translates to:
  /// **'Lần tới: {date}'**
  String nextOccurrence(String date);

  /// No description provided for @paused.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạm dừng'**
  String get paused;

  /// No description provided for @holdToDelete.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để xoá'**
  String get holdToDelete;

  /// No description provided for @deleteRuleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá quy tắc'**
  String get deleteRuleTitle;

  /// No description provided for @deleteRuleConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xoá \"{description}\"? Các giao dịch đã sinh trước đó vẫn được giữ lại.'**
  String deleteRuleConfirmMessage(String description);

  /// No description provided for @editReminder.
  ///
  /// In vi, this message translates to:
  /// **'Sửa nhắc nhở'**
  String get editReminder;

  /// No description provided for @newReminder.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở mới'**
  String get newReminder;

  /// No description provided for @whatToRemind.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc việc gì'**
  String get whatToRemind;

  /// No description provided for @whatToRemindHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Đóng tiền nhà'**
  String get whatToRemindHint;

  /// No description provided for @reminderTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại nhắc nhở'**
  String get reminderTypeLabel;

  /// No description provided for @typeBill.
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn'**
  String get typeBill;

  /// No description provided for @typeCustom.
  ///
  /// In vi, this message translates to:
  /// **'Tự đặt'**
  String get typeCustom;

  /// No description provided for @reminderDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nhắc'**
  String get reminderDateLabel;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhắc'**
  String get reminderTimeLabel;

  /// No description provided for @relatedBudgetLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách liên quan'**
  String get relatedBudgetLabel;

  /// No description provided for @relatedGoalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu liên quan'**
  String get relatedGoalLabel;

  /// No description provided for @notAttached.
  ///
  /// In vi, this message translates to:
  /// **'Không gắn'**
  String get notAttached;

  /// No description provided for @reminderHintText.
  ///
  /// In vi, this message translates to:
  /// **'Tới giờ nhắc, điện thoại sẽ hiện thông báo, kể cả khi đang mất mạng.'**
  String get reminderHintText;

  /// No description provided for @noBudgetsToAttach.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ngân sách nào để gắn.'**
  String get noBudgetsToAttach;

  /// No description provided for @noGoalsToAttach.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mục tiêu nào để gắn.'**
  String get noGoalsToAttach;

  /// No description provided for @reminderHintWeb.
  ///
  /// In vi, this message translates to:
  /// **'Bản web không gửi thông báo, hãy mở mục Nhắc nhở để xem việc đến hạn. Dùng app trên điện thoại để được báo đúng giờ.'**
  String get reminderHintWeb;

  /// No description provided for @remindersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get remindersTitle;

  /// No description provided for @couldNotLoadReminders.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhắc nhở'**
  String get couldNotLoadReminders;

  /// No description provided for @sectionCount.
  ///
  /// In vi, this message translates to:
  /// **'{title} ({count})'**
  String sectionCount(String title, int count);

  /// No description provided for @toDoSection.
  ///
  /// In vi, this message translates to:
  /// **'Cần làm'**
  String get toDoSection;

  /// No description provided for @doneSection.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get doneSection;

  /// No description provided for @addReminder.
  ///
  /// In vi, this message translates to:
  /// **'Thêm nhắc nhở'**
  String get addReminder;

  /// No description provided for @noRemindersYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhắc nhở nào'**
  String get noRemindersYet;

  /// No description provided for @reminderListExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lại những việc đến hạn như đóng tiền nhà, trả nợ, xem lại ngân sách để không bỏ lỡ.'**
  String get reminderListExplanation;

  /// No description provided for @unmark.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ đánh dấu'**
  String get unmark;

  /// No description provided for @markDone.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu đã xong'**
  String get markDone;

  /// No description provided for @holdToDeleteMultiline.
  ///
  /// In vi, this message translates to:
  /// **'Giữ để\nxoá'**
  String get holdToDeleteMultiline;

  /// No description provided for @dueNow.
  ///
  /// In vi, this message translates to:
  /// **'Đã tới hạn — {time}'**
  String dueNow(String time);

  /// No description provided for @overdueDays.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {days} ngày — {time}'**
  String overdueDays(int days, String time);

  /// No description provided for @todayAt.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay {time}'**
  String todayAt(String time);

  /// No description provided for @tomorrowAt.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai {time}'**
  String tomorrowAt(String time);

  /// No description provided for @daysLeftDash.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày — {time}'**
  String daysLeftDash(int days, String time);

  /// No description provided for @deleteReminderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá nhắc nhở'**
  String get deleteReminderTitle;

  /// No description provided for @deleteReminderConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xoá \"{title}\"?'**
  String deleteReminderConfirmMessage(String title);

  /// No description provided for @upgradePlanPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gói nâng cấp'**
  String get upgradePlanPageTitle;

  /// No description provided for @upgradeAccountHeading.
  ///
  /// In vi, this message translates to:
  /// **'Nâng cấp tài khoản'**
  String get upgradeAccountHeading;

  /// No description provided for @inUse.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get inUse;

  /// No description provided for @expiresOn.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn {date}'**
  String expiresOn(String date);

  /// No description provided for @logoutDeviceTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất thiết bị này'**
  String get logoutDeviceTooltip;

  /// No description provided for @logoutDeviceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất thiết bị?'**
  String get logoutDeviceTitle;

  /// No description provided for @logoutDeviceConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'{deviceName} sẽ bị đăng xuất và phải đăng nhập lại.\n\nDữ liệu của bạn không bị ảnh hưởng: ví, giao dịch và ngân sách vẫn còn nguyên trên máy chủ.'**
  String logoutDeviceConfirmMessage(String deviceName);

  /// No description provided for @deviceQuotaUsage.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng {used}/{max} thiết bị'**
  String deviceQuotaUsage(int used, int max);

  /// No description provided for @deviceQuotaFullMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã đủ hạn mức. Đăng nhập thêm máy mới thì phải đăng xuất một máy.'**
  String get deviceQuotaFullMessage;

  /// No description provided for @freePlanWalletLimit.
  ///
  /// In vi, this message translates to:
  /// **'Gói miễn phí tạo được tối đa {max} ví. Cần gói Premium để tạo thêm.'**
  String freePlanWalletLimit(int max);

  /// No description provided for @freePlanCategoryLimit.
  ///
  /// In vi, this message translates to:
  /// **'Gói miễn phí không tự tạo được danh mục chi. Bạn vẫn dùng được các danh mục có sẵn.'**
  String get freePlanCategoryLimit;

  /// No description provided for @importNeedsPremiumCategory.
  ///
  /// In vi, this message translates to:
  /// **'Gói miễn phí không tự tạo được danh mục chi. Hãy chọn danh mục có sẵn cho: {names}.'**
  String importNeedsPremiumCategory(String names);

  /// No description provided for @deviceQuotaDependsOnPlan.
  ///
  /// In vi, this message translates to:
  /// **'Số thiết bị tối đa phụ thuộc gói đăng ký của bạn.'**
  String get deviceQuotaDependsOnPlan;

  /// No description provided for @deviceCalculationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách tính thiết bị'**
  String get deviceCalculationTitle;

  /// No description provided for @deviceCalculationExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi máy được tính một lần, kể cả khi bạn đăng nhập lại nhiều lần trên chính máy đó. Đăng xuất sẽ nhả lại chỗ ngay. Cài lại app được tính là một máy mới.'**
  String get deviceCalculationExplanation;

  /// No description provided for @noDevicesRecordedYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận thiết bị nào'**
  String get noDevicesRecordedYet;

  /// No description provided for @pullToReloadHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo xuống để tải lại. Nếu vẫn trống, hãy đăng nhập lại một lần.'**
  String get pullToReloadHint;

  /// No description provided for @currentDeviceBadge.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này'**
  String get currentDeviceBadge;

  /// No description provided for @lastActive.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động: {label}'**
  String lastActive(String label);

  /// No description provided for @deviceLimitReachedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đủ {maxDevices} thiết bị'**
  String deviceLimitReachedTitle(int maxDevices);

  /// No description provided for @chooseDeviceToLogoutHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một thiết bị để đăng xuất, rồi thiết bị này sẽ được đăng nhập.'**
  String get chooseDeviceToLogoutHint;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get phoneNumberLabel;

  /// No description provided for @phoneNumberHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: 0912345678'**
  String get phoneNumberHint;

  /// No description provided for @dateOfBirthLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get dateOfBirthLabel;

  /// No description provided for @notSetYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt'**
  String get notSetYet;

  /// No description provided for @addressLabel.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Số 1, đường ABC, Quận 1, TP.HCM'**
  String get addressHint;

  /// No description provided for @convertCurrencyTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Quy đổi từ tiền khác'**
  String get convertCurrencyTooltip;

  /// No description provided for @convertCurrencyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy đổi tỉ giá'**
  String get convertCurrencyTitle;

  /// No description provided for @convertFromLabel.
  ///
  /// In vi, this message translates to:
  /// **'Từ'**
  String get convertFromLabel;

  /// No description provided for @convertAmountHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền'**
  String get convertAmountHint;

  /// No description provided for @applyAction.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng'**
  String get applyAction;

  /// No description provided for @checkRateAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem tỉ giá'**
  String get checkRateAction;

  /// No description provided for @convertResultLabel.
  ///
  /// In vi, this message translates to:
  /// **'≈ {amount} {currency}'**
  String convertResultLabel(String amount, String currency);

  /// No description provided for @convertedFromNote.
  ///
  /// In vi, this message translates to:
  /// **'Quy đổi từ {amount} theo tỉ giá tham khảo.'**
  String convertedFromNote(String amount);

  /// No description provided for @convertHelperNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ để gợi ý số tiền lúc nhập, không tự quy đổi vào số dư hay tổng.'**
  String get convertHelperNote;

  /// No description provided for @insightWeekTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này so với tuần trước'**
  String get insightWeekTitle;

  /// No description provided for @insightMonthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này so với tháng trước'**
  String get insightMonthTitle;

  /// No description provided for @thisWeekLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này'**
  String get thisWeekLabel;

  /// No description provided for @lastWeekLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tuần trước'**
  String get lastWeekLabel;

  /// No description provided for @thisMonthLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này'**
  String get thisMonthLabel;

  /// No description provided for @noPreviousPeriodToCompare.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu kỳ trước để so sánh'**
  String get noPreviousPeriodToCompare;

  /// No description provided for @insightHelpText.
  ///
  /// In vi, this message translates to:
  /// **'So sánh tiền vào và tiền ra giữa hai kỳ liền nhau, chỉ mang tính tham khảo — không ảnh hưởng tới số dư hay các tổng đã lưu.'**
  String get insightHelpText;

  /// No description provided for @settingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// No description provided for @displaySection.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị'**
  String get displaySection;

  /// No description provided for @systemSection.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống'**
  String get systemSection;

  /// No description provided for @databaseSection.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở dữ liệu'**
  String get databaseSection;

  /// No description provided for @firstDayOfWeekLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày đầu tuần'**
  String get firstDayOfWeekLabel;

  /// No description provided for @weekdayMonday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ hai'**
  String get weekdayMonday;

  /// No description provided for @weekdaySunday.
  ///
  /// In vi, this message translates to:
  /// **'Chủ nhật'**
  String get weekdaySunday;

  /// No description provided for @moneyDisplayStyleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu hiển thị số tiền'**
  String get moneyDisplayStyleLabel;

  /// No description provided for @moneyAbbreviateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Rút gọn số tiền'**
  String get moneyAbbreviateLabel;

  /// No description provided for @moneyShowCurrencyUnitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị đơn vị tiền tệ'**
  String get moneyShowCurrencyUnitLabel;

  /// No description provided for @moneyAlwaysShowDecimalsSection.
  ///
  /// In vi, this message translates to:
  /// **'Luôn hiện phần thập phân'**
  String get moneyAlwaysShowDecimalsSection;

  /// No description provided for @moneyDecimalSeparatorSection.
  ///
  /// In vi, this message translates to:
  /// **'Phân cách phần thập phân'**
  String get moneyDecimalSeparatorSection;

  /// No description provided for @moneyNegativeStyleSection.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu số dương/âm'**
  String get moneyNegativeStyleSection;

  /// No description provided for @moneyNegativeStyleDefault.
  ///
  /// In vi, this message translates to:
  /// **'Màu sắc mặc định'**
  String get moneyNegativeStyleDefault;

  /// No description provided for @moneyNegativeStyleSign.
  ///
  /// In vi, this message translates to:
  /// **'Sử dụng dấu +/-'**
  String get moneyNegativeStyleSign;

  /// No description provided for @moneyNegativeStyleParentheses.
  ///
  /// In vi, this message translates to:
  /// **'Sử dụng dấu ( )'**
  String get moneyNegativeStyleParentheses;

  /// No description provided for @dateFormatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng thời gian'**
  String get dateFormatLabel;

  /// No description provided for @overviewDisplayModeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ hiển thị Tổng quan'**
  String get overviewDisplayModeLabel;

  /// No description provided for @chooseOverviewDisplayMode.
  ///
  /// In vi, this message translates to:
  /// **'Chọn chế độ hiển thị'**
  String get chooseOverviewDisplayMode;

  /// No description provided for @overviewModeMoneyInOut.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vào/Tiền ra'**
  String get overviewModeMoneyInOut;

  /// No description provided for @overviewModeBalance.
  ///
  /// In vi, this message translates to:
  /// **'Số dư đầu/cuối'**
  String get overviewModeBalance;

  /// No description provided for @openingBalanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư đầu kỳ'**
  String get openingBalanceLabel;

  /// No description provided for @closingBalanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư cuối kỳ'**
  String get closingBalanceLabel;

  /// No description provided for @todayAllowance.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay còn được chi'**
  String get todayAllowance;

  /// No description provided for @todayAllowanceOver.
  ///
  /// In vi, this message translates to:
  /// **'Đã vượt ngân sách tháng'**
  String get todayAllowanceOver;

  /// No description provided for @todayAllowanceBasis.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngân sách tháng, còn {days} ngày'**
  String todayAllowanceBasis(int days);

  /// No description provided for @monthlyLimitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức các kỳ tháng'**
  String get monthlyLimitTitle;

  /// No description provided for @periodLimitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức kỳ {period}'**
  String periodLimitTitle(String period);

  /// No description provided for @daysLeftPerDay.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày, mỗi ngày {amount}'**
  String daysLeftPerDay(int days, String amount);

  /// No description provided for @daysLeftOnly.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày'**
  String daysLeftOnly(int days);

  /// No description provided for @budgetGroupMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Theo tháng'**
  String get budgetGroupMonthly;

  /// No description provided for @budgetGroupOther.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ khác'**
  String get budgetGroupOther;

  /// No description provided for @budgetOverBy.
  ///
  /// In vi, this message translates to:
  /// **'Vượt {amount}'**
  String budgetOverBy(String amount);

  /// No description provided for @budgetLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn {amount}'**
  String budgetLeft(String amount);

  /// No description provided for @budgetLimitOf.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức {amount}'**
  String budgetLimitOf(String amount);

  /// No description provided for @budgetProjected.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến'**
  String get budgetProjected;

  /// No description provided for @noBudgetsForFilter.
  ///
  /// In vi, this message translates to:
  /// **'Không có ngân sách nào thuộc loại kỳ này'**
  String get noBudgetsForFilter;

  /// No description provided for @budgetAfterSaving.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách {name} còn {left}, sau khoản này còn {after}'**
  String budgetAfterSaving(String name, String left, String after);

  /// No description provided for @budgetAfterSavingOver.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách {name} còn {left}, khoản này làm vượt {over}'**
  String budgetAfterSavingOver(String name, String left, String over);

  /// No description provided for @budgetAlreadyOver.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách {name} đã vượt {over}'**
  String budgetAlreadyOver(String name, String over);

  /// No description provided for @filterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get filterAll;

  /// No description provided for @filterExpense.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu'**
  String get filterExpense;

  /// No description provided for @filterIncome.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhập'**
  String get filterIncome;

  /// No description provided for @filterDebt.
  ///
  /// In vi, this message translates to:
  /// **'Vay/Nợ'**
  String get filterDebt;

  /// No description provided for @filterTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển ví'**
  String get filterTransfer;

  /// No description provided for @noTransactionsOfType.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào thuộc loại này trong kỳ'**
  String get noTransactionsOfType;

  /// No description provided for @moneyDifference.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch'**
  String get moneyDifference;

  /// No description provided for @otherCategory.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get otherCategory;

  /// No description provided for @accountGroupMoney.
  ///
  /// In vi, this message translates to:
  /// **'Tiền của tôi'**
  String get accountGroupMoney;

  /// No description provided for @accountGroupSecurity.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật và cài đặt'**
  String get accountGroupSecurity;

  /// No description provided for @freePlanShort.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get freePlanShort;

  /// No description provided for @yesterdayShort.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get yesterdayShort;

  /// No description provided for @todayShort.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get todayShort;

  /// No description provided for @themeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get themeSystem;

  /// No description provided for @forgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email bạn dùng để đăng ký. Chúng tôi sẽ gửi liên kết để bạn đặt mật khẩu mới.'**
  String get forgotPasswordIntro;

  /// No description provided for @sendResetLink.
  ///
  /// In vi, this message translates to:
  /// **'Gửi liên kết'**
  String get sendResetLink;

  /// No description provided for @backToLogin.
  ///
  /// In vi, this message translates to:
  /// **'Về màn đăng nhập'**
  String get backToLogin;

  /// No description provided for @resendResetLink.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận được? Gửi lại'**
  String get resendResetLink;

  /// No description provided for @resetLinkSentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra hộp thư'**
  String get resetLinkSentTitle;

  /// No description provided for @resetLinkSentMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nếu {email} đã đăng ký, bạn sẽ nhận được liên kết đặt lại mật khẩu trong vài phút. Nhớ xem cả mục thư rác.'**
  String resetLinkSentMessage(String email);

  /// No description provided for @deleteAccount.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tài khoản'**
  String get deleteAccount;

  /// No description provided for @deleteForever.
  ///
  /// In vi, this message translates to:
  /// **'Xoá vĩnh viễn'**
  String get deleteForever;

  /// No description provided for @deleteAccountWarningTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể khôi phục'**
  String get deleteAccountWarningTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ ví, giao dịch, ngân sách, mục tiêu, nhắc nhở và gói đang dùng sẽ bị xoá khỏi máy chủ và máy này. Nếu cần giữ lại, hãy xuất file CSV trước.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu để xác nhận'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountGoogleHint.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký bằng Google nên không có mật khẩu?'**
  String get deleteAccountGoogleHint;

  /// No description provided for @confirmWithGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bằng Google'**
  String get confirmWithGoogle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tài khoản này?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mọi dữ liệu sẽ mất ngay và không lấy lại được.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @newCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục mới'**
  String get newCategory;

  /// No description provided for @parentCategoryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục cha'**
  String get parentCategoryLabel;

  /// No description provided for @noParentCategory.
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get noParentCategory;

  /// No description provided for @futureTransactionHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi trước: số dư chỉ thay đổi khi tới ngày này.'**
  String get futureTransactionHint;

  /// No description provided for @budgetIncludesChildren.
  ///
  /// In vi, this message translates to:
  /// **'Tính cả khoản chi ở danh mục con: {names}'**
  String budgetIncludesChildren(String names);

  /// No description provided for @addCategory.
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In vi, this message translates to:
  /// **'Sửa danh mục'**
  String get editCategory;

  /// No description provided for @categoryNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên danh mục'**
  String get categoryNameHint;

  /// No description provided for @categoryGroupLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm'**
  String get categoryGroupLabel;

  /// No description provided for @chooseCategoryGroup.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhóm'**
  String get chooseCategoryGroup;

  /// No description provided for @chooseIcon.
  ///
  /// In vi, this message translates to:
  /// **'Chọn biểu tượng'**
  String get chooseIcon;

  /// No description provided for @iconGroupFamily.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình'**
  String get iconGroupFamily;

  /// No description provided for @iconGroupMoney.
  ///
  /// In vi, this message translates to:
  /// **'Tiền bạc'**
  String get iconGroupMoney;

  /// No description provided for @iconLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng'**
  String get iconLabel;

  /// No description provided for @myCategoriesSection.
  ///
  /// In vi, this message translates to:
  /// **'Của bạn'**
  String get myCategoriesSection;

  /// No description provided for @systemCategoriesSection.
  ///
  /// In vi, this message translates to:
  /// **'Có sẵn'**
  String get systemCategoriesSection;

  /// No description provided for @noCustomCategories.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa tạo danh mục nào. Chạm để thêm.'**
  String get noCustomCategories;

  /// No description provided for @categoryHidden.
  ///
  /// In vi, this message translates to:
  /// **'Đang ẩn'**
  String get categoryHidden;

  /// No description provided for @hideCategory.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn'**
  String get hideCategory;

  /// No description provided for @showCategory.
  ///
  /// In vi, this message translates to:
  /// **'Hiện lại'**
  String get showCategory;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá danh mục {name}?'**
  String deleteCategoryTitle(String name);

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch và ngân sách của bạn không bị ảnh hưởng. Danh mục đang được dùng thì chỉ ẩn được, không xoá được.'**
  String get deleteCategoryMessage;

  /// No description provided for @accountGroupInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin'**
  String get accountGroupInfo;

  /// No description provided for @contactUs.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ'**
  String get contactUs;

  /// No description provided for @registerAgreement.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản là bạn đồng ý với [Điều khoản sử dụng] và [Chính sách bảo mật].'**
  String get registerAgreement;

  /// No description provided for @termsOfUse.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách bảo mật'**
  String get privacyPolicy;

  /// No description provided for @openSourceLicenses.
  ///
  /// In vi, this message translates to:
  /// **'Giấy phép mã nguồn mở'**
  String get openSourceLicenses;

  /// No description provided for @aboutDescription.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chép thu chi, theo dõi ví, ngân sách và mục tiêu tiết kiệm của riêng bạn.'**
  String get aboutDescription;

  /// No description provided for @faqCurrencyQ.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao ví USD không được cộng vào tổng?'**
  String get faqCurrencyQ;

  /// No description provided for @faqCurrencyA.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi loại tiền được tính riêng, app không tự quy đổi. Tỉ giá thay đổi hằng ngày nên cộng chung sẽ cho ra số dư không có thật.'**
  String get faqCurrencyA;

  /// No description provided for @faqFutureQ.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch của tháng sau có bị trừ vào ngân sách không?'**
  String get faqFutureQ;

  /// No description provided for @faqFutureA.
  ///
  /// In vi, this message translates to:
  /// **'Chưa. Giao dịch ghi trước chỉ được tính vào số đã chi khi tới đúng ngày của nó.'**
  String get faqFutureA;

  /// No description provided for @faqAllowanceQ.
  ///
  /// In vi, this message translates to:
  /// **'\"Hôm nay còn được chi\" tính thế nào?'**
  String get faqAllowanceQ;

  /// No description provided for @faqAllowanceA.
  ///
  /// In vi, this message translates to:
  /// **'Lấy phần còn lại của ngân sách tháng chia đều cho số ngày còn lại, tính cả hôm nay. Chưa đặt ngân sách tháng thì thẻ này không hiện.'**
  String get faqAllowanceA;

  /// No description provided for @faqOfflineQ.
  ///
  /// In vi, this message translates to:
  /// **'Mất mạng có ghi được không?'**
  String get faqOfflineQ;

  /// No description provided for @faqOfflineA.
  ///
  /// In vi, this message translates to:
  /// **'Ví, giao dịch và ngân sách vẫn ghi được, app tự gửi lên khi có mạng lại. Danh mục, nhắc nhở và giao dịch định kỳ thì cần có mạng.'**
  String get faqOfflineA;

  /// No description provided for @faqCategoryQ.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao không xoá được danh mục?'**
  String get faqCategoryQ;

  /// No description provided for @faqCategoryA.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục đang có giao dịch, ngân sách hoặc lịch định kỳ dùng tới thì chỉ ẩn được. Ẩn rồi nó không hiện khi chọn nữa, còn lịch sử vẫn giữ nguyên.'**
  String get faqCategoryA;

  /// No description provided for @faqDeviceQ.
  ///
  /// In vi, this message translates to:
  /// **'Đổi điện thoại thì dữ liệu có mất không?'**
  String get faqDeviceQ;

  /// No description provided for @faqDeviceA.
  ///
  /// In vi, this message translates to:
  /// **'Không. Đăng nhập cùng tài khoản trên máy mới là dữ liệu tự tải về. Nhớ mở app khi có mạng trên máy cũ trước, để những gì ghi lúc mất mạng được gửi lên.'**
  String get faqDeviceA;

  /// No description provided for @comingSoon.
  ///
  /// In vi, this message translates to:
  /// **'Sắp ra mắt'**
  String get comingSoon;

  /// No description provided for @plansComingSoonMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các gói dưới đây đang được hoàn thiện, hiện chưa đăng ký được. Mọi tính năng của bản miễn phí vẫn dùng bình thường.'**
  String get plansComingSoonMessage;

  /// No description provided for @transactionTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại giao dịch'**
  String get transactionTypeLabel;

  /// No description provided for @categoryTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại danh mục'**
  String get categoryTypeLabel;

  /// No description provided for @clearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lọc'**
  String get clearFilter;

  /// No description provided for @shareWallet.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ ví'**
  String get shareWallet;

  /// No description provided for @inviteByEmail.
  ///
  /// In vi, this message translates to:
  /// **'Mời bằng email'**
  String get inviteByEmail;

  /// No description provided for @shareWalletExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Người được mời phải bấm Đồng ý mới thấy ví. Họ xem được toàn bộ giao dịch và tên các danh mục bạn tự tạo. Chỉ bạn mới sửa, xoá ví và mời thêm người.'**
  String get shareWalletExplanation;

  /// No description provided for @shareWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ đồng ý'**
  String get shareWaiting;

  /// No description provided for @permissionView.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem'**
  String get permissionView;

  /// No description provided for @permissionWrite.
  ///
  /// In vi, this message translates to:
  /// **'Được ghi giao dịch'**
  String get permissionWrite;

  /// No description provided for @permissionViewDescription.
  ///
  /// In vi, this message translates to:
  /// **'Xem số dư và giao dịch, không thay đổi được gì.'**
  String get permissionViewDescription;

  /// No description provided for @permissionWriteDescription.
  ///
  /// In vi, this message translates to:
  /// **'Ghi giao dịch mới, và sửa, xoá những giao dịch do chính họ ghi.'**
  String get permissionWriteDescription;

  /// No description provided for @removeMember.
  ///
  /// In vi, this message translates to:
  /// **'Gỡ khỏi ví'**
  String get removeMember;

  /// No description provided for @cancelInvitation.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ lời mời'**
  String get cancelInvitation;

  /// No description provided for @shareEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chia sẻ ví này với ai'**
  String get shareEmptyTitle;

  /// No description provided for @shareEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Mời người thân bằng email để cùng theo dõi một ví.'**
  String get shareEmptyHint;

  /// No description provided for @inviteEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'Email người muốn chia sẻ'**
  String get inviteEmailHint;

  /// No description provided for @inviteExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Người đó nhận được một email, và thấy lời mời trong app khi đăng nhập bằng đúng email này. Chưa có tài khoản thì họ đăng ký bằng email này là thấy.'**
  String get inviteExplanation;

  /// No description provided for @sendInvitation.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lời mời'**
  String get sendInvitation;

  /// No description provided for @walletInvitations.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời chia sẻ ví'**
  String get walletInvitations;

  /// No description provided for @noInvitationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có lời mời nào'**
  String get noInvitationsTitle;

  /// No description provided for @noInvitationsHint.
  ///
  /// In vi, this message translates to:
  /// **'Khi có người mời bạn dùng chung ví, lời mời sẽ hiện ở đây.'**
  String get noInvitationsHint;

  /// No description provided for @declineInvitation.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get declineInvitation;

  /// No description provided for @acceptInvitation.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get acceptInvitation;

  /// No description provided for @sharedWithMe.
  ///
  /// In vi, this message translates to:
  /// **'Ví được chia sẻ với bạn'**
  String get sharedWithMe;

  /// No description provided for @walletOwnerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chủ ví'**
  String get walletOwnerLabel;

  /// No description provided for @yourPermissionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của bạn'**
  String get yourPermissionLabel;

  /// No description provided for @leaveWallet.
  ///
  /// In vi, this message translates to:
  /// **'Rời ví này'**
  String get leaveWallet;

  /// No description provided for @readOnlyTransactionNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ xem được giao dịch này.'**
  String get readOnlyTransactionNote;

  /// No description provided for @changePermissionTo.
  ///
  /// In vi, this message translates to:
  /// **'Đổi thành {permission}'**
  String changePermissionTo(String permission);

  /// No description provided for @removeMemberMessage.
  ///
  /// In vi, this message translates to:
  /// **'{name} sẽ không còn thấy ví này. Những giao dịch người đó đã ghi vẫn được giữ lại.'**
  String removeMemberMessage(String name);

  /// No description provided for @cancelInvitationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời gửi tới {email} sẽ không còn hiệu lực.'**
  String cancelInvitationMessage(String email);

  /// No description provided for @invitedBy.
  ///
  /// In vi, this message translates to:
  /// **'{name} ({email}) mời bạn'**
  String invitedBy(String name, String email);

  /// No description provided for @invitationCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} lời mời'**
  String invitationCount(int count);

  /// No description provided for @walletEventsShared.
  ///
  /// In vi, this message translates to:
  /// **'Ai dùng chung ví cũng thấy các sự kiện gắn với ví đó.'**
  String get walletEventsShared;

  /// No description provided for @walletOfOwner.
  ///
  /// In vi, this message translates to:
  /// **'Của {name}'**
  String walletOfOwner(String name);

  /// No description provided for @recordedBy.
  ///
  /// In vi, this message translates to:
  /// **'{name} ghi'**
  String recordedBy(String name);

  /// No description provided for @recordedByMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn ghi'**
  String get recordedByMe;

  /// No description provided for @recorder.
  ///
  /// In vi, this message translates to:
  /// **'Người ghi'**
  String get recorder;

  /// No description provided for @leaveWalletMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ không còn thấy ví {wallet}. Giao dịch bạn đã ghi vẫn ở lại ví của {owner}.'**
  String leaveWalletMessage(String wallet, String owner);

  /// No description provided for @verifyEmail.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh email'**
  String get verifyEmail;

  /// No description provided for @emailNotVerified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh'**
  String get emailNotVerified;

  /// No description provided for @wrongEmailGoBack.
  ///
  /// In vi, this message translates to:
  /// **'Sai email? Quay lại sửa'**
  String get wrongEmailGoBack;

  /// No description provided for @verifyEmailReason.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời dùng chung ví gửi theo email, nên app cần chắc email này là của bạn.'**
  String get verifyEmailReason;

  /// No description provided for @verifyEmailToSeeInvitations.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh email để xem lời mời'**
  String get verifyEmailToSeeInvitations;

  /// No description provided for @verificationCodeSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi mã 6 số tới {email}. Mã có hiệu lực trong 15 phút. Nhớ xem cả mục thư rác.'**
  String verificationCodeSent(String email);

  /// No description provided for @resendCode.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã sau {seconds} giây'**
  String resendCodeIn(int seconds);

  /// No description provided for @confirmCode.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh'**
  String get confirmCode;

  /// No description provided for @appLock.
  ///
  /// In vi, this message translates to:
  /// **'Khoá app'**
  String get appLock;

  /// No description provided for @appLockWithPin.
  ///
  /// In vi, this message translates to:
  /// **'Khoá bằng mã PIN'**
  String get appLockWithPin;

  /// No description provided for @appLockOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật'**
  String get appLockOn;

  /// No description provided for @appLockOff.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt'**
  String get appLockOff;

  /// No description provided for @appLockExplain.
  ///
  /// In vi, this message translates to:
  /// **'App tự khoá khi mở lại, hoặc khi bạn rời app từ 30 giây trở lên. Đăng xuất thì khoá app cũng tắt.'**
  String get appLockExplain;

  /// No description provided for @unlockWithBiometrics.
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng vân tay hoặc khuôn mặt'**
  String get unlockWithBiometrics;

  /// No description provided for @biometricReason.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận là bạn để mở app'**
  String get biometricReason;

  /// No description provided for @changePin.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mã PIN'**
  String get changePin;

  /// No description provided for @createPin.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mã PIN'**
  String get createPin;

  /// No description provided for @createPinHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn những số chỉ mình bạn biết'**
  String get createPinHint;

  /// No description provided for @repeatPin.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mã PIN'**
  String get repeatPin;

  /// No description provided for @repeatPinHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại đúng những số vừa chọn'**
  String get repeatPinHint;

  /// No description provided for @useFourDigitPin.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã 4 số'**
  String get useFourDigitPin;

  /// No description provided for @useSixDigitPin.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã 6 số'**
  String get useSixDigitPin;

  /// No description provided for @enterPin.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã PIN'**
  String get enterPin;

  /// No description provided for @enterCurrentPin.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã PIN hiện tại'**
  String get enterCurrentPin;

  /// No description provided for @wrongPin.
  ///
  /// In vi, this message translates to:
  /// **'Mã PIN không đúng'**
  String get wrongPin;

  /// No description provided for @pinMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Hai lần nhập không giống nhau. Hãy đặt lại từ đầu.'**
  String get pinMismatch;

  /// No description provided for @pinTooEasy.
  ///
  /// In vi, this message translates to:
  /// **'Mã này quá dễ đoán. Hãy chọn mã khác.'**
  String get pinTooEasy;

  /// No description provided for @pinErase.
  ///
  /// In vi, this message translates to:
  /// **'Xoá một số'**
  String get pinErase;

  /// No description provided for @forgotPin.
  ///
  /// In vi, this message translates to:
  /// **'Quên mã PIN'**
  String get forgotPin;

  /// No description provided for @forgotPinExplain.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ được đăng xuất. Đăng nhập lại là vào được và đặt mã PIN mới. Dữ liệu trong máy vẫn còn nguyên.'**
  String get forgotPinExplain;

  /// No description provided for @pinTryAgainIn.
  ///
  /// In vi, this message translates to:
  /// **'Nhập sai quá nhiều. Thử lại sau {seconds} giây.'**
  String pinTryAgainIn(int seconds);

  /// No description provided for @pinDigitsEntered.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhập {count} trên {total} số'**
  String pinDigitsEntered(int count, int total);

  /// No description provided for @debtBook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ nợ'**
  String get debtBook;

  /// No description provided for @addDebt.
  ///
  /// In vi, this message translates to:
  /// **'Ghi khoản vay/nợ'**
  String get addDebt;

  /// No description provided for @debtOwedToMe.
  ///
  /// In vi, this message translates to:
  /// **'Người khác nợ mình'**
  String get debtOwedToMe;

  /// No description provided for @debtIOwe.
  ///
  /// In vi, this message translates to:
  /// **'Mình nợ người khác'**
  String get debtIOwe;

  /// No description provided for @debtSettled.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả xong'**
  String get debtSettled;

  /// No description provided for @debtTheyOweMe.
  ///
  /// In vi, this message translates to:
  /// **'Còn nợ mình'**
  String get debtTheyOweMe;

  /// No description provided for @debtIOweThem.
  ///
  /// In vi, this message translates to:
  /// **'Mình còn nợ'**
  String get debtIOweThem;

  /// No description provided for @debtCollect.
  ///
  /// In vi, this message translates to:
  /// **'Ghi thu nợ'**
  String get debtCollect;

  /// No description provided for @debtRepay.
  ///
  /// In vi, this message translates to:
  /// **'Ghi trả nợ'**
  String get debtRepay;

  /// No description provided for @debtSetReminder.
  ///
  /// In vi, this message translates to:
  /// **'Đặt nhắc'**
  String get debtSetReminder;

  /// No description provided for @debtPerson.
  ///
  /// In vi, this message translates to:
  /// **'Người vay/cho vay'**
  String get debtPerson;

  /// No description provided for @debtPersonHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên'**
  String get debtPersonHint;

  /// No description provided for @debtSamePerson.
  ///
  /// In vi, this message translates to:
  /// **'Dùng tên đã có trong sổ nợ: {name}'**
  String debtSamePerson(String name);

  /// No description provided for @debtRename.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên hoặc gộp'**
  String get debtRename;

  /// No description provided for @debtMergeWith.
  ///
  /// In vi, this message translates to:
  /// **'Gộp với {target}'**
  String debtMergeWith(String target);

  /// No description provided for @debtRenameTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên {source} thành {target}?'**
  String debtRenameTitle(String source, String target);

  /// No description provided for @debtRenameNote.
  ///
  /// In vi, this message translates to:
  /// **'Mọi khoản vay nợ của {source} sẽ mang tên mới.'**
  String debtRenameNote(String source);

  /// No description provided for @debtMergeNote.
  ///
  /// In vi, this message translates to:
  /// **'Mọi khoản vay nợ của {source} sẽ chuyển sang {target}. Chỉ gộp khi đây là cùng một người, vì gộp rồi không tách lại được.'**
  String debtMergeNote(String source, String target);

  /// No description provided for @debtDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả'**
  String get debtDueDate;

  /// No description provided for @debtNoDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Không đặt hạn'**
  String get debtNoDueDate;

  /// No description provided for @debtClearDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ hạn trả'**
  String get debtClearDueDate;

  /// No description provided for @debtDueToday.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả hôm nay'**
  String get debtDueToday;

  /// No description provided for @debtUnnamed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi tên'**
  String get debtUnnamed;

  /// No description provided for @debtUnnamedHint.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tên để khoản này được tính vào sổ nợ'**
  String get debtUnnamedHint;

  /// No description provided for @debtNotCountedYet.
  ///
  /// In vi, this message translates to:
  /// **'chưa tới ngày, chưa tính'**
  String get debtNotCountedYet;

  /// No description provided for @debtPersonEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không còn khoản nào ở đây.'**
  String get debtPersonEmpty;

  /// No description provided for @debtBookEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản vay nợ nào. Ghi một khoản cho vay hoặc đi vay kèm tên người, app sẽ theo dõi còn lại bao nhiêu.'**
  String get debtBookEmpty;

  /// No description provided for @debtBookExplain.
  ///
  /// In vi, this message translates to:
  /// **'Số còn nợ được tính từ các giao dịch Vay/Nợ có ghi tên. Khi trả bớt, ghi thêm khoản thu nợ hoặc trả nợ cùng tên. Tiền lãi thì ghi thành khoản thu hoặc chi riêng.'**
  String get debtBookExplain;

  /// No description provided for @debtDueOn.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả {date}'**
  String debtDueOn(String date);

  /// No description provided for @debtOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {days} ngày'**
  String debtOverdue(int days);

  /// No description provided for @debtUnnamedCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} khoản chưa ghi tên người'**
  String debtUnnamedCount(int count);

  /// No description provided for @debtRemindCollect.
  ///
  /// In vi, this message translates to:
  /// **'Thu nợ {name}: {amount}'**
  String debtRemindCollect(String name, String amount);

  /// No description provided for @debtRemindRepay.
  ///
  /// In vi, this message translates to:
  /// **'Trả nợ {name}: {amount}'**
  String debtRemindRepay(String name, String amount);

  /// No description provided for @quickEntry.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhanh'**
  String get quickEntry;

  /// No description provided for @quickEntryHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: cà phê 35k'**
  String get quickEntryHint;

  /// No description provided for @quickEntryExamples.
  ///
  /// In vi, this message translates to:
  /// **'Gõ một câu có số tiền, app tự chọn danh mục:\n• ăn trưa 45k hôm qua\n• đổ xăng 80k tiền mặt\n• cho Lan vay 1tr5'**
  String get quickEntryExamples;

  /// No description provided for @quickEntryNoAmount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thấy số tiền'**
  String get quickEntryNoAmount;

  /// No description provided for @quickEntryEditMore.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thêm'**
  String get quickEntryEditMore;

  /// No description provided for @quickEntryDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get quickEntryDate;

  /// No description provided for @importFile.
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ file CSV/Excel'**
  String get importFile;

  /// No description provided for @importIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển giao dịch từ app khác hoặc bảng tính vào đây.'**
  String get importIntro;

  /// No description provided for @importHelp.
  ///
  /// In vi, this message translates to:
  /// **'File .xlsx hoặc .csv, cần có cột ngày và cột số tiền. Nếu có thêm cột danh mục, ví, ghi chú thì app cũng nhận.\n\nBạn xem trước toàn bộ rồi mới nhập, và có thể hoàn tác ngay sau đó.'**
  String get importHelp;

  /// No description provided for @importChooseFile.
  ///
  /// In vi, this message translates to:
  /// **'Chọn file'**
  String get importChooseFile;

  /// No description provided for @importOtherFile.
  ///
  /// In vi, this message translates to:
  /// **'Chọn file khác'**
  String get importOtherFile;

  /// No description provided for @importNeedWallet.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần tạo ít nhất một ví trước khi nhập.'**
  String get importNeedWallet;

  /// No description provided for @importColumns.
  ///
  /// In vi, this message translates to:
  /// **'Cột trong file'**
  String get importColumns;

  /// No description provided for @importColumnsMissing.
  ///
  /// In vi, this message translates to:
  /// **'Hãy cho biết cột nào là ngày và cột nào là số tiền.'**
  String get importColumnsMissing;

  /// No description provided for @importColumnNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get importColumnNone;

  /// No description provided for @importFieldDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get importFieldDate;

  /// No description provided for @importFieldAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get importFieldAmount;

  /// No description provided for @importFieldMoneyIn.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vào'**
  String get importFieldMoneyIn;

  /// No description provided for @importFieldMoneyOut.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ra'**
  String get importFieldMoneyOut;

  /// No description provided for @importFieldType.
  ///
  /// In vi, this message translates to:
  /// **'Loại (thu/chi)'**
  String get importFieldType;

  /// No description provided for @importFieldCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get importFieldCategory;

  /// No description provided for @importFieldWallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get importFieldWallet;

  /// No description provided for @importFieldCurrency.
  ///
  /// In vi, this message translates to:
  /// **'Loại tiền'**
  String get importFieldCurrency;

  /// No description provided for @importFieldNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get importFieldNote;

  /// No description provided for @importFieldPerson.
  ///
  /// In vi, this message translates to:
  /// **'Người vay/cho vay'**
  String get importFieldPerson;

  /// No description provided for @importFieldDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả'**
  String get importFieldDueDate;

  /// No description provided for @importWallets.
  ///
  /// In vi, this message translates to:
  /// **'Nhập vào ví'**
  String get importWallets;

  /// No description provided for @importWalletUnnamed.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả giao dịch'**
  String get importWalletUnnamed;

  /// No description provided for @importCategories.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục chưa có trong app'**
  String get importCategories;

  /// No description provided for @importCategoryUnnamed.
  ///
  /// In vi, this message translates to:
  /// **'Không ghi danh mục'**
  String get importCategoryUnnamed;

  /// No description provided for @importSimilarNames.
  ///
  /// In vi, this message translates to:
  /// **'Tên gần giống nhau'**
  String get importSimilarNames;

  /// No description provided for @importSimilarNamesHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bật nếu đây là cùng một người, để sổ nợ không tách thành hai.'**
  String get importSimilarNamesHelp;

  /// No description provided for @importRecordAs.
  ///
  /// In vi, this message translates to:
  /// **'Ghi {name} thành {target}'**
  String importRecordAs(String name, String target);

  /// No description provided for @importKeepBalance.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên số dư ví'**
  String get importKeepBalance;

  /// No description provided for @importKeepBalanceHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bật khi số dư ví đang đúng với thực tế: app thêm một khoản điều chỉnh trước giao dịch đầu tiên để bù lại. Tắt khi ví mới, chưa có tiền.'**
  String get importKeepBalanceHelp;

  /// No description provided for @importBalanceAfter.
  ///
  /// In vi, this message translates to:
  /// **'Số dư sau khi nhập'**
  String get importBalanceAfter;

  /// No description provided for @importSample.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get importSample;

  /// No description provided for @importNothing.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào mới để nhập.'**
  String get importNothing;

  /// No description provided for @importTransfersNote.
  ///
  /// In vi, this message translates to:
  /// **'Khoản chuyển ví được ghi thành điều chỉnh số dư, không tính là thu hay chi.'**
  String get importTransfersNote;

  /// No description provided for @importUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get importUndo;

  /// No description provided for @importUndone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác. Danh mục mới tạo vẫn được giữ lại.'**
  String get importUndone;

  /// No description provided for @importFinish.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get importFinish;

  /// No description provided for @importNoGroup.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được nhóm danh mục. Hãy kết nối mạng rồi thử lại.'**
  String get importNoGroup;

  /// No description provided for @importCategoryNew.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới \"{name}\"'**
  String importCategoryNew(String name);

  /// No description provided for @importCategoryDetail.
  ///
  /// In vi, this message translates to:
  /// **'{name} · {count} giao dịch'**
  String importCategoryDetail(String name, int count);

  /// No description provided for @importIssues.
  ///
  /// In vi, this message translates to:
  /// **'{count} dòng không nhập được'**
  String importIssues(int count);

  /// No description provided for @importIssueLine.
  ///
  /// In vi, this message translates to:
  /// **'Dòng {line}: {reason}'**
  String importIssueLine(int line, String reason);

  /// No description provided for @importDuplicates.
  ///
  /// In vi, this message translates to:
  /// **'{count} giao dịch đã có trong app nên bỏ qua'**
  String importDuplicates(int count);

  /// No description provided for @importButton.
  ///
  /// In vi, this message translates to:
  /// **'Nhập {count} giao dịch'**
  String importButton(int count);

  /// No description provided for @importDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhập {count} giao dịch'**
  String importDone(int count);

  /// No description provided for @importRange.
  ///
  /// In vi, this message translates to:
  /// **'{count} giao dịch, từ {from} đến {to}'**
  String importRange(int count, String from, String to);

  /// No description provided for @events.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get events;

  /// No description provided for @eventAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm sự kiện'**
  String get eventAdd;

  /// No description provided for @eventNew.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện mới'**
  String get eventNew;

  /// No description provided for @eventEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa sự kiện'**
  String get eventEdit;

  /// No description provided for @eventEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự kiện nào'**
  String get eventEmpty;

  /// No description provided for @eventExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Gom các khoản thu chi của một dịp riêng, như chuyến du lịch hay đám cưới, để biết dịp đó tốn bao nhiêu.'**
  String get eventExplanation;

  /// No description provided for @eventRunning.
  ///
  /// In vi, this message translates to:
  /// **'Đang diễn ra'**
  String get eventRunning;

  /// No description provided for @eventFinished.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc'**
  String get eventFinished;

  /// No description provided for @eventLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được sự kiện'**
  String get eventLoadFailed;

  /// No description provided for @eventName.
  ///
  /// In vi, this message translates to:
  /// **'Tên sự kiện'**
  String get eventName;

  /// No description provided for @eventNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Du lịch Đà Nẵng'**
  String get eventNameHint;

  /// No description provided for @eventStart.
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu'**
  String get eventStart;

  /// No description provided for @eventEnd.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc'**
  String get eventEnd;

  /// No description provided for @eventNoEnd.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đặt'**
  String get eventNoEnd;

  /// No description provided for @eventWallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví áp dụng'**
  String get eventWallet;

  /// No description provided for @eventAllWallets.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ví của tôi'**
  String get eventAllWallets;

  /// No description provided for @eventEndBeforeStart.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc phải từ ngày bắt đầu trở đi.'**
  String get eventEndBeforeStart;

  /// No description provided for @eventFromDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ {date}'**
  String eventFromDate(String date);

  /// No description provided for @eventSpent.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi'**
  String get eventSpent;

  /// No description provided for @eventReceived.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu'**
  String get eventReceived;

  /// No description provided for @eventNothingYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch'**
  String get eventNothingYet;

  /// No description provided for @eventNoTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào. Khi thêm giao dịch, chọn sự kiện này trong phần chi tiết, hoặc bật chế độ du lịch để app tự chọn.'**
  String get eventNoTransactions;

  /// No description provided for @eventNone.
  ///
  /// In vi, this message translates to:
  /// **'Không thuộc sự kiện nào'**
  String get eventNone;

  /// No description provided for @eventChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn sự kiện'**
  String get eventChoose;

  /// No description provided for @eventDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá sự kiện'**
  String get eventDeleteTitle;

  /// No description provided for @eventDeleteMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xoá \"{name}\"? Các giao dịch của sự kiện vẫn còn nguyên trong sổ.'**
  String eventDeleteMessage(String name);

  /// No description provided for @travelMode.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ du lịch'**
  String get travelMode;

  /// No description provided for @travelModeHelp.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch mới tự được xếp vào sự kiện này. App tự tắt khi sự kiện kết thúc.'**
  String get travelModeHelp;

  /// No description provided for @travelModeOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật'**
  String get travelModeOn;

  /// No description provided for @moreDetails.
  ///
  /// In vi, this message translates to:
  /// **'Thêm chi tiết'**
  String get moreDetails;

  /// No description provided for @excludeFromReport.
  ///
  /// In vi, this message translates to:
  /// **'Không tính vào báo cáo'**
  String get excludeFromReport;

  /// No description provided for @excludeFromReportHelp.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn trừ vào số dư ví, nhưng không tính vào thu chi, ngân sách và báo cáo.'**
  String get excludeFromReportHelp;

  /// No description provided for @excludedIncomeRow.
  ///
  /// In vi, this message translates to:
  /// **'Thu không tính vào báo cáo'**
  String get excludedIncomeRow;

  /// No description provided for @excludedExpenseRow.
  ///
  /// In vi, this message translates to:
  /// **'Chi không tính vào báo cáo'**
  String get excludedExpenseRow;

  /// No description provided for @transferFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí chuyển tiền'**
  String get transferFee;

  /// No description provided for @transferFeeAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm phí'**
  String get transferFeeAdd;

  /// No description provided for @transferFeeHelp.
  ///
  /// In vi, this message translates to:
  /// **'Phí được ghi thành một khoản chi riêng ở ví nguồn.'**
  String get transferFeeHelp;

  /// No description provided for @transferFeeCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục của phí'**
  String get transferFeeCategory;

  /// No description provided for @transferFeeNote.
  ///
  /// In vi, this message translates to:
  /// **'Phí chuyển tiền'**
  String get transferFeeNote;

  /// No description provided for @suggestedCategory.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý: {name}'**
  String suggestedCategory(String name);

  /// No description provided for @walletTypeCredit.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ tín dụng'**
  String get walletTypeCredit;

  /// No description provided for @walletTypeCreditSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi hạn mức, số nợ và ngày trả'**
  String get walletTypeCreditSubtitle;

  /// No description provided for @creditLimit.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức'**
  String get creditLimit;

  /// No description provided for @creditOwed.
  ///
  /// In vi, this message translates to:
  /// **'Đang nợ'**
  String get creditOwed;

  /// No description provided for @creditOwedAtStart.
  ///
  /// In vi, this message translates to:
  /// **'Số nợ ban đầu'**
  String get creditOwedAtStart;

  /// No description provided for @creditOwedHelp.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số nợ của kỳ sao kê gần nhất. Mỗi khoản chi bằng thẻ làm số nợ tăng lên, chuyển tiền từ ví khác vào thẻ là trả nợ.'**
  String get creditOwedHelp;

  /// No description provided for @creditAvailable.
  ///
  /// In vi, this message translates to:
  /// **'Còn dùng được'**
  String get creditAvailable;

  /// No description provided for @statementDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sao kê'**
  String get statementDay;

  /// No description provided for @paymentDueDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trả nợ'**
  String get paymentDueDay;

  /// No description provided for @dayOfEveryMonth.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day} hằng tháng'**
  String dayOfEveryMonth(int day);

  /// No description provided for @dayOfMonthNote.
  ///
  /// In vi, this message translates to:
  /// **'Tháng không có ngày này thì tính vào ngày cuối tháng.'**
  String get dayOfMonthNote;

  /// No description provided for @creditDueWhen.
  ///
  /// In vi, this message translates to:
  /// **'{days, plural, =0{hôm nay} =1{ngày mai} other{sau {days} ngày}}'**
  String creditDueWhen(int days);

  /// No description provided for @creditDueIn.
  ///
  /// In vi, this message translates to:
  /// **'{days, plural, =0{hạn trả hôm nay} =1{hạn trả ngày mai} other{hạn trả sau {days} ngày}}'**
  String creditDueIn(int days);

  /// No description provided for @creditOwedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đang nợ {amount}'**
  String creditOwedAmount(String amount);

  /// No description provided for @nextDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả tới'**
  String get nextDueDate;

  /// No description provided for @payCredit.
  ///
  /// In vi, this message translates to:
  /// **'Trả nợ thẻ'**
  String get payCredit;

  /// No description provided for @archived.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trữ'**
  String get archived;

  /// No description provided for @archiveWallet.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ ví'**
  String get archiveWallet;

  /// No description provided for @unarchiveWallet.
  ///
  /// In vi, this message translates to:
  /// **'Dùng lại ví'**
  String get unarchiveWallet;

  /// No description provided for @archiveWalletTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ ví {name}?'**
  String archiveWalletTitle(String name);

  /// No description provided for @archiveWalletMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ví sẽ không còn trong danh sách chọn khi ghi giao dịch và không tính vào tổng số dư. Giao dịch cũ vẫn giữ nguyên trong sổ và báo cáo.\n\nGiao dịch định kỳ của ví này sẽ tắt. Khi dùng lại ví, bạn phải tự bật lại chúng.'**
  String get archiveWalletMessage;

  /// No description provided for @archivedWalletNote.
  ///
  /// In vi, this message translates to:
  /// **'Ví này đã lưu trữ nên không ghi thêm giao dịch được.'**
  String get archivedWalletNote;

  /// No description provided for @walletEditHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo biểu tượng bên trái để đổi thứ tự. Tắt công tắc để không tính ví vào tổng.'**
  String get walletEditHint;

  /// No description provided for @walletCategories.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục của ví'**
  String get walletCategories;

  /// No description provided for @walletCategoriesAll.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mọi danh mục'**
  String get walletCategoriesAll;

  /// No description provided for @walletCategoriesOff.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt {count} danh mục'**
  String walletCategoriesOff(int count);

  /// No description provided for @walletCategoriesHelp.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục đã tắt không hiện ra khi ghi giao dịch vào ví này. Giao dịch cũ và báo cáo không thay đổi.'**
  String get walletCategoriesHelp;

  /// No description provided for @turnAllOn.
  ///
  /// In vi, this message translates to:
  /// **'Bật tất cả'**
  String get turnAllOn;

  /// No description provided for @turnAllOff.
  ///
  /// In vi, this message translates to:
  /// **'Tắt tất cả'**
  String get turnAllOff;

  /// No description provided for @categoryWallets.
  ///
  /// In vi, this message translates to:
  /// **'Dùng ở ví nào'**
  String get categoryWallets;

  /// No description provided for @categoryWalletsHelp.
  ///
  /// In vi, this message translates to:
  /// **'Tắt ở ví nào thì danh mục không hiện ra khi ghi giao dịch vào ví đó. Giao dịch cũ và báo cáo không thay đổi.'**
  String get categoryWalletsHelp;

  /// No description provided for @mergeCategory.
  ///
  /// In vi, this message translates to:
  /// **'Gộp vào danh mục khác'**
  String get mergeCategory;

  /// No description provided for @mergeAction.
  ///
  /// In vi, this message translates to:
  /// **'Gộp'**
  String get mergeAction;

  /// No description provided for @mergeCategoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gộp {source} vào {target}?'**
  String mergeCategoryTitle(String source, String target);

  /// No description provided for @mergeMovesTransactions.
  ///
  /// In vi, this message translates to:
  /// **'{count} giao dịch chuyển sang {target}.'**
  String mergeMovesTransactions(int count, String target);

  /// No description provided for @mergeMovesChildren.
  ///
  /// In vi, this message translates to:
  /// **'{count} danh mục con chuyển sang {target}.'**
  String mergeMovesChildren(int count, String target);

  /// No description provided for @mergeMovesBudgets.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngân sách chuyển sang {target}.'**
  String mergeMovesBudgets(int count, String target);

  /// No description provided for @mergeDropsBudgets.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngân sách bị bỏ vì {target} đã có ngân sách trong kỳ đó.'**
  String mergeDropsBudgets(int count, String target);

  /// No description provided for @mergeFinalNote.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục {source} sẽ bị xoá. Không hoàn tác được.'**
  String mergeFinalNote(String source);

  /// No description provided for @noMergeTarget.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh mục cùng loại nào để gộp vào.'**
  String get noMergeTarget;

  /// No description provided for @sortCategories.
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp'**
  String get sortCategories;

  /// No description provided for @sortByName.
  ///
  /// In vi, this message translates to:
  /// **'Theo tên'**
  String get sortByName;

  /// No description provided for @sortByFrequency.
  ///
  /// In vi, this message translates to:
  /// **'Hay dùng nhất'**
  String get sortByFrequency;

  /// No description provided for @transactionCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} giao dịch'**
  String transactionCount(int count);

  /// No description provided for @endOfDayBalance.
  ///
  /// In vi, this message translates to:
  /// **'Số dư cuối ngày'**
  String get endOfDayBalance;

  /// No description provided for @viewMode.
  ///
  /// In vi, this message translates to:
  /// **'Cách hiển thị'**
  String get viewMode;

  /// No description provided for @viewByTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Theo giao dịch'**
  String get viewByTransaction;

  /// No description provided for @viewByCategory.
  ///
  /// In vi, this message translates to:
  /// **'Theo danh mục'**
  String get viewByCategory;

  /// No description provided for @viewCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo lịch'**
  String get viewCalendar;

  /// No description provided for @calendarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch giao dịch'**
  String get calendarTitle;

  /// No description provided for @calendarDayEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch trong ngày này.'**
  String get calendarDayEmpty;

  /// No description provided for @calendarCurrencyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ô ngày chỉ hiện số bằng {currency}. Bấm vào ngày để xem đủ các khoản.'**
  String calendarCurrencyNote(String currency);

  /// No description provided for @advancedSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm nâng cao'**
  String get advancedSearch;

  /// No description provided for @searchResults.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả tìm kiếm'**
  String get searchResults;

  /// No description provided for @searchResetFilters.
  ///
  /// In vi, this message translates to:
  /// **'Xoá điều kiện'**
  String get searchResetFilters;

  /// No description provided for @allCategoriesOption.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả danh mục'**
  String get allCategoriesOption;

  /// No description provided for @amountFrom.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền từ'**
  String get amountFrom;

  /// No description provided for @amountTo.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đến'**
  String get amountTo;

  /// No description provided for @anyDate.
  ///
  /// In vi, this message translates to:
  /// **'Bất kỳ'**
  String get anyDate;

  /// No description provided for @amountRangeInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền từ phải nhỏ hơn hoặc bằng số tiền đến.'**
  String get amountRangeInvalid;

  /// No description provided for @searchNothingFound.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào khớp. Thử bỏ bớt điều kiện.'**
  String get searchNothingFound;

  /// No description provided for @searchTotalsNote.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vào và tiền ra không gồm chuyển ví, điều chỉnh số dư và khoản không tính vào báo cáo.'**
  String get searchTotalsNote;

  /// No description provided for @duplicateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép giao dịch'**
  String get duplicateTitle;

  /// No description provided for @duplicateNotCopied.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đính kèm và hạn trả không được sao chép.'**
  String get duplicateNotCopied;

  /// No description provided for @duplicateEditFirst.
  ///
  /// In vi, this message translates to:
  /// **'Sửa trước khi lưu'**
  String get duplicateEditFirst;

  /// No description provided for @duplicateDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép giao dịch'**
  String get duplicateDone;

  /// No description provided for @duplicateDoneOn.
  ///
  /// In vi, this message translates to:
  /// **'Khoản mới được ghi vào {date}.'**
  String duplicateDoneOn(String date);

  /// No description provided for @viewAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get viewAction;

  /// No description provided for @previousDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trước'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sau'**
  String get nextDay;

  /// No description provided for @photos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh'**
  String get photos;

  /// No description provided for @photosHelp.
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn, biên lai... tối đa {max} ảnh.'**
  String photosHelp(int max);

  /// No description provided for @addPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get addPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ ảnh'**
  String get removePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get takePhoto;

  /// No description provided for @chooseFromLibrary.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get chooseFromLibrary;

  /// No description provided for @photoOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được máy ảnh hoặc thư viện ảnh. Kiểm tra quyền của app trong cài đặt máy.'**
  String get photoOpenFailed;

  /// No description provided for @photoUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh này không dùng được. Hãy chọn ảnh JPG, PNG hoặc WebP nhẹ hơn {size} MB.'**
  String photoUnsupported(int size);

  /// No description provided for @photoLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ảnh'**
  String get photoLoadFailed;

  /// No description provided for @photoCounter.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {index}/{total}'**
  String photoCounter(int index, int total);

  /// No description provided for @budgetScopeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách áp dụng cho'**
  String get budgetScopeTitle;

  /// No description provided for @budgetScopeTotalHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mọi khoản chi trong kỳ'**
  String get budgetScopeTotalHelp;

  /// No description provided for @budgetScopeCategoriesHelp.
  ///
  /// In vi, this message translates to:
  /// **'Một hoặc nhiều danh mục dùng chung một hạn mức'**
  String get budgetScopeCategoriesHelp;

  /// No description provided for @remainingCategories.
  ///
  /// In vi, this message translates to:
  /// **'Các danh mục còn lại'**
  String get remainingCategories;

  /// No description provided for @budgetScopeRemainingHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mọi khoản chi ở danh mục chưa có ngân sách riêng trong cùng kỳ'**
  String get budgetScopeRemainingHelp;

  /// No description provided for @doneWithCount.
  ///
  /// In vi, this message translates to:
  /// **'Xong ({count})'**
  String doneWithCount(int count);

  /// No description provided for @includedInParent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gồm trong {parent}'**
  String includedInParent(String parent);

  /// No description provided for @duplicateBudgetMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã có ngân sách \"{name}\" cho kỳ {range}. Hãy sửa ngân sách đó hoặc chọn danh mục, kỳ khác.'**
  String duplicateBudgetMessage(String name, String range);

  /// No description provided for @namesAndMore.
  ///
  /// In vi, this message translates to:
  /// **'{names} và {count} danh mục khác'**
  String namesAndMore(String names, int count);

  /// No description provided for @finishedBudgets.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách đã kết thúc'**
  String get finishedBudgets;

  /// No description provided for @noFinishedBudgets.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ngân sách nào kết thúc. Ngân sách hết kỳ sẽ nằm ở đây để xem lại.'**
  String get noFinishedBudgets;

  /// No description provided for @firstDayOfMonthLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu tháng'**
  String get firstDayOfMonthLabel;

  /// No description provided for @firstDayOfMonthHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày nhận lương để \"tháng này\" tính từ ngày đó tới trước ngày đó của tháng sau. Áp dụng cho tổng quan, sổ giao dịch, báo cáo và ngân sách tạo mới trên máy này. Ngân sách đã có giữ nguyên kỳ.'**
  String get firstDayOfMonthHelp;

  /// No description provided for @averageOfPreviousMonths.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình {count} tháng trước'**
  String averageOfPreviousMonths(int count);

  /// No description provided for @averageOfPreviousMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get averageOfPreviousMonth;

  /// No description provided for @byMemberTitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo người ghi'**
  String get byMemberTitle;

  /// No description provided for @byMemberMe.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get byMemberMe;

  /// No description provided for @bills.
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn'**
  String get bills;

  /// No description provided for @billAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm hoá đơn'**
  String get billAdd;

  /// No description provided for @billEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hoá đơn'**
  String get billEdit;

  /// No description provided for @billEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hoá đơn'**
  String get billEmpty;

  /// No description provided for @billExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Điện, nước, internet, học phí... Tới hạn app sẽ nhắc, và chỉ ghi vào sổ khi bạn bấm Trả.'**
  String get billExplanation;

  /// No description provided for @billOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get billOverdue;

  /// No description provided for @billDueSoon.
  ///
  /// In vi, this message translates to:
  /// **'Đến hạn trong 7 ngày'**
  String get billDueSoon;

  /// No description provided for @billLater.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get billLater;

  /// No description provided for @billFinished.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết thúc'**
  String get billFinished;

  /// No description provided for @billPay.
  ///
  /// In vi, this message translates to:
  /// **'Trả'**
  String get billPay;

  /// No description provided for @billSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua kỳ này'**
  String get billSkip;

  /// No description provided for @billSkipTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua kỳ {date}?'**
  String billSkipTitle(String date);

  /// No description provided for @billSkipMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn chuyển sang kỳ sau và không ghi khoản chi nào.'**
  String get billSkipMessage;

  /// No description provided for @billFinish.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc hoá đơn'**
  String get billFinish;

  /// No description provided for @billResume.
  ///
  /// In vi, this message translates to:
  /// **'Dùng lại hoá đơn'**
  String get billResume;

  /// No description provided for @billDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá hoá đơn?'**
  String get billDeleteTitle;

  /// No description provided for @billDeleteMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xoá \"{name}\"? Các khoản đã trả vẫn còn trong sổ.'**
  String billDeleteMessage(String name);

  /// No description provided for @billDueOn.
  ///
  /// In vi, this message translates to:
  /// **'Hạn {date}, {when}'**
  String billDueOn(String date, String when);

  /// No description provided for @billOverdueDays.
  ///
  /// In vi, this message translates to:
  /// **'quá hạn {days} ngày'**
  String billOverdueDays(int days);

  /// No description provided for @billLastPaid.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ gần nhất đã xong: {date}'**
  String billLastPaid(String date);

  /// No description provided for @billFirstDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả đầu tiên'**
  String get billFirstDue;

  /// No description provided for @billsToPay.
  ///
  /// In vi, this message translates to:
  /// **'{count} hoá đơn cần trả'**
  String billsToPay(int count);

  /// No description provided for @billSummary.
  ///
  /// In vi, this message translates to:
  /// **'{frequency}{anchor}, nhắc trả {amount} ({category}) từ ví {wallet}. Số tiền sửa được mỗi lần trả.'**
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  );

  /// No description provided for @billActionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thực hiện được: {message}'**
  String billActionFailed(String message);

  /// No description provided for @exportFile.
  ///
  /// In vi, this message translates to:
  /// **'Xuất ra file CSV/Excel'**
  String get exportFile;

  /// No description provided for @exportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xuất giao dịch'**
  String get exportTitle;

  /// No description provided for @exportRange.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng thời gian'**
  String get exportRange;

  /// No description provided for @exportAllTime.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ'**
  String get exportAllTime;

  /// No description provided for @exportLastMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get exportLastMonth;

  /// No description provided for @exportThisYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm nay'**
  String get exportThisYear;

  /// No description provided for @exportCustomRange.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn'**
  String get exportCustomRange;

  /// No description provided for @exportType.
  ///
  /// In vi, this message translates to:
  /// **'Loại giao dịch'**
  String get exportType;

  /// No description provided for @exportAllTypes.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get exportAllTypes;

  /// No description provided for @exportFormat.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng'**
  String get exportFormat;

  /// No description provided for @exportExcel.
  ///
  /// In vi, this message translates to:
  /// **'Excel (.xlsx)'**
  String get exportExcel;

  /// No description provided for @exportCsvFormat.
  ///
  /// In vi, this message translates to:
  /// **'CSV (.csv)'**
  String get exportCsvFormat;

  /// No description provided for @exportCount.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ xuất {count} giao dịch.'**
  String exportCount(int count);

  /// No description provided for @exportNothing.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch nào khớp với lựa chọn này.'**
  String get exportNothing;

  /// No description provided for @exportTypeNote.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển ví và điều chỉnh số dư chỉ có khi chọn \"Tất cả\".'**
  String get exportTypeNote;

  /// No description provided for @exportOfflineNote.
  ///
  /// In vi, this message translates to:
  /// **'Đang không có mạng, file chỉ gồm dữ liệu đã có trong máy.'**
  String get exportOfflineNote;

  /// No description provided for @exportAction.
  ///
  /// In vi, this message translates to:
  /// **'Xuất file'**
  String get exportAction;

  /// No description provided for @exportFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xuất được file: {message}'**
  String exportFailed(String message);

  /// No description provided for @widgetAdd.
  ///
  /// In vi, this message translates to:
  /// **'Ghi giao dịch'**
  String get widgetAdd;

  /// No description provided for @agree.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get agree;

  /// No description provided for @send.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get send;

  /// No description provided for @skip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get skip;

  /// No description provided for @viewPlans.
  ///
  /// In vi, this message translates to:
  /// **'Xem các gói'**
  String get viewPlans;

  /// No description provided for @aiUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng này chưa dùng được. Kiểm tra mạng rồi thử lại sau.'**
  String get aiUnavailable;

  /// No description provided for @aiNeedsPremium.
  ///
  /// In vi, this message translates to:
  /// **'Quét hoá đơn và trợ lý AI cần gói Premium.'**
  String get aiNeedsPremium;

  /// No description provided for @aiConsentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi dữ liệu cho dịch vụ AI'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentBody.
  ///
  /// In vi, this message translates to:
  /// **'Để dùng chức năng này, app gửi ảnh hoá đơn bạn quét, câu hỏi của bạn và những số liệu trong sổ liên quan tới câu hỏi (số tiền, danh mục, ghi chú, tên ví, tên người vay nợ) tới dịch vụ AI Claude của công ty Anthropic ở Mỹ.\n\nMáy chủ của app không lưu cuộc trò chuyện. Anthropic có thể giữ dữ liệu tới 30 ngày.\n\nBạn tắt được bất cứ lúc nào ở Cài đặt.'**
  String get aiConsentBody;

  /// No description provided for @aiConsentSetting.
  ///
  /// In vi, this message translates to:
  /// **'Gửi dữ liệu cho AI'**
  String get aiConsentSetting;

  /// No description provided for @aiConsentOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang cho phép'**
  String get aiConsentOn;

  /// No description provided for @aiConsentOff.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cho phép'**
  String get aiConsentOff;

  /// No description provided for @aiConsentRevoke.
  ///
  /// In vi, this message translates to:
  /// **'Tắt thì không quét hoá đơn và hỏi trợ lý được nữa, tới khi bạn đồng ý lại.'**
  String get aiConsentRevoke;

  /// No description provided for @turnOff.
  ///
  /// In vi, this message translates to:
  /// **'Tắt'**
  String get turnOff;

  /// No description provided for @scanReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Quét hoá đơn'**
  String get scanReceipt;

  /// No description provided for @readingReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Đang đọc hoá đơn...'**
  String get readingReceipt;

  /// No description provided for @receiptNoAmount.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc rõ số tiền trên hoá đơn. Bạn nhập giúp số tiền nhé.'**
  String get receiptNoAmount;

  /// No description provided for @receiptCurrencyMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Hoá đơn tính bằng {currency} nhưng bạn không có ví {currency}. Số gốc nằm ở ghi chú, bạn nhập số đã quy đổi nhé.'**
  String receiptCurrencyMismatch(String currency);

  /// No description provided for @assistant.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý AI'**
  String get assistant;

  /// No description provided for @assistantIntro.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi về thu chi của bạn bằng câu bình thường. Trợ lý chỉ xem sổ, không thêm hay sửa gì.'**
  String get assistantIntro;

  /// No description provided for @assistantSampleTop.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này tôi chi nhiều nhất vào việc gì?'**
  String get assistantSampleTop;

  /// No description provided for @assistantSampleCompare.
  ///
  /// In vi, this message translates to:
  /// **'So với tháng trước tôi chi nhiều hơn ở đâu?'**
  String get assistantSampleCompare;

  /// No description provided for @assistantSampleBudget.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách nào sắp hết?'**
  String get assistantSampleBudget;

  /// No description provided for @assistantHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập câu hỏi'**
  String get assistantHint;

  /// No description provided for @assistantThinking.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem sổ...'**
  String get assistantThinking;

  /// No description provided for @assistantDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'AI có thể trả lời sai, hãy kiểm tra lại số quan trọng.'**
  String get assistantDisclaimer;

  /// No description provided for @questionsLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} câu hôm nay.'**
  String questionsLeft(int count);

  /// No description provided for @bankInbox.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch từ ngân hàng'**
  String get bankInbox;

  /// No description provided for @bankItemsWaiting.
  ///
  /// In vi, this message translates to:
  /// **'{count} khoản ngân hàng báo chưa ghi vào sổ'**
  String bankItemsWaiting(int count);

  /// No description provided for @bankInboxEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có khoản nào chờ ghi. Khi ngân hàng báo tiền vào hoặc ra, khoản đó hiện ở đây để bạn xác nhận.'**
  String get bankInboxEmpty;

  /// No description provided for @bankRecord.
  ///
  /// In vi, this message translates to:
  /// **'Ghi vào sổ'**
  String get bankRecord;

  /// No description provided for @bankMaybeRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Sổ đã có một khoản cùng số tiền trong ngày này.'**
  String get bankMaybeRecorded;

  /// No description provided for @bankNeedsVndWallet.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần có một ví VND chưa liên kết.'**
  String get bankNeedsVndWallet;

  /// No description provided for @bankReadTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đọc thông báo ngân hàng'**
  String get bankReadTitle;

  /// No description provided for @bankReadSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý ngay trên máy này'**
  String get bankReadSubtitle;

  /// No description provided for @bankReadDisclosure.
  ///
  /// In vi, this message translates to:
  /// **'App sẽ đọc thông báo của các app ngân hàng và ví điện tử để tìm khoản tiền vào, tiền ra, kể cả khi app đang đóng.\n\nThông báo chỉ nằm trên máy này, không gửi lên máy chủ. App không giữ thông báo có mã OTP và không đọc thông báo của app khác.\n\nỞ màn hình tiếp theo, hãy bật app này trong danh sách của Android.'**
  String get bankReadDisclosure;

  /// No description provided for @bankReadOffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngừng đọc thông báo'**
  String get bankReadOffTitle;

  /// No description provided for @bankReadOffBody.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản chưa ghi lấy từ thông báo sẽ bị xoá. Giao dịch đã ghi vào sổ vẫn còn nguyên.'**
  String get bankReadOffBody;

  /// No description provided for @bankLinks.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết ngân hàng'**
  String get bankLinks;

  /// No description provided for @bankLinksSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận giao dịch tự động qua SePay'**
  String get bankLinksSubtitle;

  /// No description provided for @bankLinkIntro.
  ///
  /// In vi, this message translates to:
  /// **'SePay là dịch vụ theo dõi biến động số dư, bạn tự mở tài khoản và nối ngân hàng ở đó. App không hỏi và không biết mật khẩu ngân hàng của bạn.'**
  String get bankLinkIntro;

  /// No description provided for @bankLinkAdd.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết một ví'**
  String get bankLinkAdd;

  /// No description provided for @bankLinkPickWallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví của tài khoản ngân hàng'**
  String get bankLinkPickWallet;

  /// No description provided for @bankLinkWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận được giao dịch nào'**
  String get bankLinkWaiting;

  /// No description provided for @bankLinkLast.
  ///
  /// In vi, this message translates to:
  /// **'Nhận gần nhất: {date}'**
  String bankLinkLast(String date);

  /// No description provided for @bankLinkNewKey.
  ///
  /// In vi, this message translates to:
  /// **'Tạo khoá mới'**
  String get bankLinkNewKey;

  /// No description provided for @bankLinkNewKeyConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Khoá cũ sẽ hết hiệu lực. Bạn phải dán khoá mới vào SePay thì giao dịch mới tiếp tục về.'**
  String get bankLinkNewKeyConfirm;

  /// No description provided for @bankLinkRemove.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ liên kết'**
  String get bankLinkRemove;

  /// No description provided for @bankLinkRemoveConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản chưa ghi của ví này sẽ bị xoá. Giao dịch đã ghi vào sổ vẫn còn nguyên.'**
  String get bankLinkRemoveConfirm;

  /// No description provided for @bankLinkStep1.
  ///
  /// In vi, this message translates to:
  /// **'Mở tài khoản ở sepay.vn rồi thêm tài khoản ngân hàng của bạn.'**
  String get bankLinkStep1;

  /// No description provided for @bankLinkStep2.
  ///
  /// In vi, this message translates to:
  /// **'Vào mục WebHooks, bấm Thêm webhook, chọn sự kiện \"Có tiền vào\" và \"Có tiền ra\".'**
  String get bankLinkStep2;

  /// No description provided for @bankLinkStep3.
  ///
  /// In vi, this message translates to:
  /// **'Dán địa chỉ bên dưới vào ô gọi tới URL.'**
  String get bankLinkStep3;

  /// No description provided for @bankLinkStep4.
  ///
  /// In vi, this message translates to:
  /// **'Chọn kiểu chứng thực API Key rồi dán khoá bên dưới.'**
  String get bankLinkStep4;

  /// No description provided for @bankLinkUrl.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ nhận'**
  String get bankLinkUrl;

  /// No description provided for @bankLinkKey.
  ///
  /// In vi, this message translates to:
  /// **'Khoá'**
  String get bankLinkKey;

  /// No description provided for @bankLinkKeyOnce.
  ///
  /// In vi, this message translates to:
  /// **'Khoá chỉ hiện một lần. Ai có khoá này gửi được giao dịch giả vào danh sách chờ của bạn, nên đừng chia sẻ.'**
  String get bankLinkKeyOnce;

  /// No description provided for @bankNeedsWallet.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần có một ví VND để ghi khoản này.'**
  String get bankNeedsWallet;

  /// No description provided for @errorUnexpected.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.'**
  String get errorUnexpected;

  /// No description provided for @errorTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối tới máy chủ quá lâu. Kiểm tra mạng rồi thử lại.'**
  String get errorTimeout;

  /// No description provided for @errorOffline.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được tới máy chủ. Kiểm tra mạng rồi thử lại.'**
  String get errorOffline;

  /// No description provided for @errorCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đã bị huỷ.'**
  String get errorCancelled;

  /// No description provided for @errorInsecure.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối tới máy chủ không an toàn.'**
  String get errorInsecure;

  /// No description provided for @errorDeviceLimit.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã dùng hết số thiết bị của gói.'**
  String get errorDeviceLimit;

  /// No description provided for @errorBadRequest.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu gửi lên không hợp lệ.'**
  String get errorBadRequest;

  /// No description provided for @errorSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'**
  String get errorSessionExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền thực hiện thao tác này.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy dữ liệu.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã tồn tại.'**
  String get errorConflict;

  /// No description provided for @errorServer.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.'**
  String get errorServer;

  /// No description provided for @typeDebt.
  ///
  /// In vi, this message translates to:
  /// **'Vay/Nợ'**
  String get typeDebt;

  /// No description provided for @typeTransferOut.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển đi'**
  String get typeTransferOut;

  /// No description provided for @typeTransferIn.
  ///
  /// In vi, this message translates to:
  /// **'Nhận về'**
  String get typeTransferIn;

  /// No description provided for @transferInTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận tiền'**
  String get transferInTitle;

  /// No description provided for @transferTo.
  ///
  /// In vi, this message translates to:
  /// **'Đến {wallet}'**
  String transferTo(String wallet);

  /// No description provided for @transferFrom.
  ///
  /// In vi, this message translates to:
  /// **'Từ {wallet}'**
  String transferFrom(String wallet);

  /// No description provided for @periodFuture.
  ///
  /// In vi, this message translates to:
  /// **'Tương lai'**
  String get periodFuture;

  /// No description provided for @periodThisQuarter.
  ///
  /// In vi, this message translates to:
  /// **'Quý này'**
  String get periodThisQuarter;

  /// No description provided for @periodLastQuarter.
  ///
  /// In vi, this message translates to:
  /// **'Quý trước'**
  String get periodLastQuarter;

  /// No description provided for @periodLastYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm trước'**
  String get periodLastYear;

  /// No description provided for @modeDay.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngày'**
  String get modeDay;

  /// No description provided for @modeWeek.
  ///
  /// In vi, this message translates to:
  /// **'Theo tuần'**
  String get modeWeek;

  /// No description provided for @modeMonth.
  ///
  /// In vi, this message translates to:
  /// **'Theo tháng'**
  String get modeMonth;

  /// No description provided for @modeQuarter.
  ///
  /// In vi, this message translates to:
  /// **'Theo quý'**
  String get modeQuarter;

  /// No description provided for @modeYear.
  ///
  /// In vi, this message translates to:
  /// **'Theo năm'**
  String get modeYear;

  /// No description provided for @modeCustom.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng thời gian tuỳ chọn'**
  String get modeCustom;

  /// No description provided for @periodAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get periodAll;

  /// No description provided for @freqDaily.
  ///
  /// In vi, this message translates to:
  /// **'Hàng ngày'**
  String get freqDaily;

  /// No description provided for @freqWeekly.
  ///
  /// In vi, this message translates to:
  /// **'Hàng tuần'**
  String get freqWeekly;

  /// No description provided for @freqBiweekly.
  ///
  /// In vi, this message translates to:
  /// **'Hai tuần một lần'**
  String get freqBiweekly;

  /// No description provided for @freqMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Hàng tháng'**
  String get freqMonthly;

  /// No description provided for @freqQuarterly.
  ///
  /// In vi, this message translates to:
  /// **'Hàng quý'**
  String get freqQuarterly;

  /// No description provided for @freqYearly.
  ///
  /// In vi, this message translates to:
  /// **'Hàng năm'**
  String get freqYearly;

  /// No description provided for @reminderTypeGoal.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu'**
  String get reminderTypeGoal;

  /// No description provided for @unknownDevice.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị không rõ tên'**
  String get unknownDevice;

  /// No description provided for @daysAgo.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày trước'**
  String daysAgo(int count);

  /// No description provided for @monthsAgo.
  ///
  /// In vi, this message translates to:
  /// **'{count} tháng trước'**
  String monthsAgo(int count);

  /// No description provided for @walletTypeBankLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản ngân hàng'**
  String get walletTypeBankLabel;

  /// No description provided for @walletTypeSavingsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ví tiết kiệm'**
  String get walletTypeSavingsLabel;

  /// No description provided for @allWalletsScope.
  ///
  /// In vi, this message translates to:
  /// **'Mọi ví'**
  String get allWalletsScope;

  /// No description provided for @transactionsLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được giao dịch'**
  String get transactionsLoadFailed;

  /// No description provided for @notificationChannel.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notificationChannel;

  /// No description provided for @notificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notificationsTitle;

  /// No description provided for @noNotificationsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get noNotificationsYet;

  /// No description provided for @notificationsExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở, hoá đơn, ngân sách và thay đổi ở ví dùng chung sẽ hiện ở đây.'**
  String get notificationsExplanation;

  /// No description provided for @couldNotLoadNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được thông báo'**
  String get couldNotLoadNotifications;

  /// No description provided for @unreadLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get unreadLabel;

  /// No description provided for @csvType.
  ///
  /// In vi, this message translates to:
  /// **'Loại giao dịch'**
  String get csvType;

  /// No description provided for @csvCurrency.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị tiền'**
  String get csvCurrency;

  /// No description provided for @importBadDate.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được ngày'**
  String get importBadDate;

  /// No description provided for @importBadAmount.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được số tiền'**
  String get importBadAmount;

  /// No description provided for @importZeroAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền bằng 0'**
  String get importZeroAmount;

  /// No description provided for @importAmountTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền quá lớn'**
  String get importAmountTooLarge;

  /// No description provided for @importEmptyFile.
  ///
  /// In vi, this message translates to:
  /// **'File trống.'**
  String get importEmptyFile;

  /// No description provided for @importFileTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'File quá lớn (tối đa 10 MB). Hãy tách thành nhiều file.'**
  String get importFileTooLarge;

  /// No description provided for @importNoData.
  ///
  /// In vi, this message translates to:
  /// **'File không có dữ liệu.'**
  String get importNoData;

  /// No description provided for @importBadEncoding.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được chữ trong file. Hãy lưu lại thành .xlsx hoặc \"CSV UTF-8\".'**
  String get importBadEncoding;

  /// No description provided for @importOldExcel.
  ///
  /// In vi, this message translates to:
  /// **'File Excel đời cũ (.xls) hoặc có đặt mật khẩu thì chưa đọc được. Hãy mở bằng Excel rồi lưu lại thành .xlsx hoặc .csv.'**
  String get importOldExcel;

  /// No description provided for @importBadExcel.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được file Excel này. Hãy mở bằng Excel rồi lưu lại.'**
  String get importBadExcel;

  /// No description provided for @importExcelTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'File Excel quá lớn. Hãy tách thành nhiều file.'**
  String get importExcelTooLarge;

  /// No description provided for @importExcelNoData.
  ///
  /// In vi, this message translates to:
  /// **'File Excel không có dữ liệu.'**
  String get importExcelNoData;

  /// No description provided for @importColumn.
  ///
  /// In vi, this message translates to:
  /// **'Cột {number}'**
  String importColumn(int number);

  /// No description provided for @uncategorized.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân loại'**
  String get uncategorized;

  /// No description provided for @importBalanceNote.
  ///
  /// In vi, this message translates to:
  /// **'Bù số dư khi nhập từ file'**
  String get importBalanceNote;

  /// No description provided for @importWrongCurrency.
  ///
  /// In vi, this message translates to:
  /// **'Tiền {from} không nhập được vào ví {to}'**
  String importWrongCurrency(String from, String to);

  /// No description provided for @categoryInUse.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục đang được dùng nên không xoá được. Bạn có thể ẩn danh mục này thay vì xoá.'**
  String get categoryInUse;

  /// No description provided for @categoryPendingSync.
  ///
  /// In vi, this message translates to:
  /// **'Còn giao dịch của danh mục này chưa gửi lên được. Hãy kiểm tra mạng rồi thử lại.'**
  String get categoryPendingSync;

  /// No description provided for @googleNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập Google chưa được cấu hình trên nền tảng web.'**
  String get googleNotConfigured;

  /// No description provided for @googleNoToken.
  ///
  /// In vi, this message translates to:
  /// **'Google không trả về idToken — không xác thực được với server.'**
  String get googleNoToken;

  /// No description provided for @reminderNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nhắc nhở.'**
  String get reminderNotFound;

  /// No description provided for @recurringNeedsWallet.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn ví cho giao dịch định kỳ.'**
  String get recurringNeedsWallet;

  /// No description provided for @recurringNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy giao dịch định kỳ.'**
  String get recurringNotFound;

  /// No description provided for @walletNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ví trên máy này.'**
  String get walletNotFound;

  /// No description provided for @budgetNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy ngân sách trên máy này.'**
  String get budgetNotFound;

  /// No description provided for @perkWallets.
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get perkWallets;

  /// No description provided for @perkDevices.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị'**
  String get perkDevices;

  /// No description provided for @perkCategories.
  ///
  /// In vi, this message translates to:
  /// **'Tự tạo danh mục chi'**
  String get perkCategories;

  /// No description provided for @perkAi.
  ///
  /// In vi, this message translates to:
  /// **'Quét hoá đơn và trợ lý AI'**
  String get perkAi;

  /// No description provided for @upgradeToPremium.
  ///
  /// In vi, this message translates to:
  /// **'Nâng cấp Premium'**
  String get upgradeToPremium;

  /// No description provided for @premiumPlan.
  ///
  /// In vi, this message translates to:
  /// **'Gói Premium'**
  String get premiumPlan;

  /// No description provided for @purchaseFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mua được gói. Bạn chưa bị trừ tiền thì hãy thử lại.'**
  String get purchaseFailed;

  /// No description provided for @purchasePending.
  ///
  /// In vi, this message translates to:
  /// **'Google Play đang chờ thanh toán. Gói sẽ tự mở khi thanh toán xong.'**
  String get purchasePending;

  /// No description provided for @purchaseNotConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ. Nếu bạn đã trả tiền, gói sẽ tự mở khi có mạng lại.'**
  String get purchaseNotConfirmed;

  /// No description provided for @noPurchaseToRestore.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy gói nào đã mua bằng tài khoản Google này.'**
  String get noPurchaseToRestore;

  /// No description provided for @subscribePlan.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get subscribePlan;

  /// No description provided for @pricePerMonth.
  ///
  /// In vi, this message translates to:
  /// **'{price} mỗi tháng'**
  String pricePerMonth(String price);

  /// No description provided for @pricePerYear.
  ///
  /// In vi, this message translates to:
  /// **'{price} mỗi năm'**
  String pricePerYear(String price);

  /// No description provided for @planAutoRenews.
  ///
  /// In vi, this message translates to:
  /// **'Gói tự gia hạn qua Google Play tới khi bạn huỷ. Bạn huỷ lúc nào cũng được trong Google Play.'**
  String get planAutoRenews;

  /// No description provided for @restorePurchase.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục gói đã mua'**
  String get restorePurchase;

  /// No description provided for @manageInGooglePlay.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý gói trong Google Play'**
  String get manageInGooglePlay;

  /// No description provided for @changePlan.
  ///
  /// In vi, this message translates to:
  /// **'Đổi gói'**
  String get changePlan;

  /// No description provided for @changePlanNote.
  ///
  /// In vi, this message translates to:
  /// **'Google Play thu tiền gói mới ngay và cộng phần còn lại của gói đang dùng vào hạn dùng. Gói đang dùng sẽ không gia hạn nữa.'**
  String get changePlanNote;

  /// No description provided for @planOnOtherGoogleAccount.
  ///
  /// In vi, this message translates to:
  /// **'Gói đang dùng không nằm trong tài khoản Google này. Hãy chuyển sang tài khoản Google đã mua gói rồi thử lại.'**
  String get planOnOtherGoogleAccount;

  /// No description provided for @deleteAccountKeepsPlan.
  ///
  /// In vi, this message translates to:
  /// **'Xoá tài khoản không huỷ gói trên Google Play. Hãy huỷ gói ở đó trước để không bị thu tiền tiếp.'**
  String get deleteAccountKeepsPlan;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bg',
    'ca',
    'cs',
    'de',
    'el',
    'en',
    'es',
    'fr',
    'he',
    'hu',
    'id',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sr',
    'sv',
    'th',
    'tr',
    'uk',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bg':
      return AppLocalizationsBg();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'he':
      return AppLocalizationsHe();
    case 'hu':
      return AppLocalizationsHu();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sr':
      return AppLocalizationsSr();
    case 'sv':
      return AppLocalizationsSv();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
