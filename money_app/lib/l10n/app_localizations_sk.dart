// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Vitajte späť';

  @override
  String get loginCreateAccount => 'Vytvoriť nový účet';

  @override
  String get loginSubtitleLogin => 'Prihláste sa a spravujte svoje financie';

  @override
  String get loginSubtitleRegister => 'Zaregistrujte sa a začnite';

  @override
  String get fullName => 'Celé meno';

  @override
  String get pleaseEnterFullName => 'Zadajte celé meno';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Zadajte e-mail';

  @override
  String get pleaseEnterValidEmail => 'Zadajte platný e-mail';

  @override
  String get password => 'Heslo';

  @override
  String get pleaseEnterPassword => 'Zadajte heslo';

  @override
  String get passwordTooShort => 'Heslo musí mať aspoň 6 znakov';

  @override
  String get login => 'Prihlásiť sa';

  @override
  String get createAccount => 'Vytvoriť účet';

  @override
  String get or => 'Alebo';

  @override
  String get continueWithGoogle => 'Pokračovať cez Google';

  @override
  String get noAccountYetRegister => 'Nemáte účet? Zaregistrujte sa';

  @override
  String get alreadyHaveAccountLogin => 'Už máte účet? Prihláste sa';

  @override
  String get language => 'Jazyk';

  @override
  String get chooseLanguage => 'Vyberte jazyk';

  @override
  String get chooseWallet => 'Vyberte peňaženku';

  @override
  String get noWalletsYetCreateOne =>
      'Zatiaľ nemáte žiadnu peňaženku. Najprv ju vytvorte!';

  @override
  String get note => 'Poznámka';

  @override
  String get enterNote => 'Zadajte poznámku';

  @override
  String get chooseCategory => 'Vyberte kategóriu';

  @override
  String get tabExpense => 'Výdavky';

  @override
  String get tabIncome => 'Príjmy';

  @override
  String get tabDebt => 'Dlhy';

  @override
  String get otherGroup => 'Ostatné';

  @override
  String get noCategoriesForThisType => 'Zatiaľ žiadne kategórie tohto typu';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Výrazu „$keyword“ nezodpovedá žiadna kategória';
  }

  @override
  String get search => 'Hľadať';

  @override
  String get account => 'Účet';

  @override
  String get reload => 'Obnoviť';

  @override
  String get manageAccount => 'Spravovať účet';

  @override
  String get savingsGoals => 'Ciele sporenia';

  @override
  String get reminders => 'Pripomienky';

  @override
  String get loggedInDevices => 'Prihlásené zariadenia';

  @override
  String get changePassword => 'Zmeniť heslo';

  @override
  String get theme => 'Motív';

  @override
  String get themeLight => 'Svetlý';

  @override
  String get support => 'Podpora';

  @override
  String get aboutUs => 'O aplikácii';

  @override
  String get logout => 'Odhlásiť sa';

  @override
  String appVersion(String version) {
    return 'Verzia $version';
  }

  @override
  String get defaultUserName => 'Používateľ';

  @override
  String get freeAccountUpgrade => 'Bezplatný účet';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · do $until';
  }

  @override
  String get myWallets => 'Moje peňaženky';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peňaženiek',
      many: '$count peňaženky',
      few: '$count peňaženky',
      one: '$count peňaženka',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informácie o účte';

  @override
  String fullNameValue(String name) {
    return 'Celé meno: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail: $email';
  }

  @override
  String get close => 'Zavrieť';

  @override
  String get currentPassword => 'Súčasné heslo';

  @override
  String get newPasswordMinLength => 'Nové heslo (aspoň 6 znakov)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Po zmene môžete odhlásiť ostatné prihlásené zariadenia.';

  @override
  String get logoutAllDevicesTitle => 'Odhlásiť ostatné zariadenia?';

  @override
  String get logoutAllDevicesQuestion =>
      'Chcete odhlásiť všetky ostatné prihlásené zariadenia?';

  @override
  String get keepAllDevicesLoggedIn => 'Nie, ponechať';

  @override
  String get logoutAllDevicesConfirm => 'Odhlásiť všetky';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get change => 'Zmeniť';

  @override
  String get logoutConfirmMessage => 'Odhlásiť sa z tohto zariadenia?';

  @override
  String get registerTitle => 'Zaregistrovať sa';

  @override
  String get confirmPassword => 'Potvrdenie hesla';

  @override
  String get pleaseConfirmPassword => 'Potvrďte heslo';

  @override
  String get passwordsDoNotMatch => 'Heslá sa nezhodujú';

  @override
  String get navOverview => 'Prehľad';

  @override
  String get navTransactions => 'Transakcie';

  @override
  String get navBudget => 'Rozpočet';

  @override
  String get navTransactionSingular => 'Transakcia';

  @override
  String get transfer => 'Prevod';

  @override
  String get recurringShort => 'Opakované';

  @override
  String get addNew => 'Pridať';

  @override
  String get couldNotLoadOverview => 'Prehľad sa nepodarilo načítať';

  @override
  String get retry => 'Skúsiť znova';

  @override
  String get totalBalance => 'Celkový zostatok';

  @override
  String totalBalanceExcluding(int count) {
    return 'Celkový zostatok (bez skrytých peňaženiek: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'Toto je celkový zostatok všetkých vašich peňaženiek.';

  @override
  String viewAllCount(int count) {
    return 'Zobraziť všetko ($count)';
  }

  @override
  String get noWalletsYet => 'Zatiaľ žiadne peňaženky';

  @override
  String get notEnoughDataThisMonth =>
      'Na rozbor tohto mesiaca nie je dosť údajov';

  @override
  String get totalExpense => 'Výdavky spolu';

  @override
  String totalSpentValue(String amount) {
    return 'Spolu minuté: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Mesiac $month/$year';
  }

  @override
  String get average => 'Priemer';

  @override
  String perDayValue(String amount) {
    return '$amount/deň';
  }

  @override
  String get viewDetails => 'Zobraziť podrobnosti';

  @override
  String get noPreviousMonthToCompare =>
      'nie je predchádzajúci mesiac na porovnanie';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent % oproti minulému mesiacu';
  }

  @override
  String get spendingInsight => 'Rozbor tohto mesiaca';

  @override
  String get previousPeriod => 'Predchádzajúce obdobie';

  @override
  String get nextPeriod => 'Ďalšie obdobie';

  @override
  String get choosePeriod => 'Vyberte obdobie';

  @override
  String get spendingInsightHelpText =>
      'Kategória, na ktorú tento mesiac míňate najviac, priemerné denné výdavky a porovnanie s minulým mesiacom.';

  @override
  String get reportThisMonth => 'Report za tento mesiac';

  @override
  String reportForMonth(int month, int year) {
    return 'Report za $month/$year';
  }

  @override
  String get viewReport => 'Zobraziť report';

  @override
  String get totalSpentLabel => 'Spolu minuté';

  @override
  String get totalIncome => 'Príjmy spolu';

  @override
  String get reportPageTitle => 'Report';

  @override
  String get netIncomeLabel => 'Bilancia';

  @override
  String get viewDetailsAction => 'Zobraziť podrobnosti';

  @override
  String get netIncomeDetailTitle => 'Podrobnosti bilancie';

  @override
  String get expenseDetailTitle => 'Podrobnosti výdavkov';

  @override
  String get incomeDetailTitle => 'Podrobnosti príjmov';

  @override
  String reportExcludedNote(int count) {
    return 'Zostatok nezahŕňa peňaženky vylúčené zo súčtu ($count). Príjmy a výdavky naďalej zahŕňajú všetky peňaženky.';
  }

  @override
  String get incomeShortLabel => 'Príjmy';

  @override
  String get expenseShortLabel => 'Výdavky';

  @override
  String get reportByGroupLabel => 'Report podľa skupín';

  @override
  String get viewGroupReportAction => 'Zobraziť report podľa skupín';

  @override
  String get debtLabel => 'Dlhy';

  @override
  String get lendLabel => 'Požičiavanie iným';

  @override
  String get otherShortLabel => 'Ostatné';

  @override
  String get chooseWalletScopeTitle => 'Vyberte rozsah';

  @override
  String get reportHelpMessage =>
      'Údaje vychádzajú z transakcií zaznamenaných v tomto zariadení za obdobie a peňaženky vybrané vyššie. Vypožičané peniaze sa počítajú ako príjem, splátky a pôžičky iným ako výdavok, pretože menia skutočný zostatok peňaženky.';

  @override
  String get noDataForPeriod => 'V tomto období nie sú žiadne transakcie';

  @override
  String get chooseGroupLabel => 'Vyberte skupinu';

  @override
  String get chooseGroupToViewReport =>
      'Vyberte skupinu a zobrazí sa jej report';

  @override
  String get dailyAverageLabel => 'Denný priemer';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Porovnať s priemerom za 3 mesiace';

  @override
  String get showAction => 'Zobraziť';

  @override
  String get hideAction => 'Skryť';

  @override
  String get detailsTabLabel => 'Podrobnosti';

  @override
  String get trendTabLabel => 'Trend';

  @override
  String get transactionListLink => 'Zoznam transakcií';

  @override
  String get overspent => 'Prekročené';

  @override
  String get remainingThisMonth => 'Zostáva tento mesiac';

  @override
  String get noIncomeRecordedThisMonth => 'Tento mesiac žiadne príjmy';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Minuté $percent % príjmov';
  }

  @override
  String get quickActions => 'Rýchle akcie';

  @override
  String get goals => 'Ciele';

  @override
  String get proPlan => 'Plán Pro';

  @override
  String get recentTransactions => 'Posledné transakcie';

  @override
  String get viewAll => 'Zobraziť všetko';

  @override
  String get noTransactionsYet => 'Zatiaľ žiadne transakcie';

  @override
  String get topSpending => 'Najväčšie výdavky';

  @override
  String get noExpensesThisMonth => 'Tento mesiac žiadne výdavky';

  @override
  String get countedTowardTotal => 'Započítava sa do súčtu';

  @override
  String get notCountedTowardTotal => 'Nezapočítava sa do súčtu';

  @override
  String get done => 'Hotovo';

  @override
  String get edit => 'Upraviť';

  @override
  String get grandTotal => 'Celkový súčet';

  @override
  String get grandTotalHelpText =>
      'Celkový zostatok peňaženiek započítaných do súčtu, bez tých, ktoré ste vylúčili. Peňaženky v cudzej mene sa zobrazujú osobitne, pretože aplikácia neprepočítava kurzy.';

  @override
  String get addWallet => 'Pridať peňaženku';

  @override
  String get linkService => 'Prepojiť službu';

  @override
  String deleteWalletTitle(String name) {
    return 'Odstrániť „$name“?';
  }

  @override
  String get deleteWalletMessage =>
      'S peňaženkou sa odstránia aj všetky jej transakcie a nedajú sa obnoviť. Prevody už odoslané do iných peňaženiek v nich zostanú.';

  @override
  String get delete => 'Odstrániť';

  @override
  String get addWalletTitle => 'Pridať peňaženku';

  @override
  String get chooseWalletType => 'Vyberte typ peňaženky';

  @override
  String get walletTypeCash => 'Hotovosť';

  @override
  String get walletTypeCashSubtitle => 'Hotovosť poruke';

  @override
  String get walletTypeBank => 'Banka';

  @override
  String get walletTypeBankSubtitle => 'Bankový účet, platobná karta';

  @override
  String get walletTypeEWallet => 'E-peňaženka';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Sporiaca peňaženka';

  @override
  String get walletTypeSavingsSubtitle => 'Úspory';

  @override
  String get later => 'Neskôr';

  @override
  String get currencyLabel => 'Mena';

  @override
  String get currencyListLoadError =>
      'Zoznam mien sa nepodarilo načítať. Skontrolujte pripojenie a skúste to znova.';

  @override
  String get linkedBank => 'Prepojená banka';

  @override
  String get notLinked => 'Neprepojené';

  @override
  String get noNoteYet => 'Zatiaľ bez poznámky';

  @override
  String get excludeFromTotal => 'Vylúčiť zo súčtu';

  @override
  String get excludeFromTotalHelpText =>
      'Nezapočítavať túto peňaženku do celkového zostatku na hlavnej obrazovke';

  @override
  String get action => 'Akcia';

  @override
  String get transferToAnotherWallet => 'Previesť do inej peňaženky';

  @override
  String get deleteWallet => 'Odstrániť peňaženku';

  @override
  String get currencyVnd => 'Vietnamský dong';

  @override
  String get currencyUsd => 'Americký dolár';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Ciele sa nepodarilo načítať';

  @override
  String get addGoal => 'Pridať cieľ';

  @override
  String get noGoalsYet => 'Zatiaľ žiadne ciele';

  @override
  String get goalExplanation =>
      'Cieľ je sporiaca peňaženka s nastavenou cieľovou sumou. Keď do nej vložíte peniaze, postup sa zvýši automaticky.';

  @override
  String get createGoal => 'Vytvoriť cieľ';

  @override
  String get goalReached => 'Cieľ splnený 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'chýba $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dňa',
      few: '$days dni',
      one: '$days deň',
    );
    return '$_temp0 po termíne';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostáva $days dní',
      many: 'Zostáva $days dňa',
      few: 'Zostávajú $days dni',
      one: 'Zostáva $days deň',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'treba $amount/mesiac';
  }

  @override
  String get goalStatusCompleted => 'Dokončené';

  @override
  String get goalStatusOverdue => 'Po termíne';

  @override
  String get goalStatusInProgress => 'Prebieha';

  @override
  String get editWallet => 'Upraviť peňaženku';

  @override
  String addWalletTypeTitle(String type) {
    return 'Pridať: $type';
  }

  @override
  String get walletName => 'Názov peňaženky';

  @override
  String get walletNameHint => 'napr. Hotovosť';

  @override
  String get currentAmount => 'Súčasná suma';

  @override
  String get initialBalance => 'Počiatočný zostatok';

  @override
  String get chooseBank => 'Vyberte banku';

  @override
  String get goalTarget => 'Cieľ';

  @override
  String get endDate => 'Dátum ukončenia';

  @override
  String get noDeadlineSet => 'Bez termínu';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Nezapočítavať túto peňaženku do celkového zostatku';

  @override
  String get save => 'Uložiť';

  @override
  String get keypadDone => 'HOTOVO';

  @override
  String get needAtLeastTwoWallets =>
      'Na prevod potrebujete aspoň 2 peňaženky.\nNajprv vytvorte ďalšiu peňaženku.';

  @override
  String get fromWallet => 'Z peňaženky';

  @override
  String get transferFromWalletTitle => 'Previesť z peňaženky';

  @override
  String get toWallet => 'Do peňaženky';

  @override
  String get transferToWalletTitle => 'Previesť do peňaženky';

  @override
  String get transferAmount => 'Suma prevodu';

  @override
  String get receivedAmount => 'Prijatá suma';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Peňaženky majú rôzne meny ($from → $to), preto zadajte skutočne prijatú sumu.';
  }

  @override
  String get transferDate => 'Dátum prevodu';

  @override
  String get afterTransfer => 'Po prevode';

  @override
  String get balanceAdjustmentTitle => 'Upraviť zostatok';

  @override
  String get currentBalanceLabel => 'Súčasný zostatok';

  @override
  String get actualBalanceLabel => 'Skutočný zostatok';

  @override
  String get chooseWalletToAdjustTitle => 'Vyberte peňaženku na úpravu';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Zostatok už súhlasí, úprava nie je potrebná.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Zostatok sa zvýši o $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Zostatok sa zníži o $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Zostatok upravený';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Zostatok sa nepodarilo upraviť: $message';
  }

  @override
  String get duplicate => 'Duplikovať';

  @override
  String get deleteTransactionAction => 'Odstrániť transakciu';

  @override
  String get deleteTransferConfirmMessage =>
      'Odstrániť tento prevod? Odstránia sa obe strany v oboch peňaženkách.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Odstrániť „$title“? Zostatok peňaženky sa prepočíta.';
  }

  @override
  String get editTransaction => 'Upraviť transakciu';

  @override
  String get addTransaction => 'Pridať transakciu';

  @override
  String get chooseAccount => 'Vyberte peňaženku';

  @override
  String get amount => 'Suma';

  @override
  String get category => 'Kategória';

  @override
  String get allWallets => 'Všetky peňaženky';

  @override
  String get selectedWalletFallback => 'Vybraná peňaženka';

  @override
  String get searchTransactionsTooltip => 'Hľadať transakcie';

  @override
  String get searchByNameNoteCategoryHint =>
      'Hľadať podľa názvu, poznámky, kategórie';

  @override
  String get closeSearchTooltip => 'Zavrieť hľadanie';

  @override
  String get optionsTooltip => 'Možnosti';

  @override
  String get fromDate => 'Od dátumu';

  @override
  String get toDate => 'Do dátumu';

  @override
  String get moneyIn => 'Prichádzajúce';

  @override
  String get moneyOut => 'Odchádzajúce';

  @override
  String get walletTransferRow => 'Prevod medzi peňaženkami';

  @override
  String get transferMovedInsideTooltip =>
      'Peniaze presunuté medzi vašimi peňaženkami.\nNejde o príjem ani výdavok, preto nie sú zahrnuté v dvoch riadkoch vyššie.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Peniaze prevedené z inej vašej peňaženky.\nNejde o príjem ani výdavok, preto nie sú zahrnuté v dvoch riadkoch vyššie.';

  @override
  String get balanceAdjustmentRow => 'Úprava zostatku';

  @override
  String get balanceAdjustmentTooltip =>
      'Zostatok peňaženky bol zosúladený so skutočnosťou.\nNejde o príjem ani výdavok, preto nie je zahrnutý v dvoch riadkoch vyššie.';

  @override
  String get viewByGroupMenuItem => 'Zobraziť podľa skupín';

  @override
  String get bulkDeleteMenuItem => 'Odstrániť viac transakcií';

  @override
  String get adjustBalanceMenuItem => 'Upraviť zostatok';

  @override
  String get syncWalletMenuItem => 'Synchronizovať peňaženku';

  @override
  String get syncWalletSuccessLog => 'Synchronizované';

  @override
  String syncWalletFailedLog(String message) {
    return 'Synchronizácia zlyhala: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Vybrané: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Zrušiť výber';

  @override
  String get deleteSelectedAction => 'Odstrániť';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcií',
      many: '$count transakcie',
      few: '$count transakcie',
      one: '$count transakciu',
    );
    return 'Odstrániť $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Zostatky peňaženiek sa prepočítajú. Pri vybranom prevode sa odstráni aj jeho druhá strana v druhej peňaženke.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Nepodarilo sa odstrániť transakcie ($failed/$total): $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odstránených $count transakcií',
      many: 'Odstránené $count transakcie',
      few: 'Odstránené $count transakcie',
      one: 'Odstránená $count transakcia',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Vybrať viac';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Výrazu „$keyword“ nezodpovedajú žiadne načítané transakcie';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Načítané transakcie zodpovedajúce „$keyword“: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Počítajú sa len transakcie v mene $currency. Peňaženky v mene $walletNames tu nie sú zahrnuté.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Zostatok $name';
  }

  @override
  String get balanceLabel => 'Zostatok';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skrytých peňaženiek',
      many: '$count skrytej peňaženky',
      few: '$count skrytých peňaženiek',
      one: '$count skrytej peňaženky',
    );
    return 'Zostatok (vrátane $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Transakcie sa nepodarilo načítať';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Žiadne transakcie v „$period“';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Výrazu „$keyword“ nezodpovedajú žiadne transakcie';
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
    return 'Zobrazené všetky transakcie: $count';
  }

  @override
  String get noWalletsShort => 'Zatiaľ žiadne peňaženky';

  @override
  String get allWalletsSubtitle =>
      'Spojiť transakcie zo všetkých vlastných peňaženiek';

  @override
  String get budgetTitle => 'Rozpočet';

  @override
  String get previousMonth => 'Predchádzajúci mesiac';

  @override
  String get nextMonth => 'Ďalší mesiac';

  @override
  String monthSlashYear(int month, int year) {
    return 'Mesiac $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Rozpočty sa nepodarilo načítať';

  @override
  String get noBudgetsYet => 'Zatiaľ žiadne rozpočty';

  @override
  String get createBudgetToTrackSpending =>
      'Vytvorte rozpočet a sledujte svoje výdavky';

  @override
  String get createBudget => 'Vytvoriť rozpočet';

  @override
  String get spentLabel => 'Minuté';

  @override
  String get overLimit => 'Nad rozpočet';

  @override
  String get remaining => 'Zostáva';

  @override
  String get deleteBudgetTitle => 'Odstrániť rozpočet';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Odstrániť limit „$name“?';
  }

  @override
  String get overallTotal => 'Celkový rozpočet';

  @override
  String get editBudget => 'Upraviť rozpočet';

  @override
  String get addBudget => 'Pridať rozpočet';

  @override
  String get lockedFieldsNote =>
      'Kategóriu ani obdobie po vytvorení nemožno zmeniť. Ak ich chcete zmeniť, odstráňte tento rozpočet a vytvorte nový.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Obdobie $range už pokrýva celkový rozpočet. Upravte ho namiesto vytvárania nového.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Rozpočet kategórie $category sa už prekrýva s obdobím $range.';
  }

  @override
  String get budgetCalculationTitle => 'Ako sa rozpočet počíta';

  @override
  String get budgetCalculationExplanation =>
      'Do minutej sumy sa počítajú len výdavky presne v danom období a v peňaženkách rovnakej meny. Transakcie zapísané vopred na ďalšie obdobie sa zatiaľ nepočítajú. Každá kategória môže mať na obdobie len jeden rozpočet a obdobia sa nesmú prekrývať.';

  @override
  String get periodTypeLabel => 'Typ obdobia';

  @override
  String get choosePeriodType => 'Vyberte typ obdobia';

  @override
  String get periodTypeDay => 'Deň';

  @override
  String get periodTypeWeek => 'Týždeň';

  @override
  String get periodTypeMonth => 'Mesiac';

  @override
  String get periodTypeQuarter => 'Štvrťrok';

  @override
  String get periodTypeYear => 'Rok';

  @override
  String get periodTypeAll => 'Všetko';

  @override
  String get periodTypeCustom => 'Vlastné';

  @override
  String get timeRangeSheetTitle => 'Časové rozpätie';

  @override
  String get periodAppliedLabel => 'Platné obdobie';

  @override
  String get customStartDateLabel => 'Od';

  @override
  String get customEndDateLabel => 'Do';

  @override
  String get repeatBudgetLabel => 'Opakovať';

  @override
  String get repeatBudgetHelpText =>
      'Po skončení obdobia sa automaticky vytvorí ďalšie s rovnakou dĺžkou a limitom.';

  @override
  String get editRecurringTransactionTitle => 'Upraviť opakovanú transakciu';

  @override
  String get recurringTransactionTitle => 'Opakovaná transakcia';

  @override
  String get descriptionLabel => 'Popis';

  @override
  String get walletLabel => 'Peňaženka';

  @override
  String get loadingEllipsis => 'Načítava sa...';

  @override
  String get repeatLabel => 'Opakovať';

  @override
  String get startFrom => 'Začiatok';

  @override
  String get endLabel => 'Koniec';

  @override
  String get noLimit => 'Bez obmedzenia';

  @override
  String get dayOfMonthLabel => 'Deň v mesiaci';

  @override
  String followStartDate(int day) {
    return 'Rovnaký ako dátum začiatku ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Deň $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' dňa $day.';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, automaticky zapíše $amount ($category) do peňaženky $wallet.';
  }

  @override
  String get couldNotLoadList => 'Zoznam sa nepodarilo načítať';

  @override
  String get addRule => 'Pridať pravidlo';

  @override
  String get noRecurringTransactionsYet => 'Zatiaľ žiadne opakované transakcie';

  @override
  String get recurringTransactionExplanation =>
      'Vytvorte pravidlá pre opakované položky, ako je nájom, výplata alebo predplatné. Aplikácia transakciu v termíne zapíše automaticky.';

  @override
  String nextOccurrence(String date) {
    return 'Ďalšia: $date';
  }

  @override
  String get paused => 'Pozastavené';

  @override
  String get holdToDelete => 'Podržaním odstránite';

  @override
  String get deleteRuleTitle => 'Odstrániť pravidlo';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Odstrániť „$description“? Už vytvorené transakcie zostanú.';
  }

  @override
  String get editReminder => 'Upraviť pripomienku';

  @override
  String get newReminder => 'Nová pripomienka';

  @override
  String get whatToRemind => 'Čo pripomenúť';

  @override
  String get whatToRemindHint => 'Napr. Zaplatiť nájom';

  @override
  String get reminderTypeLabel => 'Typ pripomienky';

  @override
  String get typeBill => 'Účet na zaplatenie';

  @override
  String get typeCustom => 'Vlastné';

  @override
  String get reminderDateLabel => 'Dátum pripomienky';

  @override
  String get reminderTimeLabel => 'Čas pripomienky';

  @override
  String get relatedBudgetLabel => 'Súvisiaci rozpočet';

  @override
  String get relatedGoalLabel => 'Súvisiaci cieľ';

  @override
  String get notAttached => 'Nepripojené';

  @override
  String get reminderHintText =>
      'Telefón v čase pripomienky zobrazí upozornenie, aj keď ste offline.';

  @override
  String get noBudgetsToAttach =>
      'Zatiaľ nie je žiadny rozpočet na pripojenie.';

  @override
  String get noGoalsToAttach => 'Zatiaľ nie je žiadny cieľ na pripojenie.';

  @override
  String get reminderHintWeb =>
      'Webová verzia nevie posielať upozornenia, preto termíny sledujte v Pripomienkach. Ak chcete dostávať upozornenia včas, používajte aplikáciu v telefóne.';

  @override
  String get remindersTitle => 'Pripomienky';

  @override
  String get couldNotLoadReminders => 'Pripomienky sa nepodarilo načítať';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Na vybavenie';

  @override
  String get doneSection => 'Hotovo';

  @override
  String get addReminder => 'Pridať pripomienku';

  @override
  String get noRemindersYet => 'Zatiaľ žiadne pripomienky';

  @override
  String get reminderListExplanation =>
      'Strážte si termíny, ako je nájom, dlhy alebo kontrola rozpočtu, aby vám nič neuniklo.';

  @override
  String get unmark => 'Zrušiť označenie';

  @override
  String get markDone => 'Označiť ako hotové';

  @override
  String get holdToDeleteMultiline => 'Podržaním\nodstránite';

  @override
  String dueNow(String time) {
    return 'Termín práve teraz — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dňa',
      few: '$days dni',
      one: '$days deň',
    );
    return '$_temp0 po termíne — $time';
  }

  @override
  String todayAt(String time) {
    return 'Dnes $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Zajtra $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostáva $days dní',
      many: 'Zostáva $days dňa',
      few: 'Zostávajú $days dni',
      one: 'Zostáva $days deň',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Odstrániť pripomienku';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Odstrániť „$title“?';
  }

  @override
  String get upgradePlanPageTitle => 'Vylepšiť plán';

  @override
  String get upgradeAccountHeading => 'Vylepšiť účet';

  @override
  String get inUse => 'Používa sa';

  @override
  String expiresOn(String date) {
    return 'Vyprší $date';
  }

  @override
  String get logoutDeviceTooltip => 'Odhlásiť toto zariadenie';

  @override
  String get logoutDeviceTitle => 'Odhlásiť toto zariadenie?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'Zariadenie $deviceName bude odhlásené a bude sa na ňom treba znova prihlásiť.\n\nVašich údajov sa to netýka: peňaženky, transakcie a rozpočty zostávajú na serveri.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Používané zariadenia: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Dosiahli ste limit. Pred pridaním nového zariadenia niektoré odhláste.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max peňaženiek',
      many: '$max peňaženky',
      few: '$max peňaženky',
      one: '$max peňaženku',
    );
    return 'Bezplatný plán umožňuje najviac $_temp0. Na viac potrebujete Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'V bezplatnom pláne nemožno vytvárať kategórie výdavkov. Naďalej môžete používať vstavané.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'V bezplatnom pláne nemožno vytvárať kategórie výdavkov. Vyberte vstavanú kategóriu pre: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Maximálny počet zariadení závisí od vášho plánu.';

  @override
  String get deviceCalculationTitle => 'Ako sa zariadenia počítajú';

  @override
  String get deviceCalculationExplanation =>
      'Každé zariadenie sa počíta raz, aj keď sa na ňom prihlásite viackrát. Odhlásením sa miesto hneď uvoľní. Preinštalovaná aplikácia sa počíta ako nové zariadenie.';

  @override
  String get noDevicesRecordedYet => 'Zatiaľ žiadne zariadenia';

  @override
  String get pullToReloadHint =>
      'Obnovte potiahnutím nadol. Ak je zoznam stále prázdny, skúste sa znova prihlásiť.';

  @override
  String get currentDeviceBadge => 'Toto zariadenie';

  @override
  String lastActive(String label) {
    return 'Aktivita: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices zariadení',
      many: '$maxDevices zariadenia',
      few: '$maxDevices zariadenia',
      one: '$maxDevices zariadenie',
    );
    return 'Dosiahnutý limit: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Vyberte zariadenie na odhlásenie a toto sa potom prihlási.';

  @override
  String get phoneNumberLabel => 'Telefónne číslo';

  @override
  String get phoneNumberHint => 'Napr. 0912345678';

  @override
  String get dateOfBirthLabel => 'Dátum narodenia';

  @override
  String get notSetYet => 'Nenastavené';

  @override
  String get addressLabel => 'Adresa';

  @override
  String get addressHint => 'Napr. Dlhá 1, Bratislava';

  @override
  String get convertCurrencyTooltip => 'Prepočítať z inej meny';

  @override
  String get convertCurrencyTitle => 'Prepočet meny';

  @override
  String get convertFromLabel => 'Od';

  @override
  String get convertAmountHint => 'Zadajte sumu';

  @override
  String get applyAction => 'Použiť';

  @override
  String get checkRateAction => 'Zistiť kurz';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Prepočítané z $amount podľa orientačného kurzu.';
  }

  @override
  String get convertHelperNote =>
      'Ide len o návrh pri zadávaní sumy. Do zostatkov ani súčtov sa nepremieta automaticky.';

  @override
  String get insightWeekTitle => 'Tento týždeň a minulý týždeň';

  @override
  String get insightMonthTitle => 'Tento mesiac a minulý mesiac';

  @override
  String get thisWeekLabel => 'Tento týždeň';

  @override
  String get lastWeekLabel => 'Minulý týždeň';

  @override
  String get thisMonthLabel => 'Tento mesiac';

  @override
  String get noPreviousPeriodToCompare =>
      'Za predchádzajúce obdobie zatiaľ nie sú údaje';

  @override
  String get insightHelpText =>
      'Porovnáva prichádzajúce a odchádzajúce peniaze v dvoch po sebe idúcich obdobiach. Je len orientačné, zostatky ani uložené súčty neovplyvňuje.';

  @override
  String get settingsTitle => 'Nastavenia';

  @override
  String get displaySection => 'Zobrazenie';

  @override
  String get systemSection => 'Systém';

  @override
  String get databaseSection => 'Databáza';

  @override
  String get firstDayOfWeekLabel => 'Prvý deň týždňa';

  @override
  String get weekdayMonday => 'Pondelok';

  @override
  String get weekdaySunday => 'Nedeľa';

  @override
  String get moneyDisplayStyleLabel => 'Štýl zobrazenia súm';

  @override
  String get moneyAbbreviateLabel => 'Skracovať veľké sumy';

  @override
  String get moneyShowCurrencyUnitLabel => 'Zobrazovať menu';

  @override
  String get moneyAlwaysShowDecimalsSection =>
      'Vždy zobrazovať desatinné miesta';

  @override
  String get moneyDecimalSeparatorSection => 'Oddeľovač desatinných miest';

  @override
  String get moneyNegativeStyleSection => 'Štýl kladných a záporných čísel';

  @override
  String get moneyNegativeStyleDefault => 'Predvolená farba';

  @override
  String get moneyNegativeStyleSign => 'Znamienko +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Zátvorky ( )';

  @override
  String get dateFormatLabel => 'Formát dátumu';

  @override
  String get overviewDisplayModeLabel => 'Režim prehľadu';

  @override
  String get chooseOverviewDisplayMode => 'Vyberte režim zobrazenia';

  @override
  String get overviewModeMoneyInOut => 'Prichádzajúce/Odchádzajúce';

  @override
  String get overviewModeBalance => 'Počiatočný/konečný zostatok';

  @override
  String get openingBalanceLabel => 'Počiatočný zostatok';

  @override
  String get closingBalanceLabel => 'Konečný zostatok';

  @override
  String get todayAllowance => 'Dnes môžete minúť';

  @override
  String get todayAllowanceOver => 'Nad rozpočtom tohto mesiaca';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'zostáva $days dní',
      many: 'zostáva $days dňa',
      few: 'zostávajú $days dni',
      one: 'zostáva $days deň',
    );
    return 'Podľa mesačných rozpočtov, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Mesačné limity';

  @override
  String periodLimitTitle(String period) {
    return 'Limity: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostáva $days dní',
      many: 'Zostáva $days dňa',
      few: 'Zostávajú $days dni',
      one: 'Zostáva $days deň',
    );
    return '$_temp0, $amount na deň';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostáva $days dní',
      many: 'Zostáva $days dňa',
      few: 'Zostávajú $days dni',
      one: 'Zostáva $days deň',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Mesačne';

  @override
  String get budgetGroupOther => 'Iné obdobia';

  @override
  String budgetOverBy(String amount) {
    return 'Prekročené o $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Zostáva $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limit $amount';
  }

  @override
  String get budgetProjected => 'Odhad';

  @override
  String get noBudgetsForFilter => 'Žiadne rozpočty pre tento typ obdobia';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Rozpočet $name: zostáva $left, po tejto transakcii $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Rozpočet $name: zostáva $left, touto transakciou ho prekročíte o $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Rozpočet $name je už prekročený o $over';
  }

  @override
  String get filterAll => 'Všetko';

  @override
  String get filterExpense => 'Výdavky';

  @override
  String get filterIncome => 'Príjmy';

  @override
  String get filterDebt => 'Dlhy';

  @override
  String get filterTransfer => 'Prevod';

  @override
  String get noTransactionsOfType =>
      'V tomto období nie sú transakcie tohto typu';

  @override
  String get moneyDifference => 'Rozdiel';

  @override
  String get otherCategory => 'Ostatné';

  @override
  String get accountGroupMoney => 'Moje peniaze';

  @override
  String get accountGroupSecurity => 'Zabezpečenie a nastavenia';

  @override
  String get freePlanShort => 'Zadarmo';

  @override
  String get yesterdayShort => 'Včera';

  @override
  String get todayShort => 'Dnes';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get themeSystem => 'Systém';

  @override
  String get forgotPassword => 'Zabudli ste heslo?';

  @override
  String get forgotPasswordTitle => 'Zabudnuté heslo';

  @override
  String get forgotPasswordIntro =>
      'Zadajte e-mail, s ktorým ste sa registrovali. Pošleme vám odkaz na nastavenie nového hesla.';

  @override
  String get sendResetLink => 'Odoslať odkaz';

  @override
  String get backToLogin => 'Späť na prihlásenie';

  @override
  String get resendResetLink => 'Nič neprišlo? Odoslať znova';

  @override
  String get resetLinkSentTitle => 'Skontrolujte schránku';

  @override
  String resetLinkSentMessage(String email) {
    return 'Ak je adresa $email registrovaná, odkaz príde o pár minút. Skontrolujte aj priečinok so spamom.';
  }

  @override
  String get deleteAccount => 'Odstrániť účet';

  @override
  String get deleteForever => 'Odstrániť navždy';

  @override
  String get deleteAccountWarningTitle => 'Túto akciu nemožno vrátiť';

  @override
  String get deleteAccountWarning =>
      'Všetky vaše peňaženky, transakcie, rozpočty, ciele, pripomienky aj súčasný plán sa odstránia zo servera aj z tohto zariadenia. Ak si chcete nechať kópiu, najprv exportujte CSV.';

  @override
  String get deleteAccountPasswordHint => 'Potvrďte zadaním hesla';

  @override
  String get deleteAccountGoogleHint =>
      'Registrovali ste sa cez Google a nemáte heslo?';

  @override
  String get confirmWithGoogle => 'Potvrdiť cez Google';

  @override
  String get deleteAccountConfirmTitle => 'Odstrániť tento účet?';

  @override
  String get deleteAccountConfirmMessage =>
      'Všetky údaje sa ihneď odstránia a nemožno ich obnoviť.';

  @override
  String get newCategory => 'Nová kategória';

  @override
  String get parentCategoryLabel => 'Nadradená kategória';

  @override
  String get noParentCategory => 'Žiadna';

  @override
  String get futureTransactionHint =>
      'Naplánované: zostatok sa zmení až v tento deň.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Zahŕňa výdavky v podkategóriách: $names';
  }

  @override
  String get addCategory => 'Pridať kategóriu';

  @override
  String get editCategory => 'Upraviť kategóriu';

  @override
  String get categoryNameHint => 'Názov kategórie';

  @override
  String get categoryGroupLabel => 'Skupina';

  @override
  String get chooseCategoryGroup => 'Vyberte skupinu';

  @override
  String get chooseIcon => 'Vyberte ikonu';

  @override
  String get iconGroupFamily => 'Rodina';

  @override
  String get iconGroupMoney => 'Peniaze';

  @override
  String get iconLabel => 'Ikona';

  @override
  String get myCategoriesSection => 'Vlastné';

  @override
  String get systemCategoriesSection => 'Vstavané';

  @override
  String get noCustomCategories =>
      'Zatiaľ nemáte vlastné kategórie. Ťuknutím nejakú pridáte.';

  @override
  String get categoryHidden => 'Skryté';

  @override
  String get hideCategory => 'Skryť';

  @override
  String get showCategory => 'Znova zobraziť';

  @override
  String deleteCategoryTitle(String name) {
    return 'Odstrániť kategóriu $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Vašich transakcií ani rozpočtov sa to netýka. Používanú kategóriu možno len skryť, nie odstrániť.';

  @override
  String get accountGroupInfo => 'Informácie';

  @override
  String get contactUs => 'Kontaktujte nás';

  @override
  String get registerAgreement =>
      'Vytvorením účtu súhlasíte s [Podmienkami používania] a [Zásadami ochrany súkromia].';

  @override
  String get termsOfUse => 'Podmienky používania';

  @override
  String get privacyPolicy => 'Zásady ochrany súkromia';

  @override
  String get openSourceLicenses => 'Licencie open source';

  @override
  String get aboutDescription =>
      'Sledujte výdavky, peňaženky, rozpočty a ciele sporenia.';

  @override
  String get faqCurrencyQ =>
      'Prečo sa moja peňaženka v USD nepripočítava k súčtu?';

  @override
  String get faqCurrencyA =>
      'Každá mena sa počíta osobitne a nikdy sa neprepočítava. Kurzy sa menia každý deň, takže spoločný súčet by nebol skutočným zostatkom.';

  @override
  String get faqFutureQ => 'Počítajú sa budúce transakcie do rozpočtu?';

  @override
  String get faqFutureA =>
      'Zatiaľ nie. Transakcia zapísaná vopred sa počíta ako minutá, až keď nastane jej dátum.';

  @override
  String get faqAllowanceQ => 'Ako sa počíta „Dnes môžete minúť“?';

  @override
  String get faqAllowanceA =>
      'Je to zvyšok mesačného rozpočtu vydelený počtom zostávajúcich dní vrátane dneška. Ak nemáte mesačný rozpočet, karta sa nezobrazuje.';

  @override
  String get faqOfflineQ => 'Môžem aplikáciu používať offline?';

  @override
  String get faqOfflineA =>
      'Áno, pre peňaženky, transakcie a rozpočty: odošlú sa, keď budete znova online. Kategórie, pripomienky a opakované transakcie vyžadujú pripojenie.';

  @override
  String get faqCategoryQ => 'Prečo nemôžem odstrániť kategóriu?';

  @override
  String get faqCategoryA =>
      'Kategóriu použitú v transakcii, rozpočte alebo opakovanom pravidle možno len skryť. Pri výbere sa už nezobrazí, ale história zostane zachovaná.';

  @override
  String get faqDeviceQ => 'Prídem o údaje, keď zmením telefón?';

  @override
  String get faqDeviceA =>
      'Nie. Prihláste sa rovnakým účtom a údaje sa stiahnu automaticky. Najprv však otvorte aplikáciu online na starom telefóne, aby sa odoslali záznamy pridané offline.';

  @override
  String get comingSoon => 'Už čoskoro';

  @override
  String get plansComingSoonMessage =>
      'Tieto plány sa ešte pripravujú a zatiaľ ich nemožno kúpiť. Všetko v bezplatnej verzii funguje ako doteraz.';

  @override
  String get transactionTypeLabel => 'Typ transakcie';

  @override
  String get categoryTypeLabel => 'Typ kategórie';

  @override
  String get clearFilter => 'Zrušiť filter';

  @override
  String get shareWallet => 'Zdieľať peňaženku';

  @override
  String get inviteByEmail => 'Pozvať e-mailom';

  @override
  String get shareWalletExplanation =>
      'Pozvaní ľudia musia pozvánku prijať, až potom peňaženku uvidia. Uvidia všetky jej transakcie a názvy kategórií, ktoré ste vytvorili. Upraviť alebo odstrániť peňaženku a pozývať ďalších môžete len vy.';

  @override
  String get shareWaiting => 'Čaká na prijatie';

  @override
  String get permissionView => 'Len zobrazenie';

  @override
  String get permissionWrite => 'Môže pridávať transakcie';

  @override
  String get permissionViewDescription =>
      'Vidí zostatok a transakcie, ale nemôže nič meniť.';

  @override
  String get permissionWriteDescription =>
      'Môže pridávať transakcie a upravovať alebo odstraňovať tie vlastné.';

  @override
  String get removeMember => 'Odobrať z peňaženky';

  @override
  String get cancelInvitation => 'Zrušiť pozvánku';

  @override
  String get shareEmptyTitle => 'Túto peňaženku zatiaľ nezdieľate';

  @override
  String get shareEmptyHint =>
      'Pozvite niekoho e-mailom a veďte peňaženku spoločne.';

  @override
  String get inviteEmailHint => 'E-mail pozývanej osoby';

  @override
  String get inviteExplanation =>
      'Dostane e-mail a pozvánku uvidí v aplikácii po prihlásení presne týmto e-mailom. Ak nemá účet, uvidí ju po registrácii s týmto e-mailom.';

  @override
  String get sendInvitation => 'Odoslať pozvánku';

  @override
  String get walletInvitations => 'Pozvánky do peňaženiek';

  @override
  String get noInvitationsTitle => 'Žiadne pozvánky';

  @override
  String get noInvitationsHint =>
      'Keď vás niekto pozve na zdieľanie peňaženky, zobrazí sa to tu.';

  @override
  String get declineInvitation => 'Odmietnuť';

  @override
  String get acceptInvitation => 'Prijať';

  @override
  String get sharedWithMe => 'Zdieľané s vami';

  @override
  String get walletOwnerLabel => 'Vlastník';

  @override
  String get yourPermissionLabel => 'Vaše oprávnenie';

  @override
  String get leaveWallet => 'Opustiť túto peňaženku';

  @override
  String get readOnlyTransactionNote =>
      'Túto transakciu si môžete len zobraziť.';

  @override
  String changePermissionTo(String permission) {
    return 'Zmeniť na: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name už túto peňaženku neuvidí. Transakcie pridané touto osobou zostanú.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Pozvánka odoslaná na $email prestane platiť.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Pozýva vás $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Čaká: $count';
  }

  @override
  String get walletEventsShared =>
      'Ľudia, ktorí zdieľajú peňaženku, vidia aj udalosti k nej priradené.';

  @override
  String walletOfOwner(String name) {
    return 'Vlastník: $name';
  }

  @override
  String recordedBy(String name) {
    return 'pridané používateľom $name';
  }

  @override
  String get recordedByMe => 'Pridali ste vy';

  @override
  String get recorder => 'Pridal(a)';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Peňaženku $wallet už neuvidíte. Vami pridané transakcie zostanú v peňaženke používateľa $owner.';
  }

  @override
  String get verifyEmail => 'Overiť e-mail';

  @override
  String get emailNotVerified => 'Neoverené';

  @override
  String get wrongEmailGoBack => 'Nesprávny e-mail? Vráťte sa a opravte ho';

  @override
  String get verifyEmailReason =>
      'Pozvánky do peňaženiek sa posielajú e-mailom, takže aplikácia potrebuje vedieť, že adresa je vaša.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Overte e-mail a zobrazia sa pozvánky';

  @override
  String verificationCodeSent(String email) {
    return 'Na $email sme poslali 6-miestny kód. Platí 15 minút. Skontrolujte aj priečinok so spamom.';
  }

  @override
  String get resendCode => 'Odoslať kód znova';

  @override
  String resendCodeIn(int seconds) {
    return 'Odoslať kód znova o $seconds s';
  }

  @override
  String get confirmCode => 'Overiť';

  @override
  String get appLock => 'Zámok aplikácie';

  @override
  String get appLockWithPin => 'Zamknúť kódom PIN';

  @override
  String get appLockOn => 'Zapnuté';

  @override
  String get appLockOff => 'Vypnuté';

  @override
  String get appLockExplain =>
      'Aplikácia sa zamkne pri ďalšom otvorení alebo keď ju opustíte na 30 sekúnd a dlhšie. Odhlásením sa zámok vypne.';

  @override
  String get unlockWithBiometrics => 'Odomykať odtlačkom prsta alebo tvárou';

  @override
  String get biometricReason => 'Potvrďte svoju totožnosť a otvorte aplikáciu';

  @override
  String get changePin => 'Zmeniť PIN';

  @override
  String get createPin => 'Vytvoriť PIN';

  @override
  String get createPinHint => 'Zvoľte číslice, ktoré poznáte len vy';

  @override
  String get repeatPin => 'Zopakujte PIN';

  @override
  String get repeatPinHint => 'Zadajte znova rovnaké číslice';

  @override
  String get useFourDigitPin => 'Použiť štvormiestny PIN';

  @override
  String get useSixDigitPin => 'Použiť šesťmiestny PIN';

  @override
  String get enterPin => 'Zadajte PIN';

  @override
  String get enterCurrentPin => 'Zadajte súčasný PIN';

  @override
  String get wrongPin => 'Nesprávny PIN';

  @override
  String get pinMismatch => 'Kódy PIN sa nezhodujú. Začnite znova.';

  @override
  String get pinTooEasy => 'Tento PIN sa dá príliš ľahko uhádnuť. Zvoľte iný.';

  @override
  String get pinErase => 'Vymazať jednu číslicu';

  @override
  String get forgotPin => 'Zabudnutý PIN';

  @override
  String get forgotPinExplain =>
      'Budete odhlásení. Znova sa prihláste a nastavte nový PIN. Údaje v tomto zariadení zostanú.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekúnd',
      many: '$seconds sekundy',
      few: '$seconds sekundy',
      one: '$seconds sekundu',
    );
    return 'Príliš veľa chybných pokusov. Skúste to znova o $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Zadané číslice: $count z $total';
  }

  @override
  String get debtBook => 'Kniha dlhov';

  @override
  String get addDebt => 'Pridať dlh';

  @override
  String get debtOwedToMe => 'Dlhujú mi';

  @override
  String get debtIOwe => 'Dlhujem';

  @override
  String get debtSettled => 'Vyrovnané';

  @override
  String get debtTheyOweMe => 'Ešte mi dlhuje';

  @override
  String get debtIOweThem => 'Ešte dlhujem';

  @override
  String get debtCollect => 'Zapísať prijatú splátku';

  @override
  String get debtRepay => 'Zapísať splátku';

  @override
  String get debtSetReminder => 'Nastaviť pripomienku';

  @override
  String get debtPerson => 'Dlžník/veriteľ';

  @override
  String get debtPersonHint => 'Zadajte meno';

  @override
  String debtSamePerson(String name) {
    return 'Použiť meno, ktoré už je v knihe dlhov: $name';
  }

  @override
  String get debtRename => 'Premenovať alebo zlúčiť';

  @override
  String debtMergeWith(String target) {
    return 'Zlúčiť: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Premenovať $source na $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Všetky pôžičky a splátky pod menom $source dostanú nové meno.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Všetky pôžičky a splátky pod menom $source sa presunú pod meno $target. Zlúčte ich len vtedy, ak ide o tú istú osobu, pretože sa to nedá vrátiť späť.';
  }

  @override
  String get debtDueDate => 'Splatnosť';

  @override
  String get debtNoDueDate => 'Bez splatnosti';

  @override
  String get debtClearDueDate => 'Zrušiť splatnosť';

  @override
  String get debtDueToday => 'Splatné dnes';

  @override
  String get debtUnnamed => 'Bez mena';

  @override
  String get debtUnnamedHint => 'Pridajte meno, aby sa zahrnulo do knihy dlhov';

  @override
  String get debtNotCountedYet => 'nadchádzajúce, zatiaľ nezapočítané';

  @override
  String get debtPersonEmpty => 'Tu už nič nezostáva.';

  @override
  String get debtBookEmpty =>
      'Zatiaľ žiadne dlhy. Zapíšte požičané alebo vypožičané peniaze s menom a aplikácia bude sledovať, koľko zostáva.';

  @override
  String get debtBookExplain =>
      'Zostatky vychádzajú z transakcií typu Dlhy, ktoré majú meno. Keď sa časť vráti, zapíšte splátku s rovnakým menom. Úroky zapisujte ako samostatný príjem alebo výdavok.';

  @override
  String debtDueOn(String date) {
    return 'Splatnosť $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní po splatnosti',
      many: '$days dňa po splatnosti',
      few: '$days dni po splatnosti',
      one: '$days deň po splatnosti',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dlhov bez mena',
      many: '$count dlhu bez mena',
      few: '$count dlhy bez mena',
      one: '$count dlh bez mena',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Vybrať od: $name ($amount)';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Splatiť: $name ($amount)';
  }

  @override
  String get quickEntry => 'Rýchly zápis';

  @override
  String get quickEntryHint => 'napr. káva 2,50';

  @override
  String get quickEntryExamples =>
      'Napíšte riadok so sumou a aplikácia vyberie kategóriu:\n• obed 7 včera\n• benzín 40 v pondelok\n• požičané Peter 50';

  @override
  String get quickEntryNoAmount => 'Zatiaľ bez sumy';

  @override
  String get quickEntryEditMore => 'Upraviť viac';

  @override
  String get quickEntryDate => 'Dátum';

  @override
  String get importFile => 'Import z CSV/Excel';

  @override
  String get importIntro =>
      'Preneste transakcie z inej aplikácie alebo tabuľky.';

  @override
  String get importHelp =>
      'Súbor .xlsx alebo .csv so stĺpcom dátumu a stĺpcom sumy. Použijú sa aj stĺpce kategórie, peňaženky a poznámky, ak tam sú.\n\nPred importom všetko skontrolujete a hneď po ňom ho môžete vrátiť späť.';

  @override
  String get importChooseFile => 'Vybrať súbor';

  @override
  String get importOtherFile => 'Vybrať iný súbor';

  @override
  String get importNeedWallet =>
      'Pred importom vytvorte aspoň jednu peňaženku.';

  @override
  String get importColumns => 'Stĺpce v súbore';

  @override
  String get importColumnsMissing =>
      'Určte, ktoré stĺpce obsahujú dátum a sumu.';

  @override
  String get importColumnNone => 'Žiadna';

  @override
  String get importFieldDate => 'Dátum';

  @override
  String get importFieldAmount => 'Suma';

  @override
  String get importFieldMoneyIn => 'Prichádzajúce';

  @override
  String get importFieldMoneyOut => 'Odchádzajúce';

  @override
  String get importFieldType => 'Typ (príjem/výdavok)';

  @override
  String get importFieldCategory => 'Kategória';

  @override
  String get importFieldWallet => 'Peňaženka';

  @override
  String get importFieldCurrency => 'Mena';

  @override
  String get importFieldNote => 'Poznámka';

  @override
  String get importFieldPerson => 'Dlžník/veriteľ';

  @override
  String get importFieldDueDate => 'Splatnosť';

  @override
  String get importWallets => 'Importovať do peňaženky';

  @override
  String get importWalletUnnamed => 'Všetky transakcie';

  @override
  String get importCategories => 'Kategórie, ktoré v aplikácii zatiaľ nie sú';

  @override
  String get importCategoryUnnamed => 'Kategória neuvedená';

  @override
  String get importSimilarNames => 'Podobné mená';

  @override
  String get importSimilarNamesHelp =>
      'Zapnite, ak ide o tú istú osobu, aby ju kniha dlhov nerozdelila na dve.';

  @override
  String importRecordAs(String name, String target) {
    return 'Zapísať $name ako $target';
  }

  @override
  String get importKeepBalance => 'Zachovať zostatky peňaženiek';

  @override
  String get importKeepBalanceHelp =>
      'Zapnite, ak sú zostatky už správne: aplikácia pridá pred prvú transakciu jednu úpravu. Pri novej prázdnej peňaženke vypnite.';

  @override
  String get importBalanceAfter => 'Zostatok po importe';

  @override
  String get importSample => 'Náhľad';

  @override
  String get importNothing => 'Žiadne nové transakcie na import.';

  @override
  String get importTransfersNote =>
      'Prevody sa ukladajú ako úpravy zostatku, nie ako príjem alebo výdavok.';

  @override
  String get importUndo => 'Vrátiť späť';

  @override
  String get importUndone => 'Vrátené späť. Novo vytvorené kategórie zostali.';

  @override
  String get importFinish => 'Hotovo';

  @override
  String get importNoGroup =>
      'Skupiny kategórií ešte nie sú načítané. Pripojte sa k internetu a skúste to znova.';

  @override
  String importCategoryNew(String name) {
    return 'Vytvoriť „$name“';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcií',
      many: '$count transakcie',
      few: '$count transakcie',
      one: '$count transakcia',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count riadkov',
      many: '$count riadka',
      few: '$count riadky',
      one: '$count riadok',
    );
    return 'Nepodarilo sa importovať $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Riadok $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preskočených $count transakcií, ktoré už sú',
      many: 'Preskočené $count transakcie, ktoré už sú',
      few: 'Preskočené $count transakcie, ktoré už sú',
      one: 'Preskočená $count transakcia, ktorá už je',
    );
    return '$_temp0 vo vašich záznamoch.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcií',
      many: '$count transakcie',
      few: '$count transakcie',
      one: '$count transakciu',
    );
    return 'Importovať $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importovaných $count transakcií',
      many: 'Importované $count transakcie',
      few: 'Importované $count transakcie',
      one: 'Importovaná $count transakcia',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcií',
      many: '$count transakcie',
      few: '$count transakcie',
      one: '$count transakcia',
    );
    return '$_temp0, $from až $to';
  }

  @override
  String get events => 'Udalosti';

  @override
  String get eventAdd => 'Pridať udalosť';

  @override
  String get eventNew => 'Nová udalosť';

  @override
  String get eventEdit => 'Upraviť udalosť';

  @override
  String get eventEmpty => 'Zatiaľ žiadne udalosti';

  @override
  String get eventExplanation =>
      'Zoskupte príjmy a výdavky jednej príležitosti, napríklad cesty alebo svadby, a zistite, koľko stála.';

  @override
  String get eventRunning => 'Prebiehajúce';

  @override
  String get eventFinished => 'Ukončené';

  @override
  String get eventLoadFailed => 'Udalosti sa nepodarilo načítať';

  @override
  String get eventName => 'Názov udalosti';

  @override
  String get eventNameHint => 'Napríklad: Cesta do Da Nangu';

  @override
  String get eventStart => 'Dátum začiatku';

  @override
  String get eventEnd => 'Dátum ukončenia';

  @override
  String get eventNoEnd => 'Nenastavené';

  @override
  String get eventWallet => 'Peňaženka';

  @override
  String get eventAllWallets => 'Všetky moje peňaženky';

  @override
  String get eventEndBeforeStart =>
      'Dátum konca nesmie byť skôr ako dátum začiatku.';

  @override
  String eventFromDate(String date) {
    return 'Z: $date';
  }

  @override
  String get eventSpent => 'Minuté';

  @override
  String get eventReceived => 'Prijaté';

  @override
  String get eventNothingYet => 'Žiadne transakcie';

  @override
  String get eventNoTransactions =>
      'Zatiaľ žiadne transakcie. Vyberte túto udalosť v časti Ďalšie podrobnosti pri pridávaní transakcie alebo zapnite cestovný režim a vyberie sa sama.';

  @override
  String get eventNone => 'Bez udalosti';

  @override
  String get eventChoose => 'Vyberte udalosť';

  @override
  String get eventDeleteTitle => 'Odstrániť udalosť';

  @override
  String eventDeleteMessage(String name) {
    return 'Odstrániť „$name“? Transakcie zostanú vo vašich záznamoch.';
  }

  @override
  String get travelMode => 'Cestovný režim';

  @override
  String get travelModeHelp =>
      'Nové transakcie sa automaticky zaradia do tejto udalosti. Po jej skončení sa režim vypne.';

  @override
  String get travelModeOn => 'Zapnuté';

  @override
  String get moreDetails => 'Ďalšie podrobnosti';

  @override
  String get excludeFromReport => 'Vylúčiť z reportu';

  @override
  String get excludeFromReportHelp =>
      'Naďalej mení zostatok peňaženky, ale nepočíta sa do príjmov, výdavkov, rozpočtov ani reportov.';

  @override
  String get excludedIncomeRow => 'Príjmy vylúčené z reportu';

  @override
  String get excludedExpenseRow => 'Výdavky vylúčené z reportu';

  @override
  String get transferFee => 'Poplatok za prevod';

  @override
  String get transferFeeAdd => 'Pridať poplatok';

  @override
  String get transferFeeHelp =>
      'Poplatok sa zapíše ako samostatný výdavok v zdrojovej peňaženke.';

  @override
  String get transferFeeCategory => 'Kategória poplatku';

  @override
  String get transferFeeNote => 'Poplatok za prevod';

  @override
  String suggestedCategory(String name) {
    return 'Návrh: $name';
  }

  @override
  String get walletTypeCredit => 'Kreditná karta';

  @override
  String get walletTypeCreditSubtitle =>
      'Sledujte limit, dlh a dátum splatnosti';

  @override
  String get creditLimit => 'Úverový limit';

  @override
  String get creditOwed => 'Dlžná suma';

  @override
  String get creditOwedAtStart => 'Počiatočná dlžná suma';

  @override
  String get creditOwedHelp =>
      'Zadajte zostatok z posledného výpisu. Každý výdavok kartou dlh zvýši, prevod peňazí na kartu ho spláca.';

  @override
  String get creditAvailable => 'Dostupný úver';

  @override
  String get statementDay => 'Deň výpisu';

  @override
  String get paymentDueDay => 'Deň splatnosti';

  @override
  String dayOfEveryMonth(int day) {
    return '$day. deň každého mesiaca';
  }

  @override
  String get dayOfMonthNote =>
      'V mesiacoch, kde tento deň nie je, sa použije posledný deň mesiaca.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'o $days dní',
      many: 'o $days dňa',
      few: 'o $days dni',
      one: 'zajtra',
      zero: 'dnes',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'splatné o $days dní',
      many: 'splatné o $days dňa',
      few: 'splatné o $days dni',
      one: 'splatné zajtra',
      zero: 'splatné dnes',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Dlhujete $amount';
  }

  @override
  String get nextDueDate => 'Ďalšia splatnosť';

  @override
  String get payCredit => 'Splatiť kartu';

  @override
  String get archived => 'Archivované';

  @override
  String get archiveWallet => 'Archivovať peňaženku';

  @override
  String get unarchiveWallet => 'Znova používať túto peňaženku';

  @override
  String archiveWalletTitle(String name) {
    return 'Archivovať peňaženku $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Peňaženka zmizne z výberov a prestane sa počítať do celkového zostatku. Staršie transakcie zostanú v záznamoch a reportoch.\n\nOpakované transakcie tejto peňaženky sa vypnú. Ak ju začnete znova používať, budete ich musieť sami zapnúť.';

  @override
  String get archivedWalletNote =>
      'Táto peňaženka je archivovaná, takže do nej nemožno pridávať transakcie.';

  @override
  String get walletEditHint =>
      'Poradie zmeníte potiahnutím úchytu vľavo. Vypnutím prepínača peňaženku vynecháte zo súčtu.';

  @override
  String get walletCategories => 'Kategórie peňaženky';

  @override
  String get walletCategoriesAll => 'Používajú sa všetky kategórie';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategórií vypnutých',
      many: '$count kategórie vypnuté',
      few: '$count kategórie vypnuté',
      one: '$count kategória vypnutá',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Vypnuté kategórie sa pri pridávaní transakcií do tejto peňaženky nezobrazia. Staršie transakcie a reporty sa nezmenia.';

  @override
  String get turnAllOn => 'Zapnúť všetky';

  @override
  String get turnAllOff => 'Vypnúť všetky';

  @override
  String get categoryWallets => 'Peňaženky, ktoré ju používajú';

  @override
  String get categoryWalletsHelp =>
      'Keď kategóriu pre peňaženku vypnete, pri pridávaní transakcií do nej sa nezobrazí. Staršie transakcie a reporty sa nezmenia.';

  @override
  String get mergeCategory => 'Zlúčiť s inou';

  @override
  String get mergeAction => 'Zlúčiť';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Zlúčiť $source do $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcií sa presunie',
      many: '$count transakcie sa presunie',
      few: '$count transakcie sa presunú',
      one: '$count transakcia sa presunie',
    );
    return '$_temp0 do $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count podkategórií sa presunie',
      many: '$count podkategórie sa presunie',
      few: '$count podkategórie sa presunú',
      one: '$count podkategória sa presunie',
    );
    return '$_temp0 do $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozpočtov sa presunie',
      many: '$count rozpočtu sa presunie',
      few: '$count rozpočty sa presunú',
      one: '$count rozpočet sa presunie',
    );
    return '$_temp0 do $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozpočtov sa odstráni',
      many: '$count rozpočtu sa odstráni',
      few: '$count rozpočty sa odstránia',
      one: '$count rozpočet sa odstráni',
    );
    return '$_temp0, pretože $target už na toto obdobie rozpočet má.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Kategória $source sa odstráni. Túto akciu nemožno vrátiť.';
  }

  @override
  String get noMergeTarget =>
      'Nie je tu žiadna kategória rovnakého typu, s ktorou by sa dalo zlúčiť.';

  @override
  String get sortCategories => 'Zoradiť';

  @override
  String get sortByName => 'Podľa názvu';

  @override
  String get sortByFrequency => 'Najpoužívanejšie';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transakcií',
      many: '$countString transakcie',
      few: '$countString transakcie',
      one: '$countString transakcia',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Zostatok na konci dňa';

  @override
  String get viewMode => 'Zobraziť ako';

  @override
  String get viewByTransaction => 'Podľa transakcií';

  @override
  String get viewByCategory => 'Podľa kategórií';

  @override
  String get viewCalendar => 'Kalendár';

  @override
  String get calendarTitle => 'Kalendár transakcií';

  @override
  String get calendarDayEmpty => 'V tento deň nie sú žiadne transakcie.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Bunky dní ukazujú len $currency. Ťuknutím na deň zobrazíte všetky transakcie.';
  }

  @override
  String get advancedSearch => 'Pokročilé hľadanie';

  @override
  String get searchResults => 'Výsledky hľadania';

  @override
  String get searchResetFilters => 'Obnoviť predvolené';

  @override
  String get allCategoriesOption => 'Všetky kategórie';

  @override
  String get amountFrom => 'Suma od';

  @override
  String get amountTo => 'Suma do';

  @override
  String get anyDate => 'Akákoľvek';

  @override
  String get amountRangeInvalid => 'Dolná suma nesmie byť vyššia ako horná.';

  @override
  String get searchNothingFound =>
      'Žiadne zodpovedajúce transakcie. Skúste menej podmienok.';

  @override
  String get searchTotalsNote =>
      'Prichádzajúce a odchádzajúce peniaze nezahŕňajú prevody, úpravy zostatku ani transakcie vylúčené z reportov.';

  @override
  String get duplicateTitle => 'Duplikovať transakciu';

  @override
  String get duplicateNotCopied => 'Fotky a dátum splatnosti sa nekopírujú.';

  @override
  String get duplicateEditFirst => 'Pred uložením upraviť';

  @override
  String get duplicateDone => 'Transakcia zduplikovaná';

  @override
  String duplicateDoneOn(String date) {
    return 'Dátum novej transakcie je $date.';
  }

  @override
  String get viewAction => 'Zobraziť';

  @override
  String get previousDay => 'Predchádzajúci deň';

  @override
  String get nextDay => 'Ďalší deň';

  @override
  String get photos => 'Fotky';

  @override
  String photosHelp(int max) {
    return 'Bločky, faktúry... maximálny počet fotiek: $max.';
  }

  @override
  String get addPhoto => 'Pridať fotku';

  @override
  String get removePhoto => 'Odobrať fotku';

  @override
  String get takePhoto => 'Odfotiť';

  @override
  String get chooseFromLibrary => 'Vybrať z galérie';

  @override
  String get photoOpenFailed =>
      'Fotoaparát ani galériu sa nepodarilo otvoriť. Skontrolujte povolenia aplikácie v nastaveniach zariadenia.';

  @override
  String photoUnsupported(int size) {
    return 'Túto fotku nemožno použiť. Vyberte JPG, PNG alebo WebP do $size MB.';
  }

  @override
  String get photoLoadFailed => 'Fotka sa nenačítala';

  @override
  String photoCounter(int index, int total) {
    return 'Fotka $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Rozpočet zahŕňa';

  @override
  String get budgetScopeTotalHelp => 'Všetky výdavky v období';

  @override
  String get budgetScopeCategoriesHelp =>
      'Jedna alebo viac kategórií so spoločným limitom';

  @override
  String get remainingCategories => 'Zostávajúce kategórie';

  @override
  String get budgetScopeRemainingHelp =>
      'Výdavky v kategóriách bez vlastného rozpočtu na rovnaké obdobie';

  @override
  String doneWithCount(int count) {
    return 'Hotovo ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Zahrnuté v: $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Rozpočet „$name“ na obdobie $range už existuje. Upravte ho alebo vyberte iné kategórie či iné obdobie.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names a ďalšie ($count)';
  }

  @override
  String get finishedBudgets => 'Ukončené rozpočty';

  @override
  String get noFinishedBudgets =>
      'Zatiaľ žiadne ukončené rozpočty. Zobrazia sa tu po skončení svojho obdobia.';

  @override
  String get firstDayOfMonthLabel => 'Prvý deň mesiaca';

  @override
  String get firstDayOfMonthHelp =>
      'Zvoľte deň výplaty, aby „tento mesiac“ trval od tohto dňa do dňa pred ním v ďalšom mesiaci. Platí pre prehľad, transakcie, reporty a nové rozpočty v tomto zariadení. Existujúce rozpočty si obdobie ponechajú.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Priemer za predchádzajúcich $count mesiacov',
      many: 'Priemer za predchádzajúcich $count mesiaca',
      few: 'Priemer za predchádzajúce $count mesiace',
      one: 'Priemer za predchádzajúci mesiac',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Predchádzajúci mesiac';

  @override
  String get byMemberTitle => 'Podľa členov';

  @override
  String get byMemberMe => 'Vy';

  @override
  String get bills => 'Účty na zaplatenie';

  @override
  String get billAdd => 'Pridať účet na zaplatenie';

  @override
  String get billEdit => 'Upraviť účet na zaplatenie';

  @override
  String get billEmpty => 'Zatiaľ žiadne účty na zaplatenie';

  @override
  String get billExplanation =>
      'Elektrina, voda, internet, školné... Pripomenieme vám splatnosť a výdavok sa zapíše, až keď ťuknete na Zaplatiť.';

  @override
  String get billOverdue => 'Po termíne';

  @override
  String get billDueSoon => 'Splatné do 7 dní';

  @override
  String get billLater => 'Nadchádzajúce';

  @override
  String get billFinished => 'Dokončené';

  @override
  String get billPay => 'Zaplatiť';

  @override
  String get billSkip => 'Preskočiť toto obdobie';

  @override
  String billSkipTitle(String date) {
    return 'Preskočiť obdobie $date?';
  }

  @override
  String get billSkipMessage =>
      'Účet sa posunie do ďalšieho obdobia a žiadny výdavok sa nezapíše.';

  @override
  String get billFinish => 'Ukončiť účet';

  @override
  String get billResume => 'Obnoviť účet';

  @override
  String get billDeleteTitle => 'Odstrániť účet na zaplatenie?';

  @override
  String billDeleteMessage(String name) {
    return 'Odstrániť „$name“? Už zapísané platby zostanú v transakciách.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Splatnosť $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dňa',
      few: '$days dni',
      one: '$days deň',
    );
    return '$_temp0 po termíne';
  }

  @override
  String billLastPaid(String date) {
    return 'Posledné dokončené obdobie: $date';
  }

  @override
  String get billFirstDue => 'Prvá splatnosť';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count účtov',
      many: '$count účtu',
      few: '$count účty',
      one: '$count účet',
    );
    return '$_temp0 na zaplatenie';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, pripomenie zaplatenie $amount ($category) z peňaženky $wallet. Sumu môžete pri každej platbe zmeniť.';
  }

  @override
  String billActionFailed(String message) {
    return 'Nepodarilo sa: $message';
  }

  @override
  String get exportFile => 'Export do CSV/Excel';

  @override
  String get exportTitle => 'Exportovať transakcie';

  @override
  String get exportRange => 'Časové rozpätie';

  @override
  String get exportAllTime => 'Celé obdobie';

  @override
  String get exportLastMonth => 'Minulý mesiac';

  @override
  String get exportThisYear => 'Tento rok';

  @override
  String get exportCustomRange => 'Vlastné';

  @override
  String get exportType => 'Typ transakcie';

  @override
  String get exportAllTypes => 'Všetko';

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
      other: '$count transakcií',
      many: '$count transakcie',
      few: '$count transakcie',
      one: '$count transakcia',
    );
    return 'Na export: $_temp0.';
  }

  @override
  String get exportNothing => 'Výberu nezodpovedajú žiadne transakcie.';

  @override
  String get exportTypeNote =>
      'Prevody a úpravy zostatku sú zahrnuté len pri voľbe „Všetko“.';

  @override
  String get exportOfflineNote =>
      'Ste offline, takže súbor obsahuje len údaje uložené v tomto zariadení.';

  @override
  String get exportAction => 'Exportovať';

  @override
  String exportFailed(String message) {
    return 'Export zlyhal: $message';
  }

  @override
  String get widgetAdd => 'Pridať transakciu';

  @override
  String get agree => 'Súhlasím';

  @override
  String get send => 'Odoslať';

  @override
  String get skip => 'Preskočiť';

  @override
  String get viewPlans => 'Zobraziť plány';

  @override
  String get aiUnavailable =>
      'Táto funkcia nie je dostupná. Skontrolujte pripojenie a skúste to neskôr.';

  @override
  String get aiNeedsPremium =>
      'Skenovanie bločkov a asistent AI vyžadujú plán Premium.';

  @override
  String get aiConsentTitle => 'Odosielanie údajov službe AI';

  @override
  String get aiConsentBody =>
      'Aby táto funkcia fungovala, aplikácia posiela naskenované fotky bločkov, vaše otázky a súvisiace údaje z vašich záznamov (sumy, kategórie, poznámky, názvy peňaženiek, mená ľudí, ktorým dlhujete alebo požičiavate) službe AI Claude, ktorú prevádzkuje Anthropic v USA.\n\nServer aplikácie konverzáciu neukladá. Anthropic môže údaje uchovávať až 30 dní.\n\nKedykoľvek to môžete vypnúť v Nastaveniach.';

  @override
  String get aiConsentSetting => 'Odosielať údaje AI';

  @override
  String get aiConsentOn => 'Povolené';

  @override
  String get aiConsentOff => 'Nepovolené';

  @override
  String get aiConsentRevoke =>
      'Skenovanie bločkov a asistent prestanú fungovať, kým znova neudelíte súhlas.';

  @override
  String get turnOff => 'Vypnúť';

  @override
  String get scanReceipt => 'Skenovať bloček';

  @override
  String get readingReceipt => 'Číta sa bloček...';

  @override
  String get receiptNoAmount =>
      'Sumu na bločku nemožno prečítať. Zadajte ju ručne.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Bloček je v mene $currency, ale nemáte peňaženku v $currency. Pôvodná suma je v poznámke; zadajte prepočítanú sumu.';
  }

  @override
  String get assistant => 'Asistent AI';

  @override
  String get assistantIntro =>
      'Pýtajte sa na svoje výdavky bežnými slovami. Asistent vaše záznamy len číta; nič nepridáva ani nemení.';

  @override
  String get assistantSampleTop => 'Na čo tento mesiac najviac míňam?';

  @override
  String get assistantSampleCompare => 'Kde míňam viac ako minulý mesiac?';

  @override
  String get assistantSampleBudget => 'Ktoré rozpočty sa míňajú?';

  @override
  String get assistantHint => 'Napíšte otázku';

  @override
  String get assistantThinking => 'Prechádzam vaše záznamy...';

  @override
  String get assistantDisclaimer =>
      'AI sa môže mýliť. Dôležité údaje si overte.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dnes zostáva $count otázok',
      many: 'Dnes zostáva $count otázky',
      few: 'Dnes zostávajú $count otázky',
      one: 'Dnes zostáva $count otázka',
    );
    return '$_temp0.';
  }

  @override
  String get bankInbox => 'Bankové transakcie';

  @override
  String bankItemsWaiting(int count) {
    return 'Bankové transakcie na kontrolu: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Nie je čo kontrolovať. Keď banka ohlási prichádzajúce alebo odchádzajúce peniaze, zobrazia sa tu na potvrdenie.';

  @override
  String get bankRecord => 'Zapísať';

  @override
  String get bankMaybeRecorded =>
      'Vo vašich záznamoch už v tento deň rovnaká suma je.';

  @override
  String get bankNeedsVndWallet =>
      'Potrebujete peňaženku vo VND, ktorá ešte nie je prepojená.';

  @override
  String get bankReadTitle => 'Čítať bankové upozornenia';

  @override
  String get bankReadSubtitle => 'Spracúva sa v tomto zariadení';

  @override
  String get bankReadDisclosure =>
      'Aplikácia bude čítať upozornenia bankových aplikácií a e-peňaženiek, aby našla prichádzajúce a odchádzajúce peniaze, aj keď je zatvorená.\n\nUpozornenia zostávajú v tomto zariadení a nikdy sa neposielajú na server. Aplikácia neukladá upozornenia s kódmi OTP a ostatné aplikácie ignoruje.\n\nNa ďalšej obrazovke túto aplikáciu zapnite v zozname Androidu.';

  @override
  String get bankReadOffTitle => 'Prestať čítať upozornenia';

  @override
  String get bankReadOffBody =>
      'Položky z upozornení, ktoré ste nezapísali, sa odstránia. Zapísané transakcie zostanú.';

  @override
  String get bankLinks => 'Prepojenia s bankou';

  @override
  String get bankLinksSubtitle => 'Prijímať transakcie cez SePay';

  @override
  String get bankLinkIntro =>
      'SePay je služba, ktorá sleduje zmeny zostatku. Založíte si v nej účet a prepojíte banku. Táto aplikácia nikdy nežiada heslo do vašej banky ani ho nevidí.';

  @override
  String get bankLinkAdd => 'Prepojiť peňaženku';

  @override
  String get bankLinkPickWallet => 'Peňaženka pre bankový účet';

  @override
  String get bankLinkWaiting => 'Zatiaľ neprišli žiadne transakcie';

  @override
  String bankLinkLast(String date) {
    return 'Naposledy prijaté: $date';
  }

  @override
  String get bankLinkNewKey => 'Nový kľúč';

  @override
  String get bankLinkNewKeyConfirm =>
      'Starý kľúč prestane fungovať. Vložte do SePay nový kľúč, aby transakcie ďalej prichádzali.';

  @override
  String get bankLinkRemove => 'Zrušiť prepojenie';

  @override
  String get bankLinkRemoveConfirm =>
      'Nezapísané položky tejto peňaženky sa odstránia. Zapísané transakcie zostanú.';

  @override
  String get bankLinkStep1 =>
      'Vytvorte si účet na sepay.vn a pridajte svoj bankový účet.';

  @override
  String get bankLinkStep2 =>
      'Otvorte WebHooks, pridajte webhook a vyberte prichádzajúce aj odchádzajúce peniaze.';

  @override
  String get bankLinkStep3 => 'Adresu nižšie vložte ako volanú URL.';

  @override
  String get bankLinkStep4 => 'Vyberte overenie API Key a vložte kľúč nižšie.';

  @override
  String get bankLinkUrl => 'Adresa webhooku';

  @override
  String get bankLinkKey => 'Kľúč';

  @override
  String get bankLinkKeyOnce =>
      'Kľúč sa zobrazí len raz. Ktokoľvek ho má, môže do vášho zoznamu posielať falošné položky, preto ho nikomu neukazujte.';

  @override
  String get bankNeedsWallet => 'Na zápis potrebujete peňaženku vo VND.';

  @override
  String get errorUnexpected => 'Niečo sa pokazilo. Skúste to znova.';

  @override
  String get errorTimeout =>
      'Server neodpovedal včas. Skontrolujte pripojenie a skúste to znova.';

  @override
  String get errorOffline =>
      'K serveru sa nedá pripojiť. Skontrolujte pripojenie a skúste to znova.';

  @override
  String get errorCancelled => 'Požiadavka bola zrušená.';

  @override
  String get errorInsecure => 'Pripojenie k serveru nie je zabezpečené.';

  @override
  String get errorDeviceLimit => 'Dosiahli ste limit zariadení svojho plánu.';

  @override
  String get errorBadRequest => 'Niektoré údaje nie sú platné.';

  @override
  String get errorSessionExpired => 'Relácia vypršala. Prihláste sa znova.';

  @override
  String get errorForbidden => 'Na túto akciu nemáte oprávnenie.';

  @override
  String get errorNotFound => 'Nič sa nenašlo.';

  @override
  String get errorConflict => 'Už existuje.';

  @override
  String get errorServer => 'Server má problémy. Skúste to neskôr.';

  @override
  String get typeDebt => 'Pôžička';

  @override
  String get typeTransferOut => 'Odchádzajúci prevod';

  @override
  String get typeTransferIn => 'Prichádzajúci prevod';

  @override
  String get transferInTitle => 'Prijatý prevod';

  @override
  String transferTo(String wallet) {
    return 'Do: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Z: $wallet';
  }

  @override
  String get periodFuture => 'Nadchádzajúce';

  @override
  String get periodThisQuarter => 'Tento štvrťrok';

  @override
  String get periodLastQuarter => 'Minulý štvrťrok';

  @override
  String get periodLastYear => 'Minulý rok';

  @override
  String get modeDay => 'Podľa dní';

  @override
  String get modeWeek => 'Podľa týždňov';

  @override
  String get modeMonth => 'Podľa mesiacov';

  @override
  String get modeQuarter => 'Podľa štvrťrokov';

  @override
  String get modeYear => 'Podľa rokov';

  @override
  String get modeCustom => 'Vlastné rozpätie';

  @override
  String get periodAll => 'Celé obdobie';

  @override
  String get freqDaily => 'Denne';

  @override
  String get freqWeekly => 'Týždenne';

  @override
  String get freqBiweekly => 'Každé dva týždne';

  @override
  String get freqMonthly => 'Mesačne';

  @override
  String get freqQuarterly => 'Štvrťročne';

  @override
  String get freqYearly => 'Ročne';

  @override
  String get reminderTypeGoal => 'Cieľ';

  @override
  String get unknownDevice => 'Nepomenované zariadenie';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pred $count dňami',
      many: 'pred $count dňa',
      few: 'pred $count dňami',
      one: 'pred $count dňom',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pred $count mesiacmi',
      many: 'pred $count mesiaca',
      few: 'pred $count mesiacmi',
      one: 'pred $count mesiacom',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Bankový účet';

  @override
  String get walletTypeSavingsLabel => 'Sporenie';

  @override
  String get allWalletsScope => 'Všetky peňaženky';

  @override
  String get transactionsLoadFailed => 'Transakcie sa nepodarilo načítať';

  @override
  String get notificationChannel => 'Upozornenia';

  @override
  String get notificationsTitle => 'Upozornenia';

  @override
  String get noNotificationsYet => 'Zatiaľ žiadne upozornenia';

  @override
  String get notificationsExplanation =>
      'Tu sa zobrazia pripomienky, účty na zaplatenie, rozpočty a zmeny v zdieľaných peňaženkách.';

  @override
  String get couldNotLoadNotifications => 'Upozornenia sa nepodarilo načítať';

  @override
  String get unreadLabel => 'Neprečítané';

  @override
  String get csvType => 'Typ';

  @override
  String get csvCurrency => 'Mena';

  @override
  String get importBadDate => 'Dátum sa nepodarilo prečítať';

  @override
  String get importBadAmount => 'Sumu sa nepodarilo prečítať';

  @override
  String get importZeroAmount => 'Suma je 0';

  @override
  String get importAmountTooLarge => 'Suma je príliš veľká';

  @override
  String get importEmptyFile => 'Súbor je prázdny.';

  @override
  String get importFileTooLarge =>
      'Súbor je príliš veľký (najviac 10 MB). Rozdeľte ho na menšie súbory.';

  @override
  String get importNoData => 'Súbor neobsahuje údaje.';

  @override
  String get importBadEncoding =>
      'Text v tomto súbore sa nepodarilo prečítať. Uložte ho znova ako .xlsx alebo „CSV UTF-8“.';

  @override
  String get importOldExcel =>
      'Staré súbory Excelu (.xls) a súbory chránené heslom nemožno prečítať. Otvorte súbor v Exceli a uložte ho ako .xlsx alebo .csv.';

  @override
  String get importBadExcel =>
      'Tento súbor Excelu sa nepodarilo prečítať. Otvorte ho v Exceli a znova uložte.';

  @override
  String get importExcelTooLarge =>
      'Súbor Excelu je príliš veľký. Rozdeľte ho na menšie súbory.';

  @override
  String get importExcelNoData => 'Súbor Excelu neobsahuje údaje.';

  @override
  String importColumn(int number) {
    return 'Stĺpec $number';
  }

  @override
  String get uncategorized => 'Bez kategórie';

  @override
  String get importBalanceNote => 'Oprava zostatku pre importovaný súbor';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from nemožno importovať do peňaženky v $to';
  }

  @override
  String get categoryInUse =>
      'Táto kategória sa používa, takže ju nemožno odstrániť. Môžete ju skryť.';

  @override
  String get categoryPendingSync =>
      'Niektoré transakcie v tejto kategórii ešte neboli nahrané. Skontrolujte pripojenie a skúste to znova.';

  @override
  String get googleNotConfigured =>
      'Prihlásenie cez Google nie je na webe nastavené.';

  @override
  String get googleNoToken =>
      'Google nepotvrdil vašu totožnosť. Skúste to znova.';

  @override
  String get reminderNotFound => 'Pripomienka sa nenašla.';

  @override
  String get recurringNeedsWallet =>
      'Vyberte peňaženku pre opakovanú transakciu.';

  @override
  String get recurringNotFound => 'Opakovaná transakcia sa nenašla.';

  @override
  String get walletNotFound => 'Táto peňaženka nie je v tomto zariadení.';

  @override
  String get budgetNotFound => 'Tento rozpočet nie je v tomto zariadení.';

  @override
  String get perkWallets => 'Peňaženky';

  @override
  String get perkDevices => 'Zariadenia';

  @override
  String get perkCategories => 'Vlastné kategórie výdavkov';

  @override
  String get perkAi => 'Skenovanie bločkov a asistent AI';

  @override
  String get upgradeToPremium => 'Prejsť na Premium';

  @override
  String get premiumPlan => 'Plán Premium';

  @override
  String get purchaseFailed =>
      'Nákup sa nepodarilo dokončiť. Ak vám nebola strhnutá platba, skúste to znova.';

  @override
  String get purchasePending =>
      'Google Play čaká na vašu platbu. Plán sa aktivuje, keď prebehne.';

  @override
  String get purchaseNotConfirmed =>
      'Server nie je dostupný. Ak ste už zaplatili, plán sa aktivuje, keď budete znova online.';

  @override
  String get noPurchaseToRestore =>
      'Pre tento účet Google sa nenašiel žiadny zakúpený plán.';

  @override
  String get subscribePlan => 'Predplatiť';

  @override
  String pricePerMonth(String price) {
    return '$price mesačne';
  }

  @override
  String pricePerYear(String price) {
    return '$price ročne';
  }

  @override
  String get planAutoRenews =>
      'Plán sa cez Google Play obnovuje automaticky, kým ho nezrušíte. Zrušiť ho môžete kedykoľvek v Google Play.';

  @override
  String get restorePurchase => 'Obnoviť nákup';

  @override
  String get manageInGooglePlay => 'Spravovať plán v Google Play';

  @override
  String get changePlan => 'Zmeniť plán';

  @override
  String get changePlanNote =>
      'Google Play naúčtuje nový plán ihneď a pripočíta k nemu zostávajúci čas aktuálneho plánu. Aktuálny plán sa už neobnoví.';

  @override
  String get planOnOtherGoogleAccount =>
      'Váš aktuálny plán nie je v tomto účte Google. Prepnite na účet Google, ktorým ste ho kúpili, a skúste to znova.';

  @override
  String get deleteAccountKeepsPlan =>
      'Odstránením účtu sa plán v Google Play nezruší. Najprv ho zrušte tam, aby vám nebola znova strhnutá platba.';
}
