// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'ยินดีต้อนรับกลับมา';

  @override
  String get loginCreateAccount => 'สร้างบัญชีใหม่';

  @override
  String get loginSubtitleLogin => 'เข้าสู่ระบบเพื่อจัดการการเงินของคุณ';

  @override
  String get loginSubtitleRegister => 'สมัครเพื่อเริ่มต้นใช้งาน';

  @override
  String get fullName => 'ชื่อ-นามสกุล';

  @override
  String get pleaseEnterFullName => 'โปรดกรอกชื่อ-นามสกุล';

  @override
  String get email => 'อีเมล';

  @override
  String get pleaseEnterEmail => 'โปรดกรอกอีเมล';

  @override
  String get pleaseEnterValidEmail => 'โปรดกรอกอีเมลที่ถูกต้อง';

  @override
  String get password => 'รหัสผ่าน';

  @override
  String get pleaseEnterPassword => 'โปรดกรอกรหัสผ่าน';

  @override
  String get passwordTooShort => 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';

  @override
  String get login => 'เข้าสู่ระบบ';

  @override
  String get createAccount => 'สร้างบัญชี';

  @override
  String get or => 'หรือ';

  @override
  String get continueWithGoogle => 'ดำเนินการต่อด้วย Google';

  @override
  String get noAccountYetRegister => 'ยังไม่มีบัญชีใช่ไหม สมัครเลย';

  @override
  String get alreadyHaveAccountLogin => 'มีบัญชีอยู่แล้วใช่ไหม เข้าสู่ระบบ';

  @override
  String get language => 'ภาษา';

  @override
  String get chooseLanguage => 'เลือกภาษา';

  @override
  String get chooseWallet => 'เลือกกระเป๋า';

  @override
  String get noWalletsYetCreateOne => 'ยังไม่มีกระเป๋า สร้างก่อนเลย';

  @override
  String get note => 'โน้ต';

  @override
  String get enterNote => 'กรอกโน้ต';

  @override
  String get chooseCategory => 'เลือกหมวดหมู่';

  @override
  String get tabExpense => 'รายจ่าย';

  @override
  String get tabIncome => 'รายรับ';

  @override
  String get tabDebt => 'หนี้';

  @override
  String get otherGroup => 'อื่นๆ';

  @override
  String get noCategoriesForThisType => 'ยังไม่มีหมวดหมู่สำหรับประเภทนี้';

  @override
  String noCategoriesMatching(String keyword) {
    return 'ไม่มีหมวดหมู่ที่ตรงกับ “$keyword”';
  }

  @override
  String get search => 'ค้นหา';

  @override
  String get account => 'บัญชี';

  @override
  String get reload => 'โหลดใหม่';

  @override
  String get manageAccount => 'จัดการบัญชี';

  @override
  String get savingsGoals => 'เป้าหมายการออม';

  @override
  String get reminders => 'การเตือน';

  @override
  String get loggedInDevices => 'อุปกรณ์ที่เข้าสู่ระบบ';

  @override
  String get changePassword => 'เปลี่ยนรหัสผ่าน';

  @override
  String get theme => 'ธีม';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get support => 'ช่วยเหลือ';

  @override
  String get aboutUs => 'เกี่ยวกับ';

  @override
  String get logout => 'ออกจากระบบ';

  @override
  String appVersion(String version) {
    return 'เวอร์ชัน $version';
  }

  @override
  String get defaultUserName => 'ผู้ใช้';

  @override
  String get freeAccountUpgrade => 'บัญชีฟรี';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · ถึง $until';
  }

  @override
  String get myWallets => 'กระเป๋าของฉัน';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count กระเป๋า',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'ข้อมูลบัญชี';

  @override
  String fullNameValue(String name) {
    return 'ชื่อ-นามสกุล: $name';
  }

  @override
  String emailValue(String email) {
    return 'อีเมล: $email';
  }

  @override
  String get close => 'ปิด';

  @override
  String get currentPassword => 'รหัสผ่านปัจจุบัน';

  @override
  String get newPasswordMinLength => 'รหัสผ่านใหม่ (อย่างน้อย 6 ตัวอักษร)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'หลังจากเปลี่ยนแล้ว คุณเลือกได้ว่าจะออกจากระบบอุปกรณ์อื่นที่เข้าสู่ระบบอยู่หรือไม่';

  @override
  String get logoutAllDevicesTitle => 'ออกจากระบบอุปกรณ์อื่นไหม';

  @override
  String get logoutAllDevicesQuestion =>
      'ต้องการออกจากระบบอุปกรณ์อื่นทั้งหมดที่เข้าสู่ระบบอยู่ตอนนี้ไหม';

  @override
  String get keepAllDevicesLoggedIn => 'ไม่ ใช้ต่อไป';

  @override
  String get logoutAllDevicesConfirm => 'ออกจากระบบทั้งหมด';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get change => 'เปลี่ยน';

  @override
  String get logoutConfirmMessage => 'ออกจากระบบอุปกรณ์นี้ไหม';

  @override
  String get registerTitle => 'สมัคร';

  @override
  String get confirmPassword => 'ยืนยันรหัสผ่าน';

  @override
  String get pleaseConfirmPassword => 'โปรดยืนยันรหัสผ่าน';

  @override
  String get passwordsDoNotMatch => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get navOverview => 'ภาพรวม';

  @override
  String get navTransactions => 'รายการ';

  @override
  String get navBudget => 'งบประมาณ';

  @override
  String get navTransactionSingular => 'รายการ';

  @override
  String get transfer => 'โอน';

  @override
  String get recurringShort => 'ประจำ';

  @override
  String get addNew => 'เพิ่มใหม่';

  @override
  String get couldNotLoadOverview => 'โหลดข้อมูลภาพรวมไม่ได้';

  @override
  String get retry => 'ลองใหม่';

  @override
  String get totalBalance => 'ยอดเงินรวม';

  @override
  String totalBalanceExcluding(int count) {
    return 'ยอดเงินรวม (ไม่รวมกระเป๋าที่ซ่อน $count ใบ)';
  }

  @override
  String get totalBalanceHelpText => 'นี่คือยอดเงินรวมของกระเป๋าทั้งหมด';

  @override
  String viewAllCount(int count) {
    return 'ดูทั้งหมด ($count)';
  }

  @override
  String get noWalletsYet => 'ยังไม่มีกระเป๋า';

  @override
  String get notEnoughDataThisMonth =>
      'ข้อมูลเดือนนี้ยังไม่พอสำหรับการวิเคราะห์';

  @override
  String get totalExpense => 'รายจ่ายรวม';

  @override
  String totalSpentValue(String amount) {
    return 'ใช้ไปทั้งหมด: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'เดือน $month/$year';
  }

  @override
  String get average => 'เฉลี่ย';

  @override
  String perDayValue(String amount) {
    return '$amount/วัน';
  }

  @override
  String get viewDetails => 'ดูรายละเอียด';

  @override
  String get noPreviousMonthToCompare => 'ไม่มีเดือนก่อนหน้าให้เปรียบเทียบ';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% เทียบกับเดือนที่แล้ว';
  }

  @override
  String get spendingInsight => 'ข้อมูลเชิงลึกเดือนนี้';

  @override
  String get previousPeriod => 'ช่วงก่อนหน้า';

  @override
  String get nextPeriod => 'ช่วงถัดไป';

  @override
  String get choosePeriod => 'เลือกช่วงเวลา';

  @override
  String get spendingInsightHelpText =>
      'หมวดหมู่ที่คุณใช้จ่ายมากที่สุดเดือนนี้ ค่าใช้จ่ายเฉลี่ยต่อวัน และการเปรียบเทียบกับเดือนที่แล้ว';

  @override
  String get reportThisMonth => 'รายงานเดือนนี้';

  @override
  String reportForMonth(int month, int year) {
    return 'รายงานเดือน $month/$year';
  }

  @override
  String get viewReport => 'ดูรายงาน';

  @override
  String get totalSpentLabel => 'ใช้ไปทั้งหมด';

  @override
  String get totalIncome => 'รายรับรวม';

  @override
  String get reportPageTitle => 'รายงาน';

  @override
  String get netIncomeLabel => 'รายรับสุทธิ';

  @override
  String get viewDetailsAction => 'ดูรายละเอียด';

  @override
  String get netIncomeDetailTitle => 'รายละเอียดรายรับสุทธิ';

  @override
  String get expenseDetailTitle => 'รายละเอียดรายจ่าย';

  @override
  String get incomeDetailTitle => 'รายละเอียดรายรับ';

  @override
  String reportExcludedNote(int count) {
    return 'ยอดเงินไม่รวมกระเป๋า $count ใบที่แยกออกจากยอดรวม แต่รายรับและรายจ่ายยังนับทุกกระเป๋า';
  }

  @override
  String get incomeShortLabel => 'รายรับ';

  @override
  String get expenseShortLabel => 'รายจ่าย';

  @override
  String get reportByGroupLabel => 'รายงานตามกลุ่ม';

  @override
  String get viewGroupReportAction => 'ดูรายงานตามกลุ่ม';

  @override
  String get debtLabel => 'หนี้';

  @override
  String get lendLabel => 'การให้ยืม';

  @override
  String get otherShortLabel => 'อื่นๆ';

  @override
  String get chooseWalletScopeTitle => 'เลือกขอบเขต';

  @override
  String get reportHelpMessage =>
      'ตัวเลขมาจากรายการที่บันทึกในอุปกรณ์นี้ ตามช่วงเวลาและกระเป๋าที่เลือกไว้ด้านบน เงินที่ยืมมานับเป็นรายรับ ส่วนการชำระหนี้และการให้ยืมนับเป็นรายจ่าย เพราะทั้งคู่ทำให้ยอดเงินจริงในกระเป๋าเปลี่ยน';

  @override
  String get noDataForPeriod => 'ไม่มีรายการที่บันทึกในช่วงนี้';

  @override
  String get chooseGroupLabel => 'เลือกกลุ่ม';

  @override
  String get chooseGroupToViewReport => 'เลือกกลุ่มเพื่อดูรายงาน';

  @override
  String get dailyAverageLabel => 'เฉลี่ยต่อวัน';

  @override
  String get compareToThreeMonthsAvgLabel => 'เทียบกับค่าเฉลี่ย 3 เดือน';

  @override
  String get showAction => 'แสดง';

  @override
  String get hideAction => 'ซ่อน';

  @override
  String get detailsTabLabel => 'รายละเอียด';

  @override
  String get trendTabLabel => 'แนวโน้ม';

  @override
  String get transactionListLink => 'รายการทั้งหมด';

  @override
  String get overspent => 'ใช้เกิน';

  @override
  String get remainingThisMonth => 'คงเหลือเดือนนี้';

  @override
  String get noIncomeRecordedThisMonth => 'ไม่มีรายรับที่บันทึกในเดือนนี้';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'ใช้ไป $percent% ของรายรับ';
  }

  @override
  String get quickActions => 'ทางลัด';

  @override
  String get goals => 'เป้าหมาย';

  @override
  String get proPlan => 'แพ็กเกจ Pro';

  @override
  String get recentTransactions => 'รายการล่าสุด';

  @override
  String get viewAll => 'ดูทั้งหมด';

  @override
  String get noTransactionsYet => 'ยังไม่มีรายการ';

  @override
  String get topSpending => 'ใช้จ่ายมากที่สุด';

  @override
  String get noExpensesThisMonth => 'ไม่มีรายจ่ายที่บันทึกในเดือนนี้';

  @override
  String get countedTowardTotal => 'นับในยอดรวม';

  @override
  String get notCountedTowardTotal => 'ไม่นับในยอดรวม';

  @override
  String get done => 'เสร็จสิ้น';

  @override
  String get edit => 'แก้ไข';

  @override
  String get grandTotal => 'ยอดรวมทั้งหมด';

  @override
  String get grandTotalHelpText =>
      'ยอดเงินรวมของกระเป๋าที่นับในยอดรวม ไม่รวมกระเป๋าที่คุณแยกออก กระเป๋าสกุลเงินต่างประเทศจะแสดงแยกต่างหาก เพราะแอปไม่แปลงอัตราแลกเปลี่ยน';

  @override
  String get addWallet => 'เพิ่มกระเป๋า';

  @override
  String get linkService => 'เชื่อมต่อบริการ';

  @override
  String deleteWalletTitle(String name) {
    return 'ลบ “$name” ไหม';
  }

  @override
  String get deleteWalletMessage =>
      'รายการทั้งหมดในกระเป๋านี้จะถูกลบไปด้วยและกู้คืนไม่ได้ ส่วนเงินที่โอนไปยังกระเป๋าอื่นแล้วจะยังอยู่ที่นั่น';

  @override
  String get delete => 'ลบ';

  @override
  String get addWalletTitle => 'เพิ่มกระเป๋า';

  @override
  String get chooseWalletType => 'เลือกประเภทกระเป๋า';

  @override
  String get walletTypeCash => 'เงินสด';

  @override
  String get walletTypeCashSubtitle => 'เงินสดในมือ';

  @override
  String get walletTypeBank => 'ธนาคาร';

  @override
  String get walletTypeBankSubtitle => 'บัญชีธนาคาร บัตร ATM';

  @override
  String get walletTypeEWallet => 'อีวอลเล็ต';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'กระเป๋าเงินออม';

  @override
  String get walletTypeSavingsSubtitle => 'เงินออม';

  @override
  String get later => 'ไว้ทีหลัง';

  @override
  String get currencyLabel => 'สกุลเงิน';

  @override
  String get currencyListLoadError =>
      'โหลดรายการสกุลเงินไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get linkedBank => 'ธนาคารที่เชื่อมต่อ';

  @override
  String get notLinked => 'ยังไม่เชื่อมต่อ';

  @override
  String get noNoteYet => 'ยังไม่มีโน้ต';

  @override
  String get excludeFromTotal => 'ไม่รวมในยอดรวม';

  @override
  String get excludeFromTotalHelpText =>
      'ไม่รวมกระเป๋านี้ในยอดเงินรวมที่แสดงบนหน้าหลัก';

  @override
  String get action => 'การดำเนินการ';

  @override
  String get transferToAnotherWallet => 'โอนไปกระเป๋าอื่น';

  @override
  String get deleteWallet => 'ลบกระเป๋า';

  @override
  String get currencyVnd => 'ดองเวียดนาม';

  @override
  String get currencyUsd => 'ดอลลาร์สหรัฐ';

  @override
  String get currencyEur => 'ยูโร';

  @override
  String get couldNotLoadGoals => 'โหลดเป้าหมายไม่ได้';

  @override
  String get addGoal => 'เพิ่มเป้าหมาย';

  @override
  String get noGoalsYet => 'ยังไม่มีเป้าหมาย';

  @override
  String get goalExplanation =>
      'เป้าหมายคือกระเป๋าเงินออมที่ตั้งจำนวนเงินเป้าหมายไว้ เมื่อใส่เงินเข้าไป ความคืบหน้าจะเพิ่มขึ้นเองโดยไม่ต้องทำอะไรเพิ่ม';

  @override
  String get createGoal => 'สร้างเป้าหมาย';

  @override
  String get goalReached => 'ถึงเป้าหมายแล้ว 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'ต้องการอีก $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'เกินกำหนด $_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'เหลืออีก $_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'ต้องออม $amount/เดือน';
  }

  @override
  String get goalStatusCompleted => 'สำเร็จแล้ว';

  @override
  String get goalStatusOverdue => 'เกินกำหนด';

  @override
  String get goalStatusInProgress => 'กำลังดำเนินการ';

  @override
  String get editWallet => 'แก้ไขกระเป๋า';

  @override
  String addWalletTypeTitle(String type) {
    return 'เพิ่ม $type';
  }

  @override
  String get walletName => 'ชื่อกระเป๋า';

  @override
  String get walletNameHint => 'เช่น เงินสด';

  @override
  String get currentAmount => 'จำนวนเงินปัจจุบัน';

  @override
  String get initialBalance => 'ยอดเงินเริ่มต้น';

  @override
  String get chooseBank => 'เลือกธนาคาร';

  @override
  String get goalTarget => 'เป้าหมาย';

  @override
  String get endDate => 'วันที่สิ้นสุด';

  @override
  String get noDeadlineSet => 'ไม่ได้กำหนดเวลา';

  @override
  String get excludeFromTotalHelpTextShort => 'ไม่รวมกระเป๋านี้ในยอดเงินรวม';

  @override
  String get save => 'บันทึก';

  @override
  String get keypadDone => 'เสร็จสิ้น';

  @override
  String get needAtLeastTwoWallets =>
      'ต้องมีอย่างน้อย 2 กระเป๋าจึงจะโอนเงินได้\nสร้างอีกกระเป๋าก่อน';

  @override
  String get fromWallet => 'จากกระเป๋า';

  @override
  String get transferFromWalletTitle => 'โอนจากกระเป๋า';

  @override
  String get toWallet => 'ไปยังกระเป๋า';

  @override
  String get transferToWalletTitle => 'โอนไปยังกระเป๋า';

  @override
  String get transferAmount => 'จำนวนเงินที่โอน';

  @override
  String get receivedAmount => 'จำนวนเงินที่ได้รับ';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'สองกระเป๋าใช้สกุลเงินต่างกัน ($from → $to) จึงต้องกรอกจำนวนเงินที่ได้รับจริง';
  }

  @override
  String get transferDate => 'วันที่โอน';

  @override
  String get afterTransfer => 'หลังโอน';

  @override
  String get balanceAdjustmentTitle => 'ปรับยอดเงิน';

  @override
  String get currentBalanceLabel => 'ยอดเงินปัจจุบัน';

  @override
  String get actualBalanceLabel => 'ยอดเงินจริง';

  @override
  String get chooseWalletToAdjustTitle => 'เลือกกระเป๋าที่จะปรับยอด';

  @override
  String get balanceAlreadyMatchesMessage => 'ยอดเงินตรงกันแล้ว ไม่ต้องปรับ';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'ยอดเงินจะเพิ่มขึ้น $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'ยอดเงินจะลดลง $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'ปรับยอดเงินแล้ว';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'ปรับยอดเงินไม่ได้: $message';
  }

  @override
  String get duplicate => 'ทำซ้ำ';

  @override
  String get deleteTransactionAction => 'ลบรายการ';

  @override
  String get deleteTransferConfirmMessage =>
      'ลบการโอนนี้ไหม รายการทั้งสองฝั่งในทั้งสองกระเป๋าจะถูกลบ';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'ลบ “$title” ไหม ยอดเงินในกระเป๋าจะถูกคำนวณใหม่';
  }

  @override
  String get editTransaction => 'แก้ไขรายการ';

  @override
  String get addTransaction => 'เพิ่มรายการ';

  @override
  String get chooseAccount => 'เลือกบัญชี';

  @override
  String get amount => 'จำนวนเงิน';

  @override
  String get category => 'หมวดหมู่';

  @override
  String get allWallets => 'ทุกกระเป๋า';

  @override
  String get selectedWalletFallback => 'กระเป๋าที่เลือก';

  @override
  String get searchTransactionsTooltip => 'ค้นหารายการ';

  @override
  String get searchByNameNoteCategoryHint => 'ค้นหาด้วยชื่อ โน้ต หมวดหมู่';

  @override
  String get closeSearchTooltip => 'ปิดการค้นหา';

  @override
  String get optionsTooltip => 'ตัวเลือก';

  @override
  String get fromDate => 'ตั้งแต่วันที่';

  @override
  String get toDate => 'ถึงวันที่';

  @override
  String get moneyIn => 'เงินเข้า';

  @override
  String get moneyOut => 'เงินออก';

  @override
  String get walletTransferRow => 'โอนระหว่างกระเป๋า';

  @override
  String get transferMovedInsideTooltip =>
      'เงินที่ย้ายระหว่างกระเป๋าของคุณเอง\nไม่ใช่รายรับหรือรายจ่าย จึงไม่นับในสองแถวด้านบน';

  @override
  String get transferFromOtherWalletTooltip =>
      'เงินที่โอนมาจากกระเป๋าอื่นของคุณ\nไม่ใช่รายรับหรือรายจ่าย จึงไม่นับในสองแถวด้านบน';

  @override
  String get balanceAdjustmentRow => 'การปรับยอดเงิน';

  @override
  String get balanceAdjustmentTooltip =>
      'ยอดเงินในกระเป๋าถูกปรับให้ตรงกับความเป็นจริง\nไม่ใช่รายรับหรือรายจ่าย จึงไม่นับในสองแถวด้านบน';

  @override
  String get viewByGroupMenuItem => 'ดูตามกลุ่ม';

  @override
  String get bulkDeleteMenuItem => 'ลบหลายรายการ';

  @override
  String get adjustBalanceMenuItem => 'ปรับยอดเงิน';

  @override
  String get syncWalletMenuItem => 'ซิงค์กระเป๋า';

  @override
  String get syncWalletSuccessLog => 'ซิงค์แล้ว';

  @override
  String syncWalletFailedLog(String message) {
    return 'ซิงค์ไม่สำเร็จ: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'เลือกแล้ว $count รายการ';
  }

  @override
  String get cancelSelectionTooltip => 'ยกเลิกการเลือก';

  @override
  String get deleteSelectedAction => 'ลบ';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return 'ลบ $_temp0ไหม';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'ยอดเงินในกระเป๋าจะถูกคำนวณใหม่ หากเลือกการโอนไว้ รายการคู่กันในอีกกระเป๋าจะถูกลบด้วย';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'ลบไม่สำเร็จ $failed/$total รายการ: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return 'ลบ $_temp0แล้ว';
  }

  @override
  String get selectModeEnterTooltip => 'เลือกหลายรายการ';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'ไม่มีรายการที่โหลดไว้ตรงกับ “$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'รายการที่โหลดไว้ $count รายการตรงกับ “$keyword”';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'นับเฉพาะรายการสกุล $currency กระเป๋าสกุล $walletNames ไม่ได้รวมไว้ที่นี่';
  }

  @override
  String balanceOfWallet(String name) {
    return 'ยอดเงิน $name';
  }

  @override
  String get balanceLabel => 'ยอดเงิน';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'กระเป๋าที่ซ่อน $count ใบ',
    );
    return 'ยอดเงิน (รวม$_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'โหลดรายการไม่ได้';

  @override
  String noTransactionsInPeriod(String period) {
    return 'ไม่มีรายการใน “$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'ไม่มีรายการที่ตรงกับ “$keyword”';
  }

  @override
  String transferToWalletName(String name) {
    return 'ไปยัง $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'จาก $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'แสดงครบทั้ง $count รายการแล้ว';
  }

  @override
  String get noWalletsShort => 'ยังไม่มีกระเป๋า';

  @override
  String get allWalletsSubtitle => 'รวมรายการจากทุกกระเป๋าของคุณ';

  @override
  String get budgetTitle => 'งบประมาณ';

  @override
  String get previousMonth => 'เดือนก่อน';

  @override
  String get nextMonth => 'เดือนถัดไป';

  @override
  String monthSlashYear(int month, int year) {
    return 'เดือน $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'โหลดงบประมาณไม่ได้';

  @override
  String get noBudgetsYet => 'ยังไม่มีงบประมาณ';

  @override
  String get createBudgetToTrackSpending =>
      'สร้างงบประมาณเพื่อติดตามการใช้จ่าย';

  @override
  String get createBudget => 'สร้างงบประมาณ';

  @override
  String get spentLabel => 'ใช้ไป';

  @override
  String get overLimit => 'เกินงบ';

  @override
  String get remaining => 'คงเหลือ';

  @override
  String get deleteBudgetTitle => 'ลบงบประมาณ';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'ลบวงเงิน “$name” ไหม';
  }

  @override
  String get overallTotal => 'ยอดรวมทั้งหมด';

  @override
  String get editBudget => 'แก้ไขงบประมาณ';

  @override
  String get addBudget => 'เพิ่มงบประมาณ';

  @override
  String get lockedFieldsNote =>
      'เปลี่ยนหมวดหมู่และช่วงเวลาหลังสร้างแล้วไม่ได้ หากต้องการเปลี่ยน ให้ลบงบประมาณนี้แล้วสร้างใหม่';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'มีงบประมาณรวมสำหรับช่วง $range อยู่แล้ว ให้แก้ไขงบนั้นแทนการสร้างใหม่';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'มีงบประมาณของหมวดหมู่ $category ที่ทับกับช่วง $range อยู่แล้ว';
  }

  @override
  String get budgetCalculationTitle => 'วิธีคำนวณงบประมาณ';

  @override
  String get budgetCalculationExplanation =>
      'ยอดใช้ไปนับเฉพาะรายจ่ายที่อยู่ในช่วงเวลานั้นพอดีและอยู่ในกระเป๋าสกุลเงินเดียวกัน รายการที่บันทึกล่วงหน้าสำหรับช่วงถัดไปจะยังไม่นับ แต่ละหมวดหมู่มีงบประมาณได้หนึ่งรายการต่อช่วง และช่วงเวลาต้องไม่ทับกัน';

  @override
  String get periodTypeLabel => 'ประเภทช่วงเวลา';

  @override
  String get choosePeriodType => 'เลือกประเภทช่วงเวลา';

  @override
  String get periodTypeDay => 'วัน';

  @override
  String get periodTypeWeek => 'สัปดาห์';

  @override
  String get periodTypeMonth => 'เดือน';

  @override
  String get periodTypeQuarter => 'ไตรมาส';

  @override
  String get periodTypeYear => 'ปี';

  @override
  String get periodTypeAll => 'ทั้งหมด';

  @override
  String get periodTypeCustom => 'กำหนดเอง';

  @override
  String get timeRangeSheetTitle => 'ช่วงเวลา';

  @override
  String get periodAppliedLabel => 'ช่วงเวลาที่ใช้';

  @override
  String get customStartDateLabel => 'ตั้งแต่';

  @override
  String get customEndDateLabel => 'ถึง';

  @override
  String get repeatBudgetLabel => 'ทำซ้ำ';

  @override
  String get repeatBudgetHelpText =>
      'เมื่อช่วงนี้สิ้นสุด ช่วงถัดไปจะถูกสร้างอัตโนมัติด้วยระยะเวลาและวงเงินเท่าเดิม';

  @override
  String get editRecurringTransactionTitle => 'แก้ไขรายการประจำ';

  @override
  String get recurringTransactionTitle => 'รายการประจำ';

  @override
  String get descriptionLabel => 'รายละเอียด';

  @override
  String get walletLabel => 'กระเป๋า';

  @override
  String get loadingEllipsis => 'กำลังโหลด...';

  @override
  String get repeatLabel => 'ทำซ้ำ';

  @override
  String get startFrom => 'เริ่มวันที่';

  @override
  String get endLabel => 'สิ้นสุด';

  @override
  String get noLimit => 'ไม่จำกัด';

  @override
  String get dayOfMonthLabel => 'วันที่ของเดือน';

  @override
  String followStartDate(int day) {
    return 'เหมือนวันที่เริ่ม ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'วันที่ $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' วันที่ $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor บันทึก $amount ($category) ลงในกระเป๋า $wallet โดยอัตโนมัติ';
  }

  @override
  String get couldNotLoadList => 'โหลดรายการไม่ได้';

  @override
  String get addRule => 'เพิ่มกฎ';

  @override
  String get noRecurringTransactionsYet => 'ยังไม่มีรายการประจำ';

  @override
  String get recurringTransactionExplanation =>
      'สร้างกฎสำหรับสิ่งที่เกิดซ้ำ เช่น ค่าเช่า เงินเดือน หรือค่าสมาชิก แอปจะบันทึกรายการให้อัตโนมัติเมื่อถึงกำหนด';

  @override
  String nextOccurrence(String date) {
    return 'ครั้งถัดไป: $date';
  }

  @override
  String get paused => 'หยุดชั่วคราว';

  @override
  String get holdToDelete => 'กดค้างเพื่อลบ';

  @override
  String get deleteRuleTitle => 'ลบกฎ';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'ลบ “$description” ไหม รายการที่สร้างไปแล้วจะยังอยู่';
  }

  @override
  String get editReminder => 'แก้ไขการเตือน';

  @override
  String get newReminder => 'การเตือนใหม่';

  @override
  String get whatToRemind => 'เตือนเรื่องอะไร';

  @override
  String get whatToRemindHint => 'เช่น จ่ายค่าเช่า';

  @override
  String get reminderTypeLabel => 'ประเภทการเตือน';

  @override
  String get typeBill => 'บิล';

  @override
  String get typeCustom => 'กำหนดเอง';

  @override
  String get reminderDateLabel => 'วันที่เตือน';

  @override
  String get reminderTimeLabel => 'เวลาเตือน';

  @override
  String get relatedBudgetLabel => 'งบประมาณที่เกี่ยวข้อง';

  @override
  String get relatedGoalLabel => 'เป้าหมายที่เกี่ยวข้อง';

  @override
  String get notAttached => 'ไม่ได้ผูกไว้';

  @override
  String get reminderHintText =>
      'โทรศัพท์จะแสดงการแจ้งเตือนเมื่อถึงเวลา แม้ขณะออฟไลน์';

  @override
  String get noBudgetsToAttach => 'ยังไม่มีงบประมาณให้ผูก';

  @override
  String get noGoalsToAttach => 'ยังไม่มีเป้าหมายให้ผูก';

  @override
  String get reminderHintWeb =>
      'เวอร์ชันเว็บส่งการแจ้งเตือนไม่ได้ โปรดดูสิ่งที่ถึงกำหนดในหน้าการเตือน หากต้องการรับแจ้งเตือนตรงเวลา ให้ใช้แอปบนโทรศัพท์';

  @override
  String get remindersTitle => 'การเตือน';

  @override
  String get couldNotLoadReminders => 'โหลดการเตือนไม่ได้';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'ต้องทำ';

  @override
  String get doneSection => 'เสร็จสิ้น';

  @override
  String get addReminder => 'เพิ่มการเตือน';

  @override
  String get noRemindersYet => 'ยังไม่มีการเตือน';

  @override
  String get reminderListExplanation =>
      'จดสิ่งที่ถึงกำหนด เช่น ค่าเช่า หนี้ หรือการทบทวนงบประมาณ จะได้ไม่พลาด';

  @override
  String get unmark => 'ยกเลิกเครื่องหมาย';

  @override
  String get markDone => 'ทำเครื่องหมายว่าเสร็จแล้ว';

  @override
  String get holdToDeleteMultiline => 'กดค้าง\nเพื่อลบ';

  @override
  String dueNow(String time) {
    return 'ถึงกำหนดแล้ว — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'เกินกำหนด $_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'วันนี้ $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'พรุ่งนี้ $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'เหลืออีก $_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'ลบการเตือน';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'ลบ “$title” ไหม';
  }

  @override
  String get upgradePlanPageTitle => 'อัปเกรดแพ็กเกจ';

  @override
  String get upgradeAccountHeading => 'อัปเกรดบัญชี';

  @override
  String get inUse => 'ใช้งานอยู่';

  @override
  String expiresOn(String date) {
    return 'หมดอายุ $date';
  }

  @override
  String get logoutDeviceTooltip => 'ออกจากระบบอุปกรณ์นี้';

  @override
  String get logoutDeviceTitle => 'ออกจากระบบอุปกรณ์นี้ไหม';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName จะออกจากระบบและต้องเข้าสู่ระบบใหม่\n\nข้อมูลของคุณไม่ได้รับผลกระทบ กระเป๋า รายการ และงบประมาณยังอยู่บนเซิร์ฟเวอร์';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'ใช้อยู่ $used/$max อุปกรณ์';
  }

  @override
  String get deviceQuotaFullMessage =>
      'ครบจำนวนที่กำหนดแล้ว ออกจากระบบอุปกรณ์หนึ่งก่อนเพิ่มอุปกรณ์ใหม่';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max กระเป๋า',
    );
    return 'แพ็กเกจฟรีมีได้สูงสุด $_temp0 ต้องใช้ Premium เพื่อสร้างเพิ่ม';
  }

  @override
  String get freePlanCategoryLimit =>
      'แพ็กเกจฟรีสร้างหมวดหมู่รายจ่ายไม่ได้ แต่ยังใช้หมวดหมู่ที่มีมาให้ได้';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'แพ็กเกจฟรีสร้างหมวดหมู่รายจ่ายไม่ได้ เลือกหมวดหมู่ที่มีมาให้สำหรับ: $names';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'จำนวนอุปกรณ์สูงสุดขึ้นอยู่กับแพ็กเกจของคุณ';

  @override
  String get deviceCalculationTitle => 'วิธีนับอุปกรณ์';

  @override
  String get deviceCalculationExplanation =>
      'อุปกรณ์แต่ละเครื่องนับครั้งเดียว แม้จะเข้าสู่ระบบหลายครั้ง เมื่อออกจากระบบแล้วจะมีที่ว่างทันที การติดตั้งแอปใหม่นับเป็นอุปกรณ์ใหม่';

  @override
  String get noDevicesRecordedYet => 'ยังไม่มีอุปกรณ์ที่บันทึกไว้';

  @override
  String get pullToReloadHint =>
      'ดึงลงเพื่อโหลดใหม่ หากยังว่างอยู่ ให้ลองเข้าสู่ระบบอีกครั้ง';

  @override
  String get currentDeviceBadge => 'อุปกรณ์นี้';

  @override
  String lastActive(String label) {
    return 'ใช้งานล่าสุด: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices อุปกรณ์',
    );
    return 'ครบ $_temp0แล้ว';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'เลือกอุปกรณ์ที่จะออกจากระบบ แล้วอุปกรณ์นี้จะเข้าสู่ระบบ';

  @override
  String get phoneNumberLabel => 'หมายเลขโทรศัพท์';

  @override
  String get phoneNumberHint => 'เช่น 0912345678';

  @override
  String get dateOfBirthLabel => 'วันเกิด';

  @override
  String get notSetYet => 'ยังไม่ได้ตั้ง';

  @override
  String get addressLabel => 'ที่อยู่';

  @override
  String get addressHint => 'เช่น 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'แปลงจากสกุลเงินอื่น';

  @override
  String get convertCurrencyTitle => 'แปลงอัตราแลกเปลี่ยน';

  @override
  String get convertFromLabel => 'ตั้งแต่';

  @override
  String get convertAmountHint => 'กรอกจำนวนเงิน';

  @override
  String get applyAction => 'ใช้';

  @override
  String get checkRateAction => 'ดูอัตรา';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'แปลงจาก $amount ตามอัตราอ้างอิง';
  }

  @override
  String get convertHelperNote =>
      'เป็นเพียงคำแนะนำขณะกรอกจำนวนเงิน ไม่ได้นำไปใช้กับยอดเงินหรือยอดรวมโดยอัตโนมัติ';

  @override
  String get insightWeekTitle => 'สัปดาห์นี้เทียบกับสัปดาห์ที่แล้ว';

  @override
  String get insightMonthTitle => 'เดือนนี้เทียบกับเดือนที่แล้ว';

  @override
  String get thisWeekLabel => 'สัปดาห์นี้';

  @override
  String get lastWeekLabel => 'สัปดาห์ที่แล้ว';

  @override
  String get thisMonthLabel => 'เดือนนี้';

  @override
  String get noPreviousPeriodToCompare => 'ยังไม่มีข้อมูลของช่วงก่อนหน้า';

  @override
  String get insightHelpText =>
      'เปรียบเทียบเงินเข้าและเงินออกระหว่างสองช่วงที่ต่อเนื่องกัน ใช้อ้างอิงเท่านั้น ไม่มีผลต่อยอดเงินหรือยอดรวมที่บันทึกไว้';

  @override
  String get settingsTitle => 'การตั้งค่า';

  @override
  String get displaySection => 'การแสดงผล';

  @override
  String get systemSection => 'ระบบ';

  @override
  String get databaseSection => 'ฐานข้อมูล';

  @override
  String get firstDayOfWeekLabel => 'วันแรกของสัปดาห์';

  @override
  String get weekdayMonday => 'วันจันทร์';

  @override
  String get weekdaySunday => 'วันอาทิตย์';

  @override
  String get moneyDisplayStyleLabel => 'รูปแบบการแสดงจำนวนเงิน';

  @override
  String get moneyAbbreviateLabel => 'ย่อจำนวนเงินที่มาก';

  @override
  String get moneyShowCurrencyUnitLabel => 'แสดงหน่วยสกุลเงิน';

  @override
  String get moneyAlwaysShowDecimalsSection => 'แสดงทศนิยมเสมอ';

  @override
  String get moneyDecimalSeparatorSection => 'ตัวคั่นทศนิยม';

  @override
  String get moneyNegativeStyleSection => 'รูปแบบจำนวนบวก/ลบ';

  @override
  String get moneyNegativeStyleDefault => 'สีเริ่มต้น';

  @override
  String get moneyNegativeStyleSign => 'ใช้เครื่องหมาย +/-';

  @override
  String get moneyNegativeStyleParentheses => 'ใช้วงเล็บ ( )';

  @override
  String get dateFormatLabel => 'รูปแบบวันที่';

  @override
  String get overviewDisplayModeLabel => 'โหมดการแสดงภาพรวม';

  @override
  String get chooseOverviewDisplayMode => 'เลือกโหมดการแสดงผล';

  @override
  String get overviewModeMoneyInOut => 'เงินเข้า/เงินออก';

  @override
  String get overviewModeBalance => 'ยอดยกมา/ยอดคงเหลือปลายงวด';

  @override
  String get openingBalanceLabel => 'ยอดยกมา';

  @override
  String get closingBalanceLabel => 'ยอดคงเหลือปลายงวด';

  @override
  String get todayAllowance => 'วันนี้ใช้ได้อีก';

  @override
  String get todayAllowanceOver => 'เกินงบประมาณเดือนนี้';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'อิงจากงบประมาณรายเดือน เหลืออีก $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'วงเงินรายเดือน';

  @override
  String periodLimitTitle(String period) {
    return '$period วงเงิน';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'เหลืออีก $_temp0 วันละ $amount';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'เหลืออีก $_temp0';
  }

  @override
  String get budgetGroupMonthly => 'รายเดือน';

  @override
  String get budgetGroupOther => 'ช่วงอื่นๆ';

  @override
  String budgetOverBy(String amount) {
    return 'เกิน $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'เหลือ $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'วงเงิน $amount';
  }

  @override
  String get budgetProjected => 'คาดการณ์';

  @override
  String get noBudgetsForFilter => 'ไม่มีงบประมาณสำหรับช่วงประเภทนี้';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'งบประมาณ $name เหลือ $left หลังรายการนี้เหลือ $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'งบประมาณ $name เหลือ $left รายการนี้จะทำให้เกิน $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'งบประมาณ $name เกินไปแล้ว $over';
  }

  @override
  String get filterAll => 'ทั้งหมด';

  @override
  String get filterExpense => 'รายจ่าย';

  @override
  String get filterIncome => 'รายรับ';

  @override
  String get filterDebt => 'หนี้';

  @override
  String get filterTransfer => 'โอน';

  @override
  String get noTransactionsOfType => 'ไม่มีรายการประเภทนี้ในช่วงนี้';

  @override
  String get moneyDifference => 'ส่วนต่าง';

  @override
  String get otherCategory => 'อื่นๆ';

  @override
  String get accountGroupMoney => 'เงินของฉัน';

  @override
  String get accountGroupSecurity => 'ความปลอดภัยและการตั้งค่า';

  @override
  String get freePlanShort => 'ฟรี';

  @override
  String get yesterdayShort => 'เมื่อวาน';

  @override
  String get todayShort => 'วันนี้';

  @override
  String get themeDark => 'มืด';

  @override
  String get themeSystem => 'ระบบ';

  @override
  String get forgotPassword => 'ลืมรหัสผ่านใช่ไหม';

  @override
  String get forgotPasswordTitle => 'ลืมรหัสผ่าน';

  @override
  String get forgotPasswordIntro =>
      'กรอกอีเมลที่ใช้สมัคร เราจะส่งลิงก์สำหรับตั้งรหัสผ่านใหม่ให้';

  @override
  String get sendResetLink => 'ส่งลิงก์';

  @override
  String get backToLogin => 'กลับไปหน้าเข้าสู่ระบบ';

  @override
  String get resendResetLink => 'ไม่ได้รับใช่ไหม ส่งอีกครั้ง';

  @override
  String get resetLinkSentTitle => 'ตรวจสอบกล่องจดหมาย';

  @override
  String resetLinkSentMessage(String email) {
    return 'หาก $email ลงทะเบียนไว้ ลิงก์ตั้งรหัสผ่านใหม่จะมาถึงในไม่กี่นาที โปรดตรวจสอบโฟลเดอร์สแปมด้วย';
  }

  @override
  String get deleteAccount => 'ลบบัญชี';

  @override
  String get deleteForever => 'ลบถาวร';

  @override
  String get deleteAccountWarningTitle => 'การดำเนินการนี้ย้อนกลับไม่ได้';

  @override
  String get deleteAccountWarning =>
      'กระเป๋า รายการ งบประมาณ เป้าหมาย การเตือน และแพ็กเกจปัจจุบันทั้งหมดจะถูกลบออกจากเซิร์ฟเวอร์และอุปกรณ์นี้ หากต้องการเก็บสำเนา ให้ส่งออกเป็น CSV ก่อน';

  @override
  String get deleteAccountPasswordHint => 'กรอกรหัสผ่านเพื่อยืนยัน';

  @override
  String get deleteAccountGoogleHint =>
      'สมัครด้วย Google และไม่มีรหัสผ่านใช่ไหม';

  @override
  String get confirmWithGoogle => 'ยืนยันด้วย Google';

  @override
  String get deleteAccountConfirmTitle => 'ลบบัญชีนี้ไหม';

  @override
  String get deleteAccountConfirmMessage =>
      'ข้อมูลทั้งหมดจะถูกลบทันทีและกู้คืนไม่ได้';

  @override
  String get newCategory => 'หมวดหมู่ใหม่';

  @override
  String get parentCategoryLabel => 'หมวดหมู่หลัก';

  @override
  String get noParentCategory => 'ไม่มี';

  @override
  String get futureTransactionHint =>
      'ตั้งเวลาไว้: ยอดเงินจะเปลี่ยนเมื่อถึงวันที่นี้เท่านั้น';

  @override
  String budgetIncludesChildren(String names) {
    return 'รวมรายจ่ายในหมวดหมู่ย่อย: $names';
  }

  @override
  String get addCategory => 'เพิ่มหมวดหมู่';

  @override
  String get editCategory => 'แก้ไขหมวดหมู่';

  @override
  String get categoryNameHint => 'ชื่อหมวดหมู่';

  @override
  String get categoryGroupLabel => 'กลุ่ม';

  @override
  String get chooseCategoryGroup => 'เลือกกลุ่ม';

  @override
  String get chooseIcon => 'เลือกไอคอน';

  @override
  String get iconGroupFamily => 'ครอบครัว';

  @override
  String get iconGroupMoney => 'เงิน';

  @override
  String get iconLabel => 'ไอคอน';

  @override
  String get myCategoriesSection => 'ของคุณ';

  @override
  String get systemCategoriesSection => 'มีมาให้';

  @override
  String get noCustomCategories => 'คุณยังไม่ได้สร้างหมวดหมู่ แตะเพื่อเพิ่ม';

  @override
  String get categoryHidden => 'ซ่อนอยู่';

  @override
  String get hideCategory => 'ซ่อน';

  @override
  String get showCategory => 'แสดงอีกครั้ง';

  @override
  String deleteCategoryTitle(String name) {
    return 'ลบหมวดหมู่ $name ไหม';
  }

  @override
  String get deleteCategoryMessage =>
      'รายการและงบประมาณของคุณไม่ได้รับผลกระทบ หมวดหมู่ที่ใช้อยู่ซ่อนได้เท่านั้น ลบไม่ได้';

  @override
  String get accountGroupInfo => 'ข้อมูล';

  @override
  String get contactUs => 'ติดต่อเรา';

  @override
  String get registerAgreement =>
      'การสร้างบัญชีถือว่าคุณยอมรับ[ข้อกำหนดการใช้งาน]และ[นโยบายความเป็นส่วนตัว]';

  @override
  String get termsOfUse => 'ข้อกำหนดการใช้งาน';

  @override
  String get privacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get openSourceLicenses => 'ใบอนุญาตโอเพนซอร์ส';

  @override
  String get aboutDescription =>
      'ติดตามรายจ่าย กระเป๋า งบประมาณ และเป้าหมายการออม';

  @override
  String get faqCurrencyQ => 'ทำไมกระเป๋า USD ของฉันไม่ถูกรวมในยอดรวม';

  @override
  String get faqCurrencyA =>
      'แต่ละสกุลเงินนับแยกกันและไม่มีการแปลง อัตราแลกเปลี่ยนเปลี่ยนทุกวัน ยอดที่รวมกันจึงไม่ใช่ยอดเงินจริง';

  @override
  String get faqFutureQ => 'รายการในอนาคตนับในงบประมาณไหม';

  @override
  String get faqFutureA =>
      'ยังไม่นับ รายการที่บันทึกล่วงหน้าจะนับว่าใช้ไปเมื่อถึงวันที่ของรายการเท่านั้น';

  @override
  String get faqAllowanceQ => '“วันนี้ใช้ได้อีก” คำนวณอย่างไร';

  @override
  String get faqAllowanceA =>
      'คือยอดงบประมาณรายเดือนที่เหลือหารด้วยจำนวนวันที่เหลือ รวมวันนี้ด้วย การ์ดนี้จะไม่แสดงหากคุณไม่มีงบประมาณรายเดือน';

  @override
  String get faqOfflineQ => 'ใช้แอปแบบออฟไลน์ได้ไหม';

  @override
  String get faqOfflineA =>
      'ได้สำหรับกระเป๋า รายการ และงบประมาณ ข้อมูลจะถูกส่งเมื่อกลับมาออนไลน์ ส่วนหมวดหมู่ การเตือน และรายการประจำต้องเชื่อมต่ออินเทอร์เน็ต';

  @override
  String get faqCategoryQ => 'ทำไมฉันลบหมวดหมู่ไม่ได้';

  @override
  String get faqCategoryA =>
      'หมวดหมู่ที่ใช้อยู่ในรายการ งบประมาณ หรือรายการประจำซ่อนได้เท่านั้น หมวดหมู่จะไม่แสดงให้เลือกอีก แต่ประวัติของคุณยังอยู่ครบ';

  @override
  String get faqDeviceQ => 'ถ้าเปลี่ยนโทรศัพท์ ข้อมูลจะหายไหม';

  @override
  String get faqDeviceA =>
      'ไม่หาย เข้าสู่ระบบด้วยบัญชีเดิมแล้วข้อมูลจะดาวน์โหลดอัตโนมัติ เปิดแอปในโทรศัพท์เครื่องเก่าขณะออนไลน์ก่อน เพื่อส่งสิ่งที่บันทึกไว้ตอนออฟไลน์';

  @override
  String get comingSoon => 'เร็วๆ นี้';

  @override
  String get plansComingSoonMessage =>
      'แพ็กเกจเหล่านี้ยังอยู่ระหว่างการพัฒนาและยังซื้อไม่ได้ ทุกอย่างในเวอร์ชันฟรียังใช้งานได้ตามปกติ';

  @override
  String get transactionTypeLabel => 'ประเภทรายการ';

  @override
  String get categoryTypeLabel => 'ประเภทหมวดหมู่';

  @override
  String get clearFilter => 'ล้างตัวกรอง';

  @override
  String get shareWallet => 'แชร์กระเป๋า';

  @override
  String get inviteByEmail => 'เชิญทางอีเมล';

  @override
  String get shareWalletExplanation =>
      'คนที่คุณเชิญต้องตอบรับก่อนจึงจะเห็นกระเป๋า พวกเขาจะเห็นรายการทั้งหมดและชื่อหมวดหมู่ที่คุณสร้าง มีเพียงคุณที่แก้ไขหรือลบกระเป๋าและเชิญคนอื่นได้';

  @override
  String get shareWaiting => 'รอการตอบรับ';

  @override
  String get permissionView => 'ดูได้อย่างเดียว';

  @override
  String get permissionWrite => 'เพิ่มรายการได้';

  @override
  String get permissionViewDescription =>
      'ดูยอดเงินและรายการได้ แต่เปลี่ยนแปลงไม่ได้';

  @override
  String get permissionWriteDescription =>
      'เพิ่มรายการได้ และแก้ไขหรือลบรายการที่ตนเพิ่มได้';

  @override
  String get removeMember => 'นำออกจากกระเป๋า';

  @override
  String get cancelInvitation => 'ยกเลิกคำเชิญ';

  @override
  String get shareEmptyTitle => 'กระเป๋านี้ยังไม่ได้แชร์';

  @override
  String get shareEmptyHint => 'เชิญคนอื่นทางอีเมลเพื่อติดตามกระเป๋านี้ด้วยกัน';

  @override
  String get inviteEmailHint => 'อีเมลของคนที่จะเชิญ';

  @override
  String get inviteExplanation =>
      'พวกเขาจะได้รับอีเมล และเห็นคำเชิญในแอปเมื่อเข้าสู่ระบบด้วยอีเมลนี้ หากยังไม่มีบัญชี จะเห็นหลังจากสมัครด้วยอีเมลนี้';

  @override
  String get sendInvitation => 'ส่งคำเชิญ';

  @override
  String get walletInvitations => 'คำเชิญกระเป๋า';

  @override
  String get noInvitationsTitle => 'ไม่มีคำเชิญ';

  @override
  String get noInvitationsHint =>
      'เมื่อมีคนเชิญคุณร่วมใช้กระเป๋า คำเชิญจะแสดงที่นี่';

  @override
  String get declineInvitation => 'ปฏิเสธ';

  @override
  String get acceptInvitation => 'ตอบรับ';

  @override
  String get sharedWithMe => 'แชร์กับคุณ';

  @override
  String get walletOwnerLabel => 'เจ้าของ';

  @override
  String get yourPermissionLabel => 'สิทธิ์ของคุณ';

  @override
  String get leaveWallet => 'ออกจากกระเป๋านี้';

  @override
  String get readOnlyTransactionNote => 'คุณดูรายการนี้ได้อย่างเดียว';

  @override
  String changePermissionTo(String permission) {
    return 'เปลี่ยนเป็น $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name จะไม่เห็นกระเป๋านี้อีก รายการที่เขาเพิ่มไว้จะยังอยู่';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'คำเชิญที่ส่งถึง $email จะใช้ไม่ได้อีก';
  }

  @override
  String invitedBy(String name, String email) {
    return 'เชิญโดย $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'รออยู่ $count รายการ';
  }

  @override
  String get walletEventsShared =>
      'คนที่ใช้กระเป๋าร่วมกันจะเห็นกิจกรรมที่ผูกกับกระเป๋านั้นด้วย';

  @override
  String walletOfOwner(String name) {
    return 'เจ้าของ: $name';
  }

  @override
  String recordedBy(String name) {
    return 'โดย $name';
  }

  @override
  String get recordedByMe => 'เพิ่มโดยคุณ';

  @override
  String get recorder => 'เพิ่มโดย';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'คุณจะไม่เห็น $wallet อีก รายการที่คุณเพิ่มไว้จะยังอยู่ในกระเป๋าของ $owner';
  }

  @override
  String get verifyEmail => 'ยืนยันอีเมล';

  @override
  String get emailNotVerified => 'ยังไม่ยืนยัน';

  @override
  String get wrongEmailGoBack => 'อีเมลผิดใช่ไหม กลับไปแก้ไข';

  @override
  String get verifyEmailReason =>
      'คำเชิญกระเป๋าส่งทางอีเมล แอปจึงต้องรู้ว่าที่อยู่นี้เป็นของคุณ';

  @override
  String get verifyEmailToSeeInvitations => 'ยืนยันอีเมลเพื่อดูคำเชิญ';

  @override
  String verificationCodeSent(String email) {
    return 'เราส่งรหัส 6 หลักไปที่ $email แล้ว รหัสใช้ได้ 15 นาที โปรดตรวจสอบโฟลเดอร์สแปมด้วย';
  }

  @override
  String get resendCode => 'ส่งรหัสอีกครั้ง';

  @override
  String resendCodeIn(int seconds) {
    return 'ส่งรหัสอีกครั้งใน $seconds วิ';
  }

  @override
  String get confirmCode => 'ยืนยัน';

  @override
  String get appLock => 'ล็อกแอป';

  @override
  String get appLockWithPin => 'ล็อกด้วย PIN';

  @override
  String get appLockOn => 'เปิด';

  @override
  String get appLockOff => 'ปิด';

  @override
  String get appLockExplain =>
      'แอปจะล็อกเมื่อเปิดใหม่ หรือหลังจากคุณออกไปนาน 30 วินาทีขึ้นไป การออกจากระบบจะปิดการล็อก';

  @override
  String get unlockWithBiometrics => 'ปลดล็อกด้วยลายนิ้วมือหรือใบหน้า';

  @override
  String get biometricReason => 'ยืนยันว่าเป็นคุณเพื่อเปิดแอป';

  @override
  String get changePin => 'เปลี่ยน PIN';

  @override
  String get createPin => 'สร้าง PIN';

  @override
  String get createPinHint => 'เลือกตัวเลขที่มีแต่คุณรู้';

  @override
  String get repeatPin => 'กรอก PIN ซ้ำ';

  @override
  String get repeatPinHint => 'กรอกตัวเลขเดิมอีกครั้ง';

  @override
  String get useFourDigitPin => 'ใช้ PIN 4 หลัก';

  @override
  String get useSixDigitPin => 'ใช้ PIN 6 หลัก';

  @override
  String get enterPin => 'กรอก PIN';

  @override
  String get enterCurrentPin => 'กรอก PIN ปัจจุบัน';

  @override
  String get wrongPin => 'PIN ไม่ถูกต้อง';

  @override
  String get pinMismatch => 'PIN ไม่ตรงกัน โปรดเริ่มใหม่';

  @override
  String get pinTooEasy => 'PIN นี้เดาง่ายเกินไป เลือกรหัสอื่น';

  @override
  String get pinErase => 'ลบหนึ่งหลัก';

  @override
  String get forgotPin => 'ลืม PIN';

  @override
  String get forgotPinExplain =>
      'คุณจะออกจากระบบ เข้าสู่ระบบอีกครั้งเพื่อใช้งานต่อและตั้ง PIN ใหม่ ข้อมูลในอุปกรณ์นี้จะยังอยู่';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds วินาที',
    );
    return 'ลองผิดหลายครั้งเกินไป ลองอีกครั้งใน $_temp0';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'กรอกแล้ว $count จาก $total หลัก';
  }

  @override
  String get debtBook => 'สมุดหนี้';

  @override
  String get addDebt => 'เพิ่มหนี้';

  @override
  String get debtOwedToMe => 'คนอื่นติดฉัน';

  @override
  String get debtIOwe => 'ฉันติดคนอื่น';

  @override
  String get debtSettled => 'ชำระครบแล้ว';

  @override
  String get debtTheyOweMe => 'ยังติดฉันอยู่';

  @override
  String get debtIOweThem => 'ฉันยังติดอยู่';

  @override
  String get debtCollect => 'บันทึกการรับคืน';

  @override
  String get debtRepay => 'บันทึกการชำระ';

  @override
  String get debtSetReminder => 'ตั้งการเตือน';

  @override
  String get debtPerson => 'ผู้ยืม/ผู้ให้ยืม';

  @override
  String get debtPersonHint => 'กรอกชื่อ';

  @override
  String debtSamePerson(String name) {
    return 'ใช้ชื่อที่มีอยู่แล้วในสมุดหนี้: $name';
  }

  @override
  String get debtRename => 'เปลี่ยนชื่อหรือรวม';

  @override
  String debtMergeWith(String target) {
    return 'รวมกับ $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'เปลี่ยนชื่อ $source เป็น $target ไหม';
  }

  @override
  String debtRenameNote(String source) {
    return 'รายการยืมและคืนเงินทั้งหมดของ $source จะใช้ชื่อใหม่';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'รายการยืมและคืนเงินทั้งหมดของ $source จะย้ายไปที่ $target รวมเฉพาะเมื่อเป็นคนเดียวกัน เพราะยกเลิกไม่ได้';
  }

  @override
  String get debtDueDate => 'วันครบกำหนด';

  @override
  String get debtNoDueDate => 'ไม่มีวันครบกำหนด';

  @override
  String get debtClearDueDate => 'ล้างวันครบกำหนด';

  @override
  String get debtDueToday => 'ครบกำหนดวันนี้';

  @override
  String get debtUnnamed => 'ไม่มีชื่อ';

  @override
  String get debtUnnamedHint => 'เพิ่มชื่อเพื่อรวมไว้ในสมุดหนี้';

  @override
  String get debtNotCountedYet => 'กำลังจะมาถึง ยังไม่นับ';

  @override
  String get debtPersonEmpty => 'ไม่มีอะไรค้างอยู่ที่นี่';

  @override
  String get debtBookEmpty =>
      'ยังไม่มีหนี้ บันทึกเงินที่ให้ยืมหรือยืมมาพร้อมชื่อ แล้วแอปจะติดตามยอดที่เหลือ';

  @override
  String get debtBookExplain =>
      'ยอดคงเหลือมาจากรายการหนี้ที่มีชื่อ เมื่อมีการคืนบางส่วน ให้บันทึกการรับคืนหรือการชำระด้วยชื่อเดียวกัน ส่วนดอกเบี้ยให้บันทึกเป็นรายรับหรือรายจ่ายแยกต่างหาก';

  @override
  String debtDueOn(String date) {
    return 'ครบกำหนด $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'เกินกำหนด $days วัน',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'หนี้ที่ไม่มีชื่อ $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'เก็บเงินจาก $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'ชำระคืน $name: $amount';
  }

  @override
  String get quickEntry => 'บันทึกด่วน';

  @override
  String get quickEntryHint => 'เช่น กาแฟ 65';

  @override
  String get quickEntryExamples =>
      'พิมพ์หนึ่งบรรทัดพร้อมจำนวนเงิน แล้วแอปจะเลือกหมวดหมู่ให้:\n• ข้าวเที่ยง 60 เมื่อวาน\n• แท็กซี่ 120 วันจันทร์\n• ให้สมชายยืม 500';

  @override
  String get quickEntryNoAmount => 'ยังไม่มีจำนวนเงิน';

  @override
  String get quickEntryEditMore => 'แก้ไขเพิ่มเติม';

  @override
  String get quickEntryDate => 'วันที่';

  @override
  String get importFile => 'นำเข้าจาก CSV/Excel';

  @override
  String get importIntro => 'นำรายการจากแอปอื่นหรือสเปรดชีตเข้ามา';

  @override
  String get importHelp =>
      'ไฟล์ .xlsx หรือ .csv ที่มีคอลัมน์วันที่และคอลัมน์จำนวนเงิน หากมีคอลัมน์หมวดหมู่ กระเป๋า และโน้ตก็จะนำมาใช้ด้วย\n\nคุณตรวจสอบทุกอย่างได้ก่อนนำเข้า และเลิกทำได้ทันทีหลังจากนั้น';

  @override
  String get importChooseFile => 'เลือกไฟล์';

  @override
  String get importOtherFile => 'เลือกไฟล์อื่น';

  @override
  String get importNeedWallet => 'สร้างอย่างน้อยหนึ่งกระเป๋าก่อนนำเข้า';

  @override
  String get importColumns => 'คอลัมน์ในไฟล์';

  @override
  String get importColumnsMissing => 'ระบุว่าคอลัมน์ไหนเป็นวันที่และจำนวนเงิน';

  @override
  String get importColumnNone => 'ไม่มี';

  @override
  String get importFieldDate => 'วันที่';

  @override
  String get importFieldAmount => 'จำนวนเงิน';

  @override
  String get importFieldMoneyIn => 'เงินเข้า';

  @override
  String get importFieldMoneyOut => 'เงินออก';

  @override
  String get importFieldType => 'ประเภท (รายรับ/รายจ่าย)';

  @override
  String get importFieldCategory => 'หมวดหมู่';

  @override
  String get importFieldWallet => 'กระเป๋า';

  @override
  String get importFieldCurrency => 'สกุลเงิน';

  @override
  String get importFieldNote => 'โน้ต';

  @override
  String get importFieldPerson => 'ผู้ยืม/ผู้ให้ยืม';

  @override
  String get importFieldDueDate => 'วันครบกำหนด';

  @override
  String get importWallets => 'นำเข้าไปยังกระเป๋า';

  @override
  String get importWalletUnnamed => 'รายการทั้งหมด';

  @override
  String get importCategories => 'หมวดหมู่ที่ยังไม่มีในแอป';

  @override
  String get importCategoryUnnamed => 'ไม่ได้ระบุหมวดหมู่';

  @override
  String get importSimilarNames => 'ชื่อที่คล้ายกัน';

  @override
  String get importSimilarNamesHelp =>
      'เปิดหากเป็นคนเดียวกัน เพื่อไม่ให้สมุดหนี้แยกเป็นสองคน';

  @override
  String importRecordAs(String name, String target) {
    return 'บันทึก $name เป็น $target';
  }

  @override
  String get importKeepBalance => 'คงยอดเงินในกระเป๋าไว้';

  @override
  String get importKeepBalanceHelp =>
      'เปิดหากยอดเงินในกระเป๋าถูกต้องอยู่แล้ว แอปจะเพิ่มรายการปรับยอดหนึ่งรายการก่อนรายการแรก ปิดหากเป็นกระเป๋าใหม่ที่ยังว่าง';

  @override
  String get importBalanceAfter => 'ยอดเงินหลังนำเข้า';

  @override
  String get importSample => 'ดูตัวอย่าง';

  @override
  String get importNothing => 'ไม่มีรายการใหม่ให้นำเข้า';

  @override
  String get importTransfersNote =>
      'การโอนจะบันทึกเป็นการปรับยอดเงิน ไม่ใช่รายรับหรือรายจ่าย';

  @override
  String get importUndo => 'เลิกทำ';

  @override
  String get importUndone => 'เลิกทำแล้ว หมวดหมู่ที่สร้างใหม่จะยังอยู่';

  @override
  String get importFinish => 'เสร็จสิ้น';

  @override
  String get importNoGroup =>
      'ยังไม่ได้โหลดกลุ่มหมวดหมู่ เชื่อมต่ออินเทอร์เน็ตแล้วลองอีกครั้ง';

  @override
  String importCategoryNew(String name) {
    return 'สร้าง “$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แถว',
    );
    return 'นำเข้าไม่ได้ $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'แถวที่ $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return 'ข้าม $_temp0ที่มีอยู่ในสมุดบัญชีแล้ว';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return 'นำเข้า $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return 'นำเข้าแล้ว $_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return '$_temp0 $from ถึง $to';
  }

  @override
  String get events => 'กิจกรรม';

  @override
  String get eventAdd => 'เพิ่มกิจกรรม';

  @override
  String get eventNew => 'กิจกรรมใหม่';

  @override
  String get eventEdit => 'แก้ไขกิจกรรม';

  @override
  String get eventEmpty => 'ยังไม่มีกิจกรรม';

  @override
  String get eventExplanation =>
      'รวมรายรับและรายจ่ายของโอกาสหนึ่งๆ เช่น ทริปหรืองานแต่งงาน เพื่อดูว่าใช้ไปเท่าไร';

  @override
  String get eventRunning => 'กำลังดำเนินอยู่';

  @override
  String get eventFinished => 'สิ้นสุดแล้ว';

  @override
  String get eventLoadFailed => 'โหลดกิจกรรมไม่ได้';

  @override
  String get eventName => 'ชื่อกิจกรรม';

  @override
  String get eventNameHint => 'ตัวอย่าง: ทริปดานัง';

  @override
  String get eventStart => 'วันที่เริ่ม';

  @override
  String get eventEnd => 'วันที่สิ้นสุด';

  @override
  String get eventNoEnd => 'ยังไม่ได้ตั้ง';

  @override
  String get eventWallet => 'กระเป๋า';

  @override
  String get eventAllWallets => 'กระเป๋าทั้งหมดของฉัน';

  @override
  String get eventEndBeforeStart => 'วันที่สิ้นสุดต้องไม่อยู่ก่อนวันที่เริ่ม';

  @override
  String eventFromDate(String date) {
    return 'จาก $date';
  }

  @override
  String get eventSpent => 'ใช้ไป';

  @override
  String get eventReceived => 'ได้รับ';

  @override
  String get eventNothingYet => 'ไม่มีรายการ';

  @override
  String get eventNoTransactions =>
      'ยังไม่มีรายการ เลือกกิจกรรมนี้ในรายละเอียดเพิ่มเติมเมื่อเพิ่มรายการ หรือเปิดโหมดท่องเที่ยวเพื่อให้เลือกให้อัตโนมัติ';

  @override
  String get eventNone => 'ไม่มีกิจกรรม';

  @override
  String get eventChoose => 'เลือกกิจกรรม';

  @override
  String get eventDeleteTitle => 'ลบกิจกรรม';

  @override
  String eventDeleteMessage(String name) {
    return 'ลบ “$name” ไหม รายการในกิจกรรมจะยังอยู่ในสมุดบัญชี';
  }

  @override
  String get travelMode => 'โหมดท่องเที่ยว';

  @override
  String get travelModeHelp =>
      'รายการใหม่จะเข้ากิจกรรมนี้โดยอัตโนมัติ และจะปิดเมื่อกิจกรรมสิ้นสุด';

  @override
  String get travelModeOn => 'เปิด';

  @override
  String get moreDetails => 'รายละเอียดเพิ่มเติม';

  @override
  String get excludeFromReport => 'ไม่รวมในรายงาน';

  @override
  String get excludeFromReportHelp =>
      'ยังเปลี่ยนยอดเงินในกระเป๋า แต่ไม่นับในรายรับ รายจ่าย งบประมาณ หรือรายงาน';

  @override
  String get excludedIncomeRow => 'รายรับที่ไม่รวมในรายงาน';

  @override
  String get excludedExpenseRow => 'รายจ่ายที่ไม่รวมในรายงาน';

  @override
  String get transferFee => 'ค่าธรรมเนียมการโอน';

  @override
  String get transferFeeAdd => 'เพิ่มค่าธรรมเนียม';

  @override
  String get transferFeeHelp =>
      'ค่าธรรมเนียมจะบันทึกเป็นรายจ่ายแยกในกระเป๋าต้นทาง';

  @override
  String get transferFeeCategory => 'หมวดหมู่ค่าธรรมเนียม';

  @override
  String get transferFeeNote => 'ค่าธรรมเนียมการโอน';

  @override
  String suggestedCategory(String name) {
    return 'แนะนำ: $name';
  }

  @override
  String get walletTypeCredit => 'บัตรเครดิต';

  @override
  String get walletTypeCreditSubtitle =>
      'ติดตามวงเงิน ยอดค้างชำระ และวันครบกำหนด';

  @override
  String get creditLimit => 'วงเงินเครดิต';

  @override
  String get creditOwed => 'ยอดค้างชำระ';

  @override
  String get creditOwedAtStart => 'ยอดค้างชำระเริ่มต้น';

  @override
  String get creditOwedHelp =>
      'กรอกยอดจากใบแจ้งยอดล่าสุด ทุกรายจ่ายผ่านบัตรจะเพิ่มยอดค้างชำระ และการโอนเงินเข้าบัตรคือการชำระคืน';

  @override
  String get creditAvailable => 'วงเงินที่ใช้ได้';

  @override
  String get statementDay => 'วันสรุปยอด';

  @override
  String get paymentDueDay => 'วันครบกำหนดชำระ';

  @override
  String dayOfEveryMonth(int day) {
    return 'วันที่ $day ของทุกเดือน';
  }

  @override
  String get dayOfMonthNote =>
      'เดือนที่ไม่มีวันที่นี้จะใช้วันสุดท้ายของเดือนแทน';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ในอีก $days วัน',
      one: 'พรุ่งนี้',
      zero: 'วันนี้',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ครบกำหนดในอีก $days วัน',
      one: 'ครบกำหนดพรุ่งนี้',
      zero: 'ครบกำหนดวันนี้',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'คุณค้างชำระ $amount';
  }

  @override
  String get nextDueDate => 'วันครบกำหนดถัดไป';

  @override
  String get payCredit => 'ชำระบัตร';

  @override
  String get archived => 'เก็บถาวรแล้ว';

  @override
  String get archiveWallet => 'เก็บกระเป๋าถาวร';

  @override
  String get unarchiveWallet => 'ใช้กระเป๋านี้อีกครั้ง';

  @override
  String archiveWalletTitle(String name) {
    return 'เก็บกระเป๋า $name ถาวรไหม';
  }

  @override
  String get archiveWalletMessage =>
      'กระเป๋านี้จะไม่แสดงในรายการให้เลือกและไม่นับในยอดเงินรวมอีก รายการที่ผ่านมายังอยู่ในสมุดบัญชีและรายงาน\n\nรายการประจำของกระเป๋านี้จะถูกปิด หากกลับมาใช้กระเป๋าอีก คุณต้องเปิดรายการเหล่านั้นเอง';

  @override
  String get archivedWalletNote => 'กระเป๋านี้ถูกเก็บถาวร จึงเพิ่มรายการไม่ได้';

  @override
  String get walletEditHint =>
      'ลากที่จับทางซ้ายเพื่อจัดลำดับใหม่ ปิดสวิตช์เพื่อไม่นับกระเป๋าในยอดรวม';

  @override
  String get walletCategories => 'หมวดหมู่ของกระเป๋า';

  @override
  String get walletCategoriesAll => 'ใช้ทุกหมวดหมู่';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count หมวดหมู่',
    );
    return 'ปิดอยู่ $_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'หมวดหมู่ที่คุณปิดจะไม่แสดงเมื่อเพิ่มรายการในกระเป๋านี้ รายการที่ผ่านมาและรายงานไม่เปลี่ยน';

  @override
  String get turnAllOn => 'เปิดทั้งหมด';

  @override
  String get turnAllOff => 'ปิดทั้งหมด';

  @override
  String get categoryWallets => 'กระเป๋าที่ใช้หมวดหมู่นี้';

  @override
  String get categoryWalletsHelp =>
      'หากปิดสำหรับกระเป๋าใด หมวดหมู่นี้จะไม่แสดงเมื่อเพิ่มรายการในกระเป๋านั้น รายการที่ผ่านมาและรายงานไม่เปลี่ยน';

  @override
  String get mergeCategory => 'รวมเข้ากับหมวดหมู่อื่น';

  @override
  String get mergeAction => 'รวม';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'รวม $source เข้ากับ $target ไหม';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return '$_temp0จะย้ายไปที่ $target';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count หมวดหมู่ย่อย',
    );
    return '$_temp0จะย้ายไปที่ $target';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'งบประมาณ $count รายการ',
    );
    return '$_temp0จะย้ายไปที่ $target';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'งบประมาณ $count รายการ',
    );
    return '$_temp0จะถูกลบ เพราะ $target มีงบสำหรับช่วงนั้นอยู่แล้ว';
  }

  @override
  String mergeFinalNote(String source) {
    return 'หมวดหมู่ $source จะถูกลบ การดำเนินการนี้ย้อนกลับไม่ได้';
  }

  @override
  String get noMergeTarget => 'ไม่มีหมวดหมู่ประเภทเดียวกันให้รวม';

  @override
  String get sortCategories => 'เรียงลำดับ';

  @override
  String get sortByName => 'ตามชื่อ';

  @override
  String get sortByFrequency => 'ใช้บ่อยที่สุด';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString รายการ',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'ยอดเงินสิ้นวัน';

  @override
  String get viewMode => 'ดูแบบ';

  @override
  String get viewByTransaction => 'ตามรายการ';

  @override
  String get viewByCategory => 'ตามหมวดหมู่';

  @override
  String get viewCalendar => 'ปฏิทิน';

  @override
  String get calendarTitle => 'ปฏิทินรายการ';

  @override
  String get calendarDayEmpty => 'ไม่มีรายการในวันนี้';

  @override
  String calendarCurrencyNote(String currency) {
    return 'ช่องวันที่แสดงเฉพาะ $currency แตะวันเพื่อดูทุกรายการ';
  }

  @override
  String get advancedSearch => 'ค้นหาขั้นสูง';

  @override
  String get searchResults => 'ผลการค้นหา';

  @override
  String get searchResetFilters => 'รีเซ็ต';

  @override
  String get allCategoriesOption => 'ทุกหมวดหมู่';

  @override
  String get amountFrom => 'จำนวนเงินตั้งแต่';

  @override
  String get amountTo => 'จำนวนเงินถึง';

  @override
  String get anyDate => 'ไม่ระบุ';

  @override
  String get amountRangeInvalid => 'จำนวนเงินต่ำสุดต้องไม่เกินจำนวนเงินสูงสุด';

  @override
  String get searchNothingFound => 'ไม่มีรายการที่ตรงกัน ลองลดเงื่อนไขลง';

  @override
  String get searchTotalsNote =>
      'เงินเข้าและเงินออกไม่รวมการโอน การปรับยอดเงิน และรายการที่ไม่รวมในรายงาน';

  @override
  String get duplicateTitle => 'ทำซ้ำรายการ';

  @override
  String get duplicateNotCopied => 'ไม่คัดลอกรูปภาพและวันครบกำหนด';

  @override
  String get duplicateEditFirst => 'แก้ไขก่อนบันทึก';

  @override
  String get duplicateDone => 'ทำซ้ำรายการแล้ว';

  @override
  String duplicateDoneOn(String date) {
    return 'รายการใหม่ลงวันที่ $date';
  }

  @override
  String get viewAction => 'ดู';

  @override
  String get previousDay => 'วันก่อนหน้า';

  @override
  String get nextDay => 'วันถัดไป';

  @override
  String get photos => 'รูปภาพ';

  @override
  String photosHelp(int max) {
    return 'ใบเสร็จ ใบแจ้งหนี้... สูงสุด $max รูป';
  }

  @override
  String get addPhoto => 'เพิ่มรูป';

  @override
  String get removePhoto => 'ลบรูป';

  @override
  String get takePhoto => 'ถ่ายรูป';

  @override
  String get chooseFromLibrary => 'เลือกจากคลัง';

  @override
  String get photoOpenFailed =>
      'เปิดกล้องหรือคลังรูปภาพไม่ได้ ตรวจสอบสิทธิ์ของแอปในการตั้งค่าอุปกรณ์';

  @override
  String photoUnsupported(int size) {
    return 'ใช้รูปนี้ไม่ได้ เลือกไฟล์ JPG, PNG หรือ WebP ที่ไม่ถึง $size MB';
  }

  @override
  String get photoLoadFailed => 'โหลดรูปไม่ได้';

  @override
  String photoCounter(int index, int total) {
    return 'รูป $index/$total';
  }

  @override
  String get budgetScopeTitle => 'งบประมาณครอบคลุม';

  @override
  String get budgetScopeTotalHelp => 'รายจ่ายทั้งหมดในช่วงนี้';

  @override
  String get budgetScopeCategoriesHelp =>
      'หนึ่งหมวดหมู่ขึ้นไปที่ใช้วงเงินเดียวกัน';

  @override
  String get remainingCategories => 'หมวดหมู่ที่เหลือ';

  @override
  String get budgetScopeRemainingHelp =>
      'รายจ่ายในหมวดหมู่ที่ไม่มีงบประมาณของตัวเองในช่วงเดียวกัน';

  @override
  String doneWithCount(int count) {
    return 'เสร็จสิ้น ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'รวมอยู่ใน $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'มีงบประมาณ “$name” สำหรับ $range อยู่แล้ว ให้แก้ไขงบนั้น หรือเลือกหมวดหมู่หรือช่วงเวลาอื่น';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names และอีก $count รายการ';
  }

  @override
  String get finishedBudgets => 'งบประมาณที่สิ้นสุดแล้ว';

  @override
  String get noFinishedBudgets =>
      'ยังไม่มีงบประมาณที่สิ้นสุด งบประมาณจะแสดงที่นี่เมื่อหมดช่วงเวลา';

  @override
  String get firstDayOfMonthLabel => 'วันแรกของเดือน';

  @override
  String get firstDayOfMonthHelp =>
      'เลือกวันเงินเดือนออก เพื่อให้ “เดือนนี้” เริ่มจากวันนั้นถึงวันก่อนหน้าของเดือนถัดไป ใช้กับภาพรวม รายการ รายงาน และงบประมาณใหม่ในอุปกรณ์นี้ งบประมาณที่มีอยู่จะคงช่วงเดิม';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ค่าเฉลี่ย $count เดือนก่อนหน้า',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'เดือนก่อน';

  @override
  String get byMemberTitle => 'ตามสมาชิก';

  @override
  String get byMemberMe => 'คุณ';

  @override
  String get bills => 'บิล';

  @override
  String get billAdd => 'เพิ่มบิล';

  @override
  String get billEdit => 'แก้ไขบิล';

  @override
  String get billEmpty => 'ยังไม่มีบิล';

  @override
  String get billExplanation =>
      'ค่าไฟ ค่าน้ำ อินเทอร์เน็ต ค่าเทอม... คุณจะได้รับการเตือนเมื่อบิลครบกำหนด และจะบันทึกก็ต่อเมื่อคุณแตะจ่าย';

  @override
  String get billOverdue => 'เกินกำหนด';

  @override
  String get billDueSoon => 'ครบกำหนดภายใน 7 วัน';

  @override
  String get billLater => 'กำลังจะมาถึง';

  @override
  String get billFinished => 'สิ้นสุดแล้ว';

  @override
  String get billPay => 'จ่าย';

  @override
  String get billSkip => 'ข้ามงวดนี้';

  @override
  String billSkipTitle(String date) {
    return 'ข้ามงวด $date ไหม';
  }

  @override
  String get billSkipMessage => 'บิลจะเลื่อนไปงวดถัดไปโดยไม่บันทึกรายจ่าย';

  @override
  String get billFinish => 'สิ้นสุดบิล';

  @override
  String get billResume => 'ใช้บิลต่อ';

  @override
  String get billDeleteTitle => 'ลบบิลไหม';

  @override
  String billDeleteMessage(String name) {
    return 'ลบ “$name” ไหม การจ่ายที่บันทึกไว้แล้วจะยังอยู่ในรายการของคุณ';
  }

  @override
  String billDueOn(String date, String when) {
    return 'ครบกำหนด $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
    );
    return 'เกินกำหนด $_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'งวดล่าสุดที่เสร็จแล้ว: $date';
  }

  @override
  String get billFirstDue => 'วันครบกำหนดแรก';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count บิล',
    );
    return '$_temp0ที่ต้องจ่าย';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor เตือนให้จ่าย $amount ($category) จาก $wallet คุณเปลี่ยนจำนวนเงินได้ทุกครั้งที่จ่าย';
  }

  @override
  String billActionFailed(String message) {
    return 'ไม่สำเร็จ: $message';
  }

  @override
  String get exportFile => 'ส่งออกเป็น CSV/Excel';

  @override
  String get exportTitle => 'ส่งออกรายการ';

  @override
  String get exportRange => 'ช่วงเวลา';

  @override
  String get exportAllTime => 'ตลอดเวลา';

  @override
  String get exportLastMonth => 'เดือนที่แล้ว';

  @override
  String get exportThisYear => 'ปีนี้';

  @override
  String get exportCustomRange => 'กำหนดเอง';

  @override
  String get exportType => 'ประเภทรายการ';

  @override
  String get exportAllTypes => 'ทั้งหมด';

  @override
  String get exportFormat => 'รูปแบบ';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
    );
    return 'จะส่งออก $_temp0';
  }

  @override
  String get exportNothing => 'ไม่มีรายการที่ตรงกับที่เลือก';

  @override
  String get exportTypeNote =>
      'การโอนและการปรับยอดเงินจะรวมอยู่เมื่อเลือก “ทั้งหมด” เท่านั้น';

  @override
  String get exportOfflineNote =>
      'คุณออฟไลน์อยู่ ไฟล์จึงมีเฉพาะข้อมูลที่อยู่ในอุปกรณ์นี้แล้ว';

  @override
  String get exportAction => 'ส่งออก';

  @override
  String exportFailed(String message) {
    return 'ส่งออกไม่ได้: $message';
  }

  @override
  String get widgetAdd => 'เพิ่มรายการ';

  @override
  String get agree => 'ยอมรับ';

  @override
  String get send => 'ส่ง';

  @override
  String get skip => 'ข้าม';

  @override
  String get viewPlans => 'ดูแพ็กเกจ';

  @override
  String get aiUnavailable =>
      'ฟีเจอร์นี้ใช้งานไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองใหม่ภายหลัง';

  @override
  String get aiNeedsPremium =>
      'การสแกนใบเสร็จและผู้ช่วย AI ต้องใช้แพ็กเกจ Premium';

  @override
  String get aiConsentTitle => 'ส่งข้อมูลไปยังบริการ AI';

  @override
  String get aiConsentBody =>
      'เมื่อใช้ฟีเจอร์นี้ แอปจะส่งรูปใบเสร็จที่คุณสแกน คำถามของคุณ และตัวเลขที่เกี่ยวข้องจากสมุดบัญชี (จำนวนเงิน หมวดหมู่ โน้ต ชื่อกระเป๋า ชื่อคนที่คุณยืมหรือให้ยืม) ไปยังบริการ Claude AI ที่ดำเนินการโดย Anthropic ในสหรัฐอเมริกา\n\nเซิร์ฟเวอร์ของแอปไม่เก็บบทสนทนา Anthropic อาจเก็บข้อมูลไว้สูงสุด 30 วัน\n\nคุณปิดได้ทุกเมื่อในการตั้งค่า';

  @override
  String get aiConsentSetting => 'ส่งข้อมูลไปยัง AI';

  @override
  String get aiConsentOn => 'อนุญาต';

  @override
  String get aiConsentOff => 'ไม่อนุญาต';

  @override
  String get aiConsentRevoke =>
      'การสแกนใบเสร็จและผู้ช่วยจะหยุดทำงานจนกว่าคุณจะยอมรับอีกครั้ง';

  @override
  String get turnOff => 'ปิด';

  @override
  String get scanReceipt => 'สแกนใบเสร็จ';

  @override
  String get readingReceipt => 'กำลังอ่านใบเสร็จ...';

  @override
  String get receiptNoAmount => 'อ่านจำนวนเงินในใบเสร็จไม่ได้ โปรดกรอกเอง';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'ใบเสร็จเป็นสกุล $currency แต่คุณไม่มีกระเป๋าสกุล $currency จำนวนเงินเดิมอยู่ในโน้ต โปรดกรอกจำนวนเงินที่แปลงแล้ว';
  }

  @override
  String get assistant => 'ผู้ช่วย AI';

  @override
  String get assistantIntro =>
      'ถามเรื่องการใช้จ่ายด้วยภาษาทั่วไปได้เลย ผู้ช่วยอ่านสมุดบัญชีของคุณเท่านั้น ไม่เพิ่มหรือเปลี่ยนแปลงอะไร';

  @override
  String get assistantSampleTop => 'เดือนนี้ฉันใช้เงินกับอะไรมากที่สุด';

  @override
  String get assistantSampleCompare => 'ฉันใช้จ่ายกับอะไรมากกว่าเดือนที่แล้ว';

  @override
  String get assistantSampleBudget => 'งบประมาณไหนใกล้หมดแล้ว';

  @override
  String get assistantHint => 'พิมพ์คำถาม';

  @override
  String get assistantThinking => 'กำลังดูสมุดบัญชีของคุณ...';

  @override
  String get assistantDisclaimer =>
      'AI อาจผิดพลาดได้ โปรดตรวจสอบตัวเลขสำคัญอีกครั้ง';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count คำถาม',
    );
    return 'วันนี้เหลืออีก $_temp0';
  }

  @override
  String get bankInbox => 'รายการธนาคาร';

  @override
  String bankItemsWaiting(int count) {
    return 'รายการธนาคารที่รอตรวจสอบ $count รายการ';
  }

  @override
  String get bankInboxEmpty =>
      'ไม่มีอะไรให้ตรวจสอบ เมื่อธนาคารแจ้งเงินเข้าหรือออก รายการจะแสดงที่นี่ให้คุณยืนยัน';

  @override
  String get bankRecord => 'บันทึก';

  @override
  String get bankMaybeRecorded =>
      'สมุดบัญชีมีจำนวนเงินเดียวกันในวันนี้อยู่แล้ว';

  @override
  String get bankNeedsVndWallet => 'ต้องมีกระเป๋า VND ที่ยังไม่ได้เชื่อมต่อ';

  @override
  String get bankReadTitle => 'อ่านการแจ้งเตือนจากธนาคาร';

  @override
  String get bankReadSubtitle => 'ประมวลผลในอุปกรณ์นี้';

  @override
  String get bankReadDisclosure =>
      'แอปจะอ่านการแจ้งเตือนจากแอปธนาคารและอีวอลเล็ตเพื่อหาเงินเข้าและเงินออก แม้ขณะปิดแอปอยู่\n\nการแจ้งเตือนจะอยู่ในอุปกรณ์นี้และไม่ถูกส่งไปยังเซิร์ฟเวอร์ แอปไม่เก็บการแจ้งเตือนที่มีรหัส OTP และไม่สนใจแอปอื่น\n\nในหน้าจอถัดไป ให้เปิดแอปนี้ในรายการของ Android';

  @override
  String get bankReadOffTitle => 'หยุดอ่านการแจ้งเตือน';

  @override
  String get bankReadOffBody =>
      'รายการจากการแจ้งเตือนที่คุณยังไม่ได้บันทึกจะถูกลบ รายการที่บันทึกแล้วยังอยู่';

  @override
  String get bankLinks => 'การเชื่อมต่อธนาคาร';

  @override
  String get bankLinksSubtitle => 'รับรายการผ่าน SePay';

  @override
  String get bankLinkIntro =>
      'SePay เป็นบริการติดตามการเปลี่ยนแปลงของยอดเงิน คุณเปิดบัญชีและเชื่อมต่อธนาคารที่นั่น แอปนี้ไม่เคยขอหรือเห็นรหัสผ่านธนาคารของคุณ';

  @override
  String get bankLinkAdd => 'เชื่อมต่อกระเป๋า';

  @override
  String get bankLinkPickWallet => 'กระเป๋าสำหรับบัญชีธนาคาร';

  @override
  String get bankLinkWaiting => 'ยังไม่ได้รับรายการ';

  @override
  String bankLinkLast(String date) {
    return 'ได้รับล่าสุด: $date';
  }

  @override
  String get bankLinkNewKey => 'คีย์ใหม่';

  @override
  String get bankLinkNewKeyConfirm =>
      'คีย์เดิมจะใช้ไม่ได้ วางคีย์ใหม่ใน SePay เพื่อรับรายการต่อไป';

  @override
  String get bankLinkRemove => 'ยกเลิกการเชื่อมต่อ';

  @override
  String get bankLinkRemoveConfirm =>
      'รายการของกระเป๋านี้ที่คุณยังไม่ได้บันทึกจะถูกลบ รายการที่บันทึกแล้วยังอยู่';

  @override
  String get bankLinkStep1 =>
      'สร้างบัญชีที่ sepay.vn แล้วเพิ่มบัญชีธนาคารของคุณ';

  @override
  String get bankLinkStep2 =>
      'เปิด WebHooks เพิ่มเว็บฮุค แล้วเลือกทั้งเงินเข้าและเงินออก';

  @override
  String get bankLinkStep3 => 'วางที่อยู่ด้านล่างเป็น URL ที่จะเรียก';

  @override
  String get bankLinkStep4 =>
      'เลือกการยืนยันตัวตนแบบ API Key แล้ววางคีย์ด้านล่าง';

  @override
  String get bankLinkUrl => 'ที่อยู่เว็บฮุค';

  @override
  String get bankLinkKey => 'คีย์';

  @override
  String get bankLinkKeyOnce =>
      'คีย์จะแสดงเพียงครั้งเดียว ใครที่มีคีย์นี้ส่งรายการปลอมเข้ารายการรอตรวจสอบของคุณได้ จึงควรเก็บเป็นความลับ';

  @override
  String get bankNeedsWallet => 'ต้องมีกระเป๋า VND จึงจะบันทึกรายการนี้ได้';

  @override
  String get errorUnexpected => 'เกิดข้อผิดพลาด โปรดลองอีกครั้ง';

  @override
  String get errorTimeout =>
      'เซิร์ฟเวอร์ตอบสนองช้าเกินไป ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get errorOffline =>
      'ติดต่อเซิร์ฟเวอร์ไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get errorCancelled => 'คำขอถูกยกเลิก';

  @override
  String get errorInsecure => 'การเชื่อมต่อกับเซิร์ฟเวอร์ไม่ปลอดภัย';

  @override
  String get errorDeviceLimit => 'คุณใช้อุปกรณ์ครบตามจำนวนของแพ็กเกจแล้ว';

  @override
  String get errorBadRequest => 'ข้อมูลบางส่วนไม่ถูกต้อง';

  @override
  String get errorSessionExpired => 'เซสชันหมดอายุแล้ว โปรดเข้าสู่ระบบอีกครั้ง';

  @override
  String get errorForbidden => 'คุณไม่มีสิทธิ์ทำสิ่งนี้';

  @override
  String get errorNotFound => 'ไม่พบข้อมูล';

  @override
  String get errorConflict => 'มีอยู่แล้ว';

  @override
  String get errorServer => 'เซิร์ฟเวอร์มีปัญหา โปรดลองใหม่ภายหลัง';

  @override
  String get typeDebt => 'หนี้';

  @override
  String get typeTransferOut => 'โอนออก';

  @override
  String get typeTransferIn => 'โอนเข้า';

  @override
  String get transferInTitle => 'ได้รับเงินโอน';

  @override
  String transferTo(String wallet) {
    return 'ไปยัง $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'จาก $wallet';
  }

  @override
  String get periodFuture => 'กำลังจะมาถึง';

  @override
  String get periodThisQuarter => 'ไตรมาสนี้';

  @override
  String get periodLastQuarter => 'ไตรมาสที่แล้ว';

  @override
  String get periodLastYear => 'ปีที่แล้ว';

  @override
  String get modeDay => 'ตามวัน';

  @override
  String get modeWeek => 'ตามสัปดาห์';

  @override
  String get modeMonth => 'ตามเดือน';

  @override
  String get modeQuarter => 'ตามไตรมาส';

  @override
  String get modeYear => 'ตามปี';

  @override
  String get modeCustom => 'กำหนดช่วงเอง';

  @override
  String get periodAll => 'ตลอดเวลา';

  @override
  String get freqDaily => 'ทุกวัน';

  @override
  String get freqWeekly => 'ทุกสัปดาห์';

  @override
  String get freqBiweekly => 'ทุกสองสัปดาห์';

  @override
  String get freqMonthly => 'รายเดือน';

  @override
  String get freqQuarterly => 'ทุกไตรมาส';

  @override
  String get freqYearly => 'ทุกปี';

  @override
  String get reminderTypeGoal => 'เป้าหมาย';

  @override
  String get unknownDevice => 'อุปกรณ์ไม่มีชื่อ';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วันที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เดือนที่แล้ว',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'บัญชีธนาคาร';

  @override
  String get walletTypeSavingsLabel => 'เงินออม';

  @override
  String get allWalletsScope => 'ทุกกระเป๋า';

  @override
  String get transactionsLoadFailed => 'โหลดรายการไม่ได้';

  @override
  String get notificationChannel => 'การแจ้งเตือน';

  @override
  String get notificationsTitle => 'การแจ้งเตือน';

  @override
  String get noNotificationsYet => 'ยังไม่มีการแจ้งเตือน';

  @override
  String get notificationsExplanation =>
      'การเตือน บิล งบประมาณ และการเปลี่ยนแปลงในกระเป๋าที่ใช้ร่วมกันจะแสดงที่นี่';

  @override
  String get couldNotLoadNotifications => 'โหลดการแจ้งเตือนไม่ได้';

  @override
  String get unreadLabel => 'ยังไม่ได้อ่าน';

  @override
  String get csvType => 'ประเภท';

  @override
  String get csvCurrency => 'สกุลเงิน';

  @override
  String get importBadDate => 'อ่านวันที่ไม่ได้';

  @override
  String get importBadAmount => 'อ่านจำนวนเงินไม่ได้';

  @override
  String get importZeroAmount => 'จำนวนเงินเป็น 0';

  @override
  String get importAmountTooLarge => 'จำนวนเงินมากเกินไป';

  @override
  String get importEmptyFile => 'ไฟล์ว่างเปล่า';

  @override
  String get importFileTooLarge =>
      'ไฟล์ใหญ่เกินไป (สูงสุด 10 MB) แบ่งเป็นไฟล์เล็กลง';

  @override
  String get importNoData => 'ไฟล์ไม่มีข้อมูล';

  @override
  String get importBadEncoding =>
      'อ่านข้อความในไฟล์นี้ไม่ได้ บันทึกใหม่เป็น .xlsx หรือ “CSV UTF-8”';

  @override
  String get importOldExcel =>
      'อ่านไฟล์ Excel รุ่นเก่า (.xls) และไฟล์ที่มีรหัสผ่านไม่ได้ เปิดใน Excel แล้วบันทึกเป็น .xlsx หรือ .csv';

  @override
  String get importBadExcel =>
      'อ่านไฟล์ Excel นี้ไม่ได้ เปิดใน Excel แล้วบันทึกใหม่อีกครั้ง';

  @override
  String get importExcelTooLarge => 'ไฟล์ Excel ใหญ่เกินไป แบ่งเป็นไฟล์เล็กลง';

  @override
  String get importExcelNoData => 'ไฟล์ Excel ไม่มีข้อมูล';

  @override
  String importColumn(int number) {
    return 'คอลัมน์ $number';
  }

  @override
  String get uncategorized => 'ไม่มีหมวดหมู่';

  @override
  String get importBalanceNote => 'ปรับยอดเงินสำหรับไฟล์ที่นำเข้า';

  @override
  String importWrongCurrency(String from, String to) {
    return 'นำเข้า $from ไปยังกระเป๋า $to ไม่ได้';
  }

  @override
  String get categoryInUse => 'หมวดหมู่นี้ใช้อยู่จึงลบไม่ได้ แต่ซ่อนแทนได้';

  @override
  String get categoryPendingSync =>
      'บางรายการในหมวดหมู่นี้ยังไม่ได้อัปโหลด ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get googleNotConfigured =>
      'ยังไม่ได้ตั้งค่าการเข้าสู่ระบบด้วย Google บนเว็บ';

  @override
  String get googleNoToken => 'Google ไม่ได้ยืนยันตัวตนของคุณ โปรดลองอีกครั้ง';

  @override
  String get reminderNotFound => 'ไม่พบการเตือน';

  @override
  String get recurringNeedsWallet => 'เลือกกระเป๋าสำหรับรายการประจำ';

  @override
  String get recurringNotFound => 'ไม่พบรายการประจำ';

  @override
  String get walletNotFound => 'กระเป๋านี้ไม่อยู่ในอุปกรณ์นี้';

  @override
  String get budgetNotFound => 'งบประมาณนี้ไม่อยู่ในอุปกรณ์นี้';

  @override
  String get perkWallets => 'กระเป๋า';

  @override
  String get perkDevices => 'อุปกรณ์';

  @override
  String get perkCategories => 'สร้างหมวดหมู่รายจ่ายของคุณเอง';

  @override
  String get perkAi => 'สแกนใบเสร็จและผู้ช่วย AI';

  @override
  String get upgradeToPremium => 'อัปเกรดเป็น Premium';

  @override
  String get premiumPlan => 'แพ็กเกจ Premium';

  @override
  String get purchaseFailed =>
      'ซื้อแพ็กเกจไม่สำเร็จ หากยังไม่ถูกเรียกเก็บเงิน โปรดลองอีกครั้ง';

  @override
  String get purchasePending =>
      'Google Play กำลังรอการชำระเงินของคุณ แพ็กเกจจะเปิดใช้งานเมื่อชำระเงินสำเร็จ';

  @override
  String get purchaseNotConfirmed =>
      'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ หากคุณชำระเงินแล้ว แพ็กเกจจะเปิดใช้งานเมื่อกลับมาออนไลน์';

  @override
  String get noPurchaseToRestore => 'ไม่พบแพ็กเกจที่ซื้อด้วยบัญชี Google นี้';

  @override
  String get subscribePlan => 'สมัคร';

  @override
  String pricePerMonth(String price) {
    return '$price ต่อเดือน';
  }

  @override
  String pricePerYear(String price) {
    return '$price ต่อปี';
  }

  @override
  String get planAutoRenews =>
      'แพ็กเกจจะต่ออายุอัตโนมัติผ่าน Google Play จนกว่าคุณจะยกเลิก คุณยกเลิกได้ทุกเมื่อใน Google Play';

  @override
  String get restorePurchase => 'กู้คืนการซื้อ';

  @override
  String get manageInGooglePlay => 'จัดการแพ็กเกจใน Google Play';

  @override
  String get changePlan => 'เปลี่ยนแพ็กเกจ';

  @override
  String get changePlanNote =>
      'Google Play จะเรียกเก็บเงินค่าแพ็กเกจใหม่ทันที และเพิ่มเวลาที่เหลือของแพ็กเกจปัจจุบันให้ แพ็กเกจปัจจุบันจะไม่ต่ออายุอีก';

  @override
  String get planOnOtherGoogleAccount =>
      'แพ็กเกจปัจจุบันของคุณไม่ได้อยู่ในบัญชี Google นี้ โปรดสลับไปใช้บัญชี Google ที่ใช้ซื้อ แล้วลองอีกครั้ง';

  @override
  String get deleteAccountKeepsPlan =>
      'การลบบัญชีไม่ได้ยกเลิกแพ็กเกจใน Google Play โปรดยกเลิกที่นั่นก่อนเพื่อไม่ให้ถูกเรียกเก็บเงินอีก';
}
