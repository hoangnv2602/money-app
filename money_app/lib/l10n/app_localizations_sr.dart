// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Добро дошли назад';

  @override
  String get loginCreateAccount => 'Направите нови налог';

  @override
  String get loginSubtitleLogin =>
      'Пријавите се да бисте управљали финансијама';

  @override
  String get loginSubtitleRegister => 'Региструјте се за почетак';

  @override
  String get fullName => 'Име и презиме';

  @override
  String get pleaseEnterFullName => 'Унесите име и презиме';

  @override
  String get email => 'Имејл';

  @override
  String get pleaseEnterEmail => 'Унесите имејл';

  @override
  String get pleaseEnterValidEmail => 'Унесите исправан имејл';

  @override
  String get password => 'Лозинка';

  @override
  String get pleaseEnterPassword => 'Унесите лозинку';

  @override
  String get passwordTooShort => 'Лозинка мора имати најмање 6 знакова';

  @override
  String get login => 'Пријави се';

  @override
  String get createAccount => 'Направи налог';

  @override
  String get or => 'Или';

  @override
  String get continueWithGoogle => 'Настави преко Google-а';

  @override
  String get noAccountYetRegister => 'Немате налог? Региструјте се';

  @override
  String get alreadyHaveAccountLogin => 'Већ имате налог? Пријавите се';

  @override
  String get language => 'Језик';

  @override
  String get chooseLanguage => 'Изаберите језик';

  @override
  String get chooseWallet => 'Изаберите новчаник';

  @override
  String get noWalletsYetCreateOne =>
      'Још нема новчаника. Прво направите један!';

  @override
  String get note => 'Белешка';

  @override
  String get enterNote => 'Унесите белешку';

  @override
  String get chooseCategory => 'Изаберите категорију';

  @override
  String get tabExpense => 'Расход';

  @override
  String get tabIncome => 'Приход';

  @override
  String get tabDebt => 'Дуг';

  @override
  String get otherGroup => 'Остало';

  @override
  String get noCategoriesForThisType => 'Још нема категорија за ову врсту';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Ниједна категорија не одговара упиту „$keyword“';
  }

  @override
  String get search => 'Претражи';

  @override
  String get account => 'Налог';

  @override
  String get reload => 'Учитај поново';

  @override
  String get manageAccount => 'Управљај налогом';

  @override
  String get savingsGoals => 'Циљеви штедње';

  @override
  String get reminders => 'Подсетници';

  @override
  String get loggedInDevices => 'Пријављени уређаји';

  @override
  String get changePassword => 'Промени лозинку';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светла';

  @override
  String get support => 'Подршка';

  @override
  String get aboutUs => 'О апликацији';

  @override
  String get logout => 'Одјави се';

  @override
  String appVersion(String version) {
    return 'Верзија $version';
  }

  @override
  String get defaultUserName => 'Корисник';

  @override
  String get freeAccountUpgrade => 'Бесплатан налог';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · до $until';
  }

  @override
  String get myWallets => 'Моји новчаници';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count новчаника',
      few: '$count новчаника',
      one: '$count новчаник',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Подаци о налогу';

  @override
  String fullNameValue(String name) {
    return 'Име и презиме: $name';
  }

  @override
  String emailValue(String email) {
    return 'Имејл: $email';
  }

  @override
  String get close => 'Затвори';

  @override
  String get currentPassword => 'Тренутна лозинка';

  @override
  String get newPasswordMinLength => 'Нова лозинка (најмање 6 знакова)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Након промене можете да одјавите друге пријављене уређаје.';

  @override
  String get logoutAllDevicesTitle => 'Одјавити друге уређаје?';

  @override
  String get logoutAllDevicesQuestion =>
      'Желите ли да одјавите све друге уређаје који су тренутно пријављени?';

  @override
  String get keepAllDevicesLoggedIn => 'Не, задржи их';

  @override
  String get logoutAllDevicesConfirm => 'Одјави све';

  @override
  String get cancel => 'Откажи';

  @override
  String get change => 'Промени';

  @override
  String get logoutConfirmMessage => 'Одјавити се са овог уређаја?';

  @override
  String get registerTitle => 'Региструј се';

  @override
  String get confirmPassword => 'Потврдите лозинку';

  @override
  String get pleaseConfirmPassword => 'Потврдите лозинку';

  @override
  String get passwordsDoNotMatch => 'Лозинке се не поклапају';

  @override
  String get navOverview => 'Преглед';

  @override
  String get navTransactions => 'Трансакције';

  @override
  String get navBudget => 'Буџет';

  @override
  String get navTransactionSingular => 'Трансакција';

  @override
  String get transfer => 'Пренос';

  @override
  String get recurringShort => 'Понављајуће';

  @override
  String get addNew => 'Додај ново';

  @override
  String get couldNotLoadOverview => 'Учитавање прегледа није успело';

  @override
  String get retry => 'Покушај поново';

  @override
  String get totalBalance => 'Укупно стање';

  @override
  String totalBalanceExcluding(int count) {
    return 'Укупно стање (без скривених новчаника: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'Ово је укупно стање свих ваших новчаника.';

  @override
  String viewAllCount(int count) {
    return 'Прикажи све ($count)';
  }

  @override
  String get noWalletsYet => 'Још нема новчаника';

  @override
  String get notEnoughDataThisMonth =>
      'Нема довољно података за анализу овог месеца';

  @override
  String get totalExpense => 'Укупни расходи';

  @override
  String totalSpentValue(String amount) {
    return 'Укупно потрошено: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Месец $month/$year';
  }

  @override
  String get average => 'Просек';

  @override
  String perDayValue(String amount) {
    return '$amount/дан';
  }

  @override
  String get viewDetails => 'Прикажи детаље';

  @override
  String get noPreviousMonthToCompare => 'нема претходног месеца за поређење';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% у односу на прошли месец';
  }

  @override
  String get spendingInsight => 'Увиди за овај месец';

  @override
  String get previousPeriod => 'Претходни период';

  @override
  String get nextPeriod => 'Следећи период';

  @override
  String get choosePeriod => 'Изаберите период';

  @override
  String get spendingInsightHelpText =>
      'Категорија на коју највише трошите овог месеца, просечна дневна потрошња и поређење са прошлим месецом.';

  @override
  String get reportThisMonth => 'Извештај за овај месец';

  @override
  String reportForMonth(int month, int year) {
    return 'Извештај за $month/$year';
  }

  @override
  String get viewReport => 'Прикажи извештај';

  @override
  String get totalSpentLabel => 'Укупно потрошено';

  @override
  String get totalIncome => 'Укупни приходи';

  @override
  String get reportPageTitle => 'Извештај';

  @override
  String get netIncomeLabel => 'Нето приход';

  @override
  String get viewDetailsAction => 'Прикажи детаље';

  @override
  String get netIncomeDetailTitle => 'Детаљи нето прихода';

  @override
  String get expenseDetailTitle => 'Детаљи расхода';

  @override
  String get incomeDetailTitle => 'Детаљи прихода';

  @override
  String reportExcludedNote(int count) {
    return 'Стање не обухвата новчанике изузете из укупног износа ($count). Приходи и расходи и даље обухватају све новчанике.';
  }

  @override
  String get incomeShortLabel => 'Приход';

  @override
  String get expenseShortLabel => 'Расход';

  @override
  String get reportByGroupLabel => 'Извештај по групама';

  @override
  String get viewGroupReportAction => 'Прикажи извештај по групама';

  @override
  String get debtLabel => 'Дуг';

  @override
  String get lendLabel => 'Позајмице';

  @override
  String get otherShortLabel => 'Остало';

  @override
  String get chooseWalletScopeTitle => 'Изаберите обухват';

  @override
  String get reportHelpMessage =>
      'Износи потичу из трансакција забележених на овом уређају, за период и новчанике изабране изнад. Позајмљен новац се рачуна као приход, а отплате и давање позајмица као расход, јер обоје мења стварно стање новчаника.';

  @override
  String get noDataForPeriod => 'Нема забележених трансакција у овом периоду';

  @override
  String get chooseGroupLabel => 'Изаберите групу';

  @override
  String get chooseGroupToViewReport =>
      'Изаберите групу да бисте видели њен извештај';

  @override
  String get dailyAverageLabel => 'Дневни просек';

  @override
  String get compareToThreeMonthsAvgLabel => 'Упореди са просеком за 3 месеца';

  @override
  String get showAction => 'Прикажи';

  @override
  String get hideAction => 'Сакриј';

  @override
  String get detailsTabLabel => 'Детаљи';

  @override
  String get trendTabLabel => 'Тренд';

  @override
  String get transactionListLink => 'Листа трансакција';

  @override
  String get overspent => 'Прекорачено';

  @override
  String get remainingThisMonth => 'Преостало овог месеца';

  @override
  String get noIncomeRecordedThisMonth =>
      'Нема забележених прихода овог месеца';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Потрошено $percent% прихода';
  }

  @override
  String get quickActions => 'Брзе радње';

  @override
  String get goals => 'Циљеви';

  @override
  String get proPlan => 'Pro пакет';

  @override
  String get recentTransactions => 'Недавне трансакције';

  @override
  String get viewAll => 'Прикажи све';

  @override
  String get noTransactionsYet => 'Још нема трансакција';

  @override
  String get topSpending => 'Највећа потрошња';

  @override
  String get noExpensesThisMonth => 'Нема забележених расхода овог месеца';

  @override
  String get countedTowardTotal => 'Улази у укупно';

  @override
  String get notCountedTowardTotal => 'Не улази у укупно';

  @override
  String get done => 'Готово';

  @override
  String get edit => 'Измени';

  @override
  String get grandTotal => 'Свеукупно';

  @override
  String get grandTotalHelpText =>
      'Укупно стање новчаника који улазе у збир, без новчаника које сте изузели. Новчаници у страној валути приказани су посебно јер апликација не прерачунава валуте.';

  @override
  String get addWallet => 'Додај новчаник';

  @override
  String get linkService => 'Повежи услугу';

  @override
  String deleteWalletTitle(String name) {
    return 'Обрисати „$name“?';
  }

  @override
  String get deleteWalletMessage =>
      'Све трансакције у овом новчанику бришу се заједно са њим и не могу се вратити. Преноси већ послати у друге новчанике остају тамо.';

  @override
  String get delete => 'Обриши';

  @override
  String get addWalletTitle => 'Додај новчаник';

  @override
  String get chooseWalletType => 'Изаберите врсту новчаника';

  @override
  String get walletTypeCash => 'Готовина';

  @override
  String get walletTypeCashSubtitle => 'Готовина код себе';

  @override
  String get walletTypeBank => 'Банка';

  @override
  String get walletTypeBankSubtitle => 'Банковни рачун, картица';

  @override
  String get walletTypeEWallet => 'Е-новчаник';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Новчаник за штедњу';

  @override
  String get walletTypeSavingsSubtitle => 'Уштеђевина';

  @override
  String get later => 'Касније';

  @override
  String get currencyLabel => 'Валута';

  @override
  String get currencyListLoadError =>
      'Учитавање листе валута није успело. Проверите везу и покушајте поново.';

  @override
  String get linkedBank => 'Повезана банка';

  @override
  String get notLinked => 'Није повезано';

  @override
  String get noNoteYet => 'Још нема белешке';

  @override
  String get excludeFromTotal => 'Изузми из укупног';

  @override
  String get excludeFromTotalHelpText =>
      'Изузми овај новчаник из укупног стања на почетном екрану';

  @override
  String get action => 'Радња';

  @override
  String get transferToAnotherWallet => 'Пренеси у други новчаник';

  @override
  String get deleteWallet => 'Обриши новчаник';

  @override
  String get currencyVnd => 'Вијетнамски донг';

  @override
  String get currencyUsd => 'Амерички долар';

  @override
  String get currencyEur => 'Евро';

  @override
  String get couldNotLoadGoals => 'Учитавање циљева није успело';

  @override
  String get addGoal => 'Додај циљ';

  @override
  String get noGoalsYet => 'Још нема циљева';

  @override
  String get goalExplanation =>
      'Циљ је новчаник за штедњу са задатим износом — кад уплатите новац у њега, циљ напредује аутоматски, без додатних корака.';

  @override
  String get createGoal => 'Направи циљ';

  @override
  String get goalReached => 'Циљ је остварен 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'потребно још $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'касни $_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'још $_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'потребно $amount/месец';
  }

  @override
  String get goalStatusCompleted => 'Завршено';

  @override
  String get goalStatusOverdue => 'Касни';

  @override
  String get goalStatusInProgress => 'У току';

  @override
  String get editWallet => 'Измени новчаник';

  @override
  String addWalletTypeTitle(String type) {
    return 'Додај $type';
  }

  @override
  String get walletName => 'Назив новчаника';

  @override
  String get walletNameHint => 'нпр. Готовина';

  @override
  String get currentAmount => 'Тренутни износ';

  @override
  String get initialBalance => 'Почетно стање';

  @override
  String get chooseBank => 'Изаберите банку';

  @override
  String get goalTarget => 'Циљни износ';

  @override
  String get endDate => 'Датум завршетка';

  @override
  String get noDeadlineSet => 'Рок није задат';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Изузми овај новчаник из укупног стања';

  @override
  String get save => 'Сачувај';

  @override
  String get keypadDone => 'ГОТОВО';

  @override
  String get needAtLeastTwoWallets =>
      'За пренос новца потребна су најмање 2 новчаника.\nПрво направите још један новчаник.';

  @override
  String get fromWallet => 'Из новчаника';

  @override
  String get transferFromWalletTitle => 'Пренеси из новчаника';

  @override
  String get toWallet => 'У новчаник';

  @override
  String get transferToWalletTitle => 'Пренеси у новчаник';

  @override
  String get transferAmount => 'Износ за пренос';

  @override
  String get receivedAmount => 'Примљени износ';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Новчаници су у различитим валутама ($from → $to), па морате унети стварно примљени износ.';
  }

  @override
  String get transferDate => 'Датум преноса';

  @override
  String get afterTransfer => 'Након преноса';

  @override
  String get balanceAdjustmentTitle => 'Усклади стање';

  @override
  String get currentBalanceLabel => 'Тренутно стање';

  @override
  String get actualBalanceLabel => 'Стварно стање';

  @override
  String get chooseWalletToAdjustTitle => 'Изаберите новчаник за усклађивање';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Стање се већ поклапа, усклађивање није потребно.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Стање ће се повећати за $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Стање ће се смањити за $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Стање је усклађено';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Усклађивање стања није успело: $message';
  }

  @override
  String get duplicate => 'Дуплирај';

  @override
  String get deleteTransactionAction => 'Обриши трансакцију';

  @override
  String get deleteTransferConfirmMessage =>
      'Обрисати овај пренос? Биће обрисане обе стране у оба новчаника.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Обрисати „$title“? Стање новчаника биће поново израчунато.';
  }

  @override
  String get editTransaction => 'Измени трансакцију';

  @override
  String get addTransaction => 'Додај трансакцију';

  @override
  String get chooseAccount => 'Изаберите рачун';

  @override
  String get amount => 'Износ';

  @override
  String get category => 'Категорија';

  @override
  String get allWallets => 'Сви новчаници';

  @override
  String get selectedWalletFallback => 'Изабрани новчаник';

  @override
  String get searchTransactionsTooltip => 'Претражи трансакције';

  @override
  String get searchByNameNoteCategoryHint =>
      'Претражи по називу, белешци, категорији';

  @override
  String get closeSearchTooltip => 'Затвори претрагу';

  @override
  String get optionsTooltip => 'Опције';

  @override
  String get fromDate => 'Од датума';

  @override
  String get toDate => 'До датума';

  @override
  String get moneyIn => 'Прилив';

  @override
  String get moneyOut => 'Одлив';

  @override
  String get walletTransferRow => 'Пренос између новчаника';

  @override
  String get transferMovedInsideTooltip =>
      'Новац премештен између ваших новчаника.\nНије приход ни расход, па се не рачуна у два реда изнад.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Новац пренет из другог вашег новчаника.\nНије приход ни расход, па се не рачуна у два реда изнад.';

  @override
  String get balanceAdjustmentRow => 'Усклађивање стања';

  @override
  String get balanceAdjustmentTooltip =>
      'Стање новчаника је исправљено да одговара стварности.\nНије приход ни расход, па се не рачуна у два реда изнад.';

  @override
  String get viewByGroupMenuItem => 'Прикажи по групама';

  @override
  String get bulkDeleteMenuItem => 'Обриши више трансакција';

  @override
  String get adjustBalanceMenuItem => 'Усклади стање';

  @override
  String get syncWalletMenuItem => 'Синхронизуј новчаник';

  @override
  String get syncWalletSuccessLog => 'Синхронизовано';

  @override
  String syncWalletFailedLog(String message) {
    return 'Синхронизација није успела: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Изабрано: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Поништи избор';

  @override
  String get deleteSelectedAction => 'Обриши';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трансакција',
      few: '$count трансакције',
      one: '$count трансакцију',
    );
    return 'Обрисати $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Стања новчаника биће поново израчуната. За изабране преносе брише се и одговарајућа страна у другом новчанику.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Трансакције које нису обрисане: $failed/$total. $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обрисано је $count трансакција',
      few: 'Обрисане су $count трансакције',
      one: 'Обрисана је $count трансакција',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Изабери више';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Ниједна учитана трансакција не одговара упиту „$keyword“';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Учитане трансакције које одговарају упиту „$keyword“: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Рачунају се само трансакције у $currency. Новчаници у $walletNames нису урачунати.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Стање у $name';
  }

  @override
  String get balanceLabel => 'Стање';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count скривених новчаника',
      few: '$count скривена новчаника',
      one: '$count скривен новчаник',
    );
    return 'Стање (укључујући $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Учитавање трансакција није успело';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Нема трансакција у „$period“';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Ниједна трансакција не одговара упиту „$keyword“';
  }

  @override
  String transferToWalletName(String name) {
    return 'За: $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Од: $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Приказане су све трансакције ($count)';
  }

  @override
  String get noWalletsShort => 'Још нема новчаника';

  @override
  String get allWalletsSubtitle =>
      'Обједини трансакције из свих ваших новчаника';

  @override
  String get budgetTitle => 'Буџет';

  @override
  String get previousMonth => 'Претходни месец';

  @override
  String get nextMonth => 'Следећи месец';

  @override
  String monthSlashYear(int month, int year) {
    return 'Месец $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Учитавање буџета није успело';

  @override
  String get noBudgetsYet => 'Још нема буџета';

  @override
  String get createBudgetToTrackSpending =>
      'Направите буџет да бисте пратили потрошњу';

  @override
  String get createBudget => 'Направи буџет';

  @override
  String get spentLabel => 'Потрошено';

  @override
  String get overLimit => 'Прекорачено';

  @override
  String get remaining => 'Преостало';

  @override
  String get deleteBudgetTitle => 'Обриши буџет';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Обрисати лимит „$name“?';
  }

  @override
  String get overallTotal => 'Све укупно';

  @override
  String get editBudget => 'Измени буџет';

  @override
  String get addBudget => 'Додај буџет';

  @override
  String get lockedFieldsNote =>
      'Категорија и период не могу се мењати након прављења. Да бисте их променили, обришите овај буџет и направите нови.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Општи буџет већ покрива период $range. Измените њега уместо да правите нови.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Буџет за категорију $category већ се преклапа са периодом $range.';
  }

  @override
  String get budgetCalculationTitle => 'Како се рачуна буџет';

  @override
  String get budgetCalculationExplanation =>
      'Потрошени износ обухвата само расходе тачно у том периоду и у новчаницима исте валуте. Трансакције унапред забележене за следећи период још се не рачунају. Свака категорија може имати само један буџет по периоду, а периоди се не смеју преклапати.';

  @override
  String get periodTypeLabel => 'Врста периода';

  @override
  String get choosePeriodType => 'Изаберите врсту периода';

  @override
  String get periodTypeDay => 'Дан';

  @override
  String get periodTypeWeek => 'Недеља';

  @override
  String get periodTypeMonth => 'Месец';

  @override
  String get periodTypeQuarter => 'Квартал';

  @override
  String get periodTypeYear => 'Година';

  @override
  String get periodTypeAll => 'Све';

  @override
  String get periodTypeCustom => 'Прилагођено';

  @override
  String get timeRangeSheetTitle => 'Временски распон';

  @override
  String get periodAppliedLabel => 'Период важења';

  @override
  String get customStartDateLabel => 'Од';

  @override
  String get customEndDateLabel => 'До';

  @override
  String get repeatBudgetLabel => 'Понављај';

  @override
  String get repeatBudgetHelpText =>
      'Кад се овај период заврши, следећи се прави аутоматски, са истим трајањем и лимитом.';

  @override
  String get editRecurringTransactionTitle => 'Измени понављајућу трансакцију';

  @override
  String get recurringTransactionTitle => 'Понављајућа трансакција';

  @override
  String get descriptionLabel => 'Опис';

  @override
  String get walletLabel => 'Новчаник';

  @override
  String get loadingEllipsis => 'Учитавање...';

  @override
  String get repeatLabel => 'Понављај';

  @override
  String get startFrom => 'Почиње';

  @override
  String get endLabel => 'Завршава се';

  @override
  String get noLimit => 'Без ограничења';

  @override
  String get dayOfMonthLabel => 'Дан у месецу';

  @override
  String followStartDate(int day) {
    return 'Исто као датум почетка ($day)';
  }

  @override
  String dayNumber(int day) {
    return '$day. дан';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' $day. дана';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, аутоматски бележи $amount ($category) у новчаник $wallet.';
  }

  @override
  String get couldNotLoadList => 'Учитавање листе није успело';

  @override
  String get addRule => 'Додај правило';

  @override
  String get noRecurringTransactionsYet => 'Још нема понављајућих трансакција';

  @override
  String get recurringTransactionExplanation =>
      'Направите правила за ставке које се понављају, као што су кирија, плата или претплате — апликација ће аутоматски забележити трансакцију кад доспе.';

  @override
  String nextOccurrence(String date) {
    return 'Следеће: $date';
  }

  @override
  String get paused => 'Паузирано';

  @override
  String get holdToDelete => 'Задржите за брисање';

  @override
  String get deleteRuleTitle => 'Обриши правило';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Обрисати „$description“? Већ направљене трансакције остају.';
  }

  @override
  String get editReminder => 'Измени подсетник';

  @override
  String get newReminder => 'Нови подсетник';

  @override
  String get whatToRemind => 'На шта да подсетимо';

  @override
  String get whatToRemindHint => 'Нпр. платити кирију';

  @override
  String get reminderTypeLabel => 'Врста подсетника';

  @override
  String get typeBill => 'Рачун';

  @override
  String get typeCustom => 'Прилагођено';

  @override
  String get reminderDateLabel => 'Датум подсетника';

  @override
  String get reminderTimeLabel => 'Време подсетника';

  @override
  String get relatedBudgetLabel => 'Повезани буџет';

  @override
  String get relatedGoalLabel => 'Повезани циљ';

  @override
  String get notAttached => 'Није повезано';

  @override
  String get reminderHintText =>
      'Телефон ће приказати обавештење у време подсетника, чак и кад сте ван мреже.';

  @override
  String get noBudgetsToAttach => 'Још нема буџета за повезивање.';

  @override
  String get noGoalsToAttach => 'Још нема циљева за повезивање.';

  @override
  String get reminderHintWeb =>
      'Веб-верзија не може да шаље обавештења, зато у Подсетницима проверите шта доспева. Користите апликацију на телефону да бисте били обавештени на време.';

  @override
  String get remindersTitle => 'Подсетници';

  @override
  String get couldNotLoadReminders => 'Учитавање подсетника није успело';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'За урадити';

  @override
  String get doneSection => 'Готово';

  @override
  String get addReminder => 'Додај подсетник';

  @override
  String get noRemindersYet => 'Још нема подсетника';

  @override
  String get reminderListExplanation =>
      'Пратите обавезе са роком, као што су кирија, дугови или преглед буџета, да вам ништа не промакне.';

  @override
  String get unmark => 'Поништи ознаку';

  @override
  String get markDone => 'Означи као урађено';

  @override
  String get holdToDeleteMultiline => 'Задржите\nза брисање';

  @override
  String dueNow(String time) {
    return 'Доспева сада — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'Касни $_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'Данас $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Сутра $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'Још $_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Обриши подсетник';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Обрисати „$title“?';
  }

  @override
  String get upgradePlanPageTitle => 'Надогради пакет';

  @override
  String get upgradeAccountHeading => 'Надогради налог';

  @override
  String get inUse => 'У употреби';

  @override
  String expiresOn(String date) {
    return 'Истиче $date';
  }

  @override
  String get logoutDeviceTooltip => 'Одјави овај уређај';

  @override
  String get logoutDeviceTitle => 'Одјавити овај уређај?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName ће бити одјављен и мораћете поново да се пријавите на њему.\n\nВаши подаци остају нетакнути: новчаници, трансакције и буџети остају на серверу.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Уређаја у употреби: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Достигли сте ограничење. Одјавите неки уређај пре додавања новог.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max новчаника',
      few: '$max новчаника',
      one: '$max новчаник',
    );
    return 'Бесплатни пакет дозвољава највише $_temp0. За више је потребан Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'У бесплатном пакету не можете правити категорије расхода. И даље можете користити уграђене.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'У бесплатном пакету не можете правити категорије расхода. Изаберите уграђену категорију за: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Највећи број уређаја зависи од вашег пакета.';

  @override
  String get deviceCalculationTitle => 'Како се броје уређаји';

  @override
  String get deviceCalculationExplanation =>
      'Сваки уређај се броји једном, чак и ако се на њему пријавите више пута. Одјава одмах ослобађа место. Поновна инсталација апликације рачуна се као нови уређај.';

  @override
  String get noDevicesRecordedYet => 'Још нема забележених уређаја';

  @override
  String get pullToReloadHint =>
      'Повуците надоле за поновно учитавање. Ако је и даље празно, покушајте поново да се пријавите.';

  @override
  String get currentDeviceBadge => 'Овај уређај';

  @override
  String lastActive(String label) {
    return 'Активност: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices уређаја',
      few: '$maxDevices уређаја',
      one: '$maxDevices уређај',
    );
    return 'Достигнуто ограничење: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Изаберите уређај за одјаву, па ће овај уређај бити пријављен.';

  @override
  String get phoneNumberLabel => 'Број телефона';

  @override
  String get phoneNumberHint => 'Нпр. 0912345678';

  @override
  String get dateOfBirthLabel => 'Датум рођења';

  @override
  String get notSetYet => 'Није унето';

  @override
  String get addressLabel => 'Адреса';

  @override
  String get addressHint => 'Нпр. Улица ABC 1, Округ 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Прерачунај из друге валуте';

  @override
  String get convertCurrencyTitle => 'Прерачунај по курсу';

  @override
  String get convertFromLabel => 'Од';

  @override
  String get convertAmountHint => 'Унесите износ';

  @override
  String get applyAction => 'Примени';

  @override
  String get checkRateAction => 'Провери курс';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Прерачунато из $amount по референтном курсу.';
  }

  @override
  String get convertHelperNote =>
      'Само предлог при уносу износа — не примењује се аутоматски на стања ни збирове.';

  @override
  String get insightWeekTitle => 'Ова недеља у односу на прошлу';

  @override
  String get insightMonthTitle => 'Овај месец у односу на прошли';

  @override
  String get thisWeekLabel => 'Ова недеља';

  @override
  String get lastWeekLabel => 'Прошла недеља';

  @override
  String get thisMonthLabel => 'Овај месец';

  @override
  String get noPreviousPeriodToCompare =>
      'Још нема података за претходни период';

  @override
  String get insightHelpText =>
      'Пореди прилив и одлив у два узастопна периода — само информативно, не утиче на стања ни сачуване збирове.';

  @override
  String get settingsTitle => 'Подешавања';

  @override
  String get displaySection => 'Приказ';

  @override
  String get systemSection => 'Систем';

  @override
  String get databaseSection => 'База података';

  @override
  String get firstDayOfWeekLabel => 'Први дан недеље';

  @override
  String get weekdayMonday => 'Понедељак';

  @override
  String get weekdaySunday => 'Недеља';

  @override
  String get moneyDisplayStyleLabel => 'Начин приказа износа';

  @override
  String get moneyAbbreviateLabel => 'Скрати велике износе';

  @override
  String get moneyShowCurrencyUnitLabel => 'Прикажи валуту';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Увек прикажи децимале';

  @override
  String get moneyDecimalSeparatorSection => 'Децимални сепаратор';

  @override
  String get moneyNegativeStyleSection =>
      'Приказ позитивних/негативних бројева';

  @override
  String get moneyNegativeStyleDefault => 'Подразумевана боја';

  @override
  String get moneyNegativeStyleSign => 'Користи знак +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Користи заграде ( )';

  @override
  String get dateFormatLabel => 'Формат датума';

  @override
  String get overviewDisplayModeLabel => 'Начин приказа прегледа';

  @override
  String get chooseOverviewDisplayMode => 'Изаберите начин приказа';

  @override
  String get overviewModeMoneyInOut => 'Прилив/Одлив';

  @override
  String get overviewModeBalance => 'Почетно/Крајње стање';

  @override
  String get openingBalanceLabel => 'Почетно стање';

  @override
  String get closingBalanceLabel => 'Крајње стање';

  @override
  String get todayAllowance => 'Преостало за данас';

  @override
  String get todayAllowanceOver => 'Преко буџета за овај месец';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'На основу месечних буџета, још $_temp0';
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
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'Још $_temp0, $amount дневно';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'још $_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Месечно';

  @override
  String get budgetGroupOther => 'Други периоди';

  @override
  String budgetOverBy(String amount) {
    return 'Прекорачено за $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Преостало $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Лимит $amount';
  }

  @override
  String get budgetProjected => 'Процена';

  @override
  String get noBudgetsForFilter => 'Нема буџета за ову врсту периода';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Буџет $name: преостало $left, након овога $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Буџет $name: преостало $left, ово га прекорачује за $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Буџет $name: већ прекорачен за $over';
  }

  @override
  String get filterAll => 'Све';

  @override
  String get filterExpense => 'Расход';

  @override
  String get filterIncome => 'Приход';

  @override
  String get filterDebt => 'Дуг';

  @override
  String get filterTransfer => 'Пренос';

  @override
  String get noTransactionsOfType =>
      'Нема трансакција ове врсте у овом периоду';

  @override
  String get moneyDifference => 'Разлика';

  @override
  String get otherCategory => 'Остало';

  @override
  String get accountGroupMoney => 'Мој новац';

  @override
  String get accountGroupSecurity => 'Безбедност и подешавања';

  @override
  String get freePlanShort => 'Бесплатно';

  @override
  String get yesterdayShort => 'Јуче';

  @override
  String get todayShort => 'Данас';

  @override
  String get themeDark => 'Тамна';

  @override
  String get themeSystem => 'Систем';

  @override
  String get forgotPassword => 'Заборавили сте лозинку?';

  @override
  String get forgotPasswordTitle => 'Заборављена лозинка';

  @override
  String get forgotPasswordIntro =>
      'Унесите имејл са којим сте се регистровали. Послаћемо вам линк за постављање нове лозинке.';

  @override
  String get sendResetLink => 'Пошаљи линк';

  @override
  String get backToLogin => 'Назад на пријаву';

  @override
  String get resendResetLink => 'Није стигло? Пошаљи поново';

  @override
  String get resetLinkSentTitle => 'Проверите пријемно сандуче';

  @override
  String resetLinkSentMessage(String email) {
    return 'Ако је $email регистрован, линк за промену лозинке стићи ће за неколико минута. Проверите и нежељену пошту.';
  }

  @override
  String get deleteAccount => 'Обриши налог';

  @override
  String get deleteForever => 'Обриши заувек';

  @override
  String get deleteAccountWarningTitle => 'Ово се не може опозвати';

  @override
  String get deleteAccountWarning =>
      'Сви ваши новчаници, трансакције, буџети, циљеви, подсетници и тренутни пакет биће обрисани са сервера и са овог уређаја. Прво извезите CSV ако желите да сачувате копију.';

  @override
  String get deleteAccountPasswordHint => 'Унесите лозинку за потврду';

  @override
  String get deleteAccountGoogleHint =>
      'Регистровали сте се преко Google-а и немате лозинку?';

  @override
  String get confirmWithGoogle => 'Потврди преко Google-а';

  @override
  String get deleteAccountConfirmTitle => 'Обрисати овај налог?';

  @override
  String get deleteAccountConfirmMessage =>
      'Сви подаци се одмах уклањају и не могу се вратити.';

  @override
  String get newCategory => 'Нова категорија';

  @override
  String get parentCategoryLabel => 'Надређена категорија';

  @override
  String get noParentCategory => 'Нема';

  @override
  String get futureTransactionHint =>
      'Заказано: стање се мења тек на овај датум.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Обухвата потрошњу у поткатегоријама: $names';
  }

  @override
  String get addCategory => 'Додај категорију';

  @override
  String get editCategory => 'Измени категорију';

  @override
  String get categoryNameHint => 'Назив категорије';

  @override
  String get categoryGroupLabel => 'Група';

  @override
  String get chooseCategoryGroup => 'Изаберите групу';

  @override
  String get chooseIcon => 'Изаберите иконицу';

  @override
  String get iconGroupFamily => 'Породица';

  @override
  String get iconGroupMoney => 'Новац';

  @override
  String get iconLabel => 'Икона';

  @override
  String get myCategoriesSection => 'Ваше';

  @override
  String get systemCategoriesSection => 'Уграђене';

  @override
  String get noCustomCategories =>
      'Нисте направили ниједну категорију. Додирните да бисте је додали.';

  @override
  String get categoryHidden => 'Скривене';

  @override
  String get hideCategory => 'Сакриј';

  @override
  String get showCategory => 'Прикажи поново';

  @override
  String deleteCategoryTitle(String name) {
    return 'Обрисати категорију $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Ваше трансакције и буџети остају нетакнути. Категорија која се користи може се само сакрити, не и обрисати.';

  @override
  String get accountGroupInfo => 'Информације';

  @override
  String get contactUs => 'Контактирајте нас';

  @override
  String get registerAgreement =>
      'Отварањем налога прихватате [Услове коришћења] и [Политику приватности].';

  @override
  String get termsOfUse => 'Услови коришћења';

  @override
  String get privacyPolicy => 'Политика приватности';

  @override
  String get openSourceLicenses => 'Лиценце отвореног кода';

  @override
  String get aboutDescription =>
      'Пратите потрошњу, новчанике, буџете и циљеве штедње.';

  @override
  String get faqCurrencyQ => 'Зашто мој новчаник у USD није додат у укупно?';

  @override
  String get faqCurrencyA =>
      'Свака валута се рачуна посебно и никад се не прерачунава. Курсеви се мењају свакодневно, па заједнички збир не би био стварно стање.';

  @override
  String get faqFutureQ => 'Да ли будуће трансакције улазе у буџет?';

  @override
  String get faqFutureA =>
      'Још не. Трансакција забележена унапред рачуна се као потрошена тек кад стигне њен датум.';

  @override
  String get faqAllowanceQ => 'Како се рачуна „преостало за данас“?';

  @override
  String get faqAllowanceA =>
      'То је остатак месечног буџета подељен бројем преосталих дана, укључујући данас. Картица је скривена ако немате месечни буџет.';

  @override
  String get faqOfflineQ => 'Могу ли да користим апликацију ван мреже?';

  @override
  String get faqOfflineA =>
      'Да, за новчанике, трансакције и буџете: шаљу се кад поново будете на мрежи. За категорије, подсетнике и понављајуће трансакције потребна је веза.';

  @override
  String get faqCategoryQ => 'Зашто не могу да обришем категорију?';

  @override
  String get faqCategoryA =>
      'Категорија коју користи трансакција, буџет или понављајуће правило може се само сакрити. Више се не појављује при избору, али историја остаје нетакнута.';

  @override
  String get faqDeviceQ => 'Хоћу ли изгубити податке ако променим телефон?';

  @override
  String get faqDeviceA =>
      'Не. Пријавите се истим налогом и подаци се преузимају аутоматски. Прво отворите апликацију на старом телефону уз везу са интернетом, да се пошаље све забележено ван мреже.';

  @override
  String get comingSoon => 'Ускоро';

  @override
  String get plansComingSoonMessage =>
      'Ови пакети су још у припреми и не могу се купити. Све у бесплатној верзији ради као и до сада.';

  @override
  String get transactionTypeLabel => 'Врста трансакције';

  @override
  String get categoryTypeLabel => 'Врста категорије';

  @override
  String get clearFilter => 'Обриши филтер';

  @override
  String get shareWallet => 'Подели новчаник';

  @override
  String get inviteByEmail => 'Позови имејлом';

  @override
  String get shareWalletExplanation =>
      'Особе које позовете морају да прихвате пре него што виде новчаник. Могу да виде све његове трансакције и називе категорија које сте направили. Само ви можете да мењате или обришете новчаник и да позивате друге.';

  @override
  String get shareWaiting => 'Чека се прихватање';

  @override
  String get permissionView => 'Само преглед';

  @override
  String get permissionWrite => 'Може да додаје трансакције';

  @override
  String get permissionViewDescription =>
      'Може да види стање и трансакције, али не може ништа да мења.';

  @override
  String get permissionWriteDescription =>
      'Може да додаје трансакције и да мења или брише оне које је сам додао.';

  @override
  String get removeMember => 'Уклони из новчаника';

  @override
  String get cancelInvitation => 'Откажи позивницу';

  @override
  String get shareEmptyTitle => 'Овај новчаник још није подељен';

  @override
  String get shareEmptyHint =>
      'Позовите некога имејлом да заједно пратите овај новчаник.';

  @override
  String get inviteEmailHint => 'Имејл особе коју позивате';

  @override
  String get inviteExplanation =>
      'Добиће имејл и видеће позивницу у апликацији кад се пријави баш овом адресом. Ако нема налог, видеће је након регистрације овом адресом.';

  @override
  String get sendInvitation => 'Пошаљи позивницу';

  @override
  String get walletInvitations => 'Позивнице за новчанике';

  @override
  String get noInvitationsTitle => 'Нема позивница';

  @override
  String get noInvitationsHint =>
      'Кад вас неко позове да делите новчаник, појавиће се овде.';

  @override
  String get declineInvitation => 'Одбиј';

  @override
  String get acceptInvitation => 'Прихвати';

  @override
  String get sharedWithMe => 'Подељено са вама';

  @override
  String get walletOwnerLabel => 'Власник';

  @override
  String get yourPermissionLabel => 'Ваша дозвола';

  @override
  String get leaveWallet => 'Напусти овај новчаник';

  @override
  String get readOnlyTransactionNote =>
      'Ову трансакцију можете само да погледате.';

  @override
  String changePermissionTo(String permission) {
    return 'Промени у: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name више неће видети овај новчаник. Трансакције које је та особа додала остају.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Позивница послата на $email више неће важити.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Позива вас $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'На чекању: $count';
  }

  @override
  String get walletEventsShared =>
      'Особе које деле новчаник виде и догађаје везане за тај новчаник.';

  @override
  String walletOfOwner(String name) {
    return 'Власник: $name';
  }

  @override
  String recordedBy(String name) {
    return 'додао/ла $name';
  }

  @override
  String get recordedByMe => 'Ви сте додали';

  @override
  String get recorder => 'Додао/ла';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Више нећете видети $wallet. Трансакције које сте додали остају у новчанику чији је власник $owner.';
  }

  @override
  String get verifyEmail => 'Потврди имејл';

  @override
  String get emailNotVerified => 'Није потврђено';

  @override
  String get wrongEmailGoBack => 'Погрешан имејл? Вратите се и исправите га';

  @override
  String get verifyEmailReason =>
      'Позивнице за новчанике шаљу се имејлом, па апликација мора да зна да је ова адреса ваша.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Потврдите имејл да бисте видели позивнице';

  @override
  String verificationCodeSent(String email) {
    return 'Послали смо шестоцифрени код на $email. Важи 15 минута. Проверите и нежељену пошту.';
  }

  @override
  String get resendCode => 'Пошаљи код поново';

  @override
  String resendCodeIn(int seconds) {
    return 'Поново пошаљи код за $seconds с';
  }

  @override
  String get confirmCode => 'Потврди';

  @override
  String get appLock => 'Закључавање апликације';

  @override
  String get appLockWithPin => 'Закључај PIN-ом';

  @override
  String get appLockOn => 'Укључено';

  @override
  String get appLockOff => 'Искључено';

  @override
  String get appLockExplain =>
      'Апликација се закључава при поновном отварању или кад је напустите на 30 секунди или дуже. Одјава искључује закључавање.';

  @override
  String get unlockWithBiometrics => 'Откључај отиском прста или лицем';

  @override
  String get biometricReason =>
      'Потврдите да сте то ви да бисте отворили апликацију';

  @override
  String get changePin => 'Промени PIN';

  @override
  String get createPin => 'Направите PIN';

  @override
  String get createPinHint => 'Изаберите цифре које само ви знате';

  @override
  String get repeatPin => 'Поновите PIN';

  @override
  String get repeatPinHint => 'Поново унесите исте цифре';

  @override
  String get useFourDigitPin => 'Користи PIN од 4 цифре';

  @override
  String get useSixDigitPin => 'Користи PIN од 6 цифара';

  @override
  String get enterPin => 'Унесите PIN';

  @override
  String get enterCurrentPin => 'Унесите тренутни PIN';

  @override
  String get wrongPin => 'Погрешан PIN';

  @override
  String get pinMismatch => 'PIN-ови се не поклапају. Почните испочетка.';

  @override
  String get pinTooEasy =>
      'Овај PIN је превише лако погодити. Изаберите други.';

  @override
  String get pinErase => 'Обриши једну цифру';

  @override
  String get forgotPin => 'Заборављен PIN';

  @override
  String get forgotPinExplain =>
      'Бићете одјављени. Пријавите се поново да бисте ушли и поставили нови PIN. Подаци на овом уређају остају.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунди',
      few: '$seconds секунде',
      one: '$seconds секунду',
    );
    return 'Превише погрешних покушаја. Покушајте поново за $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Унето цифара: $count од $total';
  }

  @override
  String get debtBook => 'Књига дугова';

  @override
  String get addDebt => 'Додај дуг';

  @override
  String get debtOwedToMe => 'Дугују мени';

  @override
  String get debtIOwe => 'Ја дугујем';

  @override
  String get debtSettled => 'Измирено';

  @override
  String get debtTheyOweMe => 'Још ми дугује';

  @override
  String get debtIOweThem => 'Још дугујем';

  @override
  String get debtCollect => 'Забележи наплату';

  @override
  String get debtRepay => 'Забележи отплату';

  @override
  String get debtSetReminder => 'Постави подсетник';

  @override
  String get debtPerson => 'Дужник/зајмодавац';

  @override
  String get debtPersonHint => 'Унесите име';

  @override
  String debtSamePerson(String name) {
    return 'Користи име које већ постоји у књизи дугова: $name';
  }

  @override
  String get debtRename => 'Преименуј или споји';

  @override
  String debtMergeWith(String target) {
    return 'Споји са: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Преименовати $source у $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Сви зајмови и отплате под именом $source добиће ново име.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Сви зајмови и отплате под именом $source прећи ће на име $target. Споји само ако је то иста особа, јер ово не може да се опозове.';
  }

  @override
  String get debtDueDate => 'Рок';

  @override
  String get debtNoDueDate => 'Без рока';

  @override
  String get debtClearDueDate => 'Обриши рок';

  @override
  String get debtDueToday => 'Доспева данас';

  @override
  String get debtUnnamed => 'Без имена';

  @override
  String get debtUnnamedHint => 'Додајте име да би ушло у књигу дугова';

  @override
  String get debtNotCountedYet => 'предстоји, још се не рачуна';

  @override
  String get debtPersonEmpty => 'Овде више нема ничега.';

  @override
  String get debtBookEmpty =>
      'Још нема дугова. Забележите дат или узет зајам уз име и апликација ће пратити колико је преостало.';

  @override
  String get debtBookExplain =>
      'Стања се рачунају из трансакција типа Дуг које имају име. Кад се део врати, забележите наплату или отплату под истим именом. Камату забележите као посебан приход или расход.';

  @override
  String debtDueOn(String date) {
    return 'Рок $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана кашњења',
      few: '$days дана кашњења',
      one: '$days дан кашњења',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дугова без имена',
      few: '$count дуга без имена',
      one: '$count дуг без имена',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Наплатити — $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Вратити — $name: $amount';
  }

  @override
  String get quickEntry => 'Брзи унос';

  @override
  String get quickEntryHint => 'нпр. kafa 180';

  @override
  String get quickEntryExamples =>
      'Упишите ред са износом и апликација бира категорију:\n• ručak 900 juče\n• gorivo 5000 u ponedeljak\n• pozajmljeno Marko 2000';

  @override
  String get quickEntryNoAmount => 'Још нема износа';

  @override
  String get quickEntryEditMore => 'Још измена';

  @override
  String get quickEntryDate => 'Датум';

  @override
  String get importFile => 'Увоз из CSV/Excel';

  @override
  String get importIntro =>
      'Пренесите трансакције из друге апликације или табеле.';

  @override
  String get importHelp =>
      'Датотека .xlsx или .csv са колоном за датум и колоном за износ. Колоне за категорију, новчаник и белешку такође се користе ако постоје.\n\nСве прегледате пре увоза и можете одмах затим да опозовете.';

  @override
  String get importChooseFile => 'Изабери датотеку';

  @override
  String get importOtherFile => 'Изабери другу датотеку';

  @override
  String get importNeedWallet => 'Пре увоза направите бар један новчаник.';

  @override
  String get importColumns => 'Колоне у датотеци';

  @override
  String get importColumnsMissing =>
      'Означите које колоне садрже датум и износ.';

  @override
  String get importColumnNone => 'Нема';

  @override
  String get importFieldDate => 'Датум';

  @override
  String get importFieldAmount => 'Износ';

  @override
  String get importFieldMoneyIn => 'Прилив';

  @override
  String get importFieldMoneyOut => 'Одлив';

  @override
  String get importFieldType => 'Врста (приход/расход)';

  @override
  String get importFieldCategory => 'Категорија';

  @override
  String get importFieldWallet => 'Новчаник';

  @override
  String get importFieldCurrency => 'Валута';

  @override
  String get importFieldNote => 'Белешка';

  @override
  String get importFieldPerson => 'Дужник/зајмодавац';

  @override
  String get importFieldDueDate => 'Рок';

  @override
  String get importWallets => 'Увези у новчаник';

  @override
  String get importWalletUnnamed => 'Све трансакције';

  @override
  String get importCategories => 'Категорије које још нису у апликацији';

  @override
  String get importCategoryUnnamed => 'Категорија није наведена';

  @override
  String get importSimilarNames => 'Слична имена';

  @override
  String get importSimilarNamesHelp =>
      'Укључи ако је то иста особа, да је књига дугова не подели на две.';

  @override
  String importRecordAs(String name, String target) {
    return 'Упиши $name као $target';
  }

  @override
  String get importKeepBalance => 'Задржи стања новчаника';

  @override
  String get importKeepBalanceHelp =>
      'Укључите ако су стања новчаника већ тачна: апликација додаје једно усклађивање пре прве трансакције. Искључите за нов, празан новчаник.';

  @override
  String get importBalanceAfter => 'Стање након увоза';

  @override
  String get importSample => 'Преглед пре увоза';

  @override
  String get importNothing => 'Нема нових трансакција за увоз.';

  @override
  String get importTransfersNote =>
      'Преноси се чувају као усклађивања стања, не као приход или расход.';

  @override
  String get importUndo => 'Опозови';

  @override
  String get importUndone => 'Опозвано. Новонаправљене категорије остају.';

  @override
  String get importFinish => 'Готово';

  @override
  String get importNoGroup =>
      'Групе категорија још нису учитане. Повежите се на интернет и покушајте поново.';

  @override
  String importCategoryNew(String name) {
    return 'Направи „$name“';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трансакција',
      few: '$count трансакције',
      one: '$count трансакција',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count редова није увезено',
      few: '$count реда нису увезена',
      one: '$count ред није увезен',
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
      other: 'Прескочено је $count трансакција које су',
      few: 'Прескочене су $count трансакције које су',
      one: 'Прескочена је $count трансакција која је',
    );
    return '$_temp0 већ у вашој евиденцији.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трансакција',
      few: '$count трансакције',
      one: '$count трансакцију',
    );
    return 'Увези $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Увезено је $count трансакција',
      few: 'Увезене су $count трансакције',
      one: 'Увезена је $count трансакција',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трансакција',
      few: '$count трансакције',
      one: '$count трансакција',
    );
    return '$_temp0, од $from до $to';
  }

  @override
  String get events => 'Догађаји';

  @override
  String get eventAdd => 'Додај догађај';

  @override
  String get eventNew => 'Нови догађај';

  @override
  String get eventEdit => 'Измени догађај';

  @override
  String get eventEmpty => 'Још нема догађаја';

  @override
  String get eventExplanation =>
      'Групишите приходе и расходе једне прилике, као што је путовање или свадба, да видите колико је коштала.';

  @override
  String get eventRunning => 'У току';

  @override
  String get eventFinished => 'Завршено';

  @override
  String get eventLoadFailed => 'Учитавање догађаја није успело';

  @override
  String get eventName => 'Назив догађаја';

  @override
  String get eventNameHint => 'На пример: Путовање у Da Nang';

  @override
  String get eventStart => 'Датум почетка';

  @override
  String get eventEnd => 'Датум завршетка';

  @override
  String get eventNoEnd => 'Није унето';

  @override
  String get eventWallet => 'Новчаник';

  @override
  String get eventAllWallets => 'Сви моји новчаници';

  @override
  String get eventEndBeforeStart =>
      'Датум завршетка не сме бити пре датума почетка.';

  @override
  String eventFromDate(String date) {
    return 'Од: $date';
  }

  @override
  String get eventSpent => 'Потрошено';

  @override
  String get eventReceived => 'Примљено';

  @override
  String get eventNothingYet => 'Нема трансакција';

  @override
  String get eventNoTransactions =>
      'Још нема трансакција. Изаберите овај догађај под „Још детаља“ кад додајете трансакцију или укључите режим путовања да се бира аутоматски.';

  @override
  String get eventNone => 'Без догађаја';

  @override
  String get eventChoose => 'Изаберите догађај';

  @override
  String get eventDeleteTitle => 'Обриши догађај';

  @override
  String eventDeleteMessage(String name) {
    return 'Обрисати „$name“? Трансакције остају у вашој евиденцији.';
  }

  @override
  String get travelMode => 'Режим путовања';

  @override
  String get travelModeHelp =>
      'Нове трансакције аутоматски иду у овај догађај. Искључује се кад се догађај заврши.';

  @override
  String get travelModeOn => 'Укључено';

  @override
  String get moreDetails => 'Још детаља';

  @override
  String get excludeFromReport => 'Изузми из извештаја';

  @override
  String get excludeFromReportHelp =>
      'И даље мења стање новчаника, али се не рачуна у приходе, расходе, буџете ни извештаје.';

  @override
  String get excludedIncomeRow => 'Приходи изузети из извештаја';

  @override
  String get excludedExpenseRow => 'Расходи изузети из извештаја';

  @override
  String get transferFee => 'Накнада за пренос';

  @override
  String get transferFeeAdd => 'Додај накнаду';

  @override
  String get transferFeeHelp =>
      'Накнада се бележи као посебан расход у изворном новчанику.';

  @override
  String get transferFeeCategory => 'Категорија накнаде';

  @override
  String get transferFeeNote => 'Накнада за пренос';

  @override
  String suggestedCategory(String name) {
    return 'Предлог: $name';
  }

  @override
  String get walletTypeCredit => 'Кредитна картица';

  @override
  String get walletTypeCreditSubtitle =>
      'Пратите лимит, дуговање и рок плаћања';

  @override
  String get creditLimit => 'Кредитни лимит';

  @override
  String get creditOwed => 'Дуговање';

  @override
  String get creditOwedAtStart => 'Почетно дуговање';

  @override
  String get creditOwedHelp =>
      'Унесите стање са последњег извода. Сваки трошак картицом повећава дуговање; пренос новца на картицу га отплаћује.';

  @override
  String get creditAvailable => 'Расположиви кредит';

  @override
  String get statementDay => 'Дан извода';

  @override
  String get paymentDueDay => 'Дан доспећа';

  @override
  String dayOfEveryMonth(int day) {
    return '$day. у сваком месецу';
  }

  @override
  String get dayOfMonthNote =>
      'У месецима без тог дана користи се последњи дан месеца.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'за $days дана',
      few: 'за $days дана',
      one: 'за $days дан',
      zero: 'данас',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'рок за $days дана',
      few: 'рок за $days дана',
      one: 'рок за $days дан',
      zero: 'рок данас',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Дугујете $amount';
  }

  @override
  String get nextDueDate => 'Следећи рок плаћања';

  @override
  String get payCredit => 'Отплати картицу';

  @override
  String get archived => 'Архивирано';

  @override
  String get archiveWallet => 'Архивирај новчаник';

  @override
  String get unarchiveWallet => 'Поново користи овај новчаник';

  @override
  String archiveWalletTitle(String name) {
    return 'Архивирати новчаник $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Новчаник нестаје са листа за избор и више се не рачуна у укупно стање. Његове раније трансакције остају у евиденцији и извештајима.\n\nПонављајуће трансакције за овај новчаник се искључују. Ако поново почнете да га користите, морате их сами укључити.';

  @override
  String get archivedWalletNote =>
      'Овај новчаник је архивиран, па у њега не можете додавати трансакције.';

  @override
  String get walletEditHint =>
      'Превуците ручицу лево да промените редослед. Искључите прекидач да новчаник не улази у укупно.';

  @override
  String get walletCategories => 'Категорије новчаника';

  @override
  String get walletCategoriesAll => 'Користе се све категорије';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count категорија искључено',
      few: '$count категорије искључене',
      one: '$count категорија искључена',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Категорије које искључите више се не појављују кад додајете трансакцију у овај новчаник. Раније трансакције и извештаји се не мењају.';

  @override
  String get turnAllOn => 'Укључи све';

  @override
  String get turnAllOff => 'Искључи све';

  @override
  String get categoryWallets => 'Новчаници који је користе';

  @override
  String get categoryWalletsHelp =>
      'Ако је искључите за неки новчаник, категорија се више не појављује кад тамо додајете трансакцију. Раније трансакције и извештаји се не мењају.';

  @override
  String get mergeCategory => 'Споји са другом';

  @override
  String get mergeAction => 'Споји';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Спојити $source са $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count трансакција прелази',
      few: '$count трансакције прелазе',
      one: '$count трансакција прелази',
    );
    return '$_temp0 у $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count поткатегорија прелази',
      few: '$count поткатегорије прелазе',
      one: '$count поткатегорија прелази',
    );
    return '$_temp0 у $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count буџета прелази',
      few: '$count буџета прелазе',
      one: '$count буџет прелази',
    );
    return '$_temp0 у $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count буџета се уклања',
      few: '$count буџета се уклањају',
      one: '$count буџет се уклања',
    );
    return '$_temp0 јер $target већ има буџет за тај период.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Категорија $source се брише. Ово се не може опозвати.';
  }

  @override
  String get noMergeTarget =>
      'Нема категорије исте врсте са којом би се спојила.';

  @override
  String get sortCategories => 'Сортирај';

  @override
  String get sortByName => 'По називу';

  @override
  String get sortByFrequency => 'Најчешће коришћене';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString трансакција',
      few: '$countString трансакције',
      one: '$countString трансакција',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Стање на крају дана';

  @override
  String get viewMode => 'Начин приказа';

  @override
  String get viewByTransaction => 'По трансакцијама';

  @override
  String get viewByCategory => 'По категоријама';

  @override
  String get viewCalendar => 'Календар';

  @override
  String get calendarTitle => 'Календар трансакција';

  @override
  String get calendarDayEmpty => 'Нема трансакција овог дана.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Поља дана приказују само $currency. Додирните дан да видите све трансакције.';
  }

  @override
  String get advancedSearch => 'Напредна претрага';

  @override
  String get searchResults => 'Резултати претраге';

  @override
  String get searchResetFilters => 'Ресетуј';

  @override
  String get allCategoriesOption => 'Све категорије';

  @override
  String get amountFrom => 'Износ од';

  @override
  String get amountTo => 'Износ до';

  @override
  String get anyDate => 'Било који';

  @override
  String get amountRangeInvalid => 'Доњи износ не сме бити већи од горњег.';

  @override
  String get searchNothingFound =>
      'Нема одговарајућих трансакција. Покушајте са мање услова.';

  @override
  String get searchTotalsNote =>
      'Прилив и одлив не обухватају преносе, усклађивања стања и трансакције изузете из извештаја.';

  @override
  String get duplicateTitle => 'Дуплирај трансакцију';

  @override
  String get duplicateNotCopied => 'Фотографије и рок се не копирају.';

  @override
  String get duplicateEditFirst => 'Измени пре чувања';

  @override
  String get duplicateDone => 'Трансакција је дуплирана';

  @override
  String duplicateDoneOn(String date) {
    return 'Датум нове трансакције је $date.';
  }

  @override
  String get viewAction => 'Прикажи';

  @override
  String get previousDay => 'Претходни дан';

  @override
  String get nextDay => 'Следећи дан';

  @override
  String get photos => 'Фотографије';

  @override
  String photosHelp(int max) {
    return 'Фискални рачуни, фактуре... највише фотографија: $max.';
  }

  @override
  String get addPhoto => 'Додај фотографију';

  @override
  String get removePhoto => 'Уклони фотографију';

  @override
  String get takePhoto => 'Сними фотографију';

  @override
  String get chooseFromLibrary => 'Изабери из галерије';

  @override
  String get photoOpenFailed =>
      'Отварање камере или галерије није успело. Проверите дозволе апликације у подешавањима уређаја.';

  @override
  String photoUnsupported(int size) {
    return 'Ова фотографија се не може користити. Изаберите JPG, PNG или WebP мању од $size MB.';
  }

  @override
  String get photoLoadFailed => 'Фотографија није учитана';

  @override
  String photoCounter(int index, int total) {
    return 'Фотографија $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Буџет обухвата';

  @override
  String get budgetScopeTotalHelp => 'Сву потрошњу у периоду';

  @override
  String get budgetScopeCategoriesHelp =>
      'Једна или више категорија са заједничким лимитом';

  @override
  String get remainingCategories => 'Преостале категорије';

  @override
  String get budgetScopeRemainingHelp =>
      'Потрошња у категоријама без сопственог буџета за исти период';

  @override
  String doneWithCount(int count) {
    return 'Готово ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Урачунато у $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Буџет „$name“ већ постоји за $range. Измените га или изаберите друге категорије или други период.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names и још $count';
  }

  @override
  String get finishedBudgets => 'Завршени буџети';

  @override
  String get noFinishedBudgets =>
      'Још нема завршених буџета. Буџети се појављују овде кад им истекне период.';

  @override
  String get firstDayOfMonthLabel => 'Први дан месеца';

  @override
  String get firstDayOfMonthHelp =>
      'Изаберите дан плате тако да „овај месец“ траје од тог дана до дана пре њега у следећем месецу. Важи за преглед, трансакције, извештаје и нове буџете на овом уређају. Постојећи буџети задржавају свој период.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Просек за претходних $count месеци',
      few: 'Просек за претходна $count месеца',
      one: 'Просек за претходни $count месец',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Претходни месец';

  @override
  String get byMemberTitle => 'По члановима';

  @override
  String get byMemberMe => 'Ви';

  @override
  String get bills => 'Рачуни';

  @override
  String get billAdd => 'Додај рачун';

  @override
  String get billEdit => 'Измени рачун';

  @override
  String get billEmpty => 'Још нема рачуна';

  @override
  String get billExplanation =>
      'Струја, вода, интернет, школарина... Добијате подсетник кад рачун доспе, а бележи се тек кад додирнете Плати.';

  @override
  String get billOverdue => 'Касни';

  @override
  String get billDueSoon => 'Доспева у наредних 7 дана';

  @override
  String get billLater => 'Предстоји';

  @override
  String get billFinished => 'Завршено';

  @override
  String get billPay => 'Плати';

  @override
  String get billSkip => 'Прескочи овај период';

  @override
  String billSkipTitle(String date) {
    return 'Прескочити период $date?';
  }

  @override
  String get billSkipMessage =>
      'Рачун прелази у следећи период и не бележи се расход.';

  @override
  String get billFinish => 'Заврши рачун';

  @override
  String get billResume => 'Настави рачун';

  @override
  String get billDeleteTitle => 'Обрисати рачун?';

  @override
  String billDeleteMessage(String name) {
    return 'Обрисати „$name“? Већ забележена плаћања остају у трансакцијама.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Рок $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дана',
      few: '$days дана',
      one: '$days дан',
    );
    return 'касни $_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Последњи завршени период: $date';
  }

  @override
  String get billFirstDue => 'Први рок плаћања';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рачуна',
      few: '$count рачуна',
      one: '$count рачун',
    );
    return '$_temp0 за плаћање';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, подсећа вас да платите $amount ($category) из новчаника $wallet. Износ можете променити при сваком плаћању.';
  }

  @override
  String billActionFailed(String message) {
    return 'Није успело: $message';
  }

  @override
  String get exportFile => 'Извоз у CSV/Excel';

  @override
  String get exportTitle => 'Извоз трансакција';

  @override
  String get exportRange => 'Временски распон';

  @override
  String get exportAllTime => 'Све време';

  @override
  String get exportLastMonth => 'Прошли месец';

  @override
  String get exportThisYear => 'Ова година';

  @override
  String get exportCustomRange => 'Прилагођено';

  @override
  String get exportType => 'Врста трансакције';

  @override
  String get exportAllTypes => 'Све';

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
      other: 'Биће извезено $count трансакција',
      few: 'Биће извезене $count трансакције',
      one: 'Биће извезена $count трансакција',
    );
    return '$_temp0.';
  }

  @override
  String get exportNothing => 'Ниједна трансакција не одговара овом избору.';

  @override
  String get exportTypeNote =>
      'Преноси и усклађивања стања укључени су само уз „Све“.';

  @override
  String get exportOfflineNote =>
      'Ван мреже сте, па датотека садржи само податке који су већ на овом уређају.';

  @override
  String get exportAction => 'Извези';

  @override
  String exportFailed(String message) {
    return 'Извоз није успео: $message';
  }

  @override
  String get widgetAdd => 'Додај трансакцију';

  @override
  String get agree => 'Прихватам';

  @override
  String get send => 'Пошаљи';

  @override
  String get skip => 'Прескочи';

  @override
  String get viewPlans => 'Прикажи пакете';

  @override
  String get aiUnavailable =>
      'Ова функција није доступна. Проверите везу и покушајте касније.';

  @override
  String get aiNeedsPremium =>
      'За скенирање рачуна и AI асистента потребан је Premium пакет.';

  @override
  String get aiConsentTitle => 'Слање података AI услузи';

  @override
  String get aiConsentBody =>
      'За ову функцију апликација шаље фотографије рачуна које скенирате, ваша питања и повезане податке из ваше евиденције (износе, категорије, белешке, називе новчаника, имена особа којима дугујете или позајмљујете) AI услузи Claude, коју води Anthropic у САД.\n\nСервер апликације не чува разговор. Anthropic може чувати податке до 30 дана.\n\nОво можете искључити у било ком тренутку у Подешавањима.';

  @override
  String get aiConsentSetting => 'Слање података AI-ју';

  @override
  String get aiConsentOn => 'Дозвољено';

  @override
  String get aiConsentOff => 'Није дозвољено';

  @override
  String get aiConsentRevoke =>
      'Скенирање рачуна и асистент неће радити док поново не прихватите.';

  @override
  String get turnOff => 'Искључи';

  @override
  String get scanReceipt => 'Скенирај рачун';

  @override
  String get readingReceipt => 'Читање рачуна...';

  @override
  String get receiptNoAmount => 'Износ на рачуну није читљив. Унесите га сами.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Рачун је у $currency, а немате новчаник у $currency. Првобитни износ је у белешци; унесите прерачунати износ.';
  }

  @override
  String get assistant => 'AI асистент';

  @override
  String get assistantIntro =>
      'Питајте о својој потрошњи обичним речима. Асистент само чита вашу евиденцију; никад ништа не додаје и не мења.';

  @override
  String get assistantSampleTop =>
      'На шта сам највише потрошио/ла овог месеца?';

  @override
  String get assistantSampleCompare =>
      'На шта трошим више него прошлог месеца?';

  @override
  String get assistantSampleBudget => 'Који буџети су при крају?';

  @override
  String get assistantHint => 'Упишите питање';

  @override
  String get assistantThinking => 'Прегледање ваше евиденције...';

  @override
  String get assistantDisclaimer =>
      'AI може да погреши. Проверите важне износе.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count питања',
      few: '$count питања',
      one: '$count питање',
    );
    return 'Данас преостаје још $_temp0.';
  }

  @override
  String get bankInbox => 'Банковне трансакције';

  @override
  String bankItemsWaiting(int count) {
    return 'Банковне трансакције за проверу: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Нема ничега за проверу. Кад банка јави прилив или одлив, појавиће се овде да потврдите.';

  @override
  String get bankRecord => 'Забележи';

  @override
  String get bankMaybeRecorded =>
      'У вашој евиденцији већ постоји исти износ тог дана.';

  @override
  String get bankNeedsVndWallet =>
      'Потребан вам је новчаник у VND који још није повезан.';

  @override
  String get bankReadTitle => 'Читање банковних обавештења';

  @override
  String get bankReadSubtitle => 'Обрађује се на овом уређају';

  @override
  String get bankReadDisclosure =>
      'Апликација ће читати обавештења банковних апликација и е-новчаника да би пронашла приливе и одливе, чак и кад је затворена.\n\nОбавештења остају на овом уређају и никад се не шаљу на сервер. Апликација не чува обавештења са OTP кодовима и занемарује друге апликације.\n\nНа следећем екрану укључите ову апликацију на Android листи.';

  @override
  String get bankReadOffTitle => 'Заустави читање обавештења';

  @override
  String get bankReadOffBody =>
      'Ставке из обавештења које нисте забележили биће обрисане. Забележене трансакције остају.';

  @override
  String get bankLinks => 'Банковне везе';

  @override
  String get bankLinksSubtitle => 'Примајте трансакције преко SePay-а';

  @override
  String get bankLinkIntro =>
      'SePay је услуга која прати промене стања. Тамо отварате налог и повезујете своју банку. Ова апликација никад не тражи и не види вашу банковну лозинку.';

  @override
  String get bankLinkAdd => 'Повежи новчаник';

  @override
  String get bankLinkPickWallet => 'Новчаник за банковни рачун';

  @override
  String get bankLinkWaiting => 'Још нема примљених трансакција';

  @override
  String bankLinkLast(String date) {
    return 'Последње примљено: $date';
  }

  @override
  String get bankLinkNewKey => 'Нови кључ';

  @override
  String get bankLinkNewKeyConfirm =>
      'Стари кључ престаје да ради. Налепите нови кључ у SePay да бисте и даље примали трансакције.';

  @override
  String get bankLinkRemove => 'Прекини везу';

  @override
  String get bankLinkRemoveConfirm =>
      'Ставке које нисте забележили за овај новчаник биће уклоњене. Забележене трансакције остају.';

  @override
  String get bankLinkStep1 =>
      'Направите налог на sepay.vn и додајте свој банковни рачун.';

  @override
  String get bankLinkStep2 =>
      'Отворите WebHooks, додајте webhook и изаберите и прилив и одлив.';

  @override
  String get bankLinkStep3 => 'Налепите доњу адресу као URL за позивање.';

  @override
  String get bankLinkStep4 =>
      'Изаберите проверу преко API Key и налепите доњи кључ.';

  @override
  String get bankLinkUrl => 'Webhook адреса';

  @override
  String get bankLinkKey => 'Кључ';

  @override
  String get bankLinkKeyOnce =>
      'Кључ се приказује само једном. Ко га има може слати лажне ставке на вашу листу за проверу, зато га чувајте.';

  @override
  String get bankNeedsWallet => 'За бележење је потребан новчаник у VND.';

  @override
  String get errorUnexpected => 'Нешто није у реду. Покушајте поново.';

  @override
  String get errorTimeout =>
      'Сервер предуго не одговара. Проверите везу и покушајте поново.';

  @override
  String get errorOffline =>
      'Сервер није доступан. Проверите везу и покушајте поново.';

  @override
  String get errorCancelled => 'Захтев је отказан.';

  @override
  String get errorInsecure => 'Веза са сервером није безбедна.';

  @override
  String get errorDeviceLimit =>
      'Достигли сте ограничење броја уређаја за свој пакет.';

  @override
  String get errorBadRequest => 'Неки подаци нису исправни.';

  @override
  String get errorSessionExpired => 'Сесија је истекла. Пријавите се поново.';

  @override
  String get errorForbidden => 'Немате дозволу за ово.';

  @override
  String get errorNotFound => 'Ништа није пронађено.';

  @override
  String get errorConflict => 'Ово већ постоји.';

  @override
  String get errorServer => 'Сервер има проблем. Покушајте поново касније.';

  @override
  String get typeDebt => 'Зајам';

  @override
  String get typeTransferOut => 'Одлазни пренос';

  @override
  String get typeTransferIn => 'Долазни пренос';

  @override
  String get transferInTitle => 'Примљен пренос';

  @override
  String transferTo(String wallet) {
    return 'За: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Од: $wallet';
  }

  @override
  String get periodFuture => 'Предстоји';

  @override
  String get periodThisQuarter => 'Овај квартал';

  @override
  String get periodLastQuarter => 'Прошли квартал';

  @override
  String get periodLastYear => 'Прошла година';

  @override
  String get modeDay => 'По данима';

  @override
  String get modeWeek => 'По недељама';

  @override
  String get modeMonth => 'По месецима';

  @override
  String get modeQuarter => 'По кварталима';

  @override
  String get modeYear => 'По годинама';

  @override
  String get modeCustom => 'Прилагођени распон';

  @override
  String get periodAll => 'Све време';

  @override
  String get freqDaily => 'Дневно';

  @override
  String get freqWeekly => 'Недељно';

  @override
  String get freqBiweekly => 'Сваке две недеље';

  @override
  String get freqMonthly => 'Месечно';

  @override
  String get freqQuarterly => 'Квартално';

  @override
  String get freqYearly => 'Годишње';

  @override
  String get reminderTypeGoal => 'Циљ';

  @override
  String get unknownDevice => 'Неименовани уређај';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'пре $count дана',
      few: 'пре $count дана',
      one: 'пре $count дан',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'пре $count месеци',
      few: 'пре $count месеца',
      one: 'пре $count месец',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Банковни рачун';

  @override
  String get walletTypeSavingsLabel => 'Штедња';

  @override
  String get allWalletsScope => 'Сви новчаници';

  @override
  String get transactionsLoadFailed => 'Учитавање трансакција није успело';

  @override
  String get notificationChannel => 'Обавештења';

  @override
  String get notificationsTitle => 'Обавештења';

  @override
  String get noNotificationsYet => 'Још нема обавештења';

  @override
  String get notificationsExplanation =>
      'Овде ће се појављивати подсетници, рачуни, буџети и промене у заједничким новчаницима.';

  @override
  String get couldNotLoadNotifications => 'Учитавање обавештења није успело';

  @override
  String get unreadLabel => 'Непрочитано';

  @override
  String get csvType => 'Врста';

  @override
  String get csvCurrency => 'Валута';

  @override
  String get importBadDate => 'Датум није могуће прочитати';

  @override
  String get importBadAmount => 'Износ није могуће прочитати';

  @override
  String get importZeroAmount => 'Износ је 0';

  @override
  String get importAmountTooLarge => 'Износ је превелик';

  @override
  String get importEmptyFile => 'Датотека је празна.';

  @override
  String get importFileTooLarge =>
      'Датотека је превелика (највише 10 MB). Поделите је на мање датотеке.';

  @override
  String get importNoData => 'Датотека нема података.';

  @override
  String get importBadEncoding =>
      'Текст у овој датотеци није могуће прочитати. Сачувајте је поново као .xlsx или „CSV UTF-8“.';

  @override
  String get importOldExcel =>
      'Старе Excel датотеке (.xls) и датотеке заштићене лозинком не могу се прочитати. Отворите датотеку у Excel-у и сачувајте је као .xlsx или .csv.';

  @override
  String get importBadExcel =>
      'Ову Excel датотеку није могуће прочитати. Отворите је у Excel-у и сачувајте поново.';

  @override
  String get importExcelTooLarge =>
      'Excel датотека је превелика. Поделите је на мање датотеке.';

  @override
  String get importExcelNoData => 'Excel датотека нема података.';

  @override
  String importColumn(int number) {
    return 'Колона $number';
  }

  @override
  String get uncategorized => 'Без категорије';

  @override
  String get importBalanceNote => 'Исправка стања за увезену датотеку';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from се не може увести у новчаник у $to';
  }

  @override
  String get categoryInUse =>
      'Ова категорија се користи, па се не може обрисати. Уместо тога можете је сакрити.';

  @override
  String get categoryPendingSync =>
      'Неке трансакције у овој категорији још нису послате. Проверите везу и покушајте поново.';

  @override
  String get googleNotConfigured =>
      'Пријава преко Google-а није подешена на вебу.';

  @override
  String get googleNoToken =>
      'Google није потврдио ваш идентитет. Покушајте поново.';

  @override
  String get reminderNotFound => 'Подсетник није пронађен.';

  @override
  String get recurringNeedsWallet =>
      'Изаберите новчаник за понављајућу трансакцију.';

  @override
  String get recurringNotFound => 'Понављајућа трансакција није пронађена.';

  @override
  String get walletNotFound => 'Овај новчаник није на овом уређају.';

  @override
  String get budgetNotFound => 'Овај буџет није на овом уређају.';

  @override
  String get perkWallets => 'Новчаници';

  @override
  String get perkDevices => 'Уређаји';

  @override
  String get perkCategories => 'Сопствене категорије расхода';

  @override
  String get perkAi => 'Скенирање рачуна и AI асистент';

  @override
  String get upgradeToPremium => 'Пређи на Premium';

  @override
  String get premiumPlan => 'Premium пакет';

  @override
  String get purchaseFailed =>
      'Куповина није завршена. Ако вам новац није наплаћен, покушајте поново.';

  @override
  String get purchasePending =>
      'Google Play чека вашу уплату. Пакет ће се активирати чим она прође.';

  @override
  String get purchaseNotConfirmed =>
      'Сервер није доступан. Ако сте већ платили, пакет ће се активирати када поново будете на мрежи.';

  @override
  String get noPurchaseToRestore =>
      'Није пронађен ниједан купљен пакет за овај Google налог.';

  @override
  String get subscribePlan => 'Претплати се';

  @override
  String pricePerMonth(String price) {
    return '$price месечно';
  }

  @override
  String pricePerYear(String price) {
    return '$price годишње';
  }

  @override
  String get planAutoRenews =>
      'Пакет се аутоматски обнавља преко Google Play-а док га не откажете. Можете га отказати у било ком тренутку у Google Play-у.';

  @override
  String get restorePurchase => 'Врати куповину';

  @override
  String get manageInGooglePlay => 'Управљај пакетом у Google Play-у';

  @override
  String get changePlan => 'Промени пакет';

  @override
  String get changePlanNote =>
      'Google Play одмах наплаћује нови пакет и додаје му преостало време тренутног. Тренутни пакет се више неће обнављати.';

  @override
  String get planOnOtherGoogleAccount =>
      'Ваш тренутни пакет није на овом Google налогу. Пређите на Google налог којим сте га купили, па покушајте поново.';

  @override
  String get deleteAccountKeepsPlan =>
      'Брисање налога не отказује ваш пакет у Google Play-у. Прво га откажите тамо да вам се не би поново наплатило.';
}
