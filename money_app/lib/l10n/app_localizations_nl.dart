// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Welkom terug';

  @override
  String get loginCreateAccount => 'Maak een nieuw account';

  @override
  String get loginSubtitleLogin => 'Log in om je financiën te beheren';

  @override
  String get loginSubtitleRegister => 'Registreer je om te beginnen';

  @override
  String get fullName => 'Volledige naam';

  @override
  String get pleaseEnterFullName => 'Vul je volledige naam in';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Vul je e-mailadres in';

  @override
  String get pleaseEnterValidEmail => 'Vul een geldig e-mailadres in';

  @override
  String get password => 'Wachtwoord';

  @override
  String get pleaseEnterPassword => 'Vul je wachtwoord in';

  @override
  String get passwordTooShort => 'Wachtwoord moet minstens 6 tekens hebben';

  @override
  String get login => 'Inloggen';

  @override
  String get createAccount => 'Account maken';

  @override
  String get or => 'Of';

  @override
  String get continueWithGoogle => 'Doorgaan met Google';

  @override
  String get noAccountYetRegister => 'Nog geen account? Registreren';

  @override
  String get alreadyHaveAccountLogin => 'Al een account? Inloggen';

  @override
  String get language => 'Taal';

  @override
  String get chooseLanguage => 'Kies een taal';

  @override
  String get chooseWallet => 'Kies portemonnee';

  @override
  String get noWalletsYetCreateOne =>
      'Nog geen portemonnees. Maak er eerst een!';

  @override
  String get note => 'Notitie';

  @override
  String get enterNote => 'Vul een notitie in';

  @override
  String get chooseCategory => 'Kies categorie';

  @override
  String get tabExpense => 'Uitgaven';

  @override
  String get tabIncome => 'Inkomsten';

  @override
  String get tabDebt => 'Schulden';

  @override
  String get otherGroup => 'Overig';

  @override
  String get noCategoriesForThisType => 'Nog geen categorieën voor dit type';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Geen categorieën gevonden voor “$keyword”';
  }

  @override
  String get search => 'Zoeken';

  @override
  String get account => 'Account';

  @override
  String get reload => 'Opnieuw laden';

  @override
  String get manageAccount => 'Account beheren';

  @override
  String get savingsGoals => 'Spaardoelen';

  @override
  String get reminders => 'Herinneringen';

  @override
  String get loggedInDevices => 'Ingelogde apparaten';

  @override
  String get changePassword => 'Wachtwoord wijzigen';

  @override
  String get theme => 'Thema';

  @override
  String get themeLight => 'Licht';

  @override
  String get support => 'Hulp';

  @override
  String get aboutUs => 'Over de app';

  @override
  String get logout => 'Uitloggen';

  @override
  String appVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get defaultUserName => 'Gebruiker';

  @override
  String get freeAccountUpgrade => 'Gratis account';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · tot $until';
  }

  @override
  String get myWallets => 'Mijn portemonnees';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portemonnees',
      one: '$count portemonnee',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Accountgegevens';

  @override
  String fullNameValue(String name) {
    return 'Volledige naam: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail: $email';
  }

  @override
  String get close => 'Sluiten';

  @override
  String get currentPassword => 'Huidig wachtwoord';

  @override
  String get newPasswordMinLength => 'Nieuw wachtwoord (minstens 6 tekens)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Na het wijzigen kun je andere ingelogde apparaten uitloggen.';

  @override
  String get logoutAllDevicesTitle => 'Andere apparaten uitloggen?';

  @override
  String get logoutAllDevicesQuestion =>
      'Wil je alle andere apparaten uitloggen die nu zijn ingelogd?';

  @override
  String get keepAllDevicesLoggedIn => 'Nee, laat ze ingelogd';

  @override
  String get logoutAllDevicesConfirm => 'Alles uitloggen';

  @override
  String get cancel => 'Annuleren';

  @override
  String get change => 'Wijzigen';

  @override
  String get logoutConfirmMessage => 'Uitloggen op dit apparaat?';

  @override
  String get registerTitle => 'Registreren';

  @override
  String get confirmPassword => 'Wachtwoord bevestigen';

  @override
  String get pleaseConfirmPassword => 'Bevestig je wachtwoord';

  @override
  String get passwordsDoNotMatch => 'Wachtwoorden komen niet overeen';

  @override
  String get navOverview => 'Overzicht';

  @override
  String get navTransactions => 'Transacties';

  @override
  String get navBudget => 'Budget';

  @override
  String get navTransactionSingular => 'Transactie';

  @override
  String get transfer => 'Overboeking';

  @override
  String get recurringShort => 'Terugkerend';

  @override
  String get addNew => 'Nieuw toevoegen';

  @override
  String get couldNotLoadOverview => 'Overzicht kan niet worden geladen';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get totalBalance => 'Totaalsaldo';

  @override
  String totalBalanceExcluding(int count) {
    return 'Totaalsaldo (zonder $count verborgen portemonnees)';
  }

  @override
  String get totalBalanceHelpText =>
      'Dit is het totaalsaldo van al je portemonnees.';

  @override
  String viewAllCount(int count) {
    return 'Alles bekijken ($count)';
  }

  @override
  String get noWalletsYet => 'Nog geen portemonnees';

  @override
  String get notEnoughDataThisMonth =>
      'Nog niet genoeg gegevens om deze maand te analyseren';

  @override
  String get totalExpense => 'Totale uitgaven';

  @override
  String totalSpentValue(String amount) {
    return 'Totaal uitgegeven: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Maand $month/$year';
  }

  @override
  String get average => 'Gemiddelde';

  @override
  String perDayValue(String amount) {
    return '$amount/dag';
  }

  @override
  String get viewDetails => 'Details bekijken';

  @override
  String get noPreviousMonthToCompare =>
      'geen vorige maand om mee te vergelijken';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% t.o.v. vorige maand';
  }

  @override
  String get spendingInsight => 'Inzichten van deze maand';

  @override
  String get previousPeriod => 'Vorige periode';

  @override
  String get nextPeriod => 'Volgende periode';

  @override
  String get choosePeriod => 'Kies periode';

  @override
  String get spendingInsightHelpText =>
      'De categorie waaraan je deze maand het meest uitgeeft, je gemiddelde uitgaven per dag en een vergelijking met vorige maand.';

  @override
  String get reportThisMonth => 'Rapport van deze maand';

  @override
  String reportForMonth(int month, int year) {
    return 'Rapport van $month/$year';
  }

  @override
  String get viewReport => 'Rapport bekijken';

  @override
  String get totalSpentLabel => 'Totaal uitgegeven';

  @override
  String get totalIncome => 'Totale inkomsten';

  @override
  String get reportPageTitle => 'Rapport';

  @override
  String get netIncomeLabel => 'Netto-inkomsten';

  @override
  String get viewDetailsAction => 'Details bekijken';

  @override
  String get netIncomeDetailTitle => 'Details netto-inkomsten';

  @override
  String get expenseDetailTitle => 'Details uitgaven';

  @override
  String get incomeDetailTitle => 'Details inkomsten';

  @override
  String reportExcludedNote(int count) {
    return 'In het saldo ontbreken $count portemonnee(s) die niet meetellen in het totaal. Inkomsten en uitgaven gaan nog steeds over alle portemonnees.';
  }

  @override
  String get incomeShortLabel => 'Inkomsten';

  @override
  String get expenseShortLabel => 'Uitgaven';

  @override
  String get reportByGroupLabel => 'Rapport per groep';

  @override
  String get viewGroupReportAction => 'Rapport per groep bekijken';

  @override
  String get debtLabel => 'Schulden';

  @override
  String get lendLabel => 'Uitlenen';

  @override
  String get otherShortLabel => 'Overig';

  @override
  String get chooseWalletScopeTitle => 'Kies bereik';

  @override
  String get reportHelpMessage =>
      'De cijfers komen uit transacties die op dit apparaat zijn vastgelegd, voor de periode en portemonnees die je hierboven hebt gekozen. Geleend geld telt als inkomsten en terugbetalingen en uitgeleend geld tellen als uitgaven, omdat beide het echte saldo van de portemonnee veranderen.';

  @override
  String get noDataForPeriod => 'Geen transacties vastgelegd in deze periode';

  @override
  String get chooseGroupLabel => 'Kies groep';

  @override
  String get chooseGroupToViewReport => 'Kies een groep om het rapport te zien';

  @override
  String get dailyAverageLabel => 'Daggemiddelde';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Vergelijk met het gemiddelde van 3 maanden';

  @override
  String get showAction => 'Tonen';

  @override
  String get hideAction => 'Verbergen';

  @override
  String get detailsTabLabel => 'Details';

  @override
  String get trendTabLabel => 'Trend';

  @override
  String get transactionListLink => 'Transactielijst';

  @override
  String get overspent => 'Te veel uitgegeven';

  @override
  String get remainingThisMonth => 'Over deze maand';

  @override
  String get noIncomeRecordedThisMonth =>
      'Geen inkomsten vastgelegd deze maand';

  @override
  String percentOfIncomeSpent(String percent) {
    return '$percent% van je inkomsten uitgegeven';
  }

  @override
  String get quickActions => 'Snelle acties';

  @override
  String get goals => 'Doelen';

  @override
  String get proPlan => 'Pro-abonnement';

  @override
  String get recentTransactions => 'Recente transacties';

  @override
  String get viewAll => 'Alles bekijken';

  @override
  String get noTransactionsYet => 'Nog geen transacties';

  @override
  String get topSpending => 'Grootste uitgaven';

  @override
  String get noExpensesThisMonth => 'Geen uitgaven vastgelegd deze maand';

  @override
  String get countedTowardTotal => 'Telt mee in het totaal';

  @override
  String get notCountedTowardTotal => 'Telt niet mee in het totaal';

  @override
  String get done => 'Klaar';

  @override
  String get edit => 'Bewerken';

  @override
  String get grandTotal => 'Eindtotaal';

  @override
  String get grandTotalHelpText =>
      'Het totaalsaldo van de portemonnees die meetellen, zonder de portemonnees die je hebt uitgesloten. Portemonnees in andere valuta staan apart, omdat de app geen wisselkoersen omrekent.';

  @override
  String get addWallet => 'Portemonnee toevoegen';

  @override
  String get linkService => 'Dienst koppelen';

  @override
  String deleteWalletTitle(String name) {
    return '“$name” verwijderen?';
  }

  @override
  String get deleteWalletMessage =>
      'Alle transacties in deze portemonnee worden ook verwijderd en kunnen niet worden hersteld. Overboekingen die al naar andere portemonnees zijn gegaan, blijven daar staan.';

  @override
  String get delete => 'Verwijderen';

  @override
  String get addWalletTitle => 'Portemonnee toevoegen';

  @override
  String get chooseWalletType => 'Kies type portemonnee';

  @override
  String get walletTypeCash => 'Contant';

  @override
  String get walletTypeCashSubtitle => 'Contant geld op zak';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeBankSubtitle => 'Bankrekening, pinpas';

  @override
  String get walletTypeEWallet => 'E-wallet';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Spaarportemonnee';

  @override
  String get walletTypeSavingsSubtitle => 'Spaargeld';

  @override
  String get later => 'Later';

  @override
  String get currencyLabel => 'Valuta';

  @override
  String get currencyListLoadError =>
      'De valutalijst kan niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get linkedBank => 'Gekoppelde bank';

  @override
  String get notLinked => 'Niet gekoppeld';

  @override
  String get noNoteYet => 'Nog geen notitie';

  @override
  String get excludeFromTotal => 'Niet meetellen in totaal';

  @override
  String get excludeFromTotalHelpText =>
      'Deze portemonnee niet meetellen in het totaalsaldo op het startscherm';

  @override
  String get action => 'Actie';

  @override
  String get transferToAnotherWallet => 'Overboeken naar andere portemonnee';

  @override
  String get deleteWallet => 'Portemonnee verwijderen';

  @override
  String get currencyVnd => 'Vietnamese dong';

  @override
  String get currencyUsd => 'Amerikaanse dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Doelen kunnen niet worden geladen';

  @override
  String get addGoal => 'Doel toevoegen';

  @override
  String get noGoalsYet => 'Nog geen doelen';

  @override
  String get goalExplanation =>
      'Een doel is een spaarportemonnee met een streefbedrag. Zodra je er geld in stopt, groeit het doel vanzelf; je hoeft verder niets te doen.';

  @override
  String get createGoal => 'Doel maken';

  @override
  String get goalReached => 'Doel bereikt 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'nog $amount nodig';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return '$_temp0 te laat';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return 'nog $_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return '$amount/maand nodig';
  }

  @override
  String get goalStatusCompleted => 'Voltooid';

  @override
  String get goalStatusOverdue => 'Te laat';

  @override
  String get goalStatusInProgress => 'Bezig';

  @override
  String get editWallet => 'Portemonnee bewerken';

  @override
  String addWalletTypeTitle(String type) {
    return '$type toevoegen';
  }

  @override
  String get walletName => 'Naam van portemonnee';

  @override
  String get walletNameHint => 'bijv. Contant';

  @override
  String get currentAmount => 'Huidig bedrag';

  @override
  String get initialBalance => 'Beginsaldo';

  @override
  String get chooseBank => 'Kies een bank';

  @override
  String get goalTarget => 'Doel';

  @override
  String get endDate => 'Einddatum';

  @override
  String get noDeadlineSet => 'Geen deadline ingesteld';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Deze portemonnee niet meetellen in het totaalsaldo';

  @override
  String get save => 'Opslaan';

  @override
  String get keypadDone => 'KLAAR';

  @override
  String get needAtLeastTwoWallets =>
      'Je hebt minstens 2 portemonnees nodig om geld over te boeken.\nMaak eerst nog een portemonnee.';

  @override
  String get fromWallet => 'Van portemonnee';

  @override
  String get transferFromWalletTitle => 'Overboeken van portemonnee';

  @override
  String get toWallet => 'Naar portemonnee';

  @override
  String get transferToWalletTitle => 'Overboeken naar portemonnee';

  @override
  String get transferAmount => 'Over te boeken bedrag';

  @override
  String get receivedAmount => 'Ontvangen bedrag';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'De twee portemonnees hebben verschillende valuta ($from → $to), dus vul het werkelijk ontvangen bedrag in.';
  }

  @override
  String get transferDate => 'Datum van overboeking';

  @override
  String get afterTransfer => 'Na overboeking';

  @override
  String get balanceAdjustmentTitle => 'Saldo aanpassen';

  @override
  String get currentBalanceLabel => 'Huidig saldo';

  @override
  String get actualBalanceLabel => 'Werkelijk saldo';

  @override
  String get chooseWalletToAdjustTitle =>
      'Kies een portemonnee om aan te passen';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Het saldo klopt al, aanpassen is niet nodig.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Saldo stijgt met $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Saldo daalt met $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo aangepast';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Saldo kan niet worden aangepast: $message';
  }

  @override
  String get duplicate => 'Dupliceren';

  @override
  String get deleteTransactionAction => 'Transactie verwijderen';

  @override
  String get deleteTransferConfirmMessage =>
      'Deze overboeking verwijderen? Beide kanten in beide portemonnees worden verwijderd.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '“$title” verwijderen? Het saldo van de portemonnee wordt opnieuw berekend.';
  }

  @override
  String get editTransaction => 'Transactie bewerken';

  @override
  String get addTransaction => 'Transactie toevoegen';

  @override
  String get chooseAccount => 'Kies rekening';

  @override
  String get amount => 'Bedrag';

  @override
  String get category => 'Categorie';

  @override
  String get allWallets => 'Alle portemonnees';

  @override
  String get selectedWalletFallback => 'Gekozen portemonnee';

  @override
  String get searchTransactionsTooltip => 'Transacties zoeken';

  @override
  String get searchByNameNoteCategoryHint => 'Zoek op naam, notitie, categorie';

  @override
  String get closeSearchTooltip => 'Zoeken sluiten';

  @override
  String get optionsTooltip => 'Opties';

  @override
  String get fromDate => 'Vanaf datum';

  @override
  String get toDate => 'Tot en met datum';

  @override
  String get moneyIn => 'Geld erin';

  @override
  String get moneyOut => 'Geld eruit';

  @override
  String get walletTransferRow => 'Overboeking tussen portemonnees';

  @override
  String get transferMovedInsideTooltip =>
      'Geld dat je tussen je eigen portemonnees hebt verplaatst.\nGeen inkomsten of uitgaven, dus niet meegeteld in de twee regels hierboven.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Geld dat uit een andere portemonnee van jou is overgeboekt.\nGeen inkomsten of uitgaven, dus niet meegeteld in de twee regels hierboven.';

  @override
  String get balanceAdjustmentRow => 'Saldoaanpassing';

  @override
  String get balanceAdjustmentTooltip =>
      'Het saldo van de portemonnee is gelijkgemaakt aan het echte saldo.\nGeen inkomsten of uitgaven, dus niet meegeteld in de twee regels hierboven.';

  @override
  String get viewByGroupMenuItem => 'Per groep bekijken';

  @override
  String get bulkDeleteMenuItem => 'Meerdere transacties verwijderen';

  @override
  String get adjustBalanceMenuItem => 'Saldo aanpassen';

  @override
  String get syncWalletMenuItem => 'Portemonnee synchroniseren';

  @override
  String get syncWalletSuccessLog => 'Gesynchroniseerd';

  @override
  String syncWalletFailedLog(String message) {
    return 'Synchroniseren mislukt: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count geselecteerd';
  }

  @override
  String get cancelSelectionTooltip => 'Selectie opheffen';

  @override
  String get deleteSelectedAction => 'Verwijderen';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties',
      one: '$count transactie',
    );
    return '$_temp0 verwijderen?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'De saldo\'s van je portemonnees worden opnieuw berekend. Bij geselecteerde overboekingen wordt ook de tegenboeking in de andere portemonnee verwijderd.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return '$failed/$total transacties konden niet worden verwijderd: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties',
      one: '$count transactie',
    );
    return '$_temp0 verwijderd';
  }

  @override
  String get selectModeEnterTooltip => 'Meerdere selecteren';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Geen geladen transacties gevonden voor “$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '$count geladen transacties gevonden voor “$keyword”';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Alleen transacties in $currency tellen mee. Portemonnees in $walletNames zijn hier niet bij opgeteld.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Saldo $name';
  }

  @override
  String get balanceLabel => 'Saldo';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verborgen portemonnees',
      one: '$count verborgen portemonnee',
    );
    return 'Saldo (inclusief $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Transacties kunnen niet worden geladen';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Geen transacties in “$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Geen transacties gevonden voor “$keyword”';
  }

  @override
  String transferToWalletName(String name) {
    return 'Naar $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Van $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Alle $count transacties getoond';
  }

  @override
  String get noWalletsShort => 'Nog geen portemonnees';

  @override
  String get allWalletsSubtitle =>
      'Transacties van al je eigen portemonnees samen';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get previousMonth => 'Vorige maand';

  @override
  String get nextMonth => 'Volgende maand';

  @override
  String monthSlashYear(int month, int year) {
    return 'Maand $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Budgetten kunnen niet worden geladen';

  @override
  String get noBudgetsYet => 'Nog geen budgetten';

  @override
  String get createBudgetToTrackSpending =>
      'Maak een budget om je uitgaven bij te houden';

  @override
  String get createBudget => 'Budget maken';

  @override
  String get spentLabel => 'Uitgegeven';

  @override
  String get overLimit => 'Overschreden';

  @override
  String get remaining => 'Resterend';

  @override
  String get deleteBudgetTitle => 'Budget verwijderen';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Limiet “$name” verwijderen?';
  }

  @override
  String get overallTotal => 'Totaalbudget';

  @override
  String get editBudget => 'Budget bewerken';

  @override
  String get addBudget => 'Budget toevoegen';

  @override
  String get lockedFieldsNote =>
      'Categorie en periode kun je na het maken niet meer wijzigen. Verwijder daarvoor dit budget en maak een nieuw budget.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Er is al een totaalbudget voor de periode $range. Bewerk dat budget in plaats van een nieuw te maken.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Een budget voor de categorie $category overlapt al met de periode $range.';
  }

  @override
  String get budgetCalculationTitle => 'Hoe het budget wordt berekend';

  @override
  String get budgetCalculationExplanation =>
      'Alleen uitgaven binnen de exacte periode en in portemonnees met dezelfde valuta tellen mee. Transacties die je alvast voor de volgende periode hebt vastgelegd, tellen nog niet. Elke categorie kan maar één budget per periode hebben en periodes mogen niet overlappen.';

  @override
  String get periodTypeLabel => 'Type periode';

  @override
  String get choosePeriodType => 'Kies type periode';

  @override
  String get periodTypeDay => 'Dag';

  @override
  String get periodTypeWeek => 'Week';

  @override
  String get periodTypeMonth => 'Maand';

  @override
  String get periodTypeQuarter => 'Kwartaal';

  @override
  String get periodTypeYear => 'Jaar';

  @override
  String get periodTypeAll => 'Alles';

  @override
  String get periodTypeCustom => 'Aangepast';

  @override
  String get timeRangeSheetTitle => 'Tijdsbestek';

  @override
  String get periodAppliedLabel => 'Geldende periode';

  @override
  String get customStartDateLabel => 'Van';

  @override
  String get customEndDateLabel => 'Tot en met';

  @override
  String get repeatBudgetLabel => 'Herhalen';

  @override
  String get repeatBudgetHelpText =>
      'Als deze periode eindigt, wordt de volgende automatisch gemaakt met dezelfde lengte en limiet.';

  @override
  String get editRecurringTransactionTitle =>
      'Terugkerende transactie bewerken';

  @override
  String get recurringTransactionTitle => 'Terugkerende transactie';

  @override
  String get descriptionLabel => 'Omschrijving';

  @override
  String get walletLabel => 'Portemonnee';

  @override
  String get loadingEllipsis => 'Laden...';

  @override
  String get repeatLabel => 'Herhalen';

  @override
  String get startFrom => 'Begint op';

  @override
  String get endLabel => 'Eindigt';

  @override
  String get noLimit => 'Geen limiet';

  @override
  String get dayOfMonthLabel => 'Dag van de maand';

  @override
  String followStartDate(int day) {
    return 'Zelfde als startdatum ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Dag $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' op dag $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, legt automatisch $amount ($category) vast in portemonnee $wallet.';
  }

  @override
  String get couldNotLoadList => 'De lijst kan niet worden geladen';

  @override
  String get addRule => 'Regel toevoegen';

  @override
  String get noRecurringTransactionsYet => 'Nog geen terugkerende transacties';

  @override
  String get recurringTransactionExplanation =>
      'Maak regels voor terugkerende posten zoals huur, salaris of abonnementen. De app legt de transactie automatisch vast op de vervaldatum.';

  @override
  String nextOccurrence(String date) {
    return 'Volgende: $date';
  }

  @override
  String get paused => 'Gepauzeerd';

  @override
  String get holdToDelete => 'Houd vast om te verwijderen';

  @override
  String get deleteRuleTitle => 'Regel verwijderen';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '“$description” verwijderen? Transacties die al zijn gemaakt, blijven bewaard.';
  }

  @override
  String get editReminder => 'Herinnering bewerken';

  @override
  String get newReminder => 'Nieuwe herinnering';

  @override
  String get whatToRemind => 'Waaraan herinneren';

  @override
  String get whatToRemindHint => 'Bijv. huur betalen';

  @override
  String get reminderTypeLabel => 'Type herinnering';

  @override
  String get typeBill => 'Rekening';

  @override
  String get typeCustom => 'Aangepast';

  @override
  String get reminderDateLabel => 'Datum van herinnering';

  @override
  String get reminderTimeLabel => 'Tijd van herinnering';

  @override
  String get relatedBudgetLabel => 'Gekoppeld budget';

  @override
  String get relatedGoalLabel => 'Gekoppeld doel';

  @override
  String get notAttached => 'Niet gekoppeld';

  @override
  String get reminderHintText =>
      'Je telefoon toont een melding op het ingestelde tijdstip, ook als je offline bent.';

  @override
  String get noBudgetsToAttach => 'Nog geen budgetten om te koppelen.';

  @override
  String get noGoalsToAttach => 'Nog geen doelen om te koppelen.';

  @override
  String get reminderHintWeb =>
      'De webversie kan geen meldingen sturen. Kijk bij Herinneringen wat er aankomt, of gebruik de app op je telefoon om op tijd een melding te krijgen.';

  @override
  String get remindersTitle => 'Herinneringen';

  @override
  String get couldNotLoadReminders =>
      'Herinneringen kunnen niet worden geladen';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Te doen';

  @override
  String get doneSection => 'Klaar';

  @override
  String get addReminder => 'Herinnering toevoegen';

  @override
  String get noRemindersYet => 'Nog geen herinneringen';

  @override
  String get reminderListExplanation =>
      'Houd bij wat eraan komt, zoals huur, schulden of je budget nakijken, zodat je niets vergeet.';

  @override
  String get unmark => 'Markering opheffen';

  @override
  String get markDone => 'Markeren als gedaan';

  @override
  String get holdToDeleteMultiline => 'Houd vast om\nte verwijderen';

  @override
  String dueNow(String time) {
    return 'Nu aan de beurt — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return '$_temp0 te laat — $time';
  }

  @override
  String todayAt(String time) {
    return 'Vandaag $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Morgen $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return 'nog $_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Herinnering verwijderen';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '“$title” verwijderen?';
  }

  @override
  String get upgradePlanPageTitle => 'Abonnement upgraden';

  @override
  String get upgradeAccountHeading => 'Account upgraden';

  @override
  String get inUse => 'In gebruik';

  @override
  String expiresOn(String date) {
    return 'Verloopt $date';
  }

  @override
  String get logoutDeviceTooltip => 'Dit apparaat uitloggen';

  @override
  String get logoutDeviceTitle => 'Dit apparaat uitloggen?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName wordt uitgelogd en moet opnieuw inloggen.\n\nJe gegevens veranderen niet: portemonnees, transacties en budgetten blijven op de server staan.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '$used/$max apparaten in gebruik';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Je hebt de limiet bereikt. Log een apparaat uit voordat je een nieuw toevoegt.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max portemonnees',
      one: '$max portemonnee',
    );
    return 'Met het gratis abonnement kun je maximaal $_temp0 hebben. Voor meer heb je Premium nodig.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Met het gratis abonnement kun je geen uitgavencategorieën maken. De standaardcategorieën kun je wel gebruiken.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Met het gratis abonnement kun je geen uitgavencategorieën maken. Kies een standaardcategorie voor: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Het maximale aantal apparaten hangt af van je abonnement.';

  @override
  String get deviceCalculationTitle => 'Hoe apparaten worden geteld';

  @override
  String get deviceCalculationExplanation =>
      'Elk apparaat telt één keer, ook als je er vaker op inlogt. Als je uitlogt, komt de plek direct vrij. Na opnieuw installeren telt de app als een nieuw apparaat.';

  @override
  String get noDevicesRecordedYet => 'Nog geen apparaten geregistreerd';

  @override
  String get pullToReloadHint =>
      'Trek omlaag om opnieuw te laden. Blijft de lijst leeg, log dan opnieuw in.';

  @override
  String get currentDeviceBadge => 'Dit apparaat';

  @override
  String lastActive(String label) {
    return 'Actief: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices apparaten',
      one: '$maxDevices apparaat',
    );
    return 'Maximum van $_temp0 bereikt';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Kies een apparaat om uit te loggen, dan wordt dit apparaat ingelogd.';

  @override
  String get phoneNumberLabel => 'Telefoonnummer';

  @override
  String get phoneNumberHint => 'Bijv. 0912345678';

  @override
  String get dateOfBirthLabel => 'Geboortedatum';

  @override
  String get notSetYet => 'Niet ingesteld';

  @override
  String get addressLabel => 'Adres';

  @override
  String get addressHint => 'Bijv. Dorpsstraat 1, 1234 AB Amsterdam';

  @override
  String get convertCurrencyTooltip => 'Omrekenen uit andere valuta';

  @override
  String get convertCurrencyTitle => 'Wisselkoers omrekenen';

  @override
  String get convertFromLabel => 'Van';

  @override
  String get convertAmountHint => 'Vul een bedrag in';

  @override
  String get applyAction => 'Toepassen';

  @override
  String get checkRateAction => 'Koers bekijken';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Omgerekend van $amount tegen een referentiekoers.';
  }

  @override
  String get convertHelperNote =>
      'Alleen een suggestie bij het invullen van het bedrag. Saldo\'s en totalen worden er niet automatisch door aangepast.';

  @override
  String get insightWeekTitle => 'Deze week t.o.v. vorige week';

  @override
  String get insightMonthTitle => 'Deze maand t.o.v. vorige maand';

  @override
  String get thisWeekLabel => 'Deze week';

  @override
  String get lastWeekLabel => 'Vorige week';

  @override
  String get thisMonthLabel => 'Deze maand';

  @override
  String get noPreviousPeriodToCompare =>
      'Nog geen gegevens voor de vorige periode';

  @override
  String get insightHelpText =>
      'Vergelijkt geld erin en geld eruit van twee opeenvolgende periodes. Alleen ter informatie, zonder invloed op saldo\'s of opgeslagen totalen.';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get displaySection => 'Weergave';

  @override
  String get systemSection => 'Systeem';

  @override
  String get databaseSection => 'Database';

  @override
  String get firstDayOfWeekLabel => 'Eerste dag van de week';

  @override
  String get weekdayMonday => 'Maandag';

  @override
  String get weekdaySunday => 'Zondag';

  @override
  String get moneyDisplayStyleLabel => 'Weergave van bedragen';

  @override
  String get moneyAbbreviateLabel => 'Grote bedragen afkorten';

  @override
  String get moneyShowCurrencyUnitLabel => 'Valuta tonen';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Altijd decimalen tonen';

  @override
  String get moneyDecimalSeparatorSection => 'Decimaalteken';

  @override
  String get moneyNegativeStyleSection =>
      'Weergave van positieve/negatieve getallen';

  @override
  String get moneyNegativeStyleDefault => 'Standaardkleur';

  @override
  String get moneyNegativeStyleSign => 'Met +/- teken';

  @override
  String get moneyNegativeStyleParentheses => 'Met haakjes ( )';

  @override
  String get dateFormatLabel => 'Datumnotatie';

  @override
  String get overviewDisplayModeLabel => 'Weergave van het overzicht';

  @override
  String get chooseOverviewDisplayMode => 'Kies weergave';

  @override
  String get overviewModeMoneyInOut => 'Geld erin/Geld eruit';

  @override
  String get overviewModeBalance => 'Begin-/Eindsaldo';

  @override
  String get openingBalanceLabel => 'Beginsaldo';

  @override
  String get closingBalanceLabel => 'Eindsaldo';

  @override
  String get todayAllowance => 'Vandaag nog te besteden';

  @override
  String get todayAllowanceOver => 'Budget van deze maand overschreden';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return 'Op basis van maandbudgetten, nog $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Maandlimieten';

  @override
  String periodLimitTitle(String period) {
    return '$period limieten';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return 'nog $_temp0, $amount per dag';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return 'nog $_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Maandelijks';

  @override
  String get budgetGroupOther => 'Andere periodes';

  @override
  String budgetOverBy(String amount) {
    return '$amount overschreden';
  }

  @override
  String budgetLeft(String amount) {
    return 'nog $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limiet $amount';
  }

  @override
  String get budgetProjected => 'Verwacht';

  @override
  String get noBudgetsForFilter => 'Geen budgetten voor dit type periode';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Budget $name: nog $left, hierna $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Budget $name: nog $left, hiermee ga je er $over overheen';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Budget $name is al met $over overschreden';
  }

  @override
  String get filterAll => 'Alles';

  @override
  String get filterExpense => 'Uitgaven';

  @override
  String get filterIncome => 'Inkomsten';

  @override
  String get filterDebt => 'Schulden';

  @override
  String get filterTransfer => 'Overboeking';

  @override
  String get noTransactionsOfType =>
      'Geen transacties van dit type in deze periode';

  @override
  String get moneyDifference => 'Verschil';

  @override
  String get otherCategory => 'Overig';

  @override
  String get accountGroupMoney => 'Mijn geld';

  @override
  String get accountGroupSecurity => 'Beveiliging en instellingen';

  @override
  String get freePlanShort => 'Gratis';

  @override
  String get yesterdayShort => 'Gisteren';

  @override
  String get todayShort => 'Vandaag';

  @override
  String get themeDark => 'Donker';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get forgotPassword => 'Wachtwoord vergeten?';

  @override
  String get forgotPasswordTitle => 'Wachtwoord vergeten';

  @override
  String get forgotPasswordIntro =>
      'Vul het e-mailadres in waarmee je je hebt geregistreerd. We sturen je een link om een nieuw wachtwoord in te stellen.';

  @override
  String get sendResetLink => 'Link versturen';

  @override
  String get backToLogin => 'Terug naar inloggen';

  @override
  String get resendResetLink => 'Niets ontvangen? Opnieuw versturen';

  @override
  String get resetLinkSentTitle => 'Check je inbox';

  @override
  String resetLinkSentMessage(String email) {
    return 'Als $email geregistreerd is, komt er binnen enkele minuten een herstellink. Kijk ook in je spammap.';
  }

  @override
  String get deleteAccount => 'Account verwijderen';

  @override
  String get deleteForever => 'Definitief verwijderen';

  @override
  String get deleteAccountWarningTitle =>
      'Dit kan niet ongedaan worden gemaakt';

  @override
  String get deleteAccountWarning =>
      'Al je portemonnees, transacties, budgetten, doelen, herinneringen en je huidige abonnement worden van de server en van dit apparaat verwijderd. Exporteer eerst een CSV als je een kopie wilt bewaren.';

  @override
  String get deleteAccountPasswordHint =>
      'Vul je wachtwoord in om te bevestigen';

  @override
  String get deleteAccountGoogleHint =>
      'Geregistreerd met Google en geen wachtwoord?';

  @override
  String get confirmWithGoogle => 'Bevestigen met Google';

  @override
  String get deleteAccountConfirmTitle => 'Dit account verwijderen?';

  @override
  String get deleteAccountConfirmMessage =>
      'Alle gegevens worden direct verwijderd en kunnen niet worden hersteld.';

  @override
  String get newCategory => 'Nieuwe categorie';

  @override
  String get parentCategoryLabel => 'Hoofdcategorie';

  @override
  String get noParentCategory => 'Geen';

  @override
  String get futureTransactionHint =>
      'Gepland: het saldo verandert pas op deze datum.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Inclusief uitgaven in subcategorieën: $names';
  }

  @override
  String get addCategory => 'Categorie toevoegen';

  @override
  String get editCategory => 'Categorie bewerken';

  @override
  String get categoryNameHint => 'Naam van categorie';

  @override
  String get categoryGroupLabel => 'Groep';

  @override
  String get chooseCategoryGroup => 'Kies een groep';

  @override
  String get chooseIcon => 'Kies een pictogram';

  @override
  String get iconGroupFamily => 'Gezin';

  @override
  String get iconGroupMoney => 'Geld';

  @override
  String get iconLabel => 'Pictogram';

  @override
  String get myCategoriesSection => 'Van jou';

  @override
  String get systemCategoriesSection => 'Standaard';

  @override
  String get noCustomCategories =>
      'Je hebt nog geen categorieën gemaakt. Tik om er een toe te voegen.';

  @override
  String get categoryHidden => 'Verborgen';

  @override
  String get hideCategory => 'Verbergen';

  @override
  String get showCategory => 'Weer tonen';

  @override
  String deleteCategoryTitle(String name) {
    return 'Categorie $name verwijderen?';
  }

  @override
  String get deleteCategoryMessage =>
      'Je transacties en budgetten veranderen niet. Een categorie die in gebruik is, kun je alleen verbergen, niet verwijderen.';

  @override
  String get accountGroupInfo => 'Informatie';

  @override
  String get contactUs => 'Contact';

  @override
  String get registerAgreement =>
      'Door een account aan te maken ga je akkoord met de [Gebruiksvoorwaarden] en het [Privacybeleid].';

  @override
  String get termsOfUse => 'Gebruiksvoorwaarden';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get openSourceLicenses => 'Opensourcelicenties';

  @override
  String get aboutDescription =>
      'Houd je uitgaven, portemonnees, budgetten en spaardoelen bij.';

  @override
  String get faqCurrencyQ =>
      'Waarom telt mijn USD-portemonnee niet mee in het totaal?';

  @override
  String get faqCurrencyA =>
      'Elke valuta wordt apart geteld en nooit omgerekend. Koersen veranderen elke dag, dus één gezamenlijk totaal zou geen echt saldo zijn.';

  @override
  String get faqFutureQ => 'Tellen toekomstige transacties mee in mijn budget?';

  @override
  String get faqFutureA =>
      'Nog niet. Een transactie die je vooraf vastlegt, telt pas als uitgegeven wanneer de datum is bereikt.';

  @override
  String get faqAllowanceQ => 'Hoe wordt “Vandaag nog te besteden” berekend?';

  @override
  String get faqAllowanceA =>
      'Het is wat er over is van je maandbudget, gedeeld door de resterende dagen, vandaag meegerekend. Zonder maandbudget wordt de kaart verborgen.';

  @override
  String get faqOfflineQ => 'Kan ik de app offline gebruiken?';

  @override
  String get faqOfflineA =>
      'Ja, voor portemonnees, transacties en budgetten: die worden verstuurd zodra je weer online bent. Categorieën, herinneringen en terugkerende transacties hebben een verbinding nodig.';

  @override
  String get faqCategoryQ => 'Waarom kan ik een categorie niet verwijderen?';

  @override
  String get faqCategoryA =>
      'Een categorie die wordt gebruikt in een transactie, budget of terugkerende transactie kun je alleen verbergen. Je ziet de categorie niet meer bij het kiezen, maar je geschiedenis blijft intact.';

  @override
  String get faqDeviceQ =>
      'Raak ik mijn gegevens kwijt als ik van telefoon wissel?';

  @override
  String get faqDeviceA =>
      'Nee. Log in met hetzelfde account en alles wordt automatisch gedownload. Open de app eerst online op je oude telefoon, zodat alles wat je offline hebt vastgelegd wordt verstuurd.';

  @override
  String get comingSoon => 'Binnenkort';

  @override
  String get plansComingSoonMessage =>
      'Aan deze abonnementen wordt nog gewerkt en je kunt ze nog niet kopen. In de gratis versie blijft alles gewoon werken.';

  @override
  String get transactionTypeLabel => 'Type transactie';

  @override
  String get categoryTypeLabel => 'Type categorie';

  @override
  String get clearFilter => 'Filter wissen';

  @override
  String get shareWallet => 'Portemonnee delen';

  @override
  String get inviteByEmail => 'Uitnodigen via e-mail';

  @override
  String get shareWalletExplanation =>
      'Mensen die je uitnodigt, moeten accepteren voordat ze de portemonnee zien. Ze zien alle transacties erin en de namen van categorieën die je hebt gemaakt. Alleen jij kunt de portemonnee bewerken of verwijderen en anderen uitnodigen.';

  @override
  String get shareWaiting => 'Wacht op acceptatie';

  @override
  String get permissionView => 'Alleen bekijken';

  @override
  String get permissionWrite => 'Mag transacties toevoegen';

  @override
  String get permissionViewDescription =>
      'Kan saldo en transacties zien, maar niets wijzigen.';

  @override
  String get permissionWriteDescription =>
      'Kan transacties toevoegen en eigen transacties bewerken of verwijderen.';

  @override
  String get removeMember => 'Uit portemonnee verwijderen';

  @override
  String get cancelInvitation => 'Uitnodiging intrekken';

  @override
  String get shareEmptyTitle => 'Deze portemonnee is nog niet gedeeld';

  @override
  String get shareEmptyHint =>
      'Nodig iemand uit via e-mail om deze portemonnee samen bij te houden.';

  @override
  String get inviteEmailHint => 'E-mail van de persoon die je uitnodigt';

  @override
  String get inviteExplanation =>
      'Diegene krijgt een e-mail en ziet de uitnodiging in de app na inloggen met precies dit e-mailadres. Zonder account verschijnt de uitnodiging na registratie met dit e-mailadres.';

  @override
  String get sendInvitation => 'Uitnodiging versturen';

  @override
  String get walletInvitations => 'Uitnodigingen voor portemonnees';

  @override
  String get noInvitationsTitle => 'Geen uitnodigingen';

  @override
  String get noInvitationsHint =>
      'Als iemand je uitnodigt om een portemonnee te delen, zie je dat hier.';

  @override
  String get declineInvitation => 'Weigeren';

  @override
  String get acceptInvitation => 'Accepteren';

  @override
  String get sharedWithMe => 'Met jou gedeeld';

  @override
  String get walletOwnerLabel => 'Eigenaar';

  @override
  String get yourPermissionLabel => 'Jouw rechten';

  @override
  String get leaveWallet => 'Deze portemonnee verlaten';

  @override
  String get readOnlyTransactionNote =>
      'Je kunt deze transactie alleen bekijken.';

  @override
  String changePermissionTo(String permission) {
    return 'Wijzigen in $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name ziet deze portemonnee dan niet meer. De toegevoegde transacties blijven bewaard.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'De uitnodiging aan $email werkt dan niet meer.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Uitgenodigd door $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count in afwachting';
  }

  @override
  String get walletEventsShared =>
      'Mensen die een portemonnee delen, zien ook de gebeurtenissen die bij die portemonnee horen.';

  @override
  String walletOfOwner(String name) {
    return 'Van $name';
  }

  @override
  String recordedBy(String name) {
    return 'door $name';
  }

  @override
  String get recordedByMe => 'Door jou toegevoegd';

  @override
  String get recorder => 'Toegevoegd door';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Je ziet $wallet dan niet meer. Transacties die je hebt toegevoegd, blijven in de portemonnee van $owner.';
  }

  @override
  String get verifyEmail => 'E-mail verifiëren';

  @override
  String get emailNotVerified => 'Niet geverifieerd';

  @override
  String get wrongEmailGoBack =>
      'Verkeerd e-mailadres? Ga terug en pas het aan';

  @override
  String get verifyEmailReason =>
      'Uitnodigingen voor portemonnees gaan via e-mail, dus de app moet weten dat dit adres van jou is.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifieer je e-mail om uitnodigingen te zien';

  @override
  String verificationCodeSent(String email) {
    return 'We hebben een 6-cijferige code gestuurd naar $email. De code is 15 minuten geldig. Kijk ook in je spammap.';
  }

  @override
  String get resendCode => 'Code opnieuw versturen';

  @override
  String resendCodeIn(int seconds) {
    return 'Code opnieuw versturen over $seconds s';
  }

  @override
  String get confirmCode => 'Verifiëren';

  @override
  String get appLock => 'App-vergrendeling';

  @override
  String get appLockWithPin => 'Vergrendelen met pincode';

  @override
  String get appLockOn => 'Aan';

  @override
  String get appLockOff => 'Uit';

  @override
  String get appLockExplain =>
      'De app wordt vergrendeld als je hem opnieuw opent of 30 seconden of langer verlaat. Als je uitlogt, gaat de vergrendeling uit.';

  @override
  String get unlockWithBiometrics => 'Ontgrendelen met vingerafdruk of gezicht';

  @override
  String get biometricReason => 'Bevestig dat jij het bent om de app te openen';

  @override
  String get changePin => 'Pincode wijzigen';

  @override
  String get createPin => 'Pincode maken';

  @override
  String get createPinHint => 'Kies cijfers die alleen jij kent';

  @override
  String get repeatPin => 'Herhaal de pincode';

  @override
  String get repeatPinHint => 'Vul dezelfde cijfers nog een keer in';

  @override
  String get useFourDigitPin => 'Pincode van 4 cijfers gebruiken';

  @override
  String get useSixDigitPin => 'Pincode van 6 cijfers gebruiken';

  @override
  String get enterPin => 'Vul je pincode in';

  @override
  String get enterCurrentPin => 'Vul je huidige pincode in';

  @override
  String get wrongPin => 'Verkeerde pincode';

  @override
  String get pinMismatch => 'De pincodes komen niet overeen. Begin opnieuw.';

  @override
  String get pinTooEasy =>
      'Deze pincode is te makkelijk te raden. Kies een andere.';

  @override
  String get pinErase => 'Eén cijfer wissen';

  @override
  String get forgotPin => 'Pincode vergeten';

  @override
  String get forgotPinExplain =>
      'Je wordt uitgelogd. Log opnieuw in en stel een nieuwe pincode in. De gegevens op dit apparaat blijven bewaard.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconden',
      one: '$seconds seconde',
    );
    return 'Te veel verkeerde pogingen. Probeer het over $_temp0 opnieuw.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count van $total cijfers ingevuld';
  }

  @override
  String get debtBook => 'Schuldenboek';

  @override
  String get addDebt => 'Schuld toevoegen';

  @override
  String get debtOwedToMe => 'Ik krijg nog';

  @override
  String get debtIOwe => 'Ik moet betalen';

  @override
  String get debtSettled => 'Afgelost';

  @override
  String get debtTheyOweMe => 'Moet mij nog';

  @override
  String get debtIOweThem => 'Ik moet nog';

  @override
  String get debtCollect => 'Ontvangst vastleggen';

  @override
  String get debtRepay => 'Terugbetaling vastleggen';

  @override
  String get debtSetReminder => 'Herinnering instellen';

  @override
  String get debtPerson => 'Lener/uitlener';

  @override
  String get debtPersonHint => 'Vul een naam in';

  @override
  String debtSamePerson(String name) {
    return 'Gebruik de naam die al in je schuldenboek staat: $name';
  }

  @override
  String get debtRename => 'Naam wijzigen of samenvoegen';

  @override
  String debtMergeWith(String target) {
    return 'Samenvoegen met $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Naam $source wijzigen in $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Alle leningen en terugbetalingen van $source krijgen de nieuwe naam.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Alle leningen en terugbetalingen van $source gaan naar $target. Voeg alleen samen als het dezelfde persoon is, want dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get debtDueDate => 'Vervaldatum';

  @override
  String get debtNoDueDate => 'Geen vervaldatum';

  @override
  String get debtClearDueDate => 'Vervaldatum wissen';

  @override
  String get debtDueToday => 'Vervalt vandaag';

  @override
  String get debtUnnamed => 'Geen naam';

  @override
  String get debtUnnamedHint =>
      'Voeg een naam toe om dit in het schuldenboek op te nemen';

  @override
  String get debtNotCountedYet => 'komt nog, telt nog niet mee';

  @override
  String get debtPersonEmpty => 'Hier staat niets meer open.';

  @override
  String get debtBookEmpty =>
      'Nog geen schulden. Leg geleend of uitgeleend geld vast met een naam en de app houdt bij wat er nog openstaat.';

  @override
  String get debtBookExplain =>
      'De saldo\'s komen uit schuldtransacties met een naam. Wordt er iets terugbetaald, leg dan een ontvangst of terugbetaling vast met dezelfde naam. Leg rente apart vast als inkomsten of uitgaven.';

  @override
  String debtDueOn(String date) {
    return 'Vervalt $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen te laat',
      one: '$days dag te laat',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schulden zonder naam',
      one: '$count schuld zonder naam',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Ontvangen van $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Terugbetalen aan $name: $amount';
  }

  @override
  String get quickEntry => 'Snelle invoer';

  @override
  String get quickEntryHint => 'bijv. koffie 3,50';

  @override
  String get quickEntryExamples =>
      'Typ een regel met een bedrag en de app kiest de categorie:\n• lunch 12 gisteren\n• tanken 60 op maandag\n• 20 aan Anna geleend';

  @override
  String get quickEntryNoAmount => 'Nog geen bedrag';

  @override
  String get quickEntryEditMore => 'Meer bewerken';

  @override
  String get quickEntryDate => 'Datum';

  @override
  String get importFile => 'Importeren uit CSV/Excel';

  @override
  String get importIntro =>
      'Haal transacties op uit een andere app of een spreadsheet.';

  @override
  String get importHelp =>
      'Een .xlsx- of .csv-bestand met een datumkolom en een bedragkolom. Kolommen voor categorie, portemonnee en notitie worden ook gebruikt als ze er zijn.\n\nJe controleert alles vóór het importeren en kunt het direct daarna ongedaan maken.';

  @override
  String get importChooseFile => 'Kies bestand';

  @override
  String get importOtherFile => 'Ander bestand kiezen';

  @override
  String get importNeedWallet =>
      'Maak minstens één portemonnee voordat je importeert.';

  @override
  String get importColumns => 'Kolommen in het bestand';

  @override
  String get importColumnsMissing =>
      'Geef aan in welke kolommen de datum en het bedrag staan.';

  @override
  String get importColumnNone => 'Geen';

  @override
  String get importFieldDate => 'Datum';

  @override
  String get importFieldAmount => 'Bedrag';

  @override
  String get importFieldMoneyIn => 'Geld erin';

  @override
  String get importFieldMoneyOut => 'Geld eruit';

  @override
  String get importFieldType => 'Type (inkomsten/uitgaven)';

  @override
  String get importFieldCategory => 'Categorie';

  @override
  String get importFieldWallet => 'Portemonnee';

  @override
  String get importFieldCurrency => 'Valuta';

  @override
  String get importFieldNote => 'Notitie';

  @override
  String get importFieldPerson => 'Lener/uitlener';

  @override
  String get importFieldDueDate => 'Vervaldatum';

  @override
  String get importWallets => 'Importeren in portemonnee';

  @override
  String get importWalletUnnamed => 'Alle transacties';

  @override
  String get importCategories => 'Categorieën die nog niet in de app staan';

  @override
  String get importCategoryUnnamed => 'Geen categorie opgegeven';

  @override
  String get importSimilarNames => 'Vergelijkbare namen';

  @override
  String get importSimilarNamesHelp =>
      'Zet aan als het dezelfde persoon is, zodat het schuldenboek er geen twee van maakt.';

  @override
  String importRecordAs(String name, String target) {
    return '$name noteren als $target';
  }

  @override
  String get importKeepBalance => 'Saldo\'s van portemonnees behouden';

  @override
  String get importKeepBalanceHelp =>
      'Zet aan als de saldo\'s al kloppen: de app voegt vóór de eerste transactie één aanpassing toe. Zet uit voor een nieuwe, lege portemonnee.';

  @override
  String get importBalanceAfter => 'Saldo na importeren';

  @override
  String get importSample => 'Voorbeeld';

  @override
  String get importNothing => 'Geen nieuwe transacties om te importeren.';

  @override
  String get importTransfersNote =>
      'Overboekingen worden opgeslagen als saldoaanpassingen, niet als inkomsten of uitgaven.';

  @override
  String get importUndo => 'Ongedaan maken';

  @override
  String get importUndone =>
      'Ongedaan gemaakt. Nieuwe categorieën blijven bewaard.';

  @override
  String get importFinish => 'Klaar';

  @override
  String get importNoGroup =>
      'De categoriegroepen zijn nog niet geladen. Maak verbinding met internet en probeer het opnieuw.';

  @override
  String importCategoryNew(String name) {
    return '“$name” maken';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties',
      one: '$count transactie',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rijen konden',
      one: '$count rij kon',
    );
    return '$_temp0 niet worden geïmporteerd';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Rij $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties',
      one: '$count transactie',
    );
    return '$_temp0 overgeslagen, want die stonden al in je administratie.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties',
      one: '$count transactie',
    );
    return '$_temp0 importeren';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties',
      one: '$count transactie',
    );
    return '$_temp0 geïmporteerd';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties',
      one: '$count transactie',
    );
    return '$_temp0, $from t/m $to';
  }

  @override
  String get events => 'Gebeurtenissen';

  @override
  String get eventAdd => 'Gebeurtenis toevoegen';

  @override
  String get eventNew => 'Nieuwe gebeurtenis';

  @override
  String get eventEdit => 'Gebeurtenis bewerken';

  @override
  String get eventEmpty => 'Nog geen gebeurtenissen';

  @override
  String get eventExplanation =>
      'Bundel de inkomsten en uitgaven van één gelegenheid, zoals een reis of bruiloft, en zie wat het heeft gekost.';

  @override
  String get eventRunning => 'Lopend';

  @override
  String get eventFinished => 'Afgelopen';

  @override
  String get eventLoadFailed => 'Gebeurtenissen kunnen niet worden geladen';

  @override
  String get eventName => 'Naam van gebeurtenis';

  @override
  String get eventNameHint => 'Bijvoorbeeld: Reis naar Da Nang';

  @override
  String get eventStart => 'Startdatum';

  @override
  String get eventEnd => 'Einddatum';

  @override
  String get eventNoEnd => 'Niet ingesteld';

  @override
  String get eventWallet => 'Portemonnee';

  @override
  String get eventAllWallets => 'Al mijn portemonnees';

  @override
  String get eventEndBeforeStart =>
      'De einddatum mag niet vóór de startdatum liggen.';

  @override
  String eventFromDate(String date) {
    return 'Van $date';
  }

  @override
  String get eventSpent => 'Uitgegeven';

  @override
  String get eventReceived => 'Ontvangen';

  @override
  String get eventNothingYet => 'Geen transacties';

  @override
  String get eventNoTransactions =>
      'Nog geen transacties. Kies deze gebeurtenis onder “Meer details” als je een transactie toevoegt, of zet de reismodus aan om dat automatisch te laten doen.';

  @override
  String get eventNone => 'Geen gebeurtenis';

  @override
  String get eventChoose => 'Kies gebeurtenis';

  @override
  String get eventDeleteTitle => 'Gebeurtenis verwijderen';

  @override
  String eventDeleteMessage(String name) {
    return '“$name” verwijderen? De transacties blijven in je administratie.';
  }

  @override
  String get travelMode => 'Reismodus';

  @override
  String get travelModeHelp =>
      'Nieuwe transacties komen automatisch bij deze gebeurtenis. De modus gaat uit als de gebeurtenis eindigt.';

  @override
  String get travelModeOn => 'Aan';

  @override
  String get moreDetails => 'Meer details';

  @override
  String get excludeFromReport => 'Uitsluiten van rapport';

  @override
  String get excludeFromReportHelp =>
      'Verandert nog steeds het saldo van de portemonnee, maar telt niet mee in inkomsten, uitgaven, budgetten of rapporten.';

  @override
  String get excludedIncomeRow => 'Inkomsten uitgesloten van rapport';

  @override
  String get excludedExpenseRow => 'Uitgaven uitgesloten van rapport';

  @override
  String get transferFee => 'Overboekingskosten';

  @override
  String get transferFeeAdd => 'Kosten toevoegen';

  @override
  String get transferFeeHelp =>
      'De kosten worden als aparte uitgave vastgelegd in de portemonnee waaruit je overboekt.';

  @override
  String get transferFeeCategory => 'Categorie voor kosten';

  @override
  String get transferFeeNote => 'Overboekingskosten';

  @override
  String suggestedCategory(String name) {
    return 'Suggestie: $name';
  }

  @override
  String get walletTypeCredit => 'Creditcard';

  @override
  String get walletTypeCreditSubtitle =>
      'Houd de limiet, je schuld en de vervaldatum bij';

  @override
  String get creditLimit => 'Kredietlimiet';

  @override
  String get creditOwed => 'Openstaand bedrag';

  @override
  String get creditOwedAtStart => 'Openstaand bedrag bij start';

  @override
  String get creditOwedHelp =>
      'Vul het saldo van je laatste afschrift in. Elke uitgave met de kaart verhoogt het openstaande bedrag; geld naar de kaart overboeken lost het af.';

  @override
  String get creditAvailable => 'Beschikbaar krediet';

  @override
  String get statementDay => 'Afschriftdag';

  @override
  String get paymentDueDay => 'Betaaldag';

  @override
  String dayOfEveryMonth(int day) {
    return 'Dag $day van elke maand';
  }

  @override
  String get dayOfMonthNote =>
      'In maanden zonder deze dag geldt de laatste dag van de maand.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'over $days dagen',
      one: 'morgen',
      zero: 'vandaag',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vervalt over $days dagen',
      one: 'vervalt morgen',
      zero: 'vervalt vandaag',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Je moet nog $amount';
  }

  @override
  String get nextDueDate => 'Volgende vervaldatum';

  @override
  String get payCredit => 'Kaart aflossen';

  @override
  String get archived => 'Gearchiveerd';

  @override
  String get archiveWallet => 'Portemonnee archiveren';

  @override
  String get unarchiveWallet => 'Deze portemonnee weer gebruiken';

  @override
  String archiveWalletTitle(String name) {
    return 'Portemonnee $name archiveren?';
  }

  @override
  String get archiveWalletMessage =>
      'De portemonnee verdwijnt uit de keuzelijsten en telt niet meer mee in je totaalsaldo. Eerdere transacties blijven in je administratie en rapporten.\n\nTerugkerende transacties voor deze portemonnee worden uitgezet. Als je de portemonnee weer gebruikt, moet je ze zelf weer aanzetten.';

  @override
  String get archivedWalletNote =>
      'Deze portemonnee is gearchiveerd, dus je kunt er geen transacties aan toevoegen.';

  @override
  String get walletEditHint =>
      'Sleep aan de greep links om te sorteren. Zet een schakelaar uit om de portemonnee niet mee te tellen in het totaal.';

  @override
  String get walletCategories => 'Categorieën van portemonnee';

  @override
  String get walletCategoriesAll => 'Alle categorieën in gebruik';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorieën',
      one: '$count categorie',
    );
    return '$_temp0 uitgezet';
  }

  @override
  String get walletCategoriesHelp =>
      'Categorieën die je uitzet, zie je niet meer als je een transactie aan deze portemonnee toevoegt. Eerdere transacties en rapporten veranderen niet.';

  @override
  String get turnAllOn => 'Alles aanzetten';

  @override
  String get turnAllOff => 'Alles uitzetten';

  @override
  String get categoryWallets => 'Portemonnees die deze gebruiken';

  @override
  String get categoryWalletsHelp =>
      'Zet de categorie uit voor een portemonnee en je ziet hem niet meer als je daar een transactie toevoegt. Eerdere transacties en rapporten veranderen niet.';

  @override
  String get mergeCategory => 'Samenvoegen met andere';

  @override
  String get mergeAction => 'Samenvoegen';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '$source samenvoegen met $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties gaan',
      one: '$count transactie gaat',
    );
    return '$_temp0 naar $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategorieën gaan',
      one: '$count subcategorie gaat',
    );
    return '$_temp0 naar $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgetten gaan',
      one: '$count budget gaat',
    );
    return '$_temp0 naar $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgetten worden',
      one: '$count budget wordt',
    );
    return '$_temp0 verwijderd omdat $target er al een heeft voor die periode.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'De categorie $source wordt verwijderd. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get noMergeTarget =>
      'Er is geen andere categorie van hetzelfde type om mee samen te voegen.';

  @override
  String get sortCategories => 'Sorteren';

  @override
  String get sortByName => 'Op naam';

  @override
  String get sortByFrequency => 'Meest gebruikt';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transacties',
      one: '$countString transactie',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo aan het eind van de dag';

  @override
  String get viewMode => 'Bekijken als';

  @override
  String get viewByTransaction => 'Per transactie';

  @override
  String get viewByCategory => 'Per categorie';

  @override
  String get viewCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Transactiekalender';

  @override
  String get calendarDayEmpty => 'Geen transacties op deze dag.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'De dagen tonen alleen $currency. Tik op een dag om alle transacties te zien.';
  }

  @override
  String get advancedSearch => 'Uitgebreid zoeken';

  @override
  String get searchResults => 'Zoekresultaten';

  @override
  String get searchResetFilters => 'Wissen';

  @override
  String get allCategoriesOption => 'Alle categorieën';

  @override
  String get amountFrom => 'Bedrag vanaf';

  @override
  String get amountTo => 'Bedrag tot';

  @override
  String get anyDate => 'Alle';

  @override
  String get amountRangeInvalid =>
      'Het laagste bedrag mag niet hoger zijn dan het hoogste bedrag.';

  @override
  String get searchNothingFound =>
      'Geen transacties gevonden. Probeer minder voorwaarden.';

  @override
  String get searchTotalsNote =>
      'Geld erin en geld eruit zijn zonder overboekingen, saldoaanpassingen en transacties die van rapporten zijn uitgesloten.';

  @override
  String get duplicateTitle => 'Transactie dupliceren';

  @override
  String get duplicateNotCopied =>
      'Foto\'s en vervaldatum worden niet gekopieerd.';

  @override
  String get duplicateEditFirst => 'Bewerken voor opslaan';

  @override
  String get duplicateDone => 'Transactie gedupliceerd';

  @override
  String duplicateDoneOn(String date) {
    return 'De nieuwe transactie heeft als datum $date.';
  }

  @override
  String get viewAction => 'Bekijken';

  @override
  String get previousDay => 'Vorige dag';

  @override
  String get nextDay => 'Volgende dag';

  @override
  String get photos => 'Foto\'s';

  @override
  String photosHelp(int max) {
    return 'Bonnen, facturen... maximaal $max foto\'s.';
  }

  @override
  String get addPhoto => 'Foto toevoegen';

  @override
  String get removePhoto => 'Foto verwijderen';

  @override
  String get takePhoto => 'Foto maken';

  @override
  String get chooseFromLibrary => 'Kiezen uit bibliotheek';

  @override
  String get photoOpenFailed =>
      'Camera of bibliotheek kan niet worden geopend. Controleer de toestemmingen van de app in je apparaatinstellingen.';

  @override
  String photoUnsupported(int size) {
    return 'Deze foto kan niet worden gebruikt. Kies een JPG, PNG of WebP kleiner dan $size MB.';
  }

  @override
  String get photoLoadFailed => 'Foto niet geladen';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Budget geldt voor';

  @override
  String get budgetScopeTotalHelp => 'Alle uitgaven in de periode';

  @override
  String get budgetScopeCategoriesHelp =>
      'Een of meer categorieën met één gezamenlijke limiet';

  @override
  String get remainingCategories => 'Overige categorieën';

  @override
  String get budgetScopeRemainingHelp =>
      'Uitgaven in categorieën zonder eigen budget voor dezelfde periode';

  @override
  String doneWithCount(int count) {
    return 'Klaar ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Onderdeel van $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Budget “$name” bestaat al voor $range. Bewerk het of kies andere categorieën of een andere periode.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names en nog $count';
  }

  @override
  String get finishedBudgets => 'Afgelopen budgetten';

  @override
  String get noFinishedBudgets =>
      'Nog geen afgelopen budgetten. Budgetten komen hier te staan zodra hun periode eindigt.';

  @override
  String get firstDayOfMonthLabel => 'Eerste dag van de maand';

  @override
  String get firstDayOfMonthHelp =>
      'Kies je betaaldag, zodat “Deze maand” loopt van die dag tot en met de dag ervoor in de volgende maand. Geldt voor overzicht, transacties, rapporten en nieuwe budgetten op dit apparaat. Bestaande budgetten houden hun periode.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gemiddelde van de vorige $count maanden',
      one: 'Gemiddelde van de vorige maand',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Vorige maand';

  @override
  String get byMemberTitle => 'Per lid';

  @override
  String get byMemberMe => 'Jij';

  @override
  String get bills => 'Rekeningen';

  @override
  String get billAdd => 'Rekening toevoegen';

  @override
  String get billEdit => 'Rekening bewerken';

  @override
  String get billEmpty => 'Nog geen rekeningen';

  @override
  String get billExplanation =>
      'Stroom, water, internet, schoolgeld... Je krijgt een herinnering als een rekening vervalt. Die wordt pas vastgelegd als je op Betalen tikt.';

  @override
  String get billOverdue => 'Te laat';

  @override
  String get billDueSoon => 'Vervalt binnen 7 dagen';

  @override
  String get billLater => 'Binnenkort';

  @override
  String get billFinished => 'Afgerond';

  @override
  String get billPay => 'Betalen';

  @override
  String get billSkip => 'Deze periode overslaan';

  @override
  String billSkipTitle(String date) {
    return 'De periode $date overslaan?';
  }

  @override
  String get billSkipMessage =>
      'De rekening gaat naar de volgende periode en er wordt geen uitgave vastgelegd.';

  @override
  String get billFinish => 'Rekening afronden';

  @override
  String get billResume => 'Rekening hervatten';

  @override
  String get billDeleteTitle => 'Rekening verwijderen?';

  @override
  String billDeleteMessage(String name) {
    return '“$name” verwijderen? Betalingen die al zijn vastgelegd, blijven bij je transacties.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Vervalt $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '$days dag',
    );
    return '$_temp0 te laat';
  }

  @override
  String billLastPaid(String date) {
    return 'Laatste afgeronde periode: $date';
  }

  @override
  String get billFirstDue => 'Eerste vervaldatum';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekeningen',
      one: '$count rekening',
    );
    return '$_temp0 te betalen';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, herinnert je eraan $amount ($category) te betalen uit $wallet. Je kunt het bedrag bij elke betaling aanpassen.';
  }

  @override
  String billActionFailed(String message) {
    return 'Dat is niet gelukt: $message';
  }

  @override
  String get exportFile => 'Exporteren naar CSV/Excel';

  @override
  String get exportTitle => 'Transacties exporteren';

  @override
  String get exportRange => 'Tijdsbestek';

  @override
  String get exportAllTime => 'Hele periode';

  @override
  String get exportLastMonth => 'Vorige maand';

  @override
  String get exportThisYear => 'Dit jaar';

  @override
  String get exportCustomRange => 'Aangepast';

  @override
  String get exportType => 'Type transactie';

  @override
  String get exportAllTypes => 'Alles';

  @override
  String get exportFormat => 'Indeling';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacties worden',
      one: '$count transactie wordt',
    );
    return '$_temp0 geëxporteerd.';
  }

  @override
  String get exportNothing => 'Geen transacties gevonden voor deze selectie.';

  @override
  String get exportTypeNote =>
      'Overboekingen en saldoaanpassingen zitten er alleen bij als je “Alles” kiest.';

  @override
  String get exportOfflineNote =>
      'Je bent offline, dus het bestand bevat alleen gegevens die al op dit apparaat staan.';

  @override
  String get exportAction => 'Exporteren';

  @override
  String exportFailed(String message) {
    return 'Exporteren mislukt: $message';
  }

  @override
  String get widgetAdd => 'Transactie toevoegen';

  @override
  String get agree => 'Akkoord';

  @override
  String get send => 'Versturen';

  @override
  String get skip => 'Overslaan';

  @override
  String get viewPlans => 'Abonnementen bekijken';

  @override
  String get aiUnavailable =>
      'Deze functie is niet beschikbaar. Controleer je verbinding en probeer het later opnieuw.';

  @override
  String get aiNeedsPremium =>
      'Voor bonnen scannen en de AI-assistent heb je het Premium-abonnement nodig.';

  @override
  String get aiConsentTitle => 'Gegevens naar een AI-dienst sturen';

  @override
  String get aiConsentBody =>
      'Voor deze functie stuurt de app de foto\'s van bonnen die je scant, je vragen en de bijbehorende gegevens uit je administratie (bedragen, categorieën, notities, namen van portemonnees, namen van mensen van wie je leent of aan wie je uitleent) naar de AI-dienst Claude van Anthropic in de VS.\n\nDe server van de app bewaart het gesprek niet. Anthropic kan de gegevens maximaal 30 dagen bewaren.\n\nJe kunt dit altijd uitzetten in Instellingen.';

  @override
  String get aiConsentSetting => 'Gegevens naar AI sturen';

  @override
  String get aiConsentOn => 'Toegestaan';

  @override
  String get aiConsentOff => 'Niet toegestaan';

  @override
  String get aiConsentRevoke =>
      'Bonnen scannen en de assistent werken niet meer totdat je opnieuw akkoord gaat.';

  @override
  String get turnOff => 'Uitzetten';

  @override
  String get scanReceipt => 'Bon scannen';

  @override
  String get readingReceipt => 'Bon lezen...';

  @override
  String get receiptNoAmount =>
      'Het bedrag op de bon is niet leesbaar. Vul het zelf in.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'De bon is in $currency, maar je hebt geen $currency-portemonnee. Het oorspronkelijke bedrag staat in de notitie; vul het omgerekende bedrag in.';
  }

  @override
  String get assistant => 'AI-assistent';

  @override
  String get assistantIntro =>
      'Stel in gewone taal vragen over je uitgaven. De assistent leest alleen je administratie en voegt nooit iets toe of wijzigt iets.';

  @override
  String get assistantSampleTop =>
      'Waaraan heb ik deze maand het meest uitgegeven?';

  @override
  String get assistantSampleCompare =>
      'Waar geef ik meer aan uit dan vorige maand?';

  @override
  String get assistantSampleBudget => 'Welke budgetten raken op?';

  @override
  String get assistantHint => 'Typ een vraag';

  @override
  String get assistantThinking => 'Je administratie bekijken...';

  @override
  String get assistantDisclaimer =>
      'AI kan fouten maken. Controleer belangrijke cijfers.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vragen',
      one: '$count vraag',
    );
    return 'Vandaag nog $_temp0 over.';
  }

  @override
  String get bankInbox => 'Banktransacties';

  @override
  String bankItemsWaiting(int count) {
    return '$count banktransacties om te bekijken';
  }

  @override
  String get bankInboxEmpty =>
      'Niets om te bekijken. Als je bank geld erin of eruit meldt, verschijnt het hier om te bevestigen.';

  @override
  String get bankRecord => 'Vastleggen';

  @override
  String get bankMaybeRecorded =>
      'In je administratie staat op deze dag al hetzelfde bedrag.';

  @override
  String get bankNeedsVndWallet =>
      'Je hebt een VND-portemonnee nodig die nog niet gekoppeld is.';

  @override
  String get bankReadTitle => 'Bankmeldingen lezen';

  @override
  String get bankReadSubtitle => 'Verwerkt op dit apparaat';

  @override
  String get bankReadDisclosure =>
      'De app leest meldingen van bank- en e-wallet-apps om geld erin en eruit te herkennen, ook als de app gesloten is.\n\nMeldingen blijven op dit apparaat en worden nooit naar de server gestuurd. De app bewaart geen meldingen met OTP-codes en negeert andere apps.\n\nZet deze app op het volgende scherm aan in de lijst van Android.';

  @override
  String get bankReadOffTitle => 'Stoppen met meldingen lezen';

  @override
  String get bankReadOffBody =>
      'Items uit meldingen die je nog niet hebt vastgelegd, worden verwijderd. Vastgelegde transacties blijven.';

  @override
  String get bankLinks => 'Bankkoppelingen';

  @override
  String get bankLinksSubtitle => 'Transacties ontvangen via SePay';

  @override
  String get bankLinkIntro =>
      'SePay is een dienst die saldowijzigingen bijhoudt. Je maakt daar een account en koppelt er je bank. Deze app vraagt nooit om je bankwachtwoord en ziet het ook nooit.';

  @override
  String get bankLinkAdd => 'Portemonnee koppelen';

  @override
  String get bankLinkPickWallet => 'Portemonnee voor de bankrekening';

  @override
  String get bankLinkWaiting => 'Nog geen transacties ontvangen';

  @override
  String bankLinkLast(String date) {
    return 'Laatst ontvangen: $date';
  }

  @override
  String get bankLinkNewKey => 'Nieuwe sleutel';

  @override
  String get bankLinkNewKeyConfirm =>
      'De oude sleutel werkt dan niet meer. Plak de nieuwe sleutel in SePay om transacties te blijven ontvangen.';

  @override
  String get bankLinkRemove => 'Ontkoppelen';

  @override
  String get bankLinkRemoveConfirm =>
      'Items voor deze portemonnee die je nog niet hebt vastgelegd, worden verwijderd. Vastgelegde transacties blijven.';

  @override
  String get bankLinkStep1 =>
      'Maak een account op sepay.vn en voeg je bankrekening toe.';

  @override
  String get bankLinkStep2 =>
      'Open WebHooks, voeg een webhook toe en kies zowel geld erin als geld eruit.';

  @override
  String get bankLinkStep3 =>
      'Plak het adres hieronder als de aan te roepen URL.';

  @override
  String get bankLinkStep4 =>
      'Kies authenticatie met API Key en plak de sleutel hieronder.';

  @override
  String get bankLinkUrl => 'Webhookadres';

  @override
  String get bankLinkKey => 'Sleutel';

  @override
  String get bankLinkKeyOnce =>
      'De sleutel wordt maar één keer getoond. Iedereen die hem heeft, kan valse items naar je controlelijst sturen, dus houd hem geheim.';

  @override
  String get bankNeedsWallet =>
      'Je hebt een VND-portemonnee nodig om dit vast te leggen.';

  @override
  String get errorUnexpected => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get errorTimeout =>
      'De server deed er te lang over om te antwoorden. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get errorOffline =>
      'De server is niet bereikbaar. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get errorCancelled => 'Het verzoek is geannuleerd.';

  @override
  String get errorInsecure => 'De verbinding met de server is niet veilig.';

  @override
  String get errorDeviceLimit =>
      'Je hebt de apparaatlimiet van je abonnement bereikt.';

  @override
  String get errorBadRequest => 'Sommige gegevens zijn niet geldig.';

  @override
  String get errorSessionExpired => 'Je sessie is verlopen. Log opnieuw in.';

  @override
  String get errorForbidden => 'Je hebt hier geen rechten voor.';

  @override
  String get errorNotFound => 'Niets gevonden.';

  @override
  String get errorConflict => 'Dit bestaat al.';

  @override
  String get errorServer =>
      'De server heeft een probleem. Probeer het later opnieuw.';

  @override
  String get typeDebt => 'Lening';

  @override
  String get typeTransferOut => 'Overboeking uit';

  @override
  String get typeTransferIn => 'Overboeking in';

  @override
  String get transferInTitle => 'Overboeking ontvangen';

  @override
  String transferTo(String wallet) {
    return 'Naar $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Van $wallet';
  }

  @override
  String get periodFuture => 'Binnenkort';

  @override
  String get periodThisQuarter => 'Dit kwartaal';

  @override
  String get periodLastQuarter => 'Vorig kwartaal';

  @override
  String get periodLastYear => 'Vorig jaar';

  @override
  String get modeDay => 'Per dag';

  @override
  String get modeWeek => 'Per week';

  @override
  String get modeMonth => 'Per maand';

  @override
  String get modeQuarter => 'Per kwartaal';

  @override
  String get modeYear => 'Per jaar';

  @override
  String get modeCustom => 'Aangepaste periode';

  @override
  String get periodAll => 'Hele periode';

  @override
  String get freqDaily => 'Dagelijks';

  @override
  String get freqWeekly => 'Wekelijks';

  @override
  String get freqBiweekly => 'Elke twee weken';

  @override
  String get freqMonthly => 'Maandelijks';

  @override
  String get freqQuarterly => 'Elk kwartaal';

  @override
  String get freqYearly => 'Jaarlijks';

  @override
  String get reminderTypeGoal => 'Doel';

  @override
  String get unknownDevice => 'Naamloos apparaat';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '$count dag geleden',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden geleden',
      one: '$count maand geleden',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Bankrekening';

  @override
  String get walletTypeSavingsLabel => 'Spaargeld';

  @override
  String get allWalletsScope => 'Alle portemonnees';

  @override
  String get transactionsLoadFailed => 'Transacties kunnen niet worden geladen';

  @override
  String get notificationChannel => 'Meldingen';

  @override
  String get notificationsTitle => 'Meldingen';

  @override
  String get noNotificationsYet => 'Nog geen meldingen';

  @override
  String get notificationsExplanation =>
      'Herinneringen, rekeningen, budgetten en wijzigingen in gedeelde portemonnees verschijnen hier.';

  @override
  String get couldNotLoadNotifications =>
      'Meldingen kunnen niet worden geladen';

  @override
  String get unreadLabel => 'Ongelezen';

  @override
  String get csvType => 'Type';

  @override
  String get csvCurrency => 'Valuta';

  @override
  String get importBadDate => 'Datum is niet leesbaar';

  @override
  String get importBadAmount => 'Bedrag is niet leesbaar';

  @override
  String get importZeroAmount => 'Het bedrag is 0';

  @override
  String get importAmountTooLarge => 'Het bedrag is te groot';

  @override
  String get importEmptyFile => 'Het bestand is leeg.';

  @override
  String get importFileTooLarge =>
      'Het bestand is te groot (maximaal 10 MB). Splits het in kleinere bestanden.';

  @override
  String get importNoData => 'Het bestand bevat geen gegevens.';

  @override
  String get importBadEncoding =>
      'De tekst in dit bestand is niet leesbaar. Sla het opnieuw op als .xlsx of “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'Oude Excel-bestanden (.xls) en bestanden met een wachtwoord kunnen niet worden gelezen. Open het bestand in Excel en sla het op als .xlsx of .csv.';

  @override
  String get importBadExcel =>
      'Dit Excel-bestand is niet leesbaar. Open het in Excel en sla het opnieuw op.';

  @override
  String get importExcelTooLarge =>
      'Het Excel-bestand is te groot. Splits het in kleinere bestanden.';

  @override
  String get importExcelNoData => 'Het Excel-bestand bevat geen gegevens.';

  @override
  String importColumn(int number) {
    return 'Kolom $number';
  }

  @override
  String get uncategorized => 'Zonder categorie';

  @override
  String get importBalanceNote => 'Saldocorrectie voor geïmporteerd bestand';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from kan niet worden geïmporteerd in een $to-portemonnee';
  }

  @override
  String get categoryInUse =>
      'Deze categorie is in gebruik en kan dus niet worden verwijderd. Je kunt hem wel verbergen.';

  @override
  String get categoryPendingSync =>
      'Sommige transacties in deze categorie zijn nog niet geüpload. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get googleNotConfigured =>
      'Inloggen met Google is niet ingesteld op het web.';

  @override
  String get googleNoToken =>
      'Google heeft je identiteit niet bevestigd. Probeer het opnieuw.';

  @override
  String get reminderNotFound => 'Herinnering niet gevonden.';

  @override
  String get recurringNeedsWallet =>
      'Kies een portemonnee voor de terugkerende transactie.';

  @override
  String get recurringNotFound => 'Terugkerende transactie niet gevonden.';

  @override
  String get walletNotFound => 'Deze portemonnee staat niet op dit apparaat.';

  @override
  String get budgetNotFound => 'Dit budget staat niet op dit apparaat.';

  @override
  String get perkWallets => 'Portemonnees';

  @override
  String get perkDevices => 'Apparaten';

  @override
  String get perkCategories => 'Je eigen uitgavencategorieën maken';

  @override
  String get perkAi => 'Bonnen scannen en AI-assistent';

  @override
  String get upgradeToPremium => 'Upgraden naar Premium';

  @override
  String get premiumPlan => 'Premium-abonnement';

  @override
  String get purchaseFailed =>
      'De aankoop kon niet worden voltooid. Als er niets is afgeschreven, probeer het dan opnieuw.';

  @override
  String get purchasePending =>
      'Google Play wacht op je betaling. Je abonnement wordt actief zodra die is gelukt.';

  @override
  String get purchaseNotConfirmed =>
      'De server is niet bereikbaar. Als je al hebt betaald, wordt je abonnement actief zodra je weer online bent.';

  @override
  String get noPurchaseToRestore =>
      'Er is geen gekocht abonnement gevonden voor dit Google-account.';

  @override
  String get subscribePlan => 'Abonneren';

  @override
  String pricePerMonth(String price) {
    return '$price per maand';
  }

  @override
  String pricePerYear(String price) {
    return '$price per jaar';
  }

  @override
  String get planAutoRenews =>
      'Je abonnement wordt automatisch verlengd via Google Play totdat je opzegt. Je kunt op elk moment opzeggen in Google Play.';

  @override
  String get restorePurchase => 'Aankoop herstellen';

  @override
  String get manageInGooglePlay => 'Abonnement beheren in Google Play';

  @override
  String get changePlan => 'Abonnement wijzigen';

  @override
  String get changePlanNote =>
      'Google Play brengt het nieuwe abonnement meteen in rekening en telt de resterende tijd van je huidige abonnement erbij op. Je huidige abonnement wordt niet meer verlengd.';

  @override
  String get planOnOtherGoogleAccount =>
      'Je huidige abonnement staat niet op dit Google-account. Schakel over naar het Google-account waarmee je het hebt gekocht en probeer het opnieuw.';

  @override
  String get deleteAccountKeepsPlan =>
      'Als je je account verwijdert, wordt je abonnement in Google Play niet opgezegd. Zeg het daar eerst op, zodat er niets meer wordt afgeschreven.';
}
