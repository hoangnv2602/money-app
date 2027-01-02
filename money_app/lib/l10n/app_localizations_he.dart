// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'טוב לראות אותך שוב';

  @override
  String get loginCreateAccount => 'יצירת חשבון חדש';

  @override
  String get loginSubtitleLogin => 'התחברות לניהול הכספים שלך';

  @override
  String get loginSubtitleRegister => 'הרשמה כדי להתחיל';

  @override
  String get fullName => 'שם מלא';

  @override
  String get pleaseEnterFullName => 'יש להזין שם מלא';

  @override
  String get email => 'דוא״ל';

  @override
  String get pleaseEnterEmail => 'יש להזין כתובת דוא״ל';

  @override
  String get pleaseEnterValidEmail => 'יש להזין כתובת דוא״ל תקינה';

  @override
  String get password => 'סיסמה';

  @override
  String get pleaseEnterPassword => 'יש להזין סיסמה';

  @override
  String get passwordTooShort => 'הסיסמה חייבת להכיל לפחות 6 תווים';

  @override
  String get login => 'התחברות';

  @override
  String get createAccount => 'יצירת חשבון';

  @override
  String get or => 'או';

  @override
  String get continueWithGoogle => 'המשך עם Google';

  @override
  String get noAccountYetRegister => 'אין לך חשבון? להרשמה';

  @override
  String get alreadyHaveAccountLogin => 'כבר יש לך חשבון? להתחברות';

  @override
  String get language => 'שפה';

  @override
  String get chooseLanguage => 'בחירת שפה';

  @override
  String get chooseWallet => 'בחירת ארנק';

  @override
  String get noWalletsYetCreateOne => 'אין עדיין ארנקים. קודם צריך ליצור ארנק!';

  @override
  String get note => 'הערה';

  @override
  String get enterNote => 'הזנת הערה';

  @override
  String get chooseCategory => 'בחירת קטגוריה';

  @override
  String get tabExpense => 'הוצאה';

  @override
  String get tabIncome => 'הכנסה';

  @override
  String get tabDebt => 'חוב';

  @override
  String get otherGroup => 'אחר';

  @override
  String get noCategoriesForThisType => 'אין עדיין קטגוריות מסוג זה';

  @override
  String noCategoriesMatching(String keyword) {
    return 'אין קטגוריות שתואמות ל-\"$keyword\"';
  }

  @override
  String get search => 'חיפוש';

  @override
  String get account => 'חשבון';

  @override
  String get reload => 'טעינה מחדש';

  @override
  String get manageAccount => 'ניהול החשבון';

  @override
  String get savingsGoals => 'יעדי חיסכון';

  @override
  String get reminders => 'תזכורות';

  @override
  String get loggedInDevices => 'מכשירים מחוברים';

  @override
  String get changePassword => 'שינוי סיסמה';

  @override
  String get theme => 'ערכת נושא';

  @override
  String get themeLight => 'בהיר';

  @override
  String get support => 'תמיכה';

  @override
  String get aboutUs => 'אודות';

  @override
  String get logout => 'התנתקות';

  @override
  String appVersion(String version) {
    return 'גרסה $version';
  }

  @override
  String get defaultUserName => 'משתמש';

  @override
  String get freeAccountUpgrade => 'חשבון חינמי';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · עד $until';
  }

  @override
  String get myWallets => 'הארנקים שלי';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ארנקים',
      two: 'שני ארנקים',
      one: 'ארנק אחד',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'פרטי החשבון';

  @override
  String fullNameValue(String name) {
    return 'שם מלא: $name';
  }

  @override
  String emailValue(String email) {
    return 'דוא״ל: $email';
  }

  @override
  String get close => 'סגירה';

  @override
  String get currentPassword => 'סיסמה נוכחית';

  @override
  String get newPasswordMinLength => 'סיסמה חדשה (לפחות 6 תווים)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'אחרי השינוי אפשר לבחור לנתק את שאר המכשירים המחוברים.';

  @override
  String get logoutAllDevicesTitle => 'לנתק מכשירים אחרים?';

  @override
  String get logoutAllDevicesQuestion =>
      'לנתק את כל שאר המכשירים שמחוברים כרגע?';

  @override
  String get keepAllDevicesLoggedIn => 'לא, להשאיר מחוברים';

  @override
  String get logoutAllDevicesConfirm => 'ניתוק כולם';

  @override
  String get cancel => 'ביטול';

  @override
  String get change => 'שינוי';

  @override
  String get logoutConfirmMessage => 'להתנתק מהמכשיר הזה?';

  @override
  String get registerTitle => 'הרשמה';

  @override
  String get confirmPassword => 'אימות סיסמה';

  @override
  String get pleaseConfirmPassword => 'יש להזין שוב את הסיסמה';

  @override
  String get passwordsDoNotMatch => 'הסיסמאות אינן תואמות';

  @override
  String get navOverview => 'סקירה';

  @override
  String get navTransactions => 'תנועות';

  @override
  String get navBudget => 'תקציב';

  @override
  String get navTransactionSingular => 'תנועה';

  @override
  String get transfer => 'העברה';

  @override
  String get recurringShort => 'חוזרות';

  @override
  String get addNew => 'הוספה';

  @override
  String get couldNotLoadOverview => 'לא ניתן לטעון את נתוני הסקירה';

  @override
  String get retry => 'ניסיון חוזר';

  @override
  String get totalBalance => 'יתרה כוללת';

  @override
  String totalBalanceExcluding(int count) {
    return 'יתרה כוללת (ללא ארנקים מוסתרים: $count)';
  }

  @override
  String get totalBalanceHelpText => 'זו היתרה הכוללת של כל הארנקים שלך.';

  @override
  String viewAllCount(int count) {
    return 'הצגת הכול ($count)';
  }

  @override
  String get noWalletsYet => 'אין עדיין ארנקים';

  @override
  String get notEnoughDataThisMonth => 'אין מספיק נתונים לניתוח החודש';

  @override
  String get totalExpense => 'סך ההוצאות';

  @override
  String totalSpentValue(String amount) {
    return 'סך הכול הוצאת: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'חודש $month/$year';
  }

  @override
  String get average => 'ממוצע';

  @override
  String perDayValue(String amount) {
    return '$amount/יום';
  }

  @override
  String get viewDetails => 'הצגת פרטים';

  @override
  String get noPreviousMonthToCompare => 'אין חודש קודם להשוואה';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% לעומת החודש הקודם';
  }

  @override
  String get spendingInsight => 'תובנות החודש';

  @override
  String get previousPeriod => 'התקופה הקודמת';

  @override
  String get nextPeriod => 'התקופה הבאה';

  @override
  String get choosePeriod => 'בחירת תקופה';

  @override
  String get spendingInsightHelpText =>
      'הקטגוריה עם ההוצאה הגבוהה ביותר החודש, ההוצאה היומית הממוצעת והשוואה לחודש הקודם.';

  @override
  String get reportThisMonth => 'דוח החודש';

  @override
  String reportForMonth(int month, int year) {
    return 'דוח ל-$month/$year';
  }

  @override
  String get viewReport => 'הצגת הדוח';

  @override
  String get totalSpentLabel => 'סך ההוצאות';

  @override
  String get totalIncome => 'סך ההכנסות';

  @override
  String get reportPageTitle => 'דוח';

  @override
  String get netIncomeLabel => 'הכנסה נטו';

  @override
  String get viewDetailsAction => 'הצגת פרטים';

  @override
  String get netIncomeDetailTitle => 'פירוט הכנסה נטו';

  @override
  String get expenseDetailTitle => 'פירוט הוצאות';

  @override
  String get incomeDetailTitle => 'פירוט הכנסות';

  @override
  String reportExcludedNote(int count) {
    return 'היתרה אינה כוללת ארנקים שהוחרגו מהסך הכול ($count). ההכנסות וההוצאות כן כוללות את כל הארנקים.';
  }

  @override
  String get incomeShortLabel => 'הכנסה';

  @override
  String get expenseShortLabel => 'הוצאה';

  @override
  String get reportByGroupLabel => 'דוח לפי קבוצה';

  @override
  String get viewGroupReportAction => 'הצגת הדוח לפי קבוצה';

  @override
  String get debtLabel => 'חוב';

  @override
  String get lendLabel => 'הלוואות';

  @override
  String get otherShortLabel => 'אחר';

  @override
  String get chooseWalletScopeTitle => 'בחירת היקף';

  @override
  String get reportHelpMessage =>
      'הנתונים מבוססים על התנועות שנרשמו במכשיר הזה, לתקופה ולארנקים שנבחרו למעלה. כסף שלווית נחשב הכנסה, והחזרים והלוואות שנתת נחשבים הוצאה, כי שניהם משנים את היתרה בפועל בארנק.';

  @override
  String get noDataForPeriod => 'לא נרשמו תנועות בתקופה הזו';

  @override
  String get chooseGroupLabel => 'בחירת קבוצה';

  @override
  String get chooseGroupToViewReport => 'יש לבחור קבוצה כדי לראות את הדוח שלה';

  @override
  String get dailyAverageLabel => 'ממוצע יומי';

  @override
  String get compareToThreeMonthsAvgLabel => 'השוואה לממוצע של 3 חודשים';

  @override
  String get showAction => 'הצגה';

  @override
  String get hideAction => 'הסתרה';

  @override
  String get detailsTabLabel => 'פרטים';

  @override
  String get trendTabLabel => 'מגמה';

  @override
  String get transactionListLink => 'רשימת תנועות';

  @override
  String get overspent => 'חריגה';

  @override
  String get remainingThisMonth => 'נשאר החודש';

  @override
  String get noIncomeRecordedThisMonth => 'לא נרשמו הכנסות החודש';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'הוצאת $percent% מההכנסות';
  }

  @override
  String get quickActions => 'פעולות מהירות';

  @override
  String get goals => 'יעדים';

  @override
  String get proPlan => 'תוכנית Pro';

  @override
  String get recentTransactions => 'תנועות אחרונות';

  @override
  String get viewAll => 'הצגת הכול';

  @override
  String get noTransactionsYet => 'אין עדיין תנועות';

  @override
  String get topSpending => 'ההוצאות הגדולות';

  @override
  String get noExpensesThisMonth => 'לא נרשמו הוצאות החודש';

  @override
  String get countedTowardTotal => 'נכללים בסך הכול';

  @override
  String get notCountedTowardTotal => 'לא נכללים בסך הכול';

  @override
  String get done => 'סיום';

  @override
  String get edit => 'עריכה';

  @override
  String get grandTotal => 'סך הכול כללי';

  @override
  String get grandTotalHelpText =>
      'היתרה הכוללת של הארנקים שנכללים בסך הכול, ללא ארנקים שהחרגת. ארנקים במטבע זר מוצגים בנפרד כי האפליקציה אינה ממירה שערי חליפין.';

  @override
  String get addWallet => 'הוספת ארנק';

  @override
  String get linkService => 'קישור שירות';

  @override
  String deleteWalletTitle(String name) {
    return 'למחוק את \"$name\"?';
  }

  @override
  String get deleteWalletMessage =>
      'כל התנועות בארנק יימחקו יחד איתו ולא ניתן יהיה לשחזר אותן. העברות שכבר נשלחו לארנקים אחרים יישארו שם.';

  @override
  String get delete => 'מחיקה';

  @override
  String get addWalletTitle => 'הוספת ארנק';

  @override
  String get chooseWalletType => 'בחירת סוג ארנק';

  @override
  String get walletTypeCash => 'מזומן';

  @override
  String get walletTypeCashSubtitle => 'כסף מזומן';

  @override
  String get walletTypeBank => 'בנק';

  @override
  String get walletTypeBankSubtitle => 'חשבון בנק, כרטיס כספומט';

  @override
  String get walletTypeEWallet => 'ארנק דיגיטלי';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'ארנק חיסכון';

  @override
  String get walletTypeSavingsSubtitle => 'כסף בחיסכון';

  @override
  String get later => 'אחר כך';

  @override
  String get currencyLabel => 'מטבע';

  @override
  String get currencyListLoadError =>
      'לא ניתן לטעון את רשימת המטבעות. יש לבדוק את החיבור ולנסות שוב.';

  @override
  String get linkedBank => 'בנק מקושר';

  @override
  String get notLinked => 'לא מקושר';

  @override
  String get noNoteYet => 'אין עדיין הערה';

  @override
  String get excludeFromTotal => 'החרגה מהסך הכול';

  @override
  String get excludeFromTotalHelpText =>
      'החרגת הארנק מהיתרה הכוללת שמוצגת במסך הבית';

  @override
  String get action => 'פעולה';

  @override
  String get transferToAnotherWallet => 'העברה לארנק אחר';

  @override
  String get deleteWallet => 'מחיקת הארנק';

  @override
  String get currencyVnd => 'דונג וייטנאמי';

  @override
  String get currencyUsd => 'דולר אמריקאי';

  @override
  String get currencyEur => 'אירו';

  @override
  String get couldNotLoadGoals => 'לא ניתן לטעון את היעדים';

  @override
  String get addGoal => 'הוספת יעד';

  @override
  String get noGoalsYet => 'אין עדיין יעדים';

  @override
  String get goalExplanation =>
      'יעד הוא ארנק חיסכון עם סכום יעד. כשמכניסים אליו כסף היעד מתקדם אוטומטית, בלי פעולה נוספת.';

  @override
  String get createGoal => 'יצירת יעד';

  @override
  String get goalReached => 'היעד הושג 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'חסרים $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'באיחור של $days ימים',
      two: 'באיחור של יומיים',
      one: 'באיחור של יום אחד',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'נשארו $days ימים',
      two: 'נשארו יומיים',
      one: 'נשאר יום אחד',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'נדרשים $amount לחודש';
  }

  @override
  String get goalStatusCompleted => 'הושלם';

  @override
  String get goalStatusOverdue => 'באיחור';

  @override
  String get goalStatusInProgress => 'בתהליך';

  @override
  String get editWallet => 'עריכת הארנק';

  @override
  String addWalletTypeTitle(String type) {
    return 'הוספת $type';
  }

  @override
  String get walletName => 'שם הארנק';

  @override
  String get walletNameHint => 'למשל: מזומן';

  @override
  String get currentAmount => 'הסכום הנוכחי';

  @override
  String get initialBalance => 'יתרה התחלתית';

  @override
  String get chooseBank => 'בחירת בנק';

  @override
  String get goalTarget => 'יעד';

  @override
  String get endDate => 'תאריך סיום';

  @override
  String get noDeadlineSet => 'לא הוגדר תאריך יעד';

  @override
  String get excludeFromTotalHelpTextShort => 'החרגת הארנק מהיתרה הכוללת';

  @override
  String get save => 'שמירה';

  @override
  String get keypadDone => 'סיום';

  @override
  String get needAtLeastTwoWallets =>
      'צריך לפחות 2 ארנקים כדי להעביר כסף.\nקודם יש ליצור ארנק נוסף.';

  @override
  String get fromWallet => 'מארנק';

  @override
  String get transferFromWalletTitle => 'העברה מארנק';

  @override
  String get toWallet => 'לארנק';

  @override
  String get transferToWalletTitle => 'העברה לארנק';

  @override
  String get transferAmount => 'סכום להעברה';

  @override
  String get receivedAmount => 'סכום שהתקבל';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'שני הארנקים במטבעות שונים ($from → $to), לכן יש להזין את הסכום שהתקבל בפועל.';
  }

  @override
  String get transferDate => 'תאריך ההעברה';

  @override
  String get afterTransfer => 'אחרי ההעברה';

  @override
  String get balanceAdjustmentTitle => 'התאמת יתרה';

  @override
  String get currentBalanceLabel => 'יתרה נוכחית';

  @override
  String get actualBalanceLabel => 'יתרה בפועל';

  @override
  String get chooseWalletToAdjustTitle => 'בחירת ארנק להתאמה';

  @override
  String get balanceAlreadyMatchesMessage =>
      'היתרה כבר תואמת, אין צורך בהתאמה.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'היתרה תגדל ב-$amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'היתרה תקטן ב-$amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'היתרה הותאמה';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'לא ניתן להתאים את היתרה: $message';
  }

  @override
  String get duplicate => 'שכפול';

  @override
  String get deleteTransactionAction => 'מחיקת התנועה';

  @override
  String get deleteTransferConfirmMessage =>
      'למחוק את ההעברה? שני הצדדים יימחקו משני הארנקים.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'למחוק את \"$title\"? יתרת הארנק תחושב מחדש.';
  }

  @override
  String get editTransaction => 'עריכת תנועה';

  @override
  String get addTransaction => 'הוספת תנועה';

  @override
  String get chooseAccount => 'בחירת חשבון';

  @override
  String get amount => 'סכום';

  @override
  String get category => 'קטגוריה';

  @override
  String get allWallets => 'כל הארנקים';

  @override
  String get selectedWalletFallback => 'הארנק הנבחר';

  @override
  String get searchTransactionsTooltip => 'חיפוש תנועות';

  @override
  String get searchByNameNoteCategoryHint => 'חיפוש לפי שם, הערה, קטגוריה';

  @override
  String get closeSearchTooltip => 'סגירת החיפוש';

  @override
  String get optionsTooltip => 'אפשרויות';

  @override
  String get fromDate => 'מתאריך';

  @override
  String get toDate => 'עד תאריך';

  @override
  String get moneyIn => 'כסף נכנס';

  @override
  String get moneyOut => 'כסף יוצא';

  @override
  String get walletTransferRow => 'העברה בין ארנקים';

  @override
  String get transferMovedInsideTooltip =>
      'כסף שעבר בין הארנקים שלך.\nזו לא הכנסה או הוצאה, לכן זה לא נספר בשתי השורות שלמעלה.';

  @override
  String get transferFromOtherWalletTooltip =>
      'כסף שהועבר מארנק אחר שלך.\nזו לא הכנסה או הוצאה, לכן זה לא נספר בשתי השורות שלמעלה.';

  @override
  String get balanceAdjustmentRow => 'התאמת יתרה';

  @override
  String get balanceAdjustmentTooltip =>
      'יתרת הארנק תוקנה כדי להתאים למציאות.\nזו לא הכנסה או הוצאה, לכן זה לא נספר בשתי השורות שלמעלה.';

  @override
  String get viewByGroupMenuItem => 'הצגה לפי קבוצה';

  @override
  String get bulkDeleteMenuItem => 'מחיקת כמה תנועות';

  @override
  String get adjustBalanceMenuItem => 'התאמת יתרה';

  @override
  String get syncWalletMenuItem => 'סנכרון הארנק';

  @override
  String get syncWalletSuccessLog => 'סונכרן';

  @override
  String syncWalletFailedLog(String message) {
    return 'הסנכרון נכשל: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'נבחרו: $count';
  }

  @override
  String get cancelSelectionTooltip => 'ביטול הבחירה';

  @override
  String get deleteSelectedAction => 'מחיקה';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תנועות',
      two: 'שתי תנועות',
      one: 'תנועה אחת',
    );
    return 'למחוק $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'יתרות הארנקים יחושבו מחדש. אם נבחרה העברה, יימחק גם הצד התואם שלה בארנק השני.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'מחיקת $failed/$total תנועות נכשלה: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'נמחקו $count תנועות',
      two: 'נמחקו שתי תנועות',
      one: 'נמחקה תנועה אחת',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'בחירה מרובה';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'אין תנועות טעונות שתואמות ל-\"$keyword\"';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'תנועות טעונות שתואמות ל-\"$keyword\": $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'נספרות רק תנועות ב-$currency. ארנקים ב-$walletNames לא נכללים כאן.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'יתרת $name';
  }

  @override
  String get balanceLabel => 'יתרה';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ארנקים מוסתרים',
      two: 'שני ארנקים מוסתרים',
      one: 'ארנק מוסתר אחד',
    );
    return 'יתרה (כולל $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'לא ניתן לטעון את התנועות';

  @override
  String noTransactionsInPeriod(String period) {
    return 'אין תנועות ב-\"$period\"';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'אין תנועות שתואמות ל-\"$keyword\"';
  }

  @override
  String transferToWalletName(String name) {
    return 'אל $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'מאת $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'כל התנועות מוצגות ($count)';
  }

  @override
  String get noWalletsShort => 'אין עדיין ארנקים';

  @override
  String get allWalletsSubtitle => 'איחוד התנועות מכל הארנקים שלך';

  @override
  String get budgetTitle => 'תקציב';

  @override
  String get previousMonth => 'החודש הקודם';

  @override
  String get nextMonth => 'החודש הבא';

  @override
  String monthSlashYear(int month, int year) {
    return 'חודש $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'לא ניתן לטעון את התקציבים';

  @override
  String get noBudgetsYet => 'אין עדיין תקציבים';

  @override
  String get createBudgetToTrackSpending =>
      'אפשר ליצור תקציב למעקב אחרי ההוצאות';

  @override
  String get createBudget => 'יצירת תקציב';

  @override
  String get spentLabel => 'הוצא';

  @override
  String get overLimit => 'חריגה';

  @override
  String get remaining => 'נשאר';

  @override
  String get deleteBudgetTitle => 'מחיקת התקציב';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'למחוק את המגבלה \"$name\"?';
  }

  @override
  String get overallTotal => 'סך הכול כללי';

  @override
  String get editBudget => 'עריכת תקציב';

  @override
  String get addBudget => 'הוספת תקציב';

  @override
  String get lockedFieldsNote =>
      'לא ניתן לשנות את הקטגוריה והתקופה אחרי היצירה. כדי לשנות אותן יש למחוק את התקציב וליצור חדש.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'כבר יש תקציב כללי לתקופה $range. כדאי לערוך אותו במקום ליצור חדש.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'תקציב לקטגוריה $category כבר חופף לתקופה $range.';
  }

  @override
  String get budgetCalculationTitle => 'איך התקציב מחושב';

  @override
  String get budgetCalculationExplanation =>
      'הסכום שהוצא כולל רק הוצאות בתוך התקופה עצמה ובארנקים באותו מטבע. תנועות שנרשמו מראש לתקופה הבאה עדיין לא נספרות. לכל קטגוריה יכול להיות תקציב אחד בלבד לתקופה, והתקופות אינן יכולות לחפוף.';

  @override
  String get periodTypeLabel => 'סוג תקופה';

  @override
  String get choosePeriodType => 'בחירת סוג תקופה';

  @override
  String get periodTypeDay => 'יום';

  @override
  String get periodTypeWeek => 'שבוע';

  @override
  String get periodTypeMonth => 'חודש';

  @override
  String get periodTypeQuarter => 'רבעון';

  @override
  String get periodTypeYear => 'שנה';

  @override
  String get periodTypeAll => 'הכול';

  @override
  String get periodTypeCustom => 'מותאם אישית';

  @override
  String get timeRangeSheetTitle => 'טווח זמן';

  @override
  String get periodAppliedLabel => 'תקופת התקציב';

  @override
  String get customStartDateLabel => 'מ-';

  @override
  String get customEndDateLabel => 'עד';

  @override
  String get repeatBudgetLabel => 'חזרה';

  @override
  String get repeatBudgetHelpText =>
      'בסוף התקופה, התקופה הבאה תיווצר אוטומטית עם אותו אורך ואותה מגבלה.';

  @override
  String get editRecurringTransactionTitle => 'עריכת תנועה חוזרת';

  @override
  String get recurringTransactionTitle => 'תנועה חוזרת';

  @override
  String get descriptionLabel => 'תיאור';

  @override
  String get walletLabel => 'ארנק';

  @override
  String get loadingEllipsis => 'בטעינה...';

  @override
  String get repeatLabel => 'חזרה';

  @override
  String get startFrom => 'מתחיל ב-';

  @override
  String get endLabel => 'מסתיים';

  @override
  String get noLimit => 'ללא הגבלה';

  @override
  String get dayOfMonthLabel => 'יום בחודש';

  @override
  String followStartDate(int day) {
    return 'כמו תאריך ההתחלה ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'יום $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' ביום $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, רישום אוטומטי של $amount ($category) בארנק $wallet.';
  }

  @override
  String get couldNotLoadList => 'לא ניתן לטעון את הרשימה';

  @override
  String get addRule => 'הוספת כלל';

  @override
  String get noRecurringTransactionsYet => 'אין עדיין תנועות חוזרות';

  @override
  String get recurringTransactionExplanation =>
      'אפשר ליצור כללים לדברים שחוזרים, כמו שכר דירה, משכורת או מינויים, והאפליקציה תרשום את התנועה אוטומטית במועד.';

  @override
  String nextOccurrence(String date) {
    return 'הבאה: $date';
  }

  @override
  String get paused => 'מושהית';

  @override
  String get holdToDelete => 'לחיצה ארוכה למחיקה';

  @override
  String get deleteRuleTitle => 'מחיקת הכלל';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'למחוק את \"$description\"? תנועות שכבר נוצרו יישמרו.';
  }

  @override
  String get editReminder => 'עריכת תזכורת';

  @override
  String get newReminder => 'תזכורת חדשה';

  @override
  String get whatToRemind => 'מה להזכיר';

  @override
  String get whatToRemindHint => 'למשל: לשלם שכר דירה';

  @override
  String get reminderTypeLabel => 'סוג תזכורת';

  @override
  String get typeBill => 'חשבון לתשלום';

  @override
  String get typeCustom => 'מותאם אישית';

  @override
  String get reminderDateLabel => 'תאריך התזכורת';

  @override
  String get reminderTimeLabel => 'שעת התזכורת';

  @override
  String get relatedBudgetLabel => 'תקציב קשור';

  @override
  String get relatedGoalLabel => 'יעד קשור';

  @override
  String get notAttached => 'לא משויך';

  @override
  String get reminderHintText =>
      'הטלפון יציג התראה בשעת התזכורת, גם ללא חיבור לאינטרנט.';

  @override
  String get noBudgetsToAttach => 'אין עדיין תקציבים לשיוך.';

  @override
  String get noGoalsToAttach => 'אין עדיין יעדים לשיוך.';

  @override
  String get reminderHintWeb =>
      'גרסת האינטרנט לא יכולה לשלוח התראות, לכן כדאי לבדוק בתזכורות מה מועדו הגיע. באפליקציה בטלפון ההתראות מגיעות בזמן.';

  @override
  String get remindersTitle => 'תזכורות';

  @override
  String get couldNotLoadReminders => 'לא ניתן לטעון את התזכורות';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'לביצוע';

  @override
  String get doneSection => 'סיום';

  @override
  String get addReminder => 'הוספת תזכורת';

  @override
  String get noRemindersYet => 'אין עדיין תזכורות';

  @override
  String get reminderListExplanation =>
      'מעקב אחרי דברים שמועדם מגיע, כמו שכר דירה, חובות או בדיקת התקציב, כדי ששום דבר לא יישכח.';

  @override
  String get unmark => 'ביטול הסימון';

  @override
  String get markDone => 'סימון כבוצע';

  @override
  String get holdToDeleteMultiline => 'לחיצה ארוכה\nלמחיקה';

  @override
  String dueNow(String time) {
    return 'המועד הגיע — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'באיחור של $days ימים',
      two: 'באיחור של יומיים',
      one: 'באיחור של יום אחד',
    );
    return '$_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'היום $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'מחר $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'נשארו $days ימים',
      two: 'נשארו יומיים',
      one: 'נשאר יום אחד',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'מחיקת התזכורת';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'למחוק את \"$title\"?';
  }

  @override
  String get upgradePlanPageTitle => 'שדרוג התוכנית';

  @override
  String get upgradeAccountHeading => 'שדרוג החשבון';

  @override
  String get inUse => 'בשימוש';

  @override
  String expiresOn(String date) {
    return 'בתוקף עד $date';
  }

  @override
  String get logoutDeviceTooltip => 'ניתוק המכשיר הזה';

  @override
  String get logoutDeviceTitle => 'לנתק את המכשיר הזה?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName ינותק ויהיה צורך להתחבר בו מחדש.\n\nהנתונים שלך לא יושפעו: הארנקים, התנועות והתקציבים נשארים בשרת.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'מכשירים בשימוש: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'הגעת למגבלה. יש לנתק מכשיר לפני הוספת מכשיר חדש.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max ארנקים',
      two: 'שני ארנקים',
      one: 'ארנק אחד',
    );
    return 'התוכנית החינמית מאפשרת עד $_temp0. כדי ליצור עוד צריך Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'בתוכנית החינמית אי אפשר ליצור קטגוריות הוצאה. עדיין אפשר להשתמש בקטגוריות המובנות.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'בתוכנית החינמית אי אפשר ליצור קטגוריות הוצאה. יש לבחור קטגוריה מובנית עבור: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'מספר המכשירים המרבי תלוי בתוכנית המינוי שלך.';

  @override
  String get deviceCalculationTitle => 'איך המכשירים נספרים';

  @override
  String get deviceCalculationExplanation =>
      'כל מכשיר נספר פעם אחת, גם אם התחברת בו כמה פעמים. התנתקות מפנה את המקום מיד. התקנה מחדש של האפליקציה נחשבת מכשיר חדש.';

  @override
  String get noDevicesRecordedYet => 'עדיין לא נרשמו מכשירים';

  @override
  String get pullToReloadHint =>
      'יש למשוך מטה כדי לטעון מחדש. אם הרשימה עדיין ריקה, כדאי להתחבר שוב.';

  @override
  String get currentDeviceBadge => 'המכשיר הזה';

  @override
  String lastActive(String label) {
    return 'פעילות: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices מכשירים',
      two: 'שני מכשירים',
      one: 'מכשיר אחד',
    );
    return 'הגעת ל-$_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'יש לבחור מכשיר לניתוק, ואז המכשיר הזה יחובר.';

  @override
  String get phoneNumberLabel => 'מספר טלפון';

  @override
  String get phoneNumberHint => 'למשל: 0912345678';

  @override
  String get dateOfBirthLabel => 'תאריך לידה';

  @override
  String get notSetYet => 'לא הוגדר';

  @override
  String get addressLabel => 'כתובת';

  @override
  String get addressHint => 'למשל: רחוב הרצל 1, תל אביב';

  @override
  String get convertCurrencyTooltip => 'המרה ממטבע אחר';

  @override
  String get convertCurrencyTitle => 'המרת מטבע';

  @override
  String get convertFromLabel => 'מ-';

  @override
  String get convertAmountHint => 'יש להזין סכום';

  @override
  String get applyAction => 'החלה';

  @override
  String get checkRateAction => 'בדיקת שער';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'הומר מ-$amount לפי שער ייחוס.';
  }

  @override
  String get convertHelperNote =>
      'זו רק הצעה בזמן הזנת הסכום. היא לא מוחלת אוטומטית על יתרות או סכומים כוללים.';

  @override
  String get insightWeekTitle => 'השבוע לעומת השבוע הקודם';

  @override
  String get insightMonthTitle => 'החודש לעומת החודש הקודם';

  @override
  String get thisWeekLabel => 'השבוע';

  @override
  String get lastWeekLabel => 'השבוע הקודם';

  @override
  String get thisMonthLabel => 'החודש';

  @override
  String get noPreviousPeriodToCompare => 'אין עדיין נתונים לתקופה הקודמת';

  @override
  String get insightHelpText =>
      'השוואה בין כסף נכנס לכסף יוצא בשתי תקופות רצופות. לעיון בלבד, ללא השפעה על יתרות או סכומים שמורים.';

  @override
  String get settingsTitle => 'הגדרות';

  @override
  String get displaySection => 'תצוגה';

  @override
  String get systemSection => 'מערכת';

  @override
  String get databaseSection => 'מסד נתונים';

  @override
  String get firstDayOfWeekLabel => 'היום הראשון בשבוע';

  @override
  String get weekdayMonday => 'יום שני';

  @override
  String get weekdaySunday => 'יום ראשון';

  @override
  String get moneyDisplayStyleLabel => 'סגנון הצגת סכומים';

  @override
  String get moneyAbbreviateLabel => 'קיצור סכומים גדולים';

  @override
  String get moneyShowCurrencyUnitLabel => 'הצגת יחידת המטבע';

  @override
  String get moneyAlwaysShowDecimalsSection => 'הצגת ספרות עשרוניות תמיד';

  @override
  String get moneyDecimalSeparatorSection => 'מפריד עשרוני';

  @override
  String get moneyNegativeStyleSection => 'סגנון מספרים חיוביים ושליליים';

  @override
  String get moneyNegativeStyleDefault => 'צבע ברירת מחדל';

  @override
  String get moneyNegativeStyleSign => 'שימוש בסימן +/-';

  @override
  String get moneyNegativeStyleParentheses => 'שימוש בסוגריים ( )';

  @override
  String get dateFormatLabel => 'תבנית תאריך';

  @override
  String get overviewDisplayModeLabel => 'מצב תצוגת הסקירה';

  @override
  String get chooseOverviewDisplayMode => 'בחירת מצב תצוגה';

  @override
  String get overviewModeMoneyInOut => 'כסף נכנס/יוצא';

  @override
  String get overviewModeBalance => 'יתרת פתיחה/סגירה';

  @override
  String get openingBalanceLabel => 'יתרת פתיחה';

  @override
  String get closingBalanceLabel => 'יתרת סגירה';

  @override
  String get todayAllowance => 'נשאר להוציא היום';

  @override
  String get todayAllowanceOver => 'חריגה מתקציב החודש';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'נשארו $days ימים',
      two: 'נשארו יומיים',
      one: 'נשאר יום אחד',
    );
    return 'לפי התקציבים החודשיים, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'מגבלות חודשיות';

  @override
  String periodLimitTitle(String period) {
    return 'מגבלות: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'נשארו $days ימים',
      two: 'נשארו יומיים',
      one: 'נשאר יום אחד',
    );
    return '$_temp0, $amount ליום';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'נשארו $days ימים',
      two: 'נשארו יומיים',
      one: 'נשאר יום אחד',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'חודשי';

  @override
  String get budgetGroupOther => 'תקופות אחרות';

  @override
  String budgetOverBy(String amount) {
    return 'חריגה של $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'נשארו $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'מגבלה $amount';
  }

  @override
  String get budgetProjected => 'תחזית';

  @override
  String get noBudgetsForFilter => 'אין תקציבים מסוג התקופה הזה';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'תקציב $name: נשארו $left, $after אחרי התנועה הזו';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'תקציב $name: נשארו $left, התנועה הזו תחרוג ב-$over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'תקציב $name: כבר חריגה של $over';
  }

  @override
  String get filterAll => 'הכול';

  @override
  String get filterExpense => 'הוצאה';

  @override
  String get filterIncome => 'הכנסה';

  @override
  String get filterDebt => 'חוב';

  @override
  String get filterTransfer => 'העברה';

  @override
  String get noTransactionsOfType => 'אין תנועות מהסוג הזה בתקופה הזו';

  @override
  String get moneyDifference => 'הפרש';

  @override
  String get otherCategory => 'אחר';

  @override
  String get accountGroupMoney => 'הכסף שלי';

  @override
  String get accountGroupSecurity => 'אבטחה והגדרות';

  @override
  String get freePlanShort => 'חינם';

  @override
  String get yesterdayShort => 'אתמול';

  @override
  String get todayShort => 'היום';

  @override
  String get themeDark => 'כהה';

  @override
  String get themeSystem => 'מערכת';

  @override
  String get forgotPassword => 'שכחת את הסיסמה?';

  @override
  String get forgotPasswordTitle => 'שכחתי סיסמה';

  @override
  String get forgotPasswordIntro =>
      'יש להזין את כתובת הדוא״ל שבה נרשמת. נשלח לך קישור להגדרת סיסמה חדשה.';

  @override
  String get sendResetLink => 'שליחת קישור';

  @override
  String get backToLogin => 'חזרה להתחברות';

  @override
  String get resendResetLink => 'לא קיבלת? שליחה חוזרת';

  @override
  String get resetLinkSentTitle => 'כדאי לבדוק את תיבת הדואר';

  @override
  String resetLinkSentMessage(String email) {
    return 'אם $email רשום במערכת, קישור לאיפוס יגיע תוך כמה דקות. כדאי לבדוק גם בתיקיית הספאם.';
  }

  @override
  String get deleteAccount => 'מחיקת החשבון';

  @override
  String get deleteForever => 'מחיקה לצמיתות';

  @override
  String get deleteAccountWarningTitle => 'לא ניתן לבטל את הפעולה הזו';

  @override
  String get deleteAccountWarning =>
      'כל הארנקים, התנועות, התקציבים, היעדים, התזכורות והתוכנית הנוכחית שלך יימחקו מהשרת ומהמכשיר הזה. כדי לשמור עותק, יש לייצא קודם קובץ CSV.';

  @override
  String get deleteAccountPasswordHint => 'יש להזין את הסיסמה לאישור';

  @override
  String get deleteAccountGoogleHint => 'נרשמת עם Google ואין לך סיסמה?';

  @override
  String get confirmWithGoogle => 'אישור עם Google';

  @override
  String get deleteAccountConfirmTitle => 'למחוק את החשבון הזה?';

  @override
  String get deleteAccountConfirmMessage =>
      'כל הנתונים יוסרו מיד ולא ניתן יהיה לשחזר אותם.';

  @override
  String get newCategory => 'קטגוריה חדשה';

  @override
  String get parentCategoryLabel => 'קטגוריית אב';

  @override
  String get noParentCategory => 'ללא';

  @override
  String get futureTransactionHint => 'מתוזמנת: היתרה תשתנה רק בתאריך הזה.';

  @override
  String budgetIncludesChildren(String names) {
    return 'כולל הוצאות בתת-קטגוריות: $names';
  }

  @override
  String get addCategory => 'הוספת קטגוריה';

  @override
  String get editCategory => 'עריכת קטגוריה';

  @override
  String get categoryNameHint => 'שם הקטגוריה';

  @override
  String get categoryGroupLabel => 'קבוצה';

  @override
  String get chooseCategoryGroup => 'בחירת קבוצה';

  @override
  String get chooseIcon => 'בחירת סמל';

  @override
  String get iconGroupFamily => 'משפחה';

  @override
  String get iconGroupMoney => 'כסף';

  @override
  String get iconLabel => 'סמל';

  @override
  String get myCategoriesSection => 'שלך';

  @override
  String get systemCategoriesSection => 'מובנות';

  @override
  String get noCustomCategories =>
      'עדיין לא יצרת קטגוריות. יש להקיש כדי להוסיף.';

  @override
  String get categoryHidden => 'מוסתרות';

  @override
  String get hideCategory => 'הסתרה';

  @override
  String get showCategory => 'הצגה מחדש';

  @override
  String deleteCategoryTitle(String name) {
    return 'למחוק את הקטגוריה $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'התנועות והתקציבים שלך לא יושפעו. קטגוריה שנמצאת בשימוש אפשר רק להסתיר, לא למחוק.';

  @override
  String get accountGroupInfo => 'מידע';

  @override
  String get contactUs => 'יצירת קשר';

  @override
  String get registerAgreement =>
      'ביצירת חשבון, הנך מסכים/ה ל[תנאי השימוש] ול[מדיניות הפרטיות].';

  @override
  String get termsOfUse => 'תנאי השימוש';

  @override
  String get privacyPolicy => 'מדיניות הפרטיות';

  @override
  String get openSourceLicenses => 'רישיונות קוד פתוח';

  @override
  String get aboutDescription =>
      'מעקב אחרי ההוצאות, הארנקים, התקציבים ויעדי החיסכון שלך.';

  @override
  String get faqCurrencyQ => 'למה ארנק ה-USD שלי לא נכלל בסך הכול?';

  @override
  String get faqCurrencyA =>
      'כל מטבע נספר בנפרד ולעולם לא מומר. השערים משתנים מדי יום, לכן סכום משולב לא יהיה יתרה אמיתית.';

  @override
  String get faqFutureQ => 'האם תנועות עתידיות נספרות בתקציב?';

  @override
  String get faqFutureA =>
      'עדיין לא. תנועה שנרשמה מראש נחשבת הוצאה רק כשהתאריך שלה מגיע.';

  @override
  String get faqAllowanceQ => 'איך מחושב \"נשאר להוציא היום\"?';

  @override
  String get faqAllowanceA =>
      'זה מה שנשאר מהתקציב החודשי חלקי מספר הימים שנותרו, כולל היום. הכרטיס מוסתר אם אין לך תקציב חודשי.';

  @override
  String get faqOfflineQ => 'אפשר להשתמש באפליקציה ללא חיבור?';

  @override
  String get faqOfflineA =>
      'כן, לארנקים, לתנועות ולתקציבים: הם נשלחים כשהחיבור חוזר. קטגוריות, תזכורות ותנועות חוזרות דורשות חיבור.';

  @override
  String get faqCategoryQ => 'למה אי אפשר למחוק קטגוריה?';

  @override
  String get faqCategoryA =>
      'קטגוריה שנמצאת בשימוש בתנועה, בתקציב או בתנועה חוזרת אפשר רק להסתיר. היא לא תופיע יותר בבחירה, אבל ההיסטוריה שלך נשמרת.';

  @override
  String get faqDeviceQ => 'האם הנתונים יאבדו אם אחליף טלפון?';

  @override
  String get faqDeviceA =>
      'לא. אחרי התחברות עם אותו חשבון הנתונים יורדים אוטומטית. לפני כן יש לפתוח את האפליקציה עם חיבור בטלפון הישן, כדי שכל מה שנרשם ללא חיבור יישלח.';

  @override
  String get comingSoon => 'בקרוב';

  @override
  String get plansComingSoonMessage =>
      'התוכניות האלה עדיין בהכנה ולא ניתן לרכוש אותן. כל מה שיש בגרסה החינמית ממשיך לעבוד כרגיל.';

  @override
  String get transactionTypeLabel => 'סוג תנועה';

  @override
  String get categoryTypeLabel => 'סוג קטגוריה';

  @override
  String get clearFilter => 'ניקוי המסנן';

  @override
  String get shareWallet => 'שיתוף הארנק';

  @override
  String get inviteByEmail => 'הזמנה בדוא״ל';

  @override
  String get shareWalletExplanation =>
      'המוזמנים צריכים לאשר לפני שיראו את הארנק. הם יוכלו לראות את כל התנועות בו ואת שמות הקטגוריות שיצרת. רק באפשרותך לערוך או למחוק את הארנק ולהזמין אחרים.';

  @override
  String get shareWaiting => 'ממתין לאישור';

  @override
  String get permissionView => 'צפייה בלבד';

  @override
  String get permissionWrite => 'הוספת תנועות';

  @override
  String get permissionViewDescription => 'צפייה ביתרה ובתנועות בלי לשנות דבר.';

  @override
  String get permissionWriteDescription =>
      'הוספת תנועות, ועריכה או מחיקה של תנועות שנוספו באופן אישי.';

  @override
  String get removeMember => 'הסרה מהארנק';

  @override
  String get cancelInvitation => 'ביטול ההזמנה';

  @override
  String get shareEmptyTitle => 'הארנק הזה עדיין לא משותף';

  @override
  String get shareEmptyHint =>
      'אפשר להזמין מישהו בדוא״ל למעקב משותף אחרי הארנק.';

  @override
  String get inviteEmailHint => 'הדוא״ל של המוזמן/ת';

  @override
  String get inviteExplanation =>
      'הודעה תישלח לכתובת הזו, וההזמנה תופיע באפליקציה אחרי התחברות עם אותה כתובת בדיוק. אם אין חשבון, היא תופיע אחרי הרשמה עם הכתובת הזו.';

  @override
  String get sendInvitation => 'שליחת הזמנה';

  @override
  String get walletInvitations => 'הזמנות לארנקים';

  @override
  String get noInvitationsTitle => 'אין הזמנות';

  @override
  String get noInvitationsHint =>
      'כשמישהו יזמין אותך לשתף ארנק, ההזמנה תופיע כאן.';

  @override
  String get declineInvitation => 'דחייה';

  @override
  String get acceptInvitation => 'אישור';

  @override
  String get sharedWithMe => 'משותפים איתך';

  @override
  String get walletOwnerLabel => 'בעלים';

  @override
  String get yourPermissionLabel => 'ההרשאה שלך';

  @override
  String get leaveWallet => 'עזיבת הארנק';

  @override
  String get readOnlyTransactionNote => 'אפשר רק לצפות בתנועה הזו.';

  @override
  String changePermissionTo(String permission) {
    return 'שינוי ל-$permission';
  }

  @override
  String removeMemberMessage(String name) {
    return 'הארנק לא יוצג יותר אצל $name. התנועות שנוספו יישמרו.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'ההזמנה שנשלחה אל $email לא תפעל יותר.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'הזמנה מאת $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'ממתינות: $count';
  }

  @override
  String get walletEventsShared =>
      'מי שמשתפים ארנק רואים גם את האירועים שמשויכים אליו.';

  @override
  String walletOfOwner(String name) {
    return 'בבעלות $name';
  }

  @override
  String recordedBy(String name) {
    return 'מאת $name';
  }

  @override
  String get recordedByMe => 'נוסף על ידך';

  @override
  String get recorder => 'נוסף על ידי';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return '$wallet לא יוצג לך יותר. התנועות שהוספת יישארו בארנק של $owner.';
  }

  @override
  String get verifyEmail => 'אימות דוא״ל';

  @override
  String get emailNotVerified => 'לא מאומת';

  @override
  String get wrongEmailGoBack => 'הכתובת שגויה? חזרה לתיקון';

  @override
  String get verifyEmailReason =>
      'הזמנות לארנקים נשלחות בדוא״ל, לכן האפליקציה צריכה לוודא שהכתובת הזו שלך.';

  @override
  String get verifyEmailToSeeInvitations =>
      'יש לאמת את הדוא״ל כדי לראות הזמנות';

  @override
  String verificationCodeSent(String email) {
    return 'שלחנו קוד בן 6 ספרות אל $email. הקוד תקף ל-15 דקות. כדאי לבדוק גם בתיקיית הספאם.';
  }

  @override
  String get resendCode => 'שליחת הקוד שוב';

  @override
  String resendCodeIn(int seconds) {
    return 'שליחת הקוד שוב בעוד $seconds שנ׳';
  }

  @override
  String get confirmCode => 'אימות';

  @override
  String get appLock => 'נעילת האפליקציה';

  @override
  String get appLockWithPin => 'נעילה עם PIN';

  @override
  String get appLockOn => 'פועל';

  @override
  String get appLockOff => 'כבוי';

  @override
  String get appLockExplain =>
      'האפליקציה ננעלת כשפותחים אותה מחדש או אחרי יציאה של 30 שניות ומעלה. התנתקות מבטלת את הנעילה.';

  @override
  String get unlockWithBiometrics => 'פתיחה בטביעת אצבע או בזיהוי פנים';

  @override
  String get biometricReason => 'יש לאמת את זהותך כדי לפתוח את האפליקציה';

  @override
  String get changePin => 'שינוי PIN';

  @override
  String get createPin => 'יצירת PIN';

  @override
  String get createPinHint => 'יש לבחור ספרות שרק לך ידועות';

  @override
  String get repeatPin => 'הזנת ה-PIN שוב';

  @override
  String get repeatPinHint => 'יש להזין שוב את אותן ספרות';

  @override
  String get useFourDigitPin => 'שימוש ב-PIN בן 4 ספרות';

  @override
  String get useSixDigitPin => 'שימוש ב-PIN בן 6 ספרות';

  @override
  String get enterPin => 'הזנת PIN';

  @override
  String get enterCurrentPin => 'הזנת ה-PIN הנוכחי';

  @override
  String get wrongPin => 'PIN שגוי';

  @override
  String get pinMismatch => 'קודי ה-PIN אינם תואמים. יש להתחיל מחדש.';

  @override
  String get pinTooEasy => 'קל מדי לנחש את ה-PIN הזה. יש לבחור אחר.';

  @override
  String get pinErase => 'מחיקת ספרה אחת';

  @override
  String get forgotPin => 'שכחתי PIN';

  @override
  String get forgotPinExplain =>
      'החשבון ינותק. אחרי התחברות מחדש אפשר להגדיר PIN חדש. הנתונים במכשיר הזה יישמרו.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds שניות',
      two: 'שתי שניות',
      one: 'שנייה אחת',
    );
    return 'יותר מדי ניסיונות שגויים. אפשר לנסות שוב בעוד $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'ספרות שהוזנו: $count מתוך $total';
  }

  @override
  String get debtBook => 'ספר חובות';

  @override
  String get addDebt => 'הוספת חוב';

  @override
  String get debtOwedToMe => 'חייבים לי';

  @override
  String get debtIOwe => 'החובות שלי';

  @override
  String get debtSettled => 'סולקו';

  @override
  String get debtTheyOweMe => 'עדיין חייבים לי';

  @override
  String get debtIOweThem => 'נשאר לי להחזיר';

  @override
  String get debtCollect => 'רישום גבייה';

  @override
  String get debtRepay => 'רישום החזר';

  @override
  String get debtSetReminder => 'הגדרת תזכורת';

  @override
  String get debtPerson => 'לווה/מלווה';

  @override
  String get debtPersonHint => 'יש להזין שם';

  @override
  String debtSamePerson(String name) {
    return 'להשתמש בשם שכבר קיים בספר החובות: $name';
  }

  @override
  String get debtRename => 'שינוי שם או מיזוג';

  @override
  String debtMergeWith(String target) {
    return 'מיזוג עם $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'לשנות את השם $source ל-$target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'כל ההלוואות וההחזרים על שם $source יקבלו את השם החדש.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'כל ההלוואות וההחזרים על שם $source יעברו אל $target. כדאי למזג רק אם זה אותו אדם, כי אי אפשר לבטל את הפעולה.';
  }

  @override
  String get debtDueDate => 'תאריך פירעון';

  @override
  String get debtNoDueDate => 'ללא תאריך פירעון';

  @override
  String get debtClearDueDate => 'ניקוי תאריך הפירעון';

  @override
  String get debtDueToday => 'לפירעון היום';

  @override
  String get debtUnnamed => 'ללא שם';

  @override
  String get debtUnnamedHint => 'יש להוסיף שם כדי לכלול בספר החובות';

  @override
  String get debtNotCountedYet => 'עתידית, עדיין לא נספרת';

  @override
  String get debtPersonEmpty => 'לא נשאר כאן כלום.';

  @override
  String get debtBookEmpty =>
      'אין עדיין חובות. כשרושמים כסף שהלווית או לווית עם שם, האפליקציה עוקבת אחרי מה שנשאר.';

  @override
  String get debtBookExplain =>
      'היתרות מחושבות מתנועות חוב שיש להן שם. כשחלק מוחזר, יש לרשום גבייה או החזר עם אותו שם. ריבית יש לרשום כהכנסה או הוצאה נפרדת.';

  @override
  String debtDueOn(String date) {
    return 'לפירעון $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'באיחור של $days ימים',
      two: 'באיחור של יומיים',
      one: 'באיחור של יום אחד',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count חובות ללא שם',
      two: 'שני חובות ללא שם',
      one: 'חוב אחד ללא שם',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'גבייה מאת $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'החזר אל $name: $amount';
  }

  @override
  String get quickEntry => 'הזנה מהירה';

  @override
  String get quickEntryHint => 'למשל: קפה 15';

  @override
  String get quickEntryExamples =>
      'כותבים שורה עם סכום והאפליקציה בוחרת את הקטגוריה:\n• ארוחת צהריים 55 אתמול\n• דלק 200 ביום שני\n• הלוויתי לדני 100';

  @override
  String get quickEntryNoAmount => 'אין עדיין סכום';

  @override
  String get quickEntryEditMore => 'עריכת פרטים נוספים';

  @override
  String get quickEntryDate => 'תאריך';

  @override
  String get importFile => 'ייבוא מ-CSV/Excel';

  @override
  String get importIntro => 'העברת תנועות מאפליקציה אחרת או מגיליון אלקטרוני.';

  @override
  String get importHelp =>
      'קובץ .xlsx או .csv עם עמודת תאריך ועמודת סכום. אם יש עמודות קטגוריה, ארנק והערה, גם הן ישמשו.\n\nאפשר לבדוק הכול לפני הייבוא ולבטל מיד אחריו.';

  @override
  String get importChooseFile => 'בחירת קובץ';

  @override
  String get importOtherFile => 'בחירת קובץ אחר';

  @override
  String get importNeedWallet => 'יש ליצור לפחות ארנק אחד לפני הייבוא.';

  @override
  String get importColumns => 'העמודות בקובץ';

  @override
  String get importColumnsMissing =>
      'יש לציין באילו עמודות נמצאים התאריך והסכום.';

  @override
  String get importColumnNone => 'ללא';

  @override
  String get importFieldDate => 'תאריך';

  @override
  String get importFieldAmount => 'סכום';

  @override
  String get importFieldMoneyIn => 'כסף נכנס';

  @override
  String get importFieldMoneyOut => 'כסף יוצא';

  @override
  String get importFieldType => 'סוג (הכנסה/הוצאה)';

  @override
  String get importFieldCategory => 'קטגוריה';

  @override
  String get importFieldWallet => 'ארנק';

  @override
  String get importFieldCurrency => 'מטבע';

  @override
  String get importFieldNote => 'הערה';

  @override
  String get importFieldPerson => 'לווה/מלווה';

  @override
  String get importFieldDueDate => 'תאריך פירעון';

  @override
  String get importWallets => 'ייבוא לארנק';

  @override
  String get importWalletUnnamed => 'כל התנועות';

  @override
  String get importCategories => 'קטגוריות שעדיין אינן באפליקציה';

  @override
  String get importCategoryUnnamed => 'לא צוינה קטגוריה';

  @override
  String get importSimilarNames => 'שמות דומים';

  @override
  String get importSimilarNamesHelp =>
      'כדאי להפעיל אם זה אותו אדם, כדי שספר החובות לא יפצל אותו לשניים.';

  @override
  String importRecordAs(String name, String target) {
    return 'לרשום את $name בשם $target';
  }

  @override
  String get importKeepBalance => 'שמירה על יתרות הארנקים';

  @override
  String get importKeepBalanceHelp =>
      'כדאי להפעיל אם יתרות הארנקים כבר נכונות: האפליקציה תוסיף התאמה אחת לפני התנועה הראשונה. יש לכבות עבור ארנק חדש וריק.';

  @override
  String get importBalanceAfter => 'יתרה אחרי הייבוא';

  @override
  String get importSample => 'תצוגה מקדימה';

  @override
  String get importNothing => 'אין תנועות חדשות לייבוא.';

  @override
  String get importTransfersNote =>
      'העברות נשמרות כהתאמות יתרה, לא כהכנסה או הוצאה.';

  @override
  String get importUndo => 'ביטול פעולה';

  @override
  String get importUndone => 'הפעולה בוטלה. קטגוריות שנוצרו יישמרו.';

  @override
  String get importFinish => 'סיום';

  @override
  String get importNoGroup =>
      'קבוצות הקטגוריות עדיין לא נטענו. יש להתחבר לאינטרנט ולנסות שוב.';

  @override
  String importCategoryNew(String name) {
    return 'יצירת \"$name\"';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תנועות',
      two: 'שתי תנועות',
      one: 'תנועה אחת',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שורות',
      two: 'שתי שורות',
      one: 'שורה אחת',
    );
    return 'לא ניתן לייבא $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'שורה $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'דילגנו על $count תנועות שכבר נמצאות',
      two: 'דילגנו על שתי תנועות שכבר נמצאות',
      one: 'דילגנו על תנועה אחת שכבר נמצאת',
    );
    return '$_temp0 ברישומים שלך.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תנועות',
      two: 'שתי תנועות',
      one: 'תנועה אחת',
    );
    return 'ייבוא $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'יובאו $count תנועות',
      two: 'יובאו שתי תנועות',
      one: 'יובאה תנועה אחת',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תנועות',
      two: 'שתי תנועות',
      one: 'תנועה אחת',
    );
    return '$_temp0, $from עד $to';
  }

  @override
  String get events => 'אירועים';

  @override
  String get eventAdd => 'הוספת אירוע';

  @override
  String get eventNew => 'אירוע חדש';

  @override
  String get eventEdit => 'עריכת אירוע';

  @override
  String get eventEmpty => 'אין עדיין אירועים';

  @override
  String get eventExplanation =>
      'קיבוץ ההכנסות וההוצאות של אירוע אחד, כמו טיול או חתונה, כדי לראות כמה הוא עלה.';

  @override
  String get eventRunning => 'מתקיימים';

  @override
  String get eventFinished => 'הסתיימו';

  @override
  String get eventLoadFailed => 'לא ניתן לטעון את האירועים';

  @override
  String get eventName => 'שם האירוע';

  @override
  String get eventNameHint => 'לדוגמה: טיול לדא נאנג';

  @override
  String get eventStart => 'תאריך התחלה';

  @override
  String get eventEnd => 'תאריך סיום';

  @override
  String get eventNoEnd => 'לא הוגדר';

  @override
  String get eventWallet => 'ארנק';

  @override
  String get eventAllWallets => 'כל הארנקים שלי';

  @override
  String get eventEndBeforeStart =>
      'תאריך הסיום לא יכול להיות לפני תאריך ההתחלה.';

  @override
  String eventFromDate(String date) {
    return 'מאת $date';
  }

  @override
  String get eventSpent => 'הוצא';

  @override
  String get eventReceived => 'התקבל';

  @override
  String get eventNothingYet => 'אין תנועות';

  @override
  String get eventNoTransactions =>
      'אין עדיין תנועות. אפשר לבחור את האירוע הזה תחת \"פרטים נוספים\" בהוספת תנועה, או להפעיל מצב טיול כדי שייבחר אוטומטית.';

  @override
  String get eventNone => 'ללא אירוע';

  @override
  String get eventChoose => 'בחירת אירוע';

  @override
  String get eventDeleteTitle => 'מחיקת האירוע';

  @override
  String eventDeleteMessage(String name) {
    return 'למחוק את \"$name\"? התנועות שלו יישארו ברישומים שלך.';
  }

  @override
  String get travelMode => 'מצב טיול';

  @override
  String get travelModeHelp =>
      'תנועות חדשות נכנסות לאירוע הזה אוטומטית. המצב נכבה כשהאירוע מסתיים.';

  @override
  String get travelModeOn => 'פועל';

  @override
  String get moreDetails => 'פרטים נוספים';

  @override
  String get excludeFromReport => 'החרגה מהדוח';

  @override
  String get excludeFromReportHelp =>
      'עדיין משנה את יתרת הארנק, אבל לא נספר בהכנסות, בהוצאות, בתקציבים או בדוחות.';

  @override
  String get excludedIncomeRow => 'הכנסות שהוחרגו מהדוח';

  @override
  String get excludedExpenseRow => 'הוצאות שהוחרגו מהדוח';

  @override
  String get transferFee => 'עמלת העברה';

  @override
  String get transferFeeAdd => 'הוספת עמלה';

  @override
  String get transferFeeHelp => 'העמלה נרשמת כהוצאה נפרדת בארנק המקור.';

  @override
  String get transferFeeCategory => 'קטגוריית העמלה';

  @override
  String get transferFeeNote => 'עמלת העברה';

  @override
  String suggestedCategory(String name) {
    return 'הצעה: $name';
  }

  @override
  String get walletTypeCredit => 'כרטיס אשראי';

  @override
  String get walletTypeCreditSubtitle => 'מעקב אחרי המסגרת, החוב ומועד התשלום';

  @override
  String get creditLimit => 'מסגרת אשראי';

  @override
  String get creditOwed => 'סכום החוב';

  @override
  String get creditOwedAtStart => 'סכום החוב ההתחלתי';

  @override
  String get creditOwedHelp =>
      'יש להזין את היתרה בדף החיוב האחרון. כל הוצאה בכרטיס מגדילה את החוב, והעברת כסף לכרטיס מקטינה אותו.';

  @override
  String get creditAvailable => 'אשראי זמין';

  @override
  String get statementDay => 'יום דף החיוב';

  @override
  String get paymentDueDay => 'יום התשלום';

  @override
  String dayOfEveryMonth(int day) {
    return 'יום $day בכל חודש';
  }

  @override
  String get dayOfMonthNote =>
      'בחודשים שאין בהם את היום הזה, ייעשה שימוש ביום האחרון בחודש.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'בעוד $days ימים',
      two: 'בעוד יומיים',
      one: 'מחר',
      zero: 'היום',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'לתשלום בעוד $days ימים',
      two: 'לתשלום בעוד יומיים',
      one: 'לתשלום מחר',
      zero: 'לתשלום היום',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'החוב שלך $amount';
  }

  @override
  String get nextDueDate => 'מועד התשלום הבא';

  @override
  String get payCredit => 'תשלום חוב הכרטיס';

  @override
  String get archived => 'בארכיון';

  @override
  String get archiveWallet => 'העברה לארכיון';

  @override
  String get unarchiveWallet => 'חזרה לשימוש בארנק';

  @override
  String archiveWalletTitle(String name) {
    return 'להעביר את הארנק $name לארכיון?';
  }

  @override
  String get archiveWalletMessage =>
      'הארנק לא יופיע ברשימות הבחירה ולא ייכלל ביתרה הכוללת. התנועות הקודמות שלו יישארו ברישומים ובדוחות.\n\nהתנועות החוזרות של הארנק ייכבו. אם הארנק יחזור לשימוש, יהיה צורך להפעיל אותן מחדש ידנית.';

  @override
  String get archivedWalletNote =>
      'הארנק הזה בארכיון, לכן אי אפשר להוסיף לו תנועות.';

  @override
  String get walletEditHint =>
      'גרירת הידית שליד הארנק משנה את הסדר. כיבוי המתג מחריג את הארנק מהסך הכול.';

  @override
  String get walletCategories => 'קטגוריות הארנק';

  @override
  String get walletCategoriesAll => 'כל הקטגוריות בשימוש';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count קטגוריות כבויות',
      two: 'שתי קטגוריות כבויות',
      one: 'קטגוריה אחת כבויה',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'קטגוריות כבויות לא יופיעו בהוספת תנועה לארנק הזה. תנועות קודמות ודוחות לא ישתנו.';

  @override
  String get turnAllOn => 'הפעלת הכול';

  @override
  String get turnAllOff => 'כיבוי הכול';

  @override
  String get categoryWallets => 'ארנקים שמשתמשים בה';

  @override
  String get categoryWalletsHelp =>
      'אם מכבים אותה בארנק, הקטגוריה לא תופיע יותר בהוספת תנועה בו. תנועות קודמות ודוחות לא ישתנו.';

  @override
  String get mergeCategory => 'מיזוג לקטגוריה אחרת';

  @override
  String get mergeAction => 'מיזוג';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'למזג את $source לתוך $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תנועות יעברו',
      two: 'שתי תנועות יעברו',
      one: 'תנועה אחת תעבור',
    );
    return '$_temp0 אל $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תת-קטגוריות יעברו',
      two: 'שתי תת-קטגוריות יעברו',
      one: 'תת-קטגוריה אחת תעבור',
    );
    return '$_temp0 אל $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תקציבים יעברו',
      two: 'שני תקציבים יעברו',
      one: 'תקציב אחד יעבור',
    );
    return '$_temp0 אל $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תקציבים יוסרו',
      two: 'שני תקציבים יוסרו',
      one: 'תקציב אחד יוסר',
    );
    return '$_temp0 כי ל-$target כבר יש תקציב לאותה תקופה.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'הקטגוריה $source תימחק. לא ניתן לבטל את הפעולה הזו.';
  }

  @override
  String get noMergeTarget => 'אין קטגוריה מאותו סוג שאפשר למזג אליה.';

  @override
  String get sortCategories => 'מיון';

  @override
  String get sortByName => 'לפי שם';

  @override
  String get sortByFrequency => 'הכי בשימוש';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString תנועות',
      two: 'שתי תנועות',
      one: 'תנועה אחת',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'יתרה בסוף היום';

  @override
  String get viewMode => 'אופן התצוגה';

  @override
  String get viewByTransaction => 'לפי תנועה';

  @override
  String get viewByCategory => 'לפי קטגוריה';

  @override
  String get viewCalendar => 'לוח שנה';

  @override
  String get calendarTitle => 'לוח תנועות';

  @override
  String get calendarDayEmpty => 'אין תנועות ביום הזה.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'בתאי הימים מוצג רק $currency. הקשה על יום תציג את כל התנועות.';
  }

  @override
  String get advancedSearch => 'חיפוש מתקדם';

  @override
  String get searchResults => 'תוצאות חיפוש';

  @override
  String get searchResetFilters => 'איפוס';

  @override
  String get allCategoriesOption => 'כל הקטגוריות';

  @override
  String get amountFrom => 'סכום מ-';

  @override
  String get amountTo => 'סכום עד';

  @override
  String get anyDate => 'הכול';

  @override
  String get amountRangeInvalid =>
      'הסכום הנמוך לא יכול להיות גבוה מהסכום הגבוה.';

  @override
  String get searchNothingFound => 'אין תנועות תואמות. כדאי לנסות פחות תנאים.';

  @override
  String get searchTotalsNote =>
      'הכסף הנכנס והיוצא אינם כוללים העברות, התאמות יתרה ותנועות שהוחרגו מהדוחות.';

  @override
  String get duplicateTitle => 'שכפול התנועה';

  @override
  String get duplicateNotCopied => 'תמונות ותאריך פירעון לא מועתקים.';

  @override
  String get duplicateEditFirst => 'עריכה לפני שמירה';

  @override
  String get duplicateDone => 'התנועה שוכפלה';

  @override
  String duplicateDoneOn(String date) {
    return 'תאריך התנועה החדשה הוא $date.';
  }

  @override
  String get viewAction => 'הצגה';

  @override
  String get previousDay => 'היום הקודם';

  @override
  String get nextDay => 'היום הבא';

  @override
  String get photos => 'תמונות';

  @override
  String photosHelp(int max) {
    return 'קבלות, חשבוניות... עד $max תמונות.';
  }

  @override
  String get addPhoto => 'הוספת תמונה';

  @override
  String get removePhoto => 'הסרת התמונה';

  @override
  String get takePhoto => 'צילום תמונה';

  @override
  String get chooseFromLibrary => 'בחירה מהגלריה';

  @override
  String get photoOpenFailed =>
      'לא ניתן לפתוח את המצלמה או הגלריה. יש לבדוק את הרשאות האפליקציה בהגדרות המכשיר.';

  @override
  String photoUnsupported(int size) {
    return 'לא ניתן להשתמש בתמונה הזו. יש לבחור JPG, PNG או WebP מתחת ל-$size MB.';
  }

  @override
  String get photoLoadFailed => 'התמונה לא נטענה';

  @override
  String photoCounter(int index, int total) {
    return 'תמונה $index/$total';
  }

  @override
  String get budgetScopeTitle => 'התקציב כולל';

  @override
  String get budgetScopeTotalHelp => 'כל ההוצאות בתקופה';

  @override
  String get budgetScopeCategoriesHelp => 'קטגוריה אחת או יותר עם מגבלה משותפת';

  @override
  String get remainingCategories => 'שאר הקטגוריות';

  @override
  String get budgetScopeRemainingHelp =>
      'הוצאות בקטגוריות ללא תקציב משלהן לאותה תקופה';

  @override
  String doneWithCount(int count) {
    return 'סיום ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'כלול ב-$parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'התקציב \"$name\" כבר קיים עבור $range. אפשר לערוך אותו או לבחור קטגוריות אחרות או תקופה אחרת.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names ועוד $count';
  }

  @override
  String get finishedBudgets => 'תקציבים שהסתיימו';

  @override
  String get noFinishedBudgets =>
      'אין עדיין תקציבים שהסתיימו. תקציבים מופיעים כאן בסוף התקופה שלהם.';

  @override
  String get firstDayOfMonthLabel => 'היום הראשון בחודש';

  @override
  String get firstDayOfMonthHelp =>
      'אפשר לבחור את יום המשכורת, כך ש\"החודש\" יימשך מאותו יום ועד היום שלפניו בחודש הבא. חל על הסקירה, התנועות, הדוחות והתקציבים החדשים במכשיר הזה. תקציבים קיימים שומרים על התקופה שלהם.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ממוצע $count החודשים הקודמים',
      two: 'ממוצע החודשיים הקודמים',
      one: 'ממוצע החודש הקודם',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'החודש הקודם';

  @override
  String get byMemberTitle => 'לפי חבר/ה';

  @override
  String get byMemberMe => 'אני';

  @override
  String get bills => 'חשבונות לתשלום';

  @override
  String get billAdd => 'הוספת חשבון לתשלום';

  @override
  String get billEdit => 'עריכת חשבון לתשלום';

  @override
  String get billEmpty => 'אין עדיין חשבונות לתשלום';

  @override
  String get billExplanation =>
      'חשמל, מים, אינטרנט, שכר לימוד... מתקבלת תזכורת כשמגיע מועד התשלום, והחשבון נרשם רק אחרי הקשה על \"תשלום\".';

  @override
  String get billOverdue => 'באיחור';

  @override
  String get billDueSoon => 'לתשלום תוך 7 ימים';

  @override
  String get billLater => 'קרובים';

  @override
  String get billFinished => 'הסתיימו';

  @override
  String get billPay => 'תשלום';

  @override
  String get billSkip => 'דילוג על התקופה הזו';

  @override
  String billSkipTitle(String date) {
    return 'לדלג על התקופה $date?';
  }

  @override
  String get billSkipMessage => 'החשבון עובר לתקופה הבאה ולא נרשמת הוצאה.';

  @override
  String get billFinish => 'סיום החשבון לתשלום';

  @override
  String get billResume => 'חידוש החשבון לתשלום';

  @override
  String get billDeleteTitle => 'למחוק את החשבון לתשלום?';

  @override
  String billDeleteMessage(String name) {
    return 'למחוק את \"$name\"? תשלומים שכבר נרשמו יישארו בתנועות שלך.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'לתשלום $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'באיחור של $days ימים',
      two: 'באיחור של יומיים',
      one: 'באיחור של יום אחד',
    );
    return '$_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'התקופה האחרונה שהושלמה: $date';
  }

  @override
  String get billFirstDue => 'מועד התשלום הראשון';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count חשבונות לתשלום',
      two: 'שני חשבונות לתשלום',
      one: 'חשבון אחד לתשלום',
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
    return '$frequency$anchor, תזכורת לשלם $amount ($category) מתוך $wallet. אפשר לשנות את הסכום בכל תשלום.';
  }

  @override
  String billActionFailed(String message) {
    return 'הפעולה לא הצליחה: $message';
  }

  @override
  String get exportFile => 'ייצוא ל-CSV/Excel';

  @override
  String get exportTitle => 'ייצוא תנועות';

  @override
  String get exportRange => 'טווח זמן';

  @override
  String get exportAllTime => 'כל הזמנים';

  @override
  String get exportLastMonth => 'החודש הקודם';

  @override
  String get exportThisYear => 'השנה';

  @override
  String get exportCustomRange => 'מותאם אישית';

  @override
  String get exportType => 'סוג תנועה';

  @override
  String get exportAllTypes => 'הכול';

  @override
  String get exportFormat => 'פורמט';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ייוצאו $count תנועות',
      two: 'ייוצאו שתי תנועות',
      one: 'תיוצא תנועה אחת',
    );
    return '$_temp0.';
  }

  @override
  String get exportNothing => 'אין תנועות שתואמות לבחירה הזו.';

  @override
  String get exportTypeNote => 'העברות והתאמות יתרה נכללות רק עם \"הכול\".';

  @override
  String get exportOfflineNote =>
      'אין חיבור, לכן הקובץ כולל רק נתונים שכבר נמצאים במכשיר הזה.';

  @override
  String get exportAction => 'ייצוא';

  @override
  String exportFailed(String message) {
    return 'לא ניתן לייצא: $message';
  }

  @override
  String get widgetAdd => 'הוספת תנועה';

  @override
  String get agree => 'הסכמה';

  @override
  String get send => 'שליחה';

  @override
  String get skip => 'דילוג';

  @override
  String get viewPlans => 'הצגת התוכניות';

  @override
  String get aiUnavailable =>
      'התכונה הזו אינה זמינה. יש לבדוק את החיבור ולנסות שוב מאוחר יותר.';

  @override
  String get aiNeedsPremium => 'סריקת קבלות ועוזר ה-AI דורשים תוכנית Premium.';

  @override
  String get aiConsentTitle => 'שליחת נתונים לשירות AI';

  @override
  String get aiConsentBody =>
      'כדי להשתמש בתכונה הזו, האפליקציה שולחת את תמונות הקבלות שנסרקות, את השאלות שלך ואת הנתונים הרלוונטיים מהרישומים שלך (סכומים, קטגוריות, הערות, שמות ארנקים, שמות של לווים ומלווים) לשירות ה-AI‏ Claude שמופעל על ידי Anthropic בארה״ב.\n\nשרת האפליקציה אינו שומר את השיחה. Anthropic עשויה לשמור את הנתונים עד 30 יום.\n\nאפשר לכבות זאת בכל עת בהגדרות.';

  @override
  String get aiConsentSetting => 'שליחת נתונים ל-AI';

  @override
  String get aiConsentOn => 'מותר';

  @override
  String get aiConsentOff => 'לא מותר';

  @override
  String get aiConsentRevoke =>
      'סריקת הקבלות והעוזר יפסיקו לפעול עד לאישור מחדש.';

  @override
  String get turnOff => 'כיבוי';

  @override
  String get scanReceipt => 'סריקת קבלה';

  @override
  String get readingReceipt => 'הקבלה בקריאה...';

  @override
  String get receiptNoAmount =>
      'לא ניתן לקרוא את הסכום בקבלה. יש להזין אותו ידנית.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'הקבלה ב-$currency אבל אין לך ארנק $currency. הסכום המקורי נמצא בהערה; יש להזין את הסכום המומר.';
  }

  @override
  String get assistant => 'עוזר AI';

  @override
  String get assistantIntro =>
      'אפשר לשאול על ההוצאות שלך במילים פשוטות. העוזר רק קורא את הרישומים שלך ולעולם לא מוסיף או משנה דבר.';

  @override
  String get assistantSampleTop => 'על מה הוצאתי הכי הרבה החודש?';

  @override
  String get assistantSampleCompare => 'איפה ההוצאות שלי גבוהות מהחודש הקודם?';

  @override
  String get assistantSampleBudget => 'אילו תקציבים עומדים להיגמר?';

  @override
  String get assistantHint => 'הקלדת שאלה';

  @override
  String get assistantThinking => 'הרישומים שלך בבדיקה...';

  @override
  String get assistantDisclaimer =>
      'AI עלול לטעות. כדאי לבדוק שוב נתונים חשובים.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'נשארו $count שאלות',
      two: 'נשארו שתי שאלות',
      one: 'נשארה שאלה אחת',
    );
    return '$_temp0 להיום.';
  }

  @override
  String get bankInbox => 'תנועות בנק';

  @override
  String bankItemsWaiting(int count) {
    return 'תנועות בנק לבדיקה: $count';
  }

  @override
  String get bankInboxEmpty =>
      'אין מה לבדוק. כשהבנק ידווח על כסף נכנס או יוצא, זה יופיע כאן לאישור שלך.';

  @override
  String get bankRecord => 'רישום';

  @override
  String get bankMaybeRecorded => 'ברישומים שלך כבר יש אותו סכום ביום הזה.';

  @override
  String get bankNeedsVndWallet => 'צריך ארנק VND שעדיין אינו מקושר.';

  @override
  String get bankReadTitle => 'קריאת התראות מהבנק';

  @override
  String get bankReadSubtitle => 'מעובד במכשיר הזה';

  @override
  String get bankReadDisclosure =>
      'האפליקציה תקרא התראות מאפליקציות בנקים וארנקים דיגיטליים כדי לזהות כסף נכנס ויוצא, גם כשהאפליקציה סגורה.\n\nההתראות נשארות במכשיר הזה ולעולם לא נשלחות לשרת. האפליקציה אינה שומרת התראות עם קודי OTP ומתעלמת מאפליקציות אחרות.\n\nבמסך הבא יש להפעיל את האפליקציה הזו ברשימה של Android.';

  @override
  String get bankReadOffTitle => 'הפסקת קריאת ההתראות';

  @override
  String get bankReadOffBody =>
      'פריטים מהתראות שלא נרשמו יימחקו. תנועות שנרשמו יישארו.';

  @override
  String get bankLinks => 'קישורי בנק';

  @override
  String get bankLinksSubtitle => 'קבלת תנועות דרך SePay';

  @override
  String get bankLinkIntro =>
      'SePay הוא שירות שעוקב אחרי שינויים ביתרה. פותחים בו חשבון ומחברים שם את הבנק. האפליקציה הזו לעולם לא מבקשת או רואה את סיסמת הבנק שלך.';

  @override
  String get bankLinkAdd => 'קישור ארנק';

  @override
  String get bankLinkPickWallet => 'ארנק לחשבון הבנק';

  @override
  String get bankLinkWaiting => 'עדיין לא התקבלו תנועות';

  @override
  String bankLinkLast(String date) {
    return 'התקבל לאחרונה: $date';
  }

  @override
  String get bankLinkNewKey => 'מפתח חדש';

  @override
  String get bankLinkNewKeyConfirm =>
      'המפתח הישן יפסיק לפעול. יש להדביק את המפתח החדש ב-SePay כדי להמשיך לקבל תנועות.';

  @override
  String get bankLinkRemove => 'ביטול הקישור';

  @override
  String get bankLinkRemoveConfirm =>
      'פריטים שלא נרשמו עבור הארנק הזה יוסרו. תנועות שנרשמו יישארו.';

  @override
  String get bankLinkStep1 => 'יוצרים חשבון ב-sepay.vn ומוסיפים את חשבון הבנק.';

  @override
  String get bankLinkStep2 =>
      'פותחים את WebHooks, מוסיפים webhook ובוחרים גם כסף נכנס וגם כסף יוצא.';

  @override
  String get bankLinkStep3 => 'מדביקים את הכתובת שלמטה ככתובת ה-URL לקריאה.';

  @override
  String get bankLinkStep4 => 'בוחרים אימות API Key ומדביקים את המפתח שלמטה.';

  @override
  String get bankLinkUrl => 'כתובת Webhook';

  @override
  String get bankLinkKey => 'מפתח';

  @override
  String get bankLinkKeyOnce =>
      'המפתח מוצג פעם אחת בלבד. כל מי שמחזיק בו יכול לשלוח פריטים מזויפים לרשימת הבדיקה, לכן חשוב לשמור אותו בסוד.';

  @override
  String get bankNeedsWallet => 'צריך ארנק VND כדי לרשום את זה.';

  @override
  String get errorUnexpected => 'משהו השתבש. יש לנסות שוב.';

  @override
  String get errorTimeout =>
      'לשרת לקח יותר מדי זמן להגיב. יש לבדוק את החיבור ולנסות שוב.';

  @override
  String get errorOffline =>
      'לא ניתן להגיע לשרת. יש לבדוק את החיבור ולנסות שוב.';

  @override
  String get errorCancelled => 'הבקשה בוטלה.';

  @override
  String get errorInsecure => 'החיבור לשרת אינו מאובטח.';

  @override
  String get errorDeviceLimit => 'הגעת למגבלת המכשירים בתוכנית שלך.';

  @override
  String get errorBadRequest => 'חלק מהפרטים אינם תקינים.';

  @override
  String get errorSessionExpired => 'תוקף ההתחברות פג. יש להתחבר שוב.';

  @override
  String get errorForbidden => 'אין לך הרשאה לעשות זאת.';

  @override
  String get errorNotFound => 'לא נמצא דבר.';

  @override
  String get errorConflict => 'זה כבר קיים.';

  @override
  String get errorServer => 'יש בעיה בשרת. יש לנסות שוב מאוחר יותר.';

  @override
  String get typeDebt => 'הלוואה';

  @override
  String get typeTransferOut => 'העברה יוצאת';

  @override
  String get typeTransferIn => 'העברה נכנסת';

  @override
  String get transferInTitle => 'העברה שהתקבלה';

  @override
  String transferTo(String wallet) {
    return 'אל $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'מאת $wallet';
  }

  @override
  String get periodFuture => 'קרובים';

  @override
  String get periodThisQuarter => 'הרבעון';

  @override
  String get periodLastQuarter => 'הרבעון הקודם';

  @override
  String get periodLastYear => 'השנה הקודמת';

  @override
  String get modeDay => 'לפי יום';

  @override
  String get modeWeek => 'לפי שבוע';

  @override
  String get modeMonth => 'לפי חודש';

  @override
  String get modeQuarter => 'לפי רבעון';

  @override
  String get modeYear => 'לפי שנה';

  @override
  String get modeCustom => 'טווח מותאם אישית';

  @override
  String get periodAll => 'כל הזמנים';

  @override
  String get freqDaily => 'יומי';

  @override
  String get freqWeekly => 'שבועי';

  @override
  String get freqBiweekly => 'כל שבועיים';

  @override
  String get freqMonthly => 'חודשי';

  @override
  String get freqQuarterly => 'רבעוני';

  @override
  String get freqYearly => 'שנתי';

  @override
  String get reminderTypeGoal => 'יעד';

  @override
  String get unknownDevice => 'מכשיר ללא שם';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $count ימים',
      two: 'לפני יומיים',
      one: 'לפני יום אחד',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $count חודשים',
      two: 'לפני חודשיים',
      one: 'לפני חודש',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'חשבון בנק';

  @override
  String get walletTypeSavingsLabel => 'חיסכון';

  @override
  String get allWalletsScope => 'כל הארנקים';

  @override
  String get transactionsLoadFailed => 'לא ניתן לטעון את התנועות';

  @override
  String get notificationChannel => 'התראות';

  @override
  String get notificationsTitle => 'התראות';

  @override
  String get noNotificationsYet => 'אין עדיין התראות';

  @override
  String get notificationsExplanation =>
      'כאן יופיעו תזכורות, חשבונות לתשלום, תקציבים ושינויים בארנקים משותפים.';

  @override
  String get couldNotLoadNotifications => 'לא ניתן לטעון את ההתראות';

  @override
  String get unreadLabel => 'לא נקראה';

  @override
  String get csvType => 'סוג';

  @override
  String get csvCurrency => 'מטבע';

  @override
  String get importBadDate => 'לא ניתן לקרוא את התאריך';

  @override
  String get importBadAmount => 'לא ניתן לקרוא את הסכום';

  @override
  String get importZeroAmount => 'הסכום הוא 0';

  @override
  String get importAmountTooLarge => 'הסכום גדול מדי';

  @override
  String get importEmptyFile => 'הקובץ ריק.';

  @override
  String get importFileTooLarge =>
      'הקובץ גדול מדי (עד 10 MB). יש לפצל אותו לקבצים קטנים יותר.';

  @override
  String get importNoData => 'אין נתונים בקובץ.';

  @override
  String get importBadEncoding =>
      'לא ניתן לקרוא את הטקסט בקובץ הזה. יש לשמור אותו שוב כ-.xlsx או “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'לא ניתן לקרוא קובצי Excel ישנים (.xls) וקבצים מוגנים בסיסמה. יש לפתוח את הקובץ ב-Excel ולשמור אותו כ-.xlsx או .csv.';

  @override
  String get importBadExcel =>
      'לא ניתן לקרוא את קובץ ה-Excel הזה. יש לפתוח אותו ב-Excel ולשמור שוב.';

  @override
  String get importExcelTooLarge =>
      'קובץ ה-Excel גדול מדי. יש לפצל אותו לקבצים קטנים יותר.';

  @override
  String get importExcelNoData => 'אין נתונים בקובץ ה-Excel.';

  @override
  String importColumn(int number) {
    return 'עמודה $number';
  }

  @override
  String get uncategorized => 'ללא קטגוריה';

  @override
  String get importBalanceNote => 'תיקון יתרה עבור קובץ מיובא';

  @override
  String importWrongCurrency(String from, String to) {
    return 'לא ניתן לייבא $from לארנק $to';
  }

  @override
  String get categoryInUse =>
      'הקטגוריה הזו בשימוש, לכן אי אפשר למחוק אותה. אפשר להסתיר אותה במקום.';

  @override
  String get categoryPendingSync =>
      'חלק מהתנועות בקטגוריה הזו עדיין לא הועלו. יש לבדוק את החיבור ולנסות שוב.';

  @override
  String get googleNotConfigured => 'התחברות עם Google אינה מוגדרת באתר.';

  @override
  String get googleNoToken => 'Google לא אישרה את זהותך. יש לנסות שוב.';

  @override
  String get reminderNotFound => 'התזכורת לא נמצאה.';

  @override
  String get recurringNeedsWallet => 'יש לבחור ארנק לתנועה החוזרת.';

  @override
  String get recurringNotFound => 'התנועה החוזרת לא נמצאה.';

  @override
  String get walletNotFound => 'הארנק הזה לא נמצא במכשיר הזה.';

  @override
  String get budgetNotFound => 'התקציב הזה לא נמצא במכשיר הזה.';

  @override
  String get perkWallets => 'ארנקים';

  @override
  String get perkDevices => 'מכשירים';

  @override
  String get perkCategories => 'יצירת קטגוריות הוצאה משלך';

  @override
  String get perkAi => 'סריקת קבלות ועוזר AI';

  @override
  String get upgradeToPremium => 'שדרוג ל-Premium';

  @override
  String get premiumPlan => 'תוכנית Premium';

  @override
  String get purchaseFailed =>
      'לא הצלחנו להשלים את הרכישה. אם לא חויבת, אפשר לנסות שוב.';

  @override
  String get purchasePending =>
      'Google Play ממתין לתשלום. התוכנית תיפתח ברגע שהוא יושלם.';

  @override
  String get purchaseNotConfirmed =>
      'אין חיבור לשרת. אם כבר שילמת, התוכנית תיפתח כשהחיבור יחזור.';

  @override
  String get noPurchaseToRestore => 'לא נמצאה תוכנית שנרכשה בחשבון Google הזה.';

  @override
  String get subscribePlan => 'הרשמה למינוי';

  @override
  String pricePerMonth(String price) {
    return '$price לחודש';
  }

  @override
  String pricePerYear(String price) {
    return '$price לשנה';
  }

  @override
  String get planAutoRenews =>
      'התוכנית מתחדשת אוטומטית דרך Google Play עד לביטול. אפשר לבטל בכל עת ב-Google Play.';

  @override
  String get restorePurchase => 'שחזור רכישה';

  @override
  String get manageInGooglePlay => 'ניהול התוכנית ב-Google Play';

  @override
  String get changePlan => 'החלפת תוכנית';

  @override
  String get changePlanNote =>
      'Google Play מחייב על התוכנית החדשה מיד ומוסיף לה את הזמן שנותר בתוכנית הנוכחית. התוכנית הנוכחית לא תתחדש עוד.';

  @override
  String get planOnOtherGoogleAccount =>
      'התוכנית הנוכחית שלך אינה בחשבון Google הזה. יש לעבור לחשבון Google שבו היא נרכשה ולנסות שוב.';

  @override
  String get deleteAccountKeepsPlan =>
      'מחיקת החשבון לא מבטלת את התוכנית ב-Google Play. יש לבטל אותה שם קודם כדי לא להיות מחויבים שוב.';
}
