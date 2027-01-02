// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Vítejte zpět';

  @override
  String get loginCreateAccount => 'Vytvořit nový účet';

  @override
  String get loginSubtitleLogin => 'Přihlaste se a spravujte své finance';

  @override
  String get loginSubtitleRegister => 'Zaregistrujte se a začněte';

  @override
  String get fullName => 'Celé jméno';

  @override
  String get pleaseEnterFullName => 'Zadejte celé jméno';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Zadejte e-mail';

  @override
  String get pleaseEnterValidEmail => 'Zadejte platný e-mail';

  @override
  String get password => 'Heslo';

  @override
  String get pleaseEnterPassword => 'Zadejte heslo';

  @override
  String get passwordTooShort => 'Heslo musí mít alespoň 6 znaků';

  @override
  String get login => 'Přihlásit se';

  @override
  String get createAccount => 'Vytvořit účet';

  @override
  String get or => 'Nebo';

  @override
  String get continueWithGoogle => 'Pokračovat přes Google';

  @override
  String get noAccountYetRegister => 'Nemáte účet? Zaregistrujte se';

  @override
  String get alreadyHaveAccountLogin => 'Už máte účet? Přihlaste se';

  @override
  String get language => 'Jazyk';

  @override
  String get chooseLanguage => 'Vyberte jazyk';

  @override
  String get chooseWallet => 'Vyberte peněženku';

  @override
  String get noWalletsYetCreateOne =>
      'Zatím nemáte žádnou peněženku. Nejprve ji vytvořte!';

  @override
  String get note => 'Poznámka';

  @override
  String get enterNote => 'Zadejte poznámku';

  @override
  String get chooseCategory => 'Vyberte kategorii';

  @override
  String get tabExpense => 'Výdaje';

  @override
  String get tabIncome => 'Příjmy';

  @override
  String get tabDebt => 'Dluhy';

  @override
  String get otherGroup => 'Ostatní';

  @override
  String get noCategoriesForThisType => 'Zatím žádné kategorie tohoto typu';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Výrazu „$keyword“ neodpovídá žádná kategorie';
  }

  @override
  String get search => 'Hledat';

  @override
  String get account => 'Účet';

  @override
  String get reload => 'Obnovit';

  @override
  String get manageAccount => 'Spravovat účet';

  @override
  String get savingsGoals => 'Cíle spoření';

  @override
  String get reminders => 'Připomínky';

  @override
  String get loggedInDevices => 'Přihlášená zařízení';

  @override
  String get changePassword => 'Změnit heslo';

  @override
  String get theme => 'Motiv';

  @override
  String get themeLight => 'Světlý';

  @override
  String get support => 'Podpora';

  @override
  String get aboutUs => 'O aplikaci';

  @override
  String get logout => 'Odhlásit se';

  @override
  String appVersion(String version) {
    return 'Verze $version';
  }

  @override
  String get defaultUserName => 'Uživatel';

  @override
  String get freeAccountUpgrade => 'Bezplatný účet';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · do $until';
  }

  @override
  String get myWallets => 'Moje peněženky';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peněženek',
      many: '$count peněženky',
      few: '$count peněženky',
      one: '$count peněženka',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informace o účtu';

  @override
  String fullNameValue(String name) {
    return 'Celé jméno: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail: $email';
  }

  @override
  String get close => 'Zavřít';

  @override
  String get currentPassword => 'Současné heslo';

  @override
  String get newPasswordMinLength => 'Nové heslo (alespoň 6 znaků)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Po změně můžete odhlásit ostatní přihlášená zařízení.';

  @override
  String get logoutAllDevicesTitle => 'Odhlásit ostatní zařízení?';

  @override
  String get logoutAllDevicesQuestion =>
      'Chcete odhlásit všechna ostatní přihlášená zařízení?';

  @override
  String get keepAllDevicesLoggedIn => 'Ne, ponechat';

  @override
  String get logoutAllDevicesConfirm => 'Odhlásit vše';

  @override
  String get cancel => 'Zrušit';

  @override
  String get change => 'Změnit';

  @override
  String get logoutConfirmMessage => 'Odhlásit se z tohoto zařízení?';

  @override
  String get registerTitle => 'Zaregistrovat se';

  @override
  String get confirmPassword => 'Potvrzení hesla';

  @override
  String get pleaseConfirmPassword => 'Potvrďte heslo';

  @override
  String get passwordsDoNotMatch => 'Hesla se neshodují';

  @override
  String get navOverview => 'Přehled';

  @override
  String get navTransactions => 'Transakce';

  @override
  String get navBudget => 'Rozpočet';

  @override
  String get navTransactionSingular => 'Transakce';

  @override
  String get transfer => 'Převod';

  @override
  String get recurringShort => 'Opakované';

  @override
  String get addNew => 'Přidat';

  @override
  String get couldNotLoadOverview => 'Přehled se nepodařilo načíst';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get totalBalance => 'Celkový zůstatek';

  @override
  String totalBalanceExcluding(int count) {
    return 'Celkový zůstatek (bez skrytých peněženek: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'Toto je celkový zůstatek všech vašich peněženek.';

  @override
  String viewAllCount(int count) {
    return 'Zobrazit vše ($count)';
  }

  @override
  String get noWalletsYet => 'Zatím žádné peněženky';

  @override
  String get notEnoughDataThisMonth => 'Na rozbor tohoto měsíce není dost dat';

  @override
  String get totalExpense => 'Výdaje celkem';

  @override
  String totalSpentValue(String amount) {
    return 'Celkem utraceno: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Měsíc $month/$year';
  }

  @override
  String get average => 'Průměr';

  @override
  String perDayValue(String amount) {
    return '$amount/den';
  }

  @override
  String get viewDetails => 'Zobrazit podrobnosti';

  @override
  String get noPreviousMonthToCompare => 'není předchozí měsíc k porovnání';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent % oproti minulému měsíci';
  }

  @override
  String get spendingInsight => 'Rozbor tohoto měsíce';

  @override
  String get previousPeriod => 'Předchozí období';

  @override
  String get nextPeriod => 'Další období';

  @override
  String get choosePeriod => 'Vyberte období';

  @override
  String get spendingInsightHelpText =>
      'Kategorie, za kterou tento měsíc utrácíte nejvíc, průměrná denní útrata a porovnání s minulým měsícem.';

  @override
  String get reportThisMonth => 'Report za tento měsíc';

  @override
  String reportForMonth(int month, int year) {
    return 'Report za $month/$year';
  }

  @override
  String get viewReport => 'Zobrazit report';

  @override
  String get totalSpentLabel => 'Celkem utraceno';

  @override
  String get totalIncome => 'Příjmy celkem';

  @override
  String get reportPageTitle => 'Report';

  @override
  String get netIncomeLabel => 'Bilance';

  @override
  String get viewDetailsAction => 'Zobrazit podrobnosti';

  @override
  String get netIncomeDetailTitle => 'Podrobnosti bilance';

  @override
  String get expenseDetailTitle => 'Podrobnosti výdajů';

  @override
  String get incomeDetailTitle => 'Podrobnosti příjmů';

  @override
  String reportExcludedNote(int count) {
    return 'Zůstatek nezahrnuje peněženky vyloučené ze součtu ($count). Příjmy a výdaje dál zahrnují všechny peněženky.';
  }

  @override
  String get incomeShortLabel => 'Příjmy';

  @override
  String get expenseShortLabel => 'Výdaje';

  @override
  String get reportByGroupLabel => 'Report podle skupin';

  @override
  String get viewGroupReportAction => 'Zobrazit report podle skupin';

  @override
  String get debtLabel => 'Dluhy';

  @override
  String get lendLabel => 'Půjčování ostatním';

  @override
  String get otherShortLabel => 'Ostatní';

  @override
  String get chooseWalletScopeTitle => 'Vyberte rozsah';

  @override
  String get reportHelpMessage =>
      'Údaje vycházejí z transakcí zaznamenaných v tomto zařízení za období a peněženky vybrané výše. Vypůjčené peníze se počítají jako příjem, splátky a půjčky ostatním jako výdaj, protože mění skutečný zůstatek peněženky.';

  @override
  String get noDataForPeriod => 'V tomto období nejsou žádné transakce';

  @override
  String get chooseGroupLabel => 'Vyberte skupinu';

  @override
  String get chooseGroupToViewReport =>
      'Vyberte skupinu a zobrazí se její report';

  @override
  String get dailyAverageLabel => 'Denní průměr';

  @override
  String get compareToThreeMonthsAvgLabel => 'Porovnat s průměrem za 3 měsíce';

  @override
  String get showAction => 'Zobrazit';

  @override
  String get hideAction => 'Skrýt';

  @override
  String get detailsTabLabel => 'Podrobnosti';

  @override
  String get trendTabLabel => 'Trend';

  @override
  String get transactionListLink => 'Seznam transakcí';

  @override
  String get overspent => 'Překročeno';

  @override
  String get remainingThisMonth => 'Zbývá tento měsíc';

  @override
  String get noIncomeRecordedThisMonth => 'Tento měsíc žádné příjmy';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Utraceno $percent % příjmů';
  }

  @override
  String get quickActions => 'Rychlé akce';

  @override
  String get goals => 'Cíle';

  @override
  String get proPlan => 'Tarif Pro';

  @override
  String get recentTransactions => 'Poslední transakce';

  @override
  String get viewAll => 'Zobrazit vše';

  @override
  String get noTransactionsYet => 'Zatím žádné transakce';

  @override
  String get topSpending => 'Největší výdaje';

  @override
  String get noExpensesThisMonth => 'Tento měsíc žádné výdaje';

  @override
  String get countedTowardTotal => 'Započítává se do součtu';

  @override
  String get notCountedTowardTotal => 'Nezapočítává se do součtu';

  @override
  String get done => 'Hotovo';

  @override
  String get edit => 'Upravit';

  @override
  String get grandTotal => 'Celkový součet';

  @override
  String get grandTotalHelpText =>
      'Celkový zůstatek peněženek započítaných do součtu, bez těch, které jste vyloučili. Peněženky v cizí měně se zobrazují zvlášť, protože aplikace nepřepočítává kurzy.';

  @override
  String get addWallet => 'Přidat peněženku';

  @override
  String get linkService => 'Propojit službu';

  @override
  String deleteWalletTitle(String name) {
    return 'Smazat „$name“?';
  }

  @override
  String get deleteWalletMessage =>
      'S peněženkou se smažou i všechny její transakce a nelze je obnovit. Převody už odeslané do jiných peněženek v nich zůstanou.';

  @override
  String get delete => 'Smazat';

  @override
  String get addWalletTitle => 'Přidat peněženku';

  @override
  String get chooseWalletType => 'Vyberte typ peněženky';

  @override
  String get walletTypeCash => 'Hotovost';

  @override
  String get walletTypeCashSubtitle => 'Hotovost po ruce';

  @override
  String get walletTypeBank => 'Banka';

  @override
  String get walletTypeBankSubtitle => 'Bankovní účet, platební karta';

  @override
  String get walletTypeEWallet => 'E-peněženka';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Spořicí peněženka';

  @override
  String get walletTypeSavingsSubtitle => 'Úspory';

  @override
  String get later => 'Později';

  @override
  String get currencyLabel => 'Měna';

  @override
  String get currencyListLoadError =>
      'Seznam měn se nepodařilo načíst. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get linkedBank => 'Propojená banka';

  @override
  String get notLinked => 'Nepropojeno';

  @override
  String get noNoteYet => 'Zatím bez poznámky';

  @override
  String get excludeFromTotal => 'Vyloučit ze součtu';

  @override
  String get excludeFromTotalHelpText =>
      'Nezapočítávat tuto peněženku do celkového zůstatku na hlavní obrazovce';

  @override
  String get action => 'Akce';

  @override
  String get transferToAnotherWallet => 'Převést do jiné peněženky';

  @override
  String get deleteWallet => 'Smazat peněženku';

  @override
  String get currencyVnd => 'Vietnamský dong';

  @override
  String get currencyUsd => 'Americký dolar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Cíle se nepodařilo načíst';

  @override
  String get addGoal => 'Přidat cíl';

  @override
  String get noGoalsYet => 'Zatím žádné cíle';

  @override
  String get goalExplanation =>
      'Cíl je spořicí peněženka s nastavenou cílovou částkou. Když do ní vložíte peníze, postup se zvýší automaticky.';

  @override
  String get createGoal => 'Vytvořit cíl';

  @override
  String get goalReached => 'Cíl splněn 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'chybí $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnů',
      many: '$days dne',
      few: '$days dny',
      one: '$days den',
    );
    return '$_temp0 po termínu';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zbývá $days dnů',
      many: 'Zbývá $days dne',
      few: 'Zbývají $days dny',
      one: 'Zbývá $days den',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'potřeba $amount/měsíc';
  }

  @override
  String get goalStatusCompleted => 'Dokončeno';

  @override
  String get goalStatusOverdue => 'Po termínu';

  @override
  String get goalStatusInProgress => 'Probíhá';

  @override
  String get editWallet => 'Upravit peněženku';

  @override
  String addWalletTypeTitle(String type) {
    return 'Přidat: $type';
  }

  @override
  String get walletName => 'Název peněženky';

  @override
  String get walletNameHint => 'např. Hotovost';

  @override
  String get currentAmount => 'Současná částka';

  @override
  String get initialBalance => 'Počáteční zůstatek';

  @override
  String get chooseBank => 'Vyberte banku';

  @override
  String get goalTarget => 'Cíl';

  @override
  String get endDate => 'Datum ukončení';

  @override
  String get noDeadlineSet => 'Bez termínu';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Nezapočítávat tuto peněženku do celkového zůstatku';

  @override
  String get save => 'Uložit';

  @override
  String get keypadDone => 'HOTOVO';

  @override
  String get needAtLeastTwoWallets =>
      'K převodu potřebujete alespoň 2 peněženky.\nNejprve vytvořte další peněženku.';

  @override
  String get fromWallet => 'Z peněženky';

  @override
  String get transferFromWalletTitle => 'Převést z peněženky';

  @override
  String get toWallet => 'Do peněženky';

  @override
  String get transferToWalletTitle => 'Převést do peněženky';

  @override
  String get transferAmount => 'Částka převodu';

  @override
  String get receivedAmount => 'Přijatá částka';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Peněženky mají různé měny ($from → $to), proto zadejte skutečně přijatou částku.';
  }

  @override
  String get transferDate => 'Datum převodu';

  @override
  String get afterTransfer => 'Po převodu';

  @override
  String get balanceAdjustmentTitle => 'Upravit zůstatek';

  @override
  String get currentBalanceLabel => 'Současný zůstatek';

  @override
  String get actualBalanceLabel => 'Skutečný zůstatek';

  @override
  String get chooseWalletToAdjustTitle => 'Vyberte peněženku k úpravě';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Zůstatek už souhlasí, úprava není potřeba.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Zůstatek se zvýší o $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Zůstatek se sníží o $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Zůstatek upraven';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Zůstatek se nepodařilo upravit: $message';
  }

  @override
  String get duplicate => 'Duplikovat';

  @override
  String get deleteTransactionAction => 'Smazat transakci';

  @override
  String get deleteTransferConfirmMessage =>
      'Smazat tento převod? Smažou se obě strany v obou peněženkách.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Smazat „$title“? Zůstatek peněženky se přepočítá.';
  }

  @override
  String get editTransaction => 'Upravit transakci';

  @override
  String get addTransaction => 'Přidat transakci';

  @override
  String get chooseAccount => 'Vyberte peněženku';

  @override
  String get amount => 'Částka';

  @override
  String get category => 'Kategorie';

  @override
  String get allWallets => 'Všechny peněženky';

  @override
  String get selectedWalletFallback => 'Vybraná peněženka';

  @override
  String get searchTransactionsTooltip => 'Hledat transakce';

  @override
  String get searchByNameNoteCategoryHint =>
      'Hledat podle názvu, poznámky, kategorie';

  @override
  String get closeSearchTooltip => 'Zavřít hledání';

  @override
  String get optionsTooltip => 'Možnosti';

  @override
  String get fromDate => 'Od data';

  @override
  String get toDate => 'Do data';

  @override
  String get moneyIn => 'Příchozí';

  @override
  String get moneyOut => 'Odchozí';

  @override
  String get walletTransferRow => 'Převod mezi peněženkami';

  @override
  String get transferMovedInsideTooltip =>
      'Peníze přesunuté mezi vašimi peněženkami.\nNejde o příjem ani výdaj, proto nejsou zahrnuty ve dvou řádcích výše.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Peníze převedené z jiné vaší peněženky.\nNejde o příjem ani výdaj, proto nejsou zahrnuty ve dvou řádcích výše.';

  @override
  String get balanceAdjustmentRow => 'Úprava zůstatku';

  @override
  String get balanceAdjustmentTooltip =>
      'Zůstatek peněženky byl srovnán se skutečností.\nNejde o příjem ani výdaj, proto není zahrnut ve dvou řádcích výše.';

  @override
  String get viewByGroupMenuItem => 'Zobrazit podle skupin';

  @override
  String get bulkDeleteMenuItem => 'Smazat více transakcí';

  @override
  String get adjustBalanceMenuItem => 'Upravit zůstatek';

  @override
  String get syncWalletMenuItem => 'Synchronizovat peněženku';

  @override
  String get syncWalletSuccessLog => 'Synchronizováno';

  @override
  String syncWalletFailedLog(String message) {
    return 'Synchronizace se nezdařila: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Vybráno: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Zrušit výběr';

  @override
  String get deleteSelectedAction => 'Smazat';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcí',
      many: '$count transakce',
      few: '$count transakce',
      one: '$count transakci',
    );
    return 'Smazat $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Zůstatky peněženek se přepočítají. U vybraného převodu se smaže i jeho druhá strana v druhé peněžence.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Nepodařilo se smazat transakce ($failed/$total): $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Smazáno $count transakcí',
      many: 'Smazáno $count transakce',
      few: 'Smazány $count transakce',
      one: 'Smazána $count transakce',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Vybrat více';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Žádné načtené transakce neodpovídají výrazu „$keyword“';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Načtené transakce odpovídající „$keyword“: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Počítají se jen transakce v měně $currency. Peněženky v měně $walletNames tu nejsou zahrnuty.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Zůstatek $name';
  }

  @override
  String get balanceLabel => 'Zůstatek';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skrytých peněženek',
      many: '$count skryté peněženky',
      few: '$count skrytých peněženek',
      one: '$count skryté peněženky',
    );
    return 'Zůstatek (včetně $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Transakce se nepodařilo načíst';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Žádné transakce v „$period“';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Výrazu „$keyword“ neodpovídají žádné transakce';
  }

  @override
  String transferToWalletName(String name) {
    return 'Do: $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Z: $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Zobrazeny všechny transakce: $count';
  }

  @override
  String get noWalletsShort => 'Zatím žádné peněženky';

  @override
  String get allWalletsSubtitle =>
      'Spojit transakce ze všech vlastních peněženek';

  @override
  String get budgetTitle => 'Rozpočet';

  @override
  String get previousMonth => 'Předchozí měsíc';

  @override
  String get nextMonth => 'Další měsíc';

  @override
  String monthSlashYear(int month, int year) {
    return 'Měsíc $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Rozpočty se nepodařilo načíst';

  @override
  String get noBudgetsYet => 'Zatím žádné rozpočty';

  @override
  String get createBudgetToTrackSpending =>
      'Vytvořte rozpočet a sledujte své výdaje';

  @override
  String get createBudget => 'Vytvořit rozpočet';

  @override
  String get spentLabel => 'Utraceno';

  @override
  String get overLimit => 'Nad rozpočet';

  @override
  String get remaining => 'Zbývá';

  @override
  String get deleteBudgetTitle => 'Smazat rozpočet';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Smazat limit „$name“?';
  }

  @override
  String get overallTotal => 'Celkový rozpočet';

  @override
  String get editBudget => 'Upravit rozpočet';

  @override
  String get addBudget => 'Přidat rozpočet';

  @override
  String get lockedFieldsNote =>
      'Kategorii ani období nelze po vytvoření změnit. Chcete-li je změnit, smažte tento rozpočet a vytvořte nový.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Období $range už pokrývá celkový rozpočet. Upravte ho místo vytváření nového.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Rozpočet kategorie $category se už překrývá s obdobím $range.';
  }

  @override
  String get budgetCalculationTitle => 'Jak se rozpočet počítá';

  @override
  String get budgetCalculationExplanation =>
      'Do utracené částky se počítají jen výdaje přesně v daném období a v peněženkách stejné měny. Transakce zapsané dopředu na další období se zatím nepočítají. Každá kategorie může mít na období jen jeden rozpočet a období se nesmí překrývat.';

  @override
  String get periodTypeLabel => 'Typ období';

  @override
  String get choosePeriodType => 'Vyberte typ období';

  @override
  String get periodTypeDay => 'Den';

  @override
  String get periodTypeWeek => 'Týden';

  @override
  String get periodTypeMonth => 'Měsíc';

  @override
  String get periodTypeQuarter => 'Čtvrtletí';

  @override
  String get periodTypeYear => 'Rok';

  @override
  String get periodTypeAll => 'Vše';

  @override
  String get periodTypeCustom => 'Vlastní';

  @override
  String get timeRangeSheetTitle => 'Časové rozmezí';

  @override
  String get periodAppliedLabel => 'Platné období';

  @override
  String get customStartDateLabel => 'Od';

  @override
  String get customEndDateLabel => 'Do';

  @override
  String get repeatBudgetLabel => 'Opakovat';

  @override
  String get repeatBudgetHelpText =>
      'Po skončení období se automaticky vytvoří další se stejnou délkou a limitem.';

  @override
  String get editRecurringTransactionTitle => 'Upravit opakovanou transakci';

  @override
  String get recurringTransactionTitle => 'Opakovaná transakce';

  @override
  String get descriptionLabel => 'Popis';

  @override
  String get walletLabel => 'Peněženka';

  @override
  String get loadingEllipsis => 'Načítání...';

  @override
  String get repeatLabel => 'Opakovat';

  @override
  String get startFrom => 'Začátek';

  @override
  String get endLabel => 'Konec';

  @override
  String get noLimit => 'Bez omezení';

  @override
  String get dayOfMonthLabel => 'Den v měsíci';

  @override
  String followStartDate(int day) {
    return 'Stejný jako datum začátku ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Den $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' dne $day.';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, automaticky zapíše $amount ($category) do peněženky $wallet.';
  }

  @override
  String get couldNotLoadList => 'Seznam se nepodařilo načíst';

  @override
  String get addRule => 'Přidat pravidlo';

  @override
  String get noRecurringTransactionsYet => 'Zatím žádné opakované transakce';

  @override
  String get recurringTransactionExplanation =>
      'Vytvořte pravidla pro opakované položky, jako je nájem, výplata nebo předplatné. Aplikace transakci v termínu zapíše automaticky.';

  @override
  String nextOccurrence(String date) {
    return 'Další: $date';
  }

  @override
  String get paused => 'Pozastaveno';

  @override
  String get holdToDelete => 'Podržením smažete';

  @override
  String get deleteRuleTitle => 'Smazat pravidlo';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Smazat „$description“? Už vytvořené transakce zůstanou.';
  }

  @override
  String get editReminder => 'Upravit připomínku';

  @override
  String get newReminder => 'Nová připomínka';

  @override
  String get whatToRemind => 'Co připomenout';

  @override
  String get whatToRemindHint => 'Např. Zaplatit nájem';

  @override
  String get reminderTypeLabel => 'Typ připomínky';

  @override
  String get typeBill => 'Účet k zaplacení';

  @override
  String get typeCustom => 'Vlastní';

  @override
  String get reminderDateLabel => 'Datum připomínky';

  @override
  String get reminderTimeLabel => 'Čas připomínky';

  @override
  String get relatedBudgetLabel => 'Související rozpočet';

  @override
  String get relatedGoalLabel => 'Související cíl';

  @override
  String get notAttached => 'Nepřipojeno';

  @override
  String get reminderHintText =>
      'Telefon v čase připomínky zobrazí oznámení, i když jste offline.';

  @override
  String get noBudgetsToAttach => 'Zatím není žádný rozpočet k připojení.';

  @override
  String get noGoalsToAttach => 'Zatím není žádný cíl k připojení.';

  @override
  String get reminderHintWeb =>
      'Webová verze neumí posílat oznámení, proto termíny sledujte v Připomínkách. Chcete-li dostávat oznámení včas, používejte aplikaci v telefonu.';

  @override
  String get remindersTitle => 'Připomínky';

  @override
  String get couldNotLoadReminders => 'Připomínky se nepodařilo načíst';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'K vyřízení';

  @override
  String get doneSection => 'Hotovo';

  @override
  String get addReminder => 'Přidat připomínku';

  @override
  String get noRemindersYet => 'Zatím žádné připomínky';

  @override
  String get reminderListExplanation =>
      'Hlídejte si termíny, jako je nájem, dluhy nebo kontrola rozpočtu, ať vám nic neunikne.';

  @override
  String get unmark => 'Zrušit označení';

  @override
  String get markDone => 'Označit jako hotové';

  @override
  String get holdToDeleteMultiline => 'Podržením\nsmažete';

  @override
  String dueNow(String time) {
    return 'Termín právě teď — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnů',
      many: '$days dne',
      few: '$days dny',
      one: '$days den',
    );
    return '$_temp0 po termínu — $time';
  }

  @override
  String todayAt(String time) {
    return 'Dnes $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Zítra $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zbývá $days dnů',
      many: 'Zbývá $days dne',
      few: 'Zbývají $days dny',
      one: 'Zbývá $days den',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Smazat připomínku';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Smazat „$title“?';
  }

  @override
  String get upgradePlanPageTitle => 'Vylepšit tarif';

  @override
  String get upgradeAccountHeading => 'Vylepšit účet';

  @override
  String get inUse => 'Používá se';

  @override
  String expiresOn(String date) {
    return 'Vyprší $date';
  }

  @override
  String get logoutDeviceTooltip => 'Odhlásit toto zařízení';

  @override
  String get logoutDeviceTitle => 'Odhlásit toto zařízení?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'Zařízení $deviceName bude odhlášeno a bude se na něm potřeba znovu přihlásit.\n\nVašich dat se to netýká: peněženky, transakce a rozpočty zůstávají na serveru.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Používaná zařízení: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Dosáhli jste limitu. Před přidáním nového zařízení některé odhlaste.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max peněženek',
      many: '$max peněženky',
      few: '$max peněženky',
      one: '$max peněženku',
    );
    return 'Bezplatný tarif umožňuje nejvýše $_temp0. Pro více potřebujete Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'V bezplatném tarifu nelze vytvářet kategorie výdajů. Dál můžete používat ty vestavěné.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'V bezplatném tarifu nelze vytvářet kategorie výdajů. Vyberte vestavěnou kategorii pro: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Maximální počet zařízení závisí na vašem tarifu.';

  @override
  String get deviceCalculationTitle => 'Jak se zařízení počítají';

  @override
  String get deviceCalculationExplanation =>
      'Každé zařízení se počítá jednou, i když se na něm přihlásíte vícekrát. Odhlášením se místo hned uvolní. Přeinstalovaná aplikace se počítá jako nové zařízení.';

  @override
  String get noDevicesRecordedYet => 'Zatím žádná zařízení';

  @override
  String get pullToReloadHint =>
      'Obnovte stažením dolů. Pokud je seznam stále prázdný, zkuste se znovu přihlásit.';

  @override
  String get currentDeviceBadge => 'Toto zařízení';

  @override
  String lastActive(String label) {
    return 'Aktivita: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices zařízení',
      many: '$maxDevices zařízení',
      few: '$maxDevices zařízení',
      one: '$maxDevices zařízení',
    );
    return 'Dosažen limit: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Vyberte zařízení k odhlášení a toto se pak přihlásí.';

  @override
  String get phoneNumberLabel => 'Telefonní číslo';

  @override
  String get phoneNumberHint => 'Např. 0912345678';

  @override
  String get dateOfBirthLabel => 'Datum narození';

  @override
  String get notSetYet => 'Nenastaveno';

  @override
  String get addressLabel => 'Adresa';

  @override
  String get addressHint => 'Např. Dlouhá 1, Praha 1';

  @override
  String get convertCurrencyTooltip => 'Přepočítat z jiné měny';

  @override
  String get convertCurrencyTitle => 'Přepočet měny';

  @override
  String get convertFromLabel => 'Od';

  @override
  String get convertAmountHint => 'Zadejte částku';

  @override
  String get applyAction => 'Použít';

  @override
  String get checkRateAction => 'Zjistit kurz';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Přepočteno z $amount podle orientačního kurzu.';
  }

  @override
  String get convertHelperNote =>
      'Jde jen o návrh při zadávání částky. Do zůstatků ani součtů se nepromítá automaticky.';

  @override
  String get insightWeekTitle => 'Tento týden a minulý týden';

  @override
  String get insightMonthTitle => 'Tento měsíc a minulý měsíc';

  @override
  String get thisWeekLabel => 'Tento týden';

  @override
  String get lastWeekLabel => 'Minulý týden';

  @override
  String get thisMonthLabel => 'Tento měsíc';

  @override
  String get noPreviousPeriodToCompare =>
      'Za předchozí období zatím nejsou data';

  @override
  String get insightHelpText =>
      'Porovnává příchozí a odchozí peníze ve dvou po sobě jdoucích obdobích. Je jen pro orientaci, zůstatky ani uložené součty neovlivňuje.';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String get displaySection => 'Zobrazení';

  @override
  String get systemSection => 'Systém';

  @override
  String get databaseSection => 'Databáze';

  @override
  String get firstDayOfWeekLabel => 'První den týdne';

  @override
  String get weekdayMonday => 'Pondělí';

  @override
  String get weekdaySunday => 'Neděle';

  @override
  String get moneyDisplayStyleLabel => 'Styl zobrazení částek';

  @override
  String get moneyAbbreviateLabel => 'Zkracovat velké částky';

  @override
  String get moneyShowCurrencyUnitLabel => 'Zobrazovat měnu';

  @override
  String get moneyAlwaysShowDecimalsSection =>
      'Vždy zobrazovat desetinná místa';

  @override
  String get moneyDecimalSeparatorSection => 'Oddělovač desetinných míst';

  @override
  String get moneyNegativeStyleSection => 'Styl kladných a záporných čísel';

  @override
  String get moneyNegativeStyleDefault => 'Výchozí barva';

  @override
  String get moneyNegativeStyleSign => 'Znaménko +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Závorky ( )';

  @override
  String get dateFormatLabel => 'Formát data';

  @override
  String get overviewDisplayModeLabel => 'Režim přehledu';

  @override
  String get chooseOverviewDisplayMode => 'Vyberte režim zobrazení';

  @override
  String get overviewModeMoneyInOut => 'Příchozí/Odchozí';

  @override
  String get overviewModeBalance => 'Počáteční/konečný zůstatek';

  @override
  String get openingBalanceLabel => 'Počáteční zůstatek';

  @override
  String get closingBalanceLabel => 'Konečný zůstatek';

  @override
  String get todayAllowance => 'Dnes můžete utratit';

  @override
  String get todayAllowanceOver => 'Nad rozpočtem tohoto měsíce';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'zbývá $days dnů',
      many: 'zbývá $days dne',
      few: 'zbývají $days dny',
      one: 'zbývá $days den',
    );
    return 'Podle měsíčních rozpočtů, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Měsíční limity';

  @override
  String periodLimitTitle(String period) {
    return 'Limity: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zbývá $days dnů',
      many: 'Zbývá $days dne',
      few: 'Zbývají $days dny',
      one: 'Zbývá $days den',
    );
    return '$_temp0, $amount na den';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zbývá $days dnů',
      many: 'Zbývá $days dne',
      few: 'Zbývají $days dny',
      one: 'Zbývá $days den',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Měsíčně';

  @override
  String get budgetGroupOther => 'Jiná období';

  @override
  String budgetOverBy(String amount) {
    return 'Překročeno o $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Zbývá $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limit $amount';
  }

  @override
  String get budgetProjected => 'Odhad';

  @override
  String get noBudgetsForFilter => 'Žádné rozpočty pro tento typ období';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Rozpočet $name: zbývá $left, po této transakci $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Rozpočet $name: zbývá $left, touto transakcí ho překročíte o $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Rozpočet $name je už překročen o $over';
  }

  @override
  String get filterAll => 'Vše';

  @override
  String get filterExpense => 'Výdaje';

  @override
  String get filterIncome => 'Příjmy';

  @override
  String get filterDebt => 'Dluhy';

  @override
  String get filterTransfer => 'Převod';

  @override
  String get noTransactionsOfType =>
      'V tomto období nejsou transakce tohoto typu';

  @override
  String get moneyDifference => 'Rozdíl';

  @override
  String get otherCategory => 'Ostatní';

  @override
  String get accountGroupMoney => 'Moje peníze';

  @override
  String get accountGroupSecurity => 'Zabezpečení a nastavení';

  @override
  String get freePlanShort => 'Zdarma';

  @override
  String get yesterdayShort => 'Včera';

  @override
  String get todayShort => 'Dnes';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get themeSystem => 'Systém';

  @override
  String get forgotPassword => 'Zapomněli jste heslo?';

  @override
  String get forgotPasswordTitle => 'Zapomenuté heslo';

  @override
  String get forgotPasswordIntro =>
      'Zadejte e-mail, se kterým jste se registrovali. Pošleme vám odkaz k nastavení nového hesla.';

  @override
  String get sendResetLink => 'Odeslat odkaz';

  @override
  String get backToLogin => 'Zpět na přihlášení';

  @override
  String get resendResetLink => 'Nic nepřišlo? Odeslat znovu';

  @override
  String get resetLinkSentTitle => 'Zkontrolujte schránku';

  @override
  String resetLinkSentMessage(String email) {
    return 'Pokud je adresa $email registrovaná, odkaz dorazí během pár minut. Zkontrolujte i složku se spamem.';
  }

  @override
  String get deleteAccount => 'Smazat účet';

  @override
  String get deleteForever => 'Smazat navždy';

  @override
  String get deleteAccountWarningTitle => 'Tuto akci nelze vrátit';

  @override
  String get deleteAccountWarning =>
      'Všechny vaše peněženky, transakce, rozpočty, cíle, připomínky i současný tarif se smažou ze serveru i z tohoto zařízení. Chcete-li si nechat kopii, nejprve exportujte CSV.';

  @override
  String get deleteAccountPasswordHint => 'Potvrďte zadáním hesla';

  @override
  String get deleteAccountGoogleHint =>
      'Registrovali jste se přes Google a nemáte heslo?';

  @override
  String get confirmWithGoogle => 'Potvrdit přes Google';

  @override
  String get deleteAccountConfirmTitle => 'Smazat tento účet?';

  @override
  String get deleteAccountConfirmMessage =>
      'Všechna data se ihned odstraní a nelze je obnovit.';

  @override
  String get newCategory => 'Nová kategorie';

  @override
  String get parentCategoryLabel => 'Nadřazená kategorie';

  @override
  String get noParentCategory => 'Žádná';

  @override
  String get futureTransactionHint =>
      'Naplánováno: zůstatek se změní až v tento den.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Zahrnuje výdaje v podkategoriích: $names';
  }

  @override
  String get addCategory => 'Přidat kategorii';

  @override
  String get editCategory => 'Upravit kategorii';

  @override
  String get categoryNameHint => 'Název kategorie';

  @override
  String get categoryGroupLabel => 'Skupina';

  @override
  String get chooseCategoryGroup => 'Vyberte skupinu';

  @override
  String get chooseIcon => 'Vyberte ikonu';

  @override
  String get iconGroupFamily => 'Rodina';

  @override
  String get iconGroupMoney => 'Peníze';

  @override
  String get iconLabel => 'Ikona';

  @override
  String get myCategoriesSection => 'Vlastní';

  @override
  String get systemCategoriesSection => 'Vestavěné';

  @override
  String get noCustomCategories =>
      'Zatím nemáte vlastní kategorie. Klepnutím nějakou přidáte.';

  @override
  String get categoryHidden => 'Skryté';

  @override
  String get hideCategory => 'Skrýt';

  @override
  String get showCategory => 'Znovu zobrazit';

  @override
  String deleteCategoryTitle(String name) {
    return 'Smazat kategorii $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Vašich transakcí ani rozpočtů se to netýká. Používanou kategorii lze jen skrýt, ne smazat.';

  @override
  String get accountGroupInfo => 'Informace';

  @override
  String get contactUs => 'Kontaktujte nás';

  @override
  String get registerAgreement =>
      'Vytvořením účtu souhlasíte s [Podmínkami používání] a [Zásadami ochrany soukromí].';

  @override
  String get termsOfUse => 'Podmínky používání';

  @override
  String get privacyPolicy => 'Zásady ochrany soukromí';

  @override
  String get openSourceLicenses => 'Licence open source';

  @override
  String get aboutDescription =>
      'Sledujte výdaje, peněženky, rozpočty a cíle spoření.';

  @override
  String get faqCurrencyQ => 'Proč se moje peněženka v USD nepřičítá k součtu?';

  @override
  String get faqCurrencyA =>
      'Každá měna se počítá zvlášť a nikdy se nepřepočítává. Kurzy se mění každý den, takže společný součet by nebyl skutečným zůstatkem.';

  @override
  String get faqFutureQ => 'Počítají se budoucí transakce do rozpočtu?';

  @override
  String get faqFutureA =>
      'Zatím ne. Transakce zapsaná dopředu se počítá jako utracená, až nastane její datum.';

  @override
  String get faqAllowanceQ => 'Jak se počítá „Dnes můžete utratit“?';

  @override
  String get faqAllowanceA =>
      'Je to zbytek měsíčního rozpočtu vydělený počtem zbývajících dnů včetně dneška. Pokud nemáte měsíční rozpočet, karta se nezobrazuje.';

  @override
  String get faqOfflineQ => 'Můžu aplikaci používat offline?';

  @override
  String get faqOfflineA =>
      'Ano, pro peněženky, transakce a rozpočty: odešlou se, až budete zase online. Kategorie, připomínky a opakované transakce vyžadují připojení.';

  @override
  String get faqCategoryQ => 'Proč nemůžu smazat kategorii?';

  @override
  String get faqCategoryA =>
      'Kategorii použitou v transakci, rozpočtu nebo opakovaném pravidle lze jen skrýt. Při výběru se už nezobrazí, ale historie zůstane zachována.';

  @override
  String get faqDeviceQ => 'Přijdu o data, když změním telefon?';

  @override
  String get faqDeviceA =>
      'Ne. Přihlaste se stejným účtem a data se stáhnou automaticky. Nejprve ale otevřete aplikaci online na starém telefonu, aby se odeslaly záznamy pořízené offline.';

  @override
  String get comingSoon => 'Již brzy';

  @override
  String get plansComingSoonMessage =>
      'Tyto tarify se teprve připravují a zatím je nelze koupit. Vše v bezplatné verzi funguje jako dosud.';

  @override
  String get transactionTypeLabel => 'Typ transakce';

  @override
  String get categoryTypeLabel => 'Typ kategorie';

  @override
  String get clearFilter => 'Zrušit filtr';

  @override
  String get shareWallet => 'Sdílet peněženku';

  @override
  String get inviteByEmail => 'Pozvat e-mailem';

  @override
  String get shareWalletExplanation =>
      'Pozvaní lidé musí pozvánku přijmout, teprve pak peněženku uvidí. Uvidí všechny její transakce a názvy kategorií, které jste vytvořili. Upravit nebo smazat peněženku a zvát další můžete jen vy.';

  @override
  String get shareWaiting => 'Čeká na přijetí';

  @override
  String get permissionView => 'Jen zobrazení';

  @override
  String get permissionWrite => 'Může přidávat transakce';

  @override
  String get permissionViewDescription =>
      'Vidí zůstatek a transakce, ale nemůže nic měnit.';

  @override
  String get permissionWriteDescription =>
      'Může přidávat transakce a upravovat nebo mazat ty vlastní.';

  @override
  String get removeMember => 'Odebrat z peněženky';

  @override
  String get cancelInvitation => 'Zrušit pozvánku';

  @override
  String get shareEmptyTitle => 'Tuto peněženku zatím nesdílíte';

  @override
  String get shareEmptyHint =>
      'Pozvěte někoho e-mailem a veďte peněženku společně.';

  @override
  String get inviteEmailHint => 'E-mail zvané osoby';

  @override
  String get inviteExplanation =>
      'Dostane e-mail a pozvánku uvidí v aplikaci po přihlášení přesně tímto e-mailem. Pokud nemá účet, uvidí ji po registraci s tímto e-mailem.';

  @override
  String get sendInvitation => 'Odeslat pozvánku';

  @override
  String get walletInvitations => 'Pozvánky do peněženek';

  @override
  String get noInvitationsTitle => 'Žádné pozvánky';

  @override
  String get noInvitationsHint =>
      'Když vás někdo pozve ke sdílení peněženky, objeví se to tady.';

  @override
  String get declineInvitation => 'Odmítnout';

  @override
  String get acceptInvitation => 'Přijmout';

  @override
  String get sharedWithMe => 'Sdílené s vámi';

  @override
  String get walletOwnerLabel => 'Vlastník';

  @override
  String get yourPermissionLabel => 'Vaše oprávnění';

  @override
  String get leaveWallet => 'Opustit tuto peněženku';

  @override
  String get readOnlyTransactionNote =>
      'Tuto transakci si můžete jen zobrazit.';

  @override
  String changePermissionTo(String permission) {
    return 'Změnit na: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name už tuto peněženku neuvidí. Transakce přidané touto osobou zůstanou.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Pozvánka odeslaná na $email přestane platit.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Zve vás $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Čeká: $count';
  }

  @override
  String get walletEventsShared =>
      'Lidé, kteří sdílejí peněženku, vidí i události k ní přiřazené.';

  @override
  String walletOfOwner(String name) {
    return 'Vlastník: $name';
  }

  @override
  String recordedBy(String name) {
    return 'přidáno uživatelem $name';
  }

  @override
  String get recordedByMe => 'Přidali jste vy';

  @override
  String get recorder => 'Přidal(a)';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Peněženku $wallet už neuvidíte. Vámi přidané transakce zůstanou v peněžence uživatele $owner.';
  }

  @override
  String get verifyEmail => 'Ověřit e-mail';

  @override
  String get emailNotVerified => 'Neověřeno';

  @override
  String get wrongEmailGoBack => 'Špatný e-mail? Vraťte se a opravte ho';

  @override
  String get verifyEmailReason =>
      'Pozvánky do peněženek se posílají e-mailem, takže aplikace potřebuje vědět, že je adresa vaše.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Ověřte e-mail a zobrazí se pozvánky';

  @override
  String verificationCodeSent(String email) {
    return 'Na $email jsme poslali 6místný kód. Platí 15 minut. Zkontrolujte i složku se spamem.';
  }

  @override
  String get resendCode => 'Odeslat kód znovu';

  @override
  String resendCodeIn(int seconds) {
    return 'Odeslat kód znovu za $seconds s';
  }

  @override
  String get confirmCode => 'Ověřit';

  @override
  String get appLock => 'Zámek aplikace';

  @override
  String get appLockWithPin => 'Zamknout PINem';

  @override
  String get appLockOn => 'Zapnuto';

  @override
  String get appLockOff => 'Vypnuto';

  @override
  String get appLockExplain =>
      'Aplikace se zamkne při dalším otevření nebo když ji opustíte na 30 sekund a déle. Odhlášením se zámek vypne.';

  @override
  String get unlockWithBiometrics => 'Odemykat otiskem prstu nebo obličejem';

  @override
  String get biometricReason => 'Potvrďte svou totožnost a otevřete aplikaci';

  @override
  String get changePin => 'Změnit PIN';

  @override
  String get createPin => 'Vytvořit PIN';

  @override
  String get createPinHint => 'Zvolte číslice, které znáte jen vy';

  @override
  String get repeatPin => 'Zopakujte PIN';

  @override
  String get repeatPinHint => 'Zadejte znovu stejné číslice';

  @override
  String get useFourDigitPin => 'Použít čtyřmístný PIN';

  @override
  String get useSixDigitPin => 'Použít šestimístný PIN';

  @override
  String get enterPin => 'Zadejte PIN';

  @override
  String get enterCurrentPin => 'Zadejte současný PIN';

  @override
  String get wrongPin => 'Nesprávný PIN';

  @override
  String get pinMismatch => 'PINy se neshodují. Začněte znovu.';

  @override
  String get pinTooEasy => 'Tento PIN lze příliš snadno uhodnout. Zvolte jiný.';

  @override
  String get pinErase => 'Smazat jednu číslici';

  @override
  String get forgotPin => 'Zapomenutý PIN';

  @override
  String get forgotPinExplain =>
      'Budete odhlášeni. Znovu se přihlaste a nastavte nový PIN. Data v tomto zařízení zůstanou.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekund',
      many: '$seconds sekundy',
      few: '$seconds sekundy',
      one: '$seconds sekundu',
    );
    return 'Příliš mnoho chybných pokusů. Zkuste to znovu za $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Zadané číslice: $count z $total';
  }

  @override
  String get debtBook => 'Kniha dluhů';

  @override
  String get addDebt => 'Přidat dluh';

  @override
  String get debtOwedToMe => 'Dluží mi';

  @override
  String get debtIOwe => 'Dlužím';

  @override
  String get debtSettled => 'Vyrovnáno';

  @override
  String get debtTheyOweMe => 'Ještě mi dluží';

  @override
  String get debtIOweThem => 'Ještě dlužím';

  @override
  String get debtCollect => 'Zapsat přijatou splátku';

  @override
  String get debtRepay => 'Zapsat splátku';

  @override
  String get debtSetReminder => 'Nastavit připomínku';

  @override
  String get debtPerson => 'Dlužník/věřitel';

  @override
  String get debtPersonHint => 'Zadejte jméno';

  @override
  String debtSamePerson(String name) {
    return 'Použít jméno, které už je v knize dluhů: $name';
  }

  @override
  String get debtRename => 'Přejmenovat nebo sloučit';

  @override
  String debtMergeWith(String target) {
    return 'Sloučit: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Přejmenovat $source na $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Všechny půjčky a splátky pod jménem $source dostanou nové jméno.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Všechny půjčky a splátky pod jménem $source se přesunou pod jméno $target. Slučte je jen tehdy, pokud jde o stejnou osobu, protože to nelze vrátit zpět.';
  }

  @override
  String get debtDueDate => 'Splatnost';

  @override
  String get debtNoDueDate => 'Bez splatnosti';

  @override
  String get debtClearDueDate => 'Zrušit splatnost';

  @override
  String get debtDueToday => 'Splatné dnes';

  @override
  String get debtUnnamed => 'Beze jména';

  @override
  String get debtUnnamedHint =>
      'Přidejte jméno, aby se zahrnulo do knihy dluhů';

  @override
  String get debtNotCountedYet => 'nadcházející, zatím nezapočítáno';

  @override
  String get debtPersonEmpty => 'Tady už nic nezbývá.';

  @override
  String get debtBookEmpty =>
      'Zatím žádné dluhy. Zapište půjčené nebo vypůjčené peníze se jménem a aplikace bude hlídat, kolik zbývá.';

  @override
  String get debtBookExplain =>
      'Zůstatky vycházejí z transakcí typu Dluhy, které mají jméno. Když se část vrátí, zapište splátku se stejným jménem. Úroky zapisujte jako samostatný příjem nebo výdaj.';

  @override
  String debtDueOn(String date) {
    return 'Splatnost $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnů po splatnosti',
      many: '$days dne po splatnosti',
      few: '$days dny po splatnosti',
      one: '$days den po splatnosti',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dluhů beze jména',
      many: '$count dluhu beze jména',
      few: '$count dluhy beze jména',
      one: '$count dluh beze jména',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Vybrat od: $name ($amount)';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Splatit: $name ($amount)';
  }

  @override
  String get quickEntry => 'Rychlý zápis';

  @override
  String get quickEntryHint => 'např. káva 65';

  @override
  String get quickEntryExamples =>
      'Napište řádek s částkou a aplikace vybere kategorii:\n• oběd 180 včera\n• benzin 900 v pondělí\n• půjčeno Petr 500';

  @override
  String get quickEntryNoAmount => 'Zatím bez částky';

  @override
  String get quickEntryEditMore => 'Upravit více';

  @override
  String get quickEntryDate => 'Datum';

  @override
  String get importFile => 'Import z CSV/Excel';

  @override
  String get importIntro => 'Přeneste transakce z jiné aplikace nebo tabulky.';

  @override
  String get importHelp =>
      'Soubor .xlsx nebo .csv se sloupcem data a sloupcem částky. Použijí se i sloupce kategorie, peněženky a poznámky, pokud tam jsou.\n\nPřed importem vše zkontrolujete a hned po něm ho můžete vrátit zpět.';

  @override
  String get importChooseFile => 'Vybrat soubor';

  @override
  String get importOtherFile => 'Vybrat jiný soubor';

  @override
  String get importNeedWallet =>
      'Před importem vytvořte alespoň jednu peněženku.';

  @override
  String get importColumns => 'Sloupce v souboru';

  @override
  String get importColumnsMissing =>
      'Určete, které sloupce obsahují datum a částku.';

  @override
  String get importColumnNone => 'Žádná';

  @override
  String get importFieldDate => 'Datum';

  @override
  String get importFieldAmount => 'Částka';

  @override
  String get importFieldMoneyIn => 'Příchozí';

  @override
  String get importFieldMoneyOut => 'Odchozí';

  @override
  String get importFieldType => 'Typ (příjem/výdaj)';

  @override
  String get importFieldCategory => 'Kategorie';

  @override
  String get importFieldWallet => 'Peněženka';

  @override
  String get importFieldCurrency => 'Měna';

  @override
  String get importFieldNote => 'Poznámka';

  @override
  String get importFieldPerson => 'Dlužník/věřitel';

  @override
  String get importFieldDueDate => 'Splatnost';

  @override
  String get importWallets => 'Importovat do peněženky';

  @override
  String get importWalletUnnamed => 'Všechny transakce';

  @override
  String get importCategories => 'Kategorie, které v aplikaci zatím nejsou';

  @override
  String get importCategoryUnnamed => 'Kategorie neuvedena';

  @override
  String get importSimilarNames => 'Podobná jména';

  @override
  String get importSimilarNamesHelp =>
      'Zapněte, pokud jde o stejnou osobu, aby ji kniha dluhů nerozdělila na dvě.';

  @override
  String importRecordAs(String name, String target) {
    return 'Zapsat $name jako $target';
  }

  @override
  String get importKeepBalance => 'Zachovat zůstatky peněženek';

  @override
  String get importKeepBalanceHelp =>
      'Zapněte, pokud jsou zůstatky už správné: aplikace přidá před první transakci jednu úpravu. U nové prázdné peněženky vypněte.';

  @override
  String get importBalanceAfter => 'Zůstatek po importu';

  @override
  String get importSample => 'Náhled';

  @override
  String get importNothing => 'Žádné nové transakce k importu.';

  @override
  String get importTransfersNote =>
      'Převody se ukládají jako úpravy zůstatku, ne jako příjem nebo výdaj.';

  @override
  String get importUndo => 'Vrátit zpět';

  @override
  String get importUndone => 'Vráceno zpět. Nově vytvořené kategorie zůstaly.';

  @override
  String get importFinish => 'Hotovo';

  @override
  String get importNoGroup =>
      'Skupiny kategorií ještě nejsou načteny. Připojte se k internetu a zkuste to znovu.';

  @override
  String importCategoryNew(String name) {
    return 'Vytvořit „$name“';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcí',
      many: '$count transakce',
      few: '$count transakce',
      one: '$count transakce',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count řádků',
      many: '$count řádku',
      few: '$count řádky',
      one: '$count řádek',
    );
    return 'Nepodařilo se importovat $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Řádek $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přeskočeno $count transakcí, které už jsou',
      many: 'Přeskočeno $count transakce, které už jsou',
      few: 'Přeskočeny $count transakce, které už jsou',
      one: 'Přeskočena $count transakce, která už je',
    );
    return '$_temp0 ve vašich záznamech.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcí',
      many: '$count transakce',
      few: '$count transakce',
      one: '$count transakci',
    );
    return 'Importovat $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importováno $count transakcí',
      many: 'Importováno $count transakce',
      few: 'Importovány $count transakce',
      one: 'Importována $count transakce',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcí',
      many: '$count transakce',
      few: '$count transakce',
      one: '$count transakce',
    );
    return '$_temp0, $from až $to';
  }

  @override
  String get events => 'Události';

  @override
  String get eventAdd => 'Přidat událost';

  @override
  String get eventNew => 'Nová událost';

  @override
  String get eventEdit => 'Upravit událost';

  @override
  String get eventEmpty => 'Zatím žádné události';

  @override
  String get eventExplanation =>
      'Seskupte příjmy a výdaje jedné příležitosti, třeba cesty nebo svatby, a zjistěte, kolik stála.';

  @override
  String get eventRunning => 'Probíhající';

  @override
  String get eventFinished => 'Ukončené';

  @override
  String get eventLoadFailed => 'Události se nepodařilo načíst';

  @override
  String get eventName => 'Název události';

  @override
  String get eventNameHint => 'Například: Cesta do Da Nangu';

  @override
  String get eventStart => 'Datum začátku';

  @override
  String get eventEnd => 'Datum ukončení';

  @override
  String get eventNoEnd => 'Nenastaveno';

  @override
  String get eventWallet => 'Peněženka';

  @override
  String get eventAllWallets => 'Všechny moje peněženky';

  @override
  String get eventEndBeforeStart =>
      'Datum konce nesmí být dřív než datum začátku.';

  @override
  String eventFromDate(String date) {
    return 'Z: $date';
  }

  @override
  String get eventSpent => 'Utraceno';

  @override
  String get eventReceived => 'Přijato';

  @override
  String get eventNothingYet => 'Žádné transakce';

  @override
  String get eventNoTransactions =>
      'Zatím žádné transakce. Vyberte tuto událost v části Další podrobnosti při přidávání transakce, nebo zapněte cestovní režim a vybere se sama.';

  @override
  String get eventNone => 'Bez události';

  @override
  String get eventChoose => 'Vyberte událost';

  @override
  String get eventDeleteTitle => 'Smazat událost';

  @override
  String eventDeleteMessage(String name) {
    return 'Smazat „$name“? Transakce zůstanou ve vašich záznamech.';
  }

  @override
  String get travelMode => 'Cestovní režim';

  @override
  String get travelModeHelp =>
      'Nové transakce se automaticky zařadí do této události. Po jejím skončení se režim vypne.';

  @override
  String get travelModeOn => 'Zapnuto';

  @override
  String get moreDetails => 'Další podrobnosti';

  @override
  String get excludeFromReport => 'Vyloučit z reportu';

  @override
  String get excludeFromReportHelp =>
      'Dál mění zůstatek peněženky, ale nepočítá se do příjmů, výdajů, rozpočtů ani reportů.';

  @override
  String get excludedIncomeRow => 'Příjmy vyloučené z reportu';

  @override
  String get excludedExpenseRow => 'Výdaje vyloučené z reportu';

  @override
  String get transferFee => 'Poplatek za převod';

  @override
  String get transferFeeAdd => 'Přidat poplatek';

  @override
  String get transferFeeHelp =>
      'Poplatek se zapíše jako samostatný výdaj ve zdrojové peněžence.';

  @override
  String get transferFeeCategory => 'Kategorie poplatku';

  @override
  String get transferFeeNote => 'Poplatek za převod';

  @override
  String suggestedCategory(String name) {
    return 'Návrh: $name';
  }

  @override
  String get walletTypeCredit => 'Kreditní karta';

  @override
  String get walletTypeCreditSubtitle =>
      'Sledujte limit, dluh a datum splatnosti';

  @override
  String get creditLimit => 'Úvěrový limit';

  @override
  String get creditOwed => 'Dlužná částka';

  @override
  String get creditOwedAtStart => 'Počáteční dlužná částka';

  @override
  String get creditOwedHelp =>
      'Zadejte zůstatek z posledního výpisu. Každý výdaj kartou dluh zvýší, převod peněz na kartu ho splácí.';

  @override
  String get creditAvailable => 'Dostupný úvěr';

  @override
  String get statementDay => 'Den výpisu';

  @override
  String get paymentDueDay => 'Den splatnosti';

  @override
  String dayOfEveryMonth(int day) {
    return '$day. den každého měsíce';
  }

  @override
  String get dayOfMonthNote =>
      'V měsících, kde tento den není, se použije poslední den měsíce.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'za $days dnů',
      many: 'za $days dne',
      few: 'za $days dny',
      one: 'zítra',
      zero: 'dnes',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'splatné za $days dní',
      many: 'splatné za $days dne',
      few: 'splatné za $days dny',
      one: 'splatné zítra',
      zero: 'splatné dnes',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Dlužíte $amount';
  }

  @override
  String get nextDueDate => 'Další splatnost';

  @override
  String get payCredit => 'Splatit kartu';

  @override
  String get archived => 'Archivováno';

  @override
  String get archiveWallet => 'Archivovat peněženku';

  @override
  String get unarchiveWallet => 'Znovu používat tuto peněženku';

  @override
  String archiveWalletTitle(String name) {
    return 'Archivovat peněženku $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Peněženka zmizí z výběrů a přestane se počítat do celkového zůstatku. Dřívější transakce zůstanou v záznamech a reportech.\n\nOpakované transakce této peněženky se vypnou. Pokud ji začnete znovu používat, budete je muset sami zapnout.';

  @override
  String get archivedWalletNote =>
      'Tato peněženka je archivovaná, takže do ní nelze přidávat transakce.';

  @override
  String get walletEditHint =>
      'Pořadí změníte tažením za úchyt vlevo. Vypnutím přepínače peněženku vynecháte ze součtu.';

  @override
  String get walletCategories => 'Kategorie peněženky';

  @override
  String get walletCategoriesAll => 'Používají se všechny kategorie';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategorií vypnuto',
      many: '$count kategorie vypnuto',
      few: '$count kategorie vypnuty',
      one: '$count kategorie vypnuta',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Vypnuté kategorie se při přidávání transakcí do této peněženky nezobrazí. Dřívější transakce a reporty se nezmění.';

  @override
  String get turnAllOn => 'Zapnout vše';

  @override
  String get turnAllOff => 'Vypnout vše';

  @override
  String get categoryWallets => 'Peněženky, které ji používají';

  @override
  String get categoryWalletsHelp =>
      'Když kategorii pro peněženku vypnete, při přidávání transakcí do ní se nezobrazí. Dřívější transakce a reporty se nezmění.';

  @override
  String get mergeCategory => 'Sloučit s jinou';

  @override
  String get mergeAction => 'Sloučit';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Sloučit $source do $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcí se přesune',
      many: '$count transakce se přesune',
      few: '$count transakce se přesunou',
      one: '$count transakce se přesune',
    );
    return '$_temp0 do $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count podkategorií se přesune',
      many: '$count podkategorie se přesune',
      few: '$count podkategorie se přesunou',
      one: '$count podkategorie se přesune',
    );
    return '$_temp0 do $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozpočtů se přesune',
      many: '$count rozpočtu se přesune',
      few: '$count rozpočty se přesunou',
      one: '$count rozpočet se přesune',
    );
    return '$_temp0 do $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozpočtů se odstraní',
      many: '$count rozpočtu se odstraní',
      few: '$count rozpočty se odstraní',
      one: '$count rozpočet se odstraní',
    );
    return '$_temp0, protože $target už na toto období rozpočet má.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Kategorie $source se smaže. Tuto akci nelze vrátit.';
  }

  @override
  String get noMergeTarget =>
      'Není tu žádná kategorie stejného typu, se kterou by šlo sloučit.';

  @override
  String get sortCategories => 'Řadit';

  @override
  String get sortByName => 'Podle názvu';

  @override
  String get sortByFrequency => 'Nejpoužívanější';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transakcí',
      many: '$countString transakce',
      few: '$countString transakce',
      one: '$countString transakce',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Zůstatek na konci dne';

  @override
  String get viewMode => 'Zobrazit jako';

  @override
  String get viewByTransaction => 'Podle transakcí';

  @override
  String get viewByCategory => 'Podle kategorií';

  @override
  String get viewCalendar => 'Kalendář';

  @override
  String get calendarTitle => 'Kalendář transakcí';

  @override
  String get calendarDayEmpty => 'V tento den nejsou žádné transakce.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Buňky dnů ukazují jen $currency. Klepnutím na den zobrazíte všechny transakce.';
  }

  @override
  String get advancedSearch => 'Pokročilé hledání';

  @override
  String get searchResults => 'Výsledky hledání';

  @override
  String get searchResetFilters => 'Obnovit výchozí';

  @override
  String get allCategoriesOption => 'Všechny kategorie';

  @override
  String get amountFrom => 'Částka od';

  @override
  String get amountTo => 'Částka do';

  @override
  String get anyDate => 'Jakákoli';

  @override
  String get amountRangeInvalid => 'Dolní částka nesmí být vyšší než horní.';

  @override
  String get searchNothingFound =>
      'Žádné odpovídající transakce. Zkuste méně podmínek.';

  @override
  String get searchTotalsNote =>
      'Příchozí a odchozí peníze nezahrnují převody, úpravy zůstatku ani transakce vyloučené z reportů.';

  @override
  String get duplicateTitle => 'Duplikovat transakci';

  @override
  String get duplicateNotCopied => 'Fotky a datum splatnosti se nekopírují.';

  @override
  String get duplicateEditFirst => 'Před uložením upravit';

  @override
  String get duplicateDone => 'Transakce zduplikována';

  @override
  String duplicateDoneOn(String date) {
    return 'Datum nové transakce je $date.';
  }

  @override
  String get viewAction => 'Zobrazit';

  @override
  String get previousDay => 'Předchozí den';

  @override
  String get nextDay => 'Další den';

  @override
  String get photos => 'Fotky';

  @override
  String photosHelp(int max) {
    return 'Účtenky, faktury... maximální počet fotek: $max.';
  }

  @override
  String get addPhoto => 'Přidat fotku';

  @override
  String get removePhoto => 'Odebrat fotku';

  @override
  String get takePhoto => 'Vyfotit';

  @override
  String get chooseFromLibrary => 'Vybrat z galerie';

  @override
  String get photoOpenFailed =>
      'Fotoaparát ani galerii se nepodařilo otevřít. Zkontrolujte oprávnění aplikace v nastavení zařízení.';

  @override
  String photoUnsupported(int size) {
    return 'Tuto fotku nelze použít. Vyberte JPG, PNG nebo WebP do $size MB.';
  }

  @override
  String get photoLoadFailed => 'Fotka se nenačetla';

  @override
  String photoCounter(int index, int total) {
    return 'Fotka $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Rozpočet zahrnuje';

  @override
  String get budgetScopeTotalHelp => 'Všechny výdaje v období';

  @override
  String get budgetScopeCategoriesHelp =>
      'Jedna nebo více kategorií se společným limitem';

  @override
  String get remainingCategories => 'Zbývající kategorie';

  @override
  String get budgetScopeRemainingHelp =>
      'Výdaje v kategoriích bez vlastního rozpočtu na stejné období';

  @override
  String doneWithCount(int count) {
    return 'Hotovo ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Zahrnuto v: $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Rozpočet „$name“ na období $range už existuje. Upravte ho, nebo vyberte jiné kategorie či jiné období.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names a další ($count)';
  }

  @override
  String get finishedBudgets => 'Ukončené rozpočty';

  @override
  String get noFinishedBudgets =>
      'Zatím žádné ukončené rozpočty. Objeví se tady po skončení svého období.';

  @override
  String get firstDayOfMonthLabel => 'První den měsíce';

  @override
  String get firstDayOfMonthHelp =>
      'Zvolte den výplaty, aby „tento měsíc“ trval od tohoto dne do dne před ním v dalším měsíci. Platí pro přehled, transakce, reporty a nové rozpočty v tomto zařízení. Stávající rozpočty si období ponechají.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Průměr za předchozích $count měsíců',
      many: 'Průměr za předchozích $count měsíce',
      few: 'Průměr za předchozí $count měsíce',
      one: 'Průměr za předchozí měsíc',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Předchozí měsíc';

  @override
  String get byMemberTitle => 'Podle členů';

  @override
  String get byMemberMe => 'Vy';

  @override
  String get bills => 'Účty k zaplacení';

  @override
  String get billAdd => 'Přidat účet k zaplacení';

  @override
  String get billEdit => 'Upravit účet k zaplacení';

  @override
  String get billEmpty => 'Zatím žádné účty k zaplacení';

  @override
  String get billExplanation =>
      'Elektřina, voda, internet, školné... Připomeneme vám splatnost a výdaj se zapíše, až klepnete na Zaplatit.';

  @override
  String get billOverdue => 'Po termínu';

  @override
  String get billDueSoon => 'Splatné do 7 dnů';

  @override
  String get billLater => 'Nadcházející';

  @override
  String get billFinished => 'Dokončené';

  @override
  String get billPay => 'Zaplatit';

  @override
  String get billSkip => 'Přeskočit toto období';

  @override
  String billSkipTitle(String date) {
    return 'Přeskočit období $date?';
  }

  @override
  String get billSkipMessage =>
      'Účet se posune do dalšího období a žádný výdaj se nezapíše.';

  @override
  String get billFinish => 'Ukončit účet';

  @override
  String get billResume => 'Obnovit účet';

  @override
  String get billDeleteTitle => 'Smazat účet k zaplacení?';

  @override
  String billDeleteMessage(String name) {
    return 'Smazat „$name“? Už zapsané platby zůstanou v transakcích.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Splatnost $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnů',
      many: '$days dne',
      few: '$days dny',
      one: '$days den',
    );
    return '$_temp0 po termínu';
  }

  @override
  String billLastPaid(String date) {
    return 'Poslední dokončené období: $date';
  }

  @override
  String get billFirstDue => 'První splatnost';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count účtů',
      many: '$count účtu',
      few: '$count účty',
      one: '$count účet',
    );
    return '$_temp0 k zaplacení';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, připomene zaplacení $amount ($category) z peněženky $wallet. Částku můžete při každé platbě změnit.';
  }

  @override
  String billActionFailed(String message) {
    return 'Nepovedlo se: $message';
  }

  @override
  String get exportFile => 'Export do CSV/Excel';

  @override
  String get exportTitle => 'Exportovat transakce';

  @override
  String get exportRange => 'Časové rozmezí';

  @override
  String get exportAllTime => 'Celé období';

  @override
  String get exportLastMonth => 'Minulý měsíc';

  @override
  String get exportThisYear => 'Tento rok';

  @override
  String get exportCustomRange => 'Vlastní';

  @override
  String get exportType => 'Typ transakce';

  @override
  String get exportAllTypes => 'Vše';

  @override
  String get exportFormat => 'Formát';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcí',
      many: '$count transakce',
      few: '$count transakce',
      one: '$count transakce',
    );
    return 'K exportu: $_temp0.';
  }

  @override
  String get exportNothing => 'Výběru neodpovídají žádné transakce.';

  @override
  String get exportTypeNote =>
      'Převody a úpravy zůstatku jsou zahrnuty jen při volbě „Vše“.';

  @override
  String get exportOfflineNote =>
      'Jste offline, takže soubor obsahuje jen data uložená v tomto zařízení.';

  @override
  String get exportAction => 'Exportovat';

  @override
  String exportFailed(String message) {
    return 'Export se nezdařil: $message';
  }

  @override
  String get widgetAdd => 'Přidat transakci';

  @override
  String get agree => 'Souhlasím';

  @override
  String get send => 'Odeslat';

  @override
  String get skip => 'Přeskočit';

  @override
  String get viewPlans => 'Zobrazit tarify';

  @override
  String get aiUnavailable =>
      'Tato funkce není dostupná. Zkontrolujte připojení a zkuste to později.';

  @override
  String get aiNeedsPremium =>
      'Skenování účtenek a asistent AI vyžadují tarif Premium.';

  @override
  String get aiConsentTitle => 'Odesílání dat službě AI';

  @override
  String get aiConsentBody =>
      'Aby tato funkce fungovala, aplikace posílá naskenované fotky účtenek, vaše dotazy a související údaje z vašich záznamů (částky, kategorie, poznámky, názvy peněženek, jména lidí, kterým dlužíte nebo půjčujete) službě AI Claude, kterou provozuje Anthropic v USA.\n\nServer aplikace konverzaci neukládá. Anthropic může data uchovávat až 30 dnů.\n\nKdykoli to můžete vypnout v Nastavení.';

  @override
  String get aiConsentSetting => 'Odesílat data AI';

  @override
  String get aiConsentOn => 'Povoleno';

  @override
  String get aiConsentOff => 'Nepovoleno';

  @override
  String get aiConsentRevoke =>
      'Skenování účtenek a asistent přestanou fungovat, dokud znovu neudělíte souhlas.';

  @override
  String get turnOff => 'Vypnout';

  @override
  String get scanReceipt => 'Skenovat účtenku';

  @override
  String get readingReceipt => 'Čtení účtenky...';

  @override
  String get receiptNoAmount =>
      'Částku na účtence nelze přečíst. Zadejte ji prosím ručně.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Účtenka je v měně $currency, ale nemáte peněženku v $currency. Původní částka je v poznámce; zadejte prosím přepočtenou částku.';
  }

  @override
  String get assistant => 'Asistent AI';

  @override
  String get assistantIntro =>
      'Ptejte se na své výdaje běžnými slovy. Asistent vaše záznamy jen čte; nic nepřidává ani nemění.';

  @override
  String get assistantSampleTop => 'Za co tento měsíc nejvíc utrácím?';

  @override
  String get assistantSampleCompare => 'Kde utrácím víc než minulý měsíc?';

  @override
  String get assistantSampleBudget => 'Které rozpočty docházejí?';

  @override
  String get assistantHint => 'Napište dotaz';

  @override
  String get assistantThinking => 'Procházím vaše záznamy...';

  @override
  String get assistantDisclaimer =>
      'AI se může mýlit. Důležité údaje si ověřte.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dnes zbývá $count dotazů',
      many: 'Dnes zbývá $count dotazu',
      few: 'Dnes zbývají $count dotazy',
      one: 'Dnes zbývá $count dotaz',
    );
    return '$_temp0.';
  }

  @override
  String get bankInbox => 'Bankovní transakce';

  @override
  String bankItemsWaiting(int count) {
    return 'Bankovní transakce ke kontrole: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Není co kontrolovat. Když banka ohlásí příchozí nebo odchozí peníze, objeví se tady k potvrzení.';

  @override
  String get bankRecord => 'Zapsat';

  @override
  String get bankMaybeRecorded =>
      'Ve vašich záznamech už v tento den stejná částka je.';

  @override
  String get bankNeedsVndWallet =>
      'Potřebujete peněženku ve VND, která ještě není propojená.';

  @override
  String get bankReadTitle => 'Číst bankovní oznámení';

  @override
  String get bankReadSubtitle => 'Zpracovává se v tomto zařízení';

  @override
  String get bankReadDisclosure =>
      'Aplikace bude číst oznámení bankovních aplikací a e-peněženek, aby našla příchozí a odchozí peníze, i když je zavřená.\n\nOznámení zůstávají v tomto zařízení a nikdy se neposílají na server. Aplikace neukládá oznámení s kódy OTP a ostatní aplikace ignoruje.\n\nNa další obrazovce tuto aplikaci zapněte v seznamu Androidu.';

  @override
  String get bankReadOffTitle => 'Přestat číst oznámení';

  @override
  String get bankReadOffBody =>
      'Položky z oznámení, které jste nezapsali, se smažou. Zapsané transakce zůstanou.';

  @override
  String get bankLinks => 'Propojení s bankou';

  @override
  String get bankLinksSubtitle => 'Přijímat transakce přes SePay';

  @override
  String get bankLinkIntro =>
      'SePay je služba, která sleduje změny zůstatku. Založíte si u ní účet a propojíte banku. Tato aplikace nikdy nechce heslo do vaší banky ani ho nevidí.';

  @override
  String get bankLinkAdd => 'Propojit peněženku';

  @override
  String get bankLinkPickWallet => 'Peněženka pro bankovní účet';

  @override
  String get bankLinkWaiting => 'Zatím nepřišly žádné transakce';

  @override
  String bankLinkLast(String date) {
    return 'Naposledy přijato: $date';
  }

  @override
  String get bankLinkNewKey => 'Nový klíč';

  @override
  String get bankLinkNewKeyConfirm =>
      'Starý klíč přestane fungovat. Vložte do SePay nový klíč, ať transakce dál přicházejí.';

  @override
  String get bankLinkRemove => 'Zrušit propojení';

  @override
  String get bankLinkRemoveConfirm =>
      'Nezapsané položky této peněženky se odstraní. Zapsané transakce zůstanou.';

  @override
  String get bankLinkStep1 =>
      'Vytvořte si účet na sepay.vn a přidejte svůj bankovní účet.';

  @override
  String get bankLinkStep2 =>
      'Otevřete WebHooks, přidejte webhook a vyberte příchozí i odchozí peníze.';

  @override
  String get bankLinkStep3 => 'Níže uvedenou adresu vložte jako volanou URL.';

  @override
  String get bankLinkStep4 =>
      'Vyberte ověření API Key a vložte níže uvedený klíč.';

  @override
  String get bankLinkUrl => 'Adresa webhooku';

  @override
  String get bankLinkKey => 'Klíč';

  @override
  String get bankLinkKeyOnce =>
      'Klíč se zobrazí jen jednou. Kdokoli ho má, může do vašeho seznamu posílat falešné položky, proto ho nikomu neukazujte.';

  @override
  String get bankNeedsWallet => 'K zápisu potřebujete peněženku ve VND.';

  @override
  String get errorUnexpected => 'Něco se pokazilo. Zkuste to prosím znovu.';

  @override
  String get errorTimeout =>
      'Server neodpověděl včas. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get errorOffline =>
      'K serveru se nelze připojit. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get errorCancelled => 'Požadavek byl zrušen.';

  @override
  String get errorInsecure => 'Připojení k serveru není zabezpečené.';

  @override
  String get errorDeviceLimit => 'Dosáhli jste limitu zařízení svého tarifu.';

  @override
  String get errorBadRequest => 'Některé údaje nejsou platné.';

  @override
  String get errorSessionExpired =>
      'Relace vypršela. Přihlaste se prosím znovu.';

  @override
  String get errorForbidden => 'K této akci nemáte oprávnění.';

  @override
  String get errorNotFound => 'Nic se nenašlo.';

  @override
  String get errorConflict => 'Už existuje.';

  @override
  String get errorServer => 'Server má potíže. Zkuste to prosím později.';

  @override
  String get typeDebt => 'Půjčka';

  @override
  String get typeTransferOut => 'Odchozí převod';

  @override
  String get typeTransferIn => 'Příchozí převod';

  @override
  String get transferInTitle => 'Přijatý převod';

  @override
  String transferTo(String wallet) {
    return 'Do: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Z: $wallet';
  }

  @override
  String get periodFuture => 'Nadcházející';

  @override
  String get periodThisQuarter => 'Toto čtvrtletí';

  @override
  String get periodLastQuarter => 'Minulé čtvrtletí';

  @override
  String get periodLastYear => 'Minulý rok';

  @override
  String get modeDay => 'Podle dnů';

  @override
  String get modeWeek => 'Podle týdnů';

  @override
  String get modeMonth => 'Podle měsíců';

  @override
  String get modeQuarter => 'Podle čtvrtletí';

  @override
  String get modeYear => 'Podle let';

  @override
  String get modeCustom => 'Vlastní rozmezí';

  @override
  String get periodAll => 'Celé období';

  @override
  String get freqDaily => 'Denně';

  @override
  String get freqWeekly => 'Týdně';

  @override
  String get freqBiweekly => 'Každé dva týdny';

  @override
  String get freqMonthly => 'Měsíčně';

  @override
  String get freqQuarterly => 'Čtvrtletně';

  @override
  String get freqYearly => 'Ročně';

  @override
  String get reminderTypeGoal => 'Cíl';

  @override
  String get unknownDevice => 'Nepojmenované zařízení';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count dny',
      many: 'před $count dne',
      few: 'před $count dny',
      one: 'před $count dnem',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count měsíci',
      many: 'před $count měsíce',
      few: 'před $count měsíci',
      one: 'před $count měsícem',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Bankovní účet';

  @override
  String get walletTypeSavingsLabel => 'Spoření';

  @override
  String get allWalletsScope => 'Všechny peněženky';

  @override
  String get transactionsLoadFailed => 'Transakce se nepodařilo načíst';

  @override
  String get notificationChannel => 'Oznámení';

  @override
  String get notificationsTitle => 'Oznámení';

  @override
  String get noNotificationsYet => 'Zatím žádná oznámení';

  @override
  String get notificationsExplanation =>
      'Zde se zobrazí připomínky, účty k zaplacení, rozpočty a změny ve sdílených peněženkách.';

  @override
  String get couldNotLoadNotifications => 'Oznámení se nepodařilo načíst';

  @override
  String get unreadLabel => 'Nepřečtené';

  @override
  String get csvType => 'Typ';

  @override
  String get csvCurrency => 'Měna';

  @override
  String get importBadDate => 'Datum se nepodařilo přečíst';

  @override
  String get importBadAmount => 'Částku se nepodařilo přečíst';

  @override
  String get importZeroAmount => 'Částka je 0';

  @override
  String get importAmountTooLarge => 'Částka je příliš velká';

  @override
  String get importEmptyFile => 'Soubor je prázdný.';

  @override
  String get importFileTooLarge =>
      'Soubor je příliš velký (nejvýše 10 MB). Rozdělte ho na menší soubory.';

  @override
  String get importNoData => 'Soubor neobsahuje data.';

  @override
  String get importBadEncoding =>
      'Text v tomto souboru se nepodařilo přečíst. Uložte ho znovu jako .xlsx nebo „CSV UTF-8“.';

  @override
  String get importOldExcel =>
      'Staré soubory Excelu (.xls) a soubory chráněné heslem nelze přečíst. Otevřete soubor v Excelu a uložte ho jako .xlsx nebo .csv.';

  @override
  String get importBadExcel =>
      'Tento soubor Excelu se nepodařilo přečíst. Otevřete ho v Excelu a znovu uložte.';

  @override
  String get importExcelTooLarge =>
      'Soubor Excelu je příliš velký. Rozdělte ho na menší soubory.';

  @override
  String get importExcelNoData => 'Soubor Excelu neobsahuje data.';

  @override
  String importColumn(int number) {
    return 'Sloupec $number';
  }

  @override
  String get uncategorized => 'Bez kategorie';

  @override
  String get importBalanceNote => 'Oprava zůstatku pro importovaný soubor';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from nelze importovat do peněženky v $to';
  }

  @override
  String get categoryInUse =>
      'Tato kategorie se používá, takže ji nelze smazat. Můžete ji skrýt.';

  @override
  String get categoryPendingSync =>
      'Některé transakce v této kategorii ještě nebyly nahrány. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get googleNotConfigured =>
      'Přihlášení přes Google není na webu nastavené.';

  @override
  String get googleNoToken =>
      'Google nepotvrdil vaši totožnost. Zkuste to prosím znovu.';

  @override
  String get reminderNotFound => 'Připomínka nenalezena.';

  @override
  String get recurringNeedsWallet =>
      'Vyberte peněženku pro opakovanou transakci.';

  @override
  String get recurringNotFound => 'Opakovaná transakce nenalezena.';

  @override
  String get walletNotFound => 'Tato peněženka není v tomto zařízení.';

  @override
  String get budgetNotFound => 'Tento rozpočet není v tomto zařízení.';

  @override
  String get perkWallets => 'Peněženky';

  @override
  String get perkDevices => 'Zařízení';

  @override
  String get perkCategories => 'Vlastní kategorie výdajů';

  @override
  String get perkAi => 'Skenování účtenek a asistent AI';

  @override
  String get upgradeToPremium => 'Přejít na Premium';

  @override
  String get premiumPlan => 'Tarif Premium';

  @override
  String get purchaseFailed =>
      'Nákup se nepodařilo dokončit. Pokud vám nebyla stržena platba, zkuste to znovu.';

  @override
  String get purchasePending =>
      'Google Play čeká na vaši platbu. Tarif se aktivuje, jakmile proběhne.';

  @override
  String get purchaseNotConfirmed =>
      'Nelze se spojit se serverem. Pokud jste už zaplatili, tarif se aktivuje, až budete znovu online.';

  @override
  String get noPurchaseToRestore =>
      'Pro tento účet Google nebyl nalezen žádný zakoupený tarif.';

  @override
  String get subscribePlan => 'Předplatit';

  @override
  String pricePerMonth(String price) {
    return '$price měsíčně';
  }

  @override
  String pricePerYear(String price) {
    return '$price ročně';
  }

  @override
  String get planAutoRenews =>
      'Tarif se přes Google Play obnovuje automaticky, dokud ho nezrušíte. Zrušit ho můžete kdykoli v Google Play.';

  @override
  String get restorePurchase => 'Obnovit nákup';

  @override
  String get manageInGooglePlay => 'Spravovat tarif v Google Play';

  @override
  String get changePlan => 'Změnit tarif';

  @override
  String get changePlanNote =>
      'Google Play naúčtuje nový tarif ihned a přičte k němu zbývající čas současného tarifu. Současný tarif se už neobnoví.';

  @override
  String get planOnOtherGoogleAccount =>
      'Váš současný tarif není v tomto účtu Google. Přepněte na účet Google, kterým jste ho koupili, a zkuste to znovu.';

  @override
  String get deleteAccountKeepsPlan =>
      'Smazáním účtu se tarif v Google Play nezruší. Nejdřív ho zrušte tam, aby vám nebyla znovu stržena platba.';
}
