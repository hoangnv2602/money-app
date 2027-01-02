// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => '欢迎回来';

  @override
  String get loginCreateAccount => '创建新账号';

  @override
  String get loginSubtitleLogin => '登录以管理您的财务';

  @override
  String get loginSubtitleRegister => '注册即可开始使用';

  @override
  String get fullName => '姓名';

  @override
  String get pleaseEnterFullName => '请输入姓名';

  @override
  String get email => '邮箱';

  @override
  String get pleaseEnterEmail => '请输入邮箱';

  @override
  String get pleaseEnterValidEmail => '请输入有效的邮箱';

  @override
  String get password => '密码';

  @override
  String get pleaseEnterPassword => '请输入密码';

  @override
  String get passwordTooShort => '密码至少 6 个字符';

  @override
  String get login => '登录';

  @override
  String get createAccount => '创建账号';

  @override
  String get or => '或';

  @override
  String get continueWithGoogle => '使用 Google 继续';

  @override
  String get noAccountYetRegister => '还没有账号？立即注册';

  @override
  String get alreadyHaveAccountLogin => '已有账号？立即登录';

  @override
  String get language => '语言';

  @override
  String get chooseLanguage => '选择语言';

  @override
  String get chooseWallet => '选择钱包';

  @override
  String get noWalletsYetCreateOne => '还没有钱包，请先创建一个！';

  @override
  String get note => '备注';

  @override
  String get enterNote => '输入备注';

  @override
  String get chooseCategory => '选择分类';

  @override
  String get tabExpense => '支出';

  @override
  String get tabIncome => '收入';

  @override
  String get tabDebt => '借贷';

  @override
  String get otherGroup => '其他';

  @override
  String get noCategoriesForThisType => '此类型还没有分类';

  @override
  String noCategoriesMatching(String keyword) {
    return '没有与“$keyword”匹配的分类';
  }

  @override
  String get search => '搜索';

  @override
  String get account => '账号';

  @override
  String get reload => '重新加载';

  @override
  String get manageAccount => '管理账号';

  @override
  String get savingsGoals => '储蓄目标';

  @override
  String get reminders => '提醒';

  @override
  String get loggedInDevices => '已登录的设备';

  @override
  String get changePassword => '修改密码';

  @override
  String get theme => '主题';

  @override
  String get themeLight => '浅色';

  @override
  String get support => '支持';

  @override
  String get aboutUs => '关于';

  @override
  String get logout => '退出登录';

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get defaultUserName => '用户';

  @override
  String get freeAccountUpgrade => '免费账号';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · 有效期至 $until';
  }

  @override
  String get myWallets => '我的钱包';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个钱包',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => '账号信息';

  @override
  String fullNameValue(String name) {
    return '姓名：$name';
  }

  @override
  String emailValue(String email) {
    return '邮箱：$email';
  }

  @override
  String get close => '关闭';

  @override
  String get currentPassword => '当前密码';

  @override
  String get newPasswordMinLength => '新密码（至少 6 个字符）';

  @override
  String get changePasswordLogsOutOtherDevices => '修改后，您可以选择将其他已登录的设备退出登录。';

  @override
  String get logoutAllDevicesTitle => '退出其他设备？';

  @override
  String get logoutAllDevicesQuestion => '要退出当前已登录的所有其他设备吗？';

  @override
  String get keepAllDevicesLoggedIn => '不用，保留';

  @override
  String get logoutAllDevicesConfirm => '全部退出';

  @override
  String get cancel => '取消';

  @override
  String get change => '修改';

  @override
  String get logoutConfirmMessage => '在此设备上退出登录？';

  @override
  String get registerTitle => '注册';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get pleaseConfirmPassword => '请确认密码';

  @override
  String get passwordsDoNotMatch => '两次输入的密码不一致';

  @override
  String get navOverview => '概览';

  @override
  String get navTransactions => '交易';

  @override
  String get navBudget => '预算';

  @override
  String get navTransactionSingular => '交易';

  @override
  String get transfer => '转账';

  @override
  String get recurringShort => '定期';

  @override
  String get addNew => '新增';

  @override
  String get couldNotLoadOverview => '无法加载概览数据';

  @override
  String get retry => '重试';

  @override
  String get totalBalance => '总余额';

  @override
  String totalBalanceExcluding(int count) {
    return '总余额（不含 $count 个隐藏钱包）';
  }

  @override
  String get totalBalanceHelpText => '这是您所有钱包的总余额。';

  @override
  String viewAllCount(int count) {
    return '查看全部（$count）';
  }

  @override
  String get noWalletsYet => '还没有钱包';

  @override
  String get notEnoughDataThisMonth => '本月数据不足，无法分析';

  @override
  String get totalExpense => '总支出';

  @override
  String totalSpentValue(String amount) {
    return '总支出：$amount';
  }

  @override
  String monthYear(int month, int year) {
    return '$year 年 $month 月';
  }

  @override
  String get average => '平均';

  @override
  String perDayValue(String amount) {
    return '$amount/天';
  }

  @override
  String get viewDetails => '查看详情';

  @override
  String get noPreviousMonthToCompare => '没有上个月的数据可比较';

  @override
  String percentVsLastMonth(String percent) {
    return '较上月 $percent%';
  }

  @override
  String get spendingInsight => '本月分析';

  @override
  String get previousPeriod => '上一周期';

  @override
  String get nextPeriod => '下一周期';

  @override
  String get choosePeriod => '选择周期';

  @override
  String get spendingInsightHelpText => '本月支出最多的分类、日均支出，以及与上月的对比。';

  @override
  String get reportThisMonth => '本月报表';

  @override
  String reportForMonth(int month, int year) {
    return '$year 年 $month 月报表';
  }

  @override
  String get viewReport => '查看报表';

  @override
  String get totalSpentLabel => '总支出';

  @override
  String get totalIncome => '总收入';

  @override
  String get reportPageTitle => '报表';

  @override
  String get netIncomeLabel => '净收入';

  @override
  String get viewDetailsAction => '查看详情';

  @override
  String get netIncomeDetailTitle => '净收入详情';

  @override
  String get expenseDetailTitle => '支出详情';

  @override
  String get incomeDetailTitle => '收入详情';

  @override
  String reportExcludedNote(int count) {
    return '余额不含 $count 个未计入总额的钱包。收入和支出仍包含所有钱包。';
  }

  @override
  String get incomeShortLabel => '收入';

  @override
  String get expenseShortLabel => '支出';

  @override
  String get reportByGroupLabel => '分组报表';

  @override
  String get viewGroupReportAction => '查看分组报表';

  @override
  String get debtLabel => '借贷';

  @override
  String get lendLabel => '借出';

  @override
  String get otherShortLabel => '其他';

  @override
  String get chooseWalletScopeTitle => '选择范围';

  @override
  String get reportHelpMessage =>
      '数据来自此设备上记录的交易，并按上方所选的周期和钱包范围统计。借入的钱计为收入，还款和借出计为支出，因为两者都会改变钱包的实际余额。';

  @override
  String get noDataForPeriod => '此周期没有交易记录';

  @override
  String get chooseGroupLabel => '选择分组';

  @override
  String get chooseGroupToViewReport => '选择一个分组以查看报表';

  @override
  String get dailyAverageLabel => '日均';

  @override
  String get compareToThreeMonthsAvgLabel => '与 3 个月平均值比较';

  @override
  String get showAction => '显示';

  @override
  String get hideAction => '隐藏';

  @override
  String get detailsTabLabel => '详情';

  @override
  String get trendTabLabel => '趋势';

  @override
  String get transactionListLink => '交易列表';

  @override
  String get overspent => '超支';

  @override
  String get remainingThisMonth => '本月剩余';

  @override
  String get noIncomeRecordedThisMonth => '本月没有收入记录';

  @override
  String percentOfIncomeSpent(String percent) {
    return '已花费收入的 $percent%';
  }

  @override
  String get quickActions => '快捷操作';

  @override
  String get goals => '目标';

  @override
  String get proPlan => '专业版套餐';

  @override
  String get recentTransactions => '最近交易';

  @override
  String get viewAll => '查看全部';

  @override
  String get noTransactionsYet => '还没有交易';

  @override
  String get topSpending => '支出排行';

  @override
  String get noExpensesThisMonth => '本月没有支出记录';

  @override
  String get countedTowardTotal => '计入总额';

  @override
  String get notCountedTowardTotal => '不计入总额';

  @override
  String get done => '完成';

  @override
  String get edit => '编辑';

  @override
  String get grandTotal => '总计';

  @override
  String get grandTotalHelpText =>
      '计入总额的钱包的总余额，不含您设为不计入的钱包。外币钱包单独显示，因为应用不做汇率换算。';

  @override
  String get addWallet => '添加钱包';

  @override
  String get linkService => '关联服务';

  @override
  String deleteWalletTitle(String name) {
    return '删除“$name”？';
  }

  @override
  String get deleteWalletMessage => '此钱包中的所有交易会一并删除且无法恢复。已转到其他钱包的款项会保留。';

  @override
  String get delete => '删除';

  @override
  String get addWalletTitle => '添加钱包';

  @override
  String get chooseWalletType => '选择钱包类型';

  @override
  String get walletTypeCash => '现金';

  @override
  String get walletTypeCashSubtitle => '手头现金';

  @override
  String get walletTypeBank => '银行';

  @override
  String get walletTypeBankSubtitle => '银行账户、借记卡';

  @override
  String get walletTypeEWallet => '电子钱包';

  @override
  String get walletTypeEWalletSubtitle => 'Momo、ZaloPay...';

  @override
  String get walletTypeSavings => '储蓄钱包';

  @override
  String get walletTypeSavingsSubtitle => '存下来的钱';

  @override
  String get later => '稍后';

  @override
  String get currencyLabel => '货币';

  @override
  String get currencyListLoadError => '无法加载货币列表。请检查网络后重试。';

  @override
  String get linkedBank => '已关联银行';

  @override
  String get notLinked => '未关联';

  @override
  String get noNoteYet => '还没有备注';

  @override
  String get excludeFromTotal => '不计入总额';

  @override
  String get excludeFromTotalHelpText => '此钱包不计入主页显示的总余额';

  @override
  String get action => '操作';

  @override
  String get transferToAnotherWallet => '转到其他钱包';

  @override
  String get deleteWallet => '删除钱包';

  @override
  String get currencyVnd => '越南盾';

  @override
  String get currencyUsd => '美元';

  @override
  String get currencyEur => '欧元';

  @override
  String get couldNotLoadGoals => '无法加载目标';

  @override
  String get addGoal => '添加目标';

  @override
  String get noGoalsYet => '还没有目标';

  @override
  String get goalExplanation => '目标就是设定了目标金额的储蓄钱包。往里存钱，进度就会自动增长，无需其他操作。';

  @override
  String get createGoal => '创建目标';

  @override
  String get goalReached => '目标已达成 🎉';

  @override
  String goalStillNeeds(String amount) {
    return '还差 $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '已逾期 $days 天',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩余 $days 天',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return '每月需存 $amount';
  }

  @override
  String get goalStatusCompleted => '已完成';

  @override
  String get goalStatusOverdue => '已逾期';

  @override
  String get goalStatusInProgress => '进行中';

  @override
  String get editWallet => '编辑钱包';

  @override
  String addWalletTypeTitle(String type) {
    return '添加$type';
  }

  @override
  String get walletName => '钱包名称';

  @override
  String get walletNameHint => '例如：现金';

  @override
  String get currentAmount => '当前金额';

  @override
  String get initialBalance => '初始余额';

  @override
  String get chooseBank => '选择银行';

  @override
  String get goalTarget => '目标金额';

  @override
  String get endDate => '结束日期';

  @override
  String get noDeadlineSet => '未设置截止日期';

  @override
  String get excludeFromTotalHelpTextShort => '此钱包不计入总余额';

  @override
  String get save => '保存';

  @override
  String get keypadDone => '完成';

  @override
  String get needAtLeastTwoWallets => '至少需要 2 个钱包才能转账。\n请先再创建一个钱包。';

  @override
  String get fromWallet => '转出钱包';

  @override
  String get transferFromWalletTitle => '选择转出钱包';

  @override
  String get toWallet => '转入钱包';

  @override
  String get transferToWalletTitle => '选择转入钱包';

  @override
  String get transferAmount => '转账金额';

  @override
  String get receivedAmount => '到账金额';

  @override
  String differentCurrencyWarning(String from, String to) {
    return '两个钱包的货币不同（$from → $to），因此需要输入实际到账金额。';
  }

  @override
  String get transferDate => '转账日期';

  @override
  String get afterTransfer => '转账后';

  @override
  String get balanceAdjustmentTitle => '调整余额';

  @override
  String get currentBalanceLabel => '当前余额';

  @override
  String get actualBalanceLabel => '实际余额';

  @override
  String get chooseWalletToAdjustTitle => '选择要调整的钱包';

  @override
  String get balanceAlreadyMatchesMessage => '余额已一致，无需调整。';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return '余额将增加 $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return '余额将减少 $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => '余额已调整';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return '无法调整余额：$message';
  }

  @override
  String get duplicate => '复制';

  @override
  String get deleteTransactionAction => '删除交易';

  @override
  String get deleteTransferConfirmMessage => '删除这笔转账？两个钱包中的记录都会删除。';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '删除“$title”？钱包余额将重新计算。';
  }

  @override
  String get editTransaction => '编辑交易';

  @override
  String get addTransaction => '添加交易';

  @override
  String get chooseAccount => '选择账户';

  @override
  String get amount => '金额';

  @override
  String get category => '分类';

  @override
  String get allWallets => '所有钱包';

  @override
  String get selectedWalletFallback => '所选钱包';

  @override
  String get searchTransactionsTooltip => '搜索交易';

  @override
  String get searchByNameNoteCategoryHint => '按名称、备注、分类搜索';

  @override
  String get closeSearchTooltip => '关闭搜索';

  @override
  String get optionsTooltip => '选项';

  @override
  String get fromDate => '开始日期';

  @override
  String get toDate => '结束日期';

  @override
  String get moneyIn => '流入';

  @override
  String get moneyOut => '流出';

  @override
  String get walletTransferRow => '钱包间转账';

  @override
  String get transferMovedInsideTooltip =>
      '在您自己的钱包之间转移的钱。\n不属于收入或支出，因此不计入上面两行。';

  @override
  String get transferFromOtherWalletTooltip =>
      '从您的其他钱包转入的钱。\n不属于收入或支出，因此不计入上面两行。';

  @override
  String get balanceAdjustmentRow => '余额调整';

  @override
  String get balanceAdjustmentTooltip => '为与实际一致而修正的钱包余额。\n不属于收入或支出，因此不计入上面两行。';

  @override
  String get viewByGroupMenuItem => '按分组查看';

  @override
  String get bulkDeleteMenuItem => '删除多笔交易';

  @override
  String get adjustBalanceMenuItem => '调整余额';

  @override
  String get syncWalletMenuItem => '同步钱包';

  @override
  String get syncWalletSuccessLog => '已同步';

  @override
  String syncWalletFailedLog(String message) {
    return '同步失败：$message';
  }

  @override
  String selectedCountLabel(int count) {
    return '已选 $count 项';
  }

  @override
  String get cancelSelectionTooltip => '取消选择';

  @override
  String get deleteSelectedAction => '删除';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '删除 $_temp0？';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      '钱包余额将重新计算。所选的转账在另一个钱包中的对应记录也会一并删除。';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return '$total 笔交易中有 $failed 笔删除失败：$message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '已删除 $_temp0';
  }

  @override
  String get selectModeEnterTooltip => '多选';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return '已加载的交易中没有与“$keyword”匹配的';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '已加载的交易中有 $count 笔与“$keyword”匹配';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return '仅统计 $currency 交易。$walletNames 钱包不计入此处。';
  }

  @override
  String balanceOfWallet(String name) {
    return '$name 余额';
  }

  @override
  String get balanceLabel => '余额';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个隐藏钱包',
    );
    return '余额（含 $_temp0）';
  }

  @override
  String get couldNotLoadTransactions => '无法加载交易';

  @override
  String noTransactionsInPeriod(String period) {
    return '“$period”中没有交易';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return '没有与“$keyword”匹配的交易';
  }

  @override
  String transferToWalletName(String name) {
    return '转至 $name';
  }

  @override
  String transferFromWalletName(String name) {
    return '来自 $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return '已显示全部 $count 笔交易';
  }

  @override
  String get noWalletsShort => '还没有钱包';

  @override
  String get allWalletsSubtitle => '汇总您自己所有钱包的交易';

  @override
  String get budgetTitle => '预算';

  @override
  String get previousMonth => '上个月';

  @override
  String get nextMonth => '下个月';

  @override
  String monthSlashYear(int month, int year) {
    return '$year 年 $month 月';
  }

  @override
  String get couldNotLoadBudgets => '无法加载预算';

  @override
  String get noBudgetsYet => '还没有预算';

  @override
  String get createBudgetToTrackSpending => '创建预算来跟踪支出';

  @override
  String get createBudget => '创建预算';

  @override
  String get spentLabel => '已花费';

  @override
  String get overLimit => '超支';

  @override
  String get remaining => '剩余';

  @override
  String get deleteBudgetTitle => '删除预算';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return '删除“$name”的限额？';
  }

  @override
  String get overallTotal => '总预算';

  @override
  String get editBudget => '编辑预算';

  @override
  String get addBudget => '添加预算';

  @override
  String get lockedFieldsNote => '创建后无法更改分类和适用周期。如需更改，请删除此预算并新建。';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return '$range 周期已有总预算。请编辑该预算，无需新建。';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return '“$category”分类已有与 $range 周期重叠的预算。';
  }

  @override
  String get budgetCalculationTitle => '预算的计算方式';

  @override
  String get budgetCalculationExplanation =>
      '已花费金额只统计该周期内、相同货币钱包中的支出交易。提前为下个周期记录的交易暂不计入。每个分类在每个周期只能有一个预算，且周期不能重叠。';

  @override
  String get periodTypeLabel => '周期类型';

  @override
  String get choosePeriodType => '选择周期类型';

  @override
  String get periodTypeDay => '日';

  @override
  String get periodTypeWeek => '周';

  @override
  String get periodTypeMonth => '月';

  @override
  String get periodTypeQuarter => '季度';

  @override
  String get periodTypeYear => '年';

  @override
  String get periodTypeAll => '全部';

  @override
  String get periodTypeCustom => '自定义';

  @override
  String get timeRangeSheetTitle => '时间范围';

  @override
  String get periodAppliedLabel => '适用周期';

  @override
  String get customStartDateLabel => '从';

  @override
  String get customEndDateLabel => '至';

  @override
  String get repeatBudgetLabel => '重复';

  @override
  String get repeatBudgetHelpText => '此周期结束后，会自动创建长度和限额相同的下一周期。';

  @override
  String get editRecurringTransactionTitle => '编辑定期交易';

  @override
  String get recurringTransactionTitle => '定期交易';

  @override
  String get descriptionLabel => '说明';

  @override
  String get walletLabel => '钱包';

  @override
  String get loadingEllipsis => '加载中…';

  @override
  String get repeatLabel => '重复';

  @override
  String get startFrom => '开始日期';

  @override
  String get endLabel => '结束';

  @override
  String get noLimit => '无限制';

  @override
  String get dayOfMonthLabel => '每月日期';

  @override
  String followStartDate(int day) {
    return '与开始日期相同（$day）';
  }

  @override
  String dayNumber(int day) {
    return '$day 日';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' $day 日';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor，自动将 $amount（$category）记入钱包“$wallet”。';
  }

  @override
  String get couldNotLoadList => '无法加载列表';

  @override
  String get addRule => '添加规则';

  @override
  String get noRecurringTransactionsYet => '还没有定期交易';

  @override
  String get recurringTransactionExplanation =>
      '为房租、工资、订阅等定期项目创建规则，到期时应用会自动记录交易。';

  @override
  String nextOccurrence(String date) {
    return '下次：$date';
  }

  @override
  String get paused => '已暂停';

  @override
  String get holdToDelete => '长按删除';

  @override
  String get deleteRuleTitle => '删除规则';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '删除“$description”？已生成的交易会保留。';
  }

  @override
  String get editReminder => '编辑提醒';

  @override
  String get newReminder => '新建提醒';

  @override
  String get whatToRemind => '提醒内容';

  @override
  String get whatToRemindHint => '例如：交房租';

  @override
  String get reminderTypeLabel => '提醒类型';

  @override
  String get typeBill => '账单';

  @override
  String get typeCustom => '自定义';

  @override
  String get reminderDateLabel => '提醒日期';

  @override
  String get reminderTimeLabel => '提醒时间';

  @override
  String get relatedBudgetLabel => '关联预算';

  @override
  String get relatedGoalLabel => '关联目标';

  @override
  String get notAttached => '未关联';

  @override
  String get reminderHintText => '到提醒时间时，手机会显示通知，离线时也一样。';

  @override
  String get noBudgetsToAttach => '还没有可关联的预算。';

  @override
  String get noGoalsToAttach => '还没有可关联的目标。';

  @override
  String get reminderHintWeb => '网页版无法发送通知，请在“提醒”中查看到期事项。使用手机应用可按时收到通知。';

  @override
  String get remindersTitle => '提醒';

  @override
  String get couldNotLoadReminders => '无法加载提醒';

  @override
  String sectionCount(String title, int count) {
    return '$title($count)';
  }

  @override
  String get toDoSection => '待办';

  @override
  String get doneSection => '完成';

  @override
  String get addReminder => '添加提醒';

  @override
  String get noRemindersYet => '还没有提醒';

  @override
  String get reminderListExplanation => '记下房租、欠款、检查预算等到期事项，不再遗漏。';

  @override
  String get unmark => '取消标记';

  @override
  String get markDone => '标记为完成';

  @override
  String get holdToDeleteMultiline => '长按\n删除';

  @override
  String dueNow(String time) {
    return '现已到期 — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '已逾期 $days 天',
    );
    return '$_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return '今天 $time';
  }

  @override
  String tomorrowAt(String time) {
    return '明天 $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩余 $days 天',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => '删除提醒';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '删除“$title”？';
  }

  @override
  String get upgradePlanPageTitle => '升级套餐';

  @override
  String get upgradeAccountHeading => '升级账号';

  @override
  String get inUse => '使用中';

  @override
  String expiresOn(String date) {
    return '$date 到期';
  }

  @override
  String get logoutDeviceTooltip => '退出此设备';

  @override
  String get logoutDeviceTitle => '退出此设备？';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName 将退出登录，需要重新登录。\n\n您的数据不受影响：钱包、交易和预算仍保存在服务器上。';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '已使用 $used/$max 台设备';
  }

  @override
  String get deviceQuotaFullMessage => '已达上限。添加新设备前，请先退出一台设备。';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max 个钱包',
    );
    return '免费套餐最多可创建 $_temp0。创建更多需要 Premium。';
  }

  @override
  String get freePlanCategoryLimit => '免费套餐无法创建支出分类。您仍可使用内置分类。';

  @override
  String importNeedsPremiumCategory(String names) {
    return '免费套餐无法创建支出分类。请为以下项目选择内置分类：$names。';
  }

  @override
  String get deviceQuotaDependsOnPlan => '设备数量上限取决于您的订阅套餐。';

  @override
  String get deviceCalculationTitle => '设备如何计数';

  @override
  String get deviceCalculationExplanation =>
      '每台设备只计一次，即使多次登录也一样。退出登录后名额立即释放。重新安装应用会算作新设备。';

  @override
  String get noDevicesRecordedYet => '还没有设备记录';

  @override
  String get pullToReloadHint => '下拉重新加载。如果仍为空，请尝试重新登录。';

  @override
  String get currentDeviceBadge => '此设备';

  @override
  String lastActive(String label) {
    return '活跃时间：$label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '已达 $maxDevices 台设备',
    );
    return '$_temp0上限';
  }

  @override
  String get chooseDeviceToLogoutHint => '选择要退出的设备，然后此设备将登录。';

  @override
  String get phoneNumberLabel => '手机号';

  @override
  String get phoneNumberHint => '例如：0912345678';

  @override
  String get dateOfBirthLabel => '出生日期';

  @override
  String get notSetYet => '未设置';

  @override
  String get addressLabel => '地址';

  @override
  String get addressHint => '例如：胡志明市第一郡 ABC 街 1 号';

  @override
  String get convertCurrencyTooltip => '从其他货币换算';

  @override
  String get convertCurrencyTitle => '汇率换算';

  @override
  String get convertFromLabel => '从';

  @override
  String get convertAmountHint => '输入金额';

  @override
  String get applyAction => '应用';

  @override
  String get checkRateAction => '查询汇率';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return '按参考汇率从 $amount 换算。';
  }

  @override
  String get convertHelperNote => '仅作为输入金额时的参考，不会自动应用到余额或总额。';

  @override
  String get insightWeekTitle => '本周与上周对比';

  @override
  String get insightMonthTitle => '本月与上月对比';

  @override
  String get thisWeekLabel => '本周';

  @override
  String get lastWeekLabel => '上周';

  @override
  String get thisMonthLabel => '本月';

  @override
  String get noPreviousPeriodToCompare => '上一周期暂无数据';

  @override
  String get insightHelpText => '比较连续两个周期的流入和流出，仅供参考，不影响余额或任何已保存的总额。';

  @override
  String get settingsTitle => '设置';

  @override
  String get displaySection => '显示';

  @override
  String get systemSection => '系统';

  @override
  String get databaseSection => '数据库';

  @override
  String get firstDayOfWeekLabel => '每周第一天';

  @override
  String get weekdayMonday => '星期一';

  @override
  String get weekdaySunday => '星期日';

  @override
  String get moneyDisplayStyleLabel => '金额显示方式';

  @override
  String get moneyAbbreviateLabel => '缩写大额金额';

  @override
  String get moneyShowCurrencyUnitLabel => '显示货币单位';

  @override
  String get moneyAlwaysShowDecimalsSection => '始终显示小数';

  @override
  String get moneyDecimalSeparatorSection => '小数分隔符';

  @override
  String get moneyNegativeStyleSection => '正负数显示方式';

  @override
  String get moneyNegativeStyleDefault => '默认颜色';

  @override
  String get moneyNegativeStyleSign => '使用 +/- 符号';

  @override
  String get moneyNegativeStyleParentheses => '使用 ( ) 括号';

  @override
  String get dateFormatLabel => '日期格式';

  @override
  String get overviewDisplayModeLabel => '概览显示模式';

  @override
  String get chooseOverviewDisplayMode => '选择显示模式';

  @override
  String get overviewModeMoneyInOut => '流入/流出';

  @override
  String get overviewModeBalance => '期初/期末余额';

  @override
  String get openingBalanceLabel => '期初余额';

  @override
  String get closingBalanceLabel => '期末余额';

  @override
  String get todayAllowance => '今天还可花费';

  @override
  String get todayAllowanceOver => '已超出本月预算';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩余 $days 天',
    );
    return '基于每月预算，$_temp0';
  }

  @override
  String get monthlyLimitTitle => '每月限额';

  @override
  String periodLimitTitle(String period) {
    return '$period限额';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩余 $days 天',
    );
    return '$_temp0，每天 $amount';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩余 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => '每月';

  @override
  String get budgetGroupOther => '其他周期';

  @override
  String budgetOverBy(String amount) {
    return '超支 $amount';
  }

  @override
  String budgetLeft(String amount) {
    return '剩余 $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return '限额 $amount';
  }

  @override
  String get budgetProjected => '预计';

  @override
  String get noBudgetsForFilter => '没有此周期类型的预算';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return '$name预算剩余 $left，记入后剩余 $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return '$name预算剩余 $left，记入后将超支 $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return '$name预算已超支 $over';
  }

  @override
  String get filterAll => '全部';

  @override
  String get filterExpense => '支出';

  @override
  String get filterIncome => '收入';

  @override
  String get filterDebt => '借贷';

  @override
  String get filterTransfer => '转账';

  @override
  String get noTransactionsOfType => '此周期没有该类型的交易';

  @override
  String get moneyDifference => '差额';

  @override
  String get otherCategory => '其他';

  @override
  String get accountGroupMoney => '我的钱';

  @override
  String get accountGroupSecurity => '安全与设置';

  @override
  String get freePlanShort => '免费';

  @override
  String get yesterdayShort => '昨天';

  @override
  String get todayShort => '今天';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '系统';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get forgotPasswordTitle => '忘记密码';

  @override
  String get forgotPasswordIntro => '输入注册时使用的邮箱，我们会发送设置新密码的链接。';

  @override
  String get sendResetLink => '发送链接';

  @override
  String get backToLogin => '返回登录';

  @override
  String get resendResetLink => '没收到？重新发送';

  @override
  String get resetLinkSentTitle => '请查看收件箱';

  @override
  String resetLinkSentMessage(String email) {
    return '如果 $email 已注册，重置链接会在几分钟内送达。也请检查垃圾邮件文件夹。';
  }

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteForever => '永久删除';

  @override
  String get deleteAccountWarningTitle => '此操作无法撤销';

  @override
  String get deleteAccountWarning =>
      '您的所有钱包、交易、预算、目标、提醒和当前套餐都会从服务器和此设备中删除。如需保留副本，请先导出 CSV。';

  @override
  String get deleteAccountPasswordHint => '输入密码以确认';

  @override
  String get deleteAccountGoogleHint => '通过 Google 注册，没有密码？';

  @override
  String get confirmWithGoogle => '使用 Google 确认';

  @override
  String get deleteAccountConfirmTitle => '删除此账号？';

  @override
  String get deleteAccountConfirmMessage => '所有数据会立即删除且无法恢复。';

  @override
  String get newCategory => '新建分类';

  @override
  String get parentCategoryLabel => '上级分类';

  @override
  String get noParentCategory => '无';

  @override
  String get futureTransactionHint => '已预定：余额到该日期才会变化。';

  @override
  String budgetIncludesChildren(String names) {
    return '包含子分类的支出：$names';
  }

  @override
  String get addCategory => '添加分类';

  @override
  String get editCategory => '编辑分类';

  @override
  String get categoryNameHint => '分类名称';

  @override
  String get categoryGroupLabel => '分组';

  @override
  String get chooseCategoryGroup => '选择分组';

  @override
  String get chooseIcon => '选择图标';

  @override
  String get iconGroupFamily => '家庭';

  @override
  String get iconGroupMoney => '金钱';

  @override
  String get iconLabel => '图标';

  @override
  String get myCategoriesSection => '我的';

  @override
  String get systemCategoriesSection => '内置';

  @override
  String get noCustomCategories => '您还没有创建分类。点按即可添加。';

  @override
  String get categoryHidden => '已隐藏';

  @override
  String get hideCategory => '隐藏';

  @override
  String get showCategory => '重新显示';

  @override
  String deleteCategoryTitle(String name) {
    return '删除分类“$name”？';
  }

  @override
  String get deleteCategoryMessage => '您的交易和预算不受影响。使用中的分类只能隐藏，不能删除。';

  @override
  String get accountGroupInfo => '信息';

  @override
  String get contactUs => '联系我们';

  @override
  String get registerAgreement => '创建账户即表示你同意《[使用条款]》和《[隐私政策]》。';

  @override
  String get termsOfUse => '使用条款';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get openSourceLicenses => '开源许可';

  @override
  String get aboutDescription => '跟踪您的支出、钱包、预算和储蓄目标。';

  @override
  String get faqCurrencyQ => '为什么我的 USD 钱包没有计入总额？';

  @override
  String get faqCurrencyA => '每种货币单独统计，从不换算。汇率每天变动，合并后的总额并不是真实余额。';

  @override
  String get faqFutureQ => '未来的交易会计入预算吗？';

  @override
  String get faqFutureA => '暂时不会。提前记录的交易到了对应日期才算作已花费。';

  @override
  String get faqAllowanceQ => '“今天还可花费”是怎么计算的？';

  @override
  String get faqAllowanceA => '用每月预算的剩余金额除以剩余天数（含今天）。如果没有每月预算，此卡片会隐藏。';

  @override
  String get faqOfflineQ => '离线时能使用应用吗？';

  @override
  String get faqOfflineA => '钱包、交易和预算可以，恢复联网后会自动上传。分类、提醒和定期交易需要联网。';

  @override
  String get faqCategoryQ => '为什么无法删除分类？';

  @override
  String get faqCategoryA => '已被交易、预算或定期交易使用的分类只能隐藏。隐藏后选择时不再出现，但历史记录保持完整。';

  @override
  String get faqDeviceQ => '换手机会丢失数据吗？';

  @override
  String get faqDeviceA => '不会。用同一账号登录，数据会自动下载。请先在旧手机上联网打开应用，以便上传离线时记录的内容。';

  @override
  String get comingSoon => '即将推出';

  @override
  String get plansComingSoonMessage => '这些套餐仍在准备中，暂时无法购买。免费版的所有功能照常使用。';

  @override
  String get transactionTypeLabel => '交易类型';

  @override
  String get categoryTypeLabel => '分类类型';

  @override
  String get clearFilter => '清除筛选';

  @override
  String get shareWallet => '共享钱包';

  @override
  String get inviteByEmail => '通过邮箱邀请';

  @override
  String get shareWalletExplanation =>
      '受邀的人接受后才能看到钱包。他们可以看到其中的所有交易以及您创建的分类名称。只有您能编辑或删除钱包，以及邀请其他人。';

  @override
  String get shareWaiting => '等待接受';

  @override
  String get permissionView => '仅查看';

  @override
  String get permissionWrite => '可添加交易';

  @override
  String get permissionViewDescription => '可以查看余额和交易，但不能更改。';

  @override
  String get permissionWriteDescription => '可以添加交易，并编辑或删除自己添加的交易。';

  @override
  String get removeMember => '从钱包中移除';

  @override
  String get cancelInvitation => '取消邀请';

  @override
  String get shareEmptyTitle => '此钱包尚未共享';

  @override
  String get shareEmptyHint => '通过邮箱邀请他人，一起管理此钱包。';

  @override
  String get inviteEmailHint => '受邀人的邮箱';

  @override
  String get inviteExplanation =>
      '对方会收到邮件，用此邮箱登录后也会在应用中看到邀请。如果还没有账号，用此邮箱注册后即可看到。';

  @override
  String get sendInvitation => '发送邀请';

  @override
  String get walletInvitations => '钱包邀请';

  @override
  String get noInvitationsTitle => '没有邀请';

  @override
  String get noInvitationsHint => '有人邀请您共享钱包时，会显示在这里。';

  @override
  String get declineInvitation => '拒绝';

  @override
  String get acceptInvitation => '接受';

  @override
  String get sharedWithMe => '与您共享';

  @override
  String get walletOwnerLabel => '所有者';

  @override
  String get yourPermissionLabel => '您的权限';

  @override
  String get leaveWallet => '退出此钱包';

  @override
  String get readOnlyTransactionNote => '您只能查看这笔交易。';

  @override
  String changePermissionTo(String permission) {
    return '改为$permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name 将无法再看到此钱包。对方添加的交易会保留。';
  }

  @override
  String cancelInvitationMessage(String email) {
    return '发送给 $email 的邀请将失效。';
  }

  @override
  String invitedBy(String name, String email) {
    return '由 $name（$email）邀请';
  }

  @override
  String invitationCount(int count) {
    return '$count 个待处理';
  }

  @override
  String get walletEventsShared => '共用钱包的人也能看到与该钱包关联的活动。';

  @override
  String walletOfOwner(String name) {
    return '所有者：$name';
  }

  @override
  String recordedBy(String name) {
    return '由 $name';
  }

  @override
  String get recordedByMe => '由您添加';

  @override
  String get recorder => '添加人';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return '您将无法再看到“$wallet”。您添加的交易会保留在 $owner 的钱包中。';
  }

  @override
  String get verifyEmail => '验证邮箱';

  @override
  String get emailNotVerified => '未验证';

  @override
  String get wrongEmailGoBack => '邮箱填错了？返回修改';

  @override
  String get verifyEmailReason => '钱包邀请通过邮件发送，因此应用需要确认此邮箱属于您。';

  @override
  String get verifyEmailToSeeInvitations => '验证邮箱以查看邀请';

  @override
  String verificationCodeSent(String email) {
    return '我们已向 $email 发送 6 位验证码，15 分钟内有效。也请检查垃圾邮件文件夹。';
  }

  @override
  String get resendCode => '重新发送验证码';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds 秒后可重新发送';
  }

  @override
  String get confirmCode => '验证';

  @override
  String get appLock => '应用锁';

  @override
  String get appLockWithPin => '使用 PIN 码锁定';

  @override
  String get appLockOn => '已开启';

  @override
  String get appLockOff => '已关闭';

  @override
  String get appLockExplain => '重新打开应用，或离开 30 秒及以上时，应用会锁定。退出登录会关闭应用锁。';

  @override
  String get unlockWithBiometrics => '使用指纹或面容解锁';

  @override
  String get biometricReason => '请确认是您本人以打开应用';

  @override
  String get changePin => '修改 PIN 码';

  @override
  String get createPin => '创建 PIN 码';

  @override
  String get createPinHint => '选择只有您知道的数字';

  @override
  String get repeatPin => '再次输入 PIN 码';

  @override
  String get repeatPinHint => '再次输入相同的数字';

  @override
  String get useFourDigitPin => '使用 4 位 PIN 码';

  @override
  String get useSixDigitPin => '使用 6 位 PIN 码';

  @override
  String get enterPin => '输入 PIN 码';

  @override
  String get enterCurrentPin => '输入当前 PIN 码';

  @override
  String get wrongPin => 'PIN 码错误';

  @override
  String get pinMismatch => '两次输入的 PIN 码不一致，请重新开始。';

  @override
  String get pinTooEasy => '此 PIN 码太容易被猜到，请换一个。';

  @override
  String get pinErase => '删除一位';

  @override
  String get forgotPin => '忘记 PIN 码';

  @override
  String get forgotPinExplain => '您将退出登录。重新登录后即可进入并设置新的 PIN 码。此设备上的数据会保留。';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds 秒',
    );
    return '错误次数过多。请在 $_temp0后重试。';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '已输入 $count/$total 位';
  }

  @override
  String get debtBook => '借贷账本';

  @override
  String get addDebt => '添加借贷';

  @override
  String get debtOwedToMe => '别人欠我';

  @override
  String get debtIOwe => '我欠别人';

  @override
  String get debtSettled => '已结清';

  @override
  String get debtTheyOweMe => '还欠我';

  @override
  String get debtIOweThem => '我还欠';

  @override
  String get debtCollect => '记录收款';

  @override
  String get debtRepay => '记录还款';

  @override
  String get debtSetReminder => '设置提醒';

  @override
  String get debtPerson => '借款人/出借人';

  @override
  String get debtPersonHint => '输入姓名';

  @override
  String debtSamePerson(String name) {
    return '使用借贷账本中已有的名字：$name';
  }

  @override
  String get debtRename => '重命名或合并';

  @override
  String debtMergeWith(String target) {
    return '与$target合并';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return '将$source重命名为$target？';
  }

  @override
  String debtRenameNote(String source) {
    return '$source名下的所有借款和还款都将使用新名字。';
  }

  @override
  String debtMergeNote(String source, String target) {
    return '$source名下的所有借款和还款都将移至$target。此操作无法撤销，请仅在确认是同一个人时合并。';
  }

  @override
  String get debtDueDate => '到期日';

  @override
  String get debtNoDueDate => '无到期日';

  @override
  String get debtClearDueDate => '清除到期日';

  @override
  String get debtDueToday => '今天到期';

  @override
  String get debtUnnamed => '未填姓名';

  @override
  String get debtUnnamedHint => '填写姓名即可计入借贷账本';

  @override
  String get debtNotCountedYet => '未到日期，暂未计入';

  @override
  String get debtPersonEmpty => '这里没有未结清的款项。';

  @override
  String get debtBookEmpty => '还没有借贷。记录借出或借入时填写姓名，应用会帮您跟踪剩余金额。';

  @override
  String get debtBookExplain =>
      '余额根据填写了姓名的借贷交易计算。归还部分款项时，请用相同姓名记录收款或还款。利息请单独记为收入或支出。';

  @override
  String debtDueOn(String date) {
    return '$date 到期';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '已逾期 $days 天',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔借贷未填姓名',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return '向 $name 收款：$amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return '向 $name 还款：$amount';
  }

  @override
  String get quickEntry => '快速记账';

  @override
  String get quickEntryHint => '例如 咖啡 28';

  @override
  String get quickEntryExamples =>
      '输入一行带金额的文字，应用会自动选择分类：\n• 昨天午饭35元\n• 打车 42 周一\n• 借给小明200元';

  @override
  String get quickEntryNoAmount => '还没有金额';

  @override
  String get quickEntryEditMore => '编辑更多';

  @override
  String get quickEntryDate => '日期';

  @override
  String get importFile => '从 CSV/Excel 导入';

  @override
  String get importIntro => '从其他应用或表格导入交易。';

  @override
  String get importHelp =>
      '包含日期列和金额列的 .xlsx 或 .csv 文件。如有分类、钱包和备注列，也会一并使用。\n\n导入前您可以检查全部内容，导入后也可立即撤销。';

  @override
  String get importChooseFile => '选择文件';

  @override
  String get importOtherFile => '选择其他文件';

  @override
  String get importNeedWallet => '导入前请至少创建一个钱包。';

  @override
  String get importColumns => '文件中的列';

  @override
  String get importColumnsMissing => '请指定哪些列是日期和金额。';

  @override
  String get importColumnNone => '无';

  @override
  String get importFieldDate => '日期';

  @override
  String get importFieldAmount => '金额';

  @override
  String get importFieldMoneyIn => '流入';

  @override
  String get importFieldMoneyOut => '流出';

  @override
  String get importFieldType => '类型（收入/支出）';

  @override
  String get importFieldCategory => '分类';

  @override
  String get importFieldWallet => '钱包';

  @override
  String get importFieldCurrency => '货币';

  @override
  String get importFieldNote => '备注';

  @override
  String get importFieldPerson => '借款人/出借人';

  @override
  String get importFieldDueDate => '到期日';

  @override
  String get importWallets => '导入到钱包';

  @override
  String get importWalletUnnamed => '所有交易';

  @override
  String get importCategories => '应用中还没有的分类';

  @override
  String get importCategoryUnnamed => '未指定分类';

  @override
  String get importSimilarNames => '相似的名字';

  @override
  String get importSimilarNamesHelp => '如果是同一个人，请打开，以免借贷账本将其分成两人。';

  @override
  String importRecordAs(String name, String target) {
    return '将$name记为$target';
  }

  @override
  String get importKeepBalance => '保持钱包余额';

  @override
  String get importKeepBalanceHelp =>
      '如果钱包余额已经正确，请开启：应用会在第一笔交易前添加一笔调整。如果是新的空钱包，请关闭。';

  @override
  String get importBalanceAfter => '导入后余额';

  @override
  String get importSample => '预览';

  @override
  String get importNothing => '没有可导入的新交易。';

  @override
  String get importTransfersNote => '转账会保存为余额调整，不计为收入或支出。';

  @override
  String get importUndo => '撤销';

  @override
  String get importUndone => '已撤销。新建的分类会保留。';

  @override
  String get importFinish => '完成';

  @override
  String get importNoGroup => '分类分组尚未加载。请连接网络后重试。';

  @override
  String importCategoryNew(String name) {
    return '创建“$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 行',
    );
    return '$_temp0无法导入';
  }

  @override
  String importIssueLine(int line, String reason) {
    return '第 $line 行：$reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '已跳过账本中已有的 $_temp0。';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '导入 $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '已导入 $_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '$_temp0，$from 至 $to';
  }

  @override
  String get events => '活动';

  @override
  String get eventAdd => '添加活动';

  @override
  String get eventNew => '新建活动';

  @override
  String get eventEdit => '编辑活动';

  @override
  String get eventEmpty => '还没有活动';

  @override
  String get eventExplanation => '将旅行、婚礼等同一场合的收入和支出归在一起，看看总共花了多少。';

  @override
  String get eventRunning => '进行中';

  @override
  String get eventFinished => '已结束';

  @override
  String get eventLoadFailed => '无法加载活动';

  @override
  String get eventName => '活动名称';

  @override
  String get eventNameHint => '例如：岘港之旅';

  @override
  String get eventStart => '开始日期';

  @override
  String get eventEnd => '结束日期';

  @override
  String get eventNoEnd => '未设置';

  @override
  String get eventWallet => '钱包';

  @override
  String get eventAllWallets => '我的所有钱包';

  @override
  String get eventEndBeforeStart => '结束日期不能早于开始日期。';

  @override
  String eventFromDate(String date) {
    return '来自 $date';
  }

  @override
  String get eventSpent => '已花费';

  @override
  String get eventReceived => '已收入';

  @override
  String get eventNothingYet => '没有交易';

  @override
  String get eventNoTransactions => '还没有交易。添加交易时在更多详情中选择此活动，或开启旅行模式自动选择。';

  @override
  String get eventNone => '无活动';

  @override
  String get eventChoose => '选择活动';

  @override
  String get eventDeleteTitle => '删除活动';

  @override
  String eventDeleteMessage(String name) {
    return '删除“$name”？其中的交易会保留在账本中。';
  }

  @override
  String get travelMode => '旅行模式';

  @override
  String get travelModeHelp => '新交易会自动归入此活动。活动结束时自动关闭。';

  @override
  String get travelModeOn => '已开启';

  @override
  String get moreDetails => '更多详情';

  @override
  String get excludeFromReport => '不计入报表';

  @override
  String get excludeFromReportHelp => '仍会改变钱包余额，但不计入收入、支出、预算或报表。';

  @override
  String get excludedIncomeRow => '未计入报表的收入';

  @override
  String get excludedExpenseRow => '未计入报表的支出';

  @override
  String get transferFee => '转账手续费';

  @override
  String get transferFeeAdd => '添加手续费';

  @override
  String get transferFeeHelp => '手续费会作为单独的支出记入转出钱包。';

  @override
  String get transferFeeCategory => '手续费分类';

  @override
  String get transferFeeNote => '转账手续费';

  @override
  String suggestedCategory(String name) {
    return '建议：$name';
  }

  @override
  String get walletTypeCredit => '信用卡';

  @override
  String get walletTypeCreditSubtitle => '跟踪额度、欠款和还款日';

  @override
  String get creditLimit => '信用额度';

  @override
  String get creditOwed => '欠款金额';

  @override
  String get creditOwedAtStart => '初始欠款';

  @override
  String get creditOwedHelp => '请输入最近一期账单的金额。每笔刷卡支出会增加欠款；往卡里转账即为还款。';

  @override
  String get creditAvailable => '可用额度';

  @override
  String get statementDay => '账单日';

  @override
  String get paymentDueDay => '还款日';

  @override
  String dayOfEveryMonth(int day) {
    return '每月 $day 日';
  }

  @override
  String get dayOfMonthNote => '没有此日期的月份，以当月最后一天为准。';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后',
      one: '明天',
      zero: '今天',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days天后到期',
      one: '明天到期',
      zero: '今天到期',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return '您欠款 $amount';
  }

  @override
  String get nextDueDate => '下次还款日';

  @override
  String get payCredit => '还清信用卡';

  @override
  String get archived => '已归档';

  @override
  String get archiveWallet => '归档钱包';

  @override
  String get unarchiveWallet => '重新使用此钱包';

  @override
  String archiveWalletTitle(String name) {
    return '归档钱包“$name”？';
  }

  @override
  String get archiveWalletMessage =>
      '钱包将不再出现在选择列表中，也不再计入总余额。过去的交易仍保留在账本和报表中。\n\n此钱包的定期交易会关闭。如果重新使用此钱包，需要您自行重新开启。';

  @override
  String get archivedWalletNote => '此钱包已归档，无法添加交易。';

  @override
  String get walletEditHint => '拖动左侧手柄可重新排序。关闭开关可将钱包排除在总额之外。';

  @override
  String get walletCategories => '钱包分类';

  @override
  String get walletCategoriesAll => '使用所有分类';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分类',
    );
    return '已关闭 $_temp0';
  }

  @override
  String get walletCategoriesHelp => '关闭的分类在向此钱包添加交易时不再显示。过去的交易和报表不变。';

  @override
  String get turnAllOn => '全部开启';

  @override
  String get turnAllOff => '全部关闭';

  @override
  String get categoryWallets => '使用此分类的钱包';

  @override
  String get categoryWalletsHelp => '为某个钱包关闭后，在该钱包添加交易时不再显示此分类。过去的交易和报表不变。';

  @override
  String get mergeCategory => '合并到其他分类';

  @override
  String get mergeAction => '合并';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '将“$source”合并到“$target”？';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '$_temp0将移至“$target”。';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个子分类',
    );
    return '$_temp0将移至“$target”。';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个预算',
    );
    return '$_temp0将移至“$target”。';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个预算',
    );
    return '$_temp0将被删除，因为“$target”在该周期已有预算。';
  }

  @override
  String mergeFinalNote(String source) {
    return '分类“$source”将被删除。此操作无法撤销。';
  }

  @override
  String get noMergeTarget => '没有可合并的同类型分类。';

  @override
  String get sortCategories => '排序';

  @override
  String get sortByName => '按名称';

  @override
  String get sortByFrequency => '最常用';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 笔交易',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => '当日期末余额';

  @override
  String get viewMode => '查看方式';

  @override
  String get viewByTransaction => '按交易';

  @override
  String get viewByCategory => '按分类';

  @override
  String get viewCalendar => '日历';

  @override
  String get calendarTitle => '交易日历';

  @override
  String get calendarDayEmpty => '这一天没有交易。';

  @override
  String calendarCurrencyNote(String currency) {
    return '日期格只显示 $currency。点按某天可查看所有交易。';
  }

  @override
  String get advancedSearch => '高级搜索';

  @override
  String get searchResults => '搜索结果';

  @override
  String get searchResetFilters => '重置';

  @override
  String get allCategoriesOption => '所有分类';

  @override
  String get amountFrom => '最低金额';

  @override
  String get amountTo => '最高金额';

  @override
  String get anyDate => '不限';

  @override
  String get amountRangeInvalid => '最低金额不能超过最高金额。';

  @override
  String get searchNothingFound => '没有匹配的交易。请减少条件再试。';

  @override
  String get searchTotalsNote => '流入和流出不含转账、余额调整和未计入报表的交易。';

  @override
  String get duplicateTitle => '复制交易';

  @override
  String get duplicateNotCopied => '不会复制照片和到期日。';

  @override
  String get duplicateEditFirst => '保存前编辑';

  @override
  String get duplicateDone => '交易已复制';

  @override
  String duplicateDoneOn(String date) {
    return '新交易的日期为 $date。';
  }

  @override
  String get viewAction => '查看';

  @override
  String get previousDay => '前一天';

  @override
  String get nextDay => '后一天';

  @override
  String get photos => '照片';

  @override
  String photosHelp(int max) {
    return '收据、发票等，最多 $max 张照片。';
  }

  @override
  String get addPhoto => '添加照片';

  @override
  String get removePhoto => '移除照片';

  @override
  String get takePhoto => '拍照';

  @override
  String get chooseFromLibrary => '从相册选择';

  @override
  String get photoOpenFailed => '无法打开相机或相册。请在设备设置中检查应用权限。';

  @override
  String photoUnsupported(int size) {
    return '无法使用此照片。请选择小于 $size MB 的 JPG、PNG 或 WebP。';
  }

  @override
  String get photoLoadFailed => '照片未加载';

  @override
  String photoCounter(int index, int total) {
    return '照片 $index/$total';
  }

  @override
  String get budgetScopeTitle => '预算范围';

  @override
  String get budgetScopeTotalHelp => '该周期内的所有支出';

  @override
  String get budgetScopeCategoriesHelp => '一个或多个分类共用一个限额';

  @override
  String get remainingCategories => '其余分类';

  @override
  String get budgetScopeRemainingHelp => '同一周期内没有单独预算的分类的支出';

  @override
  String doneWithCount(int count) {
    return '完成（$count）';
  }

  @override
  String includedInParent(String parent) {
    return '已包含在“$parent”中';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return '$range 已有预算“$name”。请编辑该预算，或选择其他分类或周期。';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names 及其他 $count 个';
  }

  @override
  String get finishedBudgets => '已结束的预算';

  @override
  String get noFinishedBudgets => '还没有已结束的预算。预算周期结束后会显示在这里。';

  @override
  String get firstDayOfMonthLabel => '每月第一天';

  @override
  String get firstDayOfMonthHelp =>
      '选择您的发薪日，“本月”就会从该日算到下个月该日的前一天。适用于此设备上的概览、交易、报表和新预算。现有预算的周期不变。';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前$count个月的平均值',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => '上个月';

  @override
  String get byMemberTitle => '按成员';

  @override
  String get byMemberMe => '您';

  @override
  String get bills => '账单';

  @override
  String get billAdd => '添加账单';

  @override
  String get billEdit => '编辑账单';

  @override
  String get billEmpty => '还没有账单';

  @override
  String get billExplanation => '电费、水费、网费、学费等。账单到期时会提醒您，点按“支付”后才会记录。';

  @override
  String get billOverdue => '已逾期';

  @override
  String get billDueSoon => '7 天内到期';

  @override
  String get billLater => '即将到期';

  @override
  String get billFinished => '已结束';

  @override
  String get billPay => '支付';

  @override
  String get billSkip => '跳过本期';

  @override
  String billSkipTitle(String date) {
    return '跳过 $date 这一期？';
  }

  @override
  String get billSkipMessage => '账单将进入下一期，不会记录支出。';

  @override
  String get billFinish => '结束账单';

  @override
  String get billResume => '恢复账单';

  @override
  String get billDeleteTitle => '删除账单？';

  @override
  String billDeleteMessage(String name) {
    return '删除“$name”？已记录的付款会保留在交易中。';
  }

  @override
  String billDueOn(String date, String when) {
    return '$date 到期，$when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '已逾期 $days 天',
    );
    return '$_temp0';
  }

  @override
  String billLastPaid(String date) {
    return '最近完成的一期：$date';
  }

  @override
  String get billFirstDue => '首次到期日';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个账单',
    );
    return '$_temp0待支付';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor，提醒您从“$wallet”支付 $amount（$category）。每次支付时都可以修改金额。';
  }

  @override
  String billActionFailed(String message) {
    return '操作未成功：$message';
  }

  @override
  String get exportFile => '导出为 CSV/Excel';

  @override
  String get exportTitle => '导出交易';

  @override
  String get exportRange => '时间范围';

  @override
  String get exportAllTime => '全部时间';

  @override
  String get exportLastMonth => '上个月';

  @override
  String get exportThisYear => '今年';

  @override
  String get exportCustomRange => '自定义';

  @override
  String get exportType => '交易类型';

  @override
  String get exportAllTypes => '全部';

  @override
  String get exportFormat => '格式';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
    );
    return '将导出 $_temp0。';
  }

  @override
  String get exportNothing => '没有符合所选条件的交易。';

  @override
  String get exportTypeNote => '仅选择“全部”时才包含转账和余额调整。';

  @override
  String get exportOfflineNote => '您已离线，文件只包含此设备上已有的数据。';

  @override
  String get exportAction => '导出';

  @override
  String exportFailed(String message) {
    return '无法导出：$message';
  }

  @override
  String get widgetAdd => '添加交易';

  @override
  String get agree => '同意';

  @override
  String get send => '发送';

  @override
  String get skip => '跳过';

  @override
  String get viewPlans => '查看套餐';

  @override
  String get aiUnavailable => '此功能不可用。请检查网络后稍后重试。';

  @override
  String get aiNeedsPremium => '收据扫描和 AI 助手需要 Premium 套餐。';

  @override
  String get aiConsentTitle => '向 AI 服务发送数据';

  @override
  String get aiConsentBody =>
      '为使用此功能，应用会将您扫描的收据照片、您的问题以及账本中的相关数据（金额、分类、备注、钱包名称、与您有借贷往来的人的姓名）发送给由 Anthropic 在美国运营的 Claude AI 服务。\n\n应用服务器不会保存对话。Anthropic 可能会将数据保留最多 30 天。\n\n您可以随时在“设置”中关闭。';

  @override
  String get aiConsentSetting => '向 AI 发送数据';

  @override
  String get aiConsentOn => '已允许';

  @override
  String get aiConsentOff => '未允许';

  @override
  String get aiConsentRevoke => '在您再次同意之前，收据扫描和助手将停止工作。';

  @override
  String get turnOff => '关闭';

  @override
  String get scanReceipt => '扫描收据';

  @override
  String get readingReceipt => '正在读取收据…';

  @override
  String get receiptNoAmount => '无法识别收据上的金额，请自行输入。';

  @override
  String receiptCurrencyMismatch(String currency) {
    return '收据金额为 $currency，但您没有 $currency 钱包。原金额已写入备注，请输入换算后的金额。';
  }

  @override
  String get assistant => 'AI 助手';

  @override
  String get assistantIntro => '用日常语言询问您的支出情况。助手只读取账本，不会添加或更改任何内容。';

  @override
  String get assistantSampleTop => '我这个月在哪方面花得最多？';

  @override
  String get assistantSampleCompare => '我哪些方面比上个月花得多？';

  @override
  String get assistantSampleBudget => '哪些预算快用完了？';

  @override
  String get assistantHint => '输入问题';

  @override
  String get assistantThinking => '正在查看您的账本…';

  @override
  String get assistantDisclaimer => 'AI 可能会出错，重要数字请再次核对。';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
    );
    return '今天还可提问 $_temp0。';
  }

  @override
  String get bankInbox => '银行交易';

  @override
  String bankItemsWaiting(int count) {
    return '$count 笔银行交易待确认';
  }

  @override
  String get bankInboxEmpty => '没有待确认的内容。银行通知有资金进出时，会显示在这里供您确认。';

  @override
  String get bankRecord => '记录';

  @override
  String get bankMaybeRecorded => '账本中这一天已有相同金额。';

  @override
  String get bankNeedsVndWallet => '您需要一个尚未关联的 VND 钱包。';

  @override
  String get bankReadTitle => '读取银行通知';

  @override
  String get bankReadSubtitle => '在此设备上处理';

  @override
  String get bankReadDisclosure =>
      '应用会读取银行和电子钱包应用的通知，以识别资金进出，即使应用已关闭也会进行。\n\n通知只保留在此设备上，绝不会发送到服务器。应用不会保留含有 OTP 验证码的通知，并会忽略其他应用。\n\n在下一个界面中，请在 Android 列表里开启此应用。';

  @override
  String get bankReadOffTitle => '停止读取通知';

  @override
  String get bankReadOffBody => '来自通知且尚未记录的项目会被删除。已记录的交易会保留。';

  @override
  String get bankLinks => '银行关联';

  @override
  String get bankLinksSubtitle => '通过 SePay 接收交易';

  @override
  String get bankLinkIntro =>
      'SePay 是一项跟踪余额变动的服务。您在那里开设账号并关联银行。本应用绝不会询问或看到您的银行密码。';

  @override
  String get bankLinkAdd => '关联钱包';

  @override
  String get bankLinkPickWallet => '对应银行账户的钱包';

  @override
  String get bankLinkWaiting => '还没有收到交易';

  @override
  String bankLinkLast(String date) {
    return '最近收到：$date';
  }

  @override
  String get bankLinkNewKey => '新密钥';

  @override
  String get bankLinkNewKeyConfirm => '旧密钥将失效。请将新密钥粘贴到 SePay 以继续接收交易。';

  @override
  String get bankLinkRemove => '取消关联';

  @override
  String get bankLinkRemoveConfirm => '此钱包中尚未记录的项目会被移除。已记录的交易会保留。';

  @override
  String get bankLinkStep1 => '在 sepay.vn 创建账号并添加您的银行账户。';

  @override
  String get bankLinkStep2 => '打开 WebHooks，添加 webhook，并同时选择资金流入和流出。';

  @override
  String get bankLinkStep3 => '将下面的地址粘贴为调用 URL。';

  @override
  String get bankLinkStep4 => '选择 API Key 认证方式，并粘贴下面的密钥。';

  @override
  String get bankLinkUrl => 'Webhook 地址';

  @override
  String get bankLinkKey => '密钥';

  @override
  String get bankLinkKeyOnce => '密钥只显示一次。任何拥有密钥的人都能向您的待确认列表发送虚假项目，请妥善保管。';

  @override
  String get bankNeedsWallet => '您需要一个 VND 钱包才能记录此项。';

  @override
  String get errorUnexpected => '出了点问题，请重试。';

  @override
  String get errorTimeout => '服务器响应超时。请检查网络后重试。';

  @override
  String get errorOffline => '无法连接服务器。请检查网络后重试。';

  @override
  String get errorCancelled => '请求已取消。';

  @override
  String get errorInsecure => '与服务器的连接不安全。';

  @override
  String get errorDeviceLimit => '已达到套餐的设备数量上限。';

  @override
  String get errorBadRequest => '部分信息无效。';

  @override
  String get errorSessionExpired => '登录已过期，请重新登录。';

  @override
  String get errorForbidden => '您没有权限执行此操作。';

  @override
  String get errorNotFound => '未找到任何内容。';

  @override
  String get errorConflict => '此内容已存在。';

  @override
  String get errorServer => '服务器出现问题，请稍后重试。';

  @override
  String get typeDebt => '借贷';

  @override
  String get typeTransferOut => '转出';

  @override
  String get typeTransferIn => '转入';

  @override
  String get transferInTitle => '收到转账';

  @override
  String transferTo(String wallet) {
    return '转至 $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return '来自 $wallet';
  }

  @override
  String get periodFuture => '即将到期';

  @override
  String get periodThisQuarter => '本季度';

  @override
  String get periodLastQuarter => '上季度';

  @override
  String get periodLastYear => '去年';

  @override
  String get modeDay => '按日';

  @override
  String get modeWeek => '按周';

  @override
  String get modeMonth => '按月';

  @override
  String get modeQuarter => '按季度';

  @override
  String get modeYear => '按年';

  @override
  String get modeCustom => '自定义范围';

  @override
  String get periodAll => '全部时间';

  @override
  String get freqDaily => '每天';

  @override
  String get freqWeekly => '每周';

  @override
  String get freqBiweekly => '每两周';

  @override
  String get freqMonthly => '每月';

  @override
  String get freqQuarterly => '每季度';

  @override
  String get freqYearly => '每年';

  @override
  String get reminderTypeGoal => '目标';

  @override
  String get unknownDevice => '未命名设备';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个月前',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => '银行账户';

  @override
  String get walletTypeSavingsLabel => '储蓄';

  @override
  String get allWalletsScope => '所有钱包';

  @override
  String get transactionsLoadFailed => '无法加载交易';

  @override
  String get notificationChannel => '通知';

  @override
  String get notificationsTitle => '通知';

  @override
  String get noNotificationsYet => '还没有通知';

  @override
  String get notificationsExplanation => '提醒、账单、预算和共享钱包的变动会显示在这里。';

  @override
  String get couldNotLoadNotifications => '无法加载通知';

  @override
  String get unreadLabel => '未读';

  @override
  String get csvType => '类型';

  @override
  String get csvCurrency => '货币';

  @override
  String get importBadDate => '无法识别日期';

  @override
  String get importBadAmount => '无法识别金额';

  @override
  String get importZeroAmount => '金额为 0';

  @override
  String get importAmountTooLarge => '金额过大';

  @override
  String get importEmptyFile => '文件为空。';

  @override
  String get importFileTooLarge => '文件过大（最大 10 MB）。请拆分成较小的文件。';

  @override
  String get importNoData => '文件中没有数据。';

  @override
  String get importBadEncoding => '无法读取此文件中的文字。请重新保存为 .xlsx 或“CSV UTF-8”。';

  @override
  String get importOldExcel =>
      '无法读取旧版 Excel 文件（.xls）和受密码保护的文件。请在 Excel 中打开并另存为 .xlsx 或 .csv。';

  @override
  String get importBadExcel => '无法读取此 Excel 文件。请在 Excel 中打开并重新保存。';

  @override
  String get importExcelTooLarge => 'Excel 文件过大。请拆分成较小的文件。';

  @override
  String get importExcelNoData => 'Excel 文件中没有数据。';

  @override
  String importColumn(int number) {
    return '第 $number 列';
  }

  @override
  String get uncategorized => '未分类';

  @override
  String get importBalanceNote => '导入文件的余额校正';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from 无法导入到 $to 钱包';
  }

  @override
  String get categoryInUse => '此分类正在使用中，无法删除。您可以将其隐藏。';

  @override
  String get categoryPendingSync => '此分类中有些交易尚未上传。请检查网络后重试。';

  @override
  String get googleNotConfigured => '网页版尚未设置 Google 登录。';

  @override
  String get googleNoToken => 'Google 未能确认您的身份，请重试。';

  @override
  String get reminderNotFound => '未找到提醒。';

  @override
  String get recurringNeedsWallet => '请为定期交易选择钱包。';

  @override
  String get recurringNotFound => '未找到定期交易。';

  @override
  String get walletNotFound => '此钱包不在此设备上。';

  @override
  String get budgetNotFound => '此预算不在此设备上。';

  @override
  String get perkWallets => '钱包';

  @override
  String get perkDevices => '设备';

  @override
  String get perkCategories => '创建自己的支出分类';

  @override
  String get perkAi => '收据扫描和 AI 助手';

  @override
  String get upgradeToPremium => '升级到 Premium';

  @override
  String get premiumPlan => 'Premium 套餐';

  @override
  String get purchaseFailed => '无法完成购买。如果您尚未被扣款，请重试。';

  @override
  String get purchasePending => 'Google Play 正在等待您付款。付款完成后，套餐就会开通。';

  @override
  String get purchaseNotConfirmed => '无法连接服务器。如果您已付款，恢复联网后套餐就会开通。';

  @override
  String get noPurchaseToRestore => '未找到使用此 Google 账号购买的套餐。';

  @override
  String get subscribePlan => '订阅';

  @override
  String pricePerMonth(String price) {
    return '每月 $price';
  }

  @override
  String pricePerYear(String price) {
    return '每年 $price';
  }

  @override
  String get planAutoRenews =>
      '套餐会通过 Google Play 自动续订，直到您取消为止。您可以随时在 Google Play 中取消。';

  @override
  String get restorePurchase => '恢复购买';

  @override
  String get manageInGooglePlay => '在 Google Play 中管理套餐';

  @override
  String get changePlan => '更换套餐';

  @override
  String get changePlanNote =>
      'Google Play 会立即收取新套餐的费用，并加上当前套餐的剩余时间。当前套餐将不再续订。';

  @override
  String get planOnOtherGoogleAccount =>
      '你当前的套餐不在此 Google 账号中。请切换到购买时使用的 Google 账号，然后重试。';

  @override
  String get deleteAccountKeepsPlan =>
      '删除账号不会取消您在 Google Play 的套餐。请先在那里取消，以免再次扣款。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => '歡迎回來';

  @override
  String get loginCreateAccount => '建立新帳號';

  @override
  String get loginSubtitleLogin => '登入以管理您的財務';

  @override
  String get loginSubtitleRegister => '註冊即可開始使用';

  @override
  String get fullName => '姓名';

  @override
  String get pleaseEnterFullName => '請輸入姓名';

  @override
  String get email => '電子郵件';

  @override
  String get pleaseEnterEmail => '請輸入電子郵件';

  @override
  String get pleaseEnterValidEmail => '請輸入有效的電子郵件';

  @override
  String get password => '密碼';

  @override
  String get pleaseEnterPassword => '請輸入密碼';

  @override
  String get passwordTooShort => '密碼至少需要 6 個字元';

  @override
  String get login => '登入';

  @override
  String get createAccount => '建立帳號';

  @override
  String get or => '或';

  @override
  String get continueWithGoogle => '使用 Google 繼續';

  @override
  String get noAccountYetRegister => '還沒有帳號？註冊';

  @override
  String get alreadyHaveAccountLogin => '已經有帳號？登入';

  @override
  String get language => '語言';

  @override
  String get chooseLanguage => '選擇語言';

  @override
  String get chooseWallet => '選擇錢包';

  @override
  String get noWalletsYetCreateOne => '還沒有錢包，請先建立一個！';

  @override
  String get note => '備註';

  @override
  String get enterNote => '輸入備註';

  @override
  String get chooseCategory => '選擇類別';

  @override
  String get tabExpense => '支出';

  @override
  String get tabIncome => '收入';

  @override
  String get tabDebt => '借貸';

  @override
  String get otherGroup => '其他';

  @override
  String get noCategoriesForThisType => '這個類型還沒有類別';

  @override
  String noCategoriesMatching(String keyword) {
    return '沒有符合「$keyword」的類別';
  }

  @override
  String get search => '搜尋';

  @override
  String get account => '帳號';

  @override
  String get reload => '重新載入';

  @override
  String get manageAccount => '管理帳號';

  @override
  String get savingsGoals => '儲蓄目標';

  @override
  String get reminders => '提醒';

  @override
  String get loggedInDevices => '已登入的裝置';

  @override
  String get changePassword => '變更密碼';

  @override
  String get theme => '主題';

  @override
  String get themeLight => '淺色';

  @override
  String get support => '支援';

  @override
  String get aboutUs => '關於';

  @override
  String get logout => '登出';

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get defaultUserName => '使用者';

  @override
  String get freeAccountUpgrade => '免費帳號';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · 有效至 $until';
  }

  @override
  String get myWallets => '我的錢包';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個錢包',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => '帳號資訊';

  @override
  String fullNameValue(String name) {
    return '姓名：$name';
  }

  @override
  String emailValue(String email) {
    return '電子郵件：$email';
  }

  @override
  String get close => '關閉';

  @override
  String get currentPassword => '目前密碼';

  @override
  String get newPasswordMinLength => '新密碼（至少 6 個字元）';

  @override
  String get changePasswordLogsOutOtherDevices => '變更後，您可以選擇登出其他已登入的裝置。';

  @override
  String get logoutAllDevicesTitle => '要登出其他裝置嗎？';

  @override
  String get logoutAllDevicesQuestion => '要登出目前所有已登入的其他裝置嗎？';

  @override
  String get keepAllDevicesLoggedIn => '不用，保留';

  @override
  String get logoutAllDevicesConfirm => '全部登出';

  @override
  String get cancel => '取消';

  @override
  String get change => '變更';

  @override
  String get logoutConfirmMessage => '要登出這台裝置嗎？';

  @override
  String get registerTitle => '註冊';

  @override
  String get confirmPassword => '確認密碼';

  @override
  String get pleaseConfirmPassword => '請確認密碼';

  @override
  String get passwordsDoNotMatch => '兩次輸入的密碼不一致';

  @override
  String get navOverview => '總覽';

  @override
  String get navTransactions => '交易';

  @override
  String get navBudget => '預算';

  @override
  String get navTransactionSingular => '交易';

  @override
  String get transfer => '轉帳';

  @override
  String get recurringShort => '定期';

  @override
  String get addNew => '新增';

  @override
  String get couldNotLoadOverview => '無法載入總覽資料';

  @override
  String get retry => '重試';

  @override
  String get totalBalance => '總餘額';

  @override
  String totalBalanceExcluding(int count) {
    return '總餘額（不含 $count 個隱藏的錢包）';
  }

  @override
  String get totalBalanceHelpText => '這是您所有錢包的總餘額。';

  @override
  String viewAllCount(int count) {
    return '查看全部（$count）';
  }

  @override
  String get noWalletsYet => '還沒有錢包';

  @override
  String get notEnoughDataThisMonth => '本月資料不足，無法分析';

  @override
  String get totalExpense => '總支出';

  @override
  String totalSpentValue(String amount) {
    return '總支出：$amount';
  }

  @override
  String monthYear(int month, int year) {
    return '$year 年 $month 月';
  }

  @override
  String get average => '平均';

  @override
  String perDayValue(String amount) {
    return '$amount/天';
  }

  @override
  String get viewDetails => '查看詳細資料';

  @override
  String get noPreviousMonthToCompare => '沒有上個月的資料可比較';

  @override
  String percentVsLastMonth(String percent) {
    return '較上個月 $percent%';
  }

  @override
  String get spendingInsight => '本月分析';

  @override
  String get previousPeriod => '上一期';

  @override
  String get nextPeriod => '下一期';

  @override
  String get choosePeriod => '選擇期間';

  @override
  String get spendingInsightHelpText => '本月花費最多的類別、每日平均支出，以及與上個月的比較。';

  @override
  String get reportThisMonth => '本月報表';

  @override
  String reportForMonth(int month, int year) {
    return '$year 年 $month 月報表';
  }

  @override
  String get viewReport => '查看報表';

  @override
  String get totalSpentLabel => '總支出';

  @override
  String get totalIncome => '總收入';

  @override
  String get reportPageTitle => '報表';

  @override
  String get netIncomeLabel => '淨收入';

  @override
  String get viewDetailsAction => '查看詳細資料';

  @override
  String get netIncomeDetailTitle => '淨收入明細';

  @override
  String get expenseDetailTitle => '支出明細';

  @override
  String get incomeDetailTitle => '收入明細';

  @override
  String reportExcludedNote(int count) {
    return '餘額不含 $count 個未計入總額的錢包。收入和支出仍涵蓋所有錢包。';
  }

  @override
  String get incomeShortLabel => '收入';

  @override
  String get expenseShortLabel => '支出';

  @override
  String get reportByGroupLabel => '群組報表';

  @override
  String get viewGroupReportAction => '查看群組報表';

  @override
  String get debtLabel => '借貸';

  @override
  String get lendLabel => '借出';

  @override
  String get otherShortLabel => '其他';

  @override
  String get chooseWalletScopeTitle => '選擇範圍';

  @override
  String get reportHelpMessage =>
      '數字來自這台裝置上記錄的交易，並依上方選擇的期間和錢包範圍計算。借入的錢算收入，還款和借出算支出，因為兩者都會改變錢包的實際餘額。';

  @override
  String get noDataForPeriod => '這段期間沒有交易紀錄';

  @override
  String get chooseGroupLabel => '選擇群組';

  @override
  String get chooseGroupToViewReport => '選擇一個群組來查看報表';

  @override
  String get dailyAverageLabel => '每日平均';

  @override
  String get compareToThreeMonthsAvgLabel => '與 3 個月平均比較';

  @override
  String get showAction => '顯示';

  @override
  String get hideAction => '隱藏';

  @override
  String get detailsTabLabel => '明細';

  @override
  String get trendTabLabel => '趨勢';

  @override
  String get transactionListLink => '交易清單';

  @override
  String get overspent => '超支';

  @override
  String get remainingThisMonth => '本月剩餘';

  @override
  String get noIncomeRecordedThisMonth => '本月沒有收入紀錄';

  @override
  String percentOfIncomeSpent(String percent) {
    return '已花掉收入的 $percent%';
  }

  @override
  String get quickActions => '快速操作';

  @override
  String get goals => '目標';

  @override
  String get proPlan => '專業版方案';

  @override
  String get recentTransactions => '最近交易';

  @override
  String get viewAll => '查看全部';

  @override
  String get noTransactionsYet => '還沒有交易';

  @override
  String get topSpending => '支出排行';

  @override
  String get noExpensesThisMonth => '本月沒有支出紀錄';

  @override
  String get countedTowardTotal => '計入總額';

  @override
  String get notCountedTowardTotal => '不計入總額';

  @override
  String get done => '完成';

  @override
  String get edit => '編輯';

  @override
  String get grandTotal => '總計';

  @override
  String get grandTotalHelpText =>
      '計入總額的錢包加總後的餘額，不含您設為不計入的錢包。外幣錢包會分開顯示，因為 App 不會換算匯率。';

  @override
  String get addWallet => '新增錢包';

  @override
  String get linkService => '連結服務';

  @override
  String deleteWalletTitle(String name) {
    return '要刪除「$name」嗎？';
  }

  @override
  String get deleteWalletMessage => '這個錢包裡的所有交易會一併刪除，且無法復原。已轉到其他錢包的款項會保留。';

  @override
  String get delete => '刪除';

  @override
  String get addWalletTitle => '新增錢包';

  @override
  String get chooseWalletType => '選擇錢包類型';

  @override
  String get walletTypeCash => '現金';

  @override
  String get walletTypeCashSubtitle => '手邊的現金';

  @override
  String get walletTypeBank => '銀行';

  @override
  String get walletTypeBankSubtitle => '銀行帳戶、金融卡';

  @override
  String get walletTypeEWallet => '電子錢包';

  @override
  String get walletTypeEWalletSubtitle => 'Momo、ZaloPay...';

  @override
  String get walletTypeSavings => '儲蓄錢包';

  @override
  String get walletTypeSavingsSubtitle => '存下來的錢';

  @override
  String get later => '稍後';

  @override
  String get currencyLabel => '幣別';

  @override
  String get currencyListLoadError => '無法載入幣別清單。請檢查網路連線後再試一次。';

  @override
  String get linkedBank => '已連結銀行';

  @override
  String get notLinked => '未連結';

  @override
  String get noNoteYet => '還沒有備註';

  @override
  String get excludeFromTotal => '不計入總額';

  @override
  String get excludeFromTotalHelpText => '這個錢包不計入首頁顯示的總餘額';

  @override
  String get action => '操作';

  @override
  String get transferToAnotherWallet => '轉到其他錢包';

  @override
  String get deleteWallet => '刪除錢包';

  @override
  String get currencyVnd => '越南盾';

  @override
  String get currencyUsd => '美元';

  @override
  String get currencyEur => '歐元';

  @override
  String get couldNotLoadGoals => '無法載入目標';

  @override
  String get addGoal => '新增目標';

  @override
  String get noGoalsYet => '還沒有目標';

  @override
  String get goalExplanation => '目標就是設定了目標金額的儲蓄錢包。把錢存進去，進度就會自動增加，不需要其他操作。';

  @override
  String get createGoal => '建立目標';

  @override
  String get goalReached => '達成目標 🎉';

  @override
  String goalStillNeeds(String amount) {
    return '還差 $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '逾期 $days 天',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩下 $days 天',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return '每月需存 $amount';
  }

  @override
  String get goalStatusCompleted => '已完成';

  @override
  String get goalStatusOverdue => '已逾期';

  @override
  String get goalStatusInProgress => '進行中';

  @override
  String get editWallet => '編輯錢包';

  @override
  String addWalletTypeTitle(String type) {
    return '新增$type';
  }

  @override
  String get walletName => '錢包名稱';

  @override
  String get walletNameHint => '例如：現金';

  @override
  String get currentAmount => '目前金額';

  @override
  String get initialBalance => '初始餘額';

  @override
  String get chooseBank => '選擇銀行';

  @override
  String get goalTarget => '目標金額';

  @override
  String get endDate => '結束日期';

  @override
  String get noDeadlineSet => '未設定期限';

  @override
  String get excludeFromTotalHelpTextShort => '這個錢包不計入總餘額';

  @override
  String get save => '儲存';

  @override
  String get keypadDone => '完成';

  @override
  String get needAtLeastTwoWallets => '至少需要 2 個錢包才能轉帳。\n請先再建立一個錢包。';

  @override
  String get fromWallet => '轉出錢包';

  @override
  String get transferFromWalletTitle => '選擇轉出錢包';

  @override
  String get toWallet => '轉入錢包';

  @override
  String get transferToWalletTitle => '選擇轉入錢包';

  @override
  String get transferAmount => '轉帳金額';

  @override
  String get receivedAmount => '實收金額';

  @override
  String differentCurrencyWarning(String from, String to) {
    return '兩個錢包的幣別不同（$from → $to），因此必須輸入實際收到的金額。';
  }

  @override
  String get transferDate => '轉帳日期';

  @override
  String get afterTransfer => '轉帳後';

  @override
  String get balanceAdjustmentTitle => '調整餘額';

  @override
  String get currentBalanceLabel => '目前餘額';

  @override
  String get actualBalanceLabel => '實際餘額';

  @override
  String get chooseWalletToAdjustTitle => '選擇要調整的錢包';

  @override
  String get balanceAlreadyMatchesMessage => '餘額已相符，不需要調整。';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return '餘額將增加 $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return '餘額將減少 $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => '餘額已調整';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return '無法調整餘額：$message';
  }

  @override
  String get duplicate => '複製';

  @override
  String get deleteTransactionAction => '刪除交易';

  @override
  String get deleteTransferConfirmMessage => '要刪除這筆轉帳嗎？兩個錢包中的紀錄都會刪除。';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '要刪除「$title」嗎？錢包餘額會重新計算。';
  }

  @override
  String get editTransaction => '編輯交易';

  @override
  String get addTransaction => '新增交易';

  @override
  String get chooseAccount => '選擇帳戶';

  @override
  String get amount => '金額';

  @override
  String get category => '類別';

  @override
  String get allWallets => '所有錢包';

  @override
  String get selectedWalletFallback => '選取的錢包';

  @override
  String get searchTransactionsTooltip => '搜尋交易';

  @override
  String get searchByNameNoteCategoryHint => '依名稱、備註、類別搜尋';

  @override
  String get closeSearchTooltip => '關閉搜尋';

  @override
  String get optionsTooltip => '選項';

  @override
  String get fromDate => '開始日期';

  @override
  String get toDate => '結束日期';

  @override
  String get moneyIn => '流入';

  @override
  String get moneyOut => '流出';

  @override
  String get walletTransferRow => '錢包轉帳';

  @override
  String get transferMovedInsideTooltip =>
      '在您自己的錢包之間移動的錢。\n不屬於收入或支出，所以不計入上面兩行。';

  @override
  String get transferFromOtherWalletTooltip =>
      '從您的其他錢包轉入的錢。\n不屬於收入或支出，所以不計入上面兩行。';

  @override
  String get balanceAdjustmentRow => '餘額調整';

  @override
  String get balanceAdjustmentTooltip =>
      '為了與實際情況相符而修正的錢包餘額。\n不屬於收入或支出，所以不計入上面兩行。';

  @override
  String get viewByGroupMenuItem => '依群組檢視';

  @override
  String get bulkDeleteMenuItem => '刪除多筆交易';

  @override
  String get adjustBalanceMenuItem => '調整餘額';

  @override
  String get syncWalletMenuItem => '同步錢包';

  @override
  String get syncWalletSuccessLog => '已同步';

  @override
  String syncWalletFailedLog(String message) {
    return '同步失敗：$message';
  }

  @override
  String selectedCountLabel(int count) {
    return '已選取 $count 筆';
  }

  @override
  String get cancelSelectionTooltip => '取消選取';

  @override
  String get deleteSelectedAction => '刪除';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '要刪除 $_temp0嗎？';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      '錢包餘額會重新計算。選取的轉帳在另一個錢包中的對應紀錄也會一併刪除。';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return '$total 筆交易中有 $failed 筆刪除失敗：$message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '已刪除 $_temp0';
  }

  @override
  String get selectModeEnterTooltip => '選取多筆';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return '已載入的交易中沒有符合「$keyword」的項目';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '已載入的交易中有 $count 筆符合「$keyword」';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return '只計算 $currency 交易。$walletNames 錢包不會加進來。';
  }

  @override
  String balanceOfWallet(String name) {
    return '$name 餘額';
  }

  @override
  String get balanceLabel => '餘額';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個隱藏的錢包',
    );
    return '餘額（含 $_temp0）';
  }

  @override
  String get couldNotLoadTransactions => '無法載入交易';

  @override
  String noTransactionsInPeriod(String period) {
    return '「$period」中沒有交易';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return '沒有符合「$keyword」的交易';
  }

  @override
  String transferToWalletName(String name) {
    return '轉至 $name';
  }

  @override
  String transferFromWalletName(String name) {
    return '來自 $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return '已顯示全部 $count 筆交易';
  }

  @override
  String get noWalletsShort => '還沒有錢包';

  @override
  String get allWalletsSubtitle => '合併您自己所有錢包的交易';

  @override
  String get budgetTitle => '預算';

  @override
  String get previousMonth => '上個月';

  @override
  String get nextMonth => '下個月';

  @override
  String monthSlashYear(int month, int year) {
    return '$year 年 $month 月';
  }

  @override
  String get couldNotLoadBudgets => '無法載入預算';

  @override
  String get noBudgetsYet => '還沒有預算';

  @override
  String get createBudgetToTrackSpending => '建立預算來追蹤支出';

  @override
  String get createBudget => '建立預算';

  @override
  String get spentLabel => '已花費';

  @override
  String get overLimit => '超支';

  @override
  String get remaining => '剩餘';

  @override
  String get deleteBudgetTitle => '刪除預算';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return '要刪除「$name」的額度嗎？';
  }

  @override
  String get overallTotal => '整體總計';

  @override
  String get editBudget => '編輯預算';

  @override
  String get addBudget => '新增預算';

  @override
  String get lockedFieldsNote => '建立後無法變更類別和適用期間。如需變更，請刪除這筆預算後重新建立。';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return '$range 期間已經有整體預算。請直接編輯，不必另外建立。';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return '「$category」類別已經有與 $range 期間重疊的預算。';
  }

  @override
  String get budgetCalculationTitle => '預算的計算方式';

  @override
  String get budgetCalculationExplanation =>
      '已花費金額只計算該期間內、相同幣別錢包中的支出交易。提前記錄的下一期交易還不會計入。每個類別在每個期間只能有一筆預算，且期間不能重疊。';

  @override
  String get periodTypeLabel => '期間類型';

  @override
  String get choosePeriodType => '選擇期間類型';

  @override
  String get periodTypeDay => '日';

  @override
  String get periodTypeWeek => '週';

  @override
  String get periodTypeMonth => '月';

  @override
  String get periodTypeQuarter => '季';

  @override
  String get periodTypeYear => '年';

  @override
  String get periodTypeAll => '全部';

  @override
  String get periodTypeCustom => '自訂';

  @override
  String get timeRangeSheetTitle => '時間範圍';

  @override
  String get periodAppliedLabel => '適用期間';

  @override
  String get customStartDateLabel => '從';

  @override
  String get customEndDateLabel => '到';

  @override
  String get repeatBudgetLabel => '重複';

  @override
  String get repeatBudgetHelpText => '這一期結束後，會自動建立長度和額度相同的下一期。';

  @override
  String get editRecurringTransactionTitle => '編輯定期交易';

  @override
  String get recurringTransactionTitle => '定期交易';

  @override
  String get descriptionLabel => '說明';

  @override
  String get walletLabel => '錢包';

  @override
  String get loadingEllipsis => '載入中…';

  @override
  String get repeatLabel => '重複';

  @override
  String get startFrom => '開始日期';

  @override
  String get endLabel => '結束';

  @override
  String get noLimit => '無期限';

  @override
  String get dayOfMonthLabel => '每月日期';

  @override
  String followStartDate(int day) {
    return '與開始日期相同（$day）';
  }

  @override
  String dayNumber(int day) {
    return '$day 日';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' $day 日';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor，自動將 $amount（$category）記到錢包「$wallet」。';
  }

  @override
  String get couldNotLoadList => '無法載入清單';

  @override
  String get addRule => '新增規則';

  @override
  String get noRecurringTransactionsYet => '還沒有定期交易';

  @override
  String get recurringTransactionExplanation =>
      '為房租、薪水、訂閱等定期項目建立規則，時間一到 App 就會自動記錄交易。';

  @override
  String nextOccurrence(String date) {
    return '下次：$date';
  }

  @override
  String get paused => '已暫停';

  @override
  String get holdToDelete => '長按即可刪除';

  @override
  String get deleteRuleTitle => '刪除規則';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '要刪除「$description」嗎？已產生的交易會保留。';
  }

  @override
  String get editReminder => '編輯提醒';

  @override
  String get newReminder => '新提醒';

  @override
  String get whatToRemind => '提醒事項';

  @override
  String get whatToRemindHint => '例如：繳房租';

  @override
  String get reminderTypeLabel => '提醒類型';

  @override
  String get typeBill => '帳單';

  @override
  String get typeCustom => '自訂';

  @override
  String get reminderDateLabel => '提醒日期';

  @override
  String get reminderTimeLabel => '提醒時間';

  @override
  String get relatedBudgetLabel => '相關預算';

  @override
  String get relatedGoalLabel => '相關目標';

  @override
  String get notAttached => '未連結';

  @override
  String get reminderHintText => '到了提醒時間，手機就會顯示通知，離線時也一樣。';

  @override
  String get noBudgetsToAttach => '還沒有可連結的預算。';

  @override
  String get noGoalsToAttach => '還沒有可連結的目標。';

  @override
  String get reminderHintWeb => '網頁版無法傳送通知，請到「提醒」查看到期事項。使用手機 App 就能準時收到通知。';

  @override
  String get remindersTitle => '提醒';

  @override
  String get couldNotLoadReminders => '無法載入提醒';

  @override
  String sectionCount(String title, int count) {
    return '$title($count)';
  }

  @override
  String get toDoSection => '待辦';

  @override
  String get doneSection => '完成';

  @override
  String get addReminder => '新增提醒';

  @override
  String get noRemindersYet => '還沒有提醒';

  @override
  String get reminderListExplanation => '記下房租、欠款、檢視預算等到期事項，不再漏掉任何一件。';

  @override
  String get unmark => '取消標記';

  @override
  String get markDone => '標示為完成';

  @override
  String get holdToDeleteMultiline => '長按\n刪除';

  @override
  String dueNow(String time) {
    return '已到期 — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '逾期 $days 天',
    );
    return '$_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return '今天 $time';
  }

  @override
  String tomorrowAt(String time) {
    return '明天 $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩下 $days 天',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => '刪除提醒';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '要刪除「$title」嗎？';
  }

  @override
  String get upgradePlanPageTitle => '升級方案';

  @override
  String get upgradeAccountHeading => '升級帳號';

  @override
  String get inUse => '使用中';

  @override
  String expiresOn(String date) {
    return '$date 到期';
  }

  @override
  String get logoutDeviceTooltip => '登出這台裝置';

  @override
  String get logoutDeviceTitle => '要登出這台裝置嗎？';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName 會被登出，需要重新登入。\n\n您的資料不受影響：錢包、交易和預算仍保留在伺服器上。';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '已使用 $used/$max 台裝置';
  }

  @override
  String get deviceQuotaFullMessage => '已達上限。請先登出一台裝置，再新增其他裝置。';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max 個錢包',
    );
    return '免費方案最多可建立 $_temp0。需要 Premium 才能建立更多。';
  }

  @override
  String get freePlanCategoryLimit => '免費方案無法建立支出類別。您仍可使用內建類別。';

  @override
  String importNeedsPremiumCategory(String names) {
    return '免費方案無法建立支出類別。請為以下項目選擇內建類別：$names。';
  }

  @override
  String get deviceQuotaDependsOnPlan => '裝置數量上限依您的訂閱方案而定。';

  @override
  String get deviceCalculationTitle => '裝置如何計算';

  @override
  String get deviceCalculationExplanation =>
      '每台裝置只算一次，即使多次登入也一樣。登出後會立即釋出名額。重新安裝 App 會算成新裝置。';

  @override
  String get noDevicesRecordedYet => '還沒有裝置紀錄';

  @override
  String get pullToReloadHint => '下拉即可重新載入。如果還是空白，請重新登入看看。';

  @override
  String get currentDeviceBadge => '這台裝置';

  @override
  String lastActive(String label) {
    return '上次使用：$label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '已達 $maxDevices 台裝置',
    );
    return '$_temp0上限';
  }

  @override
  String get chooseDeviceToLogoutHint => '選擇要登出的裝置，接著這台裝置就會登入。';

  @override
  String get phoneNumberLabel => '電話號碼';

  @override
  String get phoneNumberHint => '例如：0912345678';

  @override
  String get dateOfBirthLabel => '生日';

  @override
  String get notSetYet => '未設定';

  @override
  String get addressLabel => '地址';

  @override
  String get addressHint => '例如：胡志明市第一郡 ABC 街 1 號';

  @override
  String get convertCurrencyTooltip => '從其他幣別換算';

  @override
  String get convertCurrencyTitle => '匯率換算';

  @override
  String get convertFromLabel => '從';

  @override
  String get convertAmountHint => '輸入金額';

  @override
  String get applyAction => '套用';

  @override
  String get checkRateAction => '查詢匯率';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return '按參考匯率從 $amount 換算。';
  }

  @override
  String get convertHelperNote => '只在輸入金額時提供參考，不會自動套用到餘額或總額。';

  @override
  String get insightWeekTitle => '本週與上週比較';

  @override
  String get insightMonthTitle => '本月與上個月比較';

  @override
  String get thisWeekLabel => '本週';

  @override
  String get lastWeekLabel => '上週';

  @override
  String get thisMonthLabel => '本月';

  @override
  String get noPreviousPeriodToCompare => '上一期還沒有資料';

  @override
  String get insightHelpText => '比較連續兩期的流入和流出，僅供參考，不會影響餘額或任何已儲存的總額。';

  @override
  String get settingsTitle => '設定';

  @override
  String get displaySection => '顯示';

  @override
  String get systemSection => '系統';

  @override
  String get databaseSection => '資料庫';

  @override
  String get firstDayOfWeekLabel => '每週第一天';

  @override
  String get weekdayMonday => '星期一';

  @override
  String get weekdaySunday => '星期日';

  @override
  String get moneyDisplayStyleLabel => '金額顯示方式';

  @override
  String get moneyAbbreviateLabel => '縮寫大額金額';

  @override
  String get moneyShowCurrencyUnitLabel => '顯示貨幣單位';

  @override
  String get moneyAlwaysShowDecimalsSection => '一律顯示小數';

  @override
  String get moneyDecimalSeparatorSection => '小數點符號';

  @override
  String get moneyNegativeStyleSection => '正負數顯示方式';

  @override
  String get moneyNegativeStyleDefault => '預設顏色';

  @override
  String get moneyNegativeStyleSign => '使用 +/- 符號';

  @override
  String get moneyNegativeStyleParentheses => '使用 ( ) 括號';

  @override
  String get dateFormatLabel => '日期格式';

  @override
  String get overviewDisplayModeLabel => '總覽顯示模式';

  @override
  String get chooseOverviewDisplayMode => '選擇顯示模式';

  @override
  String get overviewModeMoneyInOut => '流入/流出';

  @override
  String get overviewModeBalance => '期初/期末餘額';

  @override
  String get openingBalanceLabel => '期初餘額';

  @override
  String get closingBalanceLabel => '期末餘額';

  @override
  String get todayAllowance => '今天還能花';

  @override
  String get todayAllowanceOver => '已超出本月預算';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩下 $days 天',
    );
    return '依每月預算計算，$_temp0';
  }

  @override
  String get monthlyLimitTitle => '每月額度';

  @override
  String periodLimitTitle(String period) {
    return '$period額度';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩下 $days 天',
    );
    return '$_temp0，每天 $amount';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩下 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => '每月';

  @override
  String get budgetGroupOther => '其他期間';

  @override
  String budgetOverBy(String amount) {
    return '超支 $amount';
  }

  @override
  String budgetLeft(String amount) {
    return '剩餘 $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return '額度 $amount';
  }

  @override
  String get budgetProjected => '預估';

  @override
  String get noBudgetsForFilter => '沒有這種期間類型的預算';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return '$name預算剩餘 $left，記入後剩餘 $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return '$name預算剩餘 $left，記入後會超支 $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return '$name預算已超支 $over';
  }

  @override
  String get filterAll => '全部';

  @override
  String get filterExpense => '支出';

  @override
  String get filterIncome => '收入';

  @override
  String get filterDebt => '借貸';

  @override
  String get filterTransfer => '轉帳';

  @override
  String get noTransactionsOfType => '這段期間沒有此類型的交易';

  @override
  String get moneyDifference => '差額';

  @override
  String get otherCategory => '其他';

  @override
  String get accountGroupMoney => '我的錢';

  @override
  String get accountGroupSecurity => '安全性與設定';

  @override
  String get freePlanShort => '免費';

  @override
  String get yesterdayShort => '昨天';

  @override
  String get todayShort => '今天';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '系統';

  @override
  String get forgotPassword => '忘記密碼？';

  @override
  String get forgotPasswordTitle => '忘記密碼';

  @override
  String get forgotPasswordIntro => '輸入您註冊時使用的電子郵件，我們會寄送設定新密碼的連結給您。';

  @override
  String get sendResetLink => '傳送連結';

  @override
  String get backToLogin => '返回登入';

  @override
  String get resendResetLink => '沒收到嗎？再寄一次';

  @override
  String get resetLinkSentTitle => '請查看收件匣';

  @override
  String resetLinkSentMessage(String email) {
    return '如果 $email 已註冊，重設連結會在幾分鐘內送達。也請檢查垃圾郵件匣。';
  }

  @override
  String get deleteAccount => '刪除帳號';

  @override
  String get deleteForever => '永久刪除';

  @override
  String get deleteAccountWarningTitle => '此操作無法復原';

  @override
  String get deleteAccountWarning =>
      '您的所有錢包、交易、預算、目標、提醒和目前方案都會從伺服器和這台裝置刪除。如果想保留一份，請先匯出 CSV。';

  @override
  String get deleteAccountPasswordHint => '輸入密碼以確認';

  @override
  String get deleteAccountGoogleHint => '用 Google 註冊，沒有密碼？';

  @override
  String get confirmWithGoogle => '使用 Google 確認';

  @override
  String get deleteAccountConfirmTitle => '要刪除這個帳號嗎？';

  @override
  String get deleteAccountConfirmMessage => '所有資料會立即移除，且無法復原。';

  @override
  String get newCategory => '新類別';

  @override
  String get parentCategoryLabel => '上層類別';

  @override
  String get noParentCategory => '無';

  @override
  String get futureTransactionHint => '已預定：到了這個日期餘額才會變動。';

  @override
  String budgetIncludesChildren(String names) {
    return '包含子類別的支出：$names';
  }

  @override
  String get addCategory => '新增類別';

  @override
  String get editCategory => '編輯類別';

  @override
  String get categoryNameHint => '類別名稱';

  @override
  String get categoryGroupLabel => '群組';

  @override
  String get chooseCategoryGroup => '選擇群組';

  @override
  String get chooseIcon => '選擇圖示';

  @override
  String get iconGroupFamily => '家庭';

  @override
  String get iconGroupMoney => '金錢';

  @override
  String get iconLabel => '圖示';

  @override
  String get myCategoriesSection => '我的';

  @override
  String get systemCategoriesSection => '內建';

  @override
  String get noCustomCategories => '您還沒有建立任何類別。點一下即可新增。';

  @override
  String get categoryHidden => '已隱藏';

  @override
  String get hideCategory => '隱藏';

  @override
  String get showCategory => '重新顯示';

  @override
  String deleteCategoryTitle(String name) {
    return '要刪除類別「$name」嗎？';
  }

  @override
  String get deleteCategoryMessage => '您的交易和預算不受影響。使用中的類別只能隱藏，無法刪除。';

  @override
  String get accountGroupInfo => '資訊';

  @override
  String get contactUs => '聯絡我們';

  @override
  String get registerAgreement => '建立帳戶即表示你同意《[使用條款]》和《[隱私權政策]》。';

  @override
  String get termsOfUse => '使用條款';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get openSourceLicenses => '開放原始碼授權';

  @override
  String get aboutDescription => '追蹤您的支出、錢包、預算和儲蓄目標。';

  @override
  String get faqCurrencyQ => '為什麼我的 USD 錢包沒有加進總額？';

  @override
  String get faqCurrencyA => '每種幣別分開計算，從不換算。匯率每天都在變，合併後的總額並不是真正的餘額。';

  @override
  String get faqFutureQ => '未來的交易會算進預算嗎？';

  @override
  String get faqFutureA => '還不會。提前記錄的交易要到當天才會算作已花費。';

  @override
  String get faqAllowanceQ => '「今天還能花」是怎麼算的？';

  @override
  String get faqAllowanceA => '用每月預算剩餘的金額除以剩下的天數（含今天）。如果沒有每月預算，這張卡片會隱藏。';

  @override
  String get faqOfflineQ => '離線時可以使用 App 嗎？';

  @override
  String get faqOfflineA => '錢包、交易和預算可以，恢復連線後就會自動上傳。類別、提醒和定期交易則需要網路連線。';

  @override
  String get faqCategoryQ => '為什麼無法刪除類別？';

  @override
  String get faqCategoryA => '已有交易、預算或定期交易使用的類別只能隱藏。隱藏後選擇時不會再出現，但歷史紀錄會完整保留。';

  @override
  String get faqDeviceQ => '換手機會遺失資料嗎？';

  @override
  String get faqDeviceA => '不會。用同一個帳號登入，資料就會自動下載。請先在舊手機上連線開啟 App，把離線時記錄的內容傳上去。';

  @override
  String get comingSoon => '即將推出';

  @override
  String get plansComingSoonMessage => '這些方案還在準備中，目前無法購買。免費版的所有功能照常使用。';

  @override
  String get transactionTypeLabel => '交易類型';

  @override
  String get categoryTypeLabel => '類別類型';

  @override
  String get clearFilter => '清除篩選';

  @override
  String get shareWallet => '共用錢包';

  @override
  String get inviteByEmail => '以電子郵件邀請';

  @override
  String get shareWalletExplanation =>
      '您邀請的人接受後才能看到錢包。他們可以看到錢包裡的所有交易，以及您建立的類別名稱。只有您能編輯或刪除錢包，以及邀請其他人。';

  @override
  String get shareWaiting => '等待接受';

  @override
  String get permissionView => '僅供檢視';

  @override
  String get permissionWrite => '可新增交易';

  @override
  String get permissionViewDescription => '可以查看餘額和交易，但不能變更。';

  @override
  String get permissionWriteDescription => '可以新增交易，並編輯或刪除自己新增的交易。';

  @override
  String get removeMember => '從錢包移除';

  @override
  String get cancelInvitation => '取消邀請';

  @override
  String get shareEmptyTitle => '這個錢包還沒有共用';

  @override
  String get shareEmptyHint => '用電子郵件邀請別人，一起記錄這個錢包。';

  @override
  String get inviteEmailHint => '受邀者的電子郵件';

  @override
  String get inviteExplanation =>
      '對方會收到一封信，用這個電子郵件登入後也會在 App 中看到邀請。如果還沒有帳號，用這個電子郵件註冊後就會看到。';

  @override
  String get sendInvitation => '傳送邀請';

  @override
  String get walletInvitations => '錢包邀請';

  @override
  String get noInvitationsTitle => '沒有邀請';

  @override
  String get noInvitationsHint => '有人邀請您共用錢包時，會顯示在這裡。';

  @override
  String get declineInvitation => '拒絕';

  @override
  String get acceptInvitation => '接受';

  @override
  String get sharedWithMe => '與您共用';

  @override
  String get walletOwnerLabel => '擁有者';

  @override
  String get yourPermissionLabel => '您的權限';

  @override
  String get leaveWallet => '離開這個錢包';

  @override
  String get readOnlyTransactionNote => '您只能檢視這筆交易。';

  @override
  String changePermissionTo(String permission) {
    return '改為$permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name 將無法再看到這個錢包。對方新增的交易會保留。';
  }

  @override
  String cancelInvitationMessage(String email) {
    return '寄給 $email 的邀請將會失效。';
  }

  @override
  String invitedBy(String name, String email) {
    return '由 $name（$email）邀請';
  }

  @override
  String invitationCount(int count) {
    return '$count 個待處理';
  }

  @override
  String get walletEventsShared => '共用錢包的人也會看到與該錢包關聯的活動。';

  @override
  String walletOfOwner(String name) {
    return '擁有者：$name';
  }

  @override
  String recordedBy(String name) {
    return '由 $name';
  }

  @override
  String get recordedByMe => '由您新增';

  @override
  String get recorder => '新增者';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return '您將無法再看到「$wallet」。您新增的交易會留在 $owner 的錢包裡。';
  }

  @override
  String get verifyEmail => '驗證電子郵件';

  @override
  String get emailNotVerified => '未驗證';

  @override
  String get wrongEmailGoBack => '電子郵件打錯了？返回修改';

  @override
  String get verifyEmailReason => '錢包邀請會透過電子郵件寄送，所以 App 需要確認這個信箱是您的。';

  @override
  String get verifyEmailToSeeInvitations => '驗證電子郵件以查看邀請';

  @override
  String verificationCodeSent(String email) {
    return '我們已將 6 位數驗證碼寄到 $email，15 分鐘內有效。也請檢查垃圾郵件匣。';
  }

  @override
  String get resendCode => '重新傳送驗證碼';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds 秒後可重新傳送';
  }

  @override
  String get confirmCode => '驗證';

  @override
  String get appLock => 'App 鎖定';

  @override
  String get appLockWithPin => '使用 PIN 碼鎖定';

  @override
  String get appLockOn => '已開啟';

  @override
  String get appLockOff => '已關閉';

  @override
  String get appLockExplain => '重新開啟 App，或離開 30 秒以上時，App 就會鎖定。登出會關閉鎖定功能。';

  @override
  String get unlockWithBiometrics => '使用指紋或臉部解鎖';

  @override
  String get biometricReason => '請確認是您本人，以開啟 App';

  @override
  String get changePin => '變更 PIN 碼';

  @override
  String get createPin => '建立 PIN 碼';

  @override
  String get createPinHint => '選擇只有您知道的數字';

  @override
  String get repeatPin => '再次輸入 PIN 碼';

  @override
  String get repeatPinHint => '請再輸入一次相同的數字';

  @override
  String get useFourDigitPin => '使用 4 位數 PIN 碼';

  @override
  String get useSixDigitPin => '使用 6 位數 PIN 碼';

  @override
  String get enterPin => '輸入 PIN 碼';

  @override
  String get enterCurrentPin => '輸入目前的 PIN 碼';

  @override
  String get wrongPin => 'PIN 碼錯誤';

  @override
  String get pinMismatch => '兩次輸入的 PIN 碼不一致，請重新開始。';

  @override
  String get pinTooEasy => '這組 PIN 碼太容易被猜到，請換一組。';

  @override
  String get pinErase => '刪除一位數字';

  @override
  String get forgotPin => '忘記 PIN 碼';

  @override
  String get forgotPinExplain => '您將會登出。重新登入後即可進入並設定新的 PIN 碼。這台裝置上的資料會保留。';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds 秒',
    );
    return '錯誤次數過多。請在 $_temp0後再試一次。';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '已輸入 $count/$total 位數字';
  }

  @override
  String get debtBook => '借貸簿';

  @override
  String get addDebt => '新增借貸';

  @override
  String get debtOwedToMe => '別人欠我';

  @override
  String get debtIOwe => '我欠別人';

  @override
  String get debtSettled => '已結清';

  @override
  String get debtTheyOweMe => '還欠我';

  @override
  String get debtIOweThem => '我還欠';

  @override
  String get debtCollect => '記錄收款';

  @override
  String get debtRepay => '記錄還款';

  @override
  String get debtSetReminder => '設定提醒';

  @override
  String get debtPerson => '借款人/出借人';

  @override
  String get debtPersonHint => '輸入姓名';

  @override
  String debtSamePerson(String name) {
    return '使用借貸簿中已有的名字：$name';
  }

  @override
  String get debtRename => '重新命名或合併';

  @override
  String debtMergeWith(String target) {
    return '與$target合併';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return '將$source重新命名為$target？';
  }

  @override
  String debtRenameNote(String source) {
    return '$source名下的所有借款和還款都會使用新名字。';
  }

  @override
  String debtMergeNote(String source, String target) {
    return '$source名下的所有借款和還款都會移至$target。此操作無法復原，請僅在確認是同一個人時合併。';
  }

  @override
  String get debtDueDate => '到期日';

  @override
  String get debtNoDueDate => '無到期日';

  @override
  String get debtClearDueDate => '清除到期日';

  @override
  String get debtDueToday => '今天到期';

  @override
  String get debtUnnamed => '未填姓名';

  @override
  String get debtUnnamedHint => '填寫姓名即可計入借貸簿';

  @override
  String get debtNotCountedYet => '日期未到，尚未計入';

  @override
  String get debtPersonEmpty => '這裡沒有未結清的款項。';

  @override
  String get debtBookEmpty => '還沒有借貸。記錄借出或借入時填上姓名，App 就會追蹤剩餘金額。';

  @override
  String get debtBookExplain =>
      '餘額是依有填姓名的借貸交易計算。對方或您還了部分款項時，請用相同姓名記錄收款或還款。利息請另外記為收入或支出。';

  @override
  String debtDueOn(String date) {
    return '$date 到期';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '逾期 $days 天',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆借貸未填姓名',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return '向 $name 收款：$amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return '還款給 $name：$amount';
  }

  @override
  String get quickEntry => '快速記帳';

  @override
  String get quickEntryHint => '例如 咖啡 90';

  @override
  String get quickEntryExamples =>
      '輸入一行包含金額的文字，App 會自動選擇類別：\n• 昨天午餐120元\n• 計程車 250 週一\n• 借給小明200元';

  @override
  String get quickEntryNoAmount => '還沒有金額';

  @override
  String get quickEntryEditMore => '編輯更多';

  @override
  String get quickEntryDate => '日期';

  @override
  String get importFile => '從 CSV/Excel 匯入';

  @override
  String get importIntro => '從其他 App 或試算表匯入交易。';

  @override
  String get importHelp =>
      '含有日期欄和金額欄的 .xlsx 或 .csv 檔案。如果有類別、錢包和備註欄，也會一併使用。\n\n匯入前您可以檢查所有內容，匯入後也能立即復原。';

  @override
  String get importChooseFile => '選擇檔案';

  @override
  String get importOtherFile => '選擇其他檔案';

  @override
  String get importNeedWallet => '匯入前請至少建立一個錢包。';

  @override
  String get importColumns => '檔案中的欄位';

  @override
  String get importColumnsMissing => '請告訴 App 哪些欄位是日期和金額。';

  @override
  String get importColumnNone => '無';

  @override
  String get importFieldDate => '日期';

  @override
  String get importFieldAmount => '金額';

  @override
  String get importFieldMoneyIn => '流入';

  @override
  String get importFieldMoneyOut => '流出';

  @override
  String get importFieldType => '類型（收入/支出）';

  @override
  String get importFieldCategory => '類別';

  @override
  String get importFieldWallet => '錢包';

  @override
  String get importFieldCurrency => '幣別';

  @override
  String get importFieldNote => '備註';

  @override
  String get importFieldPerson => '借款人/出借人';

  @override
  String get importFieldDueDate => '到期日';

  @override
  String get importWallets => '匯入到錢包';

  @override
  String get importWalletUnnamed => '所有交易';

  @override
  String get importCategories => 'App 中還沒有的類別';

  @override
  String get importCategoryUnnamed => '未填類別';

  @override
  String get importSimilarNames => '相似的名字';

  @override
  String get importSimilarNamesHelp => '如果是同一個人，請開啟，以免借貸簿將其分成兩人。';

  @override
  String importRecordAs(String name, String target) {
    return '將$name記為$target';
  }

  @override
  String get importKeepBalance => '維持錢包餘額';

  @override
  String get importKeepBalanceHelp =>
      '如果錢包餘額已經正確，請開啟：App 會在第一筆交易前加上一筆調整。如果是新的空錢包，請關閉。';

  @override
  String get importBalanceAfter => '匯入後餘額';

  @override
  String get importSample => '預覽';

  @override
  String get importNothing => '沒有新的交易可匯入。';

  @override
  String get importTransfersNote => '轉帳會儲存為餘額調整，不算收入或支出。';

  @override
  String get importUndo => '復原';

  @override
  String get importUndone => '已復原。新建立的類別會保留。';

  @override
  String get importFinish => '完成';

  @override
  String get importNoGroup => '類別群組尚未載入。請連上網路後再試一次。';

  @override
  String importCategoryNew(String name) {
    return '建立「$name」';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 列',
    );
    return '$_temp0無法匯入';
  }

  @override
  String importIssueLine(int line, String reason) {
    return '第 $line 列：$reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '已略過帳本中已有的 $_temp0。';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '匯入 $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '已匯入 $_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '$_temp0，$from 到 $to';
  }

  @override
  String get events => '活動';

  @override
  String get eventAdd => '新增活動';

  @override
  String get eventNew => '新活動';

  @override
  String get eventEdit => '編輯活動';

  @override
  String get eventEmpty => '還沒有活動';

  @override
  String get eventExplanation => '把旅行、婚禮等同一個場合的收入和支出歸在一起，看看總共花了多少。';

  @override
  String get eventRunning => '進行中';

  @override
  String get eventFinished => '已結束';

  @override
  String get eventLoadFailed => '無法載入活動';

  @override
  String get eventName => '活動名稱';

  @override
  String get eventNameHint => '例如：峴港之旅';

  @override
  String get eventStart => '開始日期';

  @override
  String get eventEnd => '結束日期';

  @override
  String get eventNoEnd => '未設定';

  @override
  String get eventWallet => '錢包';

  @override
  String get eventAllWallets => '我的所有錢包';

  @override
  String get eventEndBeforeStart => '結束日期不能早於開始日期。';

  @override
  String eventFromDate(String date) {
    return '來自 $date';
  }

  @override
  String get eventSpent => '已花費';

  @override
  String get eventReceived => '已收入';

  @override
  String get eventNothingYet => '沒有交易';

  @override
  String get eventNoTransactions => '還沒有交易。新增交易時在更多詳細資料中選擇這個活動，或開啟旅行模式自動選擇。';

  @override
  String get eventNone => '無活動';

  @override
  String get eventChoose => '選擇活動';

  @override
  String get eventDeleteTitle => '刪除活動';

  @override
  String eventDeleteMessage(String name) {
    return '要刪除「$name」嗎？其中的交易會留在帳本裡。';
  }

  @override
  String get travelMode => '旅行模式';

  @override
  String get travelModeHelp => '新交易會自動歸入這個活動。活動結束時會自動關閉。';

  @override
  String get travelModeOn => '已開啟';

  @override
  String get moreDetails => '更多詳細資料';

  @override
  String get excludeFromReport => '不計入報表';

  @override
  String get excludeFromReportHelp => '仍會改變錢包餘額，但不計入收入、支出、預算或報表。';

  @override
  String get excludedIncomeRow => '未計入報表的收入';

  @override
  String get excludedExpenseRow => '未計入報表的支出';

  @override
  String get transferFee => '轉帳手續費';

  @override
  String get transferFeeAdd => '新增手續費';

  @override
  String get transferFeeHelp => '手續費會在轉出錢包中記為一筆獨立的支出。';

  @override
  String get transferFeeCategory => '手續費類別';

  @override
  String get transferFeeNote => '轉帳手續費';

  @override
  String suggestedCategory(String name) {
    return '建議：$name';
  }

  @override
  String get walletTypeCredit => '信用卡';

  @override
  String get walletTypeCreditSubtitle => '追蹤額度、欠款和繳款日';

  @override
  String get creditLimit => '信用額度';

  @override
  String get creditOwed => '欠款金額';

  @override
  String get creditOwedAtStart => '初始欠款';

  @override
  String get creditOwedHelp => '請輸入最近一期帳單的金額。每筆刷卡支出都會增加欠款；把錢轉進卡片就是還款。';

  @override
  String get creditAvailable => '可用額度';

  @override
  String get statementDay => '結帳日';

  @override
  String get paymentDueDay => '繳款日';

  @override
  String dayOfEveryMonth(int day) {
    return '每月 $day 日';
  }

  @override
  String get dayOfMonthNote => '沒有這一天的月份，會以當月最後一天為準。';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天後',
      one: '明天',
      zero: '今天',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天後到期',
      one: '明天到期',
      zero: '今天到期',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return '您欠款 $amount';
  }

  @override
  String get nextDueDate => '下次繳款日';

  @override
  String get payCredit => '繳清卡費';

  @override
  String get archived => '已封存';

  @override
  String get archiveWallet => '封存錢包';

  @override
  String get unarchiveWallet => '重新使用這個錢包';

  @override
  String archiveWalletTitle(String name) {
    return '要封存錢包「$name」嗎？';
  }

  @override
  String get archiveWalletMessage =>
      '這個錢包不會再出現在選擇清單中，也不再計入總餘額。過去的交易會留在帳本和報表裡。\n\n這個錢包的定期交易會關閉。如果重新使用這個錢包，您需要自行重新開啟。';

  @override
  String get archivedWalletNote => '這個錢包已封存，無法新增交易。';

  @override
  String get walletEditHint => '拖曳左側的把手即可重新排序。關閉開關可將錢包排除在總額之外。';

  @override
  String get walletCategories => '錢包類別';

  @override
  String get walletCategoriesAll => '使用所有類別';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個類別',
    );
    return '已關閉 $_temp0';
  }

  @override
  String get walletCategoriesHelp => '關閉的類別在新增交易到這個錢包時不會再顯示。過去的交易和報表不變。';

  @override
  String get turnAllOn => '全部開啟';

  @override
  String get turnAllOff => '全部關閉';

  @override
  String get categoryWallets => '使用此類別的錢包';

  @override
  String get categoryWalletsHelp => '在某個錢包關閉後，新增交易到該錢包時就不會再顯示這個類別。過去的交易和報表不變。';

  @override
  String get mergeCategory => '合併到其他類別';

  @override
  String get mergeAction => '合併';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '要將「$source」合併到「$target」嗎？';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '$_temp0會移到「$target」。';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個子類別',
    );
    return '$_temp0會移到「$target」。';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆預算',
    );
    return '$_temp0會移到「$target」。';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆預算',
    );
    return '$_temp0會被移除，因為「$target」在該期間已經有預算。';
  }

  @override
  String mergeFinalNote(String source) {
    return '類別「$source」會被刪除。此操作無法復原。';
  }

  @override
  String get noMergeTarget => '沒有相同類型的類別可以合併。';

  @override
  String get sortCategories => '排序';

  @override
  String get sortByName => '依名稱';

  @override
  String get sortByFrequency => '最常使用';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 筆交易',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => '當日結束餘額';

  @override
  String get viewMode => '檢視方式';

  @override
  String get viewByTransaction => '依交易';

  @override
  String get viewByCategory => '依類別';

  @override
  String get viewCalendar => '行事曆';

  @override
  String get calendarTitle => '交易行事曆';

  @override
  String get calendarDayEmpty => '這一天沒有交易。';

  @override
  String calendarCurrencyNote(String currency) {
    return '日期格只顯示 $currency。點一下日期即可查看所有交易。';
  }

  @override
  String get advancedSearch => '進階搜尋';

  @override
  String get searchResults => '搜尋結果';

  @override
  String get searchResetFilters => '重設';

  @override
  String get allCategoriesOption => '所有類別';

  @override
  String get amountFrom => '最低金額';

  @override
  String get amountTo => '最高金額';

  @override
  String get anyDate => '不限';

  @override
  String get amountRangeInvalid => '最低金額不能超過最高金額。';

  @override
  String get searchNothingFound => '沒有符合的交易。請減少條件再試試。';

  @override
  String get searchTotalsNote => '流入和流出不含轉帳、餘額調整，以及未計入報表的交易。';

  @override
  String get duplicateTitle => '複製交易';

  @override
  String get duplicateNotCopied => '不會複製照片和到期日。';

  @override
  String get duplicateEditFirst => '儲存前先編輯';

  @override
  String get duplicateDone => '已複製交易';

  @override
  String duplicateDoneOn(String date) {
    return '新交易的日期為 $date。';
  }

  @override
  String get viewAction => '檢視';

  @override
  String get previousDay => '前一天';

  @override
  String get nextDay => '後一天';

  @override
  String get photos => '照片';

  @override
  String photosHelp(int max) {
    return '收據、發票等，最多 $max 張照片。';
  }

  @override
  String get addPhoto => '新增照片';

  @override
  String get removePhoto => '移除照片';

  @override
  String get takePhoto => '拍照';

  @override
  String get chooseFromLibrary => '從相簿選擇';

  @override
  String get photoOpenFailed => '無法開啟相機或相簿。請在裝置設定中檢查 App 的權限。';

  @override
  String photoUnsupported(int size) {
    return '無法使用這張照片。請選擇小於 $size MB 的 JPG、PNG 或 WebP。';
  }

  @override
  String get photoLoadFailed => '照片未載入';

  @override
  String photoCounter(int index, int total) {
    return '照片 $index/$total';
  }

  @override
  String get budgetScopeTitle => '預算範圍';

  @override
  String get budgetScopeTotalHelp => '該期間的所有支出';

  @override
  String get budgetScopeCategoriesHelp => '一個或多個類別共用一個額度';

  @override
  String get remainingCategories => '其餘類別';

  @override
  String get budgetScopeRemainingHelp => '同一期間沒有專屬預算的類別的支出';

  @override
  String doneWithCount(int count) {
    return '完成（$count）';
  }

  @override
  String includedInParent(String parent) {
    return '已包含在「$parent」中';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return '$range 已經有預算「$name」。請編輯該預算，或選擇其他類別或期間。';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names 和其他 $count 個';
  }

  @override
  String get finishedBudgets => '已結束的預算';

  @override
  String get noFinishedBudgets => '還沒有已結束的預算。預算期間結束後會顯示在這裡。';

  @override
  String get firstDayOfMonthLabel => '每月第一天';

  @override
  String get firstDayOfMonthHelp =>
      '選擇您的發薪日，「本月」就會從那天算到下個月同一天的前一天。適用於這台裝置上的總覽、交易、報表和新預算。現有預算的期間不變。';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前 $count 個月的平均',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => '上個月';

  @override
  String get byMemberTitle => '依成員';

  @override
  String get byMemberMe => '您';

  @override
  String get bills => '帳單';

  @override
  String get billAdd => '新增帳單';

  @override
  String get billEdit => '編輯帳單';

  @override
  String get billEmpty => '還沒有帳單';

  @override
  String get billExplanation => '電費、水費、網路費、學費等。帳單到期時會提醒您，點一下「繳費」後才會記錄。';

  @override
  String get billOverdue => '已逾期';

  @override
  String get billDueSoon => '7 天內到期';

  @override
  String get billLater => '即將到期';

  @override
  String get billFinished => '已結束';

  @override
  String get billPay => '繳費';

  @override
  String get billSkip => '略過這一期';

  @override
  String billSkipTitle(String date) {
    return '要略過 $date 這一期嗎？';
  }

  @override
  String get billSkipMessage => '帳單會移到下一期，不會記錄支出。';

  @override
  String get billFinish => '結束帳單';

  @override
  String get billResume => '恢復帳單';

  @override
  String get billDeleteTitle => '要刪除帳單嗎？';

  @override
  String billDeleteMessage(String name) {
    return '要刪除「$name」嗎？已記錄的繳費會留在交易中。';
  }

  @override
  String billDueOn(String date, String when) {
    return '$date 到期，$when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '逾期 $days 天',
    );
    return '$_temp0';
  }

  @override
  String billLastPaid(String date) {
    return '最近完成的一期：$date';
  }

  @override
  String get billFirstDue => '首次到期日';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 張帳單',
    );
    return '$_temp0待繳';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor，提醒您從「$wallet」支付 $amount（$category）。每次繳費時都可以更改金額。';
  }

  @override
  String billActionFailed(String message) {
    return '操作未成功：$message';
  }

  @override
  String get exportFile => '匯出為 CSV/Excel';

  @override
  String get exportTitle => '匯出交易';

  @override
  String get exportRange => '時間範圍';

  @override
  String get exportAllTime => '所有時間';

  @override
  String get exportLastMonth => '上個月';

  @override
  String get exportThisYear => '今年';

  @override
  String get exportCustomRange => '自訂';

  @override
  String get exportType => '交易類型';

  @override
  String get exportAllTypes => '全部';

  @override
  String get exportFormat => '格式';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 筆交易',
    );
    return '將匯出 $_temp0。';
  }

  @override
  String get exportNothing => '沒有符合所選條件的交易。';

  @override
  String get exportTypeNote => '只有選擇「全部」時才會包含轉帳和餘額調整。';

  @override
  String get exportOfflineNote => '您目前離線，檔案只會包含這台裝置上已有的資料。';

  @override
  String get exportAction => '匯出';

  @override
  String exportFailed(String message) {
    return '無法匯出：$message';
  }

  @override
  String get widgetAdd => '新增交易';

  @override
  String get agree => '同意';

  @override
  String get send => '傳送';

  @override
  String get skip => '略過';

  @override
  String get viewPlans => '查看方案';

  @override
  String get aiUnavailable => '無法使用此功能。請檢查網路連線，稍後再試。';

  @override
  String get aiNeedsPremium => '收據掃描和 AI 助理需要 Premium 方案。';

  @override
  String get aiConsentTitle => '傳送資料給 AI 服務';

  @override
  String get aiConsentBody =>
      '為了使用此功能，App 會將您掃描的收據照片、您的問題，以及帳本中的相關資料（金額、類別、備註、錢包名稱、與您有借貸往來的人的姓名）傳送給由 Anthropic 在美國營運的 Claude AI 服務。\n\nApp 伺服器不會儲存對話內容。Anthropic 可能會保留資料最多 30 天。\n\n您隨時可以在「設定」中關閉。';

  @override
  String get aiConsentSetting => '傳送資料給 AI';

  @override
  String get aiConsentOn => '已允許';

  @override
  String get aiConsentOff => '未允許';

  @override
  String get aiConsentRevoke => '在您再次同意之前，收據掃描和助理將停止運作。';

  @override
  String get turnOff => '關閉';

  @override
  String get scanReceipt => '掃描收據';

  @override
  String get readingReceipt => '正在讀取收據…';

  @override
  String get receiptNoAmount => '無法辨識收據上的金額，請自行輸入。';

  @override
  String receiptCurrencyMismatch(String currency) {
    return '收據金額為 $currency，但您沒有 $currency 錢包。原始金額已寫在備註中，請輸入換算後的金額。';
  }

  @override
  String get assistant => 'AI 助理';

  @override
  String get assistantIntro => '用日常用語詢問您的支出狀況。助理只會讀取帳本，不會新增或變更任何內容。';

  @override
  String get assistantSampleTop => '我這個月花最多錢在什麼地方？';

  @override
  String get assistantSampleCompare => '我在哪些地方花得比上個月多？';

  @override
  String get assistantSampleBudget => '哪些預算快用完了？';

  @override
  String get assistantHint => '輸入問題';

  @override
  String get assistantThinking => '正在查看您的帳本…';

  @override
  String get assistantDisclaimer => 'AI 可能會出錯，重要數字請再次確認。';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個問題',
    );
    return '今天還能問 $_temp0。';
  }

  @override
  String get bankInbox => '銀行交易';

  @override
  String bankItemsWaiting(int count) {
    return '$count 筆銀行交易待確認';
  }

  @override
  String get bankInboxEmpty => '沒有待確認的項目。銀行通知有款項進出時，會顯示在這裡讓您確認。';

  @override
  String get bankRecord => '記錄';

  @override
  String get bankMaybeRecorded => '帳本中這一天已經有相同的金額。';

  @override
  String get bankNeedsVndWallet => '您需要一個尚未連結的 VND 錢包。';

  @override
  String get bankReadTitle => '讀取銀行通知';

  @override
  String get bankReadSubtitle => '在這台裝置上處理';

  @override
  String get bankReadDisclosure =>
      'App 會讀取銀行和電子錢包 App 的通知，找出款項進出，即使 App 已關閉也會進行。\n\n通知只會留在這台裝置上，絕不會傳送到伺服器。App 不會保留含有 OTP 驗證碼的通知，也會忽略其他 App。\n\n在下一個畫面中，請在 Android 清單裡開啟這個 App。';

  @override
  String get bankReadOffTitle => '停止讀取通知';

  @override
  String get bankReadOffBody => '來自通知且尚未記錄的項目會被刪除。已記錄的交易會保留。';

  @override
  String get bankLinks => '銀行連結';

  @override
  String get bankLinksSubtitle => '透過 SePay 接收交易';

  @override
  String get bankLinkIntro =>
      'SePay 是追蹤餘額變動的服務。您在那裡開立帳號並連結銀行。這個 App 絕不會要求或看到您的銀行密碼。';

  @override
  String get bankLinkAdd => '連結錢包';

  @override
  String get bankLinkPickWallet => '銀行帳戶對應的錢包';

  @override
  String get bankLinkWaiting => '還沒有收到交易';

  @override
  String bankLinkLast(String date) {
    return '上次收到：$date';
  }

  @override
  String get bankLinkNewKey => '新金鑰';

  @override
  String get bankLinkNewKeyConfirm => '舊金鑰會失效。請將新金鑰貼到 SePay，才能繼續接收交易。';

  @override
  String get bankLinkRemove => '取消連結';

  @override
  String get bankLinkRemoveConfirm => '這個錢包中尚未記錄的項目會被移除。已記錄的交易會保留。';

  @override
  String get bankLinkStep1 => '在 sepay.vn 建立帳號並新增您的銀行帳戶。';

  @override
  String get bankLinkStep2 => '開啟 WebHooks，新增 webhook，並同時選擇款項流入和流出。';

  @override
  String get bankLinkStep3 => '將下方的網址貼為要呼叫的 URL。';

  @override
  String get bankLinkStep4 => '選擇 API Key 驗證方式，並貼上下方的金鑰。';

  @override
  String get bankLinkUrl => 'Webhook 網址';

  @override
  String get bankLinkKey => '金鑰';

  @override
  String get bankLinkKeyOnce => '金鑰只會顯示一次。任何擁有金鑰的人都能傳送假項目到您的待確認清單，請妥善保管。';

  @override
  String get bankNeedsWallet => '您需要一個 VND 錢包才能記錄這筆。';

  @override
  String get errorUnexpected => '發生錯誤，請再試一次。';

  @override
  String get errorTimeout => '伺服器回應逾時。請檢查網路連線後再試一次。';

  @override
  String get errorOffline => '無法連上伺服器。請檢查網路連線後再試一次。';

  @override
  String get errorCancelled => '要求已取消。';

  @override
  String get errorInsecure => '與伺服器的連線不安全。';

  @override
  String get errorDeviceLimit => '您已達到方案的裝置數量上限。';

  @override
  String get errorBadRequest => '部分資訊無效。';

  @override
  String get errorSessionExpired => '登入已過期，請重新登入。';

  @override
  String get errorForbidden => '您沒有執行此操作的權限。';

  @override
  String get errorNotFound => '找不到任何內容。';

  @override
  String get errorConflict => '這個項目已經存在。';

  @override
  String get errorServer => '伺服器發生問題，請稍後再試。';

  @override
  String get typeDebt => '借貸';

  @override
  String get typeTransferOut => '轉出';

  @override
  String get typeTransferIn => '轉入';

  @override
  String get transferInTitle => '收到轉帳';

  @override
  String transferTo(String wallet) {
    return '轉至 $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return '來自 $wallet';
  }

  @override
  String get periodFuture => '即將到期';

  @override
  String get periodThisQuarter => '本季';

  @override
  String get periodLastQuarter => '上一季';

  @override
  String get periodLastYear => '去年';

  @override
  String get modeDay => '依日';

  @override
  String get modeWeek => '依週';

  @override
  String get modeMonth => '依月';

  @override
  String get modeQuarter => '依季';

  @override
  String get modeYear => '依年';

  @override
  String get modeCustom => '自訂範圍';

  @override
  String get periodAll => '所有時間';

  @override
  String get freqDaily => '每天';

  @override
  String get freqWeekly => '每週';

  @override
  String get freqBiweekly => '每兩週';

  @override
  String get freqMonthly => '每月';

  @override
  String get freqQuarterly => '每季';

  @override
  String get freqYearly => '每年';

  @override
  String get reminderTypeGoal => '目標';

  @override
  String get unknownDevice => '未命名的裝置';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個月前',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => '銀行帳戶';

  @override
  String get walletTypeSavingsLabel => '儲蓄';

  @override
  String get allWalletsScope => '所有錢包';

  @override
  String get transactionsLoadFailed => '無法載入交易';

  @override
  String get notificationChannel => '通知';

  @override
  String get notificationsTitle => '通知';

  @override
  String get noNotificationsYet => '還沒有通知';

  @override
  String get notificationsExplanation => '提醒、帳單、預算和共用錢包的變動會顯示在這裡。';

  @override
  String get couldNotLoadNotifications => '無法載入通知';

  @override
  String get unreadLabel => '未讀';

  @override
  String get csvType => '類型';

  @override
  String get csvCurrency => '幣別';

  @override
  String get importBadDate => '無法辨識日期';

  @override
  String get importBadAmount => '無法辨識金額';

  @override
  String get importZeroAmount => '金額為 0';

  @override
  String get importAmountTooLarge => '金額過大';

  @override
  String get importEmptyFile => '檔案是空的。';

  @override
  String get importFileTooLarge => '檔案太大（最大 10 MB）。請分割成較小的檔案。';

  @override
  String get importNoData => '檔案中沒有資料。';

  @override
  String get importBadEncoding => '無法讀取此檔案中的文字。請重新儲存為 .xlsx 或「CSV UTF-8」。';

  @override
  String get importOldExcel =>
      '無法讀取舊版 Excel 檔案（.xls）和受密碼保護的檔案。請在 Excel 中開啟，並另存為 .xlsx 或 .csv。';

  @override
  String get importBadExcel => '無法讀取此 Excel 檔案。請在 Excel 中開啟並重新儲存。';

  @override
  String get importExcelTooLarge => 'Excel 檔案太大。請分割成較小的檔案。';

  @override
  String get importExcelNoData => 'Excel 檔案中沒有資料。';

  @override
  String importColumn(int number) {
    return '第 $number 欄';
  }

  @override
  String get uncategorized => '未分類';

  @override
  String get importBalanceNote => '匯入檔案的餘額校正';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from 無法匯入 $to 錢包';
  }

  @override
  String get categoryInUse => '這個類別正在使用中，無法刪除。您可以改為隱藏。';

  @override
  String get categoryPendingSync => '這個類別中有些交易尚未上傳。請檢查網路連線後再試一次。';

  @override
  String get googleNotConfigured => '網頁版尚未設定 Google 登入。';

  @override
  String get googleNoToken => 'Google 未能確認您的身分，請再試一次。';

  @override
  String get reminderNotFound => '找不到提醒。';

  @override
  String get recurringNeedsWallet => '請為定期交易選擇錢包。';

  @override
  String get recurringNotFound => '找不到定期交易。';

  @override
  String get walletNotFound => '這個錢包不在這台裝置上。';

  @override
  String get budgetNotFound => '這筆預算不在這台裝置上。';

  @override
  String get perkWallets => '錢包';

  @override
  String get perkDevices => '裝置';

  @override
  String get perkCategories => '建立自己的支出類別';

  @override
  String get perkAi => '收據掃描和 AI 助理';

  @override
  String get upgradeToPremium => '升級到 Premium';

  @override
  String get premiumPlan => 'Premium 方案';

  @override
  String get purchaseFailed => '無法完成購買。如果您尚未被扣款，請再試一次。';

  @override
  String get purchasePending => 'Google Play 正在等待您付款。付款完成後，方案就會啟用。';

  @override
  String get purchaseNotConfirmed => '無法連線到伺服器。如果您已付款，恢復連線後方案就會啟用。';

  @override
  String get noPurchaseToRestore => '找不到以此 Google 帳號購買的方案。';

  @override
  String get subscribePlan => '訂閱';

  @override
  String pricePerMonth(String price) {
    return '每月 $price';
  }

  @override
  String pricePerYear(String price) {
    return '每年 $price';
  }

  @override
  String get planAutoRenews =>
      '方案會透過 Google Play 自動續訂，直到您取消為止。您可以隨時在 Google Play 取消。';

  @override
  String get restorePurchase => '恢復購買';

  @override
  String get manageInGooglePlay => '在 Google Play 管理方案';

  @override
  String get changePlan => '更換方案';

  @override
  String get changePlanNote =>
      'Google Play 會立即收取新方案的費用，並加上目前方案的剩餘時間。目前方案將不再續訂。';

  @override
  String get planOnOtherGoogleAccount =>
      '你目前的方案不在這個 Google 帳戶中。請切換至購買時使用的 Google 帳戶，然後再試一次。';

  @override
  String get deleteAccountKeepsPlan =>
      '刪除帳號不會取消您在 Google Play 的方案。請先在那裡取消，以免再次扣款。';
}
