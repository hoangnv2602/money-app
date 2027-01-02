// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'С возвращением';

  @override
  String get loginCreateAccount => 'Создайте аккаунт';

  @override
  String get loginSubtitleLogin => 'Войдите, чтобы управлять финансами';

  @override
  String get loginSubtitleRegister => 'Зарегистрируйтесь, чтобы начать';

  @override
  String get fullName => 'Имя и фамилия';

  @override
  String get pleaseEnterFullName => 'Введите имя и фамилию';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Введите email';

  @override
  String get pleaseEnterValidEmail => 'Введите корректный email';

  @override
  String get password => 'Пароль';

  @override
  String get pleaseEnterPassword => 'Введите пароль';

  @override
  String get passwordTooShort => 'Пароль должен быть не короче 6 символов';

  @override
  String get login => 'Войти';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get or => 'Или';

  @override
  String get continueWithGoogle => 'Продолжить с Google';

  @override
  String get noAccountYetRegister => 'Нет аккаунта? Зарегистрируйтесь';

  @override
  String get alreadyHaveAccountLogin => 'Уже есть аккаунт? Войдите';

  @override
  String get language => 'Язык';

  @override
  String get chooseLanguage => 'Выберите язык';

  @override
  String get chooseWallet => 'Выберите кошелёк';

  @override
  String get noWalletsYetCreateOne =>
      'Кошельков пока нет. Сначала создайте кошелёк!';

  @override
  String get note => 'Заметка';

  @override
  String get enterNote => 'Введите заметку';

  @override
  String get chooseCategory => 'Выберите категорию';

  @override
  String get tabExpense => 'Расход';

  @override
  String get tabIncome => 'Доход';

  @override
  String get tabDebt => 'Долг';

  @override
  String get otherGroup => 'Другое';

  @override
  String get noCategoriesForThisType => 'Категорий этого типа пока нет';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Нет категорий по запросу «$keyword»';
  }

  @override
  String get search => 'Поиск';

  @override
  String get account => 'Аккаунт';

  @override
  String get reload => 'Обновить';

  @override
  String get manageAccount => 'Управление аккаунтом';

  @override
  String get savingsGoals => 'Цели накоплений';

  @override
  String get reminders => 'Напоминания';

  @override
  String get loggedInDevices => 'Устройства с входом';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get support => 'Поддержка';

  @override
  String get aboutUs => 'О приложении';

  @override
  String get logout => 'Выйти';

  @override
  String appVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get defaultUserName => 'Пользователь';

  @override
  String get freeAccountUpgrade => 'Бесплатный аккаунт';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · до $until';
  }

  @override
  String get myWallets => 'Мои кошельки';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кошелька',
      many: '$count кошельков',
      few: '$count кошелька',
      one: '$count кошелёк',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Данные аккаунта';

  @override
  String fullNameValue(String name) {
    return 'Имя: $name';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get close => 'Закрыть';

  @override
  String get currentPassword => 'Текущий пароль';

  @override
  String get newPasswordMinLength => 'Новый пароль (не короче 6 символов)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'После смены пароля можно выйти из аккаунта на других устройствах.';

  @override
  String get logoutAllDevicesTitle => 'Выйти на других устройствах?';

  @override
  String get logoutAllDevicesQuestion =>
      'Выйти из аккаунта на всех остальных устройствах, где выполнен вход?';

  @override
  String get keepAllDevicesLoggedIn => 'Нет, оставить';

  @override
  String get logoutAllDevicesConfirm => 'Выйти на всех';

  @override
  String get cancel => 'Отмена';

  @override
  String get change => 'Сменить';

  @override
  String get logoutConfirmMessage => 'Выйти на этом устройстве?';

  @override
  String get registerTitle => 'Регистрация';

  @override
  String get confirmPassword => 'Повторите пароль';

  @override
  String get pleaseConfirmPassword => 'Введите пароль ещё раз';

  @override
  String get passwordsDoNotMatch => 'Пароли не совпадают';

  @override
  String get navOverview => 'Обзор';

  @override
  String get navTransactions => 'Операции';

  @override
  String get navBudget => 'Бюджет';

  @override
  String get navTransactionSingular => 'Операция';

  @override
  String get transfer => 'Перевод';

  @override
  String get recurringShort => 'Регулярные';

  @override
  String get addNew => 'Добавить';

  @override
  String get couldNotLoadOverview => 'Не удалось загрузить обзор';

  @override
  String get retry => 'Повторить';

  @override
  String get totalBalance => 'Общий баланс';

  @override
  String totalBalanceExcluding(int count) {
    return 'Общий баланс (без скрытых кошельков: $count)';
  }

  @override
  String get totalBalanceHelpText => 'Это общий баланс всех ваших кошельков.';

  @override
  String viewAllCount(int count) {
    return 'Показать все ($count)';
  }

  @override
  String get noWalletsYet => 'Кошельков пока нет';

  @override
  String get notEnoughDataThisMonth =>
      'Недостаточно данных для анализа за этот месяц';

  @override
  String get totalExpense => 'Общий расход';

  @override
  String totalSpentValue(String amount) {
    return 'Всего потрачено: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Месяц $month/$year';
  }

  @override
  String get average => 'В среднем';

  @override
  String perDayValue(String amount) {
    return '$amount/день';
  }

  @override
  String get viewDetails => 'Подробнее';

  @override
  String get noPreviousMonthToCompare => 'нет прошлого месяца для сравнения';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% к прошлому месяцу';
  }

  @override
  String get spendingInsight => 'Итоги этого месяца';

  @override
  String get previousPeriod => 'Предыдущий период';

  @override
  String get nextPeriod => 'Следующий период';

  @override
  String get choosePeriod => 'Выберите период';

  @override
  String get spendingInsightHelpText =>
      'Категория с самыми большими расходами за месяц, средний расход в день и сравнение с прошлым месяцем.';

  @override
  String get reportThisMonth => 'Отчёт за этот месяц';

  @override
  String reportForMonth(int month, int year) {
    return 'Отчёт за $month/$year';
  }

  @override
  String get viewReport => 'Открыть отчёт';

  @override
  String get totalSpentLabel => 'Всего потрачено';

  @override
  String get totalIncome => 'Общий доход';

  @override
  String get reportPageTitle => 'Отчёт';

  @override
  String get netIncomeLabel => 'Чистый доход';

  @override
  String get viewDetailsAction => 'Подробнее';

  @override
  String get netIncomeDetailTitle => 'Подробно о чистом доходе';

  @override
  String get expenseDetailTitle => 'Подробно о расходах';

  @override
  String get incomeDetailTitle => 'Подробно о доходах';

  @override
  String reportExcludedNote(int count) {
    return 'В балансе не учтены кошельки, исключённые из общей суммы: $count. Доходы и расходы по-прежнему включают все кошельки.';
  }

  @override
  String get incomeShortLabel => 'Доход';

  @override
  String get expenseShortLabel => 'Расход';

  @override
  String get reportByGroupLabel => 'Отчёт по группам';

  @override
  String get viewGroupReportAction => 'Открыть отчёт по группам';

  @override
  String get debtLabel => 'Долг';

  @override
  String get lendLabel => 'Дано в долг';

  @override
  String get otherShortLabel => 'Другое';

  @override
  String get chooseWalletScopeTitle => 'Выберите охват';

  @override
  String get reportHelpMessage =>
      'Цифры взяты из операций, записанных на этом устройстве, за выбранный выше период и по выбранным кошелькам. Взятое в долг считается доходом, а погашение долга и выданное в долг — расходом, так как и то и другое меняет реальный баланс кошелька.';

  @override
  String get noDataForPeriod => 'За этот период нет операций';

  @override
  String get chooseGroupLabel => 'Выберите группу';

  @override
  String get chooseGroupToViewReport => 'Выберите группу, чтобы увидеть отчёт';

  @override
  String get dailyAverageLabel => 'Среднее за день';

  @override
  String get compareToThreeMonthsAvgLabel => 'Сравнить со средним за 3 месяца';

  @override
  String get showAction => 'Показать';

  @override
  String get hideAction => 'Скрыть';

  @override
  String get detailsTabLabel => 'Подробности';

  @override
  String get trendTabLabel => 'Динамика';

  @override
  String get transactionListLink => 'Список операций';

  @override
  String get overspent => 'Перерасход';

  @override
  String get remainingThisMonth => 'Осталось на этот месяц';

  @override
  String get noIncomeRecordedThisMonth => 'В этом месяце доходов нет';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Потрачено $percent% дохода';
  }

  @override
  String get quickActions => 'Быстрые действия';

  @override
  String get goals => 'Цели';

  @override
  String get proPlan => 'Тариф Pro';

  @override
  String get recentTransactions => 'Последние операции';

  @override
  String get viewAll => 'Показать все';

  @override
  String get noTransactionsYet => 'Операций пока нет';

  @override
  String get topSpending => 'Главные расходы';

  @override
  String get noExpensesThisMonth => 'В этом месяце расходов нет';

  @override
  String get countedTowardTotal => 'Учитывается в общей сумме';

  @override
  String get notCountedTowardTotal => 'Не учитывается в общей сумме';

  @override
  String get done => 'Готово';

  @override
  String get edit => 'Изменить';

  @override
  String get grandTotal => 'Общий итог';

  @override
  String get grandTotalHelpText =>
      'Общий баланс учитываемых кошельков, без тех, что вы исключили. Кошельки в других валютах показаны отдельно, так как приложение не пересчитывает суммы по курсу.';

  @override
  String get addWallet => 'Добавить кошелёк';

  @override
  String get linkService => 'Подключить сервис';

  @override
  String deleteWalletTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get deleteWalletMessage =>
      'Вместе с кошельком удалятся все его операции, восстановить их нельзя. Переводы, уже отправленные в другие кошельки, останутся там.';

  @override
  String get delete => 'Удалить';

  @override
  String get addWalletTitle => 'Добавить кошелёк';

  @override
  String get chooseWalletType => 'Выберите тип кошелька';

  @override
  String get walletTypeCash => 'Наличные';

  @override
  String get walletTypeCashSubtitle => 'Деньги на руках';

  @override
  String get walletTypeBank => 'Банк';

  @override
  String get walletTypeBankSubtitle => 'Банковский счёт, карта';

  @override
  String get walletTypeEWallet => 'Электронный кошелёк';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Накопительный кошелёк';

  @override
  String get walletTypeSavingsSubtitle => 'Сбережения';

  @override
  String get later => 'Позже';

  @override
  String get currencyLabel => 'Валюта';

  @override
  String get currencyListLoadError =>
      'Не удалось загрузить список валют. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get linkedBank => 'Подключённый банк';

  @override
  String get notLinked => 'Не подключён';

  @override
  String get noNoteYet => 'Заметки пока нет';

  @override
  String get excludeFromTotal => 'Исключить из общей суммы';

  @override
  String get excludeFromTotalHelpText =>
      'Не учитывать этот кошелёк в общем балансе на главном экране';

  @override
  String get action => 'Действие';

  @override
  String get transferToAnotherWallet => 'Перевести в другой кошелёк';

  @override
  String get deleteWallet => 'Удалить кошелёк';

  @override
  String get currencyVnd => 'Вьетнамский донг';

  @override
  String get currencyUsd => 'Доллар США';

  @override
  String get currencyEur => 'Евро';

  @override
  String get couldNotLoadGoals => 'Не удалось загрузить цели';

  @override
  String get addGoal => 'Добавить цель';

  @override
  String get noGoalsYet => 'Целей пока нет';

  @override
  String get goalExplanation =>
      'Цель — это накопительный кошелёк с заданной суммой: кладите в него деньги, и прогресс растёт сам, больше ничего делать не нужно.';

  @override
  String get createGoal => 'Создать цель';

  @override
  String get goalReached => 'Цель достигнута 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'не хватает $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'просрочено на $_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'осталось $days дня',
      many: 'осталось $days дней',
      few: 'осталось $days дня',
      one: 'остался $days день',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'нужно $amount/мес.';
  }

  @override
  String get goalStatusCompleted => 'Завершено';

  @override
  String get goalStatusOverdue => 'Просрочено';

  @override
  String get goalStatusInProgress => 'В процессе';

  @override
  String get editWallet => 'Изменить кошелёк';

  @override
  String addWalletTypeTitle(String type) {
    return 'Добавить: $type';
  }

  @override
  String get walletName => 'Название кошелька';

  @override
  String get walletNameHint => 'например, Наличные';

  @override
  String get currentAmount => 'Текущая сумма';

  @override
  String get initialBalance => 'Начальный баланс';

  @override
  String get chooseBank => 'Выберите банк';

  @override
  String get goalTarget => 'Целевая сумма';

  @override
  String get endDate => 'Дата окончания';

  @override
  String get noDeadlineSet => 'Срок не задан';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Не учитывать этот кошелёк в общем балансе';

  @override
  String get save => 'Сохранить';

  @override
  String get keypadDone => 'ГОТОВО';

  @override
  String get needAtLeastTwoWallets =>
      'Для перевода нужно минимум 2 кошелька.\nСначала создайте ещё один.';

  @override
  String get fromWallet => 'Из кошелька';

  @override
  String get transferFromWalletTitle => 'Перевод из кошелька';

  @override
  String get toWallet => 'В кошелёк';

  @override
  String get transferToWalletTitle => 'Перевод в кошелёк';

  @override
  String get transferAmount => 'Сумма перевода';

  @override
  String get receivedAmount => 'Полученная сумма';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'У кошельков разные валюты ($from → $to), поэтому введите фактически полученную сумму.';
  }

  @override
  String get transferDate => 'Дата перевода';

  @override
  String get afterTransfer => 'После перевода';

  @override
  String get balanceAdjustmentTitle => 'Скорректировать баланс';

  @override
  String get currentBalanceLabel => 'Текущий баланс';

  @override
  String get actualBalanceLabel => 'Фактический баланс';

  @override
  String get chooseWalletToAdjustTitle => 'Выберите кошелёк для корректировки';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Баланс уже совпадает, корректировка не нужна.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Баланс увеличится на $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Баланс уменьшится на $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Баланс скорректирован';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Не удалось скорректировать баланс: $message';
  }

  @override
  String get duplicate => 'Дублировать';

  @override
  String get deleteTransactionAction => 'Удалить операцию';

  @override
  String get deleteTransferConfirmMessage =>
      'Удалить этот перевод? Обе его части в обоих кошельках будут удалены.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Удалить «$title»? Баланс кошелька будет пересчитан.';
  }

  @override
  String get editTransaction => 'Изменить операцию';

  @override
  String get addTransaction => 'Добавить операцию';

  @override
  String get chooseAccount => 'Выберите кошелёк';

  @override
  String get amount => 'Сумма';

  @override
  String get category => 'Категория';

  @override
  String get allWallets => 'Все кошельки';

  @override
  String get selectedWalletFallback => 'Выбранный кошелёк';

  @override
  String get searchTransactionsTooltip => 'Поиск операций';

  @override
  String get searchByNameNoteCategoryHint =>
      'Поиск по названию, заметке, категории';

  @override
  String get closeSearchTooltip => 'Закрыть поиск';

  @override
  String get optionsTooltip => 'Параметры';

  @override
  String get fromDate => 'С даты';

  @override
  String get toDate => 'По дату';

  @override
  String get moneyIn => 'Поступления';

  @override
  String get moneyOut => 'Списания';

  @override
  String get walletTransferRow => 'Перевод между кошельками';

  @override
  String get transferMovedInsideTooltip =>
      'Деньги, перемещённые между вашими кошельками.\nЭто не доход и не расход, поэтому в двух строках выше не учитывается.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Деньги, поступившие из другого вашего кошелька.\nЭто не доход и не расход, поэтому в двух строках выше не учитывается.';

  @override
  String get balanceAdjustmentRow => 'Корректировка баланса';

  @override
  String get balanceAdjustmentTooltip =>
      'Баланс кошелька приведён к фактическому.\nЭто не доход и не расход, поэтому в двух строках выше не учитывается.';

  @override
  String get viewByGroupMenuItem => 'Показать по группам';

  @override
  String get bulkDeleteMenuItem => 'Удалить несколько операций';

  @override
  String get adjustBalanceMenuItem => 'Скорректировать баланс';

  @override
  String get syncWalletMenuItem => 'Синхронизировать кошелёк';

  @override
  String get syncWalletSuccessLog => 'Синхронизировано';

  @override
  String syncWalletFailedLog(String message) {
    return 'Ошибка синхронизации: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Отменить выбор';

  @override
  String get deleteSelectedAction => 'Удалить';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операции',
      many: '$count операций',
      few: '$count операции',
      one: '$count операцию',
    );
    return 'Удалить $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Балансы кошельков будут пересчитаны. Для выбранных переводов удалится и парная запись в другом кошельке.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Не удалось удалить операции ($failed из $total): $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count операции',
      many: 'Удалено $count операций',
      few: 'Удалено $count операции',
      one: 'Удалена $count операция',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Выбрать несколько';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Среди загруженных операций нет совпадений с «$keyword»';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Загруженных операций по запросу «$keyword»: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Учтены только операции в $currency. Кошельки в $walletNames сюда не входят.';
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
      other: '$count скрытого кошелька',
      many: '$count скрытых кошельков',
      few: '$count скрытых кошелька',
      one: '$count скрытый кошелёк',
    );
    return 'Баланс (включая $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Не удалось загрузить операции';

  @override
  String noTransactionsInPeriod(String period) {
    return 'В «$period» нет операций';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Нет операций по запросу «$keyword»';
  }

  @override
  String transferToWalletName(String name) {
    return 'Кому: $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'От: $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Показаны все операции: $count';
  }

  @override
  String get noWalletsShort => 'Кошельков пока нет';

  @override
  String get allWalletsSubtitle => 'Операции из всех ваших кошельков вместе';

  @override
  String get budgetTitle => 'Бюджет';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String monthSlashYear(int month, int year) {
    return 'Месяц $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Не удалось загрузить бюджеты';

  @override
  String get noBudgetsYet => 'Бюджетов пока нет';

  @override
  String get createBudgetToTrackSpending =>
      'Создайте бюджет, чтобы следить за расходами';

  @override
  String get createBudget => 'Создать бюджет';

  @override
  String get spentLabel => 'Потрачено';

  @override
  String get overLimit => 'Перерасход';

  @override
  String get remaining => 'Осталось';

  @override
  String get deleteBudgetTitle => 'Удалить бюджет';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Удалить лимит «$name»?';
  }

  @override
  String get overallTotal => 'Общий бюджет';

  @override
  String get editBudget => 'Изменить бюджет';

  @override
  String get addBudget => 'Добавить бюджет';

  @override
  String get lockedFieldsNote =>
      'Категорию и период нельзя изменить после создания. Для этого удалите бюджет и создайте новый.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'На период $range уже есть общий бюджет. Измените его, а не создавайте новый.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Бюджет для категории «$category» уже пересекается с периодом $range.';
  }

  @override
  String get budgetCalculationTitle => 'Как считается бюджет';

  @override
  String get budgetCalculationExplanation =>
      'В потраченное входят только расходы точно за этот период и в кошельках той же валюты. Операции, записанные заранее на следующий период, пока не учитываются. У каждой категории может быть только один бюджет на период, и периоды не могут пересекаться.';

  @override
  String get periodTypeLabel => 'Тип периода';

  @override
  String get choosePeriodType => 'Выберите тип периода';

  @override
  String get periodTypeDay => 'День';

  @override
  String get periodTypeWeek => 'Неделя';

  @override
  String get periodTypeMonth => 'Месяц';

  @override
  String get periodTypeQuarter => 'Квартал';

  @override
  String get periodTypeYear => 'Год';

  @override
  String get periodTypeAll => 'Все';

  @override
  String get periodTypeCustom => 'Другой';

  @override
  String get timeRangeSheetTitle => 'Диапазон дат';

  @override
  String get periodAppliedLabel => 'Период действия';

  @override
  String get customStartDateLabel => 'От';

  @override
  String get customEndDateLabel => 'До';

  @override
  String get repeatBudgetLabel => 'Повторять';

  @override
  String get repeatBudgetHelpText =>
      'Когда период закончится, следующий создастся автоматически с той же длительностью и лимитом.';

  @override
  String get editRecurringTransactionTitle => 'Изменить регулярную операцию';

  @override
  String get recurringTransactionTitle => 'Регулярная операция';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get walletLabel => 'Кошелёк';

  @override
  String get loadingEllipsis => 'Загрузка...';

  @override
  String get repeatLabel => 'Повторять';

  @override
  String get startFrom => 'Начало';

  @override
  String get endLabel => 'Окончание';

  @override
  String get noLimit => 'Бессрочно';

  @override
  String get dayOfMonthLabel => 'День месяца';

  @override
  String followStartDate(int day) {
    return 'Как у даты начала ($day)';
  }

  @override
  String dayNumber(int day) {
    return '$day-е число';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' $day-го числа';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, автоматически записывает $amount ($category) в кошелёк $wallet.';
  }

  @override
  String get couldNotLoadList => 'Не удалось загрузить список';

  @override
  String get addRule => 'Добавить правило';

  @override
  String get noRecurringTransactionsYet => 'Регулярных операций пока нет';

  @override
  String get recurringTransactionExplanation =>
      'Создайте правила для того, что повторяется: аренда, зарплата, подписки. Приложение само запишет операцию, когда наступит срок.';

  @override
  String nextOccurrence(String date) {
    return 'Следующая: $date';
  }

  @override
  String get paused => 'Приостановлено';

  @override
  String get holdToDelete => 'Удерживайте для удаления';

  @override
  String get deleteRuleTitle => 'Удалить правило';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Удалить «$description»? Уже созданные операции останутся.';
  }

  @override
  String get editReminder => 'Изменить напоминание';

  @override
  String get newReminder => 'Новое напоминание';

  @override
  String get whatToRemind => 'О чём напомнить';

  @override
  String get whatToRemindHint => 'Например: Заплатить за аренду';

  @override
  String get reminderTypeLabel => 'Тип напоминания';

  @override
  String get typeBill => 'Счёт на оплату';

  @override
  String get typeCustom => 'Другой';

  @override
  String get reminderDateLabel => 'Дата напоминания';

  @override
  String get reminderTimeLabel => 'Время напоминания';

  @override
  String get relatedBudgetLabel => 'Связанный бюджет';

  @override
  String get relatedGoalLabel => 'Связанная цель';

  @override
  String get notAttached => 'Не привязано';

  @override
  String get reminderHintText =>
      'Телефон покажет уведомление в назначенное время, даже без интернета.';

  @override
  String get noBudgetsToAttach => 'Пока нет бюджетов для привязки.';

  @override
  String get noGoalsToAttach => 'Пока нет целей для привязки.';

  @override
  String get reminderHintWeb =>
      'Веб-версия не отправляет уведомления, поэтому проверяйте сроки в разделе «Напоминания». Чтобы получать уведомления вовремя, используйте приложение на телефоне.';

  @override
  String get remindersTitle => 'Напоминания';

  @override
  String get couldNotLoadReminders => 'Не удалось загрузить напоминания';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Предстоит';

  @override
  String get doneSection => 'Готово';

  @override
  String get addReminder => 'Добавить напоминание';

  @override
  String get noRemindersYet => 'Напоминаний пока нет';

  @override
  String get reminderListExplanation =>
      'Записывайте всё, что нужно сделать в срок: аренду, долги, проверку бюджета, — и ничего не забудете.';

  @override
  String get unmark => 'Снять отметку';

  @override
  String get markDone => 'Отметить выполненным';

  @override
  String get holdToDeleteMultiline => 'Удерживайте,\nчтобы удалить';

  @override
  String dueNow(String time) {
    return 'Пора — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Просрочено на $_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'Сегодня $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Завтра $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Осталось $days дня',
      many: 'Осталось $days дней',
      few: 'Осталось $days дня',
      one: 'Остался $days день',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Удалить напоминание';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Удалить «$title»?';
  }

  @override
  String get upgradePlanPageTitle => 'Улучшить тариф';

  @override
  String get upgradeAccountHeading => 'Улучшить аккаунт';

  @override
  String get inUse => 'Используется';

  @override
  String expiresOn(String date) {
    return 'Действует до $date';
  }

  @override
  String get logoutDeviceTooltip => 'Выйти на этом устройстве';

  @override
  String get logoutDeviceTitle => 'Выйти на этом устройстве?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'На устройстве $deviceName будет выполнен выход, и потребуется войти снова.\n\nДанные не пострадают: кошельки, операции и бюджеты останутся на сервере.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Используется устройств: $used из $max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Лимит исчерпан. Выйдите на одном из устройств, прежде чем добавлять новое.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max кошелька',
      many: '$max кошельков',
      few: '$max кошельков',
      one: '$max кошелька',
    );
    return 'Бесплатный тариф включает не более $_temp0. Чтобы создать больше, нужен Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'В бесплатном тарифе нельзя создавать категории расходов. Встроенными можно пользоваться как обычно.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'В бесплатном тарифе нельзя создавать категории расходов. Выберите встроенную категорию для: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Максимальное число устройств зависит от тарифа.';

  @override
  String get deviceCalculationTitle => 'Как считаются устройства';

  @override
  String get deviceCalculationExplanation =>
      'Каждое устройство считается один раз, даже если вы входили на нём несколько раз. После выхода место сразу освобождается. Переустановленное приложение считается новым устройством.';

  @override
  String get noDevicesRecordedYet => 'Устройств пока нет';

  @override
  String get pullToReloadHint =>
      'Потяните вниз, чтобы обновить. Если список всё ещё пуст, войдите заново.';

  @override
  String get currentDeviceBadge => 'Это устройство';

  @override
  String lastActive(String label) {
    return 'Активность: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices устройства',
      many: '$maxDevices устройств',
      few: '$maxDevices устройства',
      one: '$maxDevices устройство',
    );
    return 'Достигнут лимит: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Выберите устройство, на котором нужно выйти, и вход выполнится на этом.';

  @override
  String get phoneNumberLabel => 'Номер телефона';

  @override
  String get phoneNumberHint => 'Например: 0912345678';

  @override
  String get dateOfBirthLabel => 'Дата рождения';

  @override
  String get notSetYet => 'Не указано';

  @override
  String get addressLabel => 'Адрес';

  @override
  String get addressHint => 'Например: ул. Садовая, д. 1, кв. 5';

  @override
  String get convertCurrencyTooltip => 'Пересчитать из другой валюты';

  @override
  String get convertCurrencyTitle => 'Пересчёт по курсу';

  @override
  String get convertFromLabel => 'От';

  @override
  String get convertAmountHint => 'Введите сумму';

  @override
  String get applyAction => 'Применить';

  @override
  String get checkRateAction => 'Узнать курс';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Пересчитано из $amount по справочному курсу.';
  }

  @override
  String get convertHelperNote =>
      'Это только подсказка при вводе суммы: к балансам и итогам она автоматически не применяется.';

  @override
  String get insightWeekTitle => 'Эта неделя и прошлая';

  @override
  String get insightMonthTitle => 'Этот месяц и прошлый';

  @override
  String get thisWeekLabel => 'Эта неделя';

  @override
  String get lastWeekLabel => 'Прошлая неделя';

  @override
  String get thisMonthLabel => 'Этот месяц';

  @override
  String get noPreviousPeriodToCompare =>
      'За предыдущий период пока нет данных';

  @override
  String get insightHelpText =>
      'Сравнивает поступления и списания за два соседних периода. Только для справки: на балансы и сохранённые итоги не влияет.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get displaySection => 'Отображение';

  @override
  String get systemSection => 'Система';

  @override
  String get databaseSection => 'База данных';

  @override
  String get firstDayOfWeekLabel => 'Первый день недели';

  @override
  String get weekdayMonday => 'Понедельник';

  @override
  String get weekdaySunday => 'Воскресенье';

  @override
  String get moneyDisplayStyleLabel => 'Формат сумм';

  @override
  String get moneyAbbreviateLabel => 'Сокращать большие суммы';

  @override
  String get moneyShowCurrencyUnitLabel => 'Показывать валюту';

  @override
  String get moneyAlwaysShowDecimalsSection =>
      'Всегда показывать дробную часть';

  @override
  String get moneyDecimalSeparatorSection => 'Десятичный разделитель';

  @override
  String get moneyNegativeStyleSection =>
      'Вид положительных и отрицательных чисел';

  @override
  String get moneyNegativeStyleDefault => 'Цветом';

  @override
  String get moneyNegativeStyleSign => 'Со знаком +/-';

  @override
  String get moneyNegativeStyleParentheses => 'В скобках ( )';

  @override
  String get dateFormatLabel => 'Формат даты';

  @override
  String get overviewDisplayModeLabel => 'Вид обзора';

  @override
  String get chooseOverviewDisplayMode => 'Выберите вид';

  @override
  String get overviewModeMoneyInOut => 'Поступления/Списания';

  @override
  String get overviewModeBalance => 'Баланс на начало/конец';

  @override
  String get openingBalanceLabel => 'Баланс на начало';

  @override
  String get closingBalanceLabel => 'Баланс на конец';

  @override
  String get todayAllowance => 'Можно потратить сегодня';

  @override
  String get todayAllowanceOver => 'Бюджет на месяц превышен';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'осталось $days дня',
      many: 'осталось $days дней',
      few: 'осталось $days дня',
      one: 'остался $days день',
    );
    return 'По месячным бюджетам, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Лимиты на месяц';

  @override
  String periodLimitTitle(String period) {
    return 'Лимиты: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Осталось $days дня',
      many: 'Осталось $days дней',
      few: 'Осталось $days дня',
      one: 'Остался $days день',
    );
    return '$_temp0, $amount в день';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'осталось $days дня',
      many: 'осталось $days дней',
      few: 'осталось $days дня',
      one: 'остался $days день',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Ежемесячно';

  @override
  String get budgetGroupOther => 'Другие периоды';

  @override
  String budgetOverBy(String amount) {
    return 'Перерасход $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Осталось $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Лимит $amount';
  }

  @override
  String get budgetProjected => 'Прогноз';

  @override
  String get noBudgetsForFilter => 'Нет бюджетов с таким периодом';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Бюджет «$name»: осталось $left, после этой операции — $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Бюджет «$name»: осталось $left, эта операция превысит его на $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Бюджет «$name» уже превышен на $over';
  }

  @override
  String get filterAll => 'Все';

  @override
  String get filterExpense => 'Расход';

  @override
  String get filterIncome => 'Доход';

  @override
  String get filterDebt => 'Долг';

  @override
  String get filterTransfer => 'Перевод';

  @override
  String get noTransactionsOfType => 'За этот период нет операций такого типа';

  @override
  String get moneyDifference => 'Разница';

  @override
  String get otherCategory => 'Другое';

  @override
  String get accountGroupMoney => 'Мои деньги';

  @override
  String get accountGroupSecurity => 'Безопасность и настройки';

  @override
  String get freePlanShort => 'Бесплатно';

  @override
  String get yesterdayShort => 'Вчера';

  @override
  String get todayShort => 'Сегодня';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Система';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get forgotPasswordTitle => 'Восстановление пароля';

  @override
  String get forgotPasswordIntro =>
      'Введите email, указанный при регистрации. Мы отправим ссылку для создания нового пароля.';

  @override
  String get sendResetLink => 'Отправить ссылку';

  @override
  String get backToLogin => 'Вернуться ко входу';

  @override
  String get resendResetLink => 'Не пришло? Отправить ещё раз';

  @override
  String get resetLinkSentTitle => 'Проверьте почту';

  @override
  String resetLinkSentMessage(String email) {
    return 'Если адрес $email зарегистрирован, ссылка для сброса придёт через несколько минут. Проверьте и папку «Спам».';
  }

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteForever => 'Удалить навсегда';

  @override
  String get deleteAccountWarningTitle => 'Это действие нельзя отменить';

  @override
  String get deleteAccountWarning =>
      'Все кошельки, операции, бюджеты, цели, напоминания и текущий тариф будут удалены с сервера и этого устройства. Если хотите сохранить копию, сначала экспортируйте CSV.';

  @override
  String get deleteAccountPasswordHint => 'Введите пароль для подтверждения';

  @override
  String get deleteAccountGoogleHint =>
      'Регистрировались через Google и нет пароля?';

  @override
  String get confirmWithGoogle => 'Подтвердить через Google';

  @override
  String get deleteAccountConfirmTitle => 'Удалить этот аккаунт?';

  @override
  String get deleteAccountConfirmMessage =>
      'Все данные удаляются сразу, восстановить их нельзя.';

  @override
  String get newCategory => 'Новая категория';

  @override
  String get parentCategoryLabel => 'Родительская категория';

  @override
  String get noParentCategory => 'Нет';

  @override
  String get futureTransactionHint =>
      'Запланировано: баланс изменится только в этот день.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Включая расходы в подкатегориях: $names';
  }

  @override
  String get addCategory => 'Добавить категорию';

  @override
  String get editCategory => 'Изменить категорию';

  @override
  String get categoryNameHint => 'Название категории';

  @override
  String get categoryGroupLabel => 'Группа';

  @override
  String get chooseCategoryGroup => 'Выберите группу';

  @override
  String get chooseIcon => 'Выберите значок';

  @override
  String get iconGroupFamily => 'Семья';

  @override
  String get iconGroupMoney => 'Деньги';

  @override
  String get iconLabel => 'Значок';

  @override
  String get myCategoriesSection => 'Свои';

  @override
  String get systemCategoriesSection => 'Встроенные';

  @override
  String get noCustomCategories =>
      'Вы ещё не создали ни одной категории. Нажмите, чтобы добавить.';

  @override
  String get categoryHidden => 'Скрытые';

  @override
  String get hideCategory => 'Скрыть';

  @override
  String get showCategory => 'Показать снова';

  @override
  String deleteCategoryTitle(String name) {
    return 'Удалить категорию $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Операции и бюджеты не пострадают. Используемую категорию можно только скрыть, но не удалить.';

  @override
  String get accountGroupInfo => 'Информация';

  @override
  String get contactUs => 'Связаться с нами';

  @override
  String get registerAgreement =>
      'Создавая аккаунт, вы принимаете [Условия использования] и [Политику конфиденциальности].';

  @override
  String get termsOfUse => 'Условия использования';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get openSourceLicenses => 'Лицензии открытого ПО';

  @override
  String get aboutDescription =>
      'Учёт расходов, кошельков, бюджетов и целей накоплений.';

  @override
  String get faqCurrencyQ =>
      'Почему мой кошелёк в USD не входит в общую сумму?';

  @override
  String get faqCurrencyA =>
      'Каждая валюта считается отдельно и никогда не пересчитывается. Курсы меняются каждый день, и общая сумма не была бы реальным балансом.';

  @override
  String get faqFutureQ => 'Учитываются ли будущие операции в бюджете?';

  @override
  String get faqFutureA =>
      'Пока нет. Операция, записанная заранее, считается расходом, только когда наступит её дата.';

  @override
  String get faqAllowanceQ => 'Как считается «Можно потратить сегодня»?';

  @override
  String get faqAllowanceA =>
      'Это остаток месячного бюджета, разделённый на число оставшихся дней, включая сегодня. Если месячного бюджета нет, карточка скрыта.';

  @override
  String get faqOfflineQ => 'Можно ли пользоваться приложением без интернета?';

  @override
  String get faqOfflineA =>
      'Да, для кошельков, операций и бюджетов: они отправятся, когда появится связь. Категориям, напоминаниям и регулярным операциям нужен интернет.';

  @override
  String get faqCategoryQ => 'Почему я не могу удалить категорию?';

  @override
  String get faqCategoryA =>
      'Категорию, которая используется в операции, бюджете или регулярном правиле, можно только скрыть. Она пропадёт из выбора, но история сохранится.';

  @override
  String get faqDeviceQ => 'Потеряю ли я данные при смене телефона?';

  @override
  String get faqDeviceA =>
      'Нет. Войдите в тот же аккаунт, и данные загрузятся сами. Только сначала откройте приложение на старом телефоне с интернетом, чтобы отправить записанное офлайн.';

  @override
  String get comingSoon => 'Скоро';

  @override
  String get plansComingSoonMessage =>
      'Эти тарифы ещё готовятся, купить их пока нельзя. Всё, что есть в бесплатной версии, работает как обычно.';

  @override
  String get transactionTypeLabel => 'Тип операции';

  @override
  String get categoryTypeLabel => 'Тип категории';

  @override
  String get clearFilter => 'Сбросить фильтр';

  @override
  String get shareWallet => 'Поделиться кошельком';

  @override
  String get inviteByEmail => 'Пригласить по email';

  @override
  String get shareWalletExplanation =>
      'Приглашённые увидят кошелёк только после того, как примут приглашение. Им будут видны все его операции и названия созданных вами категорий. Изменять и удалять кошелёк и приглашать других можете только вы.';

  @override
  String get shareWaiting => 'Ожидает принятия';

  @override
  String get permissionView => 'Только просмотр';

  @override
  String get permissionWrite => 'Может добавлять операции';

  @override
  String get permissionViewDescription =>
      'Видит баланс и операции, но ничего не может менять.';

  @override
  String get permissionWriteDescription =>
      'Может добавлять операции, а также менять и удалять добавленные им самим.';

  @override
  String get removeMember => 'Убрать из кошелька';

  @override
  String get cancelInvitation => 'Отменить приглашение';

  @override
  String get shareEmptyTitle => 'Этим кошельком вы ни с кем не делитесь';

  @override
  String get shareEmptyHint =>
      'Пригласите кого-нибудь по email, чтобы вести кошелёк вместе.';

  @override
  String get inviteEmailHint => 'Email приглашаемого';

  @override
  String get inviteExplanation =>
      'На этот адрес придёт письмо, а приглашение появится в приложении после входа именно с этим email. Если аккаунта нет, оно появится после регистрации с этим email.';

  @override
  String get sendInvitation => 'Отправить приглашение';

  @override
  String get walletInvitations => 'Приглашения в кошельки';

  @override
  String get noInvitationsTitle => 'Приглашений нет';

  @override
  String get noInvitationsHint =>
      'Когда вас пригласят в общий кошелёк, приглашение появится здесь.';

  @override
  String get declineInvitation => 'Отклонить';

  @override
  String get acceptInvitation => 'Принять';

  @override
  String get sharedWithMe => 'Доступные вам';

  @override
  String get walletOwnerLabel => 'Владелец';

  @override
  String get yourPermissionLabel => 'Ваш доступ';

  @override
  String get leaveWallet => 'Покинуть кошелёк';

  @override
  String get readOnlyTransactionNote =>
      'Эту операцию можно только просматривать.';

  @override
  String changePermissionTo(String permission) {
    return 'Изменить на: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name больше не увидит этот кошелёк. Добавленные операции останутся.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Приглашение, отправленное на $email, перестанет действовать.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Приглашает $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Ожидают: $count';
  }

  @override
  String get walletEventsShared =>
      'Те, кто пользуется общим кошельком, видят и события, привязанные к этому кошельку.';

  @override
  String walletOfOwner(String name) {
    return 'Владелец: $name';
  }

  @override
  String recordedBy(String name) {
    return 'автор: $name';
  }

  @override
  String get recordedByMe => 'Добавили вы';

  @override
  String get recorder => 'Кто добавил';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Вы больше не увидите $wallet. Добавленные вами операции останутся в кошельке, владелец: $owner.';
  }

  @override
  String get verifyEmail => 'Подтвердить email';

  @override
  String get emailNotVerified => 'Не подтверждён';

  @override
  String get wrongEmailGoBack => 'Ошибка в email? Вернитесь и исправьте';

  @override
  String get verifyEmailReason =>
      'Приглашения в кошельки отправляются по email, поэтому нужно убедиться, что этот адрес ваш.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Подтвердите email, чтобы видеть приглашения';

  @override
  String verificationCodeSent(String email) {
    return 'Мы отправили код из 6 цифр на $email. Он действует 15 минут. Проверьте и папку «Спам».';
  }

  @override
  String get resendCode => 'Отправить код ещё раз';

  @override
  String resendCodeIn(int seconds) {
    return 'Отправить ещё раз через $seconds с';
  }

  @override
  String get confirmCode => 'Подтвердить';

  @override
  String get appLock => 'Блокировка приложения';

  @override
  String get appLockWithPin => 'Блокировать PIN-кодом';

  @override
  String get appLockOn => 'Вкл.';

  @override
  String get appLockOff => 'Выкл.';

  @override
  String get appLockExplain =>
      'Приложение блокируется при повторном открытии или если вы вышли из него на 30 секунд и дольше. При выходе из аккаунта блокировка отключается.';

  @override
  String get unlockWithBiometrics => 'Разблокировка по отпечатку или лицу';

  @override
  String get biometricReason =>
      'Подтвердите, что это вы, чтобы открыть приложение';

  @override
  String get changePin => 'Сменить PIN-код';

  @override
  String get createPin => 'Создайте PIN-код';

  @override
  String get createPinHint => 'Выберите цифры, которые знаете только вы';

  @override
  String get repeatPin => 'Повторите PIN-код';

  @override
  String get repeatPinHint => 'Введите те же цифры ещё раз';

  @override
  String get useFourDigitPin => 'Использовать PIN-код из 4 цифр';

  @override
  String get useSixDigitPin => 'Использовать PIN-код из 6 цифр';

  @override
  String get enterPin => 'Введите PIN-код';

  @override
  String get enterCurrentPin => 'Введите текущий PIN-код';

  @override
  String get wrongPin => 'Неверный PIN-код';

  @override
  String get pinMismatch => 'PIN-коды не совпадают. Начните сначала.';

  @override
  String get pinTooEasy =>
      'Этот PIN-код слишком легко угадать. Выберите другой.';

  @override
  String get pinErase => 'Стереть цифру';

  @override
  String get forgotPin => 'Забыли PIN-код?';

  @override
  String get forgotPinExplain =>
      'Будет выполнен выход из аккаунта. Войдите снова и задайте новый PIN-код. Данные на этом устройстве сохранятся.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунды',
      many: '$seconds секунд',
      few: '$seconds секунды',
      one: '$seconds секунду',
    );
    return 'Слишком много неверных попыток. Повторите через $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Введено цифр: $count из $total';
  }

  @override
  String get debtBook => 'Книга долгов';

  @override
  String get addDebt => 'Добавить долг';

  @override
  String get debtOwedToMe => 'Должны мне';

  @override
  String get debtIOwe => 'Мои долги';

  @override
  String get debtSettled => 'Погашено';

  @override
  String get debtTheyOweMe => 'Ещё должны мне';

  @override
  String get debtIOweThem => 'Осталось вернуть';

  @override
  String get debtCollect => 'Записать возврат мне';

  @override
  String get debtRepay => 'Записать погашение';

  @override
  String get debtSetReminder => 'Напомнить';

  @override
  String get debtPerson => 'Должник/кредитор';

  @override
  String get debtPersonHint => 'Введите имя';

  @override
  String debtSamePerson(String name) {
    return 'Использовать имя из книги долгов: $name';
  }

  @override
  String get debtRename => 'Переименовать или объединить';

  @override
  String debtMergeWith(String target) {
    return 'Объединить с: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Переименовать $source в $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Все займы и возвраты с именем $source получат новое имя.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Все займы и возвраты с именем $source перейдут к имени $target. Объединяйте, только если это один и тот же человек: отменить это нельзя.';
  }

  @override
  String get debtDueDate => 'Срок возврата';

  @override
  String get debtNoDueDate => 'Без срока';

  @override
  String get debtClearDueDate => 'Убрать срок';

  @override
  String get debtDueToday => 'Срок сегодня';

  @override
  String get debtUnnamed => 'Без имени';

  @override
  String get debtUnnamedHint => 'Добавьте имя, чтобы долг попал в книгу долгов';

  @override
  String get debtNotCountedYet => 'предстоит, пока не учтено';

  @override
  String get debtPersonEmpty => 'Здесь больше ничего нет.';

  @override
  String get debtBookEmpty =>
      'Долгов пока нет. Записывайте, сколько дали или взяли в долг и у кого, а приложение посчитает остаток.';

  @override
  String get debtBookExplain =>
      'Остатки считаются по операциям типа «Долг», где указано имя. Когда часть возвращена, запишите возврат или погашение с тем же именем. Проценты записывайте отдельно как доход или расход.';

  @override
  String debtDueOn(String date) {
    return 'Срок $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'просрочено $days дня',
      many: 'просрочено $days дней',
      few: 'просрочено $days дня',
      one: 'просрочен $days день',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count долга без имени',
      many: '$count долгов без имени',
      few: '$count долга без имени',
      one: '$count долг без имени',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Получить долг, $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Вернуть долг, $name: $amount';
  }

  @override
  String get quickEntry => 'Быстрый ввод';

  @override
  String get quickEntryHint => 'например: кофе 250';

  @override
  String get quickEntryExamples =>
      'Введите строку с суммой, и приложение подберёт категорию:\n• обед 450 вчера\n• бензин 2000 в понедельник\n• одолжил Иван 1000';

  @override
  String get quickEntryNoAmount => 'Суммы пока нет';

  @override
  String get quickEntryEditMore => 'Изменить подробнее';

  @override
  String get quickEntryDate => 'Дата';

  @override
  String get importFile => 'Импорт из CSV/Excel';

  @override
  String get importIntro =>
      'Перенесите операции из другого приложения или таблицы.';

  @override
  String get importHelp =>
      'Файл .xlsx или .csv со столбцами даты и суммы. Столбцы категории, кошелька и заметки тоже используются, если есть.\n\nПеред импортом вы всё проверите, а сразу после сможете отменить.';

  @override
  String get importChooseFile => 'Выбрать файл';

  @override
  String get importOtherFile => 'Выбрать другой файл';

  @override
  String get importNeedWallet =>
      'Перед импортом создайте хотя бы один кошелёк.';

  @override
  String get importColumns => 'Столбцы в файле';

  @override
  String get importColumnsMissing => 'Укажите, в каких столбцах дата и сумма.';

  @override
  String get importColumnNone => 'Нет';

  @override
  String get importFieldDate => 'Дата';

  @override
  String get importFieldAmount => 'Сумма';

  @override
  String get importFieldMoneyIn => 'Поступления';

  @override
  String get importFieldMoneyOut => 'Списания';

  @override
  String get importFieldType => 'Тип (доход/расход)';

  @override
  String get importFieldCategory => 'Категория';

  @override
  String get importFieldWallet => 'Кошелёк';

  @override
  String get importFieldCurrency => 'Валюта';

  @override
  String get importFieldNote => 'Заметка';

  @override
  String get importFieldPerson => 'Должник/кредитор';

  @override
  String get importFieldDueDate => 'Срок возврата';

  @override
  String get importWallets => 'Импортировать в кошелёк';

  @override
  String get importWalletUnnamed => 'Все операции';

  @override
  String get importCategories => 'Категории, которых ещё нет в приложении';

  @override
  String get importCategoryUnnamed => 'Категория не указана';

  @override
  String get importSimilarNames => 'Похожие имена';

  @override
  String get importSimilarNamesHelp =>
      'Включите, если это один и тот же человек, чтобы книга долгов не разделила его на двоих.';

  @override
  String importRecordAs(String name, String target) {
    return 'Записать $name как $target';
  }

  @override
  String get importKeepBalance => 'Сохранить балансы кошельков';

  @override
  String get importKeepBalanceHelp =>
      'Включите, если балансы уже верны: приложение добавит одну корректировку перед первой операцией. Выключите для нового пустого кошелька.';

  @override
  String get importBalanceAfter => 'Баланс после импорта';

  @override
  String get importSample => 'Предпросмотр';

  @override
  String get importNothing => 'Новых операций для импорта нет.';

  @override
  String get importTransfersNote =>
      'Переводы сохраняются как корректировки баланса, а не как доход или расход.';

  @override
  String get importUndo => 'Отменить';

  @override
  String get importUndone => 'Отменено. Созданные категории сохранены.';

  @override
  String get importFinish => 'Готово';

  @override
  String get importNoGroup =>
      'Группы категорий ещё не загружены. Подключитесь к интернету и попробуйте ещё раз.';

  @override
  String importCategoryNew(String name) {
    return 'Создать «$name»';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операции',
      many: '$count операций',
      few: '$count операции',
      one: '$count операция',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count строки',
      many: '$count строк',
      few: '$count строки',
      one: '$count строку',
    );
    return 'Не удалось импортировать $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Строка $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count операции',
      many: 'Пропущено $count операций',
      few: 'Пропущены $count операции',
      one: 'Пропущена $count операция',
    );
    return '$_temp0: уже есть в вашем учёте.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операции',
      many: '$count операций',
      few: '$count операции',
      one: '$count операцию',
    );
    return 'Импортировать $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count операции',
      many: 'Импортировано $count операций',
      few: 'Импортированы $count операции',
      one: 'Импортирована $count операция',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операции',
      many: '$count операций',
      few: '$count операции',
      one: '$count операция',
    );
    return '$_temp0, $from – $to';
  }

  @override
  String get events => 'События';

  @override
  String get eventAdd => 'Добавить событие';

  @override
  String get eventNew => 'Новое событие';

  @override
  String get eventEdit => 'Изменить событие';

  @override
  String get eventEmpty => 'Событий пока нет';

  @override
  String get eventExplanation =>
      'Объедините доходы и расходы по одному поводу, например поездке или свадьбе, и узнайте, во сколько он обошёлся.';

  @override
  String get eventRunning => 'Идёт';

  @override
  String get eventFinished => 'Завершено';

  @override
  String get eventLoadFailed => 'Не удалось загрузить события';

  @override
  String get eventName => 'Название события';

  @override
  String get eventNameHint => 'Например: Поездка в Дананг';

  @override
  String get eventStart => 'Дата начала';

  @override
  String get eventEnd => 'Дата окончания';

  @override
  String get eventNoEnd => 'Не указано';

  @override
  String get eventWallet => 'Кошелёк';

  @override
  String get eventAllWallets => 'Все мои кошельки';

  @override
  String get eventEndBeforeStart =>
      'Дата окончания не может быть раньше даты начала.';

  @override
  String eventFromDate(String date) {
    return 'От: $date';
  }

  @override
  String get eventSpent => 'Потрачено';

  @override
  String get eventReceived => 'Получено';

  @override
  String get eventNothingYet => 'Нет операций';

  @override
  String get eventNoTransactions =>
      'Операций пока нет. Выберите это событие в разделе «Дополнительно» при добавлении операции или включите режим поездки, чтобы оно выбиралось само.';

  @override
  String get eventNone => 'Без события';

  @override
  String get eventChoose => 'Выберите событие';

  @override
  String get eventDeleteTitle => 'Удалить событие';

  @override
  String eventDeleteMessage(String name) {
    return 'Удалить «$name»? Его операции останутся в учёте.';
  }

  @override
  String get travelMode => 'Режим поездки';

  @override
  String get travelModeHelp =>
      'Новые операции автоматически попадают в это событие. Режим отключится, когда событие закончится.';

  @override
  String get travelModeOn => 'Вкл.';

  @override
  String get moreDetails => 'Дополнительно';

  @override
  String get excludeFromReport => 'Не учитывать в отчётах';

  @override
  String get excludeFromReportHelp =>
      'Меняет баланс кошелька, но не входит в доходы, расходы, бюджеты и отчёты.';

  @override
  String get excludedIncomeRow => 'Доходы вне отчётов';

  @override
  String get excludedExpenseRow => 'Расходы вне отчётов';

  @override
  String get transferFee => 'Комиссия за перевод';

  @override
  String get transferFeeAdd => 'Добавить комиссию';

  @override
  String get transferFeeHelp =>
      'Комиссия записывается отдельным расходом в исходном кошельке.';

  @override
  String get transferFeeCategory => 'Категория комиссии';

  @override
  String get transferFeeNote => 'Комиссия за перевод';

  @override
  String suggestedCategory(String name) {
    return 'Предложение: $name';
  }

  @override
  String get walletTypeCredit => 'Кредитная карта';

  @override
  String get walletTypeCreditSubtitle =>
      'Следите за лимитом, долгом и сроком оплаты';

  @override
  String get creditLimit => 'Кредитный лимит';

  @override
  String get creditOwed => 'Задолженность';

  @override
  String get creditOwedAtStart => 'Начальная задолженность';

  @override
  String get creditOwedHelp =>
      'Введите сумму из последней выписки. Каждый расход по карте увеличивает долг, перевод денег на карту погашает его.';

  @override
  String get creditAvailable => 'Доступный кредит';

  @override
  String get statementDay => 'День выписки';

  @override
  String get paymentDueDay => 'День оплаты';

  @override
  String dayOfEveryMonth(int day) {
    return '$day-е число каждого месяца';
  }

  @override
  String get dayOfMonthNote =>
      'Если в месяце нет такого числа, берётся последний день месяца.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'через $days дня',
      many: 'через $days дней',
      few: 'через $days дня',
      one: 'через $days день',
      zero: 'сегодня',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'срок через $days дня',
      many: 'срок через $days дней',
      few: 'срок через $days дня',
      one: 'срок через $days день',
      zero: 'срок сегодня',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Вы должны $amount';
  }

  @override
  String get nextDueDate => 'Следующий срок оплаты';

  @override
  String get payCredit => 'Погасить долг по карте';

  @override
  String get archived => 'В архиве';

  @override
  String get archiveWallet => 'Архивировать кошелёк';

  @override
  String get unarchiveWallet => 'Вернуть кошелёк из архива';

  @override
  String archiveWalletTitle(String name) {
    return 'Архивировать кошелёк $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Кошелёк исчезнет из списков выбора и перестанет учитываться в общем балансе. Его прошлые операции останутся в учёте и отчётах.\n\nРегулярные операции этого кошелька отключатся. Если вернёте кошелёк, их нужно будет включить самостоятельно.';

  @override
  String get archivedWalletNote =>
      'Этот кошелёк в архиве, добавлять в него операции нельзя.';

  @override
  String get walletEditHint =>
      'Перетаскивайте за значок слева, чтобы изменить порядок. Выключите переключатель, чтобы кошелёк не входил в общую сумму.';

  @override
  String get walletCategories => 'Категории кошелька';

  @override
  String get walletCategoriesAll => 'Используются все категории';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отключено $count категории',
      many: 'Отключено $count категорий',
      few: 'Отключены $count категории',
      one: 'Отключена $count категория',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Отключённые категории не показываются при добавлении операции в этот кошелёк. Прошлые операции и отчёты не меняются.';

  @override
  String get turnAllOn => 'Включить все';

  @override
  String get turnAllOff => 'Отключить все';

  @override
  String get categoryWallets => 'Где используется';

  @override
  String get categoryWalletsHelp =>
      'Отключите категорию для кошелька, и она не будет показываться при добавлении операций в него. Прошлые операции и отчёты не меняются.';

  @override
  String get mergeCategory => 'Объединить с другой';

  @override
  String get mergeAction => 'Объединить';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Объединить $source с $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операции перейдёт',
      many: '$count операций перейдут',
      few: '$count операции перейдут',
      one: '$count операция перейдёт',
    );
    return '$_temp0 в $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подкатегории перейдёт',
      many: '$count подкатегорий перейдут',
      few: '$count подкатегории перейдут',
      one: '$count подкатегория перейдёт',
    );
    return '$_temp0 в $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бюджета перейдёт',
      many: '$count бюджетов перейдут',
      few: '$count бюджета перейдут',
      one: '$count бюджет перейдёт',
    );
    return '$_temp0 в $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бюджета будет удалено',
      many: '$count бюджетов будут удалены',
      few: '$count бюджета будут удалены',
      one: '$count бюджет будет удалён',
    );
    return '$_temp0, так как у $target уже есть бюджет на этот период.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Категория $source будет удалена. Это нельзя отменить.';
  }

  @override
  String get noMergeTarget => 'Нет категории того же типа для объединения.';

  @override
  String get sortCategories => 'Сортировка';

  @override
  String get sortByName => 'По названию';

  @override
  String get sortByFrequency => 'Часто используемые';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString операции',
      many: '$countString операций',
      few: '$countString операции',
      one: '$countString операция',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Баланс на конец дня';

  @override
  String get viewMode => 'Вид';

  @override
  String get viewByTransaction => 'По операциям';

  @override
  String get viewByCategory => 'По категориям';

  @override
  String get viewCalendar => 'Календарь';

  @override
  String get calendarTitle => 'Календарь операций';

  @override
  String get calendarDayEmpty => 'В этот день операций нет.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'В ячейках показан только $currency. Нажмите на день, чтобы увидеть все операции.';
  }

  @override
  String get advancedSearch => 'Расширенный поиск';

  @override
  String get searchResults => 'Результаты поиска';

  @override
  String get searchResetFilters => 'Сбросить';

  @override
  String get allCategoriesOption => 'Все категории';

  @override
  String get amountFrom => 'Сумма от';

  @override
  String get amountTo => 'Сумма до';

  @override
  String get anyDate => 'Любая';

  @override
  String get amountRangeInvalid =>
      'Минимальная сумма не должна превышать максимальную.';

  @override
  String get searchNothingFound =>
      'Ничего не найдено. Попробуйте убрать часть условий.';

  @override
  String get searchTotalsNote =>
      'Поступления и списания не включают переводы, корректировки баланса и операции вне отчётов.';

  @override
  String get duplicateTitle => 'Дублировать операцию';

  @override
  String get duplicateNotCopied => 'Фото и срок возврата не копируются.';

  @override
  String get duplicateEditFirst => 'Изменить перед сохранением';

  @override
  String get duplicateDone => 'Операция продублирована';

  @override
  String duplicateDoneOn(String date) {
    return 'Дата новой операции: $date.';
  }

  @override
  String get viewAction => 'Открыть';

  @override
  String get previousDay => 'Предыдущий день';

  @override
  String get nextDay => 'Следующий день';

  @override
  String get photos => 'Фото';

  @override
  String photosHelp(int max) {
    return 'Чеки, счета... до $max фото.';
  }

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get removePhoto => 'Убрать фото';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get chooseFromLibrary => 'Выбрать из галереи';

  @override
  String get photoOpenFailed =>
      'Не удалось открыть камеру или галерею. Проверьте разрешения приложения в настройках устройства.';

  @override
  String photoUnsupported(int size) {
    return 'Это фото не подходит. Выберите JPG, PNG или WebP до $size МБ.';
  }

  @override
  String get photoLoadFailed => 'Фото не загружено';

  @override
  String photoCounter(int index, int total) {
    return 'Фото $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Что входит в бюджет';

  @override
  String get budgetScopeTotalHelp => 'Все расходы за период';

  @override
  String get budgetScopeCategoriesHelp =>
      'Одна или несколько категорий с общим лимитом';

  @override
  String get remainingCategories => 'Остальные категории';

  @override
  String get budgetScopeRemainingHelp =>
      'Расходы в категориях без своего бюджета на тот же период';

  @override
  String doneWithCount(int count) {
    return 'Готово ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Входит в «$parent»';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Бюджет «$name» на $range уже есть. Измените его либо выберите другие категории или период.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names и ещё $count';
  }

  @override
  String get finishedBudgets => 'Завершённые бюджеты';

  @override
  String get noFinishedBudgets =>
      'Завершённых бюджетов пока нет. Они появляются здесь, когда заканчивается их период.';

  @override
  String get firstDayOfMonthLabel => 'Первый день месяца';

  @override
  String get firstDayOfMonthHelp =>
      'Укажите день зарплаты, и «этот месяц» будет длиться с этого дня до дня перед ним в следующем месяце. Действует для обзора, операций, отчётов и новых бюджетов на этом устройстве. У существующих бюджетов период не меняется.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Среднее за предыдущие $count месяца',
      many: 'Среднее за предыдущие $count месяцев',
      few: 'Среднее за предыдущие $count месяца',
      one: 'Среднее за предыдущий $count месяц',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Предыдущий месяц';

  @override
  String get byMemberTitle => 'По участникам';

  @override
  String get byMemberMe => 'Вы';

  @override
  String get bills => 'Счета';

  @override
  String get billAdd => 'Добавить счёт';

  @override
  String get billEdit => 'Изменить счёт';

  @override
  String get billEmpty => 'Счетов пока нет';

  @override
  String get billExplanation =>
      'Электричество, вода, интернет, учёба... Вы получите напоминание, когда подойдёт срок, а запись появится только после нажатия «Оплатить».';

  @override
  String get billOverdue => 'Просрочено';

  @override
  String get billDueSoon => 'Срок в ближайшие 7 дней';

  @override
  String get billLater => 'Предстоящие';

  @override
  String get billFinished => 'Завершённые';

  @override
  String get billPay => 'Оплатить';

  @override
  String get billSkip => 'Пропустить период';

  @override
  String billSkipTitle(String date) {
    return 'Пропустить период $date?';
  }

  @override
  String get billSkipMessage =>
      'Счёт перейдёт на следующий период, расход не запишется.';

  @override
  String get billFinish => 'Завершить счёт';

  @override
  String get billResume => 'Возобновить счёт';

  @override
  String get billDeleteTitle => 'Удалить счёт?';

  @override
  String billDeleteMessage(String name) {
    return 'Удалить «$name»? Уже записанные платежи останутся в операциях.';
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
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'просрочено на $_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Последний закрытый период: $date';
  }

  @override
  String get billFirstDue => 'Первый срок оплаты';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счёта',
      many: '$count счетов',
      few: '$count счёта',
      one: '$count счёт',
    );
    return '$_temp0 к оплате';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, напоминает оплатить $amount ($category) из кошелька $wallet. Сумму можно менять при каждой оплате.';
  }

  @override
  String billActionFailed(String message) {
    return 'Не получилось: $message';
  }

  @override
  String get exportFile => 'Экспорт в CSV/Excel';

  @override
  String get exportTitle => 'Экспорт операций';

  @override
  String get exportRange => 'Диапазон дат';

  @override
  String get exportAllTime => 'За всё время';

  @override
  String get exportLastMonth => 'Прошлый месяц';

  @override
  String get exportThisYear => 'Этот год';

  @override
  String get exportCustomRange => 'Другой';

  @override
  String get exportType => 'Тип операции';

  @override
  String get exportAllTypes => 'Все';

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
      other: '$count операции',
      many: '$count операций',
      few: '$count операции',
      one: '$count операция',
    );
    return 'Будет экспортировано: $_temp0.';
  }

  @override
  String get exportNothing => 'Нет операций, подходящих под выбор.';

  @override
  String get exportTypeNote =>
      'Переводы и корректировки баланса включаются только при выборе «Все».';

  @override
  String get exportOfflineNote =>
      'Нет интернета, поэтому в файле будут только данные с этого устройства.';

  @override
  String get exportAction => 'Экспортировать';

  @override
  String exportFailed(String message) {
    return 'Не удалось экспортировать: $message';
  }

  @override
  String get widgetAdd => 'Добавить операцию';

  @override
  String get agree => 'Принимаю';

  @override
  String get send => 'Отправить';

  @override
  String get skip => 'Пропустить';

  @override
  String get viewPlans => 'Смотреть тарифы';

  @override
  String get aiUnavailable =>
      'Функция недоступна. Проверьте соединение и попробуйте позже.';

  @override
  String get aiNeedsPremium =>
      'Для сканирования чеков и ИИ-помощника нужен тариф Premium.';

  @override
  String get aiConsentTitle => 'Отправка данных ИИ-сервису';

  @override
  String get aiConsentBody =>
      'Для этой функции приложение отправляет фото чеков, которые вы сканируете, ваши вопросы и связанные данные из вашего учёта (суммы, категории, заметки, названия кошельков, имена должников и кредиторов) ИИ-сервису Claude компании Anthropic в США.\n\nСервер приложения не хранит переписку. Anthropic может хранить данные до 30 дней.\n\nОтключить это можно в любой момент в настройках.';

  @override
  String get aiConsentSetting => 'Отправлять данные ИИ';

  @override
  String get aiConsentOn => 'Разрешено';

  @override
  String get aiConsentOff => 'Не разрешено';

  @override
  String get aiConsentRevoke =>
      'Сканирование чеков и помощник не будут работать, пока вы снова не дадите согласие.';

  @override
  String get turnOff => 'Отключить';

  @override
  String get scanReceipt => 'Сканировать чек';

  @override
  String get readingReceipt => 'Читаем чек...';

  @override
  String get receiptNoAmount =>
      'Не удалось разобрать сумму на чеке. Введите её сами.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Чек в $currency, а кошелька в $currency у вас нет. Исходная сумма указана в заметке, введите пересчитанную.';
  }

  @override
  String get assistant => 'ИИ-помощник';

  @override
  String get assistantIntro =>
      'Спрашивайте о своих расходах обычными словами. Помощник только читает ваш учёт и ничего не добавляет и не меняет.';

  @override
  String get assistantSampleTop => 'На что я больше всего трачу в этом месяце?';

  @override
  String get assistantSampleCompare =>
      'На что я трачу больше, чем в прошлом месяце?';

  @override
  String get assistantSampleBudget => 'Какие бюджеты заканчиваются?';

  @override
  String get assistantHint => 'Введите вопрос';

  @override
  String get assistantThinking => 'Смотрим ваш учёт...';

  @override
  String get assistantDisclaimer =>
      'ИИ может ошибаться. Перепроверяйте важные цифры.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сегодня осталось $count вопроса',
      many: 'Сегодня осталось $count вопросов',
      few: 'Сегодня осталось $count вопроса',
      one: 'Сегодня остался $count вопрос',
    );
    return '$_temp0.';
  }

  @override
  String get bankInbox => 'Банковские операции';

  @override
  String bankItemsWaiting(int count) {
    return 'Банковских операций на проверку: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Проверять нечего. Когда банк сообщит о поступлении или списании, оно появится здесь для подтверждения.';

  @override
  String get bankRecord => 'Записать';

  @override
  String get bankMaybeRecorded =>
      'В учёте уже есть такая же сумма за этот день.';

  @override
  String get bankNeedsVndWallet => 'Нужен ещё не подключённый кошелёк в VND.';

  @override
  String get bankReadTitle => 'Читать уведомления банков';

  @override
  String get bankReadSubtitle => 'Обрабатывается на этом устройстве';

  @override
  String get bankReadDisclosure =>
      'Приложение будет читать уведомления банков и электронных кошельков, чтобы находить поступления и списания, даже когда оно закрыто.\n\nУведомления остаются на этом устройстве и никогда не отправляются на сервер. Приложение не сохраняет уведомления с кодами подтверждения и пропускает другие приложения.\n\nНа следующем экране включите это приложение в списке Android.';

  @override
  String get bankReadOffTitle => 'Не читать уведомления';

  @override
  String get bankReadOffBody =>
      'Незаписанные операции из уведомлений будут удалены. Записанные останутся.';

  @override
  String get bankLinks => 'Подключённые банки';

  @override
  String get bankLinksSubtitle => 'Получать операции через SePay';

  @override
  String get bankLinkIntro =>
      'SePay — сервис, который отслеживает изменения баланса. Вы создаёте там аккаунт и подключаете свой банк. Приложение никогда не запрашивает и не видит пароль от банка.';

  @override
  String get bankLinkAdd => 'Подключить кошелёк';

  @override
  String get bankLinkPickWallet => 'Кошелёк для банковского счёта';

  @override
  String get bankLinkWaiting => 'Операции ещё не поступали';

  @override
  String bankLinkLast(String date) {
    return 'Последнее получение: $date';
  }

  @override
  String get bankLinkNewKey => 'Новый ключ';

  @override
  String get bankLinkNewKeyConfirm =>
      'Старый ключ перестанет работать. Вставьте новый ключ в SePay, чтобы и дальше получать операции.';

  @override
  String get bankLinkRemove => 'Отключить';

  @override
  String get bankLinkRemoveConfirm =>
      'Незаписанные операции для этого кошелька будут удалены. Записанные останутся.';

  @override
  String get bankLinkStep1 =>
      'Создайте аккаунт на sepay.vn и добавьте свой банковский счёт.';

  @override
  String get bankLinkStep2 =>
      'Откройте WebHooks, добавьте вебхук и выберите поступления и списания.';

  @override
  String get bankLinkStep3 => 'Вставьте адрес ниже как URL для вызова.';

  @override
  String get bankLinkStep4 =>
      'Выберите аутентификацию API Key и вставьте ключ ниже.';

  @override
  String get bankLinkUrl => 'Адрес вебхука';

  @override
  String get bankLinkKey => 'Ключ';

  @override
  String get bankLinkKeyOnce =>
      'Ключ показывается только один раз. Любой, у кого он есть, может отправлять ложные операции в ваш список, поэтому храните его в секрете.';

  @override
  String get bankNeedsWallet => 'Чтобы записать это, нужен кошелёк в VND.';

  @override
  String get errorUnexpected => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get errorTimeout =>
      'Сервер слишком долго не отвечает. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get errorOffline =>
      'Не удаётся связаться с сервером. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get errorCancelled => 'Запрос отменён.';

  @override
  String get errorInsecure => 'Соединение с сервером не защищено.';

  @override
  String get errorDeviceLimit => 'Вы достигли лимита устройств по тарифу.';

  @override
  String get errorBadRequest => 'Некоторые данные неверны.';

  @override
  String get errorSessionExpired => 'Сеанс истёк. Войдите снова.';

  @override
  String get errorForbidden => 'У вас нет прав на это действие.';

  @override
  String get errorNotFound => 'Ничего не найдено.';

  @override
  String get errorConflict => 'Такое уже есть.';

  @override
  String get errorServer => 'На сервере неполадки. Попробуйте позже.';

  @override
  String get typeDebt => 'Заём';

  @override
  String get typeTransferOut => 'Перевод отправлен';

  @override
  String get typeTransferIn => 'Перевод получен';

  @override
  String get transferInTitle => 'Получен перевод';

  @override
  String transferTo(String wallet) {
    return 'Кому: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'От: $wallet';
  }

  @override
  String get periodFuture => 'Предстоящие';

  @override
  String get periodThisQuarter => 'Этот квартал';

  @override
  String get periodLastQuarter => 'Прошлый квартал';

  @override
  String get periodLastYear => 'Прошлый год';

  @override
  String get modeDay => 'По дням';

  @override
  String get modeWeek => 'По неделям';

  @override
  String get modeMonth => 'По месяцам';

  @override
  String get modeQuarter => 'По кварталам';

  @override
  String get modeYear => 'По годам';

  @override
  String get modeCustom => 'Свой период';

  @override
  String get periodAll => 'За всё время';

  @override
  String get freqDaily => 'Ежедневно';

  @override
  String get freqWeekly => 'Еженедельно';

  @override
  String get freqBiweekly => 'Раз в две недели';

  @override
  String get freqMonthly => 'Ежемесячно';

  @override
  String get freqQuarterly => 'Ежеквартально';

  @override
  String get freqYearly => 'Ежегодно';

  @override
  String get reminderTypeGoal => 'Цель';

  @override
  String get unknownDevice => 'Устройство без названия';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца назад',
      many: '$count месяцев назад',
      few: '$count месяца назад',
      one: '$count месяц назад',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Банковский счёт';

  @override
  String get walletTypeSavingsLabel => 'Накопления';

  @override
  String get allWalletsScope => 'Все кошельки';

  @override
  String get transactionsLoadFailed => 'Не удалось загрузить операции';

  @override
  String get notificationChannel => 'Уведомления';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get noNotificationsYet => 'Уведомлений пока нет';

  @override
  String get notificationsExplanation =>
      'Здесь появятся напоминания, счета, бюджеты и изменения в общих кошельках.';

  @override
  String get couldNotLoadNotifications => 'Не удалось загрузить уведомления';

  @override
  String get unreadLabel => 'Не прочитано';

  @override
  String get csvType => 'Тип';

  @override
  String get csvCurrency => 'Валюта';

  @override
  String get importBadDate => 'Не удалось прочитать дату';

  @override
  String get importBadAmount => 'Не удалось прочитать сумму';

  @override
  String get importZeroAmount => 'Сумма равна 0';

  @override
  String get importAmountTooLarge => 'Сумма слишком большая';

  @override
  String get importEmptyFile => 'Файл пуст.';

  @override
  String get importFileTooLarge =>
      'Файл слишком большой (максимум 10 МБ). Разделите его на несколько файлов.';

  @override
  String get importNoData => 'В файле нет данных.';

  @override
  String get importBadEncoding =>
      'Не удалось прочитать текст в файле. Сохраните его заново как .xlsx или «CSV UTF-8».';

  @override
  String get importOldExcel =>
      'Старые файлы Excel (.xls) и файлы с паролем не поддерживаются. Откройте файл в Excel и сохраните как .xlsx или .csv.';

  @override
  String get importBadExcel =>
      'Не удалось прочитать файл Excel. Откройте его в Excel и сохраните заново.';

  @override
  String get importExcelTooLarge =>
      'Файл Excel слишком большой. Разделите его на несколько файлов.';

  @override
  String get importExcelNoData => 'В файле Excel нет данных.';

  @override
  String importColumn(int number) {
    return 'Столбец $number';
  }

  @override
  String get uncategorized => 'Без категории';

  @override
  String get importBalanceNote =>
      'Корректировка баланса для импортированного файла';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from нельзя импортировать в кошелёк в $to';
  }

  @override
  String get categoryInUse =>
      'Категория используется, поэтому удалить её нельзя. Можно её скрыть.';

  @override
  String get categoryPendingSync =>
      'Некоторые операции этой категории ещё не отправлены. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get googleNotConfigured =>
      'Вход через Google в веб-версии не настроен.';

  @override
  String get googleNoToken =>
      'Google не подтвердил вашу личность. Попробуйте ещё раз.';

  @override
  String get reminderNotFound => 'Напоминание не найдено.';

  @override
  String get recurringNeedsWallet =>
      'Выберите кошелёк для регулярной операции.';

  @override
  String get recurringNotFound => 'Регулярная операция не найдена.';

  @override
  String get walletNotFound => 'Этого кошелька нет на устройстве.';

  @override
  String get budgetNotFound => 'Этого бюджета нет на устройстве.';

  @override
  String get perkWallets => 'Кошельки';

  @override
  String get perkDevices => 'Устройства';

  @override
  String get perkCategories => 'Свои категории расходов';

  @override
  String get perkAi => 'Сканирование чеков и ИИ-помощник';

  @override
  String get upgradeToPremium => 'Перейти на Premium';

  @override
  String get premiumPlan => 'Тариф Premium';

  @override
  String get purchaseFailed =>
      'Не удалось завершить покупку. Если деньги не списались, попробуйте ещё раз.';

  @override
  String get purchasePending =>
      'Google Play ожидает оплату. Тариф включится, как только она пройдёт.';

  @override
  String get purchaseNotConfirmed =>
      'Нет связи с сервером. Если вы уже заплатили, тариф включится, когда появится интернет.';

  @override
  String get noPurchaseToRestore =>
      'Для этого аккаунта Google не найдено купленных тарифов.';

  @override
  String get subscribePlan => 'Подписаться';

  @override
  String pricePerMonth(String price) {
    return '$price в месяц';
  }

  @override
  String pricePerYear(String price) {
    return '$price в год';
  }

  @override
  String get planAutoRenews =>
      'Тариф автоматически продлевается через Google Play, пока вы его не отмените. Отменить можно в любой момент в Google Play.';

  @override
  String get restorePurchase => 'Восстановить покупку';

  @override
  String get manageInGooglePlay => 'Управлять тарифом в Google Play';

  @override
  String get changePlan => 'Сменить тариф';

  @override
  String get changePlanNote =>
      'Google Play сразу спишет оплату за новый тариф и добавит к нему оставшееся время текущего. Текущий тариф больше не будет продлеваться.';

  @override
  String get planOnOtherGoogleAccount =>
      'Текущий тариф не привязан к этому аккаунту Google. Переключитесь на аккаунт Google, с которого он был куплен, и попробуйте снова.';

  @override
  String get deleteAccountKeepsPlan =>
      'Удаление аккаунта не отменяет тариф в Google Play. Сначала отмените его там, чтобы деньги больше не списывались.';
}
