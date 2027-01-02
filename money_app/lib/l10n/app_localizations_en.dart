// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginCreateAccount => 'Create a new account';

  @override
  String get loginSubtitleLogin => 'Sign in to manage your finances';

  @override
  String get loginSubtitleRegister => 'Sign up to get started';

  @override
  String get fullName => 'Full name';

  @override
  String get pleaseEnterFullName => 'Please enter your full name';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get password => 'Password';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get login => 'Log in';

  @override
  String get createAccount => 'Create account';

  @override
  String get or => 'Or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get noAccountYetRegister => 'Don\'t have an account? Sign up';

  @override
  String get alreadyHaveAccountLogin => 'Already have an account? Log in';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get chooseWallet => 'Choose wallet';

  @override
  String get noWalletsYetCreateOne => 'No wallets yet. Create one first!';

  @override
  String get note => 'Note';

  @override
  String get enterNote => 'Enter a note';

  @override
  String get chooseCategory => 'Choose category';

  @override
  String get tabExpense => 'Expense';

  @override
  String get tabIncome => 'Income';

  @override
  String get tabDebt => 'Debt';

  @override
  String get otherGroup => 'Other';

  @override
  String get noCategoriesForThisType => 'No categories for this type yet';

  @override
  String noCategoriesMatching(String keyword) {
    return 'No categories match \"$keyword\"';
  }

  @override
  String get search => 'Search';

  @override
  String get account => 'Account';

  @override
  String get reload => 'Reload';

  @override
  String get manageAccount => 'Manage account';

  @override
  String get savingsGoals => 'Savings goals';

  @override
  String get reminders => 'Reminders';

  @override
  String get loggedInDevices => 'Logged-in devices';

  @override
  String get changePassword => 'Change password';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get support => 'Support';

  @override
  String get aboutUs => 'About';

  @override
  String get logout => 'Log out';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get defaultUserName => 'User';

  @override
  String get freeAccountUpgrade => 'Free account';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · until $until';
  }

  @override
  String get myWallets => 'My wallets';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets',
      one: '$count wallet',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Account information';

  @override
  String fullNameValue(String name) {
    return 'Full name: $name';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get close => 'Close';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPasswordMinLength => 'New password (at least 6 characters)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'After changing, you can choose to log out other devices that are signed in.';

  @override
  String get logoutAllDevicesTitle => 'Log out other devices?';

  @override
  String get logoutAllDevicesQuestion =>
      'Do you want to log out of all other devices that are currently signed in?';

  @override
  String get keepAllDevicesLoggedIn => 'No, keep them';

  @override
  String get logoutAllDevicesConfirm => 'Log out all';

  @override
  String get cancel => 'Cancel';

  @override
  String get change => 'Change';

  @override
  String get logoutConfirmMessage => 'Log out of this device?';

  @override
  String get registerTitle => 'Sign up';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get navOverview => 'Overview';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudget => 'Budget';

  @override
  String get navTransactionSingular => 'Transaction';

  @override
  String get transfer => 'Transfer';

  @override
  String get recurringShort => 'Recurring';

  @override
  String get addNew => 'Add new';

  @override
  String get couldNotLoadOverview => 'Couldn\'t load overview data';

  @override
  String get retry => 'Retry';

  @override
  String get totalBalance => 'Total balance';

  @override
  String totalBalanceExcluding(int count) {
    return 'Total balance (excluding $count hidden wallets)';
  }

  @override
  String get totalBalanceHelpText =>
      'This is the total balance of all your wallets.';

  @override
  String viewAllCount(int count) {
    return 'View all ($count)';
  }

  @override
  String get noWalletsYet => 'No wallets yet';

  @override
  String get notEnoughDataThisMonth => 'Not enough data to analyze this month';

  @override
  String get totalExpense => 'Total expense';

  @override
  String totalSpentValue(String amount) {
    return 'Total spent: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Month $month/$year';
  }

  @override
  String get average => 'Average';

  @override
  String perDayValue(String amount) {
    return '$amount/day';
  }

  @override
  String get viewDetails => 'View details';

  @override
  String get noPreviousMonthToCompare => 'no previous month to compare';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% vs last month';
  }

  @override
  String get spendingInsight => 'This month\'s insights';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get nextPeriod => 'Next period';

  @override
  String get choosePeriod => 'Choose period';

  @override
  String get spendingInsightHelpText =>
      'The category you spend the most on this month, your average daily spend, and a comparison with last month.';

  @override
  String get reportThisMonth => 'This month\'s report';

  @override
  String reportForMonth(int month, int year) {
    return 'Report for $month/$year';
  }

  @override
  String get viewReport => 'View report';

  @override
  String get totalSpentLabel => 'Total spent';

  @override
  String get totalIncome => 'Total income';

  @override
  String get reportPageTitle => 'Report';

  @override
  String get netIncomeLabel => 'Net income';

  @override
  String get viewDetailsAction => 'View details';

  @override
  String get netIncomeDetailTitle => 'Net income details';

  @override
  String get expenseDetailTitle => 'Expense details';

  @override
  String get incomeDetailTitle => 'Income details';

  @override
  String reportExcludedNote(int count) {
    return 'Balance leaves out $count wallet(s) excluded from the total. Income and expenses still cover every wallet.';
  }

  @override
  String get incomeShortLabel => 'Income';

  @override
  String get expenseShortLabel => 'Expense';

  @override
  String get reportByGroupLabel => 'Report by group';

  @override
  String get viewGroupReportAction => 'View report by group';

  @override
  String get debtLabel => 'Debt';

  @override
  String get lendLabel => 'Lending';

  @override
  String get otherShortLabel => 'Other';

  @override
  String get chooseWalletScopeTitle => 'Choose scope';

  @override
  String get reportHelpMessage =>
      'Figures come from transactions recorded on this device, for the period and wallet scope selected above. Borrowed money counts as Income, and repayments/lending count as Expense, since both change the wallet\'s real balance.';

  @override
  String get noDataForPeriod => 'No transactions recorded for this period';

  @override
  String get chooseGroupLabel => 'Choose group';

  @override
  String get chooseGroupToViewReport => 'Choose a group to see its report';

  @override
  String get dailyAverageLabel => 'Daily average';

  @override
  String get compareToThreeMonthsAvgLabel => 'Compare to the 3-month average';

  @override
  String get showAction => 'Show';

  @override
  String get hideAction => 'Hide';

  @override
  String get detailsTabLabel => 'Details';

  @override
  String get trendTabLabel => 'Trend';

  @override
  String get transactionListLink => 'Transaction list';

  @override
  String get overspent => 'Overspent';

  @override
  String get remainingThisMonth => 'Remaining this month';

  @override
  String get noIncomeRecordedThisMonth => 'No income recorded this month';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Spent $percent% of income';
  }

  @override
  String get quickActions => 'Quick actions';

  @override
  String get goals => 'Goals';

  @override
  String get proPlan => 'Pro plan';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get viewAll => 'View all';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get topSpending => 'Top spending';

  @override
  String get noExpensesThisMonth => 'No expenses recorded this month';

  @override
  String get countedTowardTotal => 'Counted toward total';

  @override
  String get notCountedTowardTotal => 'Not counted toward total';

  @override
  String get done => 'Done';

  @override
  String get edit => 'Edit';

  @override
  String get grandTotal => 'Grand total';

  @override
  String get grandTotalHelpText =>
      'The total balance of wallets counted toward the total, excluding wallets you\'ve marked as excluded. Foreign-currency wallets show separately since the app doesn\'t convert exchange rates.';

  @override
  String get addWallet => 'Add wallet';

  @override
  String get linkService => 'Link a service';

  @override
  String deleteWalletTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteWalletMessage =>
      'All transactions in this wallet are deleted with it and cannot be restored. Transfers already sent to other wallets stay there.';

  @override
  String get delete => 'Delete';

  @override
  String get addWalletTitle => 'Add wallet';

  @override
  String get chooseWalletType => 'Choose wallet type';

  @override
  String get walletTypeCash => 'Cash';

  @override
  String get walletTypeCashSubtitle => 'Cash on hand';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeBankSubtitle => 'Bank account, ATM card';

  @override
  String get walletTypeEWallet => 'E-wallet';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Savings wallet';

  @override
  String get walletTypeSavingsSubtitle => 'Savings money';

  @override
  String get later => 'Later';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get currencyListLoadError =>
      'Couldn\'t load the currency list. Check your connection and try again.';

  @override
  String get linkedBank => 'Linked bank';

  @override
  String get notLinked => 'Not linked';

  @override
  String get noNoteYet => 'No note yet';

  @override
  String get excludeFromTotal => 'Exclude from total';

  @override
  String get excludeFromTotalHelpText =>
      'Exclude this wallet from the total balance shown on the home screen';

  @override
  String get action => 'Action';

  @override
  String get transferToAnotherWallet => 'Transfer to another wallet';

  @override
  String get deleteWallet => 'Delete wallet';

  @override
  String get currencyVnd => 'Vietnamese Dong';

  @override
  String get currencyUsd => 'US Dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Couldn\'t load goals';

  @override
  String get addGoal => 'Add goal';

  @override
  String get noGoalsYet => 'No goals yet';

  @override
  String get goalExplanation =>
      'A goal is a savings wallet with a target amount set — putting money into it makes the goal progress automatically, no separate action needed.';

  @override
  String get createGoal => 'Create goal';

  @override
  String get goalReached => 'Goal reached 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'needs $amount more';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 overdue';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 left';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'needs $amount/month';
  }

  @override
  String get goalStatusCompleted => 'Completed';

  @override
  String get goalStatusOverdue => 'Overdue';

  @override
  String get goalStatusInProgress => 'In progress';

  @override
  String get editWallet => 'Edit wallet';

  @override
  String addWalletTypeTitle(String type) {
    return 'Add $type';
  }

  @override
  String get walletName => 'Wallet name';

  @override
  String get walletNameHint => 'e.g. Cash';

  @override
  String get currentAmount => 'Current amount';

  @override
  String get initialBalance => 'Initial balance';

  @override
  String get chooseBank => 'Choose a bank';

  @override
  String get goalTarget => 'Target';

  @override
  String get endDate => 'End date';

  @override
  String get noDeadlineSet => 'No deadline set';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Exclude this wallet from the total balance';

  @override
  String get save => 'Save';

  @override
  String get keypadDone => 'DONE';

  @override
  String get needAtLeastTwoWallets =>
      'You need at least 2 wallets to transfer money.\nCreate another wallet first.';

  @override
  String get fromWallet => 'From wallet';

  @override
  String get transferFromWalletTitle => 'Transfer from wallet';

  @override
  String get toWallet => 'To wallet';

  @override
  String get transferToWalletTitle => 'Transfer to wallet';

  @override
  String get transferAmount => 'Amount to transfer';

  @override
  String get receivedAmount => 'Amount received';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'The two wallets use different currencies ($from → $to), so you must enter the actual amount received.';
  }

  @override
  String get transferDate => 'Transfer date';

  @override
  String get afterTransfer => 'After transfer';

  @override
  String get balanceAdjustmentTitle => 'Adjust balance';

  @override
  String get currentBalanceLabel => 'Current balance';

  @override
  String get actualBalanceLabel => 'Actual balance';

  @override
  String get chooseWalletToAdjustTitle => 'Choose a wallet to adjust';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Balance already matches, no adjustment needed.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Balance will increase by $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Balance will decrease by $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Balance adjusted';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Could not adjust balance: $message';
  }

  @override
  String get duplicate => 'Duplicate';

  @override
  String get deleteTransactionAction => 'Delete transaction';

  @override
  String get deleteTransferConfirmMessage =>
      'Delete this transfer? Both sides in both wallets will be deleted.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Delete \"$title\"? The wallet balance will be recalculated.';
  }

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get chooseAccount => 'Choose account';

  @override
  String get amount => 'Amount';

  @override
  String get category => 'Category';

  @override
  String get allWallets => 'All wallets';

  @override
  String get selectedWalletFallback => 'Selected wallet';

  @override
  String get searchTransactionsTooltip => 'Search transactions';

  @override
  String get searchByNameNoteCategoryHint => 'Search by name, note, category';

  @override
  String get closeSearchTooltip => 'Close search';

  @override
  String get optionsTooltip => 'Options';

  @override
  String get fromDate => 'From date';

  @override
  String get toDate => 'To date';

  @override
  String get moneyIn => 'Money in';

  @override
  String get moneyOut => 'Money out';

  @override
  String get walletTransferRow => 'Wallet transfer';

  @override
  String get transferMovedInsideTooltip =>
      'Money moved between your own wallets.\nNot income or expense, so it\'s not counted in the two rows above.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Money transferred in from another of your wallets.\nNot income or expense, so it\'s not counted in the two rows above.';

  @override
  String get balanceAdjustmentRow => 'Balance adjustment';

  @override
  String get balanceAdjustmentTooltip =>
      'The wallet balance was patched to match reality.\nNot income or expense, so it\'s not counted in the two rows above.';

  @override
  String get viewByGroupMenuItem => 'View by group';

  @override
  String get bulkDeleteMenuItem => 'Delete multiple transactions';

  @override
  String get adjustBalanceMenuItem => 'Adjust balance';

  @override
  String get syncWalletMenuItem => 'Sync wallet';

  @override
  String get syncWalletSuccessLog => 'Synced';

  @override
  String syncWalletFailedLog(String message) {
    return 'Sync failed: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count selected';
  }

  @override
  String get cancelSelectionTooltip => 'Cancel selection';

  @override
  String get deleteSelectedAction => 'Delete';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return 'Delete $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Wallet balances will be recalculated. Any selected transfer will also delete its matching leg in the other wallet.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Failed to delete $failed/$total transactions: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return 'Deleted $_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Select multiple';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'No loaded transactions match \"$keyword\"';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '$count loaded transactions match \"$keyword\"';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Only counting transactions in $currency. Wallets in $walletNames aren\'t added here.';
  }

  @override
  String balanceOfWallet(String name) {
    return '$name balance';
  }

  @override
  String get balanceLabel => 'Balance';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hidden wallets',
      one: '1 hidden wallet',
    );
    return 'Balance (including $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Couldn\'t load transactions';

  @override
  String noTransactionsInPeriod(String period) {
    return 'No transactions in \"$period\"';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'No transactions match \"$keyword\"';
  }

  @override
  String transferToWalletName(String name) {
    return 'To $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'From $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'All $count transactions shown';
  }

  @override
  String get noWalletsShort => 'No wallets yet';

  @override
  String get allWalletsSubtitle =>
      'Combine transactions from all your own wallets';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String monthSlashYear(int month, int year) {
    return 'Month $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Couldn\'t load budgets';

  @override
  String get noBudgetsYet => 'No budgets yet';

  @override
  String get createBudgetToTrackSpending =>
      'Create a budget to track your spending';

  @override
  String get createBudget => 'Create budget';

  @override
  String get spentLabel => 'Spent';

  @override
  String get overLimit => 'Over';

  @override
  String get remaining => 'Remaining';

  @override
  String get deleteBudgetTitle => 'Delete budget';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Delete limit \"$name\"?';
  }

  @override
  String get overallTotal => 'Overall total';

  @override
  String get editBudget => 'Edit budget';

  @override
  String get addBudget => 'Add budget';

  @override
  String get lockedFieldsNote =>
      'Category and applied period can\'t be changed after creation. To change them, delete this budget and create a new one.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'An overall budget already covers the $range period. Edit that one instead of creating a new one.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'A budget for the $category category already overlaps the $range period.';
  }

  @override
  String get budgetCalculationTitle => 'How the budget is calculated';

  @override
  String get budgetCalculationExplanation =>
      'Spent amount only counts expense transactions within the exact period and in wallets of the same currency. Transactions recorded ahead for the next period aren\'t counted yet. Each category can only have one budget per period, and periods can\'t overlap.';

  @override
  String get periodTypeLabel => 'Period type';

  @override
  String get choosePeriodType => 'Choose period type';

  @override
  String get periodTypeDay => 'Day';

  @override
  String get periodTypeWeek => 'Week';

  @override
  String get periodTypeMonth => 'Month';

  @override
  String get periodTypeQuarter => 'Quarter';

  @override
  String get periodTypeYear => 'Year';

  @override
  String get periodTypeAll => 'All';

  @override
  String get periodTypeCustom => 'Custom';

  @override
  String get timeRangeSheetTitle => 'Time range';

  @override
  String get periodAppliedLabel => 'Period applied';

  @override
  String get customStartDateLabel => 'From';

  @override
  String get customEndDateLabel => 'To';

  @override
  String get repeatBudgetLabel => 'Repeat';

  @override
  String get repeatBudgetHelpText =>
      'When this period ends, the next one is created automatically with the same length and limit.';

  @override
  String get editRecurringTransactionTitle => 'Edit recurring transaction';

  @override
  String get recurringTransactionTitle => 'Recurring transaction';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get walletLabel => 'Wallet';

  @override
  String get loadingEllipsis => 'Loading...';

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get startFrom => 'Starts on';

  @override
  String get endLabel => 'Ends';

  @override
  String get noLimit => 'No limit';

  @override
  String get dayOfMonthLabel => 'Day of month';

  @override
  String followStartDate(int day) {
    return 'Same as start date ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Day $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' on day $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, automatically records $amount ($category) into wallet $wallet.';
  }

  @override
  String get couldNotLoadList => 'Couldn\'t load the list';

  @override
  String get addRule => 'Add rule';

  @override
  String get noRecurringTransactionsYet => 'No recurring transactions yet';

  @override
  String get recurringTransactionExplanation =>
      'Create rules for recurring items like rent, salary, or subscriptions — the app will record the transaction automatically when it\'s due.';

  @override
  String nextOccurrence(String date) {
    return 'Next: $date';
  }

  @override
  String get paused => 'Paused';

  @override
  String get holdToDelete => 'Hold to delete';

  @override
  String get deleteRuleTitle => 'Delete rule';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Delete \"$description\"? Transactions already generated are kept.';
  }

  @override
  String get editReminder => 'Edit reminder';

  @override
  String get newReminder => 'New reminder';

  @override
  String get whatToRemind => 'What to remind';

  @override
  String get whatToRemindHint => 'E.g. Pay rent';

  @override
  String get reminderTypeLabel => 'Reminder type';

  @override
  String get typeBill => 'Bill';

  @override
  String get typeCustom => 'Custom';

  @override
  String get reminderDateLabel => 'Reminder date';

  @override
  String get reminderTimeLabel => 'Reminder time';

  @override
  String get relatedBudgetLabel => 'Related budget';

  @override
  String get relatedGoalLabel => 'Related goal';

  @override
  String get notAttached => 'Not attached';

  @override
  String get reminderHintText =>
      'Your phone will show a notification at the reminder time, even when you\'re offline.';

  @override
  String get noBudgetsToAttach => 'No budgets to attach yet.';

  @override
  String get noGoalsToAttach => 'No goals to attach yet.';

  @override
  String get reminderHintWeb =>
      'The web version can\'t send notifications, so check Reminders to see what\'s due. Use the phone app to be notified on time.';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get couldNotLoadReminders => 'Couldn\'t load reminders';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'To do';

  @override
  String get doneSection => 'Done';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get noRemindersYet => 'No reminders yet';

  @override
  String get reminderListExplanation =>
      'Track things that are due, like rent, debts, or reviewing your budget, so nothing slips by.';

  @override
  String get unmark => 'Unmark';

  @override
  String get markDone => 'Mark as done';

  @override
  String get holdToDeleteMultiline => 'Hold to\ndelete';

  @override
  String dueNow(String time) {
    return 'Due now — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 overdue — $time';
  }

  @override
  String todayAt(String time) {
    return 'Today $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Tomorrow $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 left — $time';
  }

  @override
  String get deleteReminderTitle => 'Delete reminder';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get upgradePlanPageTitle => 'Upgrade plan';

  @override
  String get upgradeAccountHeading => 'Upgrade account';

  @override
  String get inUse => 'In use';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get logoutDeviceTooltip => 'Log out this device';

  @override
  String get logoutDeviceTitle => 'Log out this device?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName will be logged out and will need to sign in again.\n\nYour data isn\'t affected: wallets, transactions, and budgets remain on the server.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Using $used/$max devices';
  }

  @override
  String get deviceQuotaFullMessage =>
      'You\'ve reached the limit. Log out a device before adding a new one.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max wallets',
      one: '1 wallet',
    );
    return 'The free plan allows up to $_temp0. You need Premium to create more.';
  }

  @override
  String get freePlanCategoryLimit =>
      'The free plan cannot create expense categories. You can still use the built-in ones.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'The free plan cannot create expense categories. Choose a built-in category for: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'The maximum number of devices depends on your subscription plan.';

  @override
  String get deviceCalculationTitle => 'How devices are counted';

  @override
  String get deviceCalculationExplanation =>
      'Each device is counted once, even if you log in on it multiple times. Logging out frees up the slot immediately. Reinstalling the app counts as a new device.';

  @override
  String get noDevicesRecordedYet => 'No devices recorded yet';

  @override
  String get pullToReloadHint =>
      'Pull down to reload. If it\'s still empty, try logging in again.';

  @override
  String get currentDeviceBadge => 'This device';

  @override
  String lastActive(String label) {
    return 'Active: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices devices',
      one: '1 device',
    );
    return '$_temp0 reached';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Choose a device to log out, then this device will be signed in.';

  @override
  String get phoneNumberLabel => 'Phone number';

  @override
  String get phoneNumberHint => 'E.g. 0912345678';

  @override
  String get dateOfBirthLabel => 'Date of birth';

  @override
  String get notSetYet => 'Not set';

  @override
  String get addressLabel => 'Address';

  @override
  String get addressHint => 'E.g. 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Convert from another currency';

  @override
  String get convertCurrencyTitle => 'Convert exchange rate';

  @override
  String get convertFromLabel => 'From';

  @override
  String get convertAmountHint => 'Enter an amount';

  @override
  String get applyAction => 'Apply';

  @override
  String get checkRateAction => 'Check rate';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Converted from $amount at a reference rate.';
  }

  @override
  String get convertHelperNote =>
      'Only a suggestion while entering the amount — it isn\'t applied automatically to balances or totals.';

  @override
  String get insightWeekTitle => 'This week vs last week';

  @override
  String get insightMonthTitle => 'This month vs last month';

  @override
  String get thisWeekLabel => 'This week';

  @override
  String get lastWeekLabel => 'Last week';

  @override
  String get thisMonthLabel => 'This month';

  @override
  String get noPreviousPeriodToCompare => 'No data yet for the previous period';

  @override
  String get insightHelpText =>
      'Compares money in and money out between two consecutive periods — for reference only, it doesn\'t affect balances or any saved totals.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get displaySection => 'Display';

  @override
  String get systemSection => 'System';

  @override
  String get databaseSection => 'Database';

  @override
  String get firstDayOfWeekLabel => 'First day of week';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get moneyDisplayStyleLabel => 'Amount display style';

  @override
  String get moneyAbbreviateLabel => 'Abbreviate large amounts';

  @override
  String get moneyShowCurrencyUnitLabel => 'Show currency unit';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Always show decimals';

  @override
  String get moneyDecimalSeparatorSection => 'Decimal separator';

  @override
  String get moneyNegativeStyleSection => 'Positive/negative number style';

  @override
  String get moneyNegativeStyleDefault => 'Default color';

  @override
  String get moneyNegativeStyleSign => 'Use +/- sign';

  @override
  String get moneyNegativeStyleParentheses => 'Use ( ) parentheses';

  @override
  String get dateFormatLabel => 'Date format';

  @override
  String get overviewDisplayModeLabel => 'Overview display mode';

  @override
  String get chooseOverviewDisplayMode => 'Choose display mode';

  @override
  String get overviewModeMoneyInOut => 'Money in/Money out';

  @override
  String get overviewModeBalance => 'Opening/Closing balance';

  @override
  String get openingBalanceLabel => 'Opening balance';

  @override
  String get closingBalanceLabel => 'Closing balance';

  @override
  String get todayAllowance => 'Left to spend today';

  @override
  String get todayAllowanceOver => 'Over this month\'s budget';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Based on monthly budgets, $_temp0 left';
  }

  @override
  String get monthlyLimitTitle => 'Monthly limits';

  @override
  String periodLimitTitle(String period) {
    return '$period limits';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 left, $amount a day';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 left';
  }

  @override
  String get budgetGroupMonthly => 'Monthly';

  @override
  String get budgetGroupOther => 'Other periods';

  @override
  String budgetOverBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limit $amount';
  }

  @override
  String get budgetProjected => 'Projected';

  @override
  String get noBudgetsForFilter => 'No budgets of this period type';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return '$name budget has $left left, $after after this';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return '$name budget has $left left, this goes over by $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return '$name budget is already over by $over';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterExpense => 'Expense';

  @override
  String get filterIncome => 'Income';

  @override
  String get filterDebt => 'Debt';

  @override
  String get filterTransfer => 'Transfer';

  @override
  String get noTransactionsOfType =>
      'No transactions of this type in this period';

  @override
  String get moneyDifference => 'Difference';

  @override
  String get otherCategory => 'Other';

  @override
  String get accountGroupMoney => 'My money';

  @override
  String get accountGroupSecurity => 'Security and settings';

  @override
  String get freePlanShort => 'Free';

  @override
  String get yesterdayShort => 'Yesterday';

  @override
  String get todayShort => 'Today';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordIntro =>
      'Enter the email you signed up with. We\'ll send you a link to set a new password.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get resendResetLink => 'Didn\'t get it? Send again';

  @override
  String get resetLinkSentTitle => 'Check your inbox';

  @override
  String resetLinkSentMessage(String email) {
    return 'If $email is registered, a reset link will arrive in a few minutes. Check your spam folder too.';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleteAccountWarningTitle => 'This can\'t be undone';

  @override
  String get deleteAccountWarning =>
      'All your wallets, transactions, budgets, goals, reminders and your current plan will be deleted from the server and this device. Export a CSV first if you want to keep a copy.';

  @override
  String get deleteAccountPasswordHint => 'Enter your password to confirm';

  @override
  String get deleteAccountGoogleHint =>
      'Signed up with Google and have no password?';

  @override
  String get confirmWithGoogle => 'Confirm with Google';

  @override
  String get deleteAccountConfirmTitle => 'Delete this account?';

  @override
  String get deleteAccountConfirmMessage =>
      'All data is removed immediately and can\'t be recovered.';

  @override
  String get newCategory => 'New category';

  @override
  String get parentCategoryLabel => 'Parent category';

  @override
  String get noParentCategory => 'None';

  @override
  String get futureTransactionHint =>
      'Scheduled: the balance changes only on this date.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Includes spending in subcategories: $names';
  }

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryNameHint => 'Category name';

  @override
  String get categoryGroupLabel => 'Group';

  @override
  String get chooseCategoryGroup => 'Choose a group';

  @override
  String get chooseIcon => 'Choose an icon';

  @override
  String get iconGroupFamily => 'Family';

  @override
  String get iconGroupMoney => 'Money';

  @override
  String get iconLabel => 'Icon';

  @override
  String get myCategoriesSection => 'Yours';

  @override
  String get systemCategoriesSection => 'Built-in';

  @override
  String get noCustomCategories =>
      'You haven\'t created any categories. Tap to add one.';

  @override
  String get categoryHidden => 'Hidden';

  @override
  String get hideCategory => 'Hide';

  @override
  String get showCategory => 'Show again';

  @override
  String deleteCategoryTitle(String name) {
    return 'Delete category $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Your transactions and budgets aren\'t affected. A category that\'s in use can only be hidden, not deleted.';

  @override
  String get accountGroupInfo => 'Information';

  @override
  String get contactUs => 'Contact us';

  @override
  String get registerAgreement =>
      'By creating an account, you agree to the [Terms of use] and the [Privacy policy].';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get aboutDescription =>
      'Track your spending, wallets, budgets and savings goals.';

  @override
  String get faqCurrencyQ => 'Why isn\'t my USD wallet added to the total?';

  @override
  String get faqCurrencyA =>
      'Each currency is counted separately and never converted. Rates change daily, so a combined total wouldn\'t be a real balance.';

  @override
  String get faqFutureQ => 'Do future transactions count against my budget?';

  @override
  String get faqFutureA =>
      'Not yet. A transaction you log ahead of time only counts as spent once its date arrives.';

  @override
  String get faqAllowanceQ => 'How is \"left to spend today\" calculated?';

  @override
  String get faqAllowanceA =>
      'It\'s what\'s left of your monthly budget divided by the days remaining, including today. The card is hidden if you have no monthly budget.';

  @override
  String get faqOfflineQ => 'Can I use the app offline?';

  @override
  String get faqOfflineA =>
      'Yes for wallets, transactions and budgets: they\'re sent once you\'re back online. Categories, reminders and recurring transactions need a connection.';

  @override
  String get faqCategoryQ => 'Why can\'t I delete a category?';

  @override
  String get faqCategoryA =>
      'A category used by a transaction, budget or recurring schedule can only be hidden. It no longer appears when choosing, but your history stays intact.';

  @override
  String get faqDeviceQ => 'Will I lose my data if I change phones?';

  @override
  String get faqDeviceA =>
      'No. Sign in with the same account and it downloads automatically. Open the app online on your old phone first so anything logged offline is sent.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get plansComingSoonMessage =>
      'These plans are still in the works and can\'t be purchased yet. Everything in the free version keeps working as usual.';

  @override
  String get transactionTypeLabel => 'Transaction type';

  @override
  String get categoryTypeLabel => 'Category type';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String get shareWallet => 'Share wallet';

  @override
  String get inviteByEmail => 'Invite by email';

  @override
  String get shareWalletExplanation =>
      'People you invite must accept before they see the wallet. They can see all its transactions and the names of categories you created. Only you can edit or delete the wallet and invite others.';

  @override
  String get shareWaiting => 'Waiting for acceptance';

  @override
  String get permissionView => 'View only';

  @override
  String get permissionWrite => 'Can add transactions';

  @override
  String get permissionViewDescription =>
      'Can see the balance and transactions but change nothing.';

  @override
  String get permissionWriteDescription =>
      'Can add transactions, and edit or delete the ones they added.';

  @override
  String get removeMember => 'Remove from wallet';

  @override
  String get cancelInvitation => 'Cancel invitation';

  @override
  String get shareEmptyTitle => 'This wallet isn\'t shared yet';

  @override
  String get shareEmptyHint =>
      'Invite someone by email to track this wallet together.';

  @override
  String get inviteEmailHint => 'Email of the person to invite';

  @override
  String get inviteExplanation =>
      'They\'ll get an email, and see the invitation in the app when signed in with this exact email. If they have no account, they\'ll see it after signing up with this email.';

  @override
  String get sendInvitation => 'Send invitation';

  @override
  String get walletInvitations => 'Wallet invitations';

  @override
  String get noInvitationsTitle => 'No invitations';

  @override
  String get noInvitationsHint =>
      'When someone invites you to share a wallet, it will appear here.';

  @override
  String get declineInvitation => 'Decline';

  @override
  String get acceptInvitation => 'Accept';

  @override
  String get sharedWithMe => 'Shared with you';

  @override
  String get walletOwnerLabel => 'Owner';

  @override
  String get yourPermissionLabel => 'Your permission';

  @override
  String get leaveWallet => 'Leave this wallet';

  @override
  String get readOnlyTransactionNote => 'You can only view this transaction.';

  @override
  String changePermissionTo(String permission) {
    return 'Change to $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name will no longer see this wallet. Transactions they added are kept.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'The invitation sent to $email will no longer work.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Invited by $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count pending';
  }

  @override
  String get walletEventsShared =>
      'People who share a wallet also see the events set to that wallet.';

  @override
  String walletOfOwner(String name) {
    return 'Owned by $name';
  }

  @override
  String recordedBy(String name) {
    return 'by $name';
  }

  @override
  String get recordedByMe => 'Added by you';

  @override
  String get recorder => 'Added by';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'You will no longer see $wallet. Transactions you added stay in $owner\'s wallet.';
  }

  @override
  String get verifyEmail => 'Verify email';

  @override
  String get emailNotVerified => 'Not verified';

  @override
  String get wrongEmailGoBack => 'Wrong email? Go back and fix it';

  @override
  String get verifyEmailReason =>
      'Wallet invitations are sent by email, so the app needs to know this address is yours.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verify your email to see invitations';

  @override
  String verificationCodeSent(String email) {
    return 'We sent a 6-digit code to $email. It is valid for 15 minutes. Check your spam folder too.';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get confirmCode => 'Verify';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockWithPin => 'Lock with a PIN';

  @override
  String get appLockOn => 'On';

  @override
  String get appLockOff => 'Off';

  @override
  String get appLockExplain =>
      'The app locks when reopened, or after you leave it for 30 seconds or more. Logging out turns the lock off.';

  @override
  String get unlockWithBiometrics => 'Unlock with fingerprint or face';

  @override
  String get biometricReason => 'Confirm it is you to open the app';

  @override
  String get changePin => 'Change PIN';

  @override
  String get createPin => 'Create a PIN';

  @override
  String get createPinHint => 'Choose digits only you know';

  @override
  String get repeatPin => 'Repeat the PIN';

  @override
  String get repeatPinHint => 'Enter the same digits again';

  @override
  String get useFourDigitPin => 'Use a 4-digit PIN';

  @override
  String get useSixDigitPin => 'Use a 6-digit PIN';

  @override
  String get enterPin => 'Enter PIN';

  @override
  String get enterCurrentPin => 'Enter current PIN';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String get pinMismatch => 'The PINs do not match. Please start again.';

  @override
  String get pinTooEasy => 'This PIN is too easy to guess. Choose another one.';

  @override
  String get pinErase => 'Erase one digit';

  @override
  String get forgotPin => 'Forgot PIN';

  @override
  String get forgotPinExplain =>
      'You will be logged out. Log in again to get back in and set a new PIN. The data on this device is kept.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'Too many wrong tries. Try again in $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count of $total digits entered';
  }

  @override
  String get debtBook => 'Debt book';

  @override
  String get addDebt => 'Add debt';

  @override
  String get debtOwedToMe => 'Owed to me';

  @override
  String get debtIOwe => 'I owe';

  @override
  String get debtSettled => 'Settled';

  @override
  String get debtTheyOweMe => 'Still owes me';

  @override
  String get debtIOweThem => 'I still owe';

  @override
  String get debtCollect => 'Record collection';

  @override
  String get debtRepay => 'Record repayment';

  @override
  String get debtSetReminder => 'Set reminder';

  @override
  String get debtPerson => 'Borrower/lender';

  @override
  String get debtPersonHint => 'Enter a name';

  @override
  String debtSamePerson(String name) {
    return 'Use the name already in your debt book: $name';
  }

  @override
  String get debtRename => 'Rename or merge';

  @override
  String debtMergeWith(String target) {
    return 'Merge with $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Rename $source to $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'All loans and repayments under $source will use the new name.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'All loans and repayments under $source will move to $target. Only merge if they are the same person, because this can\'t be undone.';
  }

  @override
  String get debtDueDate => 'Due date';

  @override
  String get debtNoDueDate => 'No due date';

  @override
  String get debtClearDueDate => 'Clear due date';

  @override
  String get debtDueToday => 'Due today';

  @override
  String get debtUnnamed => 'No name';

  @override
  String get debtUnnamedHint => 'Add a name to include it in the debt book';

  @override
  String get debtNotCountedYet => 'upcoming, not counted yet';

  @override
  String get debtPersonEmpty => 'Nothing left here.';

  @override
  String get debtBookEmpty =>
      'No debts yet. Record money lent or borrowed with a name and the app will track what is left.';

  @override
  String get debtBookExplain =>
      'Balances come from Debt transactions that have a name. When some is paid back, record a collection or repayment with the same name. Record interest as separate income or expense.';

  @override
  String debtDueOn(String date) {
    return 'Due $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count debts without a name',
      one: '1 debt without a name',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Collect from $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Repay $name: $amount';
  }

  @override
  String get quickEntry => 'Quick entry';

  @override
  String get quickEntryHint => 'e.g. coffee 4.50';

  @override
  String get quickEntryExamples =>
      'Type a line with an amount and the app picks the category:\n• lunch 12 yesterday\n• petrol 40 cash\n• lent Ann 20';

  @override
  String get quickEntryNoAmount => 'No amount yet';

  @override
  String get quickEntryEditMore => 'Edit more';

  @override
  String get quickEntryDate => 'Date';

  @override
  String get importFile => 'Import from CSV/Excel';

  @override
  String get importIntro =>
      'Bring transactions in from another app or a spreadsheet.';

  @override
  String get importHelp =>
      'An .xlsx or .csv file with a date column and an amount column. Category, wallet and note columns are used too if present.\n\nYou review everything before importing, and can undo right after.';

  @override
  String get importChooseFile => 'Choose file';

  @override
  String get importOtherFile => 'Choose another file';

  @override
  String get importNeedWallet => 'Create at least one wallet before importing.';

  @override
  String get importColumns => 'Columns in the file';

  @override
  String get importColumnsMissing =>
      'Tell the app which columns hold the date and the amount.';

  @override
  String get importColumnNone => 'None';

  @override
  String get importFieldDate => 'Date';

  @override
  String get importFieldAmount => 'Amount';

  @override
  String get importFieldMoneyIn => 'Money in';

  @override
  String get importFieldMoneyOut => 'Money out';

  @override
  String get importFieldType => 'Type (income/expense)';

  @override
  String get importFieldCategory => 'Category';

  @override
  String get importFieldWallet => 'Wallet';

  @override
  String get importFieldCurrency => 'Currency';

  @override
  String get importFieldNote => 'Note';

  @override
  String get importFieldPerson => 'Borrower/lender';

  @override
  String get importFieldDueDate => 'Due date';

  @override
  String get importWallets => 'Import into wallet';

  @override
  String get importWalletUnnamed => 'All transactions';

  @override
  String get importCategories => 'Categories not in the app yet';

  @override
  String get importCategoryUnnamed => 'No category given';

  @override
  String get importSimilarNames => 'Similar names';

  @override
  String get importSimilarNamesHelp =>
      'Turn on if they are the same person, so the debt book doesn\'t split them in two.';

  @override
  String importRecordAs(String name, String target) {
    return 'Record $name as $target';
  }

  @override
  String get importKeepBalance => 'Keep wallet balances';

  @override
  String get importKeepBalanceHelp =>
      'Turn on if wallet balances are already right: the app adds one adjustment before the first transaction. Turn off for a new, empty wallet.';

  @override
  String get importBalanceAfter => 'Balance after import';

  @override
  String get importSample => 'Preview';

  @override
  String get importNothing => 'No new transactions to import.';

  @override
  String get importTransfersNote =>
      'Transfers are saved as balance adjustments, not as income or expense.';

  @override
  String get importUndo => 'Undo';

  @override
  String get importUndone => 'Undone. Newly created categories are kept.';

  @override
  String get importFinish => 'Done';

  @override
  String get importNoGroup =>
      'Category groups are not loaded yet. Connect to the internet and try again.';

  @override
  String importCategoryNew(String name) {
    return 'Create \"$name\"';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return '$_temp0 couldn\'t be imported';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Row $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return 'Skipped $_temp0 already in your books.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return 'Import $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return 'Imported $_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0, $from to $to';
  }

  @override
  String get events => 'Events';

  @override
  String get eventAdd => 'Add event';

  @override
  String get eventNew => 'New event';

  @override
  String get eventEdit => 'Edit event';

  @override
  String get eventEmpty => 'No events yet';

  @override
  String get eventExplanation =>
      'Group the income and expenses of one occasion, such as a trip or a wedding, to see what it cost.';

  @override
  String get eventRunning => 'Ongoing';

  @override
  String get eventFinished => 'Ended';

  @override
  String get eventLoadFailed => 'Could not load events';

  @override
  String get eventName => 'Event name';

  @override
  String get eventNameHint => 'For example: Trip to Da Nang';

  @override
  String get eventStart => 'Start date';

  @override
  String get eventEnd => 'End date';

  @override
  String get eventNoEnd => 'Not set';

  @override
  String get eventWallet => 'Wallet';

  @override
  String get eventAllWallets => 'All my wallets';

  @override
  String get eventEndBeforeStart =>
      'The end date must not be before the start date.';

  @override
  String eventFromDate(String date) {
    return 'From $date';
  }

  @override
  String get eventSpent => 'Spent';

  @override
  String get eventReceived => 'Received';

  @override
  String get eventNothingYet => 'No transactions';

  @override
  String get eventNoTransactions =>
      'No transactions yet. Choose this event under more details when adding a transaction, or turn on travel mode to have it chosen for you.';

  @override
  String get eventNone => 'No event';

  @override
  String get eventChoose => 'Choose event';

  @override
  String get eventDeleteTitle => 'Delete event';

  @override
  String eventDeleteMessage(String name) {
    return 'Delete \"$name\"? Its transactions stay in your ledger.';
  }

  @override
  String get travelMode => 'Travel mode';

  @override
  String get travelModeHelp =>
      'New transactions go into this event automatically. It turns off when the event ends.';

  @override
  String get travelModeOn => 'On';

  @override
  String get moreDetails => 'More details';

  @override
  String get excludeFromReport => 'Exclude from report';

  @override
  String get excludeFromReportHelp =>
      'Still changes the wallet balance, but does not count in income, expenses, budgets or reports.';

  @override
  String get excludedIncomeRow => 'Income excluded from report';

  @override
  String get excludedExpenseRow => 'Expenses excluded from report';

  @override
  String get transferFee => 'Transfer fee';

  @override
  String get transferFeeAdd => 'Add a fee';

  @override
  String get transferFeeHelp =>
      'The fee is recorded as a separate expense in the source wallet.';

  @override
  String get transferFeeCategory => 'Fee category';

  @override
  String get transferFeeNote => 'Transfer fee';

  @override
  String suggestedCategory(String name) {
    return 'Suggested: $name';
  }

  @override
  String get walletTypeCredit => 'Credit card';

  @override
  String get walletTypeCreditSubtitle =>
      'Track the limit, what you owe and the due date';

  @override
  String get creditLimit => 'Credit limit';

  @override
  String get creditOwed => 'Amount owed';

  @override
  String get creditOwedAtStart => 'Starting amount owed';

  @override
  String get creditOwedHelp =>
      'Enter the balance of your latest statement. Each card expense adds to what you owe; transferring money into the card pays it off.';

  @override
  String get creditAvailable => 'Available credit';

  @override
  String get statementDay => 'Statement day';

  @override
  String get paymentDueDay => 'Payment due day';

  @override
  String dayOfEveryMonth(int day) {
    return 'Day $day of every month';
  }

  @override
  String get dayOfMonthNote =>
      'In months without this day, the last day of the month is used.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'due in $days days',
      one: 'due tomorrow',
      zero: 'due today',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'You owe $amount';
  }

  @override
  String get nextDueDate => 'Next due date';

  @override
  String get payCredit => 'Pay off the card';

  @override
  String get archived => 'Archived';

  @override
  String get archiveWallet => 'Archive wallet';

  @override
  String get unarchiveWallet => 'Use this wallet again';

  @override
  String archiveWalletTitle(String name) {
    return 'Archive wallet $name?';
  }

  @override
  String get archiveWalletMessage =>
      'The wallet leaves the lists you pick from and no longer counts toward your total balance. Its past transactions stay in the ledger and reports.\n\nRecurring transactions for this wallet are turned off. If you use the wallet again, you need to turn them back on yourself.';

  @override
  String get archivedWalletNote =>
      'This wallet is archived, so you can\'t add transactions to it.';

  @override
  String get walletEditHint =>
      'Drag the handle on the left to reorder. Turn a switch off to leave the wallet out of the total.';

  @override
  String get walletCategories => 'Wallet categories';

  @override
  String get walletCategoriesAll => 'Using every category';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0 turned off';
  }

  @override
  String get walletCategoriesHelp =>
      'Categories you turn off no longer show up when you add a transaction to this wallet. Past transactions and reports don\'t change.';

  @override
  String get turnAllOn => 'Turn all on';

  @override
  String get turnAllOff => 'Turn all off';

  @override
  String get categoryWallets => 'Wallets using it';

  @override
  String get categoryWalletsHelp =>
      'Turn it off for a wallet and the category no longer shows up when you add a transaction there. Past transactions and reports don\'t change.';

  @override
  String get mergeCategory => 'Merge into another';

  @override
  String get mergeAction => 'Merge';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Merge $source into $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions move',
      one: '1 transaction moves',
    );
    return '$_temp0 to $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories move',
      one: '1 subcategory moves',
    );
    return '$_temp0 to $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets move',
      one: '1 budget moves',
    );
    return '$_temp0 to $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets are',
      one: '1 budget is',
    );
    return '$_temp0 removed because $target already has one for that period.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'The category $source is deleted. This can\'t be undone.';
  }

  @override
  String get noMergeTarget =>
      'There is no category of the same type to merge into.';

  @override
  String get sortCategories => 'Sort';

  @override
  String get sortByName => 'By name';

  @override
  String get sortByFrequency => 'Most used';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'End-of-day balance';

  @override
  String get viewMode => 'View as';

  @override
  String get viewByTransaction => 'By transaction';

  @override
  String get viewByCategory => 'By category';

  @override
  String get viewCalendar => 'Calendar';

  @override
  String get calendarTitle => 'Transaction calendar';

  @override
  String get calendarDayEmpty => 'No transactions on this day.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Day cells only show $currency. Tap a day to see every transaction.';
  }

  @override
  String get advancedSearch => 'Advanced search';

  @override
  String get searchResults => 'Search results';

  @override
  String get searchResetFilters => 'Reset';

  @override
  String get allCategoriesOption => 'All categories';

  @override
  String get amountFrom => 'Amount from';

  @override
  String get amountTo => 'Amount to';

  @override
  String get anyDate => 'Any';

  @override
  String get amountRangeInvalid =>
      'The lower amount must not exceed the upper amount.';

  @override
  String get searchNothingFound =>
      'No matching transactions. Try fewer conditions.';

  @override
  String get searchTotalsNote =>
      'Money in and out exclude transfers, balance adjustments and transactions left out of reports.';

  @override
  String get duplicateTitle => 'Duplicate transaction';

  @override
  String get duplicateNotCopied => 'Photos and due date are not copied.';

  @override
  String get duplicateEditFirst => 'Edit before saving';

  @override
  String get duplicateDone => 'Transaction duplicated';

  @override
  String duplicateDoneOn(String date) {
    return 'The new transaction is dated $date.';
  }

  @override
  String get viewAction => 'View';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get photos => 'Photos';

  @override
  String photosHelp(int max) {
    return 'Receipts, invoices... up to $max photos.';
  }

  @override
  String get addPhoto => 'Add photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromLibrary => 'Choose from library';

  @override
  String get photoOpenFailed =>
      'Could not open the camera or library. Check the app\'s permissions in your device settings.';

  @override
  String photoUnsupported(int size) {
    return 'This photo can\'t be used. Choose a JPG, PNG or WebP under $size MB.';
  }

  @override
  String get photoLoadFailed => 'Photo not loaded';

  @override
  String photoCounter(int index, int total) {
    return 'Photo $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Budget covers';

  @override
  String get budgetScopeTotalHelp => 'All spending in the period';

  @override
  String get budgetScopeCategoriesHelp =>
      'One or more categories sharing one limit';

  @override
  String get remainingCategories => 'Remaining categories';

  @override
  String get budgetScopeRemainingHelp =>
      'Spending in categories without their own budget for the same period';

  @override
  String doneWithCount(int count) {
    return 'Done ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Included in $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Budget \"$name\" already exists for $range. Edit it, or choose other categories or another period.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names and $count more';
  }

  @override
  String get finishedBudgets => 'Finished budgets';

  @override
  String get noFinishedBudgets =>
      'No finished budgets yet. Budgets appear here once their period ends.';

  @override
  String get firstDayOfMonthLabel => 'First day of the month';

  @override
  String get firstDayOfMonthHelp =>
      'Pick your payday so that \"this month\" runs from that day to the day before it next month. Applies to the overview, transactions, reports and new budgets on this device. Existing budgets keep their period.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return 'Average of the previous $_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Previous month';

  @override
  String get byMemberTitle => 'By member';

  @override
  String get byMemberMe => 'You';

  @override
  String get bills => 'Bills';

  @override
  String get billAdd => 'Add bill';

  @override
  String get billEdit => 'Edit bill';

  @override
  String get billEmpty => 'No bills yet';

  @override
  String get billExplanation =>
      'Electricity, water, internet, tuition... You get a reminder when a bill is due, and it is recorded only when you tap Pay.';

  @override
  String get billOverdue => 'Overdue';

  @override
  String get billDueSoon => 'Due within 7 days';

  @override
  String get billLater => 'Upcoming';

  @override
  String get billFinished => 'Finished';

  @override
  String get billPay => 'Pay';

  @override
  String get billSkip => 'Skip this period';

  @override
  String billSkipTitle(String date) {
    return 'Skip the $date period?';
  }

  @override
  String get billSkipMessage =>
      'The bill moves to its next period and no expense is recorded.';

  @override
  String get billFinish => 'Finish bill';

  @override
  String get billResume => 'Resume bill';

  @override
  String get billDeleteTitle => 'Delete bill?';

  @override
  String billDeleteMessage(String name) {
    return 'Delete \"$name\"? Payments already recorded stay in your transactions.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Due $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 overdue';
  }

  @override
  String billLastPaid(String date) {
    return 'Last completed period: $date';
  }

  @override
  String get billFirstDue => 'First due date';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0 to pay';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, reminds you to pay $amount ($category) from $wallet. You can change the amount each time you pay.';
  }

  @override
  String billActionFailed(String message) {
    return 'That did not work: $message';
  }

  @override
  String get exportFile => 'Export to CSV/Excel';

  @override
  String get exportTitle => 'Export transactions';

  @override
  String get exportRange => 'Time range';

  @override
  String get exportAllTime => 'All time';

  @override
  String get exportLastMonth => 'Last month';

  @override
  String get exportThisYear => 'This year';

  @override
  String get exportCustomRange => 'Custom';

  @override
  String get exportType => 'Transaction type';

  @override
  String get exportAllTypes => 'All';

  @override
  String get exportFormat => 'Format';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0 will be exported.';
  }

  @override
  String get exportNothing => 'No transactions match this selection.';

  @override
  String get exportTypeNote =>
      'Transfers and balance adjustments are included only with \"All\".';

  @override
  String get exportOfflineNote =>
      'You are offline, so the file only has data already on this device.';

  @override
  String get exportAction => 'Export';

  @override
  String exportFailed(String message) {
    return 'Could not export: $message';
  }

  @override
  String get widgetAdd => 'Add transaction';

  @override
  String get agree => 'Agree';

  @override
  String get send => 'Send';

  @override
  String get skip => 'Skip';

  @override
  String get viewPlans => 'View plans';

  @override
  String get aiUnavailable =>
      'This feature is not available. Check your connection and try again later.';

  @override
  String get aiNeedsPremium =>
      'Receipt scanning and the AI assistant need the Premium plan.';

  @override
  String get aiConsentTitle => 'Send data to an AI service';

  @override
  String get aiConsentBody =>
      'To use this feature, the app sends the receipt photos you scan, your questions and the related figures from your ledger (amounts, categories, notes, wallet names, names of people you owe or lend to) to the Claude AI service run by Anthropic in the US.\n\nThe app server does not store the conversation. Anthropic may keep the data for up to 30 days.\n\nYou can turn this off at any time in Settings.';

  @override
  String get aiConsentSetting => 'Send data to AI';

  @override
  String get aiConsentOn => 'Allowed';

  @override
  String get aiConsentOff => 'Not allowed';

  @override
  String get aiConsentRevoke =>
      'Receipt scanning and the assistant stop working until you agree again.';

  @override
  String get turnOff => 'Turn off';

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get readingReceipt => 'Reading the receipt...';

  @override
  String get receiptNoAmount =>
      'The amount on the receipt is not readable. Please enter it yourself.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'The receipt is in $currency but you have no $currency wallet. The original amount is in the note; please enter the converted amount.';
  }

  @override
  String get assistant => 'AI assistant';

  @override
  String get assistantIntro =>
      'Ask about your spending in plain words. The assistant only reads your ledger; it never adds or changes anything.';

  @override
  String get assistantSampleTop => 'What did I spend the most on this month?';

  @override
  String get assistantSampleCompare =>
      'Where am I spending more than last month?';

  @override
  String get assistantSampleBudget => 'Which budgets are running out?';

  @override
  String get assistantHint => 'Type a question';

  @override
  String get assistantThinking => 'Looking at your ledger...';

  @override
  String get assistantDisclaimer =>
      'AI can be wrong. Double-check important figures.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0 left today.';
  }

  @override
  String get bankInbox => 'Bank transactions';

  @override
  String bankItemsWaiting(int count) {
    return '$count bank transactions to review';
  }

  @override
  String get bankInboxEmpty =>
      'Nothing to review. When your bank reports money in or out, it appears here for you to confirm.';

  @override
  String get bankRecord => 'Record';

  @override
  String get bankMaybeRecorded =>
      'Your ledger already has the same amount on this day.';

  @override
  String get bankNeedsVndWallet =>
      'You need a VND wallet that is not linked yet.';

  @override
  String get bankReadTitle => 'Read bank notifications';

  @override
  String get bankReadSubtitle => 'Processed on this device';

  @override
  String get bankReadDisclosure =>
      'The app will read notifications from banking and e-wallet apps to find money coming in and going out, even when the app is closed.\n\nNotifications stay on this device and are never sent to the server. The app does not keep notifications with OTP codes and ignores other apps.\n\nOn the next screen, turn on this app in the Android list.';

  @override
  String get bankReadOffTitle => 'Stop reading notifications';

  @override
  String get bankReadOffBody =>
      'Items from notifications that you have not recorded will be deleted. Recorded transactions stay.';

  @override
  String get bankLinks => 'Bank links';

  @override
  String get bankLinksSubtitle => 'Receive transactions through SePay';

  @override
  String get bankLinkIntro =>
      'SePay is a service that tracks balance changes. You open an account and connect your bank there. This app never asks for or sees your bank password.';

  @override
  String get bankLinkAdd => 'Link a wallet';

  @override
  String get bankLinkPickWallet => 'Wallet for the bank account';

  @override
  String get bankLinkWaiting => 'No transactions received yet';

  @override
  String bankLinkLast(String date) {
    return 'Last received: $date';
  }

  @override
  String get bankLinkNewKey => 'New key';

  @override
  String get bankLinkNewKeyConfirm =>
      'The old key stops working. Paste the new key into SePay to keep receiving transactions.';

  @override
  String get bankLinkRemove => 'Unlink';

  @override
  String get bankLinkRemoveConfirm =>
      'Items you have not recorded for this wallet will be removed. Recorded transactions stay.';

  @override
  String get bankLinkStep1 =>
      'Create an account at sepay.vn and add your bank account.';

  @override
  String get bankLinkStep2 =>
      'Open WebHooks, add a webhook and choose both money in and money out.';

  @override
  String get bankLinkStep3 => 'Paste the address below as the URL to call.';

  @override
  String get bankLinkStep4 =>
      'Choose API Key authentication and paste the key below.';

  @override
  String get bankLinkUrl => 'Webhook address';

  @override
  String get bankLinkKey => 'Key';

  @override
  String get bankLinkKeyOnce =>
      'The key is shown only once. Anyone with it can send fake items to your review list, so keep it private.';

  @override
  String get bankNeedsWallet => 'You need a VND wallet to record this.';

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get errorTimeout =>
      'The server took too long to respond. Check your connection and try again.';

  @override
  String get errorOffline =>
      'Can’t reach the server. Check your connection and try again.';

  @override
  String get errorCancelled => 'The request was cancelled.';

  @override
  String get errorInsecure => 'The connection to the server is not secure.';

  @override
  String get errorDeviceLimit =>
      'You’ve reached the device limit of your plan.';

  @override
  String get errorBadRequest => 'Some of the information isn’t valid.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden => 'You don’t have permission to do this.';

  @override
  String get errorNotFound => 'Nothing was found.';

  @override
  String get errorConflict => 'This already exists.';

  @override
  String get errorServer =>
      'The server is having a problem. Please try again later.';

  @override
  String get typeDebt => 'Loan';

  @override
  String get typeTransferOut => 'Transfer out';

  @override
  String get typeTransferIn => 'Transfer in';

  @override
  String get transferInTitle => 'Transfer received';

  @override
  String transferTo(String wallet) {
    return 'To $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'From $wallet';
  }

  @override
  String get periodFuture => 'Upcoming';

  @override
  String get periodThisQuarter => 'This quarter';

  @override
  String get periodLastQuarter => 'Last quarter';

  @override
  String get periodLastYear => 'Last year';

  @override
  String get modeDay => 'By day';

  @override
  String get modeWeek => 'By week';

  @override
  String get modeMonth => 'By month';

  @override
  String get modeQuarter => 'By quarter';

  @override
  String get modeYear => 'By year';

  @override
  String get modeCustom => 'Custom range';

  @override
  String get periodAll => 'All time';

  @override
  String get freqDaily => 'Daily';

  @override
  String get freqWeekly => 'Weekly';

  @override
  String get freqBiweekly => 'Every two weeks';

  @override
  String get freqMonthly => 'Monthly';

  @override
  String get freqQuarterly => 'Quarterly';

  @override
  String get freqYearly => 'Yearly';

  @override
  String get reminderTypeGoal => 'Goal';

  @override
  String get unknownDevice => 'Unnamed device';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Bank account';

  @override
  String get walletTypeSavingsLabel => 'Savings';

  @override
  String get allWalletsScope => 'All wallets';

  @override
  String get transactionsLoadFailed => 'Couldn’t load transactions';

  @override
  String get notificationChannel => 'Notifications';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String get notificationsExplanation =>
      'Reminders, bills, budgets and changes in shared wallets will show up here.';

  @override
  String get couldNotLoadNotifications => 'Couldn\'t load notifications';

  @override
  String get unreadLabel => 'Unread';

  @override
  String get csvType => 'Type';

  @override
  String get csvCurrency => 'Currency';

  @override
  String get importBadDate => 'Couldn’t read the date';

  @override
  String get importBadAmount => 'Couldn’t read the amount';

  @override
  String get importZeroAmount => 'The amount is 0';

  @override
  String get importAmountTooLarge => 'The amount is too large';

  @override
  String get importEmptyFile => 'The file is empty.';

  @override
  String get importFileTooLarge =>
      'The file is too large (10 MB at most). Split it into smaller files.';

  @override
  String get importNoData => 'The file has no data.';

  @override
  String get importBadEncoding =>
      'Couldn’t read the text in this file. Save it again as .xlsx or “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'Old Excel files (.xls) and password-protected files can’t be read. Open it in Excel and save it as .xlsx or .csv.';

  @override
  String get importBadExcel =>
      'Couldn’t read this Excel file. Open it in Excel and save it again.';

  @override
  String get importExcelTooLarge =>
      'The Excel file is too large. Split it into smaller files.';

  @override
  String get importExcelNoData => 'The Excel file has no data.';

  @override
  String importColumn(int number) {
    return 'Column $number';
  }

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get importBalanceNote => 'Balance correction for imported file';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from can’t be imported into a $to wallet';
  }

  @override
  String get categoryInUse =>
      'This category is in use, so it can’t be deleted. You can hide it instead.';

  @override
  String get categoryPendingSync =>
      'Some transactions in this category haven’t been uploaded yet. Check your connection and try again.';

  @override
  String get googleNotConfigured => 'Google sign-in isn’t set up on the web.';

  @override
  String get googleNoToken =>
      'Google didn’t confirm your identity. Please try again.';

  @override
  String get reminderNotFound => 'Reminder not found.';

  @override
  String get recurringNeedsWallet =>
      'Choose a wallet for the recurring transaction.';

  @override
  String get recurringNotFound => 'Recurring transaction not found.';

  @override
  String get walletNotFound => 'This wallet isn’t on this device.';

  @override
  String get budgetNotFound => 'This budget isn’t on this device.';

  @override
  String get perkWallets => 'Wallets';

  @override
  String get perkDevices => 'Devices';

  @override
  String get perkCategories => 'Create your own expense categories';

  @override
  String get perkAi => 'Receipt scanning and AI assistant';

  @override
  String get upgradeToPremium => 'Upgrade to Premium';

  @override
  String get premiumPlan => 'Premium plan';

  @override
  String get purchaseFailed =>
      'We couldn\'t complete the purchase. If you haven\'t been charged, please try again.';

  @override
  String get purchasePending =>
      'Google Play is waiting for your payment. Your plan will open once it goes through.';

  @override
  String get purchaseNotConfirmed =>
      'We can\'t reach the server. If you\'ve already paid, your plan will open once you\'re back online.';

  @override
  String get noPurchaseToRestore =>
      'No purchased plan was found for this Google account.';

  @override
  String get subscribePlan => 'Subscribe';

  @override
  String pricePerMonth(String price) {
    return '$price per month';
  }

  @override
  String pricePerYear(String price) {
    return '$price per year';
  }

  @override
  String get planAutoRenews =>
      'Your plan renews automatically through Google Play until you cancel. You can cancel any time in Google Play.';

  @override
  String get restorePurchase => 'Restore purchase';

  @override
  String get manageInGooglePlay => 'Manage plan in Google Play';

  @override
  String get changePlan => 'Switch plan';

  @override
  String get changePlanNote =>
      'Google Play charges for the new plan right away and adds the time left on your current plan to it. Your current plan stops renewing.';

  @override
  String get planOnOtherGoogleAccount =>
      'Your current plan isn\'t on this Google account. Switch to the Google account you bought it with, then try again.';

  @override
  String get deleteAccountKeepsPlan =>
      'Deleting your account doesn\'t cancel your Google Play plan. Cancel it there first so you won\'t be charged again.';
}
