// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'З поверненням';

  @override
  String get loginCreateAccount => 'Створіть акаунт';

  @override
  String get loginSubtitleLogin => 'Увійдіть, щоб керувати фінансами';

  @override
  String get loginSubtitleRegister => 'Зареєструйтеся, щоб почати';

  @override
  String get fullName => 'Ім’я та прізвище';

  @override
  String get pleaseEnterFullName => 'Введіть ім’я та прізвище';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Введіть email';

  @override
  String get pleaseEnterValidEmail => 'Введіть коректний email';

  @override
  String get password => 'Пароль';

  @override
  String get pleaseEnterPassword => 'Введіть пароль';

  @override
  String get passwordTooShort => 'Пароль має містити щонайменше 6 символів';

  @override
  String get login => 'Увійти';

  @override
  String get createAccount => 'Створити акаунт';

  @override
  String get or => 'Або';

  @override
  String get continueWithGoogle => 'Продовжити з Google';

  @override
  String get noAccountYetRegister => 'Немає акаунта? Зареєструйтеся';

  @override
  String get alreadyHaveAccountLogin => 'Уже маєте акаунт? Увійдіть';

  @override
  String get language => 'Мова';

  @override
  String get chooseLanguage => 'Виберіть мову';

  @override
  String get chooseWallet => 'Виберіть гаманець';

  @override
  String get noWalletsYetCreateOne =>
      'Гаманців ще немає. Спочатку створіть гаманець!';

  @override
  String get note => 'Нотатка';

  @override
  String get enterNote => 'Введіть нотатку';

  @override
  String get chooseCategory => 'Виберіть категорію';

  @override
  String get tabExpense => 'Витрата';

  @override
  String get tabIncome => 'Дохід';

  @override
  String get tabDebt => 'Борг';

  @override
  String get otherGroup => 'Інше';

  @override
  String get noCategoriesForThisType => 'Категорій цього типу ще немає';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Немає категорій за запитом «$keyword»';
  }

  @override
  String get search => 'Пошук';

  @override
  String get account => 'Акаунт';

  @override
  String get reload => 'Оновити';

  @override
  String get manageAccount => 'Керування акаунтом';

  @override
  String get savingsGoals => 'Цілі заощаджень';

  @override
  String get reminders => 'Нагадування';

  @override
  String get loggedInDevices => 'Пристрої з входом';

  @override
  String get changePassword => 'Змінити пароль';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Світла';

  @override
  String get support => 'Підтримка';

  @override
  String get aboutUs => 'Про застосунок';

  @override
  String get logout => 'Вийти';

  @override
  String appVersion(String version) {
    return 'Версія $version';
  }

  @override
  String get defaultUserName => 'Користувач';

  @override
  String get freeAccountUpgrade => 'Безкоштовний акаунт';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · до $until';
  }

  @override
  String get myWallets => 'Мої гаманці';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count гаманця',
      many: '$count гаманців',
      few: '$count гаманці',
      one: '$count гаманець',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Дані акаунта';

  @override
  String fullNameValue(String name) {
    return 'Ім’я: $name';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get close => 'Закрити';

  @override
  String get currentPassword => 'Поточний пароль';

  @override
  String get newPasswordMinLength => 'Новий пароль (щонайменше 6 символів)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Після зміни пароля можна вийти з акаунта на інших пристроях.';

  @override
  String get logoutAllDevicesTitle => 'Вийти на інших пристроях?';

  @override
  String get logoutAllDevicesQuestion =>
      'Вийти з акаунта на всіх інших пристроях, де виконано вхід?';

  @override
  String get keepAllDevicesLoggedIn => 'Ні, залишити';

  @override
  String get logoutAllDevicesConfirm => 'Вийти на всіх';

  @override
  String get cancel => 'Скасувати';

  @override
  String get change => 'Змінити';

  @override
  String get logoutConfirmMessage => 'Вийти на цьому пристрої?';

  @override
  String get registerTitle => 'Реєстрація';

  @override
  String get confirmPassword => 'Повторіть пароль';

  @override
  String get pleaseConfirmPassword => 'Введіть пароль ще раз';

  @override
  String get passwordsDoNotMatch => 'Паролі не збігаються';

  @override
  String get navOverview => 'Огляд';

  @override
  String get navTransactions => 'Операції';

  @override
  String get navBudget => 'Бюджет';

  @override
  String get navTransactionSingular => 'Операція';

  @override
  String get transfer => 'Переказ';

  @override
  String get recurringShort => 'Регулярні';

  @override
  String get addNew => 'Додати';

  @override
  String get couldNotLoadOverview => 'Не вдалося завантажити огляд';

  @override
  String get retry => 'Повторити';

  @override
  String get totalBalance => 'Загальний баланс';

  @override
  String totalBalanceExcluding(int count) {
    return 'Загальний баланс (без прихованих гаманців: $count)';
  }

  @override
  String get totalBalanceHelpText => 'Це загальний баланс усіх ваших гаманців.';

  @override
  String viewAllCount(int count) {
    return 'Показати всі ($count)';
  }

  @override
  String get noWalletsYet => 'Гаманців ще немає';

  @override
  String get notEnoughDataThisMonth =>
      'Недостатньо даних для аналізу за цей місяць';

  @override
  String get totalExpense => 'Загальні витрати';

  @override
  String totalSpentValue(String amount) {
    return 'Усього витрачено: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Місяць $month/$year';
  }

  @override
  String get average => 'У середньому';

  @override
  String perDayValue(String amount) {
    return '$amount/день';
  }

  @override
  String get viewDetails => 'Докладніше';

  @override
  String get noPreviousMonthToCompare => 'немає минулого місяця для порівняння';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% до минулого місяця';
  }

  @override
  String get spendingInsight => 'Підсумки цього місяця';

  @override
  String get previousPeriod => 'Попередній період';

  @override
  String get nextPeriod => 'Наступний період';

  @override
  String get choosePeriod => 'Виберіть період';

  @override
  String get spendingInsightHelpText =>
      'Категорія з найбільшими витратами за місяць, середні витрати на день і порівняння з минулим місяцем.';

  @override
  String get reportThisMonth => 'Звіт за цей місяць';

  @override
  String reportForMonth(int month, int year) {
    return 'Звіт за $month/$year';
  }

  @override
  String get viewReport => 'Відкрити звіт';

  @override
  String get totalSpentLabel => 'Усього витрачено';

  @override
  String get totalIncome => 'Загальний дохід';

  @override
  String get reportPageTitle => 'Звіт';

  @override
  String get netIncomeLabel => 'Чистий дохід';

  @override
  String get viewDetailsAction => 'Докладніше';

  @override
  String get netIncomeDetailTitle => 'Докладно про чистий дохід';

  @override
  String get expenseDetailTitle => 'Докладно про витрати';

  @override
  String get incomeDetailTitle => 'Докладно про доходи';

  @override
  String reportExcludedNote(int count) {
    return 'У балансі не враховано гаманці, виключені із загальної суми: $count. Доходи та витрати, як і раніше, охоплюють усі гаманці.';
  }

  @override
  String get incomeShortLabel => 'Дохід';

  @override
  String get expenseShortLabel => 'Витрата';

  @override
  String get reportByGroupLabel => 'Звіт за групами';

  @override
  String get viewGroupReportAction => 'Відкрити звіт за групами';

  @override
  String get debtLabel => 'Борг';

  @override
  String get lendLabel => 'Дано в борг';

  @override
  String get otherShortLabel => 'Інше';

  @override
  String get chooseWalletScopeTitle => 'Виберіть охоплення';

  @override
  String get reportHelpMessage =>
      'Цифри взято з операцій, записаних на цьому пристрої, за вибраний вище період і за вибраними гаманцями. Позичене вважається доходом, а погашення боргу й дане в борг — витратою, бо і те, і те змінює реальний баланс гаманця.';

  @override
  String get noDataForPeriod => 'За цей період немає операцій';

  @override
  String get chooseGroupLabel => 'Виберіть групу';

  @override
  String get chooseGroupToViewReport => 'Виберіть групу, щоб побачити звіт';

  @override
  String get dailyAverageLabel => 'Середнє за день';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Порівняти із середнім за 3 місяці';

  @override
  String get showAction => 'Показати';

  @override
  String get hideAction => 'Сховати';

  @override
  String get detailsTabLabel => 'Подробиці';

  @override
  String get trendTabLabel => 'Динаміка';

  @override
  String get transactionListLink => 'Список операцій';

  @override
  String get overspent => 'Перевитрата';

  @override
  String get remainingThisMonth => 'Залишилося на цей місяць';

  @override
  String get noIncomeRecordedThisMonth => 'Цього місяця доходів немає';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Витрачено $percent% доходу';
  }

  @override
  String get quickActions => 'Швидкі дії';

  @override
  String get goals => 'Цілі';

  @override
  String get proPlan => 'Тариф Pro';

  @override
  String get recentTransactions => 'Останні операції';

  @override
  String get viewAll => 'Показати всі';

  @override
  String get noTransactionsYet => 'Операцій ще немає';

  @override
  String get topSpending => 'Найбільші витрати';

  @override
  String get noExpensesThisMonth => 'Цього місяця витрат немає';

  @override
  String get countedTowardTotal => 'Враховується в загальній сумі';

  @override
  String get notCountedTowardTotal => 'Не враховується в загальній сумі';

  @override
  String get done => 'Готово';

  @override
  String get edit => 'Змінити';

  @override
  String get grandTotal => 'Загальний підсумок';

  @override
  String get grandTotalHelpText =>
      'Загальний баланс врахованих гаманців, без тих, які ви виключили. Гаманці в інших валютах показано окремо, бо застосунок не перераховує суми за курсом.';

  @override
  String get addWallet => 'Додати гаманець';

  @override
  String get linkService => 'Підключити сервіс';

  @override
  String deleteWalletTitle(String name) {
    return 'Видалити «$name»?';
  }

  @override
  String get deleteWalletMessage =>
      'Разом із гаманцем буде видалено всі його операції, відновити їх не можна. Перекази, вже надіслані в інші гаманці, залишаться там.';

  @override
  String get delete => 'Видалити';

  @override
  String get addWalletTitle => 'Додати гаманець';

  @override
  String get chooseWalletType => 'Виберіть тип гаманця';

  @override
  String get walletTypeCash => 'Готівка';

  @override
  String get walletTypeCashSubtitle => 'Гроші на руках';

  @override
  String get walletTypeBank => 'Банк';

  @override
  String get walletTypeBankSubtitle => 'Банківський рахунок, картка';

  @override
  String get walletTypeEWallet => 'Електронний гаманець';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Ощадний гаманець';

  @override
  String get walletTypeSavingsSubtitle => 'Заощадження';

  @override
  String get later => 'Пізніше';

  @override
  String get currencyLabel => 'Валюта';

  @override
  String get currencyListLoadError =>
      'Не вдалося завантажити список валют. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get linkedBank => 'Підключений банк';

  @override
  String get notLinked => 'Не підключено';

  @override
  String get noNoteYet => 'Нотатки ще немає';

  @override
  String get excludeFromTotal => 'Виключити із загальної суми';

  @override
  String get excludeFromTotalHelpText =>
      'Не враховувати цей гаманець у загальному балансі на головному екрані';

  @override
  String get action => 'Дія';

  @override
  String get transferToAnotherWallet => 'Переказати в інший гаманець';

  @override
  String get deleteWallet => 'Видалити гаманець';

  @override
  String get currencyVnd => 'В’єтнамський донг';

  @override
  String get currencyUsd => 'Долар США';

  @override
  String get currencyEur => 'Євро';

  @override
  String get couldNotLoadGoals => 'Не вдалося завантажити цілі';

  @override
  String get addGoal => 'Додати ціль';

  @override
  String get noGoalsYet => 'Цілей ще немає';

  @override
  String get goalExplanation =>
      'Ціль — це ощадний гаманець із заданою сумою: кладіть у нього гроші, і прогрес зростає сам, більше нічого робити не потрібно.';

  @override
  String get createGoal => 'Створити ціль';

  @override
  String get goalReached => 'Цілі досягнуто 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'бракує $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days днів',
      few: '$days дні',
      one: '$days день',
    );
    return 'прострочено на $_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'залишилося $days дня',
      many: 'залишилося $days днів',
      few: 'залишилося $days дні',
      one: 'залишився $days день',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'потрібно $amount/міс.';
  }

  @override
  String get goalStatusCompleted => 'Завершено';

  @override
  String get goalStatusOverdue => 'Прострочено';

  @override
  String get goalStatusInProgress => 'У процесі';

  @override
  String get editWallet => 'Змінити гаманець';

  @override
  String addWalletTypeTitle(String type) {
    return 'Додати: $type';
  }

  @override
  String get walletName => 'Назва гаманця';

  @override
  String get walletNameHint => 'наприклад, Готівка';

  @override
  String get currentAmount => 'Поточна сума';

  @override
  String get initialBalance => 'Початковий баланс';

  @override
  String get chooseBank => 'Виберіть банк';

  @override
  String get goalTarget => 'Цільова сума';

  @override
  String get endDate => 'Дата завершення';

  @override
  String get noDeadlineSet => 'Термін не задано';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Не враховувати цей гаманець у загальному балансі';

  @override
  String get save => 'Зберегти';

  @override
  String get keypadDone => 'ГОТОВО';

  @override
  String get needAtLeastTwoWallets =>
      'Для переказу потрібно щонайменше 2 гаманці.\nСпочатку створіть ще один.';

  @override
  String get fromWallet => 'З гаманця';

  @override
  String get transferFromWalletTitle => 'Переказ із гаманця';

  @override
  String get toWallet => 'У гаманець';

  @override
  String get transferToWalletTitle => 'Переказ у гаманець';

  @override
  String get transferAmount => 'Сума переказу';

  @override
  String get receivedAmount => 'Отримана сума';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'У гаманців різні валюти ($from → $to), тому введіть фактично отриману суму.';
  }

  @override
  String get transferDate => 'Дата переказу';

  @override
  String get afterTransfer => 'Після переказу';

  @override
  String get balanceAdjustmentTitle => 'Скоригувати баланс';

  @override
  String get currentBalanceLabel => 'Поточний баланс';

  @override
  String get actualBalanceLabel => 'Фактичний баланс';

  @override
  String get chooseWalletToAdjustTitle => 'Виберіть гаманець для коригування';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Баланс уже збігається, коригувати не потрібно.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Баланс збільшиться на $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Баланс зменшиться на $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Баланс скориговано';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Не вдалося скоригувати баланс: $message';
  }

  @override
  String get duplicate => 'Дублювати';

  @override
  String get deleteTransactionAction => 'Видалити операцію';

  @override
  String get deleteTransferConfirmMessage =>
      'Видалити цей переказ? Обидві його частини в обох гаманцях буде видалено.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Видалити «$title»? Баланс гаманця буде перераховано.';
  }

  @override
  String get editTransaction => 'Змінити операцію';

  @override
  String get addTransaction => 'Додати операцію';

  @override
  String get chooseAccount => 'Виберіть гаманець';

  @override
  String get amount => 'Сума';

  @override
  String get category => 'Категорія';

  @override
  String get allWallets => 'Усі гаманці';

  @override
  String get selectedWalletFallback => 'Вибраний гаманець';

  @override
  String get searchTransactionsTooltip => 'Пошук операцій';

  @override
  String get searchByNameNoteCategoryHint =>
      'Пошук за назвою, нотаткою, категорією';

  @override
  String get closeSearchTooltip => 'Закрити пошук';

  @override
  String get optionsTooltip => 'Параметри';

  @override
  String get fromDate => 'З дати';

  @override
  String get toDate => 'До дати';

  @override
  String get moneyIn => 'Надходження';

  @override
  String get moneyOut => 'Списання';

  @override
  String get walletTransferRow => 'Переказ між гаманцями';

  @override
  String get transferMovedInsideTooltip =>
      'Гроші, переміщені між вашими гаманцями.\nЦе не дохід і не витрата, тому у двох рядках вище не враховується.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Гроші, що надійшли з іншого вашого гаманця.\nЦе не дохід і не витрата, тому у двох рядках вище не враховується.';

  @override
  String get balanceAdjustmentRow => 'Коригування балансу';

  @override
  String get balanceAdjustmentTooltip =>
      'Баланс гаманця приведено до фактичного.\nЦе не дохід і не витрата, тому у двох рядках вище не враховується.';

  @override
  String get viewByGroupMenuItem => 'Показати за групами';

  @override
  String get bulkDeleteMenuItem => 'Видалити кілька операцій';

  @override
  String get adjustBalanceMenuItem => 'Скоригувати баланс';

  @override
  String get syncWalletMenuItem => 'Синхронізувати гаманець';

  @override
  String get syncWalletSuccessLog => 'Синхронізовано';

  @override
  String syncWalletFailedLog(String message) {
    return 'Помилка синхронізації: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Вибрано: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Скасувати вибір';

  @override
  String get deleteSelectedAction => 'Видалити';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операцію',
    );
    return 'Видалити $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Баланси гаманців буде перераховано. Для вибраних переказів видалиться й парний запис в іншому гаманці.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Не вдалося видалити операції ($failed з $total): $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операцію',
    );
    return 'Видалено $_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Вибрати кілька';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Серед завантажених операцій немає збігів із «$keyword»';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Завантажених операцій за запитом «$keyword»: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Враховано лише операції в $currency. Гаманці в $walletNames сюди не входять.';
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
      other: '$count прихованого гаманця',
      many: '$count прихованими гаманцями',
      few: '$count прихованими гаманцями',
      one: '$count прихованим гаманцем',
    );
    return 'Баланс (разом із $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Не вдалося завантажити операції';

  @override
  String noTransactionsInPeriod(String period) {
    return 'У «$period» немає операцій';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Немає операцій за запитом «$keyword»';
  }

  @override
  String transferToWalletName(String name) {
    return 'Кому: $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Від: $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Показано всі операції: $count';
  }

  @override
  String get noWalletsShort => 'Гаманців ще немає';

  @override
  String get allWalletsSubtitle => 'Операції з усіх ваших гаманців разом';

  @override
  String get budgetTitle => 'Бюджет';

  @override
  String get previousMonth => 'Попередній місяць';

  @override
  String get nextMonth => 'Наступний місяць';

  @override
  String monthSlashYear(int month, int year) {
    return 'Місяць $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Не вдалося завантажити бюджети';

  @override
  String get noBudgetsYet => 'Бюджетів ще немає';

  @override
  String get createBudgetToTrackSpending =>
      'Створіть бюджет, щоб стежити за витратами';

  @override
  String get createBudget => 'Створити бюджет';

  @override
  String get spentLabel => 'Витрачено';

  @override
  String get overLimit => 'Перевитрата';

  @override
  String get remaining => 'Залишилося';

  @override
  String get deleteBudgetTitle => 'Видалити бюджет';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Видалити ліміт «$name»?';
  }

  @override
  String get overallTotal => 'Загальний бюджет';

  @override
  String get editBudget => 'Змінити бюджет';

  @override
  String get addBudget => 'Додати бюджет';

  @override
  String get lockedFieldsNote =>
      'Категорію та період не можна змінити після створення. Для цього видаліть бюджет і створіть новий.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'На період $range уже є загальний бюджет. Змініть його, а не створюйте новий.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Бюджет для категорії «$category» уже перетинається з періодом $range.';
  }

  @override
  String get budgetCalculationTitle => 'Як рахується бюджет';

  @override
  String get budgetCalculationExplanation =>
      'До витраченого входять лише витрати точно за цей період і в гаманцях тієї самої валюти. Операції, записані наперед на наступний період, поки не враховуються. Кожна категорія може мати лише один бюджет на період, і періоди не можуть перетинатися.';

  @override
  String get periodTypeLabel => 'Тип періоду';

  @override
  String get choosePeriodType => 'Виберіть тип періоду';

  @override
  String get periodTypeDay => 'День';

  @override
  String get periodTypeWeek => 'Тиждень';

  @override
  String get periodTypeMonth => 'Місяць';

  @override
  String get periodTypeQuarter => 'Квартал';

  @override
  String get periodTypeYear => 'Рік';

  @override
  String get periodTypeAll => 'Усі';

  @override
  String get periodTypeCustom => 'Інший';

  @override
  String get timeRangeSheetTitle => 'Діапазон дат';

  @override
  String get periodAppliedLabel => 'Період дії';

  @override
  String get customStartDateLabel => 'Від';

  @override
  String get customEndDateLabel => 'До';

  @override
  String get repeatBudgetLabel => 'Повторювати';

  @override
  String get repeatBudgetHelpText =>
      'Коли період закінчиться, наступний створиться автоматично з тією самою тривалістю та лімітом.';

  @override
  String get editRecurringTransactionTitle => 'Змінити регулярну операцію';

  @override
  String get recurringTransactionTitle => 'Регулярна операція';

  @override
  String get descriptionLabel => 'Опис';

  @override
  String get walletLabel => 'Гаманець';

  @override
  String get loadingEllipsis => 'Завантаження...';

  @override
  String get repeatLabel => 'Повторювати';

  @override
  String get startFrom => 'Початок';

  @override
  String get endLabel => 'Завершення';

  @override
  String get noLimit => 'Безстроково';

  @override
  String get dayOfMonthLabel => 'День місяця';

  @override
  String followStartDate(int day) {
    return 'Як у даті початку ($day)';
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
    return '$frequency$anchor, автоматично записує $amount ($category) у гаманець $wallet.';
  }

  @override
  String get couldNotLoadList => 'Не вдалося завантажити список';

  @override
  String get addRule => 'Додати правило';

  @override
  String get noRecurringTransactionsYet => 'Регулярних операцій ще немає';

  @override
  String get recurringTransactionExplanation =>
      'Створіть правила для того, що повторюється: оренда, зарплата, підписки. Застосунок сам запише операцію, коли настане термін.';

  @override
  String nextOccurrence(String date) {
    return 'Наступна: $date';
  }

  @override
  String get paused => 'Призупинено';

  @override
  String get holdToDelete => 'Утримуйте, щоб видалити';

  @override
  String get deleteRuleTitle => 'Видалити правило';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Видалити «$description»? Уже створені операції залишаться.';
  }

  @override
  String get editReminder => 'Змінити нагадування';

  @override
  String get newReminder => 'Нове нагадування';

  @override
  String get whatToRemind => 'Про що нагадати';

  @override
  String get whatToRemindHint => 'Наприклад: Заплатити за оренду';

  @override
  String get reminderTypeLabel => 'Тип нагадування';

  @override
  String get typeBill => 'Рахунок до сплати';

  @override
  String get typeCustom => 'Інший';

  @override
  String get reminderDateLabel => 'Дата нагадування';

  @override
  String get reminderTimeLabel => 'Час нагадування';

  @override
  String get relatedBudgetLabel => 'Пов’язаний бюджет';

  @override
  String get relatedGoalLabel => 'Пов’язана ціль';

  @override
  String get notAttached => 'Не прив’язано';

  @override
  String get reminderHintText =>
      'Телефон покаже сповіщення у призначений час, навіть без інтернету.';

  @override
  String get noBudgetsToAttach => 'Ще немає бюджетів для прив’язки.';

  @override
  String get noGoalsToAttach => 'Ще немає цілей для прив’язки.';

  @override
  String get reminderHintWeb =>
      'Вебверсія не надсилає сповіщень, тому перевіряйте терміни в розділі «Нагадування». Щоб отримувати сповіщення вчасно, користуйтеся застосунком на телефоні.';

  @override
  String get remindersTitle => 'Нагадування';

  @override
  String get couldNotLoadReminders => 'Не вдалося завантажити нагадування';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Попереду';

  @override
  String get doneSection => 'Готово';

  @override
  String get addReminder => 'Додати нагадування';

  @override
  String get noRemindersYet => 'Нагадувань ще немає';

  @override
  String get reminderListExplanation =>
      'Записуйте все, що треба зробити вчасно: оренду, борги, перевірку бюджету, — і нічого не забудете.';

  @override
  String get unmark => 'Зняти позначку';

  @override
  String get markDone => 'Позначити виконаним';

  @override
  String get holdToDeleteMultiline => 'Утримуйте,\nщоб видалити';

  @override
  String dueNow(String time) {
    return 'Час настав — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days днів',
      few: '$days дні',
      one: '$days день',
    );
    return 'Прострочено на $_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'Сьогодні $time';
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
      other: 'Залишилося $days дня',
      many: 'Залишилося $days днів',
      few: 'Залишилося $days дні',
      one: 'Залишився $days день',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Видалити нагадування';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Видалити «$title»?';
  }

  @override
  String get upgradePlanPageTitle => 'Покращити тариф';

  @override
  String get upgradeAccountHeading => 'Покращити акаунт';

  @override
  String get inUse => 'Використовується';

  @override
  String expiresOn(String date) {
    return 'Діє до $date';
  }

  @override
  String get logoutDeviceTooltip => 'Вийти на цьому пристрої';

  @override
  String get logoutDeviceTitle => 'Вийти на цьому пристрої?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'На пристрої $deviceName буде виконано вихід, і доведеться увійти знову.\n\nДані не постраждають: гаманці, операції та бюджети залишаться на сервері.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Використовується пристроїв: $used з $max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Ліміт вичерпано. Вийдіть на одному з пристроїв, перш ніж додавати новий.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max гаманця',
      many: '$max гаманців',
      few: '$max гаманці',
      one: '$max гаманець',
    );
    return 'Безкоштовний тариф дозволяє не більше ніж $_temp0. Щоб створити більше, потрібен Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'У безкоштовному тарифі не можна створювати категорії витрат. Вбудованими можна користуватися як зазвичай.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'У безкоштовному тарифі не можна створювати категорії витрат. Виберіть вбудовану категорію для: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Максимальна кількість пристроїв залежить від тарифу.';

  @override
  String get deviceCalculationTitle => 'Як рахуються пристрої';

  @override
  String get deviceCalculationExplanation =>
      'Кожен пристрій рахується один раз, навіть якщо ви входили на ньому кілька разів. Після виходу місце одразу звільняється. Перевстановлений застосунок вважається новим пристроєм.';

  @override
  String get noDevicesRecordedYet => 'Пристроїв ще немає';

  @override
  String get pullToReloadHint =>
      'Потягніть униз, щоб оновити. Якщо список і далі порожній, увійдіть знову.';

  @override
  String get currentDeviceBadge => 'Цей пристрій';

  @override
  String lastActive(String label) {
    return 'Активність: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices пристрою',
      many: '$maxDevices пристроїв',
      few: '$maxDevices пристрої',
      one: '$maxDevices пристрій',
    );
    return 'Досягнуто ліміту: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Виберіть пристрій, на якому треба вийти, і вхід виконається на цьому.';

  @override
  String get phoneNumberLabel => 'Номер телефону';

  @override
  String get phoneNumberHint => 'Наприклад: 0912345678';

  @override
  String get dateOfBirthLabel => 'Дата народження';

  @override
  String get notSetYet => 'Не вказано';

  @override
  String get addressLabel => 'Адреса';

  @override
  String get addressHint => 'Наприклад: вул. Садова, 1, кв. 5';

  @override
  String get convertCurrencyTooltip => 'Перерахувати з іншої валюти';

  @override
  String get convertCurrencyTitle => 'Перерахунок за курсом';

  @override
  String get convertFromLabel => 'Від';

  @override
  String get convertAmountHint => 'Введіть суму';

  @override
  String get applyAction => 'Застосувати';

  @override
  String get checkRateAction => 'Дізнатися курс';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Перераховано з $amount за довідковим курсом.';
  }

  @override
  String get convertHelperNote =>
      'Це лише підказка під час введення суми: до балансів і підсумків вона автоматично не застосовується.';

  @override
  String get insightWeekTitle => 'Цей тиждень і минулий';

  @override
  String get insightMonthTitle => 'Цей місяць і минулий';

  @override
  String get thisWeekLabel => 'Цей тиждень';

  @override
  String get lastWeekLabel => 'Минулий тиждень';

  @override
  String get thisMonthLabel => 'Цей місяць';

  @override
  String get noPreviousPeriodToCompare => 'За попередній період ще немає даних';

  @override
  String get insightHelpText =>
      'Порівнює надходження та списання за два сусідні періоди. Лише для довідки: на баланси й збережені підсумки не впливає.';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get displaySection => 'Вигляд';

  @override
  String get systemSection => 'Система';

  @override
  String get databaseSection => 'База даних';

  @override
  String get firstDayOfWeekLabel => 'Перший день тижня';

  @override
  String get weekdayMonday => 'Понеділок';

  @override
  String get weekdaySunday => 'Неділя';

  @override
  String get moneyDisplayStyleLabel => 'Формат сум';

  @override
  String get moneyAbbreviateLabel => 'Скорочувати великі суми';

  @override
  String get moneyShowCurrencyUnitLabel => 'Показувати валюту';

  @override
  String get moneyAlwaysShowDecimalsSection =>
      'Завжди показувати дробову частину';

  @override
  String get moneyDecimalSeparatorSection => 'Десятковий роздільник';

  @override
  String get moneyNegativeStyleSection => 'Вигляд додатних і від’ємних чисел';

  @override
  String get moneyNegativeStyleDefault => 'Кольором';

  @override
  String get moneyNegativeStyleSign => 'Зі знаком +/-';

  @override
  String get moneyNegativeStyleParentheses => 'У дужках ( )';

  @override
  String get dateFormatLabel => 'Формат дати';

  @override
  String get overviewDisplayModeLabel => 'Вигляд огляду';

  @override
  String get chooseOverviewDisplayMode => 'Виберіть вигляд';

  @override
  String get overviewModeMoneyInOut => 'Надходження/Списання';

  @override
  String get overviewModeBalance => 'Баланс на початок/кінець';

  @override
  String get openingBalanceLabel => 'Баланс на початок';

  @override
  String get closingBalanceLabel => 'Баланс на кінець';

  @override
  String get todayAllowance => 'Можна витратити сьогодні';

  @override
  String get todayAllowanceOver => 'Бюджет на місяць перевищено';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'залишилося $days дня',
      many: 'залишилося $days днів',
      few: 'залишилося $days дні',
      one: 'залишився $days день',
    );
    return 'За місячними бюджетами, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Ліміти на місяць';

  @override
  String periodLimitTitle(String period) {
    return 'Ліміти: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Залишилося $days дня',
      many: 'Залишилося $days днів',
      few: 'Залишилося $days дні',
      one: 'Залишився $days день',
    );
    return '$_temp0, $amount на день';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'залишилося $days дня',
      many: 'залишилося $days днів',
      few: 'залишилося $days дні',
      one: 'залишився $days день',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Щомісяця';

  @override
  String get budgetGroupOther => 'Інші періоди';

  @override
  String budgetOverBy(String amount) {
    return 'Перевитрата $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Залишилося $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Ліміт $amount';
  }

  @override
  String get budgetProjected => 'Прогноз';

  @override
  String get noBudgetsForFilter => 'Немає бюджетів із таким періодом';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Бюджет «$name»: залишилося $left, після цієї операції — $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Бюджет «$name»: залишилося $left, ця операція перевищить його на $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Бюджет «$name» уже перевищено на $over';
  }

  @override
  String get filterAll => 'Усі';

  @override
  String get filterExpense => 'Витрата';

  @override
  String get filterIncome => 'Дохід';

  @override
  String get filterDebt => 'Борг';

  @override
  String get filterTransfer => 'Переказ';

  @override
  String get noTransactionsOfType => 'За цей період немає операцій такого типу';

  @override
  String get moneyDifference => 'Різниця';

  @override
  String get otherCategory => 'Інше';

  @override
  String get accountGroupMoney => 'Мої гроші';

  @override
  String get accountGroupSecurity => 'Безпека та налаштування';

  @override
  String get freePlanShort => 'Безкоштовно';

  @override
  String get yesterdayShort => 'Учора';

  @override
  String get todayShort => 'Сьогодні';

  @override
  String get themeDark => 'Темна';

  @override
  String get themeSystem => 'Система';

  @override
  String get forgotPassword => 'Забули пароль?';

  @override
  String get forgotPasswordTitle => 'Відновлення пароля';

  @override
  String get forgotPasswordIntro =>
      'Введіть email, указаний під час реєстрації. Ми надішлемо посилання для створення нового пароля.';

  @override
  String get sendResetLink => 'Надіслати посилання';

  @override
  String get backToLogin => 'Повернутися до входу';

  @override
  String get resendResetLink => 'Не надійшло? Надіслати ще раз';

  @override
  String get resetLinkSentTitle => 'Перевірте пошту';

  @override
  String resetLinkSentMessage(String email) {
    return 'Якщо адресу $email зареєстровано, посилання для скидання надійде за кілька хвилин. Перевірте й папку «Спам».';
  }

  @override
  String get deleteAccount => 'Видалити акаунт';

  @override
  String get deleteForever => 'Видалити назавжди';

  @override
  String get deleteAccountWarningTitle => 'Цю дію не можна скасувати';

  @override
  String get deleteAccountWarning =>
      'Усі гаманці, операції, бюджети, цілі, нагадування та поточний тариф буде видалено із сервера й цього пристрою. Якщо хочете зберегти копію, спочатку експортуйте CSV.';

  @override
  String get deleteAccountPasswordHint => 'Введіть пароль для підтвердження';

  @override
  String get deleteAccountGoogleHint =>
      'Реєструвалися через Google і не маєте пароля?';

  @override
  String get confirmWithGoogle => 'Підтвердити через Google';

  @override
  String get deleteAccountConfirmTitle => 'Видалити цей акаунт?';

  @override
  String get deleteAccountConfirmMessage =>
      'Усі дані видаляються одразу, відновити їх не можна.';

  @override
  String get newCategory => 'Нова категорія';

  @override
  String get parentCategoryLabel => 'Батьківська категорія';

  @override
  String get noParentCategory => 'Немає';

  @override
  String get futureTransactionHint =>
      'Заплановано: баланс зміниться лише цього дня.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Разом із витратами в підкатегоріях: $names';
  }

  @override
  String get addCategory => 'Додати категорію';

  @override
  String get editCategory => 'Змінити категорію';

  @override
  String get categoryNameHint => 'Назва категорії';

  @override
  String get categoryGroupLabel => 'Група';

  @override
  String get chooseCategoryGroup => 'Виберіть групу';

  @override
  String get chooseIcon => 'Виберіть значок';

  @override
  String get iconGroupFamily => 'Сім’я';

  @override
  String get iconGroupMoney => 'Гроші';

  @override
  String get iconLabel => 'Значок';

  @override
  String get myCategoriesSection => 'Власні';

  @override
  String get systemCategoriesSection => 'Вбудовані';

  @override
  String get noCustomCategories =>
      'Ви ще не створили жодної категорії. Торкніться, щоб додати.';

  @override
  String get categoryHidden => 'Приховані';

  @override
  String get hideCategory => 'Сховати';

  @override
  String get showCategory => 'Показати знову';

  @override
  String deleteCategoryTitle(String name) {
    return 'Видалити категорію $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Операції та бюджети не постраждають. Категорію, яка використовується, можна лише приховати, але не видалити.';

  @override
  String get accountGroupInfo => 'Інформація';

  @override
  String get contactUs => 'Зв’язатися з нами';

  @override
  String get registerAgreement =>
      'Створюючи обліковий запис, ви приймаєте [Умови використання] та [Політику конфіденційності].';

  @override
  String get termsOfUse => 'Умови використання';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get openSourceLicenses => 'Ліцензії відкритого ПЗ';

  @override
  String get aboutDescription =>
      'Облік витрат, гаманців, бюджетів і цілей заощаджень.';

  @override
  String get faqCurrencyQ =>
      'Чому мій гаманець у USD не входить до загальної суми?';

  @override
  String get faqCurrencyA =>
      'Кожна валюта рахується окремо й ніколи не перераховується. Курси змінюються щодня, і загальна сума не була б реальним балансом.';

  @override
  String get faqFutureQ => 'Чи враховуються майбутні операції в бюджеті?';

  @override
  String get faqFutureA =>
      'Поки ні. Операція, записана наперед, вважається витратою лише тоді, коли настане її дата.';

  @override
  String get faqAllowanceQ => 'Як рахується «Можна витратити сьогодні»?';

  @override
  String get faqAllowanceA =>
      'Це залишок місячного бюджету, поділений на кількість днів, що лишилися, разом із сьогоднішнім. Якщо місячного бюджету немає, картку приховано.';

  @override
  String get faqOfflineQ => 'Чи можна користуватися застосунком без інтернету?';

  @override
  String get faqOfflineA =>
      'Так, для гаманців, операцій і бюджетів: вони надішлються, коли з’явиться зв’язок. Категоріям, нагадуванням і регулярним операціям потрібен інтернет.';

  @override
  String get faqCategoryQ => 'Чому я не можу видалити категорію?';

  @override
  String get faqCategoryA =>
      'Категорію, яка використовується в операції, бюджеті або регулярному правилі, можна лише приховати. Вона зникне з вибору, але історія збережеться.';

  @override
  String get faqDeviceQ => 'Чи втрачу я дані, якщо зміню телефон?';

  @override
  String get faqDeviceA =>
      'Ні. Увійдіть у той самий акаунт, і дані завантажаться самі. Тільки спочатку відкрийте застосунок на старому телефоні з інтернетом, щоб надіслати записане офлайн.';

  @override
  String get comingSoon => 'Незабаром';

  @override
  String get plansComingSoonMessage =>
      'Ці тарифи ще готуються, придбати їх поки не можна. Усе, що є в безкоштовній версії, працює як зазвичай.';

  @override
  String get transactionTypeLabel => 'Тип операції';

  @override
  String get categoryTypeLabel => 'Тип категорії';

  @override
  String get clearFilter => 'Скинути фільтр';

  @override
  String get shareWallet => 'Поділитися гаманцем';

  @override
  String get inviteByEmail => 'Запросити через email';

  @override
  String get shareWalletExplanation =>
      'Запрошені побачать гаманець лише після того, як приймуть запрошення. Їм буде видно всі його операції та назви створених вами категорій. Змінювати й видаляти гаманець і запрошувати інших можете тільки ви.';

  @override
  String get shareWaiting => 'Очікує на прийняття';

  @override
  String get permissionView => 'Лише перегляд';

  @override
  String get permissionWrite => 'Може додавати операції';

  @override
  String get permissionViewDescription =>
      'Бачить баланс і операції, але нічого не може змінювати.';

  @override
  String get permissionWriteDescription =>
      'Може додавати операції, а також змінювати й видаляти ті, які сам додав.';

  @override
  String get removeMember => 'Прибрати з гаманця';

  @override
  String get cancelInvitation => 'Скасувати запрошення';

  @override
  String get shareEmptyTitle => 'Цим гаманцем ви ні з ким не ділитеся';

  @override
  String get shareEmptyHint =>
      'Запросіть когось через email, щоб вести гаманець разом.';

  @override
  String get inviteEmailHint => 'Email запрошеного';

  @override
  String get inviteExplanation =>
      'На цю адресу надійде лист, а запрошення з’явиться в застосунку після входу саме з цим email. Якщо акаунта немає, воно з’явиться після реєстрації з цим email.';

  @override
  String get sendInvitation => 'Надіслати запрошення';

  @override
  String get walletInvitations => 'Запрошення до гаманців';

  @override
  String get noInvitationsTitle => 'Запрошень немає';

  @override
  String get noInvitationsHint =>
      'Коли вас запросять до спільного гаманця, запрошення з’явиться тут.';

  @override
  String get declineInvitation => 'Відхилити';

  @override
  String get acceptInvitation => 'Прийняти';

  @override
  String get sharedWithMe => 'Доступні вам';

  @override
  String get walletOwnerLabel => 'Власник';

  @override
  String get yourPermissionLabel => 'Ваш доступ';

  @override
  String get leaveWallet => 'Покинути гаманець';

  @override
  String get readOnlyTransactionNote => 'Цю операцію можна лише переглядати.';

  @override
  String changePermissionTo(String permission) {
    return 'Змінити на: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name більше не побачить цей гаманець. Додані операції залишаться.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Запрошення, надіслане на $email, перестане діяти.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Запрошує $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Очікують: $count';
  }

  @override
  String get walletEventsShared =>
      'Ті, хто користується спільним гаманцем, бачать і події, прив’язані до цього гаманця.';

  @override
  String walletOfOwner(String name) {
    return 'Власник: $name';
  }

  @override
  String recordedBy(String name) {
    return 'автор: $name';
  }

  @override
  String get recordedByMe => 'Додали ви';

  @override
  String get recorder => 'Хто додав';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Ви більше не побачите $wallet. Додані вами операції залишаться в гаманці, власник: $owner.';
  }

  @override
  String get verifyEmail => 'Підтвердити email';

  @override
  String get emailNotVerified => 'Не підтверджено';

  @override
  String get wrongEmailGoBack => 'Помилка в email? Поверніться й виправте';

  @override
  String get verifyEmailReason =>
      'Запрошення до гаманців надсилаються на email, тому потрібно переконатися, що ця адреса ваша.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Підтвердьте email, щоб бачити запрошення';

  @override
  String verificationCodeSent(String email) {
    return 'Ми надіслали код із 6 цифр на $email. Він діє 15 хвилин. Перевірте й папку «Спам».';
  }

  @override
  String get resendCode => 'Надіслати код ще раз';

  @override
  String resendCodeIn(int seconds) {
    return 'Надіслати ще раз через $seconds с';
  }

  @override
  String get confirmCode => 'Підтвердити';

  @override
  String get appLock => 'Блокування застосунку';

  @override
  String get appLockWithPin => 'Блокувати PIN-кодом';

  @override
  String get appLockOn => 'Увімк.';

  @override
  String get appLockOff => 'Вимк.';

  @override
  String get appLockExplain =>
      'Застосунок блокується під час повторного відкриття або якщо ви вийшли з нього на 30 секунд і довше. Після виходу з акаунта блокування вимикається.';

  @override
  String get unlockWithBiometrics => 'Розблокування відбитком або обличчям';

  @override
  String get biometricReason =>
      'Підтвердьте, що це ви, щоб відкрити застосунок';

  @override
  String get changePin => 'Змінити PIN-код';

  @override
  String get createPin => 'Створіть PIN-код';

  @override
  String get createPinHint => 'Виберіть цифри, які знаєте лише ви';

  @override
  String get repeatPin => 'Повторіть PIN-код';

  @override
  String get repeatPinHint => 'Введіть ті самі цифри ще раз';

  @override
  String get useFourDigitPin => 'Використати PIN-код із 4 цифр';

  @override
  String get useSixDigitPin => 'Використати PIN-код із 6 цифр';

  @override
  String get enterPin => 'Введіть PIN-код';

  @override
  String get enterCurrentPin => 'Введіть поточний PIN-код';

  @override
  String get wrongPin => 'Неправильний PIN-код';

  @override
  String get pinMismatch => 'PIN-коди не збігаються. Почніть спочатку.';

  @override
  String get pinTooEasy => 'Цей PIN-код надто легко вгадати. Виберіть інший.';

  @override
  String get pinErase => 'Стерти цифру';

  @override
  String get forgotPin => 'Забули PIN-код?';

  @override
  String get forgotPinExplain =>
      'Буде виконано вихід з акаунта. Увійдіть знову й задайте новий PIN-код. Дані на цьому пристрої збережуться.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунди',
      many: '$seconds секунд',
      few: '$seconds секунди',
      one: '$seconds секунду',
    );
    return 'Забагато неправильних спроб. Повторіть через $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Введено цифр: $count з $total';
  }

  @override
  String get debtBook => 'Книга боргів';

  @override
  String get addDebt => 'Додати борг';

  @override
  String get debtOwedToMe => 'Винні мені';

  @override
  String get debtIOwe => 'Мої борги';

  @override
  String get debtSettled => 'Погашено';

  @override
  String get debtTheyOweMe => 'Ще винні мені';

  @override
  String get debtIOweThem => 'Залишилося повернути';

  @override
  String get debtCollect => 'Записати повернення мені';

  @override
  String get debtRepay => 'Записати погашення';

  @override
  String get debtSetReminder => 'Нагадати';

  @override
  String get debtPerson => 'Боржник/кредитор';

  @override
  String get debtPersonHint => 'Введіть ім’я';

  @override
  String debtSamePerson(String name) {
    return 'Використати ім’я з книги боргів: $name';
  }

  @override
  String get debtRename => 'Перейменувати або об’єднати';

  @override
  String debtMergeWith(String target) {
    return 'Об’єднати з: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Перейменувати $source на $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Усі позики й повернення з ім’ям $source отримають нове ім’я.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Усі позики й повернення з ім’ям $source перейдуть до імені $target. Об’єднуйте, лише якщо це та сама людина: скасувати це не можна.';
  }

  @override
  String get debtDueDate => 'Термін повернення';

  @override
  String get debtNoDueDate => 'Без терміну';

  @override
  String get debtClearDueDate => 'Прибрати термін';

  @override
  String get debtDueToday => 'Термін сьогодні';

  @override
  String get debtUnnamed => 'Без імені';

  @override
  String get debtUnnamedHint =>
      'Додайте ім’я, щоб борг потрапив до книги боргів';

  @override
  String get debtNotCountedYet => 'попереду, ще не враховано';

  @override
  String get debtPersonEmpty => 'Тут більше нічого немає.';

  @override
  String get debtBookEmpty =>
      'Боргів ще немає. Записуйте, скільки дали або взяли в борг і в кого, а застосунок порахує залишок.';

  @override
  String get debtBookExplain =>
      'Залишки рахуються за операціями типу «Борг», де вказано ім’я. Коли частину повернуто, запишіть повернення або погашення з тим самим ім’ям. Відсотки записуйте окремо як дохід або витрату.';

  @override
  String debtDueOn(String date) {
    return 'Термін $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'прострочено $days дня',
      many: 'прострочено $days днів',
      few: 'прострочено $days дні',
      one: 'прострочено $days день',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count боргу без імені',
      many: '$count боргів без імені',
      few: '$count борги без імені',
      one: '$count борг без імені',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Отримати борг, $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Повернути борг, $name: $amount';
  }

  @override
  String get quickEntry => 'Швидке введення';

  @override
  String get quickEntryHint => 'наприклад: кава 65';

  @override
  String get quickEntryExamples =>
      'Введіть рядок із сумою, і застосунок підбере категорію:\n• обід 180 вчора\n• бензин 1500 у понеділок\n• позичив Іван 500';

  @override
  String get quickEntryNoAmount => 'Суми ще немає';

  @override
  String get quickEntryEditMore => 'Змінити докладніше';

  @override
  String get quickEntryDate => 'Дата';

  @override
  String get importFile => 'Імпорт із CSV/Excel';

  @override
  String get importIntro =>
      'Перенесіть операції з іншого застосунку або таблиці.';

  @override
  String get importHelp =>
      'Файл .xlsx або .csv зі стовпцями дати й суми. Стовпці категорії, гаманця та нотатки теж використовуються, якщо є.\n\nПеред імпортом ви все перевірите, а одразу після нього зможете скасувати.';

  @override
  String get importChooseFile => 'Вибрати файл';

  @override
  String get importOtherFile => 'Вибрати інший файл';

  @override
  String get importNeedWallet =>
      'Перед імпортом створіть хоча б один гаманець.';

  @override
  String get importColumns => 'Стовпці у файлі';

  @override
  String get importColumnsMissing => 'Укажіть, у яких стовпцях дата й сума.';

  @override
  String get importColumnNone => 'Немає';

  @override
  String get importFieldDate => 'Дата';

  @override
  String get importFieldAmount => 'Сума';

  @override
  String get importFieldMoneyIn => 'Надходження';

  @override
  String get importFieldMoneyOut => 'Списання';

  @override
  String get importFieldType => 'Тип (дохід/витрата)';

  @override
  String get importFieldCategory => 'Категорія';

  @override
  String get importFieldWallet => 'Гаманець';

  @override
  String get importFieldCurrency => 'Валюта';

  @override
  String get importFieldNote => 'Нотатка';

  @override
  String get importFieldPerson => 'Боржник/кредитор';

  @override
  String get importFieldDueDate => 'Термін повернення';

  @override
  String get importWallets => 'Імпортувати в гаманець';

  @override
  String get importWalletUnnamed => 'Усі операції';

  @override
  String get importCategories => 'Категорії, яких ще немає в застосунку';

  @override
  String get importCategoryUnnamed => 'Категорію не вказано';

  @override
  String get importSimilarNames => 'Схожі імена';

  @override
  String get importSimilarNamesHelp =>
      'Увімкніть, якщо це та сама людина, щоб книга боргів не розділила її на двох.';

  @override
  String importRecordAs(String name, String target) {
    return 'Записати $name як $target';
  }

  @override
  String get importKeepBalance => 'Зберегти баланси гаманців';

  @override
  String get importKeepBalanceHelp =>
      'Увімкніть, якщо баланси вже правильні: застосунок додасть одне коригування перед першою операцією. Вимкніть для нового порожнього гаманця.';

  @override
  String get importBalanceAfter => 'Баланс після імпорту';

  @override
  String get importSample => 'Попередній перегляд';

  @override
  String get importNothing => 'Нових операцій для імпорту немає.';

  @override
  String get importTransfersNote =>
      'Перекази зберігаються як коригування балансу, а не як дохід чи витрата.';

  @override
  String get importUndo => 'Скасувати';

  @override
  String get importUndone => 'Скасовано. Створені категорії збережено.';

  @override
  String get importFinish => 'Готово';

  @override
  String get importNoGroup =>
      'Групи категорій ще не завантажено. Підключіться до інтернету та спробуйте ще раз.';

  @override
  String importCategoryNew(String name) {
    return 'Створити «$name»';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операція',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рядка',
      many: '$count рядків',
      few: '$count рядки',
      one: '$count рядок',
    );
    return 'Не вдалося імпортувати $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Рядок $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операцію',
    );
    return 'Пропущено $_temp0: уже є у вашому обліку.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операцію',
    );
    return 'Імпортувати $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операцію',
    );
    return 'Імпортовано $_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операція',
    );
    return '$_temp0, $from – $to';
  }

  @override
  String get events => 'Події';

  @override
  String get eventAdd => 'Додати подію';

  @override
  String get eventNew => 'Нова подія';

  @override
  String get eventEdit => 'Змінити подію';

  @override
  String get eventEmpty => 'Подій ще немає';

  @override
  String get eventExplanation =>
      'Об’єднайте доходи й витрати з однієї нагоди, як-от поїздка чи весілля, і дізнайтеся, у скільки вона обійшлася.';

  @override
  String get eventRunning => 'Триває';

  @override
  String get eventFinished => 'Завершено';

  @override
  String get eventLoadFailed => 'Не вдалося завантажити події';

  @override
  String get eventName => 'Назва події';

  @override
  String get eventNameHint => 'Наприклад: Поїздка до Дананга';

  @override
  String get eventStart => 'Дата початку';

  @override
  String get eventEnd => 'Дата завершення';

  @override
  String get eventNoEnd => 'Не вказано';

  @override
  String get eventWallet => 'Гаманець';

  @override
  String get eventAllWallets => 'Усі мої гаманці';

  @override
  String get eventEndBeforeStart =>
      'Дата завершення не може бути раніше за дату початку.';

  @override
  String eventFromDate(String date) {
    return 'Від: $date';
  }

  @override
  String get eventSpent => 'Витрачено';

  @override
  String get eventReceived => 'Отримано';

  @override
  String get eventNothingYet => 'Немає операцій';

  @override
  String get eventNoTransactions =>
      'Операцій ще немає. Виберіть цю подію в розділі «Додатково», коли додаєте операцію, або ввімкніть режим подорожі, щоб вона вибиралася сама.';

  @override
  String get eventNone => 'Без події';

  @override
  String get eventChoose => 'Виберіть подію';

  @override
  String get eventDeleteTitle => 'Видалити подію';

  @override
  String eventDeleteMessage(String name) {
    return 'Видалити «$name»? Її операції залишаться в обліку.';
  }

  @override
  String get travelMode => 'Режим подорожі';

  @override
  String get travelModeHelp =>
      'Нові операції автоматично потрапляють до цієї події. Режим вимкнеться, коли подія закінчиться.';

  @override
  String get travelModeOn => 'Увімк.';

  @override
  String get moreDetails => 'Додатково';

  @override
  String get excludeFromReport => 'Не враховувати у звітах';

  @override
  String get excludeFromReportHelp =>
      'Змінює баланс гаманця, але не входить до доходів, витрат, бюджетів і звітів.';

  @override
  String get excludedIncomeRow => 'Доходи поза звітами';

  @override
  String get excludedExpenseRow => 'Витрати поза звітами';

  @override
  String get transferFee => 'Комісія за переказ';

  @override
  String get transferFeeAdd => 'Додати комісію';

  @override
  String get transferFeeHelp =>
      'Комісія записується окремою витратою у вихідному гаманці.';

  @override
  String get transferFeeCategory => 'Категорія комісії';

  @override
  String get transferFeeNote => 'Комісія за переказ';

  @override
  String suggestedCategory(String name) {
    return 'Пропозиція: $name';
  }

  @override
  String get walletTypeCredit => 'Кредитна картка';

  @override
  String get walletTypeCreditSubtitle =>
      'Стежте за лімітом, боргом і терміном оплати';

  @override
  String get creditLimit => 'Кредитний ліміт';

  @override
  String get creditOwed => 'Заборгованість';

  @override
  String get creditOwedAtStart => 'Початкова заборгованість';

  @override
  String get creditOwedHelp =>
      'Введіть суму з останньої виписки. Кожна витрата за карткою збільшує борг, переказ грошей на картку погашає його.';

  @override
  String get creditAvailable => 'Доступний кредит';

  @override
  String get statementDay => 'День виписки';

  @override
  String get paymentDueDay => 'День оплати';

  @override
  String dayOfEveryMonth(int day) {
    return '$day-е число кожного місяця';
  }

  @override
  String get dayOfMonthNote =>
      'Якщо в місяці немає такого числа, береться останній день місяця.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'через $days дня',
      many: 'через $days днів',
      few: 'через $days дні',
      one: 'через $days день',
      zero: 'сьогодні',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'термін через $days дня',
      many: 'термін через $days днів',
      few: 'термін через $days дні',
      one: 'термін через $days день',
      zero: 'термін сьогодні',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Ви винні $amount';
  }

  @override
  String get nextDueDate => 'Наступний термін оплати';

  @override
  String get payCredit => 'Погасити борг за карткою';

  @override
  String get archived => 'В архіві';

  @override
  String get archiveWallet => 'Архівувати гаманець';

  @override
  String get unarchiveWallet => 'Повернути гаманець з архіву';

  @override
  String archiveWalletTitle(String name) {
    return 'Архівувати гаманець $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Гаманець зникне зі списків вибору й перестане враховуватися в загальному балансі. Його минулі операції залишаться в обліку та звітах.\n\nРегулярні операції цього гаманця вимкнуться. Якщо повернете гаманець, їх треба буде ввімкнути самостійно.';

  @override
  String get archivedWalletNote =>
      'Цей гаманець в архіві, додавати до нього операції не можна.';

  @override
  String get walletEditHint =>
      'Перетягуйте за значок ліворуч, щоб змінити порядок. Вимкніть перемикач, щоб гаманець не входив до загальної суми.';

  @override
  String get walletCategories => 'Категорії гаманця';

  @override
  String get walletCategoriesAll => 'Використовуються всі категорії';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count категорії',
      many: '$count категорій',
      few: '$count категорії',
      one: '$count категорію',
    );
    return 'Вимкнено $_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Вимкнені категорії не показуються під час додавання операції до цього гаманця. Минулі операції та звіти не змінюються.';

  @override
  String get turnAllOn => 'Увімкнути всі';

  @override
  String get turnAllOff => 'Вимкнути всі';

  @override
  String get categoryWallets => 'Де використовується';

  @override
  String get categoryWalletsHelp =>
      'Вимкніть категорію для гаманця, і вона не показуватиметься під час додавання операцій до нього. Минулі операції та звіти не змінюються.';

  @override
  String get mergeCategory => 'Об’єднати з іншою';

  @override
  String get mergeAction => 'Об’єднати';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Об’єднати $source з $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операції перейде',
      many: '$count операцій перейдуть',
      few: '$count операції перейдуть',
      one: '$count операція перейде',
    );
    return '$_temp0 до $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count підкатегорії перейде',
      many: '$count підкатегорій перейдуть',
      few: '$count підкатегорії перейдуть',
      one: '$count підкатегорія перейде',
    );
    return '$_temp0 до $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бюджету перейде',
      many: '$count бюджетів перейдуть',
      few: '$count бюджети перейдуть',
      one: '$count бюджет перейде',
    );
    return '$_temp0 до $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бюджету',
      many: '$count бюджетів',
      few: '$count бюджети',
      one: '$count бюджет',
    );
    return 'Буде видалено $_temp0, бо $target уже має бюджет на цей період.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Категорію $source буде видалено. Це не можна скасувати.';
  }

  @override
  String get noMergeTarget =>
      'Немає категорії того самого типу для об’єднання.';

  @override
  String get sortCategories => 'Сортування';

  @override
  String get sortByName => 'За назвою';

  @override
  String get sortByFrequency => 'Часто вживані';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString операції',
      many: '$countString операцій',
      few: '$countString операції',
      one: '$countString операція',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Баланс на кінець дня';

  @override
  String get viewMode => 'Вигляд';

  @override
  String get viewByTransaction => 'За операціями';

  @override
  String get viewByCategory => 'За категоріями';

  @override
  String get viewCalendar => 'Календар';

  @override
  String get calendarTitle => 'Календар операцій';

  @override
  String get calendarDayEmpty => 'Цього дня операцій немає.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'У клітинках показано лише $currency. Торкніться дня, щоб побачити всі операції.';
  }

  @override
  String get advancedSearch => 'Розширений пошук';

  @override
  String get searchResults => 'Результати пошуку';

  @override
  String get searchResetFilters => 'Скинути';

  @override
  String get allCategoriesOption => 'Усі категорії';

  @override
  String get amountFrom => 'Сума від';

  @override
  String get amountTo => 'Сума до';

  @override
  String get anyDate => 'Будь-яка';

  @override
  String get amountRangeInvalid =>
      'Мінімальна сума не має перевищувати максимальну.';

  @override
  String get searchNothingFound =>
      'Нічого не знайдено. Спробуйте прибрати частину умов.';

  @override
  String get searchTotalsNote =>
      'Надходження та списання не включають перекази, коригування балансу й операції поза звітами.';

  @override
  String get duplicateTitle => 'Дублювати операцію';

  @override
  String get duplicateNotCopied => 'Фото й термін повернення не копіюються.';

  @override
  String get duplicateEditFirst => 'Змінити перед збереженням';

  @override
  String get duplicateDone => 'Операцію продубльовано';

  @override
  String duplicateDoneOn(String date) {
    return 'Дата нової операції: $date.';
  }

  @override
  String get viewAction => 'Відкрити';

  @override
  String get previousDay => 'Попередній день';

  @override
  String get nextDay => 'Наступний день';

  @override
  String get photos => 'Фото';

  @override
  String photosHelp(int max) {
    return 'Чеки, рахунки... до $max фото.';
  }

  @override
  String get addPhoto => 'Додати фото';

  @override
  String get removePhoto => 'Прибрати фото';

  @override
  String get takePhoto => 'Зробити фото';

  @override
  String get chooseFromLibrary => 'Вибрати з галереї';

  @override
  String get photoOpenFailed =>
      'Не вдалося відкрити камеру або галерею. Перевірте дозволи застосунку в налаштуваннях пристрою.';

  @override
  String photoUnsupported(int size) {
    return 'Це фото не підходить. Виберіть JPG, PNG або WebP до $size МБ.';
  }

  @override
  String get photoLoadFailed => 'Фото не завантажено';

  @override
  String photoCounter(int index, int total) {
    return 'Фото $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Що входить до бюджету';

  @override
  String get budgetScopeTotalHelp => 'Усі витрати за період';

  @override
  String get budgetScopeCategoriesHelp =>
      'Одна або кілька категорій зі спільним лімітом';

  @override
  String get remainingCategories => 'Решта категорій';

  @override
  String get budgetScopeRemainingHelp =>
      'Витрати в категоріях без власного бюджету на той самий період';

  @override
  String doneWithCount(int count) {
    return 'Готово ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Входить до «$parent»';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Бюджет «$name» на $range уже є. Змініть його або виберіть інші категорії чи період.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names і ще $count';
  }

  @override
  String get finishedBudgets => 'Завершені бюджети';

  @override
  String get noFinishedBudgets =>
      'Завершених бюджетів ще немає. Вони з’являються тут, коли закінчується їхній період.';

  @override
  String get firstDayOfMonthLabel => 'Перший день місяця';

  @override
  String get firstDayOfMonthHelp =>
      'Укажіть день зарплати, і «цей місяць» триватиме від цього дня до дня перед ним наступного місяця. Діє для огляду, операцій, звітів і нових бюджетів на цьому пристрої. В наявних бюджетів період не змінюється.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Середнє за попередні $count місяця',
      many: 'Середнє за попередні $count місяців',
      few: 'Середнє за попередні $count місяці',
      one: 'Середнє за попередній $count місяць',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Попередній місяць';

  @override
  String get byMemberTitle => 'За учасниками';

  @override
  String get byMemberMe => 'Ви';

  @override
  String get bills => 'Рахунки';

  @override
  String get billAdd => 'Додати рахунок';

  @override
  String get billEdit => 'Змінити рахунок';

  @override
  String get billEmpty => 'Рахунків ще немає';

  @override
  String get billExplanation =>
      'Електроенергія, вода, інтернет, навчання... Ви отримаєте нагадування, коли настане термін, а запис з’явиться лише після натискання «Оплатити».';

  @override
  String get billOverdue => 'Прострочено';

  @override
  String get billDueSoon => 'Термін у найближчі 7 днів';

  @override
  String get billLater => 'Майбутні';

  @override
  String get billFinished => 'Завершені';

  @override
  String get billPay => 'Оплатити';

  @override
  String get billSkip => 'Пропустити період';

  @override
  String billSkipTitle(String date) {
    return 'Пропустити період $date?';
  }

  @override
  String get billSkipMessage =>
      'Рахунок перейде на наступний період, витрата не запишеться.';

  @override
  String get billFinish => 'Завершити рахунок';

  @override
  String get billResume => 'Відновити рахунок';

  @override
  String get billDeleteTitle => 'Видалити рахунок?';

  @override
  String billDeleteMessage(String name) {
    return 'Видалити «$name»? Уже записані платежі залишаться в операціях.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Термін $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days днів',
      few: '$days дні',
      one: '$days день',
    );
    return 'прострочено на $_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Останній закритий період: $date';
  }

  @override
  String get billFirstDue => 'Перший термін оплати';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рахунку',
      many: '$count рахунків',
      few: '$count рахунки',
      one: '$count рахунок',
    );
    return '$_temp0 до сплати';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, нагадує оплатити $amount ($category) з гаманця $wallet. Суму можна змінювати під час кожної оплати.';
  }

  @override
  String billActionFailed(String message) {
    return 'Не вийшло: $message';
  }

  @override
  String get exportFile => 'Експорт у CSV/Excel';

  @override
  String get exportTitle => 'Експорт операцій';

  @override
  String get exportRange => 'Діапазон дат';

  @override
  String get exportAllTime => 'За весь час';

  @override
  String get exportLastMonth => 'Минулий місяць';

  @override
  String get exportThisYear => 'Цей рік';

  @override
  String get exportCustomRange => 'Інший';

  @override
  String get exportType => 'Тип операції';

  @override
  String get exportAllTypes => 'Усі';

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
      other: '$count операції',
      many: '$count операцій',
      few: '$count операції',
      one: '$count операцію',
    );
    return 'Буде експортовано $_temp0.';
  }

  @override
  String get exportNothing => 'Немає операцій, що відповідають вибору.';

  @override
  String get exportTypeNote =>
      'Перекази й коригування балансу включаються лише за вибору «Усі».';

  @override
  String get exportOfflineNote =>
      'Немає інтернету, тому у файлі будуть лише дані з цього пристрою.';

  @override
  String get exportAction => 'Експортувати';

  @override
  String exportFailed(String message) {
    return 'Не вдалося експортувати: $message';
  }

  @override
  String get widgetAdd => 'Додати операцію';

  @override
  String get agree => 'Приймаю';

  @override
  String get send => 'Надіслати';

  @override
  String get skip => 'Пропустити';

  @override
  String get viewPlans => 'Переглянути тарифи';

  @override
  String get aiUnavailable =>
      'Функція недоступна. Перевірте з’єднання та спробуйте пізніше.';

  @override
  String get aiNeedsPremium =>
      'Для сканування чеків і ШІ-помічника потрібен тариф Premium.';

  @override
  String get aiConsentTitle => 'Надсилання даних ШІ-сервісу';

  @override
  String get aiConsentBody =>
      'Для цієї функції застосунок надсилає фото чеків, які ви скануєте, ваші запитання та пов’язані дані з вашого обліку (суми, категорії, нотатки, назви гаманців, імена боржників і кредиторів) ШІ-сервісу Claude компанії Anthropic у США.\n\nСервер застосунку не зберігає розмову. Anthropic може зберігати дані до 30 днів.\n\nВимкнути це можна будь-коли в налаштуваннях.';

  @override
  String get aiConsentSetting => 'Надсилати дані ШІ';

  @override
  String get aiConsentOn => 'Дозволено';

  @override
  String get aiConsentOff => 'Не дозволено';

  @override
  String get aiConsentRevoke =>
      'Сканування чеків і помічник не працюватимуть, доки ви знову не дасте згоду.';

  @override
  String get turnOff => 'Вимкнути';

  @override
  String get scanReceipt => 'Сканувати чек';

  @override
  String get readingReceipt => 'Читаємо чек...';

  @override
  String get receiptNoAmount =>
      'Не вдалося розібрати суму на чеку. Введіть її самостійно.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Чек у $currency, а гаманця в $currency у вас немає. Початкову суму вказано в нотатці, введіть перераховану.';
  }

  @override
  String get assistant => 'ШІ-помічник';

  @override
  String get assistantIntro =>
      'Запитуйте про свої витрати звичайними словами. Помічник лише читає ваш облік і нічого не додає й не змінює.';

  @override
  String get assistantSampleTop => 'На що я найбільше витрачаю цього місяця?';

  @override
  String get assistantSampleCompare =>
      'На що я витрачаю більше, ніж минулого місяця?';

  @override
  String get assistantSampleBudget => 'Які бюджети закінчуються?';

  @override
  String get assistantHint => 'Введіть запитання';

  @override
  String get assistantThinking => 'Переглядаємо ваш облік...';

  @override
  String get assistantDisclaimer =>
      'ШІ може помилятися. Перевіряйте важливі цифри.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сьогодні залишилося $count запитання',
      many: 'Сьогодні залишилося $count запитань',
      few: 'Сьогодні залишилося $count запитання',
      one: 'Сьогодні залишилося $count запитання',
    );
    return '$_temp0.';
  }

  @override
  String get bankInbox => 'Банківські операції';

  @override
  String bankItemsWaiting(int count) {
    return 'Банківських операцій на перевірку: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Перевіряти нічого. Коли банк повідомить про надходження або списання, воно з’явиться тут для підтвердження.';

  @override
  String get bankRecord => 'Записати';

  @override
  String get bankMaybeRecorded => 'В обліку вже є така сама сума за цей день.';

  @override
  String get bankNeedsVndWallet => 'Потрібен ще не підключений гаманець у VND.';

  @override
  String get bankReadTitle => 'Читати сповіщення банків';

  @override
  String get bankReadSubtitle => 'Обробляється на цьому пристрої';

  @override
  String get bankReadDisclosure =>
      'Застосунок читатиме сповіщення банків та електронних гаманців, щоб знаходити надходження й списання, навіть коли його закрито.\n\nСповіщення залишаються на цьому пристрої та ніколи не надсилаються на сервер. Застосунок не зберігає сповіщення з кодами підтвердження й пропускає інші застосунки.\n\nНа наступному екрані ввімкніть цей застосунок у списку Android.';

  @override
  String get bankReadOffTitle => 'Не читати сповіщення';

  @override
  String get bankReadOffBody =>
      'Незаписані операції зі сповіщень буде видалено. Записані залишаться.';

  @override
  String get bankLinks => 'Підключені банки';

  @override
  String get bankLinksSubtitle => 'Отримувати операції через SePay';

  @override
  String get bankLinkIntro =>
      'SePay — сервіс, який відстежує зміни балансу. Ви створюєте там акаунт і підключаєте свій банк. Застосунок ніколи не запитує й не бачить пароль від банку.';

  @override
  String get bankLinkAdd => 'Підключити гаманець';

  @override
  String get bankLinkPickWallet => 'Гаманець для банківського рахунку';

  @override
  String get bankLinkWaiting => 'Операції ще не надходили';

  @override
  String bankLinkLast(String date) {
    return 'Останнє отримання: $date';
  }

  @override
  String get bankLinkNewKey => 'Новий ключ';

  @override
  String get bankLinkNewKeyConfirm =>
      'Старий ключ перестане працювати. Вставте новий ключ у SePay, щоб і далі отримувати операції.';

  @override
  String get bankLinkRemove => 'Відключити';

  @override
  String get bankLinkRemoveConfirm =>
      'Незаписані операції для цього гаманця буде видалено. Записані залишаться.';

  @override
  String get bankLinkStep1 =>
      'Створіть акаунт на sepay.vn і додайте свій банківський рахунок.';

  @override
  String get bankLinkStep2 =>
      'Відкрийте WebHooks, додайте вебхук і виберіть надходження та списання.';

  @override
  String get bankLinkStep3 => 'Вставте адресу нижче як URL для виклику.';

  @override
  String get bankLinkStep4 =>
      'Виберіть автентифікацію API Key і вставте ключ нижче.';

  @override
  String get bankLinkUrl => 'Адреса вебхука';

  @override
  String get bankLinkKey => 'Ключ';

  @override
  String get bankLinkKeyOnce =>
      'Ключ показується лише один раз. Будь-хто, хто його має, може надсилати фальшиві операції до вашого списку, тому зберігайте його в таємниці.';

  @override
  String get bankNeedsWallet => 'Щоб записати це, потрібен гаманець у VND.';

  @override
  String get errorUnexpected => 'Щось пішло не так. Спробуйте ще раз.';

  @override
  String get errorTimeout =>
      'Сервер надто довго не відповідає. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get errorOffline =>
      'Не вдається зв’язатися із сервером. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get errorCancelled => 'Запит скасовано.';

  @override
  String get errorInsecure => 'З’єднання із сервером не захищене.';

  @override
  String get errorDeviceLimit => 'Ви досягли ліміту пристроїв за тарифом.';

  @override
  String get errorBadRequest => 'Деякі дані неправильні.';

  @override
  String get errorSessionExpired => 'Сеанс закінчився. Увійдіть знову.';

  @override
  String get errorForbidden => 'У вас немає прав на цю дію.';

  @override
  String get errorNotFound => 'Нічого не знайдено.';

  @override
  String get errorConflict => 'Таке вже є.';

  @override
  String get errorServer => 'На сервері несправність. Спробуйте пізніше.';

  @override
  String get typeDebt => 'Позика';

  @override
  String get typeTransferOut => 'Переказ надіслано';

  @override
  String get typeTransferIn => 'Переказ отримано';

  @override
  String get transferInTitle => 'Отримано переказ';

  @override
  String transferTo(String wallet) {
    return 'Кому: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Від: $wallet';
  }

  @override
  String get periodFuture => 'Майбутні';

  @override
  String get periodThisQuarter => 'Цей квартал';

  @override
  String get periodLastQuarter => 'Минулий квартал';

  @override
  String get periodLastYear => 'Минулий рік';

  @override
  String get modeDay => 'За днями';

  @override
  String get modeWeek => 'За тижнями';

  @override
  String get modeMonth => 'За місяцями';

  @override
  String get modeQuarter => 'За кварталами';

  @override
  String get modeYear => 'За роками';

  @override
  String get modeCustom => 'Власний період';

  @override
  String get periodAll => 'За весь час';

  @override
  String get freqDaily => 'Щодня';

  @override
  String get freqWeekly => 'Щотижня';

  @override
  String get freqBiweekly => 'Раз на два тижні';

  @override
  String get freqMonthly => 'Щомісяця';

  @override
  String get freqQuarterly => 'Щокварталу';

  @override
  String get freqYearly => 'Щороку';

  @override
  String get reminderTypeGoal => 'Ціль';

  @override
  String get unknownDevice => 'Пристрій без назви';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня тому',
      many: '$count днів тому',
      few: '$count дні тому',
      one: '$count день тому',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count місяця тому',
      many: '$count місяців тому',
      few: '$count місяці тому',
      one: '$count місяць тому',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Банківський рахунок';

  @override
  String get walletTypeSavingsLabel => 'Заощадження';

  @override
  String get allWalletsScope => 'Усі гаманці';

  @override
  String get transactionsLoadFailed => 'Не вдалося завантажити операції';

  @override
  String get notificationChannel => 'Сповіщення';

  @override
  String get notificationsTitle => 'Сповіщення';

  @override
  String get noNotificationsYet => 'Сповіщень поки немає';

  @override
  String get notificationsExplanation =>
      'Тут з’являтимуться нагадування, рахунки, бюджети та зміни у спільних гаманцях.';

  @override
  String get couldNotLoadNotifications => 'Не вдалося завантажити сповіщення';

  @override
  String get unreadLabel => 'Не прочитано';

  @override
  String get csvType => 'Тип';

  @override
  String get csvCurrency => 'Валюта';

  @override
  String get importBadDate => 'Не вдалося прочитати дату';

  @override
  String get importBadAmount => 'Не вдалося прочитати суму';

  @override
  String get importZeroAmount => 'Сума дорівнює 0';

  @override
  String get importAmountTooLarge => 'Сума завелика';

  @override
  String get importEmptyFile => 'Файл порожній.';

  @override
  String get importFileTooLarge =>
      'Файл завеликий (щонайбільше 10 МБ). Розділіть його на кілька файлів.';

  @override
  String get importNoData => 'У файлі немає даних.';

  @override
  String get importBadEncoding =>
      'Не вдалося прочитати текст у файлі. Збережіть його знову як .xlsx або «CSV UTF-8».';

  @override
  String get importOldExcel =>
      'Старі файли Excel (.xls) і файли з паролем не підтримуються. Відкрийте файл в Excel і збережіть як .xlsx або .csv.';

  @override
  String get importBadExcel =>
      'Не вдалося прочитати файл Excel. Відкрийте його в Excel і збережіть знову.';

  @override
  String get importExcelTooLarge =>
      'Файл Excel завеликий. Розділіть його на кілька файлів.';

  @override
  String get importExcelNoData => 'У файлі Excel немає даних.';

  @override
  String importColumn(int number) {
    return 'Стовпець $number';
  }

  @override
  String get uncategorized => 'Без категорії';

  @override
  String get importBalanceNote => 'Коригування балансу для імпортованого файлу';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from не можна імпортувати в гаманець у $to';
  }

  @override
  String get categoryInUse =>
      'Категорія використовується, тому видалити її не можна. Можна її приховати.';

  @override
  String get categoryPendingSync =>
      'Деякі операції цієї категорії ще не надіслано. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get googleNotConfigured =>
      'Вхід через Google у вебверсії не налаштовано.';

  @override
  String get googleNoToken =>
      'Google не підтвердив вашу особу. Спробуйте ще раз.';

  @override
  String get reminderNotFound => 'Нагадування не знайдено.';

  @override
  String get recurringNeedsWallet =>
      'Виберіть гаманець для регулярної операції.';

  @override
  String get recurringNotFound => 'Регулярну операцію не знайдено.';

  @override
  String get walletNotFound => 'Цього гаманця немає на пристрої.';

  @override
  String get budgetNotFound => 'Цього бюджету немає на пристрої.';

  @override
  String get perkWallets => 'Гаманці';

  @override
  String get perkDevices => 'Пристрої';

  @override
  String get perkCategories => 'Власні категорії витрат';

  @override
  String get perkAi => 'Сканування чеків і ШІ-помічник';

  @override
  String get upgradeToPremium => 'Перейти на Premium';

  @override
  String get premiumPlan => 'Тариф Premium';

  @override
  String get purchaseFailed =>
      'Не вдалося завершити покупку. Якщо кошти не списано, спробуйте ще раз.';

  @override
  String get purchasePending =>
      'Google Play очікує на оплату. Тариф увімкнеться, щойно вона пройде.';

  @override
  String get purchaseNotConfirmed =>
      'Немає зв’язку із сервером. Якщо ви вже заплатили, тариф увімкнеться, коли з’явиться інтернет.';

  @override
  String get noPurchaseToRestore =>
      'Для цього облікового запису Google не знайдено придбаних тарифів.';

  @override
  String get subscribePlan => 'Підписатися';

  @override
  String pricePerMonth(String price) {
    return '$price на місяць';
  }

  @override
  String pricePerYear(String price) {
    return '$price на рік';
  }

  @override
  String get planAutoRenews =>
      'Тариф автоматично поновлюється через Google Play, доки ви його не скасуєте. Скасувати можна будь-коли в Google Play.';

  @override
  String get restorePurchase => 'Відновити покупку';

  @override
  String get manageInGooglePlay => 'Керувати тарифом у Google Play';

  @override
  String get changePlan => 'Змінити тариф';

  @override
  String get changePlanNote =>
      'Google Play одразу стягне оплату за новий тариф і додасть до нього час, що залишився на поточному. Поточний тариф більше не поновлюватиметься.';

  @override
  String get planOnOtherGoogleAccount =>
      'Поточний тариф не належить до цього облікового запису Google. Перейдіть до облікового запису Google, з якого його придбано, і спробуйте ще раз.';

  @override
  String get deleteAccountKeepsPlan =>
      'Видалення облікового запису не скасовує тариф у Google Play. Спершу скасуйте його там, щоб кошти більше не списувалися.';
}
