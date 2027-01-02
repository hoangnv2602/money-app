// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Добре дошли отново';

  @override
  String get loginCreateAccount => 'Създайте нов профил';

  @override
  String get loginSubtitleLogin => 'Влезте, за да управлявате финансите си';

  @override
  String get loginSubtitleRegister => 'Регистрирайте се, за да започнете';

  @override
  String get fullName => 'Име и фамилия';

  @override
  String get pleaseEnterFullName => 'Въведете име и фамилия';

  @override
  String get email => 'Имейл';

  @override
  String get pleaseEnterEmail => 'Въведете имейл';

  @override
  String get pleaseEnterValidEmail => 'Въведете валиден имейл';

  @override
  String get password => 'Парола';

  @override
  String get pleaseEnterPassword => 'Въведете парола';

  @override
  String get passwordTooShort => 'Паролата трябва да е поне 6 знака';

  @override
  String get login => 'Вход';

  @override
  String get createAccount => 'Създаване на профил';

  @override
  String get or => 'Или';

  @override
  String get continueWithGoogle => 'Продължаване с Google';

  @override
  String get noAccountYetRegister => 'Нямате профил? Регистрирайте се';

  @override
  String get alreadyHaveAccountLogin => 'Вече имате профил? Влезте';

  @override
  String get language => 'Език';

  @override
  String get chooseLanguage => 'Избор на език';

  @override
  String get chooseWallet => 'Изберете портфейл';

  @override
  String get noWalletsYetCreateOne =>
      'Все още няма портфейли. Първо създайте един!';

  @override
  String get note => 'Бележка';

  @override
  String get enterNote => 'Въведете бележка';

  @override
  String get chooseCategory => 'Изберете категория';

  @override
  String get tabExpense => 'Разход';

  @override
  String get tabIncome => 'Приход';

  @override
  String get tabDebt => 'Дълг';

  @override
  String get otherGroup => 'Друго';

  @override
  String get noCategoriesForThisType => 'Все още няма категории от този тип';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Няма категории за „$keyword“';
  }

  @override
  String get search => 'Търсене';

  @override
  String get account => 'Профил';

  @override
  String get reload => 'Презареждане';

  @override
  String get manageAccount => 'Управление на профила';

  @override
  String get savingsGoals => 'Цели за спестяване';

  @override
  String get reminders => 'Напомняния';

  @override
  String get loggedInDevices => 'Устройства с вход';

  @override
  String get changePassword => 'Смяна на паролата';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светла';

  @override
  String get support => 'Поддръжка';

  @override
  String get aboutUs => 'За приложението';

  @override
  String get logout => 'Изход';

  @override
  String appVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get defaultUserName => 'Потребител';

  @override
  String get freeAccountUpgrade => 'Безплатен профил';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · до $until';
  }

  @override
  String get myWallets => 'Моите портфейли';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count портфейла',
      one: '$count портфейл',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Данни за профила';

  @override
  String fullNameValue(String name) {
    return 'Име: $name';
  }

  @override
  String emailValue(String email) {
    return 'Имейл: $email';
  }

  @override
  String get close => 'Затваряне';

  @override
  String get currentPassword => 'Текуща парола';

  @override
  String get newPasswordMinLength => 'Нова парола (поне 6 знака)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'След смяната можете да излезете от профила на другите устройства.';

  @override
  String get logoutAllDevicesTitle => 'Изход от другите устройства?';

  @override
  String get logoutAllDevicesQuestion =>
      'Искате ли да излезете от профила на всички други устройства, на които е влязъл?';

  @override
  String get keepAllDevicesLoggedIn => 'Не, оставете ги';

  @override
  String get logoutAllDevicesConfirm => 'Изход от всички';

  @override
  String get cancel => 'Отказ';

  @override
  String get change => 'Промяна';

  @override
  String get logoutConfirmMessage => 'Изход от това устройство?';

  @override
  String get registerTitle => 'Регистрация';

  @override
  String get confirmPassword => 'Потвърдете паролата';

  @override
  String get pleaseConfirmPassword => 'Въведете паролата още веднъж';

  @override
  String get passwordsDoNotMatch => 'Паролите не съвпадат';

  @override
  String get navOverview => 'Преглед';

  @override
  String get navTransactions => 'Транзакции';

  @override
  String get navBudget => 'Бюджет';

  @override
  String get navTransactionSingular => 'Транзакция';

  @override
  String get transfer => 'Прехвърляне';

  @override
  String get recurringShort => 'Периодични';

  @override
  String get addNew => 'Добавяне';

  @override
  String get couldNotLoadOverview => 'Прегледът не можа да се зареди';

  @override
  String get retry => 'Нов опит';

  @override
  String get totalBalance => 'Общ баланс';

  @override
  String totalBalanceExcluding(int count) {
    return 'Общ баланс (без скритите портфейли: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'Това е общият баланс на всичките ви портфейли.';

  @override
  String viewAllCount(int count) {
    return 'Вижте всички ($count)';
  }

  @override
  String get noWalletsYet => 'Все още няма портфейли';

  @override
  String get notEnoughDataThisMonth =>
      'Няма достатъчно данни за анализ на този месец';

  @override
  String get totalExpense => 'Общо разходи';

  @override
  String totalSpentValue(String amount) {
    return 'Общо похарчено: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Месец $month/$year';
  }

  @override
  String get average => 'Средно';

  @override
  String perDayValue(String amount) {
    return '$amount/ден';
  }

  @override
  String get viewDetails => 'Подробности';

  @override
  String get noPreviousMonthToCompare => 'няма предишен месец за сравнение';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% спрямо миналия месец';
  }

  @override
  String get spendingInsight => 'Анализ за този месец';

  @override
  String get previousPeriod => 'Предишен период';

  @override
  String get nextPeriod => 'Следващ период';

  @override
  String get choosePeriod => 'Изберете период';

  @override
  String get spendingInsightHelpText =>
      'Категорията с най-много разходи този месец, средният разход на ден и сравнение с миналия месец.';

  @override
  String get reportThisMonth => 'Отчет за този месец';

  @override
  String reportForMonth(int month, int year) {
    return 'Отчет за $month/$year';
  }

  @override
  String get viewReport => 'Вижте отчета';

  @override
  String get totalSpentLabel => 'Общо похарчено';

  @override
  String get totalIncome => 'Общо приходи';

  @override
  String get reportPageTitle => 'Отчет';

  @override
  String get netIncomeLabel => 'Нетен доход';

  @override
  String get viewDetailsAction => 'Подробности';

  @override
  String get netIncomeDetailTitle => 'Подробности за нетния доход';

  @override
  String get expenseDetailTitle => 'Подробности за разходите';

  @override
  String get incomeDetailTitle => 'Подробности за приходите';

  @override
  String reportExcludedNote(int count) {
    return 'В баланса не влизат портфейлите, изключени от общата сума: $count. Приходите и разходите все така обхващат всички портфейли.';
  }

  @override
  String get incomeShortLabel => 'Приход';

  @override
  String get expenseShortLabel => 'Разход';

  @override
  String get reportByGroupLabel => 'Отчет по групи';

  @override
  String get viewGroupReportAction => 'Вижте отчета по групи';

  @override
  String get debtLabel => 'Дълг';

  @override
  String get lendLabel => 'Дадени заеми';

  @override
  String get otherShortLabel => 'Друго';

  @override
  String get chooseWalletScopeTitle => 'Изберете обхват';

  @override
  String get reportHelpMessage =>
      'Числата са от транзакциите, записани на това устройство, за избрания по-горе период и портфейли. Взетите назаем пари се броят за приход, а върнатите дългове и дадените заеми – за разход, защото и двете променят реалния баланс на портфейла.';

  @override
  String get noDataForPeriod => 'Няма записани транзакции за този период';

  @override
  String get chooseGroupLabel => 'Изберете група';

  @override
  String get chooseGroupToViewReport => 'Изберете група, за да видите отчета ѝ';

  @override
  String get dailyAverageLabel => 'Средно на ден';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Сравнение със средното за 3 месеца';

  @override
  String get showAction => 'Показване';

  @override
  String get hideAction => 'Скриване';

  @override
  String get detailsTabLabel => 'Подробности';

  @override
  String get trendTabLabel => 'Тенденция';

  @override
  String get transactionListLink => 'Списък с транзакции';

  @override
  String get overspent => 'Преразход';

  @override
  String get remainingThisMonth => 'Остават за този месец';

  @override
  String get noIncomeRecordedThisMonth => 'Няма записани приходи този месец';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Похарчени са $percent% от приходите';
  }

  @override
  String get quickActions => 'Бързи действия';

  @override
  String get goals => 'Цели';

  @override
  String get proPlan => 'План Pro';

  @override
  String get recentTransactions => 'Последни транзакции';

  @override
  String get viewAll => 'Вижте всички';

  @override
  String get noTransactionsYet => 'Все още няма транзакции';

  @override
  String get topSpending => 'Най-големи разходи';

  @override
  String get noExpensesThisMonth => 'Няма записани разходи този месец';

  @override
  String get countedTowardTotal => 'Включва се в общата сума';

  @override
  String get notCountedTowardTotal => 'Не се включва в общата сума';

  @override
  String get done => 'Готово';

  @override
  String get edit => 'Редактиране';

  @override
  String get grandTotal => 'Обща сума';

  @override
  String get grandTotalHelpText =>
      'Общият баланс на включените портфейли, без тези, които сте изключили. Портфейлите в чужда валута се показват отделно, защото приложението не превалутира.';

  @override
  String get addWallet => 'Добавяне на портфейл';

  @override
  String get linkService => 'Свързване на услуга';

  @override
  String deleteWalletTitle(String name) {
    return 'Да се изтрие ли „$name“?';
  }

  @override
  String get deleteWalletMessage =>
      'Всички транзакции в портфейла се изтриват заедно с него и не могат да се възстановят. Сумите, вече прехвърлени в други портфейли, остават там.';

  @override
  String get delete => 'Изтриване';

  @override
  String get addWalletTitle => 'Добавяне на портфейл';

  @override
  String get chooseWalletType => 'Изберете вид портфейл';

  @override
  String get walletTypeCash => 'В брой';

  @override
  String get walletTypeCashSubtitle => 'Пари в брой';

  @override
  String get walletTypeBank => 'Банка';

  @override
  String get walletTypeBankSubtitle => 'Банкова сметка, карта';

  @override
  String get walletTypeEWallet => 'Електронен портфейл';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Спестовен портфейл';

  @override
  String get walletTypeSavingsSubtitle => 'Спестени пари';

  @override
  String get later => 'По-късно';

  @override
  String get currencyLabel => 'Валута';

  @override
  String get currencyListLoadError =>
      'Списъкът с валути не можа да се зареди. Проверете връзката и опитайте отново.';

  @override
  String get linkedBank => 'Свързана банка';

  @override
  String get notLinked => 'Не е свързана';

  @override
  String get noNoteYet => 'Все още няма бележка';

  @override
  String get excludeFromTotal => 'Изключване от общата сума';

  @override
  String get excludeFromTotalHelpText =>
      'Портфейлът не се включва в общия баланс на началния екран';

  @override
  String get action => 'Действие';

  @override
  String get transferToAnotherWallet => 'Прехвърляне в друг портфейл';

  @override
  String get deleteWallet => 'Изтриване на портфейла';

  @override
  String get currencyVnd => 'Виетнамски донг';

  @override
  String get currencyUsd => 'Щатски долар';

  @override
  String get currencyEur => 'Евро';

  @override
  String get couldNotLoadGoals => 'Целите не можаха да се заредят';

  @override
  String get addGoal => 'Добавяне на цел';

  @override
  String get noGoalsYet => 'Все още няма цели';

  @override
  String get goalExplanation =>
      'Целта е спестовен портфейл със зададена сума: като внасяте пари в него, целта напредва сама, без да правите друго.';

  @override
  String get createGoal => 'Създаване на цел';

  @override
  String get goalReached => 'Целта е постигната 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'не достигат $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дни',
      one: '$days ден',
    );
    return 'просрочено с $_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'остават $days дни',
      one: 'остава $days ден',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'нужни са $amount/месец';
  }

  @override
  String get goalStatusCompleted => 'Завършена';

  @override
  String get goalStatusOverdue => 'Просрочена';

  @override
  String get goalStatusInProgress => 'В процес';

  @override
  String get editWallet => 'Редактиране на портфейла';

  @override
  String addWalletTypeTitle(String type) {
    return 'Добавяне: $type';
  }

  @override
  String get walletName => 'Име на портфейла';

  @override
  String get walletNameHint => 'напр. В брой';

  @override
  String get currentAmount => 'Текуща сума';

  @override
  String get initialBalance => 'Начален баланс';

  @override
  String get chooseBank => 'Изберете банка';

  @override
  String get goalTarget => 'Целева сума';

  @override
  String get endDate => 'Крайна дата';

  @override
  String get noDeadlineSet => 'Няма зададен срок';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Портфейлът не се включва в общия баланс';

  @override
  String get save => 'Запазване';

  @override
  String get keypadDone => 'ГОТОВО';

  @override
  String get needAtLeastTwoWallets =>
      'За прехвърляне са нужни поне 2 портфейла.\nПърво създайте още един.';

  @override
  String get fromWallet => 'От портфейл';

  @override
  String get transferFromWalletTitle => 'Прехвърляне от портфейл';

  @override
  String get toWallet => 'В портфейл';

  @override
  String get transferToWalletTitle => 'Прехвърляне в портфейл';

  @override
  String get transferAmount => 'Сума за прехвърляне';

  @override
  String get receivedAmount => 'Получена сума';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Двата портфейла са в различни валути ($from → $to), затова въведете реално получената сума.';
  }

  @override
  String get transferDate => 'Дата на прехвърляне';

  @override
  String get afterTransfer => 'След прехвърлянето';

  @override
  String get balanceAdjustmentTitle => 'Корекция на баланса';

  @override
  String get currentBalanceLabel => 'Текущ баланс';

  @override
  String get actualBalanceLabel => 'Реален баланс';

  @override
  String get chooseWalletToAdjustTitle => 'Изберете портфейл за корекция';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Балансът вече съвпада, не е нужна корекция.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Балансът ще се увеличи с $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Балансът ще намалее с $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Балансът е коригиран';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Балансът не можа да се коригира: $message';
  }

  @override
  String get duplicate => 'Дублиране';

  @override
  String get deleteTransactionAction => 'Изтриване на транзакцията';

  @override
  String get deleteTransferConfirmMessage =>
      'Да се изтрие ли това прехвърляне? Двете страни в двата портфейла ще бъдат изтрити.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Да се изтрие ли „$title“? Балансът на портфейла ще се преизчисли.';
  }

  @override
  String get editTransaction => 'Редактиране на транзакция';

  @override
  String get addTransaction => 'Добавяне на транзакция';

  @override
  String get chooseAccount => 'Изберете портфейл';

  @override
  String get amount => 'Сума';

  @override
  String get category => 'Категория';

  @override
  String get allWallets => 'Всички портфейли';

  @override
  String get selectedWalletFallback => 'Избран портфейл';

  @override
  String get searchTransactionsTooltip => 'Търсене на транзакции';

  @override
  String get searchByNameNoteCategoryHint =>
      'Търсене по име, бележка, категория';

  @override
  String get closeSearchTooltip => 'Затваряне на търсенето';

  @override
  String get optionsTooltip => 'Опции';

  @override
  String get fromDate => 'От дата';

  @override
  String get toDate => 'До дата';

  @override
  String get moneyIn => 'Постъпления';

  @override
  String get moneyOut => 'Плащания';

  @override
  String get walletTransferRow => 'Прехвърляне между портфейли';

  @override
  String get transferMovedInsideTooltip =>
      'Пари, преместени между вашите портфейли.\nНе са приход или разход, затова не влизат в двата реда по-горе.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Пари, дошли от друг ваш портфейл.\nНе са приход или разход, затова не влизат в двата реда по-горе.';

  @override
  String get balanceAdjustmentRow => 'Корекция на баланса';

  @override
  String get balanceAdjustmentTooltip =>
      'Балансът на портфейла е изравнен с реалния.\nТова не е приход или разход, затова не влиза в двата реда по-горе.';

  @override
  String get viewByGroupMenuItem => 'Преглед по групи';

  @override
  String get bulkDeleteMenuItem => 'Изтриване на няколко транзакции';

  @override
  String get adjustBalanceMenuItem => 'Корекция на баланса';

  @override
  String get syncWalletMenuItem => 'Синхронизиране на портфейла';

  @override
  String get syncWalletSuccessLog => 'Синхронизирано';

  @override
  String syncWalletFailedLog(String message) {
    return 'Неуспешно синхронизиране: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Избрани: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Отмяна на избора';

  @override
  String get deleteSelectedAction => 'Изтриване';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'изтрият ли $count транзакции',
      one: 'изтрие ли $count транзакция',
    );
    return 'Да се $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Балансите на портфейлите ще се преизчислят. При избрано прехвърляне се изтрива и съответният запис в другия портфейл.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Неуспешно изтриване на транзакции ($failed от $total): $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изтрити са $count транзакции',
      one: 'Изтрита е $count транзакция',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Избор на няколко';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Никоя от заредените транзакции не съвпада с „$keyword“';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Заредени транзакции, които съвпадат с „$keyword“: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Включени са само транзакциите в $currency. Портфейлите в $walletNames не са добавени тук.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Баланс: $name';
  }

  @override
  String get balanceLabel => 'Баланс';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count скрити портфейла',
      one: '$count скрит портфейл',
    );
    return 'Баланс (вкл. $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Транзакциите не можаха да се заредят';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Няма транзакции в „$period“';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Няма транзакции за „$keyword“';
  }

  @override
  String transferToWalletName(String name) {
    return 'До $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'От $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Показани са всички транзакции: $count';
  }

  @override
  String get noWalletsShort => 'Все още няма портфейли';

  @override
  String get allWalletsSubtitle =>
      'Транзакциите от всичките ви портфейли заедно';

  @override
  String get budgetTitle => 'Бюджет';

  @override
  String get previousMonth => 'Предишен месец';

  @override
  String get nextMonth => 'Следващ месец';

  @override
  String monthSlashYear(int month, int year) {
    return 'Месец $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Бюджетите не можаха да се заредят';

  @override
  String get noBudgetsYet => 'Все още няма бюджети';

  @override
  String get createBudgetToTrackSpending =>
      'Създайте бюджет, за да следите разходите си';

  @override
  String get createBudget => 'Създаване на бюджет';

  @override
  String get spentLabel => 'Похарчено';

  @override
  String get overLimit => 'Преразход';

  @override
  String get remaining => 'Остават';

  @override
  String get deleteBudgetTitle => 'Изтриване на бюджета';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Да се изтрие ли лимитът „$name“?';
  }

  @override
  String get overallTotal => 'Общ бюджет';

  @override
  String get editBudget => 'Редактиране на бюджета';

  @override
  String get addBudget => 'Добавяне на бюджет';

  @override
  String get lockedFieldsNote =>
      'Категорията и периодът не могат да се променят след създаването. За да ги промените, изтрийте този бюджет и създайте нов.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Вече има общ бюджет за периода $range. Редактирайте него, вместо да създавате нов.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Бюджет за категорията „$category“ вече се застъпва с периода $range.';
  }

  @override
  String get budgetCalculationTitle => 'Как се изчислява бюджетът';

  @override
  String get budgetCalculationExplanation =>
      'В похарченото влизат само разходите точно за периода и в портфейли със същата валута. Транзакциите, записани предварително за следващия период, още не се броят. Всяка категория може да има само един бюджет за период и периодите не могат да се застъпват.';

  @override
  String get periodTypeLabel => 'Вид период';

  @override
  String get choosePeriodType => 'Изберете вид период';

  @override
  String get periodTypeDay => 'Ден';

  @override
  String get periodTypeWeek => 'Седмица';

  @override
  String get periodTypeMonth => 'Месец';

  @override
  String get periodTypeQuarter => 'Тримесечие';

  @override
  String get periodTypeYear => 'Година';

  @override
  String get periodTypeAll => 'Всички';

  @override
  String get periodTypeCustom => 'По избор';

  @override
  String get timeRangeSheetTitle => 'Диапазон';

  @override
  String get periodAppliedLabel => 'Период на действие';

  @override
  String get customStartDateLabel => 'От';

  @override
  String get customEndDateLabel => 'До';

  @override
  String get repeatBudgetLabel => 'Повтаряне';

  @override
  String get repeatBudgetHelpText =>
      'Когато периодът свърши, следващият се създава автоматично със същата продължителност и лимит.';

  @override
  String get editRecurringTransactionTitle =>
      'Редактиране на периодична транзакция';

  @override
  String get recurringTransactionTitle => 'Периодична транзакция';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get walletLabel => 'Портфейл';

  @override
  String get loadingEllipsis => 'Зареждане...';

  @override
  String get repeatLabel => 'Повтаряне';

  @override
  String get startFrom => 'Начало';

  @override
  String get endLabel => 'Край';

  @override
  String get noLimit => 'Безсрочно';

  @override
  String get dayOfMonthLabel => 'Ден от месеца';

  @override
  String followStartDate(int day) {
    return 'Като началната дата ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Ден $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' на ден $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, записва автоматично $amount ($category) в портфейл $wallet.';
  }

  @override
  String get couldNotLoadList => 'Списъкът не можа да се зареди';

  @override
  String get addRule => 'Добавяне на правило';

  @override
  String get noRecurringTransactionsYet => 'Все още няма периодични транзакции';

  @override
  String get recurringTransactionExplanation =>
      'Създайте правила за повтарящи се неща като наем, заплата или абонаменти. Приложението ще запише транзакцията само, когато настъпи срокът.';

  @override
  String nextOccurrence(String date) {
    return 'Следваща: $date';
  }

  @override
  String get paused => 'На пауза';

  @override
  String get holdToDelete => 'Задръжте за изтриване';

  @override
  String get deleteRuleTitle => 'Изтриване на правилото';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Да се изтрие ли „$description“? Вече създадените транзакции остават.';
  }

  @override
  String get editReminder => 'Редактиране на напомняне';

  @override
  String get newReminder => 'Ново напомняне';

  @override
  String get whatToRemind => 'Какво да ви напомним';

  @override
  String get whatToRemindHint => 'Напр. Плащане на наема';

  @override
  String get reminderTypeLabel => 'Вид напомняне';

  @override
  String get typeBill => 'Сметка';

  @override
  String get typeCustom => 'По избор';

  @override
  String get reminderDateLabel => 'Дата на напомняне';

  @override
  String get reminderTimeLabel => 'Час на напомняне';

  @override
  String get relatedBudgetLabel => 'Свързан бюджет';

  @override
  String get relatedGoalLabel => 'Свързана цел';

  @override
  String get notAttached => 'Без връзка';

  @override
  String get reminderHintText =>
      'Телефонът ще покаже известие в зададения час дори когато сте офлайн.';

  @override
  String get noBudgetsToAttach => 'Все още няма бюджети за свързване.';

  @override
  String get noGoalsToAttach => 'Все още няма цели за свързване.';

  @override
  String get reminderHintWeb =>
      'Уеб версията не може да изпраща известия, затова проверявайте сроковете в „Напомняния“. За навременни известия използвайте приложението на телефона.';

  @override
  String get remindersTitle => 'Напомняния';

  @override
  String get couldNotLoadReminders => 'Напомнянията не можаха да се заредят';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Предстои';

  @override
  String get doneSection => 'Готово';

  @override
  String get addReminder => 'Добавяне на напомняне';

  @override
  String get noRemindersYet => 'Все още няма напомняния';

  @override
  String get reminderListExplanation =>
      'Записвайте всичко със срок – наем, дългове, преглед на бюджета – за да не пропуснете нищо.';

  @override
  String get unmark => 'Премахване на отметката';

  @override
  String get markDone => 'Отбелязване като изпълнено';

  @override
  String get holdToDeleteMultiline => 'Задръжте за\nизтриване';

  @override
  String dueNow(String time) {
    return 'Време е — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дни',
      one: '$days ден',
    );
    return 'Просрочено с $_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'Днес $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Утре $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Остават $days дни',
      one: 'Остава $days ден',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Изтриване на напомнянето';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Да се изтрие ли „$title“?';
  }

  @override
  String get upgradePlanPageTitle => 'По-висок план';

  @override
  String get upgradeAccountHeading => 'Надграждане на профила';

  @override
  String get inUse => 'Използва се';

  @override
  String expiresOn(String date) {
    return 'Изтича на $date';
  }

  @override
  String get logoutDeviceTooltip => 'Изход от това устройство';

  @override
  String get logoutDeviceTitle => 'Изход от това устройство?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'На $deviceName ще бъде извършен изход и ще трябва да влезете отново.\n\nДанните ви не се засягат: портфейлите, транзакциите и бюджетите остават на сървъра.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Използвани устройства: $used от $max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Достигнахте лимита. Излезте от някое устройство, преди да добавите ново.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max портфейла',
      one: '$max портфейл',
    );
    return 'Безплатният план позволява до $_temp0. За повече ви трябва Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'С безплатния план не могат да се създават категории за разходи. Вградените остават достъпни.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'С безплатния план не могат да се създават категории за разходи. Изберете вградена категория за: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Максималният брой устройства зависи от плана ви.';

  @override
  String get deviceCalculationTitle => 'Как се броят устройствата';

  @override
  String get deviceCalculationExplanation =>
      'Всяко устройство се брои веднъж, дори да сте влизали на него няколко пъти. Изходът освобождава мястото веднага. Преинсталираното приложение се брои за ново устройство.';

  @override
  String get noDevicesRecordedYet => 'Все още няма записани устройства';

  @override
  String get pullToReloadHint =>
      'Дръпнете надолу, за да презаредите. Ако пак е празно, влезте отново.';

  @override
  String get currentDeviceBadge => 'Това устройство';

  @override
  String lastActive(String label) {
    return 'Активност: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices устройства',
      one: '$maxDevices устройство',
    );
    return 'Достигнат е лимитът: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Изберете устройство, от което да излезете, и ще влезете на това.';

  @override
  String get phoneNumberLabel => 'Телефонен номер';

  @override
  String get phoneNumberHint => 'Напр. 0912345678';

  @override
  String get dateOfBirthLabel => 'Дата на раждане';

  @override
  String get notSetYet => 'Не е зададено';

  @override
  String get addressLabel => 'Адрес';

  @override
  String get addressHint => 'Напр. ул. „Роза“ 1, ет. 2';

  @override
  String get convertCurrencyTooltip => 'Превалутиране от друга валута';

  @override
  String get convertCurrencyTitle => 'Превалутиране по курс';

  @override
  String get convertFromLabel => 'От';

  @override
  String get convertAmountHint => 'Въведете сума';

  @override
  String get applyAction => 'Прилагане';

  @override
  String get checkRateAction => 'Проверка на курса';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Превалутирано от $amount по ориентировъчен курс.';
  }

  @override
  String get convertHelperNote =>
      'Само подсказка при въвеждане на сумата: не се прилага автоматично към баланси или общи суми.';

  @override
  String get insightWeekTitle => 'Тази и миналата седмица';

  @override
  String get insightMonthTitle => 'Този и миналият месец';

  @override
  String get thisWeekLabel => 'Тази седмица';

  @override
  String get lastWeekLabel => 'Миналата седмица';

  @override
  String get thisMonthLabel => 'Този месец';

  @override
  String get noPreviousPeriodToCompare =>
      'Все още няма данни за предишния период';

  @override
  String get insightHelpText =>
      'Сравнява постъпленията и плащанията за два последователни периода. Само за справка: не влияе на балансите и запазените суми.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get displaySection => 'Показване';

  @override
  String get systemSection => 'Система';

  @override
  String get databaseSection => 'База данни';

  @override
  String get firstDayOfWeekLabel => 'Първи ден от седмицата';

  @override
  String get weekdayMonday => 'Понеделник';

  @override
  String get weekdaySunday => 'Неделя';

  @override
  String get moneyDisplayStyleLabel => 'Вид на сумите';

  @override
  String get moneyAbbreviateLabel => 'Съкращаване на големи суми';

  @override
  String get moneyShowCurrencyUnitLabel => 'Показване на валутата';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Винаги с десетични знаци';

  @override
  String get moneyDecimalSeparatorSection => 'Десетичен разделител';

  @override
  String get moneyNegativeStyleSection =>
      'Вид на положителните и отрицателните числа';

  @override
  String get moneyNegativeStyleDefault => 'С цвят';

  @override
  String get moneyNegativeStyleSign => 'Със знак +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Със скоби ( )';

  @override
  String get dateFormatLabel => 'Формат на датата';

  @override
  String get overviewDisplayModeLabel => 'Изглед на прегледа';

  @override
  String get chooseOverviewDisplayMode => 'Изберете изглед';

  @override
  String get overviewModeMoneyInOut => 'Постъпления/Плащания';

  @override
  String get overviewModeBalance => 'Начален/краен баланс';

  @override
  String get openingBalanceLabel => 'Начален баланс';

  @override
  String get closingBalanceLabel => 'Краен баланс';

  @override
  String get todayAllowance => 'Остават за харчене днес';

  @override
  String get todayAllowanceOver => 'Бюджетът за месеца е надхвърлен';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'остават $days дни',
      one: 'остава $days ден',
    );
    return 'По месечните бюджети, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Месечни лимити';

  @override
  String periodLimitTitle(String period) {
    return 'Лимити: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Остават $days дни',
      one: 'Остава $days ден',
    );
    return '$_temp0, по $amount на ден';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'остават $days дни',
      one: 'остава $days ден',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Ежемесечно';

  @override
  String get budgetGroupOther => 'Други периоди';

  @override
  String budgetOverBy(String amount) {
    return 'Преразход $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Остават $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Лимит $amount';
  }

  @override
  String get budgetProjected => 'Прогноза';

  @override
  String get noBudgetsForFilter => 'Няма бюджети с такъв период';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Бюджет „$name“: остават $left, а след тази транзакция – $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Бюджет „$name“: остават $left, тази транзакция го надхвърля с $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Бюджет „$name“ вече е надхвърлен с $over';
  }

  @override
  String get filterAll => 'Всички';

  @override
  String get filterExpense => 'Разход';

  @override
  String get filterIncome => 'Приход';

  @override
  String get filterDebt => 'Дълг';

  @override
  String get filterTransfer => 'Прехвърляне';

  @override
  String get noTransactionsOfType => 'Няма транзакции от този тип за периода';

  @override
  String get moneyDifference => 'Разлика';

  @override
  String get otherCategory => 'Друго';

  @override
  String get accountGroupMoney => 'Моите пари';

  @override
  String get accountGroupSecurity => 'Сигурност и настройки';

  @override
  String get freePlanShort => 'Безплатно';

  @override
  String get yesterdayShort => 'Вчера';

  @override
  String get todayShort => 'Днес';

  @override
  String get themeDark => 'Тъмна';

  @override
  String get themeSystem => 'Система';

  @override
  String get forgotPassword => 'Забравена парола?';

  @override
  String get forgotPasswordTitle => 'Забравена парола';

  @override
  String get forgotPasswordIntro =>
      'Въведете имейла, с който сте се регистрирали. Ще ви изпратим връзка за нова парола.';

  @override
  String get sendResetLink => 'Изпращане на връзка';

  @override
  String get backToLogin => 'Назад към входа';

  @override
  String get resendResetLink => 'Не я получихте? Изпратете пак';

  @override
  String get resetLinkSentTitle => 'Проверете пощата си';

  @override
  String resetLinkSentMessage(String email) {
    return 'Ако $email е регистриран, връзката за нова парола ще пристигне до няколко минути. Проверете и папката за спам.';
  }

  @override
  String get deleteAccount => 'Изтриване на профила';

  @override
  String get deleteForever => 'Изтриване завинаги';

  @override
  String get deleteAccountWarningTitle => 'Това действие е необратимо';

  @override
  String get deleteAccountWarning =>
      'Всичките ви портфейли, транзакции, бюджети, цели, напомняния и текущият ви план ще бъдат изтрити от сървъра и от това устройство. Ако искате копие, първо експортирайте CSV.';

  @override
  String get deleteAccountPasswordHint =>
      'Въведете паролата си за потвърждение';

  @override
  String get deleteAccountGoogleHint =>
      'Регистрирахте се с Google и нямате парола?';

  @override
  String get confirmWithGoogle => 'Потвърждаване с Google';

  @override
  String get deleteAccountConfirmTitle => 'Да се изтрие ли този профил?';

  @override
  String get deleteAccountConfirmMessage =>
      'Всички данни се изтриват веднага и не могат да се възстановят.';

  @override
  String get newCategory => 'Нова категория';

  @override
  String get parentCategoryLabel => 'Основна категория';

  @override
  String get noParentCategory => 'Няма';

  @override
  String get futureTransactionHint =>
      'Планирано: балансът се променя едва на тази дата.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Включва разходите в подкатегориите: $names';
  }

  @override
  String get addCategory => 'Добавяне на категория';

  @override
  String get editCategory => 'Редактиране на категория';

  @override
  String get categoryNameHint => 'Име на категорията';

  @override
  String get categoryGroupLabel => 'Група';

  @override
  String get chooseCategoryGroup => 'Изберете група';

  @override
  String get chooseIcon => 'Изберете икона';

  @override
  String get iconGroupFamily => 'Семейство';

  @override
  String get iconGroupMoney => 'Пари';

  @override
  String get iconLabel => 'Икона';

  @override
  String get myCategoriesSection => 'Ваши';

  @override
  String get systemCategoriesSection => 'Вградени';

  @override
  String get noCustomCategories =>
      'Не сте създали категории. Докоснете, за да добавите.';

  @override
  String get categoryHidden => 'Скрити';

  @override
  String get hideCategory => 'Скриване';

  @override
  String get showCategory => 'Показване отново';

  @override
  String deleteCategoryTitle(String name) {
    return 'Да се изтрие ли категорията $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Транзакциите и бюджетите ви не се засягат. Категория, която се използва, може само да се скрие, не и да се изтрие.';

  @override
  String get accountGroupInfo => 'Информация';

  @override
  String get contactUs => 'Свържете се с нас';

  @override
  String get registerAgreement =>
      'Със създаването на акаунт приемате [Условията за ползване] и [Политиката за поверителност].';

  @override
  String get termsOfUse => 'Условия за ползване';

  @override
  String get privacyPolicy => 'Политика за поверителност';

  @override
  String get openSourceLicenses => 'Лицензи с отворен код';

  @override
  String get aboutDescription =>
      'Следете разходите, портфейлите, бюджетите и целите си за спестяване.';

  @override
  String get faqCurrencyQ =>
      'Защо портфейлът ми в USD не е включен в общата сума?';

  @override
  String get faqCurrencyA =>
      'Всяка валута се брои отделно и никога не се превалутира. Курсовете се менят всеки ден и общата сума не би била реален баланс.';

  @override
  String get faqFutureQ => 'Бъдещите транзакции влизат ли в бюджета ми?';

  @override
  String get faqFutureA =>
      'Още не. Транзакция, записана предварително, се брои за похарчена едва когато настъпи датата ѝ.';

  @override
  String get faqAllowanceQ => 'Как се изчислява „Остават за харчене днес“?';

  @override
  String get faqAllowanceA =>
      'Това е остатъкът от месечния бюджет, разделен на оставащите дни, включително днес. Ако нямате месечен бюджет, картата е скрита.';

  @override
  String get faqOfflineQ => 'Мога ли да използвам приложението офлайн?';

  @override
  String get faqOfflineA =>
      'Да, за портфейли, транзакции и бюджети: те се изпращат, щом отново сте онлайн. За категории, напомняния и периодични транзакции е нужна връзка.';

  @override
  String get faqCategoryQ => 'Защо не мога да изтрия категория?';

  @override
  String get faqCategoryA =>
      'Категория, използвана в транзакция, бюджет или периодично правило, може само да се скрие. Тя вече не се показва при избор, но историята ви остава непокътната.';

  @override
  String get faqDeviceQ => 'Ще загубя ли данните си, ако сменя телефона?';

  @override
  String get faqDeviceA =>
      'Не. Влезте със същия профил и те се изтеглят автоматично. Само първо отворете приложението онлайн на стария телефон, за да се изпрати записаното офлайн.';

  @override
  String get comingSoon => 'Очаквайте скоро';

  @override
  String get plansComingSoonMessage =>
      'Тези планове още се подготвят и не могат да се купят. Всичко в безплатната версия работи както обикновено.';

  @override
  String get transactionTypeLabel => 'Вид транзакция';

  @override
  String get categoryTypeLabel => 'Вид категория';

  @override
  String get clearFilter => 'Изчистване на филтъра';

  @override
  String get shareWallet => 'Споделяне на портфейл';

  @override
  String get inviteByEmail => 'Покана по имейл';

  @override
  String get shareWalletExplanation =>
      'Поканените трябва да приемат, преди да видят портфейла. Те виждат всички транзакции в него и имената на създадените от вас категории. Само вие можете да редактирате и изтриете портфейла и да каните други.';

  @override
  String get shareWaiting => 'Чака приемане';

  @override
  String get permissionView => 'Само преглед';

  @override
  String get permissionWrite => 'Може да добавя транзакции';

  @override
  String get permissionViewDescription =>
      'Вижда баланса и транзакциите, но не може да променя нищо.';

  @override
  String get permissionWriteDescription =>
      'Може да добавя транзакции и да редактира или изтрива добавените от него.';

  @override
  String get removeMember => 'Премахване от портфейла';

  @override
  String get cancelInvitation => 'Отмяна на поканата';

  @override
  String get shareEmptyTitle => 'Този портфейл още не е споделен';

  @override
  String get shareEmptyHint =>
      'Поканете някого по имейл, за да следите портфейла заедно.';

  @override
  String get inviteEmailHint => 'Имейл на поканения';

  @override
  String get inviteExplanation =>
      'Ще получи имейл и ще види поканата в приложението, когато влезе точно с този имейл. Ако няма профил, ще я види, след като се регистрира с този имейл.';

  @override
  String get sendInvitation => 'Изпращане на покана';

  @override
  String get walletInvitations => 'Покани за портфейли';

  @override
  String get noInvitationsTitle => 'Няма покани';

  @override
  String get noInvitationsHint =>
      'Когато някой ви покани в споделен портфейл, поканата ще се покаже тук.';

  @override
  String get declineInvitation => 'Отказване';

  @override
  String get acceptInvitation => 'Приемане';

  @override
  String get sharedWithMe => 'Споделени с вас';

  @override
  String get walletOwnerLabel => 'Собственик';

  @override
  String get yourPermissionLabel => 'Вашите права';

  @override
  String get leaveWallet => 'Напускане на портфейла';

  @override
  String get readOnlyTransactionNote =>
      'Можете само да преглеждате тази транзакция.';

  @override
  String changePermissionTo(String permission) {
    return 'Промяна на: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name вече няма да вижда този портфейл. Добавените транзакции остават.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Поканата, изпратена до $email, вече няма да важи.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Покана от $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Чакащи: $count';
  }

  @override
  String get walletEventsShared =>
      'Хората, с които споделяте портфейл, виждат и събитията, свързани с него.';

  @override
  String walletOfOwner(String name) {
    return 'Собственик: $name';
  }

  @override
  String recordedBy(String name) {
    return 'от $name';
  }

  @override
  String get recordedByMe => 'Добавено от вас';

  @override
  String get recorder => 'Добавено от';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Вече няма да виждате $wallet. Добавените от вас транзакции остават в портфейла на $owner.';
  }

  @override
  String get verifyEmail => 'Потвърждаване на имейла';

  @override
  String get emailNotVerified => 'Непотвърден';

  @override
  String get wrongEmailGoBack => 'Грешен имейл? Върнете се и го поправете';

  @override
  String get verifyEmailReason =>
      'Поканите за портфейли се изпращат по имейл, затова трябва да е сигурно, че адресът е ваш.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Потвърдете имейла си, за да видите поканите';

  @override
  String verificationCodeSent(String email) {
    return 'Изпратихме 6-цифрен код до $email. Той важи 15 минути. Проверете и папката за спам.';
  }

  @override
  String get resendCode => 'Повторно изпращане на кода';

  @override
  String resendCodeIn(int seconds) {
    return 'Повторно изпращане след $seconds с';
  }

  @override
  String get confirmCode => 'Потвърждаване';

  @override
  String get appLock => 'Заключване на приложението';

  @override
  String get appLockWithPin => 'Заключване с PIN код';

  @override
  String get appLockOn => 'Вкл.';

  @override
  String get appLockOff => 'Изкл.';

  @override
  String get appLockExplain =>
      'Приложението се заключва при повторно отваряне или след като сте извън него 30 секунди или повече. Изходът от профила изключва заключването.';

  @override
  String get unlockWithBiometrics => 'Отключване с пръстов отпечатък или лице';

  @override
  String get biometricReason =>
      'Потвърдете, че сте вие, за да отворите приложението';

  @override
  String get changePin => 'Промяна на PIN кода';

  @override
  String get createPin => 'Създайте PIN код';

  @override
  String get createPinHint => 'Изберете цифри, които знаете само вие';

  @override
  String get repeatPin => 'Повторете PIN кода';

  @override
  String get repeatPinHint => 'Въведете отново същите цифри';

  @override
  String get useFourDigitPin => 'Използване на 4-цифрен PIN';

  @override
  String get useSixDigitPin => 'Използване на 6-цифрен PIN';

  @override
  String get enterPin => 'Въведете PIN код';

  @override
  String get enterCurrentPin => 'Въведете текущия PIN код';

  @override
  String get wrongPin => 'Грешен PIN код';

  @override
  String get pinMismatch => 'PIN кодовете не съвпадат. Започнете отначало.';

  @override
  String get pinTooEasy =>
      'Този PIN код е твърде лесен за отгатване. Изберете друг.';

  @override
  String get pinErase => 'Изтриване на цифра';

  @override
  String get forgotPin => 'Забравен PIN код';

  @override
  String get forgotPinExplain =>
      'Ще излезете от профила си. Влезте отново и задайте нов PIN код. Данните на това устройство се запазват.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунди',
      one: '$seconds секунда',
    );
    return 'Твърде много грешни опити. Опитайте отново след $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Въведени цифри: $count от $total';
  }

  @override
  String get debtBook => 'Тефтер с дългове';

  @override
  String get addDebt => 'Добавяне на дълг';

  @override
  String get debtOwedToMe => 'Дължат ми';

  @override
  String get debtIOwe => 'Аз дължа';

  @override
  String get debtSettled => 'Уредени';

  @override
  String get debtTheyOweMe => 'Още ми дължи';

  @override
  String get debtIOweThem => 'Още дължа';

  @override
  String get debtCollect => 'Записване на върнато на мен';

  @override
  String get debtRepay => 'Записване на погасяване';

  @override
  String get debtSetReminder => 'Задаване на напомняне';

  @override
  String get debtPerson => 'Длъжник/кредитор';

  @override
  String get debtPersonHint => 'Въведете име';

  @override
  String debtSamePerson(String name) {
    return 'Използвай името, което вече е в тефтера с дългове: $name';
  }

  @override
  String get debtRename => 'Преименуване или обединяване';

  @override
  String debtMergeWith(String target) {
    return 'Обединяване с $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Преименуване на $source на $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Всички заеми и връщания на името на $source ще получат новото име.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Всички заеми и връщания на името на $source ще преминат към $target. Обединявай само ако е един и същ човек, защото това не може да се отмени.';
  }

  @override
  String get debtDueDate => 'Краен срок';

  @override
  String get debtNoDueDate => 'Без срок';

  @override
  String get debtClearDueDate => 'Премахване на срока';

  @override
  String get debtDueToday => 'Срокът е днес';

  @override
  String get debtUnnamed => 'Без име';

  @override
  String get debtUnnamedHint => 'Добавете име, за да влезе в тефтера с дългове';

  @override
  String get debtNotCountedYet => 'предстои, още не се брои';

  @override
  String get debtPersonEmpty => 'Тук не остава нищо.';

  @override
  String get debtBookEmpty =>
      'Все още няма дългове. Записвайте дадените и взетите назаем пари с име и приложението ще следи остатъка.';

  @override
  String get debtBookExplain =>
      'Остатъците се изчисляват от транзакциите тип „Дълг“ с посочено име. Когато част бъде върната, запишете връщане или погасяване със същото име. Лихвата записвайте отделно като приход или разход.';

  @override
  String debtDueOn(String date) {
    return 'Срок $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'просрочен с $days дни',
      one: 'просрочен с $days ден',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дълга без име',
      one: '$count дълг без име',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Получаване от $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Връщане на $name: $amount';
  }

  @override
  String get quickEntry => 'Бързо въвеждане';

  @override
  String get quickEntryHint => 'напр. кафе 2,50';

  @override
  String get quickEntryExamples =>
      'Напишете ред със сума и приложението избира категорията:\n• обяд 8 вчера\n• бензин 50 в понеделник\n• дадох назаем на Иван 50';

  @override
  String get quickEntryNoAmount => 'Още няма сума';

  @override
  String get quickEntryEditMore => 'Още подробности';

  @override
  String get quickEntryDate => 'Дата';

  @override
  String get importFile => 'Импортиране от CSV/Excel';

  @override
  String get importIntro =>
      'Пренесете транзакции от друго приложение или таблица.';

  @override
  String get importHelp =>
      'Файл .xlsx или .csv с колона за дата и колона за сума. Ако има колони за категория, портфейл и бележка, и те се използват.\n\nПреглеждате всичко преди импортирането и можете да го отмените веднага след това.';

  @override
  String get importChooseFile => 'Избор на файл';

  @override
  String get importOtherFile => 'Избор на друг файл';

  @override
  String get importNeedWallet =>
      'Преди импортиране създайте поне един портфейл.';

  @override
  String get importColumns => 'Колони във файла';

  @override
  String get importColumnsMissing =>
      'Посочете кои колони съдържат датата и сумата.';

  @override
  String get importColumnNone => 'Няма';

  @override
  String get importFieldDate => 'Дата';

  @override
  String get importFieldAmount => 'Сума';

  @override
  String get importFieldMoneyIn => 'Постъпления';

  @override
  String get importFieldMoneyOut => 'Плащания';

  @override
  String get importFieldType => 'Вид (приход/разход)';

  @override
  String get importFieldCategory => 'Категория';

  @override
  String get importFieldWallet => 'Портфейл';

  @override
  String get importFieldCurrency => 'Валута';

  @override
  String get importFieldNote => 'Бележка';

  @override
  String get importFieldPerson => 'Длъжник/кредитор';

  @override
  String get importFieldDueDate => 'Краен срок';

  @override
  String get importWallets => 'Импортиране в портфейл';

  @override
  String get importWalletUnnamed => 'Всички транзакции';

  @override
  String get importCategories => 'Категории, които още ги няма в приложението';

  @override
  String get importCategoryUnnamed => 'Без посочена категория';

  @override
  String get importSimilarNames => 'Сходни имена';

  @override
  String get importSimilarNamesHelp =>
      'Включи, ако е един и същ човек, за да не го раздели тефтерът с дългове на двама.';

  @override
  String importRecordAs(String name, String target) {
    return 'Записване на $name като $target';
  }

  @override
  String get importKeepBalance => 'Запазване на балансите на портфейлите';

  @override
  String get importKeepBalanceHelp =>
      'Включете, ако балансите вече са верни: приложението добавя една корекция преди първата транзакция. Изключете за нов, празен портфейл.';

  @override
  String get importBalanceAfter => 'Баланс след импортирането';

  @override
  String get importSample => 'Предварителен преглед';

  @override
  String get importNothing => 'Няма нови транзакции за импортиране.';

  @override
  String get importTransfersNote =>
      'Прехвърлянията се записват като корекции на баланса, а не като приход или разход.';

  @override
  String get importUndo => 'Отмяна';

  @override
  String get importUndone => 'Отменено. Създадените категории са запазени.';

  @override
  String get importFinish => 'Готово';

  @override
  String get importNoGroup =>
      'Групите категории още не са заредени. Свържете се с интернет и опитайте отново.';

  @override
  String importCategoryNew(String name) {
    return 'Създаване на „$name“';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count транзакции',
      one: '$count транзакция',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count реда не можаха да се импортират',
      one: '$count ред не можа да се импортира',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Ред $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропуснати са $count транзакции, които вече са',
      one: 'Пропусната е $count транзакция, която вече е',
    );
    return '$_temp0 във вашите записи.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count транзакции',
      one: '$count транзакция',
    );
    return 'Импортиране на $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортирани са $count транзакции',
      one: 'Импортирана е $count транзакция',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count транзакции',
      one: '$count транзакция',
    );
    return '$_temp0, $from – $to';
  }

  @override
  String get events => 'Събития';

  @override
  String get eventAdd => 'Добавяне на събитие';

  @override
  String get eventNew => 'Ново събитие';

  @override
  String get eventEdit => 'Редактиране на събитие';

  @override
  String get eventEmpty => 'Все още няма събития';

  @override
  String get eventExplanation =>
      'Групирайте приходите и разходите по един повод, например пътуване или сватба, за да видите колко е струвал.';

  @override
  String get eventRunning => 'В ход';

  @override
  String get eventFinished => 'Приключило';

  @override
  String get eventLoadFailed => 'Събитията не можаха да се заредят';

  @override
  String get eventName => 'Име на събитието';

  @override
  String get eventNameHint => 'Например: Пътуване до Дананг';

  @override
  String get eventStart => 'Начална дата';

  @override
  String get eventEnd => 'Крайна дата';

  @override
  String get eventNoEnd => 'Не е зададено';

  @override
  String get eventWallet => 'Портфейл';

  @override
  String get eventAllWallets => 'Всички мои портфейли';

  @override
  String get eventEndBeforeStart =>
      'Крайната дата не може да е преди началната.';

  @override
  String eventFromDate(String date) {
    return 'От $date';
  }

  @override
  String get eventSpent => 'Похарчено';

  @override
  String get eventReceived => 'Получено';

  @override
  String get eventNothingYet => 'Няма транзакции';

  @override
  String get eventNoTransactions =>
      'Все още няма транзакции. Изберете това събитие в „Още подробности“, когато добавяте транзакция, или включете режима за пътуване, за да се избира само.';

  @override
  String get eventNone => 'Без събитие';

  @override
  String get eventChoose => 'Изберете събитие';

  @override
  String get eventDeleteTitle => 'Изтриване на събитието';

  @override
  String eventDeleteMessage(String name) {
    return 'Да се изтрие ли „$name“? Транзакциите му остават в записите ви.';
  }

  @override
  String get travelMode => 'Режим за пътуване';

  @override
  String get travelModeHelp =>
      'Новите транзакции влизат автоматично в това събитие. Режимът се изключва, когато събитието приключи.';

  @override
  String get travelModeOn => 'Вкл.';

  @override
  String get moreDetails => 'Още подробности';

  @override
  String get excludeFromReport => 'Изключване от отчетите';

  @override
  String get excludeFromReportHelp =>
      'Пак променя баланса на портфейла, но не влиза в приходите, разходите, бюджетите и отчетите.';

  @override
  String get excludedIncomeRow => 'Приходи извън отчетите';

  @override
  String get excludedExpenseRow => 'Разходи извън отчетите';

  @override
  String get transferFee => 'Такса за прехвърляне';

  @override
  String get transferFeeAdd => 'Добавяне на такса';

  @override
  String get transferFeeHelp =>
      'Таксата се записва като отделен разход в изходния портфейл.';

  @override
  String get transferFeeCategory => 'Категория на таксата';

  @override
  String get transferFeeNote => 'Такса за прехвърляне';

  @override
  String suggestedCategory(String name) {
    return 'Предложение: $name';
  }

  @override
  String get walletTypeCredit => 'Кредитна карта';

  @override
  String get walletTypeCreditSubtitle =>
      'Следете лимита, дължимото и датата на плащане';

  @override
  String get creditLimit => 'Кредитен лимит';

  @override
  String get creditOwed => 'Дължима сума';

  @override
  String get creditOwedAtStart => 'Начална дължима сума';

  @override
  String get creditOwedHelp =>
      'Въведете салдото от последното извлечение. Всеки разход с картата увеличава дължимото, а прехвърлянето на пари в нея го погасява.';

  @override
  String get creditAvailable => 'Наличен кредит';

  @override
  String get statementDay => 'Ден на извлечението';

  @override
  String get paymentDueDay => 'Ден за плащане';

  @override
  String dayOfEveryMonth(int day) {
    return 'Ден $day от всеки месец';
  }

  @override
  String get dayOfMonthNote =>
      'В месеците без такова число се използва последният ден от месеца.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'след $days дни',
      one: 'утре',
      zero: 'днес',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'срок след $days дни',
      one: 'срок утре',
      zero: 'срок днес',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Дължите $amount';
  }

  @override
  String get nextDueDate => 'Следващ срок за плащане';

  @override
  String get payCredit => 'Погасяване на картата';

  @override
  String get archived => 'Архивиран';

  @override
  String get archiveWallet => 'Архивиране на портфейла';

  @override
  String get unarchiveWallet => 'Връщане на портфейла от архива';

  @override
  String archiveWalletTitle(String name) {
    return 'Да се архивира ли портфейлът $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Портфейлът изчезва от списъците за избор и вече не влиза в общия баланс. Старите му транзакции остават в записите и отчетите.\n\nПериодичните транзакции за него се изключват. Ако върнете портфейла, трябва сами да ги включите отново.';

  @override
  String get archivedWalletNote =>
      'Портфейлът е архивиран, затова не можете да добавяте транзакции в него.';

  @override
  String get walletEditHint =>
      'Плъзнете дръжката вляво, за да пренаредите. Изключете превключвател, за да не влиза портфейлът в общата сума.';

  @override
  String get walletCategories => 'Категории на портфейла';

  @override
  String get walletCategoriesAll => 'Използват се всички категории';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изключени са $count категории',
      one: 'Изключена е $count категория',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Изключените категории не се показват при добавяне на транзакция в този портфейл. Старите транзакции и отчети не се променят.';

  @override
  String get turnAllOn => 'Включване на всички';

  @override
  String get turnAllOff => 'Изключване на всички';

  @override
  String get categoryWallets => 'Портфейли, които я използват';

  @override
  String get categoryWalletsHelp =>
      'Изключите ли категорията за портфейл, тя не се показва при добавяне на транзакция в него. Старите транзакции и отчети не се променят.';

  @override
  String get mergeCategory => 'Обединяване с друга';

  @override
  String get mergeAction => 'Обединяване';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Да се обедини ли $source с $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count транзакции се преместват',
      one: '$count транзакция се премества',
    );
    return '$_temp0 в $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подкатегории се преместват',
      one: '$count подкатегория се премества',
    );
    return '$_temp0 в $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бюджета се преместват',
      one: '$count бюджет се премества',
    );
    return '$_temp0 в $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бюджета се премахват',
      one: '$count бюджет се премахва',
    );
    return '$_temp0, защото $target вече има бюджет за този период.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Категорията $source се изтрива. Това е необратимо.';
  }

  @override
  String get noMergeTarget => 'Няма категория от същия вид за обединяване.';

  @override
  String get sortCategories => 'Сортиране';

  @override
  String get sortByName => 'По име';

  @override
  String get sortByFrequency => 'Най-използвани';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString транзакции',
      one: '$countString транзакция',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Баланс в края на деня';

  @override
  String get viewMode => 'Изглед';

  @override
  String get viewByTransaction => 'По транзакции';

  @override
  String get viewByCategory => 'По категории';

  @override
  String get viewCalendar => 'Календар';

  @override
  String get calendarTitle => 'Календар на транзакциите';

  @override
  String get calendarDayEmpty => 'Няма транзакции на този ден.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'В клетките се показва само $currency. Докоснете ден, за да видите всички транзакции.';
  }

  @override
  String get advancedSearch => 'Разширено търсене';

  @override
  String get searchResults => 'Резултати от търсенето';

  @override
  String get searchResetFilters => 'Нулиране';

  @override
  String get allCategoriesOption => 'Всички категории';

  @override
  String get amountFrom => 'Сума от';

  @override
  String get amountTo => 'Сума до';

  @override
  String get anyDate => 'Всяка';

  @override
  String get amountRangeInvalid => 'Долната сума не може да надвишава горната.';

  @override
  String get searchNothingFound =>
      'Няма съвпадащи транзакции. Опитайте с по-малко условия.';

  @override
  String get searchTotalsNote =>
      'Постъпленията и плащанията не включват прехвърляния, корекции на баланса и транзакции извън отчетите.';

  @override
  String get duplicateTitle => 'Дублиране на транзакцията';

  @override
  String get duplicateNotCopied => 'Снимките и крайният срок не се копират.';

  @override
  String get duplicateEditFirst => 'Редактиране преди запазване';

  @override
  String get duplicateDone => 'Транзакцията е дублирана';

  @override
  String duplicateDoneOn(String date) {
    return 'Новата транзакция е с дата $date.';
  }

  @override
  String get viewAction => 'Отваряне';

  @override
  String get previousDay => 'Предишен ден';

  @override
  String get nextDay => 'Следващ ден';

  @override
  String get photos => 'Снимки';

  @override
  String photosHelp(int max) {
    return 'Касови бележки, фактури... до $max снимки.';
  }

  @override
  String get addPhoto => 'Добавяне на снимка';

  @override
  String get removePhoto => 'Премахване на снимката';

  @override
  String get takePhoto => 'Снимане';

  @override
  String get chooseFromLibrary => 'Избор от галерията';

  @override
  String get photoOpenFailed =>
      'Камерата или галерията не можа да се отвори. Проверете разрешенията на приложението в настройките на устройството.';

  @override
  String photoUnsupported(int size) {
    return 'Тази снимка не може да се използва. Изберете JPG, PNG или WebP до $size MB.';
  }

  @override
  String get photoLoadFailed => 'Снимката не е заредена';

  @override
  String photoCounter(int index, int total) {
    return 'Снимка $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Бюджетът обхваща';

  @override
  String get budgetScopeTotalHelp => 'Всички разходи за периода';

  @override
  String get budgetScopeCategoriesHelp =>
      'Една или повече категории с общ лимит';

  @override
  String get remainingCategories => 'Останалите категории';

  @override
  String get budgetScopeRemainingHelp =>
      'Разходи в категории без собствен бюджет за същия период';

  @override
  String doneWithCount(int count) {
    return 'Готово ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Влиза в „$parent“';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Вече има бюджет „$name“ за $range. Редактирайте го или изберете други категории или друг период.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names и още $count';
  }

  @override
  String get finishedBudgets => 'Приключили бюджети';

  @override
  String get noFinishedBudgets =>
      'Все още няма приключили бюджети. Те се показват тук, когато периодът им свърши.';

  @override
  String get firstDayOfMonthLabel => 'Първи ден от месеца';

  @override
  String get firstDayOfMonthHelp =>
      'Изберете деня на заплатата си и „този месец“ ще тече от него до предишния ден на следващия месец. Важи за прегледа, транзакциите, отчетите и новите бюджети на това устройство. Съществуващите бюджети запазват периода си.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Средно за предходните $count месеца',
      one: 'Средно за предходния месец',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Предишен месец';

  @override
  String get byMemberTitle => 'По участници';

  @override
  String get byMemberMe => 'Вие';

  @override
  String get bills => 'Сметки';

  @override
  String get billAdd => 'Добавяне на сметка';

  @override
  String get billEdit => 'Редактиране на сметка';

  @override
  String get billEmpty => 'Все още няма сметки';

  @override
  String get billExplanation =>
      'Ток, вода, интернет, учебни такси... Получавате напомняне, когато наближи срокът, а сметката се записва едва когато докоснете „Плащане“.';

  @override
  String get billOverdue => 'Просрочена';

  @override
  String get billDueSoon => 'Със срок до 7 дни';

  @override
  String get billLater => 'Предстоящи';

  @override
  String get billFinished => 'Приключени';

  @override
  String get billPay => 'Плащане';

  @override
  String get billSkip => 'Пропускане на периода';

  @override
  String billSkipTitle(String date) {
    return 'Да се пропусне ли периодът $date?';
  }

  @override
  String get billSkipMessage =>
      'Сметката минава към следващия период и не се записва разход.';

  @override
  String get billFinish => 'Приключване на сметката';

  @override
  String get billResume => 'Възобновяване на сметката';

  @override
  String get billDeleteTitle => 'Да се изтрие ли сметката?';

  @override
  String billDeleteMessage(String name) {
    return 'Да се изтрие ли „$name“? Вече записаните плащания остават в транзакциите ви.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Срок $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дни',
      one: '$days ден',
    );
    return 'просрочено с $_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Последен приключен период: $date';
  }

  @override
  String get billFirstDue => 'Първи срок за плащане';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сметки',
      one: '$count сметка',
    );
    return '$_temp0 за плащане';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, напомня да платите $amount ($category) от $wallet. Можете да променяте сумата при всяко плащане.';
  }

  @override
  String billActionFailed(String message) {
    return 'Не се получи: $message';
  }

  @override
  String get exportFile => 'Експортиране в CSV/Excel';

  @override
  String get exportTitle => 'Експортиране на транзакции';

  @override
  String get exportRange => 'Диапазон';

  @override
  String get exportAllTime => 'За цялото време';

  @override
  String get exportLastMonth => 'Миналият месец';

  @override
  String get exportThisYear => 'Тази година';

  @override
  String get exportCustomRange => 'По избор';

  @override
  String get exportType => 'Вид транзакция';

  @override
  String get exportAllTypes => 'Всички';

  @override
  String get exportFormat => 'Формат';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'се експортират $count транзакции',
      one: 'се експортира $count транзакция',
    );
    return 'Ще $_temp0.';
  }

  @override
  String get exportNothing => 'Няма транзакции за този избор.';

  @override
  String get exportTypeNote =>
      'Прехвърлянията и корекциите на баланса се включват само при „Всички“.';

  @override
  String get exportOfflineNote =>
      'Офлайн сте, затова файлът съдържа само данните на това устройство.';

  @override
  String get exportAction => 'Експортиране';

  @override
  String exportFailed(String message) {
    return 'Неуспешно експортиране: $message';
  }

  @override
  String get widgetAdd => 'Добавяне на транзакция';

  @override
  String get agree => 'Съгласявам се';

  @override
  String get send => 'Изпращане';

  @override
  String get skip => 'Пропускане';

  @override
  String get viewPlans => 'Вижте плановете';

  @override
  String get aiUnavailable =>
      'Функцията не е достъпна. Проверете връзката и опитайте по-късно.';

  @override
  String get aiNeedsPremium =>
      'За сканиране на касови бележки и AI асистента е нужен план Premium.';

  @override
  String get aiConsentTitle => 'Изпращане на данни към AI услуга';

  @override
  String get aiConsentBody =>
      'За тази функция приложението изпраща снимките на сканираните касови бележки, въпросите ви и свързаните данни от записите ви (суми, категории, бележки, имена на портфейли, имена на хора, на които дължите или давате назаем) към AI услугата Claude на Anthropic в САЩ.\n\nСървърът на приложението не съхранява разговора. Anthropic може да пази данните до 30 дни.\n\nМожете да изключите това по всяко време в „Настройки“.';

  @override
  String get aiConsentSetting => 'Изпращане на данни към AI';

  @override
  String get aiConsentOn => 'Разрешено';

  @override
  String get aiConsentOff => 'Не е разрешено';

  @override
  String get aiConsentRevoke =>
      'Сканирането на касови бележки и асистентът спират, докато не дадете съгласие отново.';

  @override
  String get turnOff => 'Изключване';

  @override
  String get scanReceipt => 'Сканиране на касова бележка';

  @override
  String get readingReceipt => 'Касовата бележка се чете...';

  @override
  String get receiptNoAmount =>
      'Сумата на касовата бележка не се чете. Въведете я сами.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Касовата бележка е в $currency, но нямате портфейл в $currency. Първоначалната сума е в бележката, въведете превалутираната.';
  }

  @override
  String get assistant => 'AI асистент';

  @override
  String get assistantIntro =>
      'Питайте за разходите си с обикновени думи. Асистентът само чете записите ви и никога не добавя или променя нищо.';

  @override
  String get assistantSampleTop => 'За какво харча най-много този месец?';

  @override
  String get assistantSampleCompare => 'Къде харча повече от миналия месец?';

  @override
  String get assistantSampleBudget => 'Кои бюджети са на изчерпване?';

  @override
  String get assistantHint => 'Напишете въпрос';

  @override
  String get assistantThinking => 'Преглеждаме записите ви...';

  @override
  String get assistantDisclaimer =>
      'AI може да греши. Проверявайте важните числа.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Остават ви $count въпроса',
      one: 'Остава ви $count въпрос',
    );
    return '$_temp0 за днес.';
  }

  @override
  String get bankInbox => 'Банкови транзакции';

  @override
  String bankItemsWaiting(int count) {
    return 'Банкови транзакции за преглед: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Няма нищо за преглед. Когато банката ви съобщи за постъпление или плащане, то се показва тук за потвърждение.';

  @override
  String get bankRecord => 'Записване';

  @override
  String get bankMaybeRecorded =>
      'В записите ви вече има същата сума за този ден.';

  @override
  String get bankNeedsVndWallet =>
      'Нужен ви е портфейл във VND, който още не е свързан.';

  @override
  String get bankReadTitle => 'Четене на банкови известия';

  @override
  String get bankReadSubtitle => 'Обработва се на това устройство';

  @override
  String get bankReadDisclosure =>
      'Приложението ще чете известията от банкови приложения и електронни портфейли, за да открива постъпления и плащания, дори когато е затворено.\n\nИзвестията остават на това устройство и никога не се изпращат към сървъра. Приложението не пази известия с кодове за потвърждение и пренебрегва другите приложения.\n\nНа следващия екран включете това приложение в списъка на Android.';

  @override
  String get bankReadOffTitle => 'Спиране на четенето на известия';

  @override
  String get bankReadOffBody =>
      'Транзакциите от известия, които не сте записали, ще бъдат изтрити. Записаните остават.';

  @override
  String get bankLinks => 'Свързани банки';

  @override
  String get bankLinksSubtitle => 'Получаване на транзакции чрез SePay';

  @override
  String get bankLinkIntro =>
      'SePay е услуга, която следи промените в баланса. Създавате профил и свързвате банката си там. Приложението никога не иска и не вижда банковата ви парола.';

  @override
  String get bankLinkAdd => 'Свързване на портфейл';

  @override
  String get bankLinkPickWallet => 'Портфейл за банковата сметка';

  @override
  String get bankLinkWaiting => 'Все още няма получени транзакции';

  @override
  String bankLinkLast(String date) {
    return 'Последно получена: $date';
  }

  @override
  String get bankLinkNewKey => 'Нов ключ';

  @override
  String get bankLinkNewKeyConfirm =>
      'Старият ключ спира да работи. Поставете новия в SePay, за да продължите да получавате транзакции.';

  @override
  String get bankLinkRemove => 'Премахване на връзката';

  @override
  String get bankLinkRemoveConfirm =>
      'Транзакциите, които не сте записали за този портфейл, ще бъдат премахнати. Записаните остават.';

  @override
  String get bankLinkStep1 =>
      'Създайте профил в sepay.vn и добавете банковата си сметка.';

  @override
  String get bankLinkStep2 =>
      'Отворете WebHooks, добавете webhook и изберете постъпления и плащания.';

  @override
  String get bankLinkStep3 => 'Поставете адреса по-долу като URL за извикване.';

  @override
  String get bankLinkStep4 =>
      'Изберете удостоверяване с API Key и поставете ключа по-долу.';

  @override
  String get bankLinkUrl => 'Адрес на webhook';

  @override
  String get bankLinkKey => 'Ключ';

  @override
  String get bankLinkKeyOnce =>
      'Ключът се показва само веднъж. Всеки, който го има, може да изпраща фалшиви транзакции в списъка ви, затова го пазете в тайна.';

  @override
  String get bankNeedsWallet =>
      'За да запишете това, ви трябва портфейл във VND.';

  @override
  String get errorUnexpected => 'Нещо се обърка. Опитайте отново.';

  @override
  String get errorTimeout =>
      'Сървърът не отговори навреме. Проверете връзката и опитайте отново.';

  @override
  String get errorOffline =>
      'Няма връзка със сървъра. Проверете връзката и опитайте отново.';

  @override
  String get errorCancelled => 'Заявката е отменена.';

  @override
  String get errorInsecure => 'Връзката със сървъра не е защитена.';

  @override
  String get errorDeviceLimit =>
      'Достигнахте лимита на устройства за плана си.';

  @override
  String get errorBadRequest => 'Част от данните не са валидни.';

  @override
  String get errorSessionExpired => 'Сесията ви изтече. Влезте отново.';

  @override
  String get errorForbidden => 'Нямате права за това действие.';

  @override
  String get errorNotFound => 'Нищо не е намерено.';

  @override
  String get errorConflict => 'Това вече съществува.';

  @override
  String get errorServer => 'Сървърът има проблем. Опитайте по-късно.';

  @override
  String get typeDebt => 'Заем';

  @override
  String get typeTransferOut => 'Изходящо прехвърляне';

  @override
  String get typeTransferIn => 'Входящо прехвърляне';

  @override
  String get transferInTitle => 'Получено прехвърляне';

  @override
  String transferTo(String wallet) {
    return 'До $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'От $wallet';
  }

  @override
  String get periodFuture => 'Предстоящи';

  @override
  String get periodThisQuarter => 'Това тримесечие';

  @override
  String get periodLastQuarter => 'Миналото тримесечие';

  @override
  String get periodLastYear => 'Миналата година';

  @override
  String get modeDay => 'По дни';

  @override
  String get modeWeek => 'По седмици';

  @override
  String get modeMonth => 'По месеци';

  @override
  String get modeQuarter => 'По тримесечия';

  @override
  String get modeYear => 'По години';

  @override
  String get modeCustom => 'Избран период';

  @override
  String get periodAll => 'За цялото време';

  @override
  String get freqDaily => 'Ежедневно';

  @override
  String get freqWeekly => 'Ежеседмично';

  @override
  String get freqBiweekly => 'На всеки две седмици';

  @override
  String get freqMonthly => 'Ежемесечно';

  @override
  String get freqQuarterly => 'На тримесечие';

  @override
  String get freqYearly => 'Ежегодно';

  @override
  String get reminderTypeGoal => 'Цел';

  @override
  String get unknownDevice => 'Устройство без име';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'преди $count дни',
      one: 'преди $count ден',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'преди $count месеца',
      one: 'преди $count месец',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Банкова сметка';

  @override
  String get walletTypeSavingsLabel => 'Спестявания';

  @override
  String get allWalletsScope => 'Всички портфейли';

  @override
  String get transactionsLoadFailed => 'Транзакциите не можаха да се заредят';

  @override
  String get notificationChannel => 'Известия';

  @override
  String get notificationsTitle => 'Известия';

  @override
  String get noNotificationsYet => 'Все още няма известия';

  @override
  String get notificationsExplanation =>
      'Тук ще се показват напомняния, сметки, бюджети и промени в споделените портфейли.';

  @override
  String get couldNotLoadNotifications => 'Известията не можаха да се заредят';

  @override
  String get unreadLabel => 'Непрочетено';

  @override
  String get csvType => 'Вид';

  @override
  String get csvCurrency => 'Валута';

  @override
  String get importBadDate => 'Датата не можа да се прочете';

  @override
  String get importBadAmount => 'Сумата не можа да се прочете';

  @override
  String get importZeroAmount => 'Сумата е 0';

  @override
  String get importAmountTooLarge => 'Сумата е твърде голяма';

  @override
  String get importEmptyFile => 'Файлът е празен.';

  @override
  String get importFileTooLarge =>
      'Файлът е твърде голям (най-много 10 MB). Разделете го на по-малки файлове.';

  @override
  String get importNoData => 'Във файла няма данни.';

  @override
  String get importBadEncoding =>
      'Текстът във файла не можа да се прочете. Запазете го отново като .xlsx или „CSV UTF-8“.';

  @override
  String get importOldExcel =>
      'Старите файлове на Excel (.xls) и файловете с парола не се поддържат. Отворете файла в Excel и го запазете като .xlsx или .csv.';

  @override
  String get importBadExcel =>
      'Файлът на Excel не можа да се прочете. Отворете го в Excel и го запазете отново.';

  @override
  String get importExcelTooLarge =>
      'Файлът на Excel е твърде голям. Разделете го на по-малки файлове.';

  @override
  String get importExcelNoData => 'Във файла на Excel няма данни.';

  @override
  String importColumn(int number) {
    return 'Колона $number';
  }

  @override
  String get uncategorized => 'Без категория';

  @override
  String get importBalanceNote => 'Корекция на баланса за импортиран файл';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from не може да се импортира в портфейл в $to';
  }

  @override
  String get categoryInUse =>
      'Категорията се използва и не може да се изтрие. Можете да я скриете.';

  @override
  String get categoryPendingSync =>
      'Някои транзакции в категорията още не са качени. Проверете връзката и опитайте отново.';

  @override
  String get googleNotConfigured =>
      'Входът с Google не е настроен за уеб версията.';

  @override
  String get googleNoToken =>
      'Google не потвърди самоличността ви. Опитайте отново.';

  @override
  String get reminderNotFound => 'Напомнянето не е намерено.';

  @override
  String get recurringNeedsWallet =>
      'Изберете портфейл за периодичната транзакция.';

  @override
  String get recurringNotFound => 'Периодичната транзакция не е намерена.';

  @override
  String get walletNotFound => 'Този портфейл го няма на устройството.';

  @override
  String get budgetNotFound => 'Този бюджет го няма на устройството.';

  @override
  String get perkWallets => 'Портфейли';

  @override
  String get perkDevices => 'Устройства';

  @override
  String get perkCategories => 'Собствени категории за разходи';

  @override
  String get perkAi => 'Сканиране на касови бележки и AI асистент';

  @override
  String get upgradeToPremium => 'Надграждане до Premium';

  @override
  String get premiumPlan => 'План Premium';

  @override
  String get purchaseFailed =>
      'Покупката не беше завършена. Ако не сте таксувани, опитайте отново.';

  @override
  String get purchasePending =>
      'Google Play изчаква плащането ви. Планът ще се активира, след като то премине.';

  @override
  String get purchaseNotConfirmed =>
      'Няма връзка със сървъра. Ако вече сте платили, планът ще се активира, когато отново сте онлайн.';

  @override
  String get noPurchaseToRestore =>
      'Не е намерен закупен план за този профил в Google.';

  @override
  String get subscribePlan => 'Абониране';

  @override
  String pricePerMonth(String price) {
    return '$price на месец';
  }

  @override
  String pricePerYear(String price) {
    return '$price на година';
  }

  @override
  String get planAutoRenews =>
      'Планът се подновява автоматично чрез Google Play, докато не го откажете. Можете да го откажете по всяко време в Google Play.';

  @override
  String get restorePurchase => 'Възстановяване на покупка';

  @override
  String get manageInGooglePlay => 'Управление на плана в Google Play';

  @override
  String get changePlan => 'Смяна на плана';

  @override
  String get changePlanNote =>
      'Google Play таксува новия план веднага и добавя към него оставащото време от текущия. Текущият план спира да се подновява.';

  @override
  String get planOnOtherGoogleAccount =>
      'Текущият ви план не е в този Google акаунт. Превключете към Google акаунта, с който сте го купили, и опитайте отново.';

  @override
  String get deleteAccountKeepsPlan =>
      'Изтриването на профила не отказва плана ви в Google Play. Първо го откажете там, за да не бъдете таксувани отново.';
}
