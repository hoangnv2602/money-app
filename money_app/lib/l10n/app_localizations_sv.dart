// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Välkommen tillbaka';

  @override
  String get loginCreateAccount => 'Skapa ett nytt konto';

  @override
  String get loginSubtitleLogin => 'Logga in för att hantera din ekonomi';

  @override
  String get loginSubtitleRegister => 'Registrera dig för att komma igång';

  @override
  String get fullName => 'För- och efternamn';

  @override
  String get pleaseEnterFullName => 'Ange ditt för- och efternamn';

  @override
  String get email => 'E-post';

  @override
  String get pleaseEnterEmail => 'Ange din e-postadress';

  @override
  String get pleaseEnterValidEmail => 'Ange en giltig e-postadress';

  @override
  String get password => 'Lösenord';

  @override
  String get pleaseEnterPassword => 'Ange ditt lösenord';

  @override
  String get passwordTooShort => 'Lösenordet måste ha minst 6 tecken';

  @override
  String get login => 'Logga in';

  @override
  String get createAccount => 'Skapa konto';

  @override
  String get or => 'Eller';

  @override
  String get continueWithGoogle => 'Fortsätt med Google';

  @override
  String get noAccountYetRegister => 'Har du inget konto? Registrera dig';

  @override
  String get alreadyHaveAccountLogin => 'Har du redan ett konto? Logga in';

  @override
  String get language => 'Språk';

  @override
  String get chooseLanguage => 'Välj språk';

  @override
  String get chooseWallet => 'Välj plånbok';

  @override
  String get noWalletsYetCreateOne => 'Inga plånböcker än. Skapa en först!';

  @override
  String get note => 'Anteckning';

  @override
  String get enterNote => 'Skriv en anteckning';

  @override
  String get chooseCategory => 'Välj kategori';

  @override
  String get tabExpense => 'Utgift';

  @override
  String get tabIncome => 'Inkomst';

  @override
  String get tabDebt => 'Skuld';

  @override
  String get otherGroup => 'Övrigt';

  @override
  String get noCategoriesForThisType => 'Inga kategorier av den här typen än';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Inga kategorier matchar ”$keyword”';
  }

  @override
  String get search => 'Sök';

  @override
  String get account => 'Konto';

  @override
  String get reload => 'Ladda om';

  @override
  String get manageAccount => 'Hantera konto';

  @override
  String get savingsGoals => 'Sparmål';

  @override
  String get reminders => 'Påminnelser';

  @override
  String get loggedInDevices => 'Inloggade enheter';

  @override
  String get changePassword => 'Byt lösenord';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Ljust';

  @override
  String get support => 'Support';

  @override
  String get aboutUs => 'Om';

  @override
  String get logout => 'Logga ut';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get defaultUserName => 'Användare';

  @override
  String get freeAccountUpgrade => 'Gratiskonto';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · till $until';
  }

  @override
  String get myWallets => 'Mina plånböcker';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plånböcker',
      one: '$count plånbok',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Kontouppgifter';

  @override
  String fullNameValue(String name) {
    return 'Namn: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-post: $email';
  }

  @override
  String get close => 'Stäng';

  @override
  String get currentPassword => 'Nuvarande lösenord';

  @override
  String get newPasswordMinLength => 'Nytt lösenord (minst 6 tecken)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Efter bytet kan du välja att logga ut andra inloggade enheter.';

  @override
  String get logoutAllDevicesTitle => 'Logga ut andra enheter?';

  @override
  String get logoutAllDevicesQuestion =>
      'Vill du logga ut alla andra enheter som är inloggade just nu?';

  @override
  String get keepAllDevicesLoggedIn => 'Nej, behåll dem';

  @override
  String get logoutAllDevicesConfirm => 'Logga ut alla';

  @override
  String get cancel => 'Avbryt';

  @override
  String get change => 'Ändra';

  @override
  String get logoutConfirmMessage => 'Logga ut från den här enheten?';

  @override
  String get registerTitle => 'Registrera dig';

  @override
  String get confirmPassword => 'Bekräfta lösenord';

  @override
  String get pleaseConfirmPassword => 'Bekräfta ditt lösenord';

  @override
  String get passwordsDoNotMatch => 'Lösenorden stämmer inte överens';

  @override
  String get navOverview => 'Översikt';

  @override
  String get navTransactions => 'Transaktioner';

  @override
  String get navBudget => 'Budget';

  @override
  String get navTransactionSingular => 'Transaktion';

  @override
  String get transfer => 'Överföring';

  @override
  String get recurringShort => 'Återkommande';

  @override
  String get addNew => 'Lägg till';

  @override
  String get couldNotLoadOverview => 'Det gick inte att ladda översikten';

  @override
  String get retry => 'Försök igen';

  @override
  String get totalBalance => 'Totalt saldo';

  @override
  String totalBalanceExcluding(int count) {
    return 'Totalt saldo (utan dolda plånböcker: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'Det här är det totala saldot för alla dina plånböcker.';

  @override
  String viewAllCount(int count) {
    return 'Visa alla ($count)';
  }

  @override
  String get noWalletsYet => 'Inga plånböcker än';

  @override
  String get notEnoughDataThisMonth =>
      'Det finns för lite data för att analysera den här månaden';

  @override
  String get totalExpense => 'Totala utgifter';

  @override
  String totalSpentValue(String amount) {
    return 'Totalt spenderat: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Månad $month/$year';
  }

  @override
  String get average => 'Snitt';

  @override
  String perDayValue(String amount) {
    return '$amount/dag';
  }

  @override
  String get viewDetails => 'Visa detaljer';

  @override
  String get noPreviousMonthToCompare => 'ingen tidigare månad att jämföra med';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent % jämfört med förra månaden';
  }

  @override
  String get spendingInsight => 'Månadens insikter';

  @override
  String get previousPeriod => 'Föregående period';

  @override
  String get nextPeriod => 'Nästa period';

  @override
  String get choosePeriod => 'Välj period';

  @override
  String get spendingInsightHelpText =>
      'Kategorin du spenderar mest på den här månaden, ditt dagliga snitt och en jämförelse med förra månaden.';

  @override
  String get reportThisMonth => 'Månadens rapport';

  @override
  String reportForMonth(int month, int year) {
    return 'Rapport för $month/$year';
  }

  @override
  String get viewReport => 'Visa rapport';

  @override
  String get totalSpentLabel => 'Totalt spenderat';

  @override
  String get totalIncome => 'Totala inkomster';

  @override
  String get reportPageTitle => 'Rapport';

  @override
  String get netIncomeLabel => 'Nettoinkomst';

  @override
  String get viewDetailsAction => 'Visa detaljer';

  @override
  String get netIncomeDetailTitle => 'Detaljer om nettoinkomst';

  @override
  String get expenseDetailTitle => 'Detaljer om utgifter';

  @override
  String get incomeDetailTitle => 'Detaljer om inkomster';

  @override
  String reportExcludedNote(int count) {
    return 'Saldot tar inte med plånböcker som undantagits från totalen ($count). Inkomster och utgifter omfattar fortfarande alla plånböcker.';
  }

  @override
  String get incomeShortLabel => 'Inkomst';

  @override
  String get expenseShortLabel => 'Utgift';

  @override
  String get reportByGroupLabel => 'Rapport per grupp';

  @override
  String get viewGroupReportAction => 'Visa rapport per grupp';

  @override
  String get debtLabel => 'Skuld';

  @override
  String get lendLabel => 'Lån';

  @override
  String get otherShortLabel => 'Övrigt';

  @override
  String get chooseWalletScopeTitle => 'Välj omfattning';

  @override
  String get reportHelpMessage =>
      'Siffrorna kommer från transaktioner som registrerats på den här enheten, för perioden och plånböckerna du valt ovan. Lånade pengar räknas som inkomst, och återbetalningar och utlåning som utgift, eftersom båda ändrar plånbokens verkliga saldo.';

  @override
  String get noDataForPeriod => 'Inga transaktioner registrerade för perioden';

  @override
  String get chooseGroupLabel => 'Välj grupp';

  @override
  String get chooseGroupToViewReport => 'Välj en grupp för att se dess rapport';

  @override
  String get dailyAverageLabel => 'Dagligt snitt';

  @override
  String get compareToThreeMonthsAvgLabel => 'Jämför med snittet för 3 månader';

  @override
  String get showAction => 'Visa';

  @override
  String get hideAction => 'Dölj';

  @override
  String get detailsTabLabel => 'Detaljer';

  @override
  String get trendTabLabel => 'Trend';

  @override
  String get transactionListLink => 'Transaktionslista';

  @override
  String get overspent => 'Överskridet';

  @override
  String get remainingThisMonth => 'Kvar den här månaden';

  @override
  String get noIncomeRecordedThisMonth =>
      'Inga inkomster registrerade den här månaden';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Spenderat $percent % av inkomsten';
  }

  @override
  String get quickActions => 'Snabbåtgärder';

  @override
  String get goals => 'Mål';

  @override
  String get proPlan => 'Pro-abonnemang';

  @override
  String get recentTransactions => 'Senaste transaktioner';

  @override
  String get viewAll => 'Visa alla';

  @override
  String get noTransactionsYet => 'Inga transaktioner än';

  @override
  String get topSpending => 'Största utgifter';

  @override
  String get noExpensesThisMonth =>
      'Inga utgifter registrerade den här månaden';

  @override
  String get countedTowardTotal => 'Räknas i totalen';

  @override
  String get notCountedTowardTotal => 'Räknas inte i totalen';

  @override
  String get done => 'Klar';

  @override
  String get edit => 'Redigera';

  @override
  String get grandTotal => 'Totalsumma';

  @override
  String get grandTotalHelpText =>
      'Det totala saldot för plånböcker som räknas i totalen, utan dem du har undantagit. Plånböcker i andra valutor visas separat eftersom appen inte räknar om växelkurser.';

  @override
  String get addWallet => 'Lägg till plånbok';

  @override
  String get linkService => 'Koppla en tjänst';

  @override
  String deleteWalletTitle(String name) {
    return 'Ta bort ”$name”?';
  }

  @override
  String get deleteWalletMessage =>
      'Alla transaktioner i plånboken tas bort med den och kan inte återställas. Överföringar som redan skickats till andra plånböcker finns kvar där.';

  @override
  String get delete => 'Ta bort';

  @override
  String get addWalletTitle => 'Lägg till plånbok';

  @override
  String get chooseWalletType => 'Välj typ av plånbok';

  @override
  String get walletTypeCash => 'Kontanter';

  @override
  String get walletTypeCashSubtitle => 'Kontanter till hands';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeBankSubtitle => 'Bankkonto, bankkort';

  @override
  String get walletTypeEWallet => 'E-plånbok';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Sparplånbok';

  @override
  String get walletTypeSavingsSubtitle => 'Sparpengar';

  @override
  String get later => 'Senare';

  @override
  String get currencyLabel => 'Valuta';

  @override
  String get currencyListLoadError =>
      'Det gick inte att ladda valutalistan. Kontrollera anslutningen och försök igen.';

  @override
  String get linkedBank => 'Kopplad bank';

  @override
  String get notLinked => 'Inte kopplad';

  @override
  String get noNoteYet => 'Ingen anteckning än';

  @override
  String get excludeFromTotal => 'Undanta från totalen';

  @override
  String get excludeFromTotalHelpText =>
      'Undanta plånboken från det totala saldot på startskärmen';

  @override
  String get action => 'Åtgärd';

  @override
  String get transferToAnotherWallet => 'Överför till en annan plånbok';

  @override
  String get deleteWallet => 'Ta bort plånbok';

  @override
  String get currencyVnd => 'Vietnamesisk dong';

  @override
  String get currencyUsd => 'Amerikansk dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Det gick inte att ladda målen';

  @override
  String get addGoal => 'Lägg till mål';

  @override
  String get noGoalsYet => 'Inga mål än';

  @override
  String get goalExplanation =>
      'Ett mål är en sparplånbok med ett målbelopp – när du sätter in pengar går målet framåt automatiskt, du behöver inte göra något mer.';

  @override
  String get createGoal => 'Skapa mål';

  @override
  String get goalReached => 'Målet är nått 🎉';

  @override
  String goalStillNeeds(String amount) {
    return '$amount till behövs';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar försenat',
      one: '$days dag försenat',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar kvar',
      one: '$days dag kvar',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return '$amount/månad behövs';
  }

  @override
  String get goalStatusCompleted => 'Slutfört';

  @override
  String get goalStatusOverdue => 'Försenat';

  @override
  String get goalStatusInProgress => 'Pågår';

  @override
  String get editWallet => 'Redigera plånbok';

  @override
  String addWalletTypeTitle(String type) {
    return 'Lägg till $type';
  }

  @override
  String get walletName => 'Plånbokens namn';

  @override
  String get walletNameHint => 't.ex. Kontanter';

  @override
  String get currentAmount => 'Nuvarande belopp';

  @override
  String get initialBalance => 'Startsaldo';

  @override
  String get chooseBank => 'Välj bank';

  @override
  String get goalTarget => 'Målbelopp';

  @override
  String get endDate => 'Slutdatum';

  @override
  String get noDeadlineSet => 'Ingen deadline';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Undanta plånboken från det totala saldot';

  @override
  String get save => 'Spara';

  @override
  String get keypadDone => 'KLAR';

  @override
  String get needAtLeastTwoWallets =>
      'Du behöver minst 2 plånböcker för att överföra pengar.\nSkapa en till plånbok först.';

  @override
  String get fromWallet => 'Från plånbok';

  @override
  String get transferFromWalletTitle => 'Överför från plånbok';

  @override
  String get toWallet => 'Till plånbok';

  @override
  String get transferToWalletTitle => 'Överför till plånbok';

  @override
  String get transferAmount => 'Belopp att överföra';

  @override
  String get receivedAmount => 'Mottaget belopp';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Plånböckerna har olika valutor ($from → $to), så du måste ange beloppet som faktiskt togs emot.';
  }

  @override
  String get transferDate => 'Överföringsdatum';

  @override
  String get afterTransfer => 'Efter överföringen';

  @override
  String get balanceAdjustmentTitle => 'Justera saldo';

  @override
  String get currentBalanceLabel => 'Nuvarande saldo';

  @override
  String get actualBalanceLabel => 'Verkligt saldo';

  @override
  String get chooseWalletToAdjustTitle => 'Välj en plånbok att justera';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Saldot stämmer redan, ingen justering behövs.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Saldot ökar med $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Saldot minskar med $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldot är justerat';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Det gick inte att justera saldot: $message';
  }

  @override
  String get duplicate => 'Duplicera';

  @override
  String get deleteTransactionAction => 'Ta bort transaktion';

  @override
  String get deleteTransferConfirmMessage =>
      'Ta bort överföringen? Båda sidorna i båda plånböckerna tas bort.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Ta bort ”$title”? Plånbokens saldo räknas om.';
  }

  @override
  String get editTransaction => 'Redigera transaktion';

  @override
  String get addTransaction => 'Lägg till transaktion';

  @override
  String get chooseAccount => 'Välj konto';

  @override
  String get amount => 'Belopp';

  @override
  String get category => 'Kategori';

  @override
  String get allWallets => 'Alla plånböcker';

  @override
  String get selectedWalletFallback => 'Vald plånbok';

  @override
  String get searchTransactionsTooltip => 'Sök transaktioner';

  @override
  String get searchByNameNoteCategoryHint =>
      'Sök på namn, anteckning, kategori';

  @override
  String get closeSearchTooltip => 'Stäng sökning';

  @override
  String get optionsTooltip => 'Alternativ';

  @override
  String get fromDate => 'Från datum';

  @override
  String get toDate => 'Till datum';

  @override
  String get moneyIn => 'Pengar in';

  @override
  String get moneyOut => 'Pengar ut';

  @override
  String get walletTransferRow => 'Överföring mellan plånböcker';

  @override
  String get transferMovedInsideTooltip =>
      'Pengar som flyttats mellan dina egna plånböcker.\nVarken inkomst eller utgift, så de räknas inte i de två raderna ovan.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Pengar som överförts från en annan av dina plånböcker.\nVarken inkomst eller utgift, så de räknas inte i de två raderna ovan.';

  @override
  String get balanceAdjustmentRow => 'Saldojustering';

  @override
  String get balanceAdjustmentTooltip =>
      'Plånbokens saldo har rättats för att stämma med verkligheten.\nVarken inkomst eller utgift, så det räknas inte i de två raderna ovan.';

  @override
  String get viewByGroupMenuItem => 'Visa per grupp';

  @override
  String get bulkDeleteMenuItem => 'Ta bort flera transaktioner';

  @override
  String get adjustBalanceMenuItem => 'Justera saldo';

  @override
  String get syncWalletMenuItem => 'Synka plånbok';

  @override
  String get syncWalletSuccessLog => 'Synkat';

  @override
  String syncWalletFailedLog(String message) {
    return 'Synkningen misslyckades: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Valda: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Avbryt markering';

  @override
  String get deleteSelectedAction => 'Ta bort';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner',
      one: '$count transaktion',
    );
    return 'Ta bort $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Plånböckernas saldon räknas om. För valda överföringar tas även motsvarande sida i den andra plånboken bort.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Transaktioner som inte kunde tas bort: $failed/$total. $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner borttagna',
      one: '$count transaktion borttagen',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Välj flera';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Inga laddade transaktioner matchar ”$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Laddade transaktioner som matchar ”$keyword”: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Bara transaktioner i $currency räknas. Plånböcker i $walletNames är inte med här.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Saldo i $name';
  }

  @override
  String get balanceLabel => 'Saldo';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dolda plånböcker',
      one: '$count dold plånbok',
    );
    return 'Saldo (inklusive $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Det gick inte att ladda transaktionerna';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Inga transaktioner i ”$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Inga transaktioner matchar ”$keyword”';
  }

  @override
  String transferToWalletName(String name) {
    return 'Till $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Från $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Alla transaktioner visas ($count)';
  }

  @override
  String get noWalletsShort => 'Inga plånböcker än';

  @override
  String get allWalletsSubtitle =>
      'Samla transaktioner från alla dina egna plånböcker';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get previousMonth => 'Föregående månad';

  @override
  String get nextMonth => 'Nästa månad';

  @override
  String monthSlashYear(int month, int year) {
    return 'Månad $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Det gick inte att ladda budgetarna';

  @override
  String get noBudgetsYet => 'Inga budgetar än';

  @override
  String get createBudgetToTrackSpending =>
      'Skapa en budget för att följa dina utgifter';

  @override
  String get createBudget => 'Skapa budget';

  @override
  String get spentLabel => 'Spenderat';

  @override
  String get overLimit => 'Överskridet';

  @override
  String get remaining => 'Kvar';

  @override
  String get deleteBudgetTitle => 'Ta bort budget';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Ta bort gränsen ”$name”?';
  }

  @override
  String get overallTotal => 'Totalt';

  @override
  String get editBudget => 'Redigera budget';

  @override
  String get addBudget => 'Lägg till budget';

  @override
  String get lockedFieldsNote =>
      'Kategori och period kan inte ändras efteråt. Om du vill ändra dem tar du bort budgeten och skapar en ny.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'En total budget täcker redan perioden $range. Redigera den i stället för att skapa en ny.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'En budget för kategorin $category överlappar redan perioden $range.';
  }

  @override
  String get budgetCalculationTitle => 'Så beräknas budgeten';

  @override
  String get budgetCalculationExplanation =>
      'Spenderat belopp räknar bara utgifter inom exakt period och i plånböcker med samma valuta. Transaktioner som registrerats i förväg för nästa period räknas inte än. Varje kategori kan bara ha en budget per period, och perioder får inte överlappa.';

  @override
  String get periodTypeLabel => 'Periodtyp';

  @override
  String get choosePeriodType => 'Välj periodtyp';

  @override
  String get periodTypeDay => 'Dag';

  @override
  String get periodTypeWeek => 'Vecka';

  @override
  String get periodTypeMonth => 'Månad';

  @override
  String get periodTypeQuarter => 'Kvartal';

  @override
  String get periodTypeYear => 'År';

  @override
  String get periodTypeAll => 'Alla';

  @override
  String get periodTypeCustom => 'Anpassad';

  @override
  String get timeRangeSheetTitle => 'Tidsintervall';

  @override
  String get periodAppliedLabel => 'Gäller perioden';

  @override
  String get customStartDateLabel => 'Från';

  @override
  String get customEndDateLabel => 'Till';

  @override
  String get repeatBudgetLabel => 'Upprepa';

  @override
  String get repeatBudgetHelpText =>
      'När perioden är slut skapas nästa automatiskt med samma längd och gräns.';

  @override
  String get editRecurringTransactionTitle =>
      'Redigera återkommande transaktion';

  @override
  String get recurringTransactionTitle => 'Återkommande transaktion';

  @override
  String get descriptionLabel => 'Beskrivning';

  @override
  String get walletLabel => 'Plånbok';

  @override
  String get loadingEllipsis => 'Laddar...';

  @override
  String get repeatLabel => 'Upprepa';

  @override
  String get startFrom => 'Börjar';

  @override
  String get endLabel => 'Slutar';

  @override
  String get noLimit => 'Ingen gräns';

  @override
  String get dayOfMonthLabel => 'Dag i månaden';

  @override
  String followStartDate(int day) {
    return 'Samma som startdatum ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Dag $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' dag $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, registrerar automatiskt $amount ($category) i plånboken $wallet.';
  }

  @override
  String get couldNotLoadList => 'Det gick inte att ladda listan';

  @override
  String get addRule => 'Lägg till regel';

  @override
  String get noRecurringTransactionsYet => 'Inga återkommande transaktioner än';

  @override
  String get recurringTransactionExplanation =>
      'Skapa regler för sådant som återkommer, som hyra, lön eller prenumerationer – appen registrerar transaktionen automatiskt när det är dags.';

  @override
  String nextOccurrence(String date) {
    return 'Nästa: $date';
  }

  @override
  String get paused => 'Pausad';

  @override
  String get holdToDelete => 'Håll in för att ta bort';

  @override
  String get deleteRuleTitle => 'Ta bort regel';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Ta bort ”$description”? Transaktioner som redan skapats finns kvar.';
  }

  @override
  String get editReminder => 'Redigera påminnelse';

  @override
  String get newReminder => 'Ny påminnelse';

  @override
  String get whatToRemind => 'Vad ska vi påminna om';

  @override
  String get whatToRemindHint => 'T.ex. Betala hyran';

  @override
  String get reminderTypeLabel => 'Typ av påminnelse';

  @override
  String get typeBill => 'Räkning';

  @override
  String get typeCustom => 'Anpassad';

  @override
  String get reminderDateLabel => 'Datum för påminnelse';

  @override
  String get reminderTimeLabel => 'Tid för påminnelse';

  @override
  String get relatedBudgetLabel => 'Kopplad budget';

  @override
  String get relatedGoalLabel => 'Kopplat mål';

  @override
  String get notAttached => 'Inte kopplad';

  @override
  String get reminderHintText =>
      'Telefonen visar en avisering när det är dags, även när du är offline.';

  @override
  String get noBudgetsToAttach => 'Inga budgetar att koppla än.';

  @override
  String get noGoalsToAttach => 'Inga mål att koppla än.';

  @override
  String get reminderHintWeb =>
      'Webbversionen kan inte skicka aviseringar, så titta i Påminnelser för att se vad som är på gång. Använd mobilappen för att få en avisering i tid.';

  @override
  String get remindersTitle => 'Påminnelser';

  @override
  String get couldNotLoadReminders => 'Det gick inte att ladda påminnelserna';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Att göra';

  @override
  String get doneSection => 'Klar';

  @override
  String get addReminder => 'Lägg till påminnelse';

  @override
  String get noRemindersYet => 'Inga påminnelser än';

  @override
  String get reminderListExplanation =>
      'Håll koll på sådant med deadline, som hyra, skulder eller budgetgenomgång, så att inget glöms bort.';

  @override
  String get unmark => 'Avmarkera';

  @override
  String get markDone => 'Markera som klar';

  @override
  String get holdToDeleteMultiline => 'Håll in för\natt ta bort';

  @override
  String dueNow(String time) {
    return 'Dags nu – $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar försenat',
      one: '$days dag försenat',
    );
    return '$_temp0 – $time';
  }

  @override
  String todayAt(String time) {
    return 'I dag $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'I morgon $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar kvar',
      one: '$days dag kvar',
    );
    return '$_temp0 – $time';
  }

  @override
  String get deleteReminderTitle => 'Ta bort påminnelse';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Ta bort ”$title”?';
  }

  @override
  String get upgradePlanPageTitle => 'Uppgradera abonnemang';

  @override
  String get upgradeAccountHeading => 'Uppgradera konto';

  @override
  String get inUse => 'Används';

  @override
  String expiresOn(String date) {
    return 'Går ut $date';
  }

  @override
  String get logoutDeviceTooltip => 'Logga ut enheten';

  @override
  String get logoutDeviceTitle => 'Logga ut enheten?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName loggas ut och du måste logga in igen på den.\n\nDina data påverkas inte: plånböcker, transaktioner och budgetar finns kvar på servern.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Enheter som används: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Du har nått gränsen. Logga ut en enhet innan du lägger till en ny.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max plånböcker',
      one: '$max plånbok',
    );
    return 'Gratisversionen tillåter upp till $_temp0. Du behöver Premium för att skapa fler.';
  }

  @override
  String get freePlanCategoryLimit =>
      'I gratisversionen går det inte att skapa utgiftskategorier. Du kan fortfarande använda de inbyggda.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'I gratisversionen går det inte att skapa utgiftskategorier. Välj en inbyggd kategori för: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Det maximala antalet enheter beror på ditt abonnemang.';

  @override
  String get deviceCalculationTitle => 'Så räknas enheter';

  @override
  String get deviceCalculationExplanation =>
      'Varje enhet räknas en gång, även om du loggar in på den flera gånger. När du loggar ut frigörs platsen direkt. Om appen installeras om räknas det som en ny enhet.';

  @override
  String get noDevicesRecordedYet => 'Inga enheter registrerade än';

  @override
  String get pullToReloadHint =>
      'Dra nedåt för att ladda om. Om det fortfarande är tomt kan du prova att logga in igen.';

  @override
  String get currentDeviceBadge => 'Den här enheten';

  @override
  String lastActive(String label) {
    return 'Aktiv: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices enheter',
      one: '$maxDevices enhet',
    );
    return 'Gränsen på $_temp0 är nådd';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Välj en enhet att logga ut, så loggas den här enheten in.';

  @override
  String get phoneNumberLabel => 'Telefonnummer';

  @override
  String get phoneNumberHint => 'T.ex. 0912345678';

  @override
  String get dateOfBirthLabel => 'Födelsedatum';

  @override
  String get notSetYet => 'Inte angivet';

  @override
  String get addressLabel => 'Adress';

  @override
  String get addressHint => 'T.ex. ABC-gatan 1, Distrikt 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Räkna om från en annan valuta';

  @override
  String get convertCurrencyTitle => 'Räkna om med växelkurs';

  @override
  String get convertFromLabel => 'Från';

  @override
  String get convertAmountHint => 'Ange ett belopp';

  @override
  String get applyAction => 'Använd';

  @override
  String get checkRateAction => 'Kolla kursen';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Omräknat från $amount till en referenskurs.';
  }

  @override
  String get convertHelperNote =>
      'Bara ett förslag när du anger beloppet – det används inte automatiskt för saldon eller summor.';

  @override
  String get insightWeekTitle => 'Den här veckan jämfört med förra';

  @override
  String get insightMonthTitle => 'Den här månaden jämfört med förra';

  @override
  String get thisWeekLabel => 'Den här veckan';

  @override
  String get lastWeekLabel => 'Förra veckan';

  @override
  String get thisMonthLabel => 'Den här månaden';

  @override
  String get noPreviousPeriodToCompare => 'Inga data än för föregående period';

  @override
  String get insightHelpText =>
      'Jämför pengar in och pengar ut mellan två perioder i följd – bara som information, det påverkar inte saldon eller sparade summor.';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get displaySection => 'Visning';

  @override
  String get systemSection => 'System';

  @override
  String get databaseSection => 'Databas';

  @override
  String get firstDayOfWeekLabel => 'Veckans första dag';

  @override
  String get weekdayMonday => 'Måndag';

  @override
  String get weekdaySunday => 'Söndag';

  @override
  String get moneyDisplayStyleLabel => 'Visning av belopp';

  @override
  String get moneyAbbreviateLabel => 'Förkorta stora belopp';

  @override
  String get moneyShowCurrencyUnitLabel => 'Visa valuta';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Visa alltid decimaler';

  @override
  String get moneyDecimalSeparatorSection => 'Decimaltecken';

  @override
  String get moneyNegativeStyleSection => 'Stil för positiva/negativa tal';

  @override
  String get moneyNegativeStyleDefault => 'Standardfärg';

  @override
  String get moneyNegativeStyleSign => 'Använd +/−-tecken';

  @override
  String get moneyNegativeStyleParentheses => 'Använd parenteser ( )';

  @override
  String get dateFormatLabel => 'Datumformat';

  @override
  String get overviewDisplayModeLabel => 'Visningsläge för översikten';

  @override
  String get chooseOverviewDisplayMode => 'Välj visningsläge';

  @override
  String get overviewModeMoneyInOut => 'Pengar in/Pengar ut';

  @override
  String get overviewModeBalance => 'Ingående/Utgående saldo';

  @override
  String get openingBalanceLabel => 'Ingående saldo';

  @override
  String get closingBalanceLabel => 'Utgående saldo';

  @override
  String get todayAllowance => 'Kvar att spendera i dag';

  @override
  String get todayAllowanceOver => 'Över månadens budget';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar kvar',
      one: '$days dag kvar',
    );
    return 'Baserat på månadsbudgetar, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Månadsgränser';

  @override
  String periodLimitTitle(String period) {
    return 'Gränser: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar kvar',
      one: '$days dag kvar',
    );
    return '$_temp0, $amount per dag';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar kvar',
      one: '$days dag kvar',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Varje månad';

  @override
  String get budgetGroupOther => 'Andra perioder';

  @override
  String budgetOverBy(String amount) {
    return 'Över med $amount';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount kvar';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Gräns $amount';
  }

  @override
  String get budgetProjected => 'Prognos';

  @override
  String get noBudgetsForFilter => 'Inga budgetar med den här periodtypen';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Budgeten $name har $left kvar, $after efter detta';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Budgeten $name har $left kvar, detta överskrider den med $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Budgeten $name är redan överskriden med $over';
  }

  @override
  String get filterAll => 'Alla';

  @override
  String get filterExpense => 'Utgift';

  @override
  String get filterIncome => 'Inkomst';

  @override
  String get filterDebt => 'Skuld';

  @override
  String get filterTransfer => 'Överföring';

  @override
  String get noTransactionsOfType =>
      'Inga transaktioner av den här typen under perioden';

  @override
  String get moneyDifference => 'Skillnad';

  @override
  String get otherCategory => 'Övrigt';

  @override
  String get accountGroupMoney => 'Mina pengar';

  @override
  String get accountGroupSecurity => 'Säkerhet och inställningar';

  @override
  String get freePlanShort => 'Gratis';

  @override
  String get yesterdayShort => 'I går';

  @override
  String get todayShort => 'I dag';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get themeSystem => 'System';

  @override
  String get forgotPassword => 'Glömt lösenordet?';

  @override
  String get forgotPasswordTitle => 'Glömt lösenord';

  @override
  String get forgotPasswordIntro =>
      'Ange e-postadressen du registrerade dig med. Vi skickar en länk där du kan välja ett nytt lösenord.';

  @override
  String get sendResetLink => 'Skicka länk';

  @override
  String get backToLogin => 'Tillbaka till inloggningen';

  @override
  String get resendResetLink => 'Fick du inget? Skicka igen';

  @override
  String get resetLinkSentTitle => 'Kolla inkorgen';

  @override
  String resetLinkSentMessage(String email) {
    return 'Om $email är registrerad kommer en återställningslänk inom några minuter. Kolla även skräpposten.';
  }

  @override
  String get deleteAccount => 'Ta bort konto';

  @override
  String get deleteForever => 'Ta bort för alltid';

  @override
  String get deleteAccountWarningTitle => 'Det här går inte att ångra';

  @override
  String get deleteAccountWarning =>
      'Alla dina plånböcker, transaktioner, budgetar, mål, påminnelser och ditt nuvarande abonnemang tas bort från servern och den här enheten. Exportera en CSV först om du vill behålla en kopia.';

  @override
  String get deleteAccountPasswordHint => 'Ange ditt lösenord för att bekräfta';

  @override
  String get deleteAccountGoogleHint =>
      'Registrerade du dig med Google och saknar lösenord?';

  @override
  String get confirmWithGoogle => 'Bekräfta med Google';

  @override
  String get deleteAccountConfirmTitle => 'Ta bort kontot?';

  @override
  String get deleteAccountConfirmMessage =>
      'Alla data tas bort direkt och kan inte återställas.';

  @override
  String get newCategory => 'Ny kategori';

  @override
  String get parentCategoryLabel => 'Överordnad kategori';

  @override
  String get noParentCategory => 'Ingen';

  @override
  String get futureTransactionHint =>
      'Schemalagd: saldot ändras först det här datumet.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Inkluderar utgifter i underkategorier: $names';
  }

  @override
  String get addCategory => 'Lägg till kategori';

  @override
  String get editCategory => 'Redigera kategori';

  @override
  String get categoryNameHint => 'Kategorinamn';

  @override
  String get categoryGroupLabel => 'Grupp';

  @override
  String get chooseCategoryGroup => 'Välj en grupp';

  @override
  String get chooseIcon => 'Välj en ikon';

  @override
  String get iconGroupFamily => 'Familj';

  @override
  String get iconGroupMoney => 'Pengar';

  @override
  String get iconLabel => 'Ikon';

  @override
  String get myCategoriesSection => 'Dina';

  @override
  String get systemCategoriesSection => 'Inbyggda';

  @override
  String get noCustomCategories =>
      'Du har inte skapat några kategorier. Tryck för att lägga till en.';

  @override
  String get categoryHidden => 'Dolda';

  @override
  String get hideCategory => 'Dölj';

  @override
  String get showCategory => 'Visa igen';

  @override
  String deleteCategoryTitle(String name) {
    return 'Ta bort kategorin $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Dina transaktioner och budgetar påverkas inte. En kategori som används kan bara döljas, inte tas bort.';

  @override
  String get accountGroupInfo => 'Information';

  @override
  String get contactUs => 'Kontakta oss';

  @override
  String get registerAgreement =>
      'Genom att skapa ett konto godkänner du [Användarvillkoren] och [Integritetspolicyn].';

  @override
  String get termsOfUse => 'Användarvillkor';

  @override
  String get privacyPolicy => 'Integritetspolicy';

  @override
  String get openSourceLicenses => 'Licenser för öppen källkod';

  @override
  String get aboutDescription =>
      'Håll koll på dina utgifter, plånböcker, budgetar och sparmål.';

  @override
  String get faqCurrencyQ =>
      'Varför räknas inte min USD-plånbok med i totalen?';

  @override
  String get faqCurrencyA =>
      'Varje valuta räknas för sig och räknas aldrig om. Kurserna ändras dagligen, så en sammanlagd summa skulle inte vara ett verkligt saldo.';

  @override
  String get faqFutureQ => 'Räknas framtida transaktioner mot min budget?';

  @override
  String get faqFutureA =>
      'Inte än. En transaktion du registrerar i förväg räknas som spenderad först när datumet är här.';

  @override
  String get faqAllowanceQ => 'Hur beräknas ”kvar att spendera i dag”?';

  @override
  String get faqAllowanceA =>
      'Det är det som är kvar av månadsbudgeten delat med antalet dagar som återstår, inklusive i dag. Kortet är dolt om du inte har någon månadsbudget.';

  @override
  String get faqOfflineQ => 'Kan jag använda appen offline?';

  @override
  String get faqOfflineA =>
      'Ja, för plånböcker, transaktioner och budgetar: de skickas när du är online igen. Kategorier, påminnelser och återkommande transaktioner kräver anslutning.';

  @override
  String get faqCategoryQ => 'Varför kan jag inte ta bort en kategori?';

  @override
  String get faqCategoryA =>
      'En kategori som används av en transaktion, budget eller återkommande regel kan bara döljas. Den visas inte längre när du väljer, men din historik är orörd.';

  @override
  String get faqDeviceQ => 'Förlorar jag mina data om jag byter telefon?';

  @override
  String get faqDeviceA =>
      'Nej. Logga in med samma konto så hämtas allt automatiskt. Öppna först appen online på den gamla telefonen så att det du registrerat offline skickas.';

  @override
  String get comingSoon => 'Kommer snart';

  @override
  String get plansComingSoonMessage =>
      'De här abonnemangen är under utveckling och går inte att köpa än. Allt i gratisversionen fungerar som vanligt.';

  @override
  String get transactionTypeLabel => 'Transaktionstyp';

  @override
  String get categoryTypeLabel => 'Kategorityp';

  @override
  String get clearFilter => 'Rensa filter';

  @override
  String get shareWallet => 'Dela plånbok';

  @override
  String get inviteByEmail => 'Bjud in via e-post';

  @override
  String get shareWalletExplanation =>
      'De du bjuder in måste acceptera innan de ser plånboken. De kan se alla dess transaktioner och namnen på kategorier du har skapat. Bara du kan redigera eller ta bort plånboken och bjuda in andra.';

  @override
  String get shareWaiting => 'Väntar på svar';

  @override
  String get permissionView => 'Bara visa';

  @override
  String get permissionWrite => 'Kan lägga till transaktioner';

  @override
  String get permissionViewDescription =>
      'Kan se saldot och transaktionerna men inte ändra något.';

  @override
  String get permissionWriteDescription =>
      'Kan lägga till transaktioner och redigera eller ta bort sina egna.';

  @override
  String get removeMember => 'Ta bort från plånboken';

  @override
  String get cancelInvitation => 'Återkalla inbjudan';

  @override
  String get shareEmptyTitle => 'Plånboken är inte delad än';

  @override
  String get shareEmptyHint =>
      'Bjud in någon via e-post för att följa plånboken tillsammans.';

  @override
  String get inviteEmailHint => 'E-post till den du bjuder in';

  @override
  String get inviteExplanation =>
      'Personen får ett mejl och ser inbjudan i appen när hen är inloggad med exakt den här adressen. Den som saknar konto ser den efter att ha registrerat sig med adressen.';

  @override
  String get sendInvitation => 'Skicka inbjudan';

  @override
  String get walletInvitations => 'Plånboksinbjudningar';

  @override
  String get noInvitationsTitle => 'Inga inbjudningar';

  @override
  String get noInvitationsHint =>
      'När någon bjuder in dig att dela en plånbok visas det här.';

  @override
  String get declineInvitation => 'Avböj';

  @override
  String get acceptInvitation => 'Acceptera';

  @override
  String get sharedWithMe => 'Delat med dig';

  @override
  String get walletOwnerLabel => 'Ägare';

  @override
  String get yourPermissionLabel => 'Din behörighet';

  @override
  String get leaveWallet => 'Lämna plånboken';

  @override
  String get readOnlyTransactionNote =>
      'Du kan bara visa den här transaktionen.';

  @override
  String changePermissionTo(String permission) {
    return 'Ändra till $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name ser inte längre plånboken. Transaktioner som personen lagt till finns kvar.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Inbjudan till $email slutar gälla.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Inbjuden av $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count väntar';
  }

  @override
  String get walletEventsShared =>
      'De som delar en plånbok ser även händelserna som är kopplade till den plånboken.';

  @override
  String walletOfOwner(String name) {
    return 'Ägs av $name';
  }

  @override
  String recordedBy(String name) {
    return 'av $name';
  }

  @override
  String get recordedByMe => 'Tillagd av dig';

  @override
  String get recorder => 'Tillagd av';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Du ser inte längre $wallet. Transaktioner du lagt till finns kvar i plånboken som ägs av $owner.';
  }

  @override
  String get verifyEmail => 'Verifiera e-post';

  @override
  String get emailNotVerified => 'Inte verifierad';

  @override
  String get wrongEmailGoBack => 'Fel e-postadress? Gå tillbaka och rätta den';

  @override
  String get verifyEmailReason =>
      'Plånboksinbjudningar skickas via e-post, så appen behöver veta att adressen är din.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifiera din e-post för att se inbjudningar';

  @override
  String verificationCodeSent(String email) {
    return 'Vi har skickat en 6-siffrig kod till $email. Den gäller i 15 minuter. Kolla även skräpposten.';
  }

  @override
  String get resendCode => 'Skicka koden igen';

  @override
  String resendCodeIn(int seconds) {
    return 'Skicka koden igen om $seconds s';
  }

  @override
  String get confirmCode => 'Verifiera';

  @override
  String get appLock => 'Applås';

  @override
  String get appLockWithPin => 'Lås med PIN-kod';

  @override
  String get appLockOn => 'På';

  @override
  String get appLockOff => 'Av';

  @override
  String get appLockExplain =>
      'Appen låses när den öppnas på nytt eller när du har lämnat den i minst 30 sekunder. Låset stängs av när du loggar ut.';

  @override
  String get unlockWithBiometrics => 'Lås upp med fingeravtryck eller ansikte';

  @override
  String get biometricReason => 'Bekräfta att det är du för att öppna appen';

  @override
  String get changePin => 'Byt PIN-kod';

  @override
  String get createPin => 'Skapa en PIN-kod';

  @override
  String get createPinHint => 'Välj siffror som bara du känner till';

  @override
  String get repeatPin => 'Upprepa PIN-koden';

  @override
  String get repeatPinHint => 'Ange samma siffror igen';

  @override
  String get useFourDigitPin => 'Använd en 4-siffrig PIN-kod';

  @override
  String get useSixDigitPin => 'Använd en 6-siffrig PIN-kod';

  @override
  String get enterPin => 'Ange PIN-kod';

  @override
  String get enterCurrentPin => 'Ange nuvarande PIN-kod';

  @override
  String get wrongPin => 'Fel PIN-kod';

  @override
  String get pinMismatch => 'PIN-koderna stämmer inte överens. Börja om.';

  @override
  String get pinTooEasy => 'PIN-koden är för lätt att gissa. Välj en annan.';

  @override
  String get pinErase => 'Radera en siffra';

  @override
  String get forgotPin => 'Glömt PIN-koden';

  @override
  String get forgotPinExplain =>
      'Du loggas ut. Logga in igen för att komma in och välja en ny PIN-kod. Data på den här enheten finns kvar.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekunder',
      one: '$seconds sekund',
    );
    return 'För många felaktiga försök. Försök igen om $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count av $total siffror angivna';
  }

  @override
  String get debtBook => 'Skuldbok';

  @override
  String get addDebt => 'Lägg till skuld';

  @override
  String get debtOwedToMe => 'Andra är skyldiga mig';

  @override
  String get debtIOwe => 'Jag är skyldig';

  @override
  String get debtSettled => 'Reglerade';

  @override
  String get debtTheyOweMe => 'Är fortfarande skyldig mig';

  @override
  String get debtIOweThem => 'Jag är fortfarande skyldig';

  @override
  String get debtCollect => 'Registrera inbetalning';

  @override
  String get debtRepay => 'Registrera återbetalning';

  @override
  String get debtSetReminder => 'Ställ in påminnelse';

  @override
  String get debtPerson => 'Låntagare/långivare';

  @override
  String get debtPersonHint => 'Ange ett namn';

  @override
  String debtSamePerson(String name) {
    return 'Använd namnet som redan finns i skuldboken: $name';
  }

  @override
  String get debtRename => 'Byt namn eller slå ihop';

  @override
  String debtMergeWith(String target) {
    return 'Slå ihop med $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Byta namn från $source till $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Alla lån och återbetalningar för $source får det nya namnet.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Alla lån och återbetalningar för $source flyttas till $target. Slå bara ihop om det är samma person, eftersom det inte går att ångra.';
  }

  @override
  String get debtDueDate => 'Förfallodatum';

  @override
  String get debtNoDueDate => 'Inget förfallodatum';

  @override
  String get debtClearDueDate => 'Rensa förfallodatum';

  @override
  String get debtDueToday => 'Förfaller i dag';

  @override
  String get debtUnnamed => 'Inget namn';

  @override
  String get debtUnnamedHint =>
      'Lägg till ett namn för att få med den i skuldboken';

  @override
  String get debtNotCountedYet => 'kommande, räknas inte än';

  @override
  String get debtPersonEmpty => 'Inget kvar här.';

  @override
  String get debtBookEmpty =>
      'Inga skulder än. Registrera utlånade eller lånade pengar med ett namn så håller appen koll på vad som är kvar.';

  @override
  String get debtBookExplain =>
      'Saldona kommer från skuldtransaktioner som har ett namn. När en del betalas tillbaka registrerar du en inbetalning eller återbetalning med samma namn. Registrera ränta som en separat inkomst eller utgift.';

  @override
  String debtDueOn(String date) {
    return 'Förfaller $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar försenad',
      one: '$days dag försenad',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skulder utan namn',
      one: '$count skuld utan namn',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Kräv in från $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Betala tillbaka till $name: $amount';
  }

  @override
  String get quickEntry => 'Snabbinmatning';

  @override
  String get quickEntryHint => 't.ex. kaffe 45';

  @override
  String get quickEntryExamples =>
      'Skriv en rad med ett belopp så väljer appen kategori:\n• lunch 120 igår\n• bensin 600 i måndags\n• lånade ut 200 till Anna';

  @override
  String get quickEntryNoAmount => 'Inget belopp än';

  @override
  String get quickEntryEditMore => 'Redigera mer';

  @override
  String get quickEntryDate => 'Datum';

  @override
  String get importFile => 'Importera från CSV/Excel';

  @override
  String get importIntro =>
      'Hämta in transaktioner från en annan app eller ett kalkylblad.';

  @override
  String get importHelp =>
      'En .xlsx- eller .csv-fil med en datumkolumn och en beloppskolumn. Kolumner för kategori, plånbok och anteckning används också om de finns.\n\nDu granskar allt före importen och kan ångra direkt efteråt.';

  @override
  String get importChooseFile => 'Välj fil';

  @override
  String get importOtherFile => 'Välj en annan fil';

  @override
  String get importNeedWallet => 'Skapa minst en plånbok innan du importerar.';

  @override
  String get importColumns => 'Kolumner i filen';

  @override
  String get importColumnsMissing =>
      'Ange vilka kolumner som innehåller datum och belopp.';

  @override
  String get importColumnNone => 'Ingen';

  @override
  String get importFieldDate => 'Datum';

  @override
  String get importFieldAmount => 'Belopp';

  @override
  String get importFieldMoneyIn => 'Pengar in';

  @override
  String get importFieldMoneyOut => 'Pengar ut';

  @override
  String get importFieldType => 'Typ (inkomst/utgift)';

  @override
  String get importFieldCategory => 'Kategori';

  @override
  String get importFieldWallet => 'Plånbok';

  @override
  String get importFieldCurrency => 'Valuta';

  @override
  String get importFieldNote => 'Anteckning';

  @override
  String get importFieldPerson => 'Låntagare/långivare';

  @override
  String get importFieldDueDate => 'Förfallodatum';

  @override
  String get importWallets => 'Importera till plånbok';

  @override
  String get importWalletUnnamed => 'Alla transaktioner';

  @override
  String get importCategories => 'Kategorier som inte finns i appen än';

  @override
  String get importCategoryUnnamed => 'Ingen kategori angiven';

  @override
  String get importSimilarNames => 'Liknande namn';

  @override
  String get importSimilarNamesHelp =>
      'Slå på om det är samma person, så att skuldboken inte delar upp den i två.';

  @override
  String importRecordAs(String name, String target) {
    return 'Registrera $name som $target';
  }

  @override
  String get importKeepBalance => 'Behåll plånböckernas saldon';

  @override
  String get importKeepBalanceHelp =>
      'Slå på om saldona redan stämmer: appen lägger till en justering före den första transaktionen. Slå av för en ny, tom plånbok.';

  @override
  String get importBalanceAfter => 'Saldo efter import';

  @override
  String get importSample => 'Förhandsgranskning';

  @override
  String get importNothing => 'Inga nya transaktioner att importera.';

  @override
  String get importTransfersNote =>
      'Överföringar sparas som saldojusteringar, inte som inkomst eller utgift.';

  @override
  String get importUndo => 'Ångra';

  @override
  String get importUndone => 'Ångrat. Nya kategorier finns kvar.';

  @override
  String get importFinish => 'Klar';

  @override
  String get importNoGroup =>
      'Kategorigrupperna är inte laddade än. Anslut till internet och försök igen.';

  @override
  String importCategoryNew(String name) {
    return 'Skapa ”$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner',
      one: '$count transaktion',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rader',
      one: '$count rad',
    );
    return '$_temp0 kunde inte importeras';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Rad $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner',
      one: '$count transaktion',
    );
    return 'Hoppade över $_temp0 som redan finns i din bokföring.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner',
      one: '$count transaktion',
    );
    return 'Importera $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner importerade',
      one: '$count transaktion importerad',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner',
      one: '$count transaktion',
    );
    return '$_temp0, $from till $to';
  }

  @override
  String get events => 'Händelser';

  @override
  String get eventAdd => 'Lägg till händelse';

  @override
  String get eventNew => 'Ny händelse';

  @override
  String get eventEdit => 'Redigera händelse';

  @override
  String get eventEmpty => 'Inga händelser än';

  @override
  String get eventExplanation =>
      'Samla inkomster och utgifter för ett tillfälle, till exempel en resa eller ett bröllop, och se vad det kostade.';

  @override
  String get eventRunning => 'Pågående';

  @override
  String get eventFinished => 'Avslutade';

  @override
  String get eventLoadFailed => 'Det gick inte att ladda händelserna';

  @override
  String get eventName => 'Händelsens namn';

  @override
  String get eventNameHint => 'Till exempel: Resa till Da Nang';

  @override
  String get eventStart => 'Startdatum';

  @override
  String get eventEnd => 'Slutdatum';

  @override
  String get eventNoEnd => 'Inte angivet';

  @override
  String get eventWallet => 'Plånbok';

  @override
  String get eventAllWallets => 'Alla mina plånböcker';

  @override
  String get eventEndBeforeStart =>
      'Slutdatumet får inte vara före startdatumet.';

  @override
  String eventFromDate(String date) {
    return 'Från $date';
  }

  @override
  String get eventSpent => 'Spenderat';

  @override
  String get eventReceived => 'Mottaget';

  @override
  String get eventNothingYet => 'Inga transaktioner';

  @override
  String get eventNoTransactions =>
      'Inga transaktioner än. Välj händelsen under Mer information när du lägger till en transaktion, eller slå på reseläget så väljs den åt dig.';

  @override
  String get eventNone => 'Ingen händelse';

  @override
  String get eventChoose => 'Välj händelse';

  @override
  String get eventDeleteTitle => 'Ta bort händelse';

  @override
  String eventDeleteMessage(String name) {
    return 'Ta bort ”$name”? Dess transaktioner finns kvar i din bokföring.';
  }

  @override
  String get travelMode => 'Reseläge';

  @override
  String get travelModeHelp =>
      'Nya transaktioner hamnar automatiskt i händelsen. Stängs av när händelsen är slut.';

  @override
  String get travelModeOn => 'På';

  @override
  String get moreDetails => 'Mer information';

  @override
  String get excludeFromReport => 'Undanta från rapporten';

  @override
  String get excludeFromReportHelp =>
      'Ändrar fortfarande plånbokens saldo men räknas inte i inkomster, utgifter, budgetar eller rapporter.';

  @override
  String get excludedIncomeRow => 'Inkomster undantagna från rapporten';

  @override
  String get excludedExpenseRow => 'Utgifter undantagna från rapporten';

  @override
  String get transferFee => 'Överföringsavgift';

  @override
  String get transferFeeAdd => 'Lägg till en avgift';

  @override
  String get transferFeeHelp =>
      'Avgiften registreras som en separat utgift i plånboken du överför från.';

  @override
  String get transferFeeCategory => 'Kategori för avgift';

  @override
  String get transferFeeNote => 'Överföringsavgift';

  @override
  String suggestedCategory(String name) {
    return 'Förslag: $name';
  }

  @override
  String get walletTypeCredit => 'Kreditkort';

  @override
  String get walletTypeCreditSubtitle =>
      'Håll koll på gränsen, vad du är skyldig och förfallodatumet';

  @override
  String get creditLimit => 'Kreditgräns';

  @override
  String get creditOwed => 'Skuldbelopp';

  @override
  String get creditOwedAtStart => 'Skuld vid start';

  @override
  String get creditOwedHelp =>
      'Ange saldot från ditt senaste kontoutdrag. Varje kortköp ökar skulden; pengar du överför till kortet betalar av den.';

  @override
  String get creditAvailable => 'Tillgänglig kredit';

  @override
  String get statementDay => 'Dag för kontoutdrag';

  @override
  String get paymentDueDay => 'Förfallodag';

  @override
  String dayOfEveryMonth(int day) {
    return 'Dag $day varje månad';
  }

  @override
  String get dayOfMonthNote =>
      'I månader utan den dagen används månadens sista dag.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dagar',
      one: 'i morgon',
      zero: 'i dag',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'förfaller om $days dagar',
      one: 'förfaller i morgon',
      zero: 'förfaller i dag',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Du är skyldig $amount';
  }

  @override
  String get nextDueDate => 'Nästa förfallodatum';

  @override
  String get payCredit => 'Betala av kortet';

  @override
  String get archived => 'Arkiverade';

  @override
  String get archiveWallet => 'Arkivera plånbok';

  @override
  String get unarchiveWallet => 'Använd plånboken igen';

  @override
  String archiveWalletTitle(String name) {
    return 'Arkivera plånboken $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Plånboken försvinner från listorna du väljer från och räknas inte längre i det totala saldot. Dess tidigare transaktioner finns kvar i bokföringen och rapporterna.\n\nÅterkommande transaktioner för plånboken stängs av. Om du använder plånboken igen måste du själv slå på dem.';

  @override
  String get archivedWalletNote =>
      'Plånboken är arkiverad, så du kan inte lägga till transaktioner i den.';

  @override
  String get walletEditHint =>
      'Dra i handtaget till vänster för att ändra ordningen. Slå av ett reglage för att lämna plånboken utanför totalen.';

  @override
  String get walletCategories => 'Plånbokens kategorier';

  @override
  String get walletCategoriesAll => 'Använder alla kategorier';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategorier avstängda',
      one: '$count kategori avstängd',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Kategorier du stänger av visas inte längre när du lägger till en transaktion i plånboken. Tidigare transaktioner och rapporter ändras inte.';

  @override
  String get turnAllOn => 'Slå på alla';

  @override
  String get turnAllOff => 'Stäng av alla';

  @override
  String get categoryWallets => 'Plånböcker som använder den';

  @override
  String get categoryWalletsHelp =>
      'Stäng av den för en plånbok så visas kategorin inte längre när du lägger till en transaktion där. Tidigare transaktioner och rapporter ändras inte.';

  @override
  String get mergeCategory => 'Slå ihop med en annan';

  @override
  String get mergeAction => 'Slå ihop';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Slå ihop $source med $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner flyttas',
      one: '$count transaktion flyttas',
    );
    return '$_temp0 till $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count underkategorier flyttas',
      one: '$count underkategori flyttas',
    );
    return '$_temp0 till $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgetar flyttas',
      one: '$count budget flyttas',
    );
    return '$_temp0 till $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgetar',
      one: '$count budget',
    );
    return '$_temp0 tas bort eftersom $target redan har en för den perioden.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Kategorin $source tas bort. Det går inte att ångra.';
  }

  @override
  String get noMergeTarget =>
      'Det finns ingen kategori av samma typ att slå ihop med.';

  @override
  String get sortCategories => 'Sortera';

  @override
  String get sortByName => 'Efter namn';

  @override
  String get sortByFrequency => 'Mest använda';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transaktioner',
      one: '$countString transaktion',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo vid dagens slut';

  @override
  String get viewMode => 'Visa som';

  @override
  String get viewByTransaction => 'Per transaktion';

  @override
  String get viewByCategory => 'Per kategori';

  @override
  String get viewCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Transaktionskalender';

  @override
  String get calendarDayEmpty => 'Inga transaktioner den här dagen.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Dagrutorna visar bara $currency. Tryck på en dag för att se alla transaktioner.';
  }

  @override
  String get advancedSearch => 'Avancerad sökning';

  @override
  String get searchResults => 'Sökresultat';

  @override
  String get searchResetFilters => 'Återställ';

  @override
  String get allCategoriesOption => 'Alla kategorier';

  @override
  String get amountFrom => 'Belopp från';

  @override
  String get amountTo => 'Belopp till';

  @override
  String get anyDate => 'Alla';

  @override
  String get amountRangeInvalid =>
      'Det lägre beloppet får inte vara större än det högre.';

  @override
  String get searchNothingFound =>
      'Inga matchande transaktioner. Prova med färre villkor.';

  @override
  String get searchTotalsNote =>
      'Pengar in och ut omfattar inte överföringar, saldojusteringar och transaktioner som undantagits från rapporter.';

  @override
  String get duplicateTitle => 'Duplicera transaktion';

  @override
  String get duplicateNotCopied => 'Foton och förfallodatum kopieras inte.';

  @override
  String get duplicateEditFirst => 'Redigera innan du sparar';

  @override
  String get duplicateDone => 'Transaktionen är duplicerad';

  @override
  String duplicateDoneOn(String date) {
    return 'Den nya transaktionen har datumet $date.';
  }

  @override
  String get viewAction => 'Visa';

  @override
  String get previousDay => 'Föregående dag';

  @override
  String get nextDay => 'Nästa dag';

  @override
  String get photos => 'Foton';

  @override
  String photosHelp(int max) {
    return 'Kvitton, fakturor... max antal foton: $max.';
  }

  @override
  String get addPhoto => 'Lägg till foto';

  @override
  String get removePhoto => 'Ta bort foto';

  @override
  String get takePhoto => 'Ta ett foto';

  @override
  String get chooseFromLibrary => 'Välj från biblioteket';

  @override
  String get photoOpenFailed =>
      'Det gick inte att öppna kameran eller biblioteket. Kontrollera appens behörigheter i enhetens inställningar.';

  @override
  String photoUnsupported(int size) {
    return 'Fotot kan inte användas. Välj en JPG, PNG eller WebP under $size MB.';
  }

  @override
  String get photoLoadFailed => 'Fotot är inte laddat';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Budgeten omfattar';

  @override
  String get budgetScopeTotalHelp => 'Alla utgifter under perioden';

  @override
  String get budgetScopeCategoriesHelp =>
      'En eller flera kategorier med gemensam gräns';

  @override
  String get remainingCategories => 'Övriga kategorier';

  @override
  String get budgetScopeRemainingHelp =>
      'Utgifter i kategorier utan egen budget för samma period';

  @override
  String doneWithCount(int count) {
    return 'Klar ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Ingår i $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Budgeten ”$name” finns redan för $range. Redigera den, eller välj andra kategorier eller en annan period.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names och $count till';
  }

  @override
  String get finishedBudgets => 'Avslutade budgetar';

  @override
  String get noFinishedBudgets =>
      'Inga avslutade budgetar än. Budgetar visas här när perioden är slut.';

  @override
  String get firstDayOfMonthLabel => 'Månadens första dag';

  @override
  String get firstDayOfMonthHelp =>
      'Välj din lönedag så att ”den här månaden” räcker från den dagen till dagen före i nästa månad. Gäller översikten, transaktioner, rapporter och nya budgetar på den här enheten. Befintliga budgetar behåller sin period.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Snitt för de senaste $count månaderna',
      one: 'Snitt för föregående månad',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Föregående månad';

  @override
  String get byMemberTitle => 'Per medlem';

  @override
  String get byMemberMe => 'Du';

  @override
  String get bills => 'Räkningar';

  @override
  String get billAdd => 'Lägg till räkning';

  @override
  String get billEdit => 'Redigera räkning';

  @override
  String get billEmpty => 'Inga räkningar än';

  @override
  String get billExplanation =>
      'El, vatten, internet, skolavgifter... Du får en påminnelse när en räkning förfaller, och den registreras först när du trycker på Betala.';

  @override
  String get billOverdue => 'Försenat';

  @override
  String get billDueSoon => 'Förfaller inom 7 dagar';

  @override
  String get billLater => 'Kommande';

  @override
  String get billFinished => 'Avslutade';

  @override
  String get billPay => 'Betala';

  @override
  String get billSkip => 'Hoppa över perioden';

  @override
  String billSkipTitle(String date) {
    return 'Hoppa över perioden $date?';
  }

  @override
  String get billSkipMessage =>
      'Räkningen går vidare till nästa period och ingen utgift registreras.';

  @override
  String get billFinish => 'Avsluta räkning';

  @override
  String get billResume => 'Återuppta räkning';

  @override
  String get billDeleteTitle => 'Ta bort räkningen?';

  @override
  String billDeleteMessage(String name) {
    return 'Ta bort ”$name”? Betalningar som redan registrerats finns kvar bland dina transaktioner.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Förfaller $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar försenat',
      one: '$days dag försenat',
    );
    return '$_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Senast slutförda period: $date';
  }

  @override
  String get billFirstDue => 'Första förfallodatum';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count räkningar',
      one: '$count räkning',
    );
    return '$_temp0 att betala';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, påminner dig om att betala $amount ($category) från $wallet. Du kan ändra beloppet varje gång du betalar.';
  }

  @override
  String billActionFailed(String message) {
    return 'Det fungerade inte: $message';
  }

  @override
  String get exportFile => 'Exportera till CSV/Excel';

  @override
  String get exportTitle => 'Exportera transaktioner';

  @override
  String get exportRange => 'Tidsintervall';

  @override
  String get exportAllTime => 'All tid';

  @override
  String get exportLastMonth => 'Förra månaden';

  @override
  String get exportThisYear => 'I år';

  @override
  String get exportCustomRange => 'Anpassad';

  @override
  String get exportType => 'Transaktionstyp';

  @override
  String get exportAllTypes => 'Alla';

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
      other: '$count transaktioner',
      one: '$count transaktion',
    );
    return '$_temp0 exporteras.';
  }

  @override
  String get exportNothing => 'Inga transaktioner matchar urvalet.';

  @override
  String get exportTypeNote =>
      'Överföringar och saldojusteringar tas bara med när ”Alla” är valt.';

  @override
  String get exportOfflineNote =>
      'Du är offline, så filen innehåller bara data som redan finns på enheten.';

  @override
  String get exportAction => 'Exportera';

  @override
  String exportFailed(String message) {
    return 'Det gick inte att exportera: $message';
  }

  @override
  String get widgetAdd => 'Lägg till transaktion';

  @override
  String get agree => 'Godkänn';

  @override
  String get send => 'Skicka';

  @override
  String get skip => 'Hoppa över';

  @override
  String get viewPlans => 'Visa abonnemang';

  @override
  String get aiUnavailable =>
      'Funktionen är inte tillgänglig. Kontrollera anslutningen och försök igen senare.';

  @override
  String get aiNeedsPremium =>
      'Kvittoskanning och AI-assistenten kräver Premium.';

  @override
  String get aiConsentTitle => 'Skicka data till en AI-tjänst';

  @override
  String get aiConsentBody =>
      'För att funktionen ska fungera skickar appen kvittofotona du skannar, dina frågor och relaterade uppgifter från din bokföring (belopp, kategorier, anteckningar, plånboksnamn, namn på personer du är skyldig eller lånar ut till) till AI-tjänsten Claude som drivs av Anthropic i USA.\n\nAppens server lagrar inte konversationen. Anthropic kan spara uppgifterna i upp till 30 dagar.\n\nDu kan stänga av detta när som helst i Inställningar.';

  @override
  String get aiConsentSetting => 'Skicka data till AI';

  @override
  String get aiConsentOn => 'Tillåtet';

  @override
  String get aiConsentOff => 'Inte tillåtet';

  @override
  String get aiConsentRevoke =>
      'Kvittoskanning och assistenten slutar fungera tills du godkänner igen.';

  @override
  String get turnOff => 'Stäng av';

  @override
  String get scanReceipt => 'Skanna kvitto';

  @override
  String get readingReceipt => 'Läser kvittot...';

  @override
  String get receiptNoAmount =>
      'Beloppet på kvittot går inte att läsa. Ange det själv.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Kvittot är i $currency men du har ingen plånbok i $currency. Originalbeloppet står i anteckningen; ange det omräknade beloppet.';
  }

  @override
  String get assistant => 'AI-assistent';

  @override
  String get assistantIntro =>
      'Fråga om dina utgifter med vanliga ord. Assistenten läser bara din bokföring; den lägger aldrig till eller ändrar något.';

  @override
  String get assistantSampleTop =>
      'Vad spenderade jag mest på den här månaden?';

  @override
  String get assistantSampleCompare =>
      'Var spenderar jag mer än förra månaden?';

  @override
  String get assistantSampleBudget => 'Vilka budgetar håller på att ta slut?';

  @override
  String get assistantHint => 'Skriv en fråga';

  @override
  String get assistantThinking => 'Tittar i din bokföring...';

  @override
  String get assistantDisclaimer =>
      'AI kan ha fel. Dubbelkolla viktiga siffror.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frågor',
      one: '$count fråga',
    );
    return '$_temp0 kvar i dag.';
  }

  @override
  String get bankInbox => 'Banktransaktioner';

  @override
  String bankItemsWaiting(int count) {
    return 'Banktransaktioner att granska: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Inget att granska. När din bank rapporterar pengar in eller ut visas de här så att du kan bekräfta.';

  @override
  String get bankRecord => 'Registrera';

  @override
  String get bankMaybeRecorded =>
      'Din bokföring har redan samma belopp den här dagen.';

  @override
  String get bankNeedsVndWallet =>
      'Du behöver en VND-plånbok som inte är kopplad än.';

  @override
  String get bankReadTitle => 'Läs bankaviseringar';

  @override
  String get bankReadSubtitle => 'Behandlas på den här enheten';

  @override
  String get bankReadDisclosure =>
      'Appen läser aviseringar från bank- och e-plånboksappar för att hitta pengar som kommer in och går ut, även när appen är stängd.\n\nAviseringarna stannar på enheten och skickas aldrig till servern. Appen sparar inte aviseringar med engångskoder (OTP) och ignorerar andra appar.\n\nPå nästa skärm slår du på den här appen i Android-listan.';

  @override
  String get bankReadOffTitle => 'Sluta läsa aviseringar';

  @override
  String get bankReadOffBody =>
      'Poster från aviseringar som du inte har registrerat tas bort. Registrerade transaktioner finns kvar.';

  @override
  String get bankLinks => 'Bankkopplingar';

  @override
  String get bankLinksSubtitle => 'Ta emot transaktioner via SePay';

  @override
  String get bankLinkIntro =>
      'SePay är en tjänst som följer saldoändringar. Du öppnar ett konto och kopplar din bank där. Appen frågar aldrig efter och ser aldrig ditt banklösenord.';

  @override
  String get bankLinkAdd => 'Koppla en plånbok';

  @override
  String get bankLinkPickWallet => 'Plånbok för bankkontot';

  @override
  String get bankLinkWaiting => 'Inga transaktioner mottagna än';

  @override
  String bankLinkLast(String date) {
    return 'Senast mottagen: $date';
  }

  @override
  String get bankLinkNewKey => 'Ny nyckel';

  @override
  String get bankLinkNewKeyConfirm =>
      'Den gamla nyckeln slutar fungera. Klistra in den nya nyckeln i SePay för att fortsätta ta emot transaktioner.';

  @override
  String get bankLinkRemove => 'Koppla bort';

  @override
  String get bankLinkRemoveConfirm =>
      'Poster du inte har registrerat för plånboken tas bort. Registrerade transaktioner finns kvar.';

  @override
  String get bankLinkStep1 =>
      'Skapa ett konto på sepay.vn och lägg till ditt bankkonto.';

  @override
  String get bankLinkStep2 =>
      'Öppna WebHooks, lägg till en webhook och välj både pengar in och pengar ut.';

  @override
  String get bankLinkStep3 => 'Klistra in adressen nedan som URL att anropa.';

  @override
  String get bankLinkStep4 =>
      'Välj API Key-autentisering och klistra in nyckeln nedan.';

  @override
  String get bankLinkUrl => 'Webhook-adress';

  @override
  String get bankLinkKey => 'Nyckel';

  @override
  String get bankLinkKeyOnce =>
      'Nyckeln visas bara en gång. Alla som har den kan skicka falska poster till din granskningslista, så håll den hemlig.';

  @override
  String get bankNeedsWallet =>
      'Du behöver en VND-plånbok för att registrera detta.';

  @override
  String get errorUnexpected => 'Något gick fel. Försök igen.';

  @override
  String get errorTimeout =>
      'Servern tog för lång tid på sig att svara. Kontrollera anslutningen och försök igen.';

  @override
  String get errorOffline =>
      'Det går inte att nå servern. Kontrollera anslutningen och försök igen.';

  @override
  String get errorCancelled => 'Begäran avbröts.';

  @override
  String get errorInsecure => 'Anslutningen till servern är inte säker.';

  @override
  String get errorDeviceLimit =>
      'Du har nått enhetsgränsen för ditt abonnemang.';

  @override
  String get errorBadRequest => 'En del av uppgifterna är inte giltiga.';

  @override
  String get errorSessionExpired => 'Din session har gått ut. Logga in igen.';

  @override
  String get errorForbidden => 'Du har inte behörighet att göra detta.';

  @override
  String get errorNotFound => 'Inget hittades.';

  @override
  String get errorConflict => 'Detta finns redan.';

  @override
  String get errorServer => 'Servern har problem. Försök igen senare.';

  @override
  String get typeDebt => 'Lån';

  @override
  String get typeTransferOut => 'Överföring ut';

  @override
  String get typeTransferIn => 'Överföring in';

  @override
  String get transferInTitle => 'Mottagen överföring';

  @override
  String transferTo(String wallet) {
    return 'Till $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Från $wallet';
  }

  @override
  String get periodFuture => 'Kommande';

  @override
  String get periodThisQuarter => 'Det här kvartalet';

  @override
  String get periodLastQuarter => 'Förra kvartalet';

  @override
  String get periodLastYear => 'Förra året';

  @override
  String get modeDay => 'Per dag';

  @override
  String get modeWeek => 'Per vecka';

  @override
  String get modeMonth => 'Per månad';

  @override
  String get modeQuarter => 'Per kvartal';

  @override
  String get modeYear => 'Per år';

  @override
  String get modeCustom => 'Eget intervall';

  @override
  String get periodAll => 'All tid';

  @override
  String get freqDaily => 'Varje dag';

  @override
  String get freqWeekly => 'Varje vecka';

  @override
  String get freqBiweekly => 'Varannan vecka';

  @override
  String get freqMonthly => 'Varje månad';

  @override
  String get freqQuarterly => 'Varje kvartal';

  @override
  String get freqYearly => 'Varje år';

  @override
  String get reminderTypeGoal => 'Mål';

  @override
  String get unknownDevice => 'Namnlös enhet';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'för $count dagar sedan',
      one: 'för $count dag sedan',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'för $count månader sedan',
      one: 'för $count månad sedan',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Bankkonto';

  @override
  String get walletTypeSavingsLabel => 'Sparande';

  @override
  String get allWalletsScope => 'Alla plånböcker';

  @override
  String get transactionsLoadFailed =>
      'Det gick inte att ladda transaktionerna';

  @override
  String get notificationChannel => 'Aviseringar';

  @override
  String get notificationsTitle => 'Aviseringar';

  @override
  String get noNotificationsYet => 'Inga aviseringar ännu';

  @override
  String get notificationsExplanation =>
      'Påminnelser, räkningar, budgetar och ändringar i delade plånböcker visas här.';

  @override
  String get couldNotLoadNotifications =>
      'Det gick inte att ladda aviseringarna';

  @override
  String get unreadLabel => 'Oläst';

  @override
  String get csvType => 'Typ';

  @override
  String get csvCurrency => 'Valuta';

  @override
  String get importBadDate => 'Datumet gick inte att läsa';

  @override
  String get importBadAmount => 'Beloppet gick inte att läsa';

  @override
  String get importZeroAmount => 'Beloppet är 0';

  @override
  String get importAmountTooLarge => 'Beloppet är för stort';

  @override
  String get importEmptyFile => 'Filen är tom.';

  @override
  String get importFileTooLarge =>
      'Filen är för stor (högst 10 MB). Dela upp den i mindre filer.';

  @override
  String get importNoData => 'Filen innehåller inga data.';

  @override
  String get importBadEncoding =>
      'Texten i filen gick inte att läsa. Spara den igen som .xlsx eller ”CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'Gamla Excel-filer (.xls) och lösenordsskyddade filer går inte att läsa. Öppna filen i Excel och spara den som .xlsx eller .csv.';

  @override
  String get importBadExcel =>
      'Excel-filen gick inte att läsa. Öppna den i Excel och spara den igen.';

  @override
  String get importExcelTooLarge =>
      'Excel-filen är för stor. Dela upp den i mindre filer.';

  @override
  String get importExcelNoData => 'Excel-filen innehåller inga data.';

  @override
  String importColumn(int number) {
    return 'Kolumn $number';
  }

  @override
  String get uncategorized => 'Utan kategori';

  @override
  String get importBalanceNote => 'Saldorättelse för importerad fil';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from kan inte importeras till en plånbok i $to';
  }

  @override
  String get categoryInUse =>
      'Kategorin används, så den kan inte tas bort. Du kan dölja den i stället.';

  @override
  String get categoryPendingSync =>
      'En del transaktioner i kategorin har inte laddats upp än. Kontrollera anslutningen och försök igen.';

  @override
  String get googleNotConfigured =>
      'Google-inloggning är inte konfigurerad på webben.';

  @override
  String get googleNoToken =>
      'Google bekräftade inte din identitet. Försök igen.';

  @override
  String get reminderNotFound => 'Påminnelsen hittades inte.';

  @override
  String get recurringNeedsWallet =>
      'Välj en plånbok för den återkommande transaktionen.';

  @override
  String get recurringNotFound =>
      'Den återkommande transaktionen hittades inte.';

  @override
  String get walletNotFound => 'Plånboken finns inte på den här enheten.';

  @override
  String get budgetNotFound => 'Budgeten finns inte på den här enheten.';

  @override
  String get perkWallets => 'Plånböcker';

  @override
  String get perkDevices => 'Enheter';

  @override
  String get perkCategories => 'Skapa egna utgiftskategorier';

  @override
  String get perkAi => 'Kvittoskanning och AI-assistent';

  @override
  String get upgradeToPremium => 'Uppgradera till Premium';

  @override
  String get premiumPlan => 'Premium-abonnemang';

  @override
  String get purchaseFailed =>
      'Köpet kunde inte slutföras. Om du inte har debiterats kan du försöka igen.';

  @override
  String get purchasePending =>
      'Google Play väntar på din betalning. Ditt abonnemang aktiveras när den har gått igenom.';

  @override
  String get purchaseNotConfirmed =>
      'Det går inte att nå servern. Om du redan har betalat aktiveras ditt abonnemang när du är online igen.';

  @override
  String get noPurchaseToRestore =>
      'Inget köpt abonnemang hittades för det här Google-kontot.';

  @override
  String get subscribePlan => 'Prenumerera';

  @override
  String pricePerMonth(String price) {
    return '$price per månad';
  }

  @override
  String pricePerYear(String price) {
    return '$price per år';
  }

  @override
  String get planAutoRenews =>
      'Abonnemanget förnyas automatiskt via Google Play tills du säger upp det. Du kan säga upp det när som helst i Google Play.';

  @override
  String get restorePurchase => 'Återställ köp';

  @override
  String get manageInGooglePlay => 'Hantera abonnemang i Google Play';

  @override
  String get changePlan => 'Byt plan';

  @override
  String get changePlanNote =>
      'Google Play debiterar den nya planen direkt och lägger till tiden som är kvar på din nuvarande plan. Din nuvarande plan förnyas inte längre.';

  @override
  String get planOnOtherGoogleAccount =>
      'Din nuvarande plan finns inte på det här Google-kontot. Byt till Google-kontot du köpte den med och försök igen.';

  @override
  String get deleteAccountKeepsPlan =>
      'Ditt abonnemang i Google Play sägs inte upp när du raderar kontot. Säg upp det där först så att du inte debiteras igen.';
}
