// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'مرحبًا بعودتك';

  @override
  String get loginCreateAccount => 'إنشاء حساب جديد';

  @override
  String get loginSubtitleLogin => 'تسجيل الدخول لإدارة أموالك';

  @override
  String get loginSubtitleRegister => 'إنشاء حساب للبدء';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get pleaseEnterFullName => 'يُرجى إدخال الاسم الكامل';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get pleaseEnterEmail => 'يُرجى إدخال البريد الإلكتروني';

  @override
  String get pleaseEnterValidEmail => 'يُرجى إدخال بريد إلكتروني صالح';

  @override
  String get password => 'كلمة المرور';

  @override
  String get pleaseEnterPassword => 'يُرجى إدخال كلمة المرور';

  @override
  String get passwordTooShort => 'يجب ألا تقل كلمة المرور عن 6 أحرف';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get or => 'أو';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get noAccountYetRegister => 'ليس لديك حساب؟ إنشاء حساب';

  @override
  String get alreadyHaveAccountLogin => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get language => 'اللغة';

  @override
  String get chooseLanguage => 'اختيار اللغة';

  @override
  String get chooseWallet => 'اختيار محفظة';

  @override
  String get noWalletsYetCreateOne =>
      'لا توجد محافظ بعد. يجب إنشاء محفظة أولًا!';

  @override
  String get note => 'ملاحظة';

  @override
  String get enterNote => 'إدخال ملاحظة';

  @override
  String get chooseCategory => 'اختيار فئة';

  @override
  String get tabExpense => 'مصروف';

  @override
  String get tabIncome => 'دخل';

  @override
  String get tabDebt => 'دين';

  @override
  String get otherGroup => 'أخرى';

  @override
  String get noCategoriesForThisType => 'لا توجد فئات لهذا النوع بعد';

  @override
  String noCategoriesMatching(String keyword) {
    return 'لا توجد فئات مطابقة لـ \"$keyword\"';
  }

  @override
  String get search => 'بحث';

  @override
  String get account => 'الحساب';

  @override
  String get reload => 'إعادة التحميل';

  @override
  String get manageAccount => 'إدارة الحساب';

  @override
  String get savingsGoals => 'أهداف الادخار';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get loggedInDevices => 'الأجهزة المسجَّل دخولها';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get theme => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get support => 'الدعم';

  @override
  String get aboutUs => 'حول التطبيق';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String appVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get defaultUserName => 'مستخدم';

  @override
  String get freeAccountUpgrade => 'حساب مجاني';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · حتى $until';
  }

  @override
  String get myWallets => 'محافظي';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محفظة',
      many: '$count محفظة',
      few: '$count محافظ',
      two: 'محفظتان',
      one: 'محفظة واحدة',
      zero: 'لا محافظ',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'معلومات الحساب';

  @override
  String fullNameValue(String name) {
    return 'الاسم الكامل: $name';
  }

  @override
  String emailValue(String email) {
    return 'البريد الإلكتروني: $email';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPasswordMinLength => 'كلمة المرور الجديدة (6 أحرف على الأقل)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'بعد التغيير، يمكنك اختيار تسجيل الخروج من الأجهزة الأخرى.';

  @override
  String get logoutAllDevicesTitle => 'تسجيل الخروج من الأجهزة الأخرى؟';

  @override
  String get logoutAllDevicesQuestion =>
      'هل تود تسجيل الخروج من جميع الأجهزة الأخرى المسجَّل دخولها حاليًا؟';

  @override
  String get keepAllDevicesLoggedIn => 'لا، الإبقاء عليها';

  @override
  String get logoutAllDevicesConfirm => 'تسجيل خروج الكل';

  @override
  String get cancel => 'إلغاء';

  @override
  String get change => 'تغيير';

  @override
  String get logoutConfirmMessage => 'تسجيل الخروج من هذا الجهاز؟';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get pleaseConfirmPassword => 'يُرجى تأكيد كلمة المرور';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navTransactions => 'المعاملات';

  @override
  String get navBudget => 'الميزانية';

  @override
  String get navTransactionSingular => 'معاملة';

  @override
  String get transfer => 'تحويل';

  @override
  String get recurringShort => 'متكررة';

  @override
  String get addNew => 'إضافة';

  @override
  String get couldNotLoadOverview => 'تعذر تحميل بيانات النظرة العامة';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get totalBalance => 'إجمالي الرصيد';

  @override
  String totalBalanceExcluding(int count) {
    return 'إجمالي الرصيد (باستثناء المحافظ المخفية: $count)';
  }

  @override
  String get totalBalanceHelpText => 'هذا هو إجمالي رصيد جميع محافظك.';

  @override
  String viewAllCount(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get noWalletsYet => 'لا توجد محافظ بعد';

  @override
  String get notEnoughDataThisMonth => 'لا توجد بيانات كافية لتحليل هذا الشهر';

  @override
  String get totalExpense => 'إجمالي المصروفات';

  @override
  String totalSpentValue(String amount) {
    return 'إجمالي الإنفاق: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'الشهر $month/$year';
  }

  @override
  String get average => 'المتوسط';

  @override
  String perDayValue(String amount) {
    return '$amount/يوم';
  }

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get noPreviousMonthToCompare => 'لا يوجد شهر سابق للمقارنة';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% مقارنة بالشهر الماضي';
  }

  @override
  String get spendingInsight => 'تحليلات هذا الشهر';

  @override
  String get previousPeriod => 'الفترة السابقة';

  @override
  String get nextPeriod => 'الفترة التالية';

  @override
  String get choosePeriod => 'اختيار الفترة';

  @override
  String get spendingInsightHelpText =>
      'الفئة الأكثر إنفاقًا هذا الشهر، ومتوسط إنفاقك اليومي، ومقارنة بالشهر الماضي.';

  @override
  String get reportThisMonth => 'تقرير هذا الشهر';

  @override
  String reportForMonth(int month, int year) {
    return 'تقرير $month/$year';
  }

  @override
  String get viewReport => 'عرض التقرير';

  @override
  String get totalSpentLabel => 'إجمالي الإنفاق';

  @override
  String get totalIncome => 'إجمالي الدخل';

  @override
  String get reportPageTitle => 'التقرير';

  @override
  String get netIncomeLabel => 'صافي الدخل';

  @override
  String get viewDetailsAction => 'عرض التفاصيل';

  @override
  String get netIncomeDetailTitle => 'تفاصيل صافي الدخل';

  @override
  String get expenseDetailTitle => 'تفاصيل المصروفات';

  @override
  String get incomeDetailTitle => 'تفاصيل الدخل';

  @override
  String reportExcludedNote(int count) {
    return 'الرصيد لا يشمل المحافظ المستثناة من الإجمالي ($count). أما الدخل والمصروفات فيشملان كل المحافظ.';
  }

  @override
  String get incomeShortLabel => 'دخل';

  @override
  String get expenseShortLabel => 'مصروف';

  @override
  String get reportByGroupLabel => 'تقرير حسب المجموعة';

  @override
  String get viewGroupReportAction => 'عرض التقرير حسب المجموعة';

  @override
  String get debtLabel => 'دين';

  @override
  String get lendLabel => 'الإقراض';

  @override
  String get otherShortLabel => 'أخرى';

  @override
  String get chooseWalletScopeTitle => 'اختيار النطاق';

  @override
  String get reportHelpMessage =>
      'الأرقام مأخوذة من المعاملات المسجلة على هذا الجهاز، للفترة والمحافظ المحددة أعلاه. يُحتسب المال المقترَض دخلًا، ويُحتسب السداد والإقراض مصروفًا، لأن كليهما يغيّر رصيد المحفظة الفعلي.';

  @override
  String get noDataForPeriod => 'لا توجد معاملات مسجلة في هذه الفترة';

  @override
  String get chooseGroupLabel => 'اختيار مجموعة';

  @override
  String get chooseGroupToViewReport => 'اختيار مجموعة لعرض تقريرها';

  @override
  String get dailyAverageLabel => 'المتوسط اليومي';

  @override
  String get compareToThreeMonthsAvgLabel => 'مقارنة بمتوسط 3 أشهر';

  @override
  String get showAction => 'إظهار';

  @override
  String get hideAction => 'إخفاء';

  @override
  String get detailsTabLabel => 'التفاصيل';

  @override
  String get trendTabLabel => 'الاتجاه';

  @override
  String get transactionListLink => 'قائمة المعاملات';

  @override
  String get overspent => 'إنفاق زائد';

  @override
  String get remainingThisMonth => 'المتبقي هذا الشهر';

  @override
  String get noIncomeRecordedThisMonth => 'لا يوجد دخل مسجل هذا الشهر';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'أنفقت $percent% من الدخل';
  }

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get goals => 'الأهداف';

  @override
  String get proPlan => 'باقة Pro';

  @override
  String get recentTransactions => 'أحدث المعاملات';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get noTransactionsYet => 'لا توجد معاملات بعد';

  @override
  String get topSpending => 'الأعلى إنفاقًا';

  @override
  String get noExpensesThisMonth => 'لا توجد مصروفات مسجلة هذا الشهر';

  @override
  String get countedTowardTotal => 'محتسبة في الإجمالي';

  @override
  String get notCountedTowardTotal => 'غير محتسبة في الإجمالي';

  @override
  String get done => 'تم';

  @override
  String get edit => 'تعديل';

  @override
  String get grandTotal => 'الإجمالي الكلي';

  @override
  String get grandTotalHelpText =>
      'إجمالي رصيد المحافظ المحتسبة في الإجمالي، دون المحافظ التي استثنيتها. تظهر محافظ العملات الأجنبية منفصلة لأن التطبيق لا يحوّل أسعار الصرف.';

  @override
  String get addWallet => 'إضافة محفظة';

  @override
  String get linkService => 'ربط خدمة';

  @override
  String deleteWalletTitle(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String get deleteWalletMessage =>
      'ستُحذف كل معاملات هذه المحفظة معها ولا يمكن استعادتها. أما التحويلات المرسلة إلى محافظ أخرى فتبقى فيها.';

  @override
  String get delete => 'حذف';

  @override
  String get addWalletTitle => 'إضافة محفظة';

  @override
  String get chooseWalletType => 'اختيار نوع المحفظة';

  @override
  String get walletTypeCash => 'نقد';

  @override
  String get walletTypeCashSubtitle => 'نقد في اليد';

  @override
  String get walletTypeBank => 'بنك';

  @override
  String get walletTypeBankSubtitle => 'حساب بنكي، بطاقة صراف';

  @override
  String get walletTypeEWallet => 'محفظة إلكترونية';

  @override
  String get walletTypeEWalletSubtitle => 'Momo، ZaloPay...';

  @override
  String get walletTypeSavings => 'محفظة ادخار';

  @override
  String get walletTypeSavingsSubtitle => 'أموال مدخرة';

  @override
  String get later => 'لاحقًا';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get currencyListLoadError =>
      'تعذر تحميل قائمة العملات. يُرجى التحقق من الاتصال والمحاولة مجددًا.';

  @override
  String get linkedBank => 'بنك مرتبط';

  @override
  String get notLinked => 'غير مرتبطة';

  @override
  String get noNoteYet => 'لا توجد ملاحظة بعد';

  @override
  String get excludeFromTotal => 'استثناء من الإجمالي';

  @override
  String get excludeFromTotalHelpText =>
      'استثناء هذه المحفظة من إجمالي الرصيد المعروض في الشاشة الرئيسية';

  @override
  String get action => 'إجراء';

  @override
  String get transferToAnotherWallet => 'تحويل إلى محفظة أخرى';

  @override
  String get deleteWallet => 'حذف المحفظة';

  @override
  String get currencyVnd => 'دونغ فيتنامي';

  @override
  String get currencyUsd => 'دولار أمريكي';

  @override
  String get currencyEur => 'يورو';

  @override
  String get couldNotLoadGoals => 'تعذر تحميل الأهداف';

  @override
  String get addGoal => 'إضافة هدف';

  @override
  String get noGoalsYet => 'لا توجد أهداف بعد';

  @override
  String get goalExplanation =>
      'الهدف هو محفظة ادخار لها مبلغ مستهدف؛ وعند وضع المال فيها يتقدم الهدف تلقائيًا دون أي خطوة إضافية.';

  @override
  String get createGoal => 'إنشاء هدف';

  @override
  String get goalReached => 'تحقق الهدف 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'ينقص $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يوم',
      many: 'متأخر $days يومًا',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
      zero: 'غير متأخر',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يتبقى $days يوم',
      many: 'يتبقى $days يومًا',
      few: 'يتبقى $days أيام',
      two: 'يتبقى يومان',
      one: 'يتبقى يوم واحد',
      zero: 'لم يتبقَّ أي يوم',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'يلزم $amount/شهر';
  }

  @override
  String get goalStatusCompleted => 'مكتمل';

  @override
  String get goalStatusOverdue => 'متأخر';

  @override
  String get goalStatusInProgress => 'قيد التقدم';

  @override
  String get editWallet => 'تعديل المحفظة';

  @override
  String addWalletTypeTitle(String type) {
    return 'إضافة $type';
  }

  @override
  String get walletName => 'اسم المحفظة';

  @override
  String get walletNameHint => 'مثال: نقد';

  @override
  String get currentAmount => 'المبلغ الحالي';

  @override
  String get initialBalance => 'الرصيد الابتدائي';

  @override
  String get chooseBank => 'اختيار بنك';

  @override
  String get goalTarget => 'المستهدف';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String get noDeadlineSet => 'لم يُحدد موعد نهائي';

  @override
  String get excludeFromTotalHelpTextShort =>
      'استثناء هذه المحفظة من إجمالي الرصيد';

  @override
  String get save => 'حفظ';

  @override
  String get keypadDone => 'تم';

  @override
  String get needAtLeastTwoWallets =>
      'يلزم وجود محفظتين على الأقل لتحويل المال.\nيجب إنشاء محفظة أخرى أولًا.';

  @override
  String get fromWallet => 'من محفظة';

  @override
  String get transferFromWalletTitle => 'التحويل من محفظة';

  @override
  String get toWallet => 'إلى محفظة';

  @override
  String get transferToWalletTitle => 'التحويل إلى محفظة';

  @override
  String get transferAmount => 'المبلغ المراد تحويله';

  @override
  String get receivedAmount => 'المبلغ المستلم';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'المحفظتان بعملتين مختلفتين ($from → $to)، لذا يجب إدخال المبلغ المستلم فعليًا.';
  }

  @override
  String get transferDate => 'تاريخ التحويل';

  @override
  String get afterTransfer => 'بعد التحويل';

  @override
  String get balanceAdjustmentTitle => 'ضبط الرصيد';

  @override
  String get currentBalanceLabel => 'الرصيد الحالي';

  @override
  String get actualBalanceLabel => 'الرصيد الفعلي';

  @override
  String get chooseWalletToAdjustTitle => 'اختيار محفظة لضبطها';

  @override
  String get balanceAlreadyMatchesMessage =>
      'الرصيد مطابق بالفعل، لا حاجة إلى الضبط.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'سيزيد الرصيد بمقدار $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'سينقص الرصيد بمقدار $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'تم ضبط الرصيد';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'تعذر ضبط الرصيد: $message';
  }

  @override
  String get duplicate => 'تكرار';

  @override
  String get deleteTransactionAction => 'حذف المعاملة';

  @override
  String get deleteTransferConfirmMessage =>
      'حذف هذا التحويل؟ سيُحذف الطرفان من المحفظتين.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'حذف \"$title\"؟ سيُعاد حساب رصيد المحفظة.';
  }

  @override
  String get editTransaction => 'تعديل المعاملة';

  @override
  String get addTransaction => 'إضافة معاملة';

  @override
  String get chooseAccount => 'اختيار حساب';

  @override
  String get amount => 'المبلغ';

  @override
  String get category => 'الفئة';

  @override
  String get allWallets => 'كل المحافظ';

  @override
  String get selectedWalletFallback => 'المحفظة المحددة';

  @override
  String get searchTransactionsTooltip => 'البحث في المعاملات';

  @override
  String get searchByNameNoteCategoryHint =>
      'البحث بالاسم أو الملاحظة أو الفئة';

  @override
  String get closeSearchTooltip => 'إغلاق البحث';

  @override
  String get optionsTooltip => 'الخيارات';

  @override
  String get fromDate => 'من تاريخ';

  @override
  String get toDate => 'إلى تاريخ';

  @override
  String get moneyIn => 'الوارد';

  @override
  String get moneyOut => 'الصادر';

  @override
  String get walletTransferRow => 'تحويل بين المحافظ';

  @override
  String get transferMovedInsideTooltip =>
      'مال منقول بين محافظك.\nليس دخلًا ولا مصروفًا، لذا لا يُحتسب في السطرين أعلاه.';

  @override
  String get transferFromOtherWalletTooltip =>
      'مال محوَّل من محفظة أخرى لك.\nليس دخلًا ولا مصروفًا، لذا لا يُحتسب في السطرين أعلاه.';

  @override
  String get balanceAdjustmentRow => 'ضبط الرصيد';

  @override
  String get balanceAdjustmentTooltip =>
      'عُدّل رصيد المحفظة ليطابق الواقع.\nليس دخلًا ولا مصروفًا، لذا لا يُحتسب في السطرين أعلاه.';

  @override
  String get viewByGroupMenuItem => 'عرض حسب المجموعة';

  @override
  String get bulkDeleteMenuItem => 'حذف عدة معاملات';

  @override
  String get adjustBalanceMenuItem => 'ضبط الرصيد';

  @override
  String get syncWalletMenuItem => 'مزامنة المحفظة';

  @override
  String get syncWalletSuccessLog => 'تمت المزامنة';

  @override
  String syncWalletFailedLog(String message) {
    return 'فشلت المزامنة: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'المحدد: $count';
  }

  @override
  String get cancelSelectionTooltip => 'إلغاء التحديد';

  @override
  String get deleteSelectedAction => 'حذف';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتين',
      one: 'معاملة واحدة',
      zero: '$count معاملة',
    );
    return 'حذف $_temp0؟';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'سيُعاد حساب أرصدة المحافظ. وعند حذف تحويل محدد يُحذف أيضًا طرفه المقابل في المحفظة الأخرى.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'فشل حذف $failed/$total من المعاملات: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتين',
      one: 'معاملة واحدة',
      zero: '$count معاملة',
    );
    return 'تم حذف $_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'تحديد متعدد';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'لا توجد معاملات محمَّلة مطابقة لـ \"$keyword\"';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'المعاملات المحمَّلة المطابقة لـ \"$keyword\": $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'تُحتسب المعاملات بعملة $currency فقط. لا تُضاف هنا محافظ $walletNames.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'رصيد $name';
  }

  @override
  String get balanceLabel => 'الرصيد';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محفظة مخفية',
      many: '$count محفظة مخفية',
      few: '$count محافظ مخفية',
      two: 'محفظتين مخفيتين',
      one: 'محفظة مخفية واحدة',
      zero: '$count محفظة مخفية',
    );
    return 'الرصيد (يشمل $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'تعذر تحميل المعاملات';

  @override
  String noTransactionsInPeriod(String period) {
    return 'لا توجد معاملات في \"$period\"';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'لا توجد معاملات مطابقة لـ \"$keyword\"';
  }

  @override
  String transferToWalletName(String name) {
    return 'إلى $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'من $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'تم عرض كل المعاملات ($count)';
  }

  @override
  String get noWalletsShort => 'لا توجد محافظ بعد';

  @override
  String get allWalletsSubtitle => 'جمع المعاملات من كل محافظك';

  @override
  String get budgetTitle => 'الميزانية';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String monthSlashYear(int month, int year) {
    return 'الشهر $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'تعذر تحميل الميزانيات';

  @override
  String get noBudgetsYet => 'لا توجد ميزانيات بعد';

  @override
  String get createBudgetToTrackSpending => 'إنشاء ميزانية لمتابعة إنفاقك';

  @override
  String get createBudget => 'إنشاء ميزانية';

  @override
  String get spentLabel => 'المنفَق';

  @override
  String get overLimit => 'تجاوز';

  @override
  String get remaining => 'المتبقي';

  @override
  String get deleteBudgetTitle => 'حذف الميزانية';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'حذف الحد \"$name\"؟';
  }

  @override
  String get overallTotal => 'الإجمالي العام';

  @override
  String get editBudget => 'تعديل الميزانية';

  @override
  String get addBudget => 'إضافة ميزانية';

  @override
  String get lockedFieldsNote =>
      'لا يمكن تغيير الفئة والفترة بعد الإنشاء. لتغييرهما، يجب حذف هذه الميزانية وإنشاء أخرى جديدة.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'توجد بالفعل ميزانية عامة تغطي فترة $range. يمكنك تعديلها بدلًا من إنشاء ميزانية جديدة.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'توجد ميزانية لفئة $category تتداخل مع فترة $range.';
  }

  @override
  String get budgetCalculationTitle => 'كيف تُحسب الميزانية';

  @override
  String get budgetCalculationExplanation =>
      'يشمل المبلغ المنفَق المصروفات ضمن الفترة نفسها وفي المحافظ ذات العملة نفسها فقط. المعاملات المسجلة مسبقًا للفترة التالية لا تُحتسب بعد. لكل فئة ميزانية واحدة فقط في كل فترة، ولا يمكن أن تتداخل الفترات.';

  @override
  String get periodTypeLabel => 'نوع الفترة';

  @override
  String get choosePeriodType => 'اختيار نوع الفترة';

  @override
  String get periodTypeDay => 'يوم';

  @override
  String get periodTypeWeek => 'أسبوع';

  @override
  String get periodTypeMonth => 'شهر';

  @override
  String get periodTypeQuarter => 'ربع سنة';

  @override
  String get periodTypeYear => 'سنة';

  @override
  String get periodTypeAll => 'الكل';

  @override
  String get periodTypeCustom => 'مخصص';

  @override
  String get timeRangeSheetTitle => 'النطاق الزمني';

  @override
  String get periodAppliedLabel => 'الفترة المطبقة';

  @override
  String get customStartDateLabel => 'من';

  @override
  String get customEndDateLabel => 'إلى';

  @override
  String get repeatBudgetLabel => 'تكرار';

  @override
  String get repeatBudgetHelpText =>
      'عند انتهاء هذه الفترة، تُنشأ الفترة التالية تلقائيًا بالمدة والحد نفسيهما.';

  @override
  String get editRecurringTransactionTitle => 'تعديل المعاملة المتكررة';

  @override
  String get recurringTransactionTitle => 'معاملة متكررة';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get walletLabel => 'المحفظة';

  @override
  String get loadingEllipsis => 'جارٍ التحميل...';

  @override
  String get repeatLabel => 'تكرار';

  @override
  String get startFrom => 'تبدأ في';

  @override
  String get endLabel => 'تنتهي';

  @override
  String get noLimit => 'بلا حد';

  @override
  String get dayOfMonthLabel => 'يوم من الشهر';

  @override
  String followStartDate(int day) {
    return 'مثل تاريخ البدء ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'اليوم $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' في يوم $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor، تُسجَّل $amount ($category) تلقائيًا في محفظة $wallet.';
  }

  @override
  String get couldNotLoadList => 'تعذر تحميل القائمة';

  @override
  String get addRule => 'إضافة قاعدة';

  @override
  String get noRecurringTransactionsYet => 'لا توجد معاملات متكررة بعد';

  @override
  String get recurringTransactionExplanation =>
      'يمكنك إنشاء قواعد للبنود المتكررة مثل الإيجار أو الراتب أو الاشتراكات، وسيسجل التطبيق المعاملة تلقائيًا في موعدها.';

  @override
  String nextOccurrence(String date) {
    return 'التالية: $date';
  }

  @override
  String get paused => 'متوقفة مؤقتًا';

  @override
  String get holdToDelete => 'ضغط مطوّل للحذف';

  @override
  String get deleteRuleTitle => 'حذف القاعدة';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'حذف \"$description\"؟ ستبقى المعاملات التي أُنشئت من قبل.';
  }

  @override
  String get editReminder => 'تعديل التذكير';

  @override
  String get newReminder => 'تذكير جديد';

  @override
  String get whatToRemind => 'موضوع التذكير';

  @override
  String get whatToRemindHint => 'مثال: دفع الإيجار';

  @override
  String get reminderTypeLabel => 'نوع التذكير';

  @override
  String get typeBill => 'فاتورة';

  @override
  String get typeCustom => 'مخصص';

  @override
  String get reminderDateLabel => 'تاريخ التذكير';

  @override
  String get reminderTimeLabel => 'وقت التذكير';

  @override
  String get relatedBudgetLabel => 'الميزانية المرتبطة';

  @override
  String get relatedGoalLabel => 'الهدف المرتبط';

  @override
  String get notAttached => 'غير مرتبط';

  @override
  String get reminderHintText =>
      'سيعرض هاتفك إشعارًا في وقت التذكير، حتى دون اتصال بالإنترنت.';

  @override
  String get noBudgetsToAttach => 'لا توجد ميزانيات لربطها بعد.';

  @override
  String get noGoalsToAttach => 'لا توجد أهداف لربطها بعد.';

  @override
  String get reminderHintWeb =>
      'نسخة الويب لا ترسل إشعارات، لذا يمكنك مراجعة التذكيرات لمعرفة المستحق. استخدام تطبيق الهاتف يضمن وصول الإشعارات في وقتها.';

  @override
  String get remindersTitle => 'التذكيرات';

  @override
  String get couldNotLoadReminders => 'تعذر تحميل التذكيرات';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'المطلوب إنجازه';

  @override
  String get doneSection => 'تم';

  @override
  String get addReminder => 'إضافة تذكير';

  @override
  String get noRemindersYet => 'لا توجد تذكيرات بعد';

  @override
  String get reminderListExplanation =>
      'متابعة ما يحين موعده، مثل الإيجار أو الديون أو مراجعة الميزانية، حتى لا يفوتك شيء.';

  @override
  String get unmark => 'إلغاء العلامة';

  @override
  String get markDone => 'وضع علامة \"تم\"';

  @override
  String get holdToDeleteMultiline => 'ضغط مطوّل\nللحذف';

  @override
  String dueNow(String time) {
    return 'مستحق الآن — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يوم',
      many: 'متأخر $days يومًا',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
      zero: 'غير متأخر',
    );
    return '$_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'اليوم $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'غدًا $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يتبقى $days يوم',
      many: 'يتبقى $days يومًا',
      few: 'يتبقى $days أيام',
      two: 'يتبقى يومان',
      one: 'يتبقى يوم واحد',
      zero: 'لم يتبقَّ أي يوم',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'حذف التذكير';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'حذف \"$title\"؟';
  }

  @override
  String get upgradePlanPageTitle => 'ترقية الباقة';

  @override
  String get upgradeAccountHeading => 'ترقية الحساب';

  @override
  String get inUse => 'قيد الاستخدام';

  @override
  String expiresOn(String date) {
    return 'تنتهي في $date';
  }

  @override
  String get logoutDeviceTooltip => 'تسجيل خروج هذا الجهاز';

  @override
  String get logoutDeviceTitle => 'تسجيل خروج هذا الجهاز؟';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'سيُسجَّل خروج $deviceName وسيلزم تسجيل الدخول عليه مجددًا.\n\nلن تتأثر بياناتك: تبقى المحافظ والمعاملات والميزانيات على الخادم.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'الأجهزة المستخدمة: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'وصلت إلى الحد الأقصى. يجب تسجيل خروج جهاز قبل إضافة جهاز جديد.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max محفظة',
      many: '$max محفظة',
      few: '$max محافظ',
      two: 'محفظتين',
      one: 'محفظة واحدة',
      zero: '$max محفظة',
    );
    return 'تسمح الباقة المجانية بحد أقصى $_temp0. يلزم Premium لإنشاء المزيد.';
  }

  @override
  String get freePlanCategoryLimit =>
      'لا تتيح الباقة المجانية إنشاء فئات مصروفات. لا يزال بإمكانك استخدام الفئات الجاهزة.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'لا تتيح الباقة المجانية إنشاء فئات مصروفات. يُرجى اختيار فئة جاهزة لـ: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'يعتمد الحد الأقصى لعدد الأجهزة على باقة اشتراكك.';

  @override
  String get deviceCalculationTitle => 'كيف تُحتسب الأجهزة';

  @override
  String get deviceCalculationExplanation =>
      'يُحتسب كل جهاز مرة واحدة حتى مع تسجيل الدخول عليه عدة مرات. تسجيل الخروج يتيح المكان فورًا. وإعادة تثبيت التطبيق تُحتسب جهازًا جديدًا.';

  @override
  String get noDevicesRecordedYet => 'لا توجد أجهزة مسجلة بعد';

  @override
  String get pullToReloadHint =>
      'السحب للأسفل يعيد التحميل. إذا بقيت القائمة فارغة، يُرجى تسجيل الدخول مجددًا.';

  @override
  String get currentDeviceBadge => 'هذا الجهاز';

  @override
  String lastActive(String label) {
    return 'آخر نشاط: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices جهاز',
      many: '$maxDevices جهازًا',
      few: '$maxDevices أجهزة',
      two: 'جهازان',
      one: 'جهاز واحد',
      zero: '$maxDevices جهاز',
    );
    return 'بلغت الحد: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'يُرجى اختيار جهاز لتسجيل خروجه، ثم يُسجَّل الدخول على هذا الجهاز.';

  @override
  String get phoneNumberLabel => 'رقم الهاتف';

  @override
  String get phoneNumberHint => 'مثال: 0912345678';

  @override
  String get dateOfBirthLabel => 'تاريخ الميلاد';

  @override
  String get notSetYet => 'غير محدد';

  @override
  String get addressLabel => 'العنوان';

  @override
  String get addressHint => 'مثال: 1 شارع النيل، القاهرة';

  @override
  String get convertCurrencyTooltip => 'تحويل من عملة أخرى';

  @override
  String get convertCurrencyTitle => 'تحويل العملات';

  @override
  String get convertFromLabel => 'من';

  @override
  String get convertAmountHint => 'إدخال مبلغ';

  @override
  String get applyAction => 'تطبيق';

  @override
  String get checkRateAction => 'عرض سعر الصرف';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'تم التحويل من $amount بسعر صرف مرجعي.';
  }

  @override
  String get convertHelperNote =>
      'مجرد اقتراح عند إدخال المبلغ، ولا يُطبَّق تلقائيًا على الأرصدة أو الإجماليات.';

  @override
  String get insightWeekTitle => 'هذا الأسبوع مقابل الماضي';

  @override
  String get insightMonthTitle => 'هذا الشهر مقابل الماضي';

  @override
  String get thisWeekLabel => 'هذا الأسبوع';

  @override
  String get lastWeekLabel => 'الأسبوع الماضي';

  @override
  String get thisMonthLabel => 'هذا الشهر';

  @override
  String get noPreviousPeriodToCompare => 'لا توجد بيانات للفترة السابقة بعد';

  @override
  String get insightHelpText =>
      'مقارنة الوارد والصادر بين فترتين متتاليتين، للاطلاع فقط ولا تؤثر في الأرصدة أو الإجماليات المحفوظة.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get displaySection => 'العرض';

  @override
  String get systemSection => 'النظام';

  @override
  String get databaseSection => 'قاعدة البيانات';

  @override
  String get firstDayOfWeekLabel => 'أول أيام الأسبوع';

  @override
  String get weekdayMonday => 'الاثنين';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get moneyDisplayStyleLabel => 'طريقة عرض المبالغ';

  @override
  String get moneyAbbreviateLabel => 'اختصار المبالغ الكبيرة';

  @override
  String get moneyShowCurrencyUnitLabel => 'إظهار وحدة العملة';

  @override
  String get moneyAlwaysShowDecimalsSection => 'إظهار الكسور العشرية دائمًا';

  @override
  String get moneyDecimalSeparatorSection => 'الفاصل العشري';

  @override
  String get moneyNegativeStyleSection => 'نمط الأرقام الموجبة والسالبة';

  @override
  String get moneyNegativeStyleDefault => 'اللون الافتراضي';

  @override
  String get moneyNegativeStyleSign => 'استخدام علامة +/-';

  @override
  String get moneyNegativeStyleParentheses => 'استخدام الأقواس ( )';

  @override
  String get dateFormatLabel => 'تنسيق التاريخ';

  @override
  String get overviewDisplayModeLabel => 'وضع عرض النظرة العامة';

  @override
  String get chooseOverviewDisplayMode => 'اختيار وضع العرض';

  @override
  String get overviewModeMoneyInOut => 'الوارد/الصادر';

  @override
  String get overviewModeBalance => 'الرصيد الافتتاحي/الختامي';

  @override
  String get openingBalanceLabel => 'الرصيد الافتتاحي';

  @override
  String get closingBalanceLabel => 'الرصيد الختامي';

  @override
  String get todayAllowance => 'المتاح للإنفاق اليوم';

  @override
  String get todayAllowanceOver => 'تم تجاوز ميزانية هذا الشهر';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يتبقى $days يوم',
      many: 'يتبقى $days يومًا',
      few: 'يتبقى $days أيام',
      two: 'يتبقى يومان',
      one: 'يتبقى يوم واحد',
      zero: 'لم يتبقَّ أي يوم',
    );
    return 'حسب الميزانيات الشهرية، $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'الحدود الشهرية';

  @override
  String periodLimitTitle(String period) {
    return 'عدد الحدود: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يتبقى $days يوم',
      many: 'يتبقى $days يومًا',
      few: 'يتبقى $days أيام',
      two: 'يتبقى يومان',
      one: 'يتبقى يوم واحد',
      zero: 'لم يتبقَّ أي يوم',
    );
    return '$_temp0، $amount في اليوم';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يتبقى $days يوم',
      many: 'يتبقى $days يومًا',
      few: 'يتبقى $days أيام',
      two: 'يتبقى يومان',
      one: 'يتبقى يوم واحد',
      zero: 'لم يتبقَّ أي يوم',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'شهري';

  @override
  String get budgetGroupOther => 'فترات أخرى';

  @override
  String budgetOverBy(String amount) {
    return 'تجاوز بمقدار $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'الحد $amount';
  }

  @override
  String get budgetProjected => 'المتوقع';

  @override
  String get noBudgetsForFilter => 'لا توجد ميزانيات من هذا النوع من الفترات';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'ميزانية $name: المتبقي $left، و$after بعد هذه المعاملة';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'ميزانية $name: المتبقي $left، وهذه المعاملة تتجاوزها بمقدار $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'ميزانية $name: تم تجاوزها بمقدار $over';
  }

  @override
  String get filterAll => 'الكل';

  @override
  String get filterExpense => 'مصروف';

  @override
  String get filterIncome => 'دخل';

  @override
  String get filterDebt => 'دين';

  @override
  String get filterTransfer => 'تحويل';

  @override
  String get noTransactionsOfType =>
      'لا توجد معاملات من هذا النوع في هذه الفترة';

  @override
  String get moneyDifference => 'الفرق';

  @override
  String get otherCategory => 'أخرى';

  @override
  String get accountGroupMoney => 'أموالي';

  @override
  String get accountGroupSecurity => 'الأمان والإعدادات';

  @override
  String get freePlanShort => 'مجاني';

  @override
  String get yesterdayShort => 'أمس';

  @override
  String get todayShort => 'اليوم';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'النظام';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';

  @override
  String get forgotPasswordIntro =>
      'يُرجى إدخال البريد الإلكتروني الذي سجلت به. سنرسل إليك رابطًا لتعيين كلمة مرور جديدة.';

  @override
  String get sendResetLink => 'إرسال الرابط';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get resendResetLink => 'لم تصلك الرسالة؟ إعادة الإرسال';

  @override
  String get resetLinkSentTitle => 'يُرجى مراجعة بريدك الوارد';

  @override
  String resetLinkSentMessage(String email) {
    return 'إذا كان $email مسجلًا، فسيصل رابط إعادة التعيين خلال بضع دقائق. يُرجى مراجعة مجلد الرسائل غير المرغوب فيها أيضًا.';
  }

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteForever => 'حذف نهائي';

  @override
  String get deleteAccountWarningTitle => 'لا يمكن التراجع عن هذا الإجراء';

  @override
  String get deleteAccountWarning =>
      'ستُحذف كل محافظك ومعاملاتك وميزانياتك وأهدافك وتذكيراتك وباقتك الحالية من الخادم ومن هذا الجهاز. يمكنك تصدير ملف CSV أولًا للاحتفاظ بنسخة.';

  @override
  String get deleteAccountPasswordHint => 'إدخال كلمة المرور للتأكيد';

  @override
  String get deleteAccountGoogleHint => 'سجلت عبر Google وليست لديك كلمة مرور؟';

  @override
  String get confirmWithGoogle => 'التأكيد عبر Google';

  @override
  String get deleteAccountConfirmTitle => 'حذف هذا الحساب؟';

  @override
  String get deleteAccountConfirmMessage =>
      'تُزال كل البيانات فورًا ولا يمكن استعادتها.';

  @override
  String get newCategory => 'فئة جديدة';

  @override
  String get parentCategoryLabel => 'الفئة الرئيسية';

  @override
  String get noParentCategory => 'بلا';

  @override
  String get futureTransactionHint =>
      'مجدولة: لا يتغير الرصيد إلا في هذا التاريخ.';

  @override
  String budgetIncludesChildren(String names) {
    return 'يشمل الإنفاق في الفئات الفرعية: $names';
  }

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String get editCategory => 'تعديل الفئة';

  @override
  String get categoryNameHint => 'اسم الفئة';

  @override
  String get categoryGroupLabel => 'المجموعة';

  @override
  String get chooseCategoryGroup => 'اختيار مجموعة';

  @override
  String get chooseIcon => 'اختر أيقونة';

  @override
  String get iconGroupFamily => 'العائلة';

  @override
  String get iconGroupMoney => 'المال';

  @override
  String get iconLabel => 'الأيقونة';

  @override
  String get myCategoriesSection => 'فئاتك';

  @override
  String get systemCategoriesSection => 'جاهزة';

  @override
  String get noCustomCategories => 'لم تنشئ أي فئات بعد. النقر هنا لإضافة فئة.';

  @override
  String get categoryHidden => 'مخفية';

  @override
  String get hideCategory => 'إخفاء';

  @override
  String get showCategory => 'إظهار مجددًا';

  @override
  String deleteCategoryTitle(String name) {
    return 'حذف الفئة $name؟';
  }

  @override
  String get deleteCategoryMessage =>
      'لن تتأثر معاملاتك وميزانياتك. الفئة المستخدمة يمكن إخفاؤها فقط، لا حذفها.';

  @override
  String get accountGroupInfo => 'معلومات';

  @override
  String get contactUs => 'التواصل معنا';

  @override
  String get registerAgreement =>
      'بإنشاء حساب، فإنك توافق على [شروط الاستخدام] و[سياسة الخصوصية].';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get openSourceLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get aboutDescription =>
      'متابعة إنفاقك ومحافظك وميزانياتك وأهداف ادخارك.';

  @override
  String get faqCurrencyQ => 'لماذا لا تُضاف محفظتي بعملة USD إلى الإجمالي؟';

  @override
  String get faqCurrencyA =>
      'تُحسب كل عملة على حدة ولا تُحوَّل أبدًا. تتغير الأسعار يوميًا، لذا لن يكون الإجمالي الموحد رصيدًا حقيقيًا.';

  @override
  String get faqFutureQ => 'هل تُحتسب المعاملات المستقبلية من ميزانيتي؟';

  @override
  String get faqFutureA =>
      'ليس بعد. المعاملة المسجلة مسبقًا لا تُحتسب إنفاقًا إلا عند حلول تاريخها.';

  @override
  String get faqAllowanceQ => 'كيف يُحسب \"المتاح للإنفاق اليوم\"؟';

  @override
  String get faqAllowanceA =>
      'هو المتبقي من ميزانيتك الشهرية مقسومًا على الأيام المتبقية بما فيها اليوم. تختفي البطاقة إذا لم تكن لديك ميزانية شهرية.';

  @override
  String get faqOfflineQ => 'هل يمكنني استخدام التطبيق دون اتصال؟';

  @override
  String get faqOfflineA =>
      'نعم للمحافظ والمعاملات والميزانيات: تُرسَل عند عودة الاتصال. أما الفئات والتذكيرات والمعاملات المتكررة فتحتاج إلى اتصال.';

  @override
  String get faqCategoryQ => 'لماذا لا يمكنني حذف فئة؟';

  @override
  String get faqCategoryA =>
      'الفئة المستخدمة في معاملة أو ميزانية أو جدول متكرر يمكن إخفاؤها فقط. لن تظهر بعد ذلك عند الاختيار، ويبقى سجلك كما هو.';

  @override
  String get faqDeviceQ => 'هل سأفقد بياناتي إذا غيّرت هاتفي؟';

  @override
  String get faqDeviceA =>
      'لا. عند تسجيل الدخول بالحساب نفسه تُنزَّل البيانات تلقائيًا. يجب أولًا فتح التطبيق مع اتصال على هاتفك القديم ليُرسَل كل ما سُجِّل دون اتصال.';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get plansComingSoonMessage =>
      'هذه الباقات لا تزال قيد الإعداد ولا يمكن شراؤها بعد. كل ما في النسخة المجانية يستمر في العمل كالمعتاد.';

  @override
  String get transactionTypeLabel => 'نوع المعاملة';

  @override
  String get categoryTypeLabel => 'نوع الفئة';

  @override
  String get clearFilter => 'مسح عامل التصفية';

  @override
  String get shareWallet => 'مشاركة المحفظة';

  @override
  String get inviteByEmail => 'دعوة بالبريد الإلكتروني';

  @override
  String get shareWalletExplanation =>
      'على من تدعوهم قبول الدعوة قبل رؤية المحفظة. يمكنهم رؤية كل معاملاتها وأسماء الفئات التي أنشأتها. وحدك يمكنك تعديل المحفظة أو حذفها ودعوة الآخرين.';

  @override
  String get shareWaiting => 'بانتظار القبول';

  @override
  String get permissionView => 'عرض فقط';

  @override
  String get permissionWrite => 'إضافة معاملات';

  @override
  String get permissionViewDescription =>
      'رؤية الرصيد والمعاملات دون تغيير أي شيء.';

  @override
  String get permissionWriteDescription =>
      'إضافة معاملات، وتعديل أو حذف المعاملات المضافة شخصيًا.';

  @override
  String get removeMember => 'إزالة من المحفظة';

  @override
  String get cancelInvitation => 'إلغاء الدعوة';

  @override
  String get shareEmptyTitle => 'هذه المحفظة غير مشتركة بعد';

  @override
  String get shareEmptyHint =>
      'يمكنك دعوة شخص بالبريد الإلكتروني لمتابعة هذه المحفظة معًا.';

  @override
  String get inviteEmailHint => 'البريد الإلكتروني للشخص المدعو';

  @override
  String get inviteExplanation =>
      'ستصل رسالة إلى هذا البريد، وتظهر الدعوة في التطبيق عند تسجيل الدخول به. وإن لم يكن له حساب، فستظهر بعد إنشاء حساب بالبريد نفسه.';

  @override
  String get sendInvitation => 'إرسال الدعوة';

  @override
  String get walletInvitations => 'دعوات المحافظ';

  @override
  String get noInvitationsTitle => 'لا توجد دعوات';

  @override
  String get noInvitationsHint =>
      'عندما يدعوك شخص إلى مشاركة محفظة، ستظهر الدعوة هنا.';

  @override
  String get declineInvitation => 'رفض';

  @override
  String get acceptInvitation => 'قبول';

  @override
  String get sharedWithMe => 'مشتركة معك';

  @override
  String get walletOwnerLabel => 'المالك';

  @override
  String get yourPermissionLabel => 'صلاحيتك';

  @override
  String get leaveWallet => 'مغادرة هذه المحفظة';

  @override
  String get readOnlyTransactionNote => 'يمكنك عرض هذه المعاملة فقط.';

  @override
  String changePermissionTo(String permission) {
    return 'التغيير إلى $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return 'لن تظهر هذه المحفظة بعد الآن لدى $name. وستبقى المعاملات المضافة منه.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'الدعوة المرسلة إلى $email لن تعمل بعد الآن.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'دعوة من $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'قيد الانتظار: $count';
  }

  @override
  String get walletEventsShared =>
      'من يشاركونك محفظة يرون أيضًا المناسبات المرتبطة بها.';

  @override
  String walletOfOwner(String name) {
    return 'ملك $name';
  }

  @override
  String recordedBy(String name) {
    return 'بواسطة $name';
  }

  @override
  String get recordedByMe => 'أضفتها أنت';

  @override
  String get recorder => 'أُضيفت بواسطة';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'لن تظهر لك $wallet بعد الآن. المعاملات التي أضفتها تبقى في محفظة $owner.';
  }

  @override
  String get verifyEmail => 'تأكيد البريد الإلكتروني';

  @override
  String get emailNotVerified => 'غير مؤكَّد';

  @override
  String get wrongEmailGoBack => 'البريد غير صحيح؟ العودة لتصحيحه';

  @override
  String get verifyEmailReason =>
      'تُرسَل دعوات المحافظ بالبريد الإلكتروني، لذا يجب التأكد من أن هذا العنوان لك.';

  @override
  String get verifyEmailToSeeInvitations =>
      'تأكيد البريد الإلكتروني لرؤية الدعوات';

  @override
  String verificationCodeSent(String email) {
    return 'أرسلنا رمزًا من 6 أرقام إلى $email. الرمز صالح لمدة 15 دقيقة. يُرجى مراجعة مجلد الرسائل غير المرغوب فيها أيضًا.';
  }

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String resendCodeIn(int seconds) {
    return 'إعادة إرسال الرمز بعد $seconds ث';
  }

  @override
  String get confirmCode => 'تأكيد';

  @override
  String get appLock => 'قفل التطبيق';

  @override
  String get appLockWithPin => 'القفل برمز PIN';

  @override
  String get appLockOn => 'مفعَّل';

  @override
  String get appLockOff => 'متوقف';

  @override
  String get appLockExplain =>
      'يُقفل التطبيق عند إعادة فتحه أو بعد مغادرته لمدة 30 ثانية أو أكثر. تسجيل الخروج يوقف القفل.';

  @override
  String get unlockWithBiometrics => 'فتح القفل ببصمة الإصبع أو الوجه';

  @override
  String get biometricReason => 'تأكيد هويتك لفتح التطبيق';

  @override
  String get changePin => 'تغيير رمز PIN';

  @override
  String get createPin => 'إنشاء رمز PIN';

  @override
  String get createPinHint => 'اختيار أرقام لا يعرفها غيرك';

  @override
  String get repeatPin => 'تكرار رمز PIN';

  @override
  String get repeatPinHint => 'إدخال الأرقام نفسها مجددًا';

  @override
  String get useFourDigitPin => 'استخدام رمز PIN من 4 أرقام';

  @override
  String get useSixDigitPin => 'استخدام رمز PIN من 6 أرقام';

  @override
  String get enterPin => 'إدخال رمز PIN';

  @override
  String get enterCurrentPin => 'إدخال رمز PIN الحالي';

  @override
  String get wrongPin => 'رمز PIN خاطئ';

  @override
  String get pinMismatch => 'رمزا PIN غير متطابقين. يُرجى البدء من جديد.';

  @override
  String get pinTooEasy => 'من السهل تخمين رمز PIN هذا. يُرجى اختيار رمز آخر.';

  @override
  String get pinErase => 'مسح رقم واحد';

  @override
  String get forgotPin => 'نسيت رمز PIN';

  @override
  String get forgotPinExplain =>
      'سيُسجَّل خروجك. بعد تسجيل الدخول مجددًا يمكنك تعيين رمز PIN جديد. ستبقى البيانات على هذا الجهاز.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds ثانية',
      many: '$seconds ثانية',
      few: '$seconds ثوانٍ',
      two: 'ثانيتين',
      one: 'ثانية واحدة',
      zero: '$seconds ثانية',
    );
    return 'محاولات خاطئة كثيرة. يُرجى المحاولة مجددًا بعد $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'الأرقام المُدخلة: $count من $total';
  }

  @override
  String get debtBook => 'دفتر الديون';

  @override
  String get addDebt => 'إضافة دين';

  @override
  String get debtOwedToMe => 'مستحق لي';

  @override
  String get debtIOwe => 'مستحق عليّ';

  @override
  String get debtSettled => 'مسوّاة';

  @override
  String get debtTheyOweMe => 'لا يزال مستحقًا لي';

  @override
  String get debtIOweThem => 'لا يزال مستحقًا عليّ';

  @override
  String get debtCollect => 'تسجيل تحصيل';

  @override
  String get debtRepay => 'تسجيل سداد';

  @override
  String get debtSetReminder => 'ضبط تذكير';

  @override
  String get debtPerson => 'المقترض/المقرض';

  @override
  String get debtPersonHint => 'إدخال اسم';

  @override
  String debtSamePerson(String name) {
    return 'استخدم الاسم الموجود في دفتر الديون: $name';
  }

  @override
  String get debtRename => 'إعادة تسمية أو دمج';

  @override
  String debtMergeWith(String target) {
    return 'دمج مع $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'إعادة تسمية $source إلى $target؟';
  }

  @override
  String debtRenameNote(String source) {
    return 'ستحمل كل القروض والتسديدات المسجلة باسم $source الاسم الجديد.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'ستنتقل كل القروض والتسديدات المسجلة باسم $source إلى $target. ادمج فقط إذا كانا الشخص نفسه، لأنه لا يمكن التراجع عن ذلك.';
  }

  @override
  String get debtDueDate => 'تاريخ الاستحقاق';

  @override
  String get debtNoDueDate => 'بلا تاريخ استحقاق';

  @override
  String get debtClearDueDate => 'مسح تاريخ الاستحقاق';

  @override
  String get debtDueToday => 'مستحق اليوم';

  @override
  String get debtUnnamed => 'بلا اسم';

  @override
  String get debtUnnamedHint => 'إضافة اسم لإدراجها في دفتر الديون';

  @override
  String get debtNotCountedYet => 'قادمة، لم تُحتسب بعد';

  @override
  String get debtPersonEmpty => 'لا شيء متبقٍ هنا.';

  @override
  String get debtBookEmpty =>
      'لا توجد ديون بعد. عند تسجيل مال أقرضته أو اقترضته مع اسم، سيتابع التطبيق المتبقي.';

  @override
  String get debtBookExplain =>
      'تُحسب الأرصدة من معاملات الديون التي لها اسم. عند سداد جزء منها، يجب تسجيل تحصيل أو سداد بالاسم نفسه. وتُسجَّل الفوائد دخلًا أو مصروفًا منفصلًا.';

  @override
  String debtDueOn(String date) {
    return 'الاستحقاق $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يوم',
      many: 'متأخر $days يومًا',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
      zero: 'غير متأخر',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دين بلا اسم',
      many: '$count دينًا بلا اسم',
      few: '$count ديون بلا اسم',
      two: 'دينان بلا اسم',
      one: 'دين واحد بلا اسم',
      zero: 'لا ديون بلا اسم',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'تحصيل من $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'سداد إلى $name: $amount';
  }

  @override
  String get quickEntry => 'إدخال سريع';

  @override
  String get quickEntryHint => 'مثال: قهوة 15';

  @override
  String get quickEntryExamples =>
      'عند كتابة سطر فيه مبلغ، يختار التطبيق الفئة:\n• غداء 40 أمس\n• بنزين 100 يوم الاثنين\n• أقرضت أحمد 200';

  @override
  String get quickEntryNoAmount => 'لا يوجد مبلغ بعد';

  @override
  String get quickEntryEditMore => 'تعديل المزيد';

  @override
  String get quickEntryDate => 'التاريخ';

  @override
  String get importFile => 'استيراد من CSV/Excel';

  @override
  String get importIntro => 'جلب المعاملات من تطبيق آخر أو جدول بيانات.';

  @override
  String get importHelp =>
      'ملف .xlsx أو .csv فيه عمود للتاريخ وعمود للمبلغ. تُستخدم أيضًا أعمدة الفئة والمحفظة والملاحظة إن وُجدت.\n\nيمكنك مراجعة كل شيء قبل الاستيراد، والتراجع بعده مباشرة.';

  @override
  String get importChooseFile => 'اختيار ملف';

  @override
  String get importOtherFile => 'اختيار ملف آخر';

  @override
  String get importNeedWallet =>
      'يجب إنشاء محفظة واحدة على الأقل قبل الاستيراد.';

  @override
  String get importColumns => 'أعمدة الملف';

  @override
  String get importColumnsMissing => 'يُرجى تحديد عمودي التاريخ والمبلغ.';

  @override
  String get importColumnNone => 'بلا';

  @override
  String get importFieldDate => 'التاريخ';

  @override
  String get importFieldAmount => 'المبلغ';

  @override
  String get importFieldMoneyIn => 'الوارد';

  @override
  String get importFieldMoneyOut => 'الصادر';

  @override
  String get importFieldType => 'النوع (دخل/مصروف)';

  @override
  String get importFieldCategory => 'الفئة';

  @override
  String get importFieldWallet => 'المحفظة';

  @override
  String get importFieldCurrency => 'العملة';

  @override
  String get importFieldNote => 'ملاحظة';

  @override
  String get importFieldPerson => 'المقترض/المقرض';

  @override
  String get importFieldDueDate => 'تاريخ الاستحقاق';

  @override
  String get importWallets => 'الاستيراد إلى محفظة';

  @override
  String get importWalletUnnamed => 'كل المعاملات';

  @override
  String get importCategories => 'فئات غير موجودة في التطبيق بعد';

  @override
  String get importCategoryUnnamed => 'لم تُذكر فئة';

  @override
  String get importSimilarNames => 'أسماء متشابهة';

  @override
  String get importSimilarNamesHelp =>
      'فعّل هذا الخيار إذا كانا الشخص نفسه، حتى لا يقسمه دفتر الديون إلى شخصين.';

  @override
  String importRecordAs(String name, String target) {
    return 'تسجيل $name باسم $target';
  }

  @override
  String get importKeepBalance => 'الإبقاء على أرصدة المحافظ';

  @override
  String get importKeepBalanceHelp =>
      'يُفعَّل إذا كانت أرصدة المحافظ صحيحة بالفعل: يضيف التطبيق ضبطًا واحدًا قبل أول معاملة. ويُوقَف للمحفظة الجديدة الفارغة.';

  @override
  String get importBalanceAfter => 'الرصيد بعد الاستيراد';

  @override
  String get importSample => 'معاينة';

  @override
  String get importNothing => 'لا توجد معاملات جديدة للاستيراد.';

  @override
  String get importTransfersNote =>
      'تُحفظ التحويلات كعمليات ضبط رصيد، لا كدخل أو مصروف.';

  @override
  String get importUndo => 'تراجع';

  @override
  String get importUndone => 'تم التراجع. ستبقى الفئات المنشأة حديثًا.';

  @override
  String get importFinish => 'تم';

  @override
  String get importNoGroup =>
      'لم تُحمَّل مجموعات الفئات بعد. يُرجى الاتصال بالإنترنت والمحاولة مجددًا.';

  @override
  String importCategoryNew(String name) {
    return 'إنشاء \"$name\"';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتان',
      one: 'معاملة واحدة',
      zero: 'لا معاملات',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صف',
      many: '$count صفًا',
      few: '$count صفوف',
      two: 'صفين',
      one: 'صف واحد',
      zero: '$count صف',
    );
    return 'تعذر استيراد $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'الصف $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتين',
      one: 'معاملة واحدة',
      zero: '$count معاملة',
    );
    return 'تم تخطي $_temp0 مما هو موجود في سجلاتك.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتين',
      one: 'معاملة واحدة',
      zero: '$count معاملة',
    );
    return 'استيراد $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتين',
      one: 'معاملة واحدة',
      zero: '$count معاملة',
    );
    return 'تم استيراد $_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتان',
      one: 'معاملة واحدة',
      zero: 'لا معاملات',
    );
    return '$_temp0، من $from إلى $to';
  }

  @override
  String get events => 'المناسبات';

  @override
  String get eventAdd => 'إضافة مناسبة';

  @override
  String get eventNew => 'مناسبة جديدة';

  @override
  String get eventEdit => 'تعديل المناسبة';

  @override
  String get eventEmpty => 'لا توجد مناسبات بعد';

  @override
  String get eventExplanation =>
      'تجميع دخل ومصروفات مناسبة واحدة، مثل رحلة أو زفاف، لمعرفة تكلفتها.';

  @override
  String get eventRunning => 'جارية';

  @override
  String get eventFinished => 'منتهية';

  @override
  String get eventLoadFailed => 'تعذر تحميل المناسبات';

  @override
  String get eventName => 'اسم المناسبة';

  @override
  String get eventNameHint => 'مثال: رحلة إلى دا نانغ';

  @override
  String get eventStart => 'تاريخ البدء';

  @override
  String get eventEnd => 'تاريخ الانتهاء';

  @override
  String get eventNoEnd => 'غير محدد';

  @override
  String get eventWallet => 'المحفظة';

  @override
  String get eventAllWallets => 'كل محافظي';

  @override
  String get eventEndBeforeStart => 'يجب ألا يسبق تاريخ الانتهاء تاريخ البدء.';

  @override
  String eventFromDate(String date) {
    return 'من $date';
  }

  @override
  String get eventSpent => 'المنفَق';

  @override
  String get eventReceived => 'المستلَم';

  @override
  String get eventNothingYet => 'لا توجد معاملات';

  @override
  String get eventNoTransactions =>
      'لا توجد معاملات بعد. يمكنك اختيار هذه المناسبة ضمن \"تفاصيل أكثر\" عند إضافة معاملة، أو تشغيل وضع السفر لتُختار تلقائيًا.';

  @override
  String get eventNone => 'بلا مناسبة';

  @override
  String get eventChoose => 'اختيار مناسبة';

  @override
  String get eventDeleteTitle => 'حذف المناسبة';

  @override
  String eventDeleteMessage(String name) {
    return 'حذف \"$name\"؟ ستبقى معاملاتها في سجلاتك.';
  }

  @override
  String get travelMode => 'وضع السفر';

  @override
  String get travelModeHelp =>
      'تُضاف المعاملات الجديدة إلى هذه المناسبة تلقائيًا. يتوقف الوضع عند انتهاء المناسبة.';

  @override
  String get travelModeOn => 'مفعَّل';

  @override
  String get moreDetails => 'تفاصيل أكثر';

  @override
  String get excludeFromReport => 'استثناء من التقرير';

  @override
  String get excludeFromReportHelp =>
      'يظل رصيد المحفظة يتغير، لكن لا تُحتسب في الدخل أو المصروفات أو الميزانيات أو التقارير.';

  @override
  String get excludedIncomeRow => 'دخل مستثنى من التقرير';

  @override
  String get excludedExpenseRow => 'مصروفات مستثناة من التقرير';

  @override
  String get transferFee => 'رسوم التحويل';

  @override
  String get transferFeeAdd => 'إضافة رسوم';

  @override
  String get transferFeeHelp =>
      'تُسجَّل الرسوم كمصروف منفصل في المحفظة المصدر.';

  @override
  String get transferFeeCategory => 'فئة الرسوم';

  @override
  String get transferFeeNote => 'رسوم التحويل';

  @override
  String suggestedCategory(String name) {
    return 'مقترح: $name';
  }

  @override
  String get walletTypeCredit => 'بطاقة ائتمان';

  @override
  String get walletTypeCreditSubtitle =>
      'متابعة الحد والمبلغ المستحق وتاريخ الاستحقاق';

  @override
  String get creditLimit => 'حد الائتمان';

  @override
  String get creditOwed => 'المبلغ المستحق';

  @override
  String get creditOwedAtStart => 'المبلغ المستحق الابتدائي';

  @override
  String get creditOwedHelp =>
      'يُرجى إدخال رصيد آخر كشف حساب. كل مصروف بالبطاقة يزيد المستحق عليك، وتحويل المال إليها يسدده.';

  @override
  String get creditAvailable => 'الائتمان المتاح';

  @override
  String get statementDay => 'يوم كشف الحساب';

  @override
  String get paymentDueDay => 'يوم استحقاق السداد';

  @override
  String dayOfEveryMonth(int day) {
    return 'اليوم $day من كل شهر';
  }

  @override
  String get dayOfMonthNote =>
      'في الأشهر التي لا تتضمن هذا اليوم، يُستخدم آخر يوم في الشهر.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يوم',
      many: 'بعد $days يومًا',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'تستحق خلال $days يوم',
      many: 'تستحق خلال $days يومًا',
      few: 'تستحق خلال $days أيام',
      two: 'تستحق خلال يومين',
      one: 'تستحق غدًا',
      zero: 'تستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'المستحق عليك $amount';
  }

  @override
  String get nextDueDate => 'تاريخ الاستحقاق التالي';

  @override
  String get payCredit => 'سداد البطاقة';

  @override
  String get archived => 'مؤرشفة';

  @override
  String get archiveWallet => 'أرشفة المحفظة';

  @override
  String get unarchiveWallet => 'استخدام هذه المحفظة مجددًا';

  @override
  String archiveWalletTitle(String name) {
    return 'أرشفة المحفظة $name؟';
  }

  @override
  String get archiveWalletMessage =>
      'تختفي المحفظة من قوائم الاختيار ولا تُحتسب في إجمالي رصيدك. وتبقى معاملاتها السابقة في السجلات والتقارير.\n\nتتوقف المعاملات المتكررة لهذه المحفظة. وعند استخدام المحفظة مجددًا، يلزم تشغيلها يدويًا.';

  @override
  String get archivedWalletNote =>
      'هذه المحفظة مؤرشفة، لذا لا يمكن إضافة معاملات إليها.';

  @override
  String get walletEditHint =>
      'سحب المقبض بجانب المحفظة يعيد الترتيب. وإيقاف المفتاح يستثني المحفظة من الإجمالي.';

  @override
  String get walletCategories => 'فئات المحفظة';

  @override
  String get walletCategoriesAll => 'تُستخدم كل الفئات';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة متوقفة',
      many: '$count فئة متوقفة',
      few: '$count فئات متوقفة',
      two: 'فئتان متوقفتان',
      one: 'فئة واحدة متوقفة',
      zero: 'لا فئات متوقفة',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'الفئات المتوقفة لا تظهر عند إضافة معاملة إلى هذه المحفظة. ولا تتغير المعاملات السابقة والتقارير.';

  @override
  String get turnAllOn => 'تشغيل الكل';

  @override
  String get turnAllOff => 'إيقاف الكل';

  @override
  String get categoryWallets => 'المحافظ التي تستخدمها';

  @override
  String get categoryWalletsHelp =>
      'عند إيقاف الفئة لمحفظة، لن تظهر عند إضافة معاملة إليها. ولا تتغير المعاملات السابقة والتقارير.';

  @override
  String get mergeCategory => 'دمج في فئة أخرى';

  @override
  String get mergeAction => 'دمج';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'دمج $source في $target؟';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تنتقل $count معاملة',
      many: 'تنتقل $count معاملة',
      few: 'تنتقل $count معاملات',
      two: 'تنتقل معاملتان',
      one: 'تنتقل معاملة واحدة',
      zero: 'تنتقل $count معاملة',
    );
    return '$_temp0 إلى $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تنتقل $count فئة فرعية',
      many: 'تنتقل $count فئة فرعية',
      few: 'تنتقل $count فئات فرعية',
      two: 'تنتقل فئتان فرعيتان',
      one: 'تنتقل فئة فرعية واحدة',
      zero: 'تنتقل $count فئة فرعية',
    );
    return '$_temp0 إلى $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تنتقل $count ميزانية',
      many: 'تنتقل $count ميزانية',
      few: 'تنتقل $count ميزانيات',
      two: 'تنتقل ميزانيتان',
      one: 'تنتقل ميزانية واحدة',
      zero: 'تنتقل $count ميزانية',
    );
    return '$_temp0 إلى $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تُزال $count ميزانية',
      many: 'تُزال $count ميزانية',
      few: 'تُزال $count ميزانيات',
      two: 'تُزال ميزانيتان',
      one: 'تُزال ميزانية واحدة',
      zero: 'تُزال $count ميزانية',
    );
    return '$_temp0 لأن لدى $target ميزانية لتلك الفترة بالفعل.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'ستُحذف الفئة $source. لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get noMergeTarget => 'لا توجد فئة من النوع نفسه للدمج فيها.';

  @override
  String get sortCategories => 'ترتيب';

  @override
  String get sortByName => 'حسب الاسم';

  @override
  String get sortByFrequency => 'الأكثر استخدامًا';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString معاملة',
      many: '$countString معاملة',
      few: '$countString معاملات',
      two: 'معاملتان',
      one: 'معاملة واحدة',
      zero: 'لا معاملات',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'رصيد نهاية اليوم';

  @override
  String get viewMode => 'طريقة العرض';

  @override
  String get viewByTransaction => 'حسب المعاملة';

  @override
  String get viewByCategory => 'حسب الفئة';

  @override
  String get viewCalendar => 'التقويم';

  @override
  String get calendarTitle => 'تقويم المعاملات';

  @override
  String get calendarDayEmpty => 'لا توجد معاملات في هذا اليوم.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'خانات الأيام تعرض $currency فقط. النقر على يوم يعرض كل معاملاته.';
  }

  @override
  String get advancedSearch => 'بحث متقدم';

  @override
  String get searchResults => 'نتائج البحث';

  @override
  String get searchResetFilters => 'إعادة تعيين';

  @override
  String get allCategoriesOption => 'كل الفئات';

  @override
  String get amountFrom => 'المبلغ من';

  @override
  String get amountTo => 'المبلغ إلى';

  @override
  String get anyDate => 'أي مبلغ';

  @override
  String get amountRangeInvalid =>
      'يجب ألا يتجاوز المبلغ الأدنى المبلغ الأعلى.';

  @override
  String get searchNothingFound =>
      'لا توجد معاملات مطابقة. يُرجى تجربة شروط أقل.';

  @override
  String get searchTotalsNote =>
      'الوارد والصادر لا يشملان التحويلات وعمليات ضبط الرصيد والمعاملات المستثناة من التقارير.';

  @override
  String get duplicateTitle => 'تكرار المعاملة';

  @override
  String get duplicateNotCopied => 'لا تُنسخ الصور وتاريخ الاستحقاق.';

  @override
  String get duplicateEditFirst => 'التعديل قبل الحفظ';

  @override
  String get duplicateDone => 'تم تكرار المعاملة';

  @override
  String duplicateDoneOn(String date) {
    return 'تاريخ المعاملة الجديدة $date.';
  }

  @override
  String get viewAction => 'عرض';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get photos => 'الصور';

  @override
  String photosHelp(int max) {
    return 'إيصالات، فواتير... بحد أقصى $max من الصور.';
  }

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromLibrary => 'اختيار من المعرض';

  @override
  String get photoOpenFailed =>
      'تعذر فتح الكاميرا أو المعرض. يُرجى التحقق من أذونات التطبيق في إعدادات الجهاز.';

  @override
  String photoUnsupported(int size) {
    return 'لا يمكن استخدام هذه الصورة. يُرجى اختيار JPG أو PNG أو WebP أقل من $size ميغابايت.';
  }

  @override
  String get photoLoadFailed => 'لم تُحمَّل الصورة';

  @override
  String photoCounter(int index, int total) {
    return 'الصورة $index/$total';
  }

  @override
  String get budgetScopeTitle => 'تشمل الميزانية';

  @override
  String get budgetScopeTotalHelp => 'كل الإنفاق في الفترة';

  @override
  String get budgetScopeCategoriesHelp => 'فئة أو أكثر تتشارك حدًا واحدًا';

  @override
  String get remainingCategories => 'الفئات المتبقية';

  @override
  String get budgetScopeRemainingHelp =>
      'الإنفاق في الفئات التي ليست لها ميزانية خاصة للفترة نفسها';

  @override
  String doneWithCount(int count) {
    return 'تم ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'ضمن $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'الميزانية \"$name\" موجودة بالفعل لـ $range. يمكنك تعديلها أو اختيار فئات أو فترة أخرى.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names و$count غيرها';
  }

  @override
  String get finishedBudgets => 'الميزانيات المنتهية';

  @override
  String get noFinishedBudgets =>
      'لا توجد ميزانيات منتهية بعد. تظهر الميزانيات هنا عند انتهاء فترتها.';

  @override
  String get firstDayOfMonthLabel => 'أول يوم في الشهر';

  @override
  String get firstDayOfMonthHelp =>
      'يمكنك اختيار يوم استلام راتبك ليمتد \"هذا الشهر\" من ذلك اليوم إلى اليوم الذي يسبقه في الشهر التالي. يُطبَّق على النظرة العامة والمعاملات والتقارير والميزانيات الجديدة على هذا الجهاز. وتحتفظ الميزانيات الحالية بفترتها.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متوسط آخر $count شهر',
      many: 'متوسط آخر $count شهرًا',
      few: 'متوسط آخر $count أشهر',
      two: 'متوسط الشهرين السابقين',
      one: 'متوسط الشهر السابق',
      zero: 'متوسط $count شهر سابق',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'الشهر السابق';

  @override
  String get byMemberTitle => 'حسب العضو';

  @override
  String get byMemberMe => 'أنت';

  @override
  String get bills => 'الفواتير';

  @override
  String get billAdd => 'إضافة فاتورة';

  @override
  String get billEdit => 'تعديل الفاتورة';

  @override
  String get billEmpty => 'لا توجد فواتير بعد';

  @override
  String get billExplanation =>
      'الكهرباء والماء والإنترنت والرسوم الدراسية... يصلك تذكير عند استحقاق الفاتورة، ولا تُسجَّل إلا عند النقر على \"دفع\".';

  @override
  String get billOverdue => 'متأخر';

  @override
  String get billDueSoon => 'مستحقة خلال 7 أيام';

  @override
  String get billLater => 'القادمة';

  @override
  String get billFinished => 'منتهية';

  @override
  String get billPay => 'دفع';

  @override
  String get billSkip => 'تخطي هذه الفترة';

  @override
  String billSkipTitle(String date) {
    return 'تخطي فترة $date؟';
  }

  @override
  String get billSkipMessage =>
      'تنتقل الفاتورة إلى فترتها التالية ولا يُسجَّل أي مصروف.';

  @override
  String get billFinish => 'إنهاء الفاتورة';

  @override
  String get billResume => 'استئناف الفاتورة';

  @override
  String get billDeleteTitle => 'حذف الفاتورة؟';

  @override
  String billDeleteMessage(String name) {
    return 'حذف \"$name\"؟ تبقى الدفعات المسجلة ضمن معاملاتك.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'الاستحقاق $date، $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يوم',
      many: 'متأخر $days يومًا',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
      zero: 'غير متأخر',
    );
    return '$_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'آخر فترة مكتملة: $date';
  }

  @override
  String get billFirstDue => 'أول تاريخ استحقاق';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فاتورة للدفع',
      many: '$count فاتورة للدفع',
      few: '$count فواتير للدفع',
      two: 'فاتورتان للدفع',
      one: 'فاتورة واحدة للدفع',
      zero: 'لا فواتير للدفع',
    );
    return '$_temp0';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor، تذكير بدفع $amount ($category) من $wallet. يمكنك تغيير المبلغ في كل مرة تدفع فيها.';
  }

  @override
  String billActionFailed(String message) {
    return 'لم ينجح ذلك: $message';
  }

  @override
  String get exportFile => 'تصدير إلى CSV/Excel';

  @override
  String get exportTitle => 'تصدير المعاملات';

  @override
  String get exportRange => 'النطاق الزمني';

  @override
  String get exportAllTime => 'كل الأوقات';

  @override
  String get exportLastMonth => 'الشهر الماضي';

  @override
  String get exportThisYear => 'هذه السنة';

  @override
  String get exportCustomRange => 'مخصص';

  @override
  String get exportType => 'نوع المعاملة';

  @override
  String get exportAllTypes => 'الكل';

  @override
  String get exportFormat => 'التنسيق';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستُصدَّر $count معاملة',
      many: 'ستُصدَّر $count معاملة',
      few: 'ستُصدَّر $count معاملات',
      two: 'ستُصدَّر معاملتان',
      one: 'ستُصدَّر معاملة واحدة',
      zero: 'لن تُصدَّر أي معاملة',
    );
    return '$_temp0.';
  }

  @override
  String get exportNothing => 'لا توجد معاملات مطابقة لهذا الاختيار.';

  @override
  String get exportTypeNote =>
      'لا تُدرج التحويلات وعمليات ضبط الرصيد إلا مع \"الكل\".';

  @override
  String get exportOfflineNote =>
      'لا يوجد اتصال، لذا يتضمن الملف البيانات الموجودة على هذا الجهاز فقط.';

  @override
  String get exportAction => 'تصدير';

  @override
  String exportFailed(String message) {
    return 'تعذر التصدير: $message';
  }

  @override
  String get widgetAdd => 'إضافة معاملة';

  @override
  String get agree => 'موافقة';

  @override
  String get send => 'إرسال';

  @override
  String get skip => 'تخطي';

  @override
  String get viewPlans => 'عرض الباقات';

  @override
  String get aiUnavailable =>
      'هذه الميزة غير متاحة. يُرجى التحقق من الاتصال والمحاولة لاحقًا.';

  @override
  String get aiNeedsPremium =>
      'يتطلب مسح الإيصالات والمساعد الذكي باقة Premium.';

  @override
  String get aiConsentTitle => 'إرسال البيانات إلى خدمة ذكاء اصطناعي';

  @override
  String get aiConsentBody =>
      'لاستخدام هذه الميزة، يرسل التطبيق صور الإيصالات التي تمسحها وأسئلتك والأرقام ذات الصلة من سجلاتك (المبالغ والفئات والملاحظات وأسماء المحافظ وأسماء من تقترض منهم أو تقرضهم) إلى خدمة الذكاء الاصطناعي Claude التي تديرها Anthropic في الولايات المتحدة.\n\nلا يخزّن خادم التطبيق المحادثة. وقد تحتفظ Anthropic بالبيانات لمدة تصل إلى 30 يومًا.\n\nيمكنك إيقاف ذلك في أي وقت من الإعدادات.';

  @override
  String get aiConsentSetting => 'إرسال البيانات إلى الذكاء الاصطناعي';

  @override
  String get aiConsentOn => 'مسموح';

  @override
  String get aiConsentOff => 'غير مسموح';

  @override
  String get aiConsentRevoke =>
      'يتوقف مسح الإيصالات والمساعد عن العمل إلى أن توافق مجددًا.';

  @override
  String get turnOff => 'إيقاف';

  @override
  String get scanReceipt => 'مسح إيصال';

  @override
  String get readingReceipt => 'جارٍ قراءة الإيصال...';

  @override
  String get receiptNoAmount =>
      'المبلغ في الإيصال غير مقروء. يُرجى إدخاله يدويًا.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'الإيصال بعملة $currency وليست لديك محفظة $currency. المبلغ الأصلي في الملاحظة؛ يُرجى إدخال المبلغ المحوَّل.';
  }

  @override
  String get assistant => 'المساعد الذكي';

  @override
  String get assistantIntro =>
      'يمكنك السؤال عن إنفاقك بكلمات بسيطة. المساعد يقرأ سجلاتك فقط، ولا يضيف أو يغيّر أي شيء.';

  @override
  String get assistantSampleTop => 'ما أكثر شيء أنفقت عليه هذا الشهر؟';

  @override
  String get assistantSampleCompare => 'أين أنفق أكثر من الشهر الماضي؟';

  @override
  String get assistantSampleBudget => 'أي الميزانيات توشك على النفاد؟';

  @override
  String get assistantHint => 'كتابة سؤال';

  @override
  String get assistantThinking => 'جارٍ الاطلاع على سجلاتك...';

  @override
  String get assistantDisclaimer =>
      'قد يخطئ الذكاء الاصطناعي. يُرجى التحقق من الأرقام المهمة.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يتبقى $count سؤال',
      many: 'يتبقى $count سؤالًا',
      few: 'تتبقى $count أسئلة',
      two: 'يتبقى سؤالان',
      one: 'يتبقى سؤال واحد',
      zero: 'لم تتبقَّ أسئلة',
    );
    return '$_temp0 اليوم.';
  }

  @override
  String get bankInbox => 'المعاملات البنكية';

  @override
  String bankItemsWaiting(int count) {
    return 'معاملات بنكية للمراجعة: $count';
  }

  @override
  String get bankInboxEmpty =>
      'لا شيء للمراجعة. عندما يبلّغ بنكك عن مال وارد أو صادر، سيظهر هنا لتأكيده.';

  @override
  String get bankRecord => 'تسجيل';

  @override
  String get bankMaybeRecorded => 'يوجد المبلغ نفسه في سجلاتك لهذا اليوم.';

  @override
  String get bankNeedsVndWallet => 'تلزم محفظة VND غير مرتبطة بعد.';

  @override
  String get bankReadTitle => 'قراءة إشعارات البنوك';

  @override
  String get bankReadSubtitle => 'تتم المعالجة على هذا الجهاز';

  @override
  String get bankReadDisclosure =>
      'سيقرأ التطبيق إشعارات تطبيقات البنوك والمحافظ الإلكترونية لرصد المال الوارد والصادر، حتى عندما يكون التطبيق مغلقًا.\n\nتبقى الإشعارات على هذا الجهاز ولا تُرسَل إلى الخادم أبدًا. لا يحتفظ التطبيق بالإشعارات التي تتضمن رموز OTP ويتجاهل التطبيقات الأخرى.\n\nفي الشاشة التالية، يجب تفعيل هذا التطبيق في قائمة Android.';

  @override
  String get bankReadOffTitle => 'إيقاف قراءة الإشعارات';

  @override
  String get bankReadOffBody =>
      'ستُحذف بنود الإشعارات التي لم تسجلها. وتبقى المعاملات المسجلة.';

  @override
  String get bankLinks => 'روابط البنوك';

  @override
  String get bankLinksSubtitle => 'استلام المعاملات عبر SePay';

  @override
  String get bankLinkIntro =>
      'SePay خدمة تتابع تغيرات الرصيد. تفتح حسابًا لديها وتربط بنكك هناك. لا يطلب هذا التطبيق كلمة مرور بنكك ولا يراها أبدًا.';

  @override
  String get bankLinkAdd => 'ربط محفظة';

  @override
  String get bankLinkPickWallet => 'محفظة الحساب البنكي';

  @override
  String get bankLinkWaiting => 'لم تُستلم أي معاملات بعد';

  @override
  String bankLinkLast(String date) {
    return 'آخر استلام: $date';
  }

  @override
  String get bankLinkNewKey => 'مفتاح جديد';

  @override
  String get bankLinkNewKeyConfirm =>
      'يتوقف المفتاح القديم عن العمل. يجب لصق المفتاح الجديد في SePay لمواصلة استلام المعاملات.';

  @override
  String get bankLinkRemove => 'إلغاء الربط';

  @override
  String get bankLinkRemoveConfirm =>
      'ستُزال البنود التي لم تسجلها لهذه المحفظة. وتبقى المعاملات المسجلة.';

  @override
  String get bankLinkStep1 => 'إنشاء حساب على sepay.vn وإضافة حسابك البنكي.';

  @override
  String get bankLinkStep2 =>
      'فتح WebHooks وإضافة webhook واختيار كل من الوارد والصادر.';

  @override
  String get bankLinkStep3 => 'لصق العنوان أدناه كرابط URL للاستدعاء.';

  @override
  String get bankLinkStep4 => 'اختيار مصادقة API Key ولصق المفتاح أدناه.';

  @override
  String get bankLinkUrl => 'عنوان Webhook';

  @override
  String get bankLinkKey => 'المفتاح';

  @override
  String get bankLinkKeyOnce =>
      'يُعرض المفتاح مرة واحدة فقط. يمكن لمن يملكه إرسال بنود مزيفة إلى قائمة المراجعة، لذا يجب الحفاظ على سريته.';

  @override
  String get bankNeedsWallet => 'تلزم محفظة VND لتسجيل هذا.';

  @override
  String get errorUnexpected => 'حدث خطأ ما. يُرجى المحاولة مجددًا.';

  @override
  String get errorTimeout =>
      'استغرق الخادم وقتًا طويلًا للرد. يُرجى التحقق من الاتصال والمحاولة مجددًا.';

  @override
  String get errorOffline =>
      'تعذر الوصول إلى الخادم. يُرجى التحقق من الاتصال والمحاولة مجددًا.';

  @override
  String get errorCancelled => 'أُلغي الطلب.';

  @override
  String get errorInsecure => 'الاتصال بالخادم غير آمن.';

  @override
  String get errorDeviceLimit => 'وصلت إلى الحد الأقصى لعدد الأجهزة في باقتك.';

  @override
  String get errorBadRequest => 'بعض المعلومات غير صالحة.';

  @override
  String get errorSessionExpired => 'انتهت جلستك. يُرجى تسجيل الدخول مجددًا.';

  @override
  String get errorForbidden => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get errorNotFound => 'لم يُعثر على شيء.';

  @override
  String get errorConflict => 'هذا موجود بالفعل.';

  @override
  String get errorServer => 'يواجه الخادم مشكلة. يُرجى المحاولة لاحقًا.';

  @override
  String get typeDebt => 'قرض';

  @override
  String get typeTransferOut => 'تحويل صادر';

  @override
  String get typeTransferIn => 'تحويل وارد';

  @override
  String get transferInTitle => 'تحويل مستلم';

  @override
  String transferTo(String wallet) {
    return 'إلى $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'من $wallet';
  }

  @override
  String get periodFuture => 'القادمة';

  @override
  String get periodThisQuarter => 'هذا الربع';

  @override
  String get periodLastQuarter => 'الربع الماضي';

  @override
  String get periodLastYear => 'السنة الماضية';

  @override
  String get modeDay => 'حسب اليوم';

  @override
  String get modeWeek => 'حسب الأسبوع';

  @override
  String get modeMonth => 'حسب الشهر';

  @override
  String get modeQuarter => 'حسب الربع';

  @override
  String get modeYear => 'حسب السنة';

  @override
  String get modeCustom => 'نطاق مخصص';

  @override
  String get periodAll => 'كل الأوقات';

  @override
  String get freqDaily => 'يوميًا';

  @override
  String get freqWeekly => 'أسبوعيًا';

  @override
  String get freqBiweekly => 'كل أسبوعين';

  @override
  String get freqMonthly => 'شهري';

  @override
  String get freqQuarterly => 'كل ربع سنة';

  @override
  String get freqYearly => 'سنويًا';

  @override
  String get reminderTypeGoal => 'هدف';

  @override
  String get unknownDevice => 'جهاز بلا اسم';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count يوم',
      many: 'قبل $count يومًا',
      few: 'قبل $count أيام',
      two: 'قبل يومين',
      one: 'قبل يوم واحد',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count شهر',
      many: 'قبل $count شهرًا',
      few: 'قبل $count أشهر',
      two: 'قبل شهرين',
      one: 'قبل شهر واحد',
      zero: 'هذا الشهر',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'حساب بنكي';

  @override
  String get walletTypeSavingsLabel => 'مدخرات';

  @override
  String get allWalletsScope => 'كل المحافظ';

  @override
  String get transactionsLoadFailed => 'تعذر تحميل المعاملات';

  @override
  String get notificationChannel => 'الإشعارات';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get noNotificationsYet => 'لا توجد إشعارات بعد';

  @override
  String get notificationsExplanation =>
      'ستظهر هنا التذكيرات والفواتير والميزانيات والتغييرات في المحافظ المشتركة.';

  @override
  String get couldNotLoadNotifications => 'تعذر تحميل الإشعارات';

  @override
  String get unreadLabel => 'غير مقروء';

  @override
  String get csvType => 'النوع';

  @override
  String get csvCurrency => 'العملة';

  @override
  String get importBadDate => 'تعذرت قراءة التاريخ';

  @override
  String get importBadAmount => 'تعذرت قراءة المبلغ';

  @override
  String get importZeroAmount => 'المبلغ يساوي 0';

  @override
  String get importAmountTooLarge => 'المبلغ كبير جدًا';

  @override
  String get importEmptyFile => 'الملف فارغ.';

  @override
  String get importFileTooLarge =>
      'الملف كبير جدًا (10 ميغابايت كحد أقصى). يُرجى تقسيمه إلى ملفات أصغر.';

  @override
  String get importNoData => 'لا توجد بيانات في الملف.';

  @override
  String get importBadEncoding =>
      'تعذرت قراءة النص في هذا الملف. يُرجى حفظه مجددًا بصيغة .xlsx أو “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'لا يمكن قراءة ملفات Excel القديمة (.xls) والملفات المحمية بكلمة مرور. يُرجى فتح الملف في Excel وحفظه بصيغة .xlsx أو .csv.';

  @override
  String get importBadExcel =>
      'تعذرت قراءة ملف Excel هذا. يُرجى فتحه في Excel وحفظه مجددًا.';

  @override
  String get importExcelTooLarge =>
      'ملف Excel كبير جدًا. يُرجى تقسيمه إلى ملفات أصغر.';

  @override
  String get importExcelNoData => 'لا توجد بيانات في ملف Excel.';

  @override
  String importColumn(int number) {
    return 'العمود $number';
  }

  @override
  String get uncategorized => 'غير مصنف';

  @override
  String get importBalanceNote => 'تصحيح الرصيد للملف المستورد';

  @override
  String importWrongCurrency(String from, String to) {
    return 'لا يمكن استيراد $from إلى محفظة $to';
  }

  @override
  String get categoryInUse =>
      'هذه الفئة مستخدمة، لذا لا يمكن حذفها. يمكنك إخفاؤها بدلًا من ذلك.';

  @override
  String get categoryPendingSync =>
      'بعض معاملات هذه الفئة لم تُرفع بعد. يُرجى التحقق من الاتصال والمحاولة مجددًا.';

  @override
  String get googleNotConfigured =>
      'تسجيل الدخول عبر Google غير مُعد على الويب.';

  @override
  String get googleNoToken => 'لم تؤكد Google هويتك. يُرجى المحاولة مجددًا.';

  @override
  String get reminderNotFound => 'لم يُعثر على التذكير.';

  @override
  String get recurringNeedsWallet => 'يُرجى اختيار محفظة للمعاملة المتكررة.';

  @override
  String get recurringNotFound => 'لم يُعثر على المعاملة المتكررة.';

  @override
  String get walletNotFound => 'هذه المحفظة غير موجودة على هذا الجهاز.';

  @override
  String get budgetNotFound => 'هذه الميزانية غير موجودة على هذا الجهاز.';

  @override
  String get perkWallets => 'المحافظ';

  @override
  String get perkDevices => 'الأجهزة';

  @override
  String get perkCategories => 'إنشاء فئات المصروفات الخاصة بك';

  @override
  String get perkAi => 'مسح الإيصالات والمساعد الذكي';

  @override
  String get upgradeToPremium => 'الترقية إلى Premium';

  @override
  String get premiumPlan => 'باقة Premium';

  @override
  String get purchaseFailed =>
      'تعذّر إتمام الشراء. إذا لم يُخصم منك أي مبلغ، فحاول مرة أخرى.';

  @override
  String get purchasePending =>
      'ينتظر Google Play الدفع. ستُفتح باقتك بعد إتمامه.';

  @override
  String get purchaseNotConfirmed =>
      'تعذّر الوصول إلى الخادم. إذا كنت قد دفعت، فستُفتح باقتك عند عودة الاتصال.';

  @override
  String get noPurchaseToRestore =>
      'لم يُعثر على باقة مشتراة بحساب Google هذا.';

  @override
  String get subscribePlan => 'اشتراك';

  @override
  String pricePerMonth(String price) {
    return '$price شهريًا';
  }

  @override
  String pricePerYear(String price) {
    return '$price سنويًا';
  }

  @override
  String get planAutoRenews =>
      'تتجدد الباقة تلقائيًا عبر Google Play حتى تلغيها. يمكنك الإلغاء في أي وقت من Google Play.';

  @override
  String get restorePurchase => 'استعادة الشراء';

  @override
  String get manageInGooglePlay => 'إدارة الباقة في Google Play';

  @override
  String get changePlan => 'تغيير الباقة';

  @override
  String get changePlanNote =>
      'يحصّل Google Play ثمن الباقة الجديدة فورًا ويضيف إليها المدة المتبقية من باقتك الحالية. ولن تتجدد باقتك الحالية بعد ذلك.';

  @override
  String get planOnOtherGoogleAccount =>
      'باقتك الحالية ليست على حساب Google هذا. انتقل إلى حساب Google الذي اشتريتها به ثم حاول مرة أخرى.';

  @override
  String get deleteAccountKeepsPlan =>
      'حذف الحساب لا يلغي باقتك في Google Play. ألغِها هناك أولًا حتى لا يُخصم منك مرة أخرى.';
}
