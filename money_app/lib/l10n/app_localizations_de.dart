// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Willkommen zurück';

  @override
  String get loginCreateAccount => 'Neues Konto erstellen';

  @override
  String get loginSubtitleLogin =>
      'Melde dich an, um deine Finanzen zu verwalten';

  @override
  String get loginSubtitleRegister => 'Registriere dich, um loszulegen';

  @override
  String get fullName => 'Vollständiger Name';

  @override
  String get pleaseEnterFullName => 'Bitte gib deinen vollständigen Namen ein';

  @override
  String get email => 'E-Mail';

  @override
  String get pleaseEnterEmail => 'Bitte gib deine E-Mail-Adresse ein';

  @override
  String get pleaseEnterValidEmail =>
      'Bitte gib eine gültige E-Mail-Adresse ein';

  @override
  String get password => 'Passwort';

  @override
  String get pleaseEnterPassword => 'Bitte gib dein Passwort ein';

  @override
  String get passwordTooShort =>
      'Das Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get login => 'Anmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get or => 'Oder';

  @override
  String get continueWithGoogle => 'Weiter mit Google';

  @override
  String get noAccountYetRegister => 'Noch kein Konto? Registrieren';

  @override
  String get alreadyHaveAccountLogin => 'Schon ein Konto? Anmelden';

  @override
  String get language => 'Sprache';

  @override
  String get chooseLanguage => 'Sprache wählen';

  @override
  String get chooseWallet => 'Wallet wählen';

  @override
  String get noWalletsYetCreateOne =>
      'Noch keine Wallets. Erstelle zuerst eine!';

  @override
  String get note => 'Notiz';

  @override
  String get enterNote => 'Notiz eingeben';

  @override
  String get chooseCategory => 'Kategorie wählen';

  @override
  String get tabExpense => 'Ausgaben';

  @override
  String get tabIncome => 'Einnahmen';

  @override
  String get tabDebt => 'Schulden';

  @override
  String get otherGroup => 'Sonstiges';

  @override
  String get noCategoriesForThisType => 'Noch keine Kategorien für diesen Typ';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Keine Kategorien passen zu „$keyword“';
  }

  @override
  String get search => 'Suchen';

  @override
  String get account => 'Konto';

  @override
  String get reload => 'Neu laden';

  @override
  String get manageAccount => 'Konto verwalten';

  @override
  String get savingsGoals => 'Sparziele';

  @override
  String get reminders => 'Erinnerungen';

  @override
  String get loggedInDevices => 'Angemeldete Geräte';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get theme => 'Design';

  @override
  String get themeLight => 'Hell';

  @override
  String get support => 'Hilfe';

  @override
  String get aboutUs => 'Über die App';

  @override
  String get logout => 'Abmelden';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get defaultUserName => 'Nutzer';

  @override
  String get freeAccountUpgrade => 'Kostenloses Konto';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · bis $until';
  }

  @override
  String get myWallets => 'Meine Wallets';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wallets',
      one: '$count Wallet',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Kontoinformationen';

  @override
  String fullNameValue(String name) {
    return 'Vollständiger Name: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-Mail: $email';
  }

  @override
  String get close => 'Schließen';

  @override
  String get currentPassword => 'Aktuelles Passwort';

  @override
  String get newPasswordMinLength => 'Neues Passwort (mindestens 6 Zeichen)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Nach der Änderung kannst du andere angemeldete Geräte abmelden.';

  @override
  String get logoutAllDevicesTitle => 'Andere Geräte abmelden?';

  @override
  String get logoutAllDevicesQuestion =>
      'Möchtest du alle anderen Geräte abmelden, die gerade angemeldet sind?';

  @override
  String get keepAllDevicesLoggedIn => 'Nein, angemeldet lassen';

  @override
  String get logoutAllDevicesConfirm => 'Alle abmelden';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get change => 'Ändern';

  @override
  String get logoutConfirmMessage => 'Auf diesem Gerät abmelden?';

  @override
  String get registerTitle => 'Registrieren';

  @override
  String get confirmPassword => 'Passwort bestätigen';

  @override
  String get pleaseConfirmPassword => 'Bitte bestätige dein Passwort';

  @override
  String get passwordsDoNotMatch => 'Die Passwörter stimmen nicht überein';

  @override
  String get navOverview => 'Übersicht';

  @override
  String get navTransactions => 'Buchungen';

  @override
  String get navBudget => 'Budget';

  @override
  String get navTransactionSingular => 'Buchung';

  @override
  String get transfer => 'Umbuchung';

  @override
  String get recurringShort => 'Wiederkehrend';

  @override
  String get addNew => 'Neu hinzufügen';

  @override
  String get couldNotLoadOverview => 'Übersicht konnte nicht geladen werden';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get totalBalance => 'Gesamtsaldo';

  @override
  String totalBalanceExcluding(int count) {
    return 'Gesamtsaldo (ohne $count ausgeblendete Wallets)';
  }

  @override
  String get totalBalanceHelpText =>
      'Das ist der Gesamtsaldo aller deiner Wallets.';

  @override
  String viewAllCount(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get noWalletsYet => 'Noch keine Wallets';

  @override
  String get notEnoughDataThisMonth =>
      'Noch nicht genug Daten, um diesen Monat auszuwerten';

  @override
  String get totalExpense => 'Ausgaben gesamt';

  @override
  String totalSpentValue(String amount) {
    return 'Insgesamt ausgegeben: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Monat $month/$year';
  }

  @override
  String get average => 'Durchschnitt';

  @override
  String perDayValue(String amount) {
    return '$amount/Tag';
  }

  @override
  String get viewDetails => 'Details anzeigen';

  @override
  String get noPreviousMonthToCompare => 'kein Vormonat zum Vergleichen';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent % ggü. Vormonat';
  }

  @override
  String get spendingInsight => 'Einblicke für diesen Monat';

  @override
  String get previousPeriod => 'Vorheriger Zeitraum';

  @override
  String get nextPeriod => 'Nächster Zeitraum';

  @override
  String get choosePeriod => 'Zeitraum wählen';

  @override
  String get spendingInsightHelpText =>
      'Die Kategorie, für die du diesen Monat am meisten ausgibst, deine durchschnittlichen Tagesausgaben und ein Vergleich mit dem Vormonat.';

  @override
  String get reportThisMonth => 'Bericht für diesen Monat';

  @override
  String reportForMonth(int month, int year) {
    return 'Bericht für $month/$year';
  }

  @override
  String get viewReport => 'Bericht anzeigen';

  @override
  String get totalSpentLabel => 'Ausgegeben gesamt';

  @override
  String get totalIncome => 'Einnahmen gesamt';

  @override
  String get reportPageTitle => 'Bericht';

  @override
  String get netIncomeLabel => 'Nettoeinnahmen';

  @override
  String get viewDetailsAction => 'Details anzeigen';

  @override
  String get netIncomeDetailTitle => 'Details zu Nettoeinnahmen';

  @override
  String get expenseDetailTitle => 'Details zu Ausgaben';

  @override
  String get incomeDetailTitle => 'Details zu Einnahmen';

  @override
  String reportExcludedNote(int count) {
    return 'Im Saldo fehlen $count Wallet(s), die nicht zur Gesamtsumme zählen. Einnahmen und Ausgaben umfassen weiterhin alle Wallets.';
  }

  @override
  String get incomeShortLabel => 'Einnahmen';

  @override
  String get expenseShortLabel => 'Ausgaben';

  @override
  String get reportByGroupLabel => 'Bericht nach Gruppe';

  @override
  String get viewGroupReportAction => 'Bericht nach Gruppe anzeigen';

  @override
  String get debtLabel => 'Schulden';

  @override
  String get lendLabel => 'Verleih';

  @override
  String get otherShortLabel => 'Sonstiges';

  @override
  String get chooseWalletScopeTitle => 'Umfang wählen';

  @override
  String get reportHelpMessage =>
      'Die Zahlen stammen aus den auf diesem Gerät erfassten Buchungen für den oben gewählten Zeitraum und die gewählten Wallets. Geliehenes Geld zählt als Einnahme, Rückzahlungen und Verliehenes zählen als Ausgabe, da beides den tatsächlichen Saldo der Wallet verändert.';

  @override
  String get noDataForPeriod => 'Keine Buchungen in diesem Zeitraum';

  @override
  String get chooseGroupLabel => 'Gruppe wählen';

  @override
  String get chooseGroupToViewReport =>
      'Wähle eine Gruppe, um ihren Bericht zu sehen';

  @override
  String get dailyAverageLabel => 'Tagesdurchschnitt';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Mit dem 3-Monats-Durchschnitt vergleichen';

  @override
  String get showAction => 'Einblenden';

  @override
  String get hideAction => 'Ausblenden';

  @override
  String get detailsTabLabel => 'Details';

  @override
  String get trendTabLabel => 'Verlauf';

  @override
  String get transactionListLink => 'Buchungsliste';

  @override
  String get overspent => 'Zu viel ausgegeben';

  @override
  String get remainingThisMonth => 'Diesen Monat übrig';

  @override
  String get noIncomeRecordedThisMonth =>
      'Diesen Monat keine Einnahmen erfasst';

  @override
  String percentOfIncomeSpent(String percent) {
    return '$percent % der Einnahmen ausgegeben';
  }

  @override
  String get quickActions => 'Schnellaktionen';

  @override
  String get goals => 'Ziele';

  @override
  String get proPlan => 'Pro-Tarif';

  @override
  String get recentTransactions => 'Letzte Buchungen';

  @override
  String get viewAll => 'Alle anzeigen';

  @override
  String get noTransactionsYet => 'Noch keine Buchungen';

  @override
  String get topSpending => 'Größte Ausgaben';

  @override
  String get noExpensesThisMonth => 'Diesen Monat keine Ausgaben erfasst';

  @override
  String get countedTowardTotal => 'Zählt zur Gesamtsumme';

  @override
  String get notCountedTowardTotal => 'Zählt nicht zur Gesamtsumme';

  @override
  String get done => 'Fertig';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get grandTotal => 'Gesamtsumme';

  @override
  String get grandTotalHelpText =>
      'Der Gesamtsaldo aller Wallets, die zur Gesamtsumme zählen, ohne die von dir ausgeschlossenen. Wallets in anderen Währungen werden getrennt angezeigt, da die App keine Wechselkurse umrechnet.';

  @override
  String get addWallet => 'Wallet hinzufügen';

  @override
  String get linkService => 'Dienst verknüpfen';

  @override
  String deleteWalletTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteWalletMessage =>
      'Alle Buchungen dieser Wallet werden mitgelöscht und können nicht wiederhergestellt werden. Umbuchungen, die schon in anderen Wallets angekommen sind, bleiben dort.';

  @override
  String get delete => 'Löschen';

  @override
  String get addWalletTitle => 'Wallet hinzufügen';

  @override
  String get chooseWalletType => 'Wallet-Typ wählen';

  @override
  String get walletTypeCash => 'Bargeld';

  @override
  String get walletTypeCashSubtitle => 'Bargeld zur Hand';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeBankSubtitle => 'Bankkonto, Bankkarte';

  @override
  String get walletTypeEWallet => 'E-Wallet';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Spar-Wallet';

  @override
  String get walletTypeSavingsSubtitle => 'Erspartes';

  @override
  String get later => 'Später';

  @override
  String get currencyLabel => 'Währung';

  @override
  String get currencyListLoadError =>
      'Die Währungsliste konnte nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get linkedBank => 'Verknüpfte Bank';

  @override
  String get notLinked => 'Nicht verknüpft';

  @override
  String get noNoteYet => 'Noch keine Notiz';

  @override
  String get excludeFromTotal => 'Nicht zur Gesamtsumme zählen';

  @override
  String get excludeFromTotalHelpText =>
      'Diese Wallet nicht in den Gesamtsaldo auf der Startseite einrechnen';

  @override
  String get action => 'Aktion';

  @override
  String get transferToAnotherWallet => 'Auf andere Wallet umbuchen';

  @override
  String get deleteWallet => 'Wallet löschen';

  @override
  String get currencyVnd => 'Vietnamesischer Dong';

  @override
  String get currencyUsd => 'US-Dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Ziele konnten nicht geladen werden';

  @override
  String get addGoal => 'Ziel hinzufügen';

  @override
  String get noGoalsYet => 'Noch keine Ziele';

  @override
  String get goalExplanation =>
      'Ein Ziel ist eine Spar-Wallet mit Zielbetrag. Sobald du Geld einzahlst, wächst das Ziel automatisch, du musst nichts weiter tun.';

  @override
  String get createGoal => 'Ziel erstellen';

  @override
  String get goalReached => 'Ziel erreicht 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'noch $amount nötig';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0 überfällig';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'noch $_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return '$amount/Monat nötig';
  }

  @override
  String get goalStatusCompleted => 'Abgeschlossen';

  @override
  String get goalStatusOverdue => 'Überfällig';

  @override
  String get goalStatusInProgress => 'Läuft';

  @override
  String get editWallet => 'Wallet bearbeiten';

  @override
  String addWalletTypeTitle(String type) {
    return '$type hinzufügen';
  }

  @override
  String get walletName => 'Name der Wallet';

  @override
  String get walletNameHint => 'z. B. Bargeld';

  @override
  String get currentAmount => 'Aktueller Betrag';

  @override
  String get initialBalance => 'Anfangssaldo';

  @override
  String get chooseBank => 'Bank wählen';

  @override
  String get goalTarget => 'Ziel';

  @override
  String get endDate => 'Enddatum';

  @override
  String get noDeadlineSet => 'Keine Frist festgelegt';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Diese Wallet nicht in den Gesamtsaldo einrechnen';

  @override
  String get save => 'Speichern';

  @override
  String get keypadDone => 'FERTIG';

  @override
  String get needAtLeastTwoWallets =>
      'Zum Umbuchen brauchst du mindestens 2 Wallets.\nErstelle zuerst eine weitere Wallet.';

  @override
  String get fromWallet => 'Von Wallet';

  @override
  String get transferFromWalletTitle => 'Umbuchen von Wallet';

  @override
  String get toWallet => 'Auf Wallet';

  @override
  String get transferToWalletTitle => 'Umbuchen auf Wallet';

  @override
  String get transferAmount => 'Umzubuchender Betrag';

  @override
  String get receivedAmount => 'Erhaltener Betrag';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Die beiden Wallets haben verschiedene Währungen ($from → $to). Gib daher den tatsächlich erhaltenen Betrag ein.';
  }

  @override
  String get transferDate => 'Datum der Umbuchung';

  @override
  String get afterTransfer => 'Nach der Umbuchung';

  @override
  String get balanceAdjustmentTitle => 'Saldo anpassen';

  @override
  String get currentBalanceLabel => 'Aktueller Saldo';

  @override
  String get actualBalanceLabel => 'Tatsächlicher Saldo';

  @override
  String get chooseWalletToAdjustTitle => 'Wähle eine Wallet zum Anpassen';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Der Saldo stimmt bereits, keine Anpassung nötig.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Der Saldo steigt um $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Der Saldo sinkt um $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo angepasst';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Saldo konnte nicht angepasst werden: $message';
  }

  @override
  String get duplicate => 'Duplizieren';

  @override
  String get deleteTransactionAction => 'Buchung löschen';

  @override
  String get deleteTransferConfirmMessage =>
      'Diese Umbuchung löschen? Beide Seiten in beiden Wallets werden gelöscht.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '„$title“ löschen? Der Saldo der Wallet wird neu berechnet.';
  }

  @override
  String get editTransaction => 'Buchung bearbeiten';

  @override
  String get addTransaction => 'Buchung hinzufügen';

  @override
  String get chooseAccount => 'Konto wählen';

  @override
  String get amount => 'Betrag';

  @override
  String get category => 'Kategorie';

  @override
  String get allWallets => 'Alle Wallets';

  @override
  String get selectedWalletFallback => 'Ausgewählte Wallet';

  @override
  String get searchTransactionsTooltip => 'Buchungen suchen';

  @override
  String get searchByNameNoteCategoryHint =>
      'Nach Name, Notiz, Kategorie suchen';

  @override
  String get closeSearchTooltip => 'Suche schließen';

  @override
  String get optionsTooltip => 'Optionen';

  @override
  String get fromDate => 'Von Datum';

  @override
  String get toDate => 'Bis Datum';

  @override
  String get moneyIn => 'Geldeingang';

  @override
  String get moneyOut => 'Geldausgang';

  @override
  String get walletTransferRow => 'Umbuchung zwischen Wallets';

  @override
  String get transferMovedInsideTooltip =>
      'Geld, das zwischen deinen eigenen Wallets verschoben wurde.\nKeine Einnahme oder Ausgabe, daher in den beiden Zeilen oben nicht mitgezählt.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Geld, das aus einer anderen deiner Wallets umgebucht wurde.\nKeine Einnahme oder Ausgabe, daher in den beiden Zeilen oben nicht mitgezählt.';

  @override
  String get balanceAdjustmentRow => 'Saldoanpassung';

  @override
  String get balanceAdjustmentTooltip =>
      'Der Saldo der Wallet wurde an den tatsächlichen Stand angepasst.\nKeine Einnahme oder Ausgabe, daher in den beiden Zeilen oben nicht mitgezählt.';

  @override
  String get viewByGroupMenuItem => 'Nach Gruppe anzeigen';

  @override
  String get bulkDeleteMenuItem => 'Mehrere Buchungen löschen';

  @override
  String get adjustBalanceMenuItem => 'Saldo anpassen';

  @override
  String get syncWalletMenuItem => 'Wallet synchronisieren';

  @override
  String get syncWalletSuccessLog => 'Synchronisiert';

  @override
  String syncWalletFailedLog(String message) {
    return 'Synchronisierung fehlgeschlagen: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count ausgewählt';
  }

  @override
  String get cancelSelectionTooltip => 'Auswahl aufheben';

  @override
  String get deleteSelectedAction => 'Löschen';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '$count Buchung',
    );
    return '$_temp0 löschen?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Die Salden der Wallets werden neu berechnet. Bei ausgewählten Umbuchungen wird auch die Gegenbuchung in der anderen Wallet gelöscht.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return '$failed/$total Buchungen konnten nicht gelöscht werden: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '$count Buchung',
    );
    return '$_temp0 gelöscht';
  }

  @override
  String get selectModeEnterTooltip => 'Mehrere auswählen';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Keine geladenen Buchungen passen zu „$keyword“';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '$count geladene Buchungen passen zu „$keyword“';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Es werden nur Buchungen in $currency gezählt. Wallets in $walletNames sind hier nicht eingerechnet.';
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
      other: '$count ausgeblendeter Wallets',
      one: '$count ausgeblendeter Wallet',
    );
    return 'Saldo (inkl. $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Buchungen konnten nicht geladen werden';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Keine Buchungen in „$period“';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Keine Buchungen passen zu „$keyword“';
  }

  @override
  String transferToWalletName(String name) {
    return 'An $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Von $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Alle $count Buchungen angezeigt';
  }

  @override
  String get noWalletsShort => 'Noch keine Wallets';

  @override
  String get allWalletsSubtitle =>
      'Buchungen aus allen deinen eigenen Wallets zusammenfassen';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String monthSlashYear(int month, int year) {
    return 'Monat $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Budgets konnten nicht geladen werden';

  @override
  String get noBudgetsYet => 'Noch keine Budgets';

  @override
  String get createBudgetToTrackSpending =>
      'Erstelle ein Budget, um deine Ausgaben im Blick zu behalten';

  @override
  String get createBudget => 'Budget erstellen';

  @override
  String get spentLabel => 'Ausgegeben';

  @override
  String get overLimit => 'Überschritten';

  @override
  String get remaining => 'Verbleibend';

  @override
  String get deleteBudgetTitle => 'Budget löschen';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Limit „$name“ löschen?';
  }

  @override
  String get overallTotal => 'Gesamtbudget';

  @override
  String get editBudget => 'Budget bearbeiten';

  @override
  String get addBudget => 'Budget hinzufügen';

  @override
  String get lockedFieldsNote =>
      'Kategorie und Zeitraum können nach dem Erstellen nicht geändert werden. Lösche dazu dieses Budget und erstelle ein neues.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Für den Zeitraum $range gibt es bereits ein Gesamtbudget. Bearbeite dieses, statt ein neues zu erstellen.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Ein Budget für die Kategorie $category überschneidet sich bereits mit dem Zeitraum $range.';
  }

  @override
  String get budgetCalculationTitle => 'So wird das Budget berechnet';

  @override
  String get budgetCalculationExplanation =>
      'Als ausgegeben zählen nur Ausgaben im genauen Zeitraum und in Wallets derselben Währung. Im Voraus erfasste Buchungen für den nächsten Zeitraum zählen noch nicht. Jede Kategorie kann pro Zeitraum nur ein Budget haben, und Zeiträume dürfen sich nicht überschneiden.';

  @override
  String get periodTypeLabel => 'Art des Zeitraums';

  @override
  String get choosePeriodType => 'Art des Zeitraums wählen';

  @override
  String get periodTypeDay => 'Tag';

  @override
  String get periodTypeWeek => 'Woche';

  @override
  String get periodTypeMonth => 'Monat';

  @override
  String get periodTypeQuarter => 'Quartal';

  @override
  String get periodTypeYear => 'Jahr';

  @override
  String get periodTypeAll => 'Alle';

  @override
  String get periodTypeCustom => 'Benutzerdefiniert';

  @override
  String get timeRangeSheetTitle => 'Zeitspanne';

  @override
  String get periodAppliedLabel => 'Geltender Zeitraum';

  @override
  String get customStartDateLabel => 'Von';

  @override
  String get customEndDateLabel => 'Bis';

  @override
  String get repeatBudgetLabel => 'Wiederholen';

  @override
  String get repeatBudgetHelpText =>
      'Wenn dieser Zeitraum endet, wird der nächste automatisch mit gleicher Länge und gleichem Limit erstellt.';

  @override
  String get editRecurringTransactionTitle =>
      'Wiederkehrende Buchung bearbeiten';

  @override
  String get recurringTransactionTitle => 'Wiederkehrende Buchung';

  @override
  String get descriptionLabel => 'Beschreibung';

  @override
  String get walletLabel => 'Wallet';

  @override
  String get loadingEllipsis => 'Wird geladen...';

  @override
  String get repeatLabel => 'Wiederholen';

  @override
  String get startFrom => 'Beginnt am';

  @override
  String get endLabel => 'Endet';

  @override
  String get noLimit => 'Unbegrenzt';

  @override
  String get dayOfMonthLabel => 'Tag im Monat';

  @override
  String followStartDate(int day) {
    return 'Wie Startdatum ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Tag $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' am $day.';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, erfasst automatisch $amount ($category) in Wallet $wallet.';
  }

  @override
  String get couldNotLoadList => 'Liste konnte nicht geladen werden';

  @override
  String get addRule => 'Regel hinzufügen';

  @override
  String get noRecurringTransactionsYet =>
      'Noch keine wiederkehrenden Buchungen';

  @override
  String get recurringTransactionExplanation =>
      'Erstelle Regeln für Wiederkehrendes wie Miete, Gehalt oder Abos. Die App erfasst die Buchung bei Fälligkeit automatisch.';

  @override
  String nextOccurrence(String date) {
    return 'Nächste: $date';
  }

  @override
  String get paused => 'Pausiert';

  @override
  String get holdToDelete => 'Zum Löschen halten';

  @override
  String get deleteRuleTitle => 'Regel löschen';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '„$description“ löschen? Bereits erzeugte Buchungen bleiben erhalten.';
  }

  @override
  String get editReminder => 'Erinnerung bearbeiten';

  @override
  String get newReminder => 'Neue Erinnerung';

  @override
  String get whatToRemind => 'Woran erinnern';

  @override
  String get whatToRemindHint => 'z. B. Miete zahlen';

  @override
  String get reminderTypeLabel => 'Art der Erinnerung';

  @override
  String get typeBill => 'Rechnung';

  @override
  String get typeCustom => 'Benutzerdefiniert';

  @override
  String get reminderDateLabel => 'Datum der Erinnerung';

  @override
  String get reminderTimeLabel => 'Uhrzeit der Erinnerung';

  @override
  String get relatedBudgetLabel => 'Zugehöriges Budget';

  @override
  String get relatedGoalLabel => 'Zugehöriges Ziel';

  @override
  String get notAttached => 'Nicht zugeordnet';

  @override
  String get reminderHintText =>
      'Dein Handy zeigt zur Erinnerungszeit eine Benachrichtigung an, auch wenn du offline bist.';

  @override
  String get noBudgetsToAttach => 'Noch keine Budgets zum Zuordnen.';

  @override
  String get noGoalsToAttach => 'Noch keine Ziele zum Zuordnen.';

  @override
  String get reminderHintWeb =>
      'Die Webversion kann keine Benachrichtigungen senden. Schau unter Erinnerungen nach, was fällig ist, oder nutze die App auf dem Handy, um pünktlich benachrichtigt zu werden.';

  @override
  String get remindersTitle => 'Erinnerungen';

  @override
  String get couldNotLoadReminders =>
      'Erinnerungen konnten nicht geladen werden';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Zu erledigen';

  @override
  String get doneSection => 'Fertig';

  @override
  String get addReminder => 'Erinnerung hinzufügen';

  @override
  String get noRemindersYet => 'Noch keine Erinnerungen';

  @override
  String get reminderListExplanation =>
      'Behalte Fälliges im Blick, etwa Miete, Schulden oder den Budget-Check, damit nichts untergeht.';

  @override
  String get unmark => 'Markierung aufheben';

  @override
  String get markDone => 'Als erledigt markieren';

  @override
  String get holdToDeleteMultiline => 'Zum Löschen\nhalten';

  @override
  String dueNow(String time) {
    return 'Jetzt fällig — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0 überfällig — $time';
  }

  @override
  String todayAt(String time) {
    return 'Heute $time';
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
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'noch $_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Erinnerung löschen';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '„$title“ löschen?';
  }

  @override
  String get upgradePlanPageTitle => 'Tarif upgraden';

  @override
  String get upgradeAccountHeading => 'Konto upgraden';

  @override
  String get inUse => 'In Nutzung';

  @override
  String expiresOn(String date) {
    return 'Läuft ab: $date';
  }

  @override
  String get logoutDeviceTooltip => 'Dieses Gerät abmelden';

  @override
  String get logoutDeviceTitle => 'Dieses Gerät abmelden?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName wird abgemeldet und muss sich erneut anmelden.\n\nDeine Daten sind nicht betroffen: Wallets, Buchungen und Budgets bleiben auf dem Server.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '$used/$max Geräte in Nutzung';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Du hast das Limit erreicht. Melde ein Gerät ab, bevor du ein neues hinzufügst.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max Wallets',
      one: '$max Wallet',
    );
    return 'Im kostenlosen Tarif sind bis zu $_temp0 möglich. Für mehr brauchst du Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Im kostenlosen Tarif kannst du keine Ausgabenkategorien erstellen. Die vorgegebenen kannst du weiterhin nutzen.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Im kostenlosen Tarif kannst du keine Ausgabenkategorien erstellen. Wähle eine vorgegebene Kategorie für: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Wie viele Geräte möglich sind, hängt von deinem Tarif ab.';

  @override
  String get deviceCalculationTitle => 'So werden Geräte gezählt';

  @override
  String get deviceCalculationExplanation =>
      'Jedes Gerät zählt einmal, auch wenn du dich dort mehrfach anmeldest. Beim Abmelden wird der Platz sofort frei. Nach einer Neuinstallation zählt die App als neues Gerät.';

  @override
  String get noDevicesRecordedYet => 'Noch keine Geräte erfasst';

  @override
  String get pullToReloadHint =>
      'Zum Neuladen nach unten ziehen. Wenn es leer bleibt, melde dich erneut an.';

  @override
  String get currentDeviceBadge => 'Dieses Gerät';

  @override
  String lastActive(String label) {
    return 'Aktiv: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices Geräte',
      one: '$maxDevices Gerät',
    );
    return '$_temp0 erreicht';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Wähle ein Gerät zum Abmelden, dann wird dieses Gerät angemeldet.';

  @override
  String get phoneNumberLabel => 'Telefonnummer';

  @override
  String get phoneNumberHint => 'z. B. 0912345678';

  @override
  String get dateOfBirthLabel => 'Geburtsdatum';

  @override
  String get notSetYet => 'Nicht angegeben';

  @override
  String get addressLabel => 'Adresse';

  @override
  String get addressHint => 'z. B. Musterstraße 1, 10115 Berlin';

  @override
  String get convertCurrencyTooltip => 'Aus anderer Währung umrechnen';

  @override
  String get convertCurrencyTitle => 'Wechselkurs umrechnen';

  @override
  String get convertFromLabel => 'Von';

  @override
  String get convertAmountHint => 'Betrag eingeben';

  @override
  String get applyAction => 'Übernehmen';

  @override
  String get checkRateAction => 'Kurs prüfen';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Umgerechnet von $amount zu einem Referenzkurs.';
  }

  @override
  String get convertHelperNote =>
      'Nur ein Vorschlag bei der Betragseingabe. Salden und Summen werden dadurch nicht automatisch geändert.';

  @override
  String get insightWeekTitle => 'Diese Woche ggü. letzter Woche';

  @override
  String get insightMonthTitle => 'Dieser Monat ggü. Vormonat';

  @override
  String get thisWeekLabel => 'Diese Woche';

  @override
  String get lastWeekLabel => 'Letzte Woche';

  @override
  String get thisMonthLabel => 'Dieser Monat';

  @override
  String get noPreviousPeriodToCompare =>
      'Noch keine Daten für den vorherigen Zeitraum';

  @override
  String get insightHelpText =>
      'Vergleicht Geldeingang und Geldausgang zweier aufeinanderfolgender Zeiträume. Nur zur Orientierung, ohne Einfluss auf Salden oder gespeicherte Summen.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get displaySection => 'Anzeige';

  @override
  String get systemSection => 'System';

  @override
  String get databaseSection => 'Datenbank';

  @override
  String get firstDayOfWeekLabel => 'Erster Tag der Woche';

  @override
  String get weekdayMonday => 'Montag';

  @override
  String get weekdaySunday => 'Sonntag';

  @override
  String get moneyDisplayStyleLabel => 'Darstellung von Beträgen';

  @override
  String get moneyAbbreviateLabel => 'Große Beträge abkürzen';

  @override
  String get moneyShowCurrencyUnitLabel => 'Währung anzeigen';

  @override
  String get moneyAlwaysShowDecimalsSection =>
      'Nachkommastellen immer anzeigen';

  @override
  String get moneyDecimalSeparatorSection => 'Dezimaltrennzeichen';

  @override
  String get moneyNegativeStyleSection =>
      'Darstellung positiver/negativer Zahlen';

  @override
  String get moneyNegativeStyleDefault => 'Standardfarbe';

  @override
  String get moneyNegativeStyleSign => 'Vorzeichen +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Klammern ( )';

  @override
  String get dateFormatLabel => 'Datumsformat';

  @override
  String get overviewDisplayModeLabel => 'Anzeige der Übersicht';

  @override
  String get chooseOverviewDisplayMode => 'Anzeige wählen';

  @override
  String get overviewModeMoneyInOut => 'Geldeingang/Geldausgang';

  @override
  String get overviewModeBalance => 'Anfangs-/Endsaldo';

  @override
  String get openingBalanceLabel => 'Anfangssaldo';

  @override
  String get closingBalanceLabel => 'Endsaldo';

  @override
  String get todayAllowance => 'Heute noch verfügbar';

  @override
  String get todayAllowanceOver => 'Monatsbudget überschritten';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'Basierend auf Monatsbudgets, noch $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Monatslimits';

  @override
  String periodLimitTitle(String period) {
    return '$period Limits';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'noch $_temp0, $amount pro Tag';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return 'noch $_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Monatlich';

  @override
  String get budgetGroupOther => 'Andere Zeiträume';

  @override
  String budgetOverBy(String amount) {
    return '$amount überschritten';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount übrig';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limit $amount';
  }

  @override
  String get budgetProjected => 'Prognose';

  @override
  String get noBudgetsForFilter => 'Keine Budgets für diese Art von Zeitraum';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Budget $name: noch $left übrig, danach $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Budget $name: noch $left übrig, damit $over überschritten';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Budget $name ist bereits um $over überschritten';
  }

  @override
  String get filterAll => 'Alle';

  @override
  String get filterExpense => 'Ausgaben';

  @override
  String get filterIncome => 'Einnahmen';

  @override
  String get filterDebt => 'Schulden';

  @override
  String get filterTransfer => 'Umbuchung';

  @override
  String get noTransactionsOfType =>
      'Keine Buchungen dieser Art in diesem Zeitraum';

  @override
  String get moneyDifference => 'Differenz';

  @override
  String get otherCategory => 'Sonstiges';

  @override
  String get accountGroupMoney => 'Mein Geld';

  @override
  String get accountGroupSecurity => 'Sicherheit und Einstellungen';

  @override
  String get freePlanShort => 'Kostenlos';

  @override
  String get yesterdayShort => 'Gestern';

  @override
  String get todayShort => 'Heute';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get forgotPasswordTitle => 'Passwort vergessen';

  @override
  String get forgotPasswordIntro =>
      'Gib die E-Mail-Adresse ein, mit der du dich registriert hast. Wir senden dir einen Link zum Festlegen eines neuen Passworts.';

  @override
  String get sendResetLink => 'Link senden';

  @override
  String get backToLogin => 'Zurück zur Anmeldung';

  @override
  String get resendResetLink => 'Nichts erhalten? Erneut senden';

  @override
  String get resetLinkSentTitle => 'Sieh in dein Postfach';

  @override
  String resetLinkSentMessage(String email) {
    return 'Wenn $email registriert ist, kommt in wenigen Minuten ein Link zum Zurücksetzen an. Sieh auch im Spam-Ordner nach.';
  }

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteForever => 'Endgültig löschen';

  @override
  String get deleteAccountWarningTitle =>
      'Das kann nicht rückgängig gemacht werden';

  @override
  String get deleteAccountWarning =>
      'Alle deine Wallets, Buchungen, Budgets, Ziele, Erinnerungen und dein aktueller Tarif werden vom Server und von diesem Gerät gelöscht. Exportiere vorher eine CSV-Datei, wenn du eine Kopie behalten möchtest.';

  @override
  String get deleteAccountPasswordHint =>
      'Gib zur Bestätigung dein Passwort ein';

  @override
  String get deleteAccountGoogleHint =>
      'Mit Google registriert und kein Passwort?';

  @override
  String get confirmWithGoogle => 'Mit Google bestätigen';

  @override
  String get deleteAccountConfirmTitle => 'Dieses Konto löschen?';

  @override
  String get deleteAccountConfirmMessage =>
      'Alle Daten werden sofort entfernt und können nicht wiederhergestellt werden.';

  @override
  String get newCategory => 'Neue Kategorie';

  @override
  String get parentCategoryLabel => 'Übergeordnete Kategorie';

  @override
  String get noParentCategory => 'Keine';

  @override
  String get futureTransactionHint =>
      'Geplant: Der Saldo ändert sich erst an diesem Datum.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Enthält Ausgaben in Unterkategorien: $names';
  }

  @override
  String get addCategory => 'Kategorie hinzufügen';

  @override
  String get editCategory => 'Kategorie bearbeiten';

  @override
  String get categoryNameHint => 'Name der Kategorie';

  @override
  String get categoryGroupLabel => 'Gruppe';

  @override
  String get chooseCategoryGroup => 'Gruppe wählen';

  @override
  String get chooseIcon => 'Symbol auswählen';

  @override
  String get iconGroupFamily => 'Familie';

  @override
  String get iconGroupMoney => 'Geld';

  @override
  String get iconLabel => 'Symbol';

  @override
  String get myCategoriesSection => 'Eigene';

  @override
  String get systemCategoriesSection => 'Vorgegeben';

  @override
  String get noCustomCategories =>
      'Du hast noch keine Kategorien erstellt. Tippe, um eine hinzuzufügen.';

  @override
  String get categoryHidden => 'Ausgeblendet';

  @override
  String get hideCategory => 'Ausblenden';

  @override
  String get showCategory => 'Wieder einblenden';

  @override
  String deleteCategoryTitle(String name) {
    return 'Kategorie $name löschen?';
  }

  @override
  String get deleteCategoryMessage =>
      'Deine Buchungen und Budgets sind nicht betroffen. Eine verwendete Kategorie kann nur ausgeblendet, nicht gelöscht werden.';

  @override
  String get accountGroupInfo => 'Informationen';

  @override
  String get contactUs => 'Kontakt';

  @override
  String get registerAgreement =>
      'Mit dem Erstellen eines Kontos stimmst du den [Nutzungsbedingungen] und der [Datenschutzerklärung] zu.';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get aboutDescription =>
      'Behalte Ausgaben, Wallets, Budgets und Sparziele im Blick.';

  @override
  String get faqCurrencyQ =>
      'Warum zählt meine USD-Wallet nicht zur Gesamtsumme?';

  @override
  String get faqCurrencyA =>
      'Jede Währung wird getrennt gezählt und nie umgerechnet. Kurse ändern sich täglich, eine gemeinsame Summe wäre also kein echter Saldo.';

  @override
  String get faqFutureQ => 'Zählen zukünftige Buchungen zu meinem Budget?';

  @override
  String get faqFutureA =>
      'Noch nicht. Eine im Voraus erfasste Buchung zählt erst als ausgegeben, wenn ihr Datum erreicht ist.';

  @override
  String get faqAllowanceQ => 'Wie wird „Heute noch verfügbar“ berechnet?';

  @override
  String get faqAllowanceA =>
      'Es ist der Rest deines Monatsbudgets geteilt durch die verbleibenden Tage, heute eingeschlossen. Ohne Monatsbudget wird die Karte ausgeblendet.';

  @override
  String get faqOfflineQ => 'Kann ich die App offline nutzen?';

  @override
  String get faqOfflineA =>
      'Ja, für Wallets, Buchungen und Budgets: Sie werden gesendet, sobald du wieder online bist. Kategorien, Erinnerungen und wiederkehrende Buchungen brauchen eine Verbindung.';

  @override
  String get faqCategoryQ => 'Warum kann ich eine Kategorie nicht löschen?';

  @override
  String get faqCategoryA =>
      'Eine Kategorie, die in einer Buchung, einem Budget oder einer wiederkehrenden Buchung verwendet wird, kann nur ausgeblendet werden. Sie erscheint nicht mehr in der Auswahl, dein Verlauf bleibt aber erhalten.';

  @override
  String get faqDeviceQ =>
      'Verliere ich meine Daten, wenn ich das Handy wechsle?';

  @override
  String get faqDeviceA =>
      'Nein. Melde dich mit demselben Konto an, dann werden sie automatisch geladen. Öffne die App vorher online auf dem alten Handy, damit offline Erfasstes gesendet wird.';

  @override
  String get comingSoon => 'Demnächst';

  @override
  String get plansComingSoonMessage =>
      'Diese Tarife sind noch in Arbeit und können noch nicht gekauft werden. In der kostenlosen Version funktioniert alles wie gewohnt weiter.';

  @override
  String get transactionTypeLabel => 'Art der Buchung';

  @override
  String get categoryTypeLabel => 'Art der Kategorie';

  @override
  String get clearFilter => 'Filter löschen';

  @override
  String get shareWallet => 'Wallet teilen';

  @override
  String get inviteByEmail => 'Per E-Mail einladen';

  @override
  String get shareWalletExplanation =>
      'Eingeladene müssen annehmen, bevor sie die Wallet sehen. Sie sehen alle Buchungen darin und die Namen der von dir erstellten Kategorien. Nur du kannst die Wallet bearbeiten oder löschen und weitere Personen einladen.';

  @override
  String get shareWaiting => 'Warten auf Annahme';

  @override
  String get permissionView => 'Nur ansehen';

  @override
  String get permissionWrite => 'Kann Buchungen hinzufügen';

  @override
  String get permissionViewDescription =>
      'Kann Saldo und Buchungen sehen, aber nichts ändern.';

  @override
  String get permissionWriteDescription =>
      'Kann Buchungen hinzufügen und eigene bearbeiten oder löschen.';

  @override
  String get removeMember => 'Aus Wallet entfernen';

  @override
  String get cancelInvitation => 'Einladung zurückziehen';

  @override
  String get shareEmptyTitle => 'Diese Wallet wird noch nicht geteilt';

  @override
  String get shareEmptyHint =>
      'Lade jemanden per E-Mail ein, um diese Wallet gemeinsam zu führen.';

  @override
  String get inviteEmailHint => 'E-Mail der einzuladenden Person';

  @override
  String get inviteExplanation =>
      'Die Person erhält eine E-Mail und sieht die Einladung in der App, wenn sie mit genau dieser E-Mail angemeldet ist. Ohne Konto sieht sie sie, nachdem sie sich mit dieser E-Mail registriert hat.';

  @override
  String get sendInvitation => 'Einladung senden';

  @override
  String get walletInvitations => 'Wallet-Einladungen';

  @override
  String get noInvitationsTitle => 'Keine Einladungen';

  @override
  String get noInvitationsHint =>
      'Wenn dich jemand einlädt, eine Wallet zu teilen, erscheint das hier.';

  @override
  String get declineInvitation => 'Ablehnen';

  @override
  String get acceptInvitation => 'Annehmen';

  @override
  String get sharedWithMe => 'Mit dir geteilt';

  @override
  String get walletOwnerLabel => 'Eigentümer';

  @override
  String get yourPermissionLabel => 'Deine Berechtigung';

  @override
  String get leaveWallet => 'Diese Wallet verlassen';

  @override
  String get readOnlyTransactionNote => 'Du kannst diese Buchung nur ansehen.';

  @override
  String changePermissionTo(String permission) {
    return 'Ändern zu: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name sieht diese Wallet dann nicht mehr. Die hinzugefügten Buchungen bleiben erhalten.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Die an $email gesendete Einladung funktioniert dann nicht mehr.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Eingeladen von $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count ausstehend';
  }

  @override
  String get walletEventsShared =>
      'Wer eine Wallet mitnutzt, sieht auch die Events, die dieser Wallet zugeordnet sind.';

  @override
  String walletOfOwner(String name) {
    return 'Gehört $name';
  }

  @override
  String recordedBy(String name) {
    return 'von $name';
  }

  @override
  String get recordedByMe => 'Von dir hinzugefügt';

  @override
  String get recorder => 'Hinzugefügt von';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Du siehst $wallet dann nicht mehr. Deine hinzugefügten Buchungen bleiben in der Wallet von $owner.';
  }

  @override
  String get verifyEmail => 'E-Mail bestätigen';

  @override
  String get emailNotVerified => 'Nicht bestätigt';

  @override
  String get wrongEmailGoBack => 'Falsche E-Mail? Zurück und korrigieren';

  @override
  String get verifyEmailReason =>
      'Wallet-Einladungen werden per E-Mail verschickt. Die App muss daher wissen, dass diese Adresse dir gehört.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Bestätige deine E-Mail, um Einladungen zu sehen';

  @override
  String verificationCodeSent(String email) {
    return 'Wir haben einen 6-stelligen Code an $email gesendet. Er ist 15 Minuten gültig. Sieh auch im Spam-Ordner nach.';
  }

  @override
  String get resendCode => 'Code erneut senden';

  @override
  String resendCodeIn(int seconds) {
    return 'Code erneut senden in $seconds s';
  }

  @override
  String get confirmCode => 'Bestätigen';

  @override
  String get appLock => 'App-Sperre';

  @override
  String get appLockWithPin => 'Mit PIN sperren';

  @override
  String get appLockOn => 'Ein';

  @override
  String get appLockOff => 'Aus';

  @override
  String get appLockExplain =>
      'Die App wird beim erneuten Öffnen gesperrt oder wenn du sie mindestens 30 Sekunden verlässt. Beim Abmelden wird die Sperre ausgeschaltet.';

  @override
  String get unlockWithBiometrics =>
      'Mit Fingerabdruck oder Gesicht entsperren';

  @override
  String get biometricReason =>
      'Bestätige deine Identität, um die App zu öffnen';

  @override
  String get changePin => 'PIN ändern';

  @override
  String get createPin => 'PIN erstellen';

  @override
  String get createPinHint => 'Wähle Ziffern, die nur du kennst';

  @override
  String get repeatPin => 'PIN wiederholen';

  @override
  String get repeatPinHint => 'Gib dieselben Ziffern noch einmal ein';

  @override
  String get useFourDigitPin => '4-stellige PIN verwenden';

  @override
  String get useSixDigitPin => '6-stellige PIN verwenden';

  @override
  String get enterPin => 'PIN eingeben';

  @override
  String get enterCurrentPin => 'Aktuelle PIN eingeben';

  @override
  String get wrongPin => 'Falsche PIN';

  @override
  String get pinMismatch =>
      'Die PINs stimmen nicht überein. Bitte fang von vorne an.';

  @override
  String get pinTooEasy =>
      'Diese PIN ist zu leicht zu erraten. Wähle eine andere.';

  @override
  String get pinErase => 'Eine Ziffer löschen';

  @override
  String get forgotPin => 'PIN vergessen';

  @override
  String get forgotPinExplain =>
      'Du wirst abgemeldet. Melde dich wieder an und lege eine neue PIN fest. Die Daten auf diesem Gerät bleiben erhalten.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds Sekunden',
      one: '$seconds Sekunde',
    );
    return 'Zu viele Fehlversuche. Versuche es in $_temp0 erneut.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count von $total Ziffern eingegeben';
  }

  @override
  String get debtBook => 'Schuldenbuch';

  @override
  String get addDebt => 'Schulden hinzufügen';

  @override
  String get debtOwedToMe => 'Man schuldet mir';

  @override
  String get debtIOwe => 'Ich schulde';

  @override
  String get debtSettled => 'Beglichen';

  @override
  String get debtTheyOweMe => 'Schuldet mir noch';

  @override
  String get debtIOweThem => 'Ich schulde noch';

  @override
  String get debtCollect => 'Rückerhalt erfassen';

  @override
  String get debtRepay => 'Rückzahlung erfassen';

  @override
  String get debtSetReminder => 'Erinnerung einrichten';

  @override
  String get debtPerson => 'Schuldner/Gläubiger';

  @override
  String get debtPersonHint => 'Namen eingeben';

  @override
  String debtSamePerson(String name) {
    return 'Namen aus dem Schuldenbuch verwenden: $name';
  }

  @override
  String get debtRename => 'Umbenennen oder zusammenführen';

  @override
  String debtMergeWith(String target) {
    return 'Mit $target zusammenführen';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return '$source in $target umbenennen?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Alle Darlehen und Rückzahlungen unter $source erhalten den neuen Namen.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Alle Darlehen und Rückzahlungen unter $source werden zu $target verschoben. Nur zusammenführen, wenn es dieselbe Person ist, denn das lässt sich nicht rückgängig machen.';
  }

  @override
  String get debtDueDate => 'Fällig am';

  @override
  String get debtNoDueDate => 'Kein Fälligkeitsdatum';

  @override
  String get debtClearDueDate => 'Fälligkeitsdatum löschen';

  @override
  String get debtDueToday => 'Heute fällig';

  @override
  String get debtUnnamed => 'Ohne Namen';

  @override
  String get debtUnnamedHint =>
      'Füge einen Namen hinzu, damit der Eintrag im Schuldenbuch erscheint';

  @override
  String get debtNotCountedYet => 'bevorstehend, noch nicht gezählt';

  @override
  String get debtPersonEmpty => 'Hier ist nichts mehr offen.';

  @override
  String get debtBookEmpty =>
      'Noch keine Schulden. Erfasse verliehenes oder geliehenes Geld mit einem Namen, und die App behält im Blick, was noch offen ist.';

  @override
  String get debtBookExplain =>
      'Die Salden ergeben sich aus Schulden-Buchungen mit Namen. Wird etwas zurückgezahlt, erfasse einen Rückerhalt oder eine Rückzahlung mit demselben Namen. Zinsen erfasst du separat als Einnahme oder Ausgabe.';

  @override
  String debtDueOn(String date) {
    return 'Fällig $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage überfällig',
      one: '$days Tag überfällig',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schulden ohne Namen',
      one: '$count Schuld ohne Namen',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Von $name zurückholen: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'An $name zurückzahlen: $amount';
  }

  @override
  String get quickEntry => 'Schnelleingabe';

  @override
  String get quickEntryHint => 'z. B. Kaffee 4,50';

  @override
  String get quickEntryExamples =>
      'Tippe eine Zeile mit einem Betrag, und die App wählt die Kategorie:\n• Mittagessen 12 gestern\n• tanken 40 am Montag\n• 20 an Anna verliehen';

  @override
  String get quickEntryNoAmount => 'Noch kein Betrag';

  @override
  String get quickEntryEditMore => 'Mehr bearbeiten';

  @override
  String get quickEntryDate => 'Datum';

  @override
  String get importFile => 'Aus CSV/Excel importieren';

  @override
  String get importIntro =>
      'Übernimm Buchungen aus einer anderen App oder einer Tabelle.';

  @override
  String get importHelp =>
      'Eine .xlsx- oder .csv-Datei mit einer Datums- und einer Betragsspalte. Spalten für Kategorie, Wallet und Notiz werden ebenfalls genutzt, falls vorhanden.\n\nDu prüfst alles vor dem Import und kannst ihn direkt danach rückgängig machen.';

  @override
  String get importChooseFile => 'Datei wählen';

  @override
  String get importOtherFile => 'Andere Datei wählen';

  @override
  String get importNeedWallet =>
      'Erstelle vor dem Import mindestens eine Wallet.';

  @override
  String get importColumns => 'Spalten in der Datei';

  @override
  String get importColumnsMissing =>
      'Gib an, welche Spalten Datum und Betrag enthalten.';

  @override
  String get importColumnNone => 'Keine';

  @override
  String get importFieldDate => 'Datum';

  @override
  String get importFieldAmount => 'Betrag';

  @override
  String get importFieldMoneyIn => 'Geldeingang';

  @override
  String get importFieldMoneyOut => 'Geldausgang';

  @override
  String get importFieldType => 'Art (Einnahme/Ausgabe)';

  @override
  String get importFieldCategory => 'Kategorie';

  @override
  String get importFieldWallet => 'Wallet';

  @override
  String get importFieldCurrency => 'Währung';

  @override
  String get importFieldNote => 'Notiz';

  @override
  String get importFieldPerson => 'Schuldner/Gläubiger';

  @override
  String get importFieldDueDate => 'Fällig am';

  @override
  String get importWallets => 'In Wallet importieren';

  @override
  String get importWalletUnnamed => 'Alle Buchungen';

  @override
  String get importCategories =>
      'Kategorien, die es in der App noch nicht gibt';

  @override
  String get importCategoryUnnamed => 'Keine Kategorie angegeben';

  @override
  String get importSimilarNames => 'Ähnliche Namen';

  @override
  String get importSimilarNamesHelp =>
      'Aktiviere dies, wenn es dieselbe Person ist, damit das Schuldenbuch sie nicht doppelt führt.';

  @override
  String importRecordAs(String name, String target) {
    return '$name als $target eintragen';
  }

  @override
  String get importKeepBalance => 'Salden der Wallets beibehalten';

  @override
  String get importKeepBalanceHelp =>
      'Einschalten, wenn die Salden schon stimmen: Die App fügt vor der ersten Buchung eine Anpassung ein. Ausschalten bei einer neuen, leeren Wallet.';

  @override
  String get importBalanceAfter => 'Saldo nach dem Import';

  @override
  String get importSample => 'Vorschau';

  @override
  String get importNothing => 'Keine neuen Buchungen zum Importieren.';

  @override
  String get importTransfersNote =>
      'Umbuchungen werden als Saldoanpassungen gespeichert, nicht als Einnahme oder Ausgabe.';

  @override
  String get importUndo => 'Rückgängig';

  @override
  String get importUndone =>
      'Rückgängig gemacht. Neu erstellte Kategorien bleiben erhalten.';

  @override
  String get importFinish => 'Fertig';

  @override
  String get importNoGroup =>
      'Die Kategoriegruppen sind noch nicht geladen. Stelle eine Internetverbindung her und versuche es erneut.';

  @override
  String importCategoryNew(String name) {
    return '„$name“ erstellen';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '$count Buchung',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen konnten',
      one: '$count Zeile konnte',
    );
    return '$_temp0 nicht importiert werden';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Zeile $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '$count Buchung',
    );
    return '$_temp0 übersprungen, da schon in deinem Haushaltsbuch.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '$count Buchung',
    );
    return '$_temp0 importieren';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '$count Buchung',
    );
    return '$_temp0 importiert';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '$count Buchung',
    );
    return '$_temp0, $from bis $to';
  }

  @override
  String get events => 'Events';

  @override
  String get eventAdd => 'Event hinzufügen';

  @override
  String get eventNew => 'Neues Event';

  @override
  String get eventEdit => 'Event bearbeiten';

  @override
  String get eventEmpty => 'Noch keine Events';

  @override
  String get eventExplanation =>
      'Fasse Einnahmen und Ausgaben zu einem Anlass zusammen, etwa einer Reise oder Hochzeit, und sieh, was er gekostet hat.';

  @override
  String get eventRunning => 'Laufend';

  @override
  String get eventFinished => 'Beendet';

  @override
  String get eventLoadFailed => 'Events konnten nicht geladen werden';

  @override
  String get eventName => 'Name des Events';

  @override
  String get eventNameHint => 'Zum Beispiel: Reise nach Da Nang';

  @override
  String get eventStart => 'Startdatum';

  @override
  String get eventEnd => 'Enddatum';

  @override
  String get eventNoEnd => 'Nicht angegeben';

  @override
  String get eventWallet => 'Wallet';

  @override
  String get eventAllWallets => 'Alle meine Wallets';

  @override
  String get eventEndBeforeStart =>
      'Das Enddatum darf nicht vor dem Startdatum liegen.';

  @override
  String eventFromDate(String date) {
    return 'Von $date';
  }

  @override
  String get eventSpent => 'Ausgegeben';

  @override
  String get eventReceived => 'Erhalten';

  @override
  String get eventNothingYet => 'Keine Buchungen';

  @override
  String get eventNoTransactions =>
      'Noch keine Buchungen. Wähle dieses Event beim Hinzufügen einer Buchung unter „Mehr Details“ oder schalte den Reisemodus ein, dann wird es automatisch gewählt.';

  @override
  String get eventNone => 'Kein Event';

  @override
  String get eventChoose => 'Event wählen';

  @override
  String get eventDeleteTitle => 'Event löschen';

  @override
  String eventDeleteMessage(String name) {
    return '„$name“ löschen? Die zugehörigen Buchungen bleiben in deinem Haushaltsbuch.';
  }

  @override
  String get travelMode => 'Reisemodus';

  @override
  String get travelModeHelp =>
      'Neue Buchungen werden automatisch diesem Event zugeordnet. Der Modus schaltet sich aus, wenn das Event endet.';

  @override
  String get travelModeOn => 'Ein';

  @override
  String get moreDetails => 'Mehr Details';

  @override
  String get excludeFromReport => 'Aus Bericht ausschließen';

  @override
  String get excludeFromReportHelp =>
      'Ändert weiterhin den Saldo der Wallet, zählt aber nicht zu Einnahmen, Ausgaben, Budgets oder Berichten.';

  @override
  String get excludedIncomeRow => 'Aus Bericht ausgeschlossene Einnahmen';

  @override
  String get excludedExpenseRow => 'Aus Bericht ausgeschlossene Ausgaben';

  @override
  String get transferFee => 'Umbuchungsgebühr';

  @override
  String get transferFeeAdd => 'Gebühr hinzufügen';

  @override
  String get transferFeeHelp =>
      'Die Gebühr wird als eigene Ausgabe in der Ausgangs-Wallet erfasst.';

  @override
  String get transferFeeCategory => 'Kategorie der Gebühr';

  @override
  String get transferFeeNote => 'Umbuchungsgebühr';

  @override
  String suggestedCategory(String name) {
    return 'Vorschlag: $name';
  }

  @override
  String get walletTypeCredit => 'Kreditkarte';

  @override
  String get walletTypeCreditSubtitle =>
      'Behalte Limit, offenen Betrag und Fälligkeit im Blick';

  @override
  String get creditLimit => 'Kreditlimit';

  @override
  String get creditOwed => 'Offener Betrag';

  @override
  String get creditOwedAtStart => 'Anfänglich offener Betrag';

  @override
  String get creditOwedHelp =>
      'Gib den Betrag deiner letzten Abrechnung ein. Jede Ausgabe mit der Karte erhöht den offenen Betrag, Umbuchungen auf die Karte tilgen ihn.';

  @override
  String get creditAvailable => 'Verfügbarer Kredit';

  @override
  String get statementDay => 'Abrechnungstag';

  @override
  String get paymentDueDay => 'Zahlungstag';

  @override
  String dayOfEveryMonth(int day) {
    return 'Am $day. jedes Monats';
  }

  @override
  String get dayOfMonthNote =>
      'In Monaten ohne diesen Tag gilt der letzte Tag des Monats.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days Tagen',
      one: 'morgen',
      zero: 'heute',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'fällig in $days Tagen',
      one: 'morgen fällig',
      zero: 'heute fällig',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Du schuldest $amount';
  }

  @override
  String get nextDueDate => 'Nächste Fälligkeit';

  @override
  String get payCredit => 'Karte ausgleichen';

  @override
  String get archived => 'Archiviert';

  @override
  String get archiveWallet => 'Wallet archivieren';

  @override
  String get unarchiveWallet => 'Diese Wallet wieder nutzen';

  @override
  String archiveWalletTitle(String name) {
    return 'Wallet $name archivieren?';
  }

  @override
  String get archiveWalletMessage =>
      'Die Wallet verschwindet aus den Auswahllisten und zählt nicht mehr zum Gesamtsaldo. Frühere Buchungen bleiben in Haushaltsbuch und Berichten.\n\nWiederkehrende Buchungen dieser Wallet werden ausgeschaltet. Wenn du die Wallet wieder nutzt, musst du sie selbst wieder einschalten.';

  @override
  String get archivedWalletNote =>
      'Diese Wallet ist archiviert, du kannst daher keine Buchungen hinzufügen.';

  @override
  String get walletEditHint =>
      'Ziehe am Griff links, um zu sortieren. Schalte eine Wallet aus, damit sie nicht zur Gesamtsumme zählt.';

  @override
  String get walletCategories => 'Kategorien der Wallet';

  @override
  String get walletCategoriesAll => 'Alle Kategorien aktiv';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien',
      one: '$count Kategorie',
    );
    return '$_temp0 ausgeschaltet';
  }

  @override
  String get walletCategoriesHelp =>
      'Ausgeschaltete Kategorien erscheinen nicht mehr, wenn du dieser Wallet eine Buchung hinzufügst. Frühere Buchungen und Berichte ändern sich nicht.';

  @override
  String get turnAllOn => 'Alle einschalten';

  @override
  String get turnAllOff => 'Alle ausschalten';

  @override
  String get categoryWallets => 'Wallets mit dieser Kategorie';

  @override
  String get categoryWalletsHelp =>
      'Schalte sie für eine Wallet aus, und die Kategorie erscheint dort beim Hinzufügen einer Buchung nicht mehr. Frühere Buchungen und Berichte ändern sich nicht.';

  @override
  String get mergeCategory => 'Mit anderer zusammenführen';

  @override
  String get mergeAction => 'Zusammenführen';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '$source mit $target zusammenführen?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen wechseln',
      one: '$count Buchung wechselt',
    );
    return '$_temp0 zu $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Unterkategorien wechseln',
      one: '$count Unterkategorie wechselt',
    );
    return '$_temp0 zu $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Budgets wechseln',
      one: '$count Budget wechselt',
    );
    return '$_temp0 zu $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Budgets werden',
      one: '$count Budget wird',
    );
    return '$_temp0 entfernt, weil $target für diesen Zeitraum schon eins hat.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Die Kategorie $source wird gelöscht. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get noMergeTarget =>
      'Es gibt keine andere Kategorie derselben Art zum Zusammenführen.';

  @override
  String get sortCategories => 'Sortieren';

  @override
  String get sortByName => 'Nach Name';

  @override
  String get sortByFrequency => 'Meistgenutzt';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Buchungen',
      one: '$countString Buchung',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo am Tagesende';

  @override
  String get viewMode => 'Anzeigen als';

  @override
  String get viewByTransaction => 'Nach Buchung';

  @override
  String get viewByCategory => 'Nach Kategorie';

  @override
  String get viewCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Buchungskalender';

  @override
  String get calendarDayEmpty => 'Keine Buchungen an diesem Tag.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Die Tagesfelder zeigen nur $currency. Tippe auf einen Tag, um alle Buchungen zu sehen.';
  }

  @override
  String get advancedSearch => 'Erweiterte Suche';

  @override
  String get searchResults => 'Suchergebnisse';

  @override
  String get searchResetFilters => 'Zurücksetzen';

  @override
  String get allCategoriesOption => 'Alle Kategorien';

  @override
  String get amountFrom => 'Betrag von';

  @override
  String get amountTo => 'Betrag bis';

  @override
  String get anyDate => 'Beliebig';

  @override
  String get amountRangeInvalid =>
      'Der kleinere Betrag darf den größeren nicht übersteigen.';

  @override
  String get searchNothingFound =>
      'Keine passenden Buchungen. Versuche es mit weniger Kriterien.';

  @override
  String get searchTotalsNote =>
      'Geldeingang und Geldausgang enthalten keine Umbuchungen, Saldoanpassungen und aus Berichten ausgeschlossenen Buchungen.';

  @override
  String get duplicateTitle => 'Buchung duplizieren';

  @override
  String get duplicateNotCopied =>
      'Fotos und Fälligkeitsdatum werden nicht kopiert.';

  @override
  String get duplicateEditFirst => 'Vor dem Speichern bearbeiten';

  @override
  String get duplicateDone => 'Buchung dupliziert';

  @override
  String duplicateDoneOn(String date) {
    return 'Die neue Buchung ist auf $date datiert.';
  }

  @override
  String get viewAction => 'Ansehen';

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get photos => 'Fotos';

  @override
  String photosHelp(int max) {
    return 'Belege, Rechnungen... bis zu $max Fotos.';
  }

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get chooseFromLibrary => 'Aus Galerie wählen';

  @override
  String get photoOpenFailed =>
      'Kamera oder Galerie konnte nicht geöffnet werden. Prüfe die App-Berechtigungen in den Geräteeinstellungen.';

  @override
  String photoUnsupported(int size) {
    return 'Dieses Foto kann nicht verwendet werden. Wähle ein JPG, PNG oder WebP unter $size MB.';
  }

  @override
  String get photoLoadFailed => 'Foto nicht geladen';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Budget umfasst';

  @override
  String get budgetScopeTotalHelp => 'Alle Ausgaben im Zeitraum';

  @override
  String get budgetScopeCategoriesHelp =>
      'Eine oder mehrere Kategorien mit gemeinsamem Limit';

  @override
  String get remainingCategories => 'Übrige Kategorien';

  @override
  String get budgetScopeRemainingHelp =>
      'Ausgaben in Kategorien ohne eigenes Budget für denselben Zeitraum';

  @override
  String doneWithCount(int count) {
    return 'Fertig ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Enthalten in $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Das Budget „$name“ existiert bereits für $range. Bearbeite es oder wähle andere Kategorien oder einen anderen Zeitraum.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names und $count weitere';
  }

  @override
  String get finishedBudgets => 'Abgelaufene Budgets';

  @override
  String get noFinishedBudgets =>
      'Noch keine abgelaufenen Budgets. Budgets erscheinen hier, sobald ihr Zeitraum endet.';

  @override
  String get firstDayOfMonthLabel => 'Erster Tag des Monats';

  @override
  String get firstDayOfMonthHelp =>
      'Wähle deinen Zahltag, damit „Dieser Monat“ von diesem Tag bis zum Tag davor im nächsten Monat läuft. Gilt für Übersicht, Buchungen, Berichte und neue Budgets auf diesem Gerät. Bestehende Budgets behalten ihren Zeitraum.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Durchschnitt der letzten $count Monate',
      one: 'Durchschnitt des letzten Monats',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Vorheriger Monat';

  @override
  String get byMemberTitle => 'Nach Mitglied';

  @override
  String get byMemberMe => 'Du';

  @override
  String get bills => 'Rechnungen';

  @override
  String get billAdd => 'Rechnung hinzufügen';

  @override
  String get billEdit => 'Rechnung bearbeiten';

  @override
  String get billEmpty => 'Noch keine Rechnungen';

  @override
  String get billExplanation =>
      'Strom, Wasser, Internet, Studiengebühren... Du wirst erinnert, wenn eine Rechnung fällig ist. Erfasst wird sie erst, wenn du auf „Bezahlen“ tippst.';

  @override
  String get billOverdue => 'Überfällig';

  @override
  String get billDueSoon => 'In den nächsten 7 Tagen fällig';

  @override
  String get billLater => 'Bevorstehend';

  @override
  String get billFinished => 'Beendet';

  @override
  String get billPay => 'Bezahlen';

  @override
  String get billSkip => 'Diesen Zeitraum überspringen';

  @override
  String billSkipTitle(String date) {
    return 'Zeitraum $date überspringen?';
  }

  @override
  String get billSkipMessage =>
      'Die Rechnung springt zum nächsten Zeitraum, und es wird keine Ausgabe erfasst.';

  @override
  String get billFinish => 'Rechnung beenden';

  @override
  String get billResume => 'Rechnung fortsetzen';

  @override
  String get billDeleteTitle => 'Rechnung löschen?';

  @override
  String billDeleteMessage(String name) {
    return '„$name“ löschen? Bereits erfasste Zahlungen bleiben in deinen Buchungen.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Fällig $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '$days Tag',
    );
    return '$_temp0 überfällig';
  }

  @override
  String billLastPaid(String date) {
    return 'Letzter erledigter Zeitraum: $date';
  }

  @override
  String get billFirstDue => 'Erste Fälligkeit';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Rechnungen',
      one: '$count Rechnung',
    );
    return '$_temp0 zu bezahlen';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, erinnert dich an die Zahlung von $amount ($category) aus $wallet. Den Betrag kannst du bei jeder Zahlung ändern.';
  }

  @override
  String billActionFailed(String message) {
    return 'Das hat nicht geklappt: $message';
  }

  @override
  String get exportFile => 'Als CSV/Excel exportieren';

  @override
  String get exportTitle => 'Buchungen exportieren';

  @override
  String get exportRange => 'Zeitspanne';

  @override
  String get exportAllTime => 'Gesamter Zeitraum';

  @override
  String get exportLastMonth => 'Letzter Monat';

  @override
  String get exportThisYear => 'Dieses Jahr';

  @override
  String get exportCustomRange => 'Benutzerdefiniert';

  @override
  String get exportType => 'Art der Buchung';

  @override
  String get exportAllTypes => 'Alle';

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
      other: '$count Buchungen werden',
      one: '$count Buchung wird',
    );
    return '$_temp0 exportiert.';
  }

  @override
  String get exportNothing => 'Keine Buchungen passen zu dieser Auswahl.';

  @override
  String get exportTypeNote =>
      'Umbuchungen und Saldoanpassungen sind nur bei „Alle“ enthalten.';

  @override
  String get exportOfflineNote =>
      'Du bist offline, die Datei enthält daher nur Daten, die schon auf diesem Gerät sind.';

  @override
  String get exportAction => 'Exportieren';

  @override
  String exportFailed(String message) {
    return 'Export fehlgeschlagen: $message';
  }

  @override
  String get widgetAdd => 'Buchung hinzufügen';

  @override
  String get agree => 'Zustimmen';

  @override
  String get send => 'Senden';

  @override
  String get skip => 'Überspringen';

  @override
  String get viewPlans => 'Tarife ansehen';

  @override
  String get aiUnavailable =>
      'Diese Funktion ist nicht verfügbar. Prüfe deine Verbindung und versuche es später erneut.';

  @override
  String get aiNeedsPremium =>
      'Belegscan und KI-Assistent erfordern den Premium-Tarif.';

  @override
  String get aiConsentTitle => 'Daten an einen KI-Dienst senden';

  @override
  String get aiConsentBody =>
      'Für diese Funktion sendet die App die von dir gescannten Belegfotos, deine Fragen und die zugehörigen Angaben aus deinem Haushaltsbuch (Beträge, Kategorien, Notizen, Wallet-Namen, Namen von Personen, denen du etwas schuldest oder leihst) an den KI-Dienst Claude, betrieben von Anthropic in den USA.\n\nDer App-Server speichert die Unterhaltung nicht. Anthropic kann die Daten bis zu 30 Tage aufbewahren.\n\nDu kannst das jederzeit in den Einstellungen ausschalten.';

  @override
  String get aiConsentSetting => 'Daten an KI senden';

  @override
  String get aiConsentOn => 'Erlaubt';

  @override
  String get aiConsentOff => 'Nicht erlaubt';

  @override
  String get aiConsentRevoke =>
      'Belegscan und Assistent funktionieren erst wieder, wenn du erneut zustimmst.';

  @override
  String get turnOff => 'Ausschalten';

  @override
  String get scanReceipt => 'Beleg scannen';

  @override
  String get readingReceipt => 'Beleg wird gelesen...';

  @override
  String get receiptNoAmount =>
      'Der Betrag auf dem Beleg ist nicht lesbar. Bitte gib ihn selbst ein.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Der Beleg ist in $currency, aber du hast keine $currency-Wallet. Der ursprüngliche Betrag steht in der Notiz; bitte gib den umgerechneten Betrag ein.';
  }

  @override
  String get assistant => 'KI-Assistent';

  @override
  String get assistantIntro =>
      'Frag in einfachen Worten nach deinen Ausgaben. Der Assistent liest nur dein Haushaltsbuch, er fügt nichts hinzu und ändert nichts.';

  @override
  String get assistantSampleTop =>
      'Wofür habe ich diesen Monat am meisten ausgegeben?';

  @override
  String get assistantSampleCompare =>
      'Wo gebe ich mehr aus als letzten Monat?';

  @override
  String get assistantSampleBudget => 'Welche Budgets gehen zur Neige?';

  @override
  String get assistantHint => 'Frage eingeben';

  @override
  String get assistantThinking => 'Dein Haushaltsbuch wird durchgesehen...';

  @override
  String get assistantDisclaimer =>
      'KI kann sich irren. Prüfe wichtige Zahlen nach.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen',
      one: '$count Frage',
    );
    return 'Heute noch $_temp0 übrig.';
  }

  @override
  String get bankInbox => 'Bankbuchungen';

  @override
  String bankItemsWaiting(int count) {
    return '$count Bankbuchungen zu prüfen';
  }

  @override
  String get bankInboxEmpty =>
      'Nichts zu prüfen. Wenn deine Bank Geldein- oder -ausgänge meldet, erscheinen sie hier zur Bestätigung.';

  @override
  String get bankRecord => 'Erfassen';

  @override
  String get bankMaybeRecorded =>
      'In deinem Haushaltsbuch steht an diesem Tag schon derselbe Betrag.';

  @override
  String get bankNeedsVndWallet =>
      'Du brauchst eine VND-Wallet, die noch nicht verknüpft ist.';

  @override
  String get bankReadTitle => 'Bankbenachrichtigungen lesen';

  @override
  String get bankReadSubtitle => 'Wird auf diesem Gerät verarbeitet';

  @override
  String get bankReadDisclosure =>
      'Die App liest Benachrichtigungen von Banking- und E-Wallet-Apps, um Geldein- und -ausgänge zu erkennen, auch wenn die App geschlossen ist.\n\nBenachrichtigungen bleiben auf diesem Gerät und werden nie an den Server gesendet. Die App speichert keine Benachrichtigungen mit OTP-Codes und ignoriert andere Apps.\n\nSchalte auf dem nächsten Bildschirm diese App in der Android-Liste ein.';

  @override
  String get bankReadOffTitle => 'Benachrichtigungen nicht mehr lesen';

  @override
  String get bankReadOffBody =>
      'Einträge aus Benachrichtigungen, die du noch nicht erfasst hast, werden gelöscht. Erfasste Buchungen bleiben.';

  @override
  String get bankLinks => 'Bankverknüpfungen';

  @override
  String get bankLinksSubtitle => 'Buchungen über SePay empfangen';

  @override
  String get bankLinkIntro =>
      'SePay ist ein Dienst, der Saldoänderungen verfolgt. Du eröffnest dort ein Konto und verbindest deine Bank. Diese App fragt nie nach deinem Bankpasswort und sieht es nie.';

  @override
  String get bankLinkAdd => 'Wallet verknüpfen';

  @override
  String get bankLinkPickWallet => 'Wallet für das Bankkonto';

  @override
  String get bankLinkWaiting => 'Noch keine Buchungen empfangen';

  @override
  String bankLinkLast(String date) {
    return 'Zuletzt empfangen: $date';
  }

  @override
  String get bankLinkNewKey => 'Neuer Schlüssel';

  @override
  String get bankLinkNewKeyConfirm =>
      'Der alte Schlüssel funktioniert dann nicht mehr. Füge den neuen Schlüssel in SePay ein, um weiter Buchungen zu empfangen.';

  @override
  String get bankLinkRemove => 'Verknüpfung aufheben';

  @override
  String get bankLinkRemoveConfirm =>
      'Einträge dieser Wallet, die du noch nicht erfasst hast, werden entfernt. Erfasste Buchungen bleiben.';

  @override
  String get bankLinkStep1 =>
      'Erstelle ein Konto auf sepay.vn und füge dein Bankkonto hinzu.';

  @override
  String get bankLinkStep2 =>
      'Öffne WebHooks, füge einen Webhook hinzu und wähle sowohl Geldeingang als auch Geldausgang.';

  @override
  String get bankLinkStep3 =>
      'Füge die Adresse unten als aufzurufende URL ein.';

  @override
  String get bankLinkStep4 =>
      'Wähle die Authentifizierung per API Key und füge den Schlüssel unten ein.';

  @override
  String get bankLinkUrl => 'Webhook-Adresse';

  @override
  String get bankLinkKey => 'Schlüssel';

  @override
  String get bankLinkKeyOnce =>
      'Der Schlüssel wird nur einmal angezeigt. Wer ihn hat, kann falsche Einträge an deine Prüfliste senden. Halte ihn geheim.';

  @override
  String get bankNeedsWallet => 'Dafür brauchst du eine VND-Wallet.';

  @override
  String get errorUnexpected =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get errorTimeout =>
      'Der Server hat zu lange nicht geantwortet. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get errorOffline =>
      'Server nicht erreichbar. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get errorCancelled => 'Die Anfrage wurde abgebrochen.';

  @override
  String get errorInsecure => 'Die Verbindung zum Server ist nicht sicher.';

  @override
  String get errorDeviceLimit =>
      'Du hast das Gerätelimit deines Tarifs erreicht.';

  @override
  String get errorBadRequest => 'Einige Angaben sind ungültig.';

  @override
  String get errorSessionExpired =>
      'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.';

  @override
  String get errorForbidden => 'Du hast dafür keine Berechtigung.';

  @override
  String get errorNotFound => 'Nichts gefunden.';

  @override
  String get errorConflict => 'Das gibt es bereits.';

  @override
  String get errorServer =>
      'Der Server hat ein Problem. Bitte versuche es später erneut.';

  @override
  String get typeDebt => 'Darlehen';

  @override
  String get typeTransferOut => 'Ausgehende Umbuchung';

  @override
  String get typeTransferIn => 'Eingehende Umbuchung';

  @override
  String get transferInTitle => 'Umbuchung erhalten';

  @override
  String transferTo(String wallet) {
    return 'An $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Von $wallet';
  }

  @override
  String get periodFuture => 'Bevorstehend';

  @override
  String get periodThisQuarter => 'Dieses Quartal';

  @override
  String get periodLastQuarter => 'Letztes Quartal';

  @override
  String get periodLastYear => 'Letztes Jahr';

  @override
  String get modeDay => 'Nach Tag';

  @override
  String get modeWeek => 'Nach Woche';

  @override
  String get modeMonth => 'Nach Monat';

  @override
  String get modeQuarter => 'Nach Quartal';

  @override
  String get modeYear => 'Nach Jahr';

  @override
  String get modeCustom => 'Eigener Zeitraum';

  @override
  String get periodAll => 'Gesamter Zeitraum';

  @override
  String get freqDaily => 'Täglich';

  @override
  String get freqWeekly => 'Wöchentlich';

  @override
  String get freqBiweekly => 'Alle zwei Wochen';

  @override
  String get freqMonthly => 'Monatlich';

  @override
  String get freqQuarterly => 'Vierteljährlich';

  @override
  String get freqYearly => 'Jährlich';

  @override
  String get reminderTypeGoal => 'Ziel';

  @override
  String get unknownDevice => 'Unbenanntes Gerät';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor $count Tag',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Monaten',
      one: 'vor $count Monat',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Bankkonto';

  @override
  String get walletTypeSavingsLabel => 'Erspartes';

  @override
  String get allWalletsScope => 'Alle Wallets';

  @override
  String get transactionsLoadFailed => 'Buchungen konnten nicht geladen werden';

  @override
  String get notificationChannel => 'Benachrichtigungen';

  @override
  String get notificationsTitle => 'Benachrichtigungen';

  @override
  String get noNotificationsYet => 'Noch keine Benachrichtigungen';

  @override
  String get notificationsExplanation =>
      'Hier erscheinen Erinnerungen, Rechnungen, Budgets und Änderungen in geteilten Wallets.';

  @override
  String get couldNotLoadNotifications =>
      'Benachrichtigungen konnten nicht geladen werden';

  @override
  String get unreadLabel => 'Ungelesen';

  @override
  String get csvType => 'Art';

  @override
  String get csvCurrency => 'Währung';

  @override
  String get importBadDate => 'Datum nicht lesbar';

  @override
  String get importBadAmount => 'Betrag nicht lesbar';

  @override
  String get importZeroAmount => 'Der Betrag ist 0';

  @override
  String get importAmountTooLarge => 'Der Betrag ist zu groß';

  @override
  String get importEmptyFile => 'Die Datei ist leer.';

  @override
  String get importFileTooLarge =>
      'Die Datei ist zu groß (höchstens 10 MB). Teile sie in kleinere Dateien auf.';

  @override
  String get importNoData => 'Die Datei enthält keine Daten.';

  @override
  String get importBadEncoding =>
      'Der Text in dieser Datei ist nicht lesbar. Speichere sie erneut als .xlsx oder „CSV UTF-8“.';

  @override
  String get importOldExcel =>
      'Alte Excel-Dateien (.xls) und passwortgeschützte Dateien können nicht gelesen werden. Öffne die Datei in Excel und speichere sie als .xlsx oder .csv.';

  @override
  String get importBadExcel =>
      'Diese Excel-Datei ist nicht lesbar. Öffne sie in Excel und speichere sie erneut.';

  @override
  String get importExcelTooLarge =>
      'Die Excel-Datei ist zu groß. Teile sie in kleinere Dateien auf.';

  @override
  String get importExcelNoData => 'Die Excel-Datei enthält keine Daten.';

  @override
  String importColumn(int number) {
    return 'Spalte $number';
  }

  @override
  String get uncategorized => 'Ohne Kategorie';

  @override
  String get importBalanceNote => 'Saldokorrektur für importierte Datei';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from kann nicht in eine $to-Wallet importiert werden';
  }

  @override
  String get categoryInUse =>
      'Diese Kategorie wird verwendet und kann nicht gelöscht werden. Du kannst sie stattdessen ausblenden.';

  @override
  String get categoryPendingSync =>
      'Einige Buchungen dieser Kategorie wurden noch nicht hochgeladen. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get googleNotConfigured =>
      'Die Google-Anmeldung ist im Web nicht eingerichtet.';

  @override
  String get googleNoToken =>
      'Google hat deine Identität nicht bestätigt. Bitte versuche es erneut.';

  @override
  String get reminderNotFound => 'Erinnerung nicht gefunden.';

  @override
  String get recurringNeedsWallet =>
      'Wähle eine Wallet für die wiederkehrende Buchung.';

  @override
  String get recurringNotFound => 'Wiederkehrende Buchung nicht gefunden.';

  @override
  String get walletNotFound => 'Diese Wallet ist nicht auf diesem Gerät.';

  @override
  String get budgetNotFound => 'Dieses Budget ist nicht auf diesem Gerät.';

  @override
  String get perkWallets => 'Wallets';

  @override
  String get perkDevices => 'Geräte';

  @override
  String get perkCategories => 'Eigene Ausgabenkategorien erstellen';

  @override
  String get perkAi => 'Belegscan und KI-Assistent';

  @override
  String get upgradeToPremium => 'Auf Premium upgraden';

  @override
  String get premiumPlan => 'Premium-Tarif';

  @override
  String get purchaseFailed =>
      'Der Kauf konnte nicht abgeschlossen werden. Wenn dir nichts berechnet wurde, versuche es noch einmal.';

  @override
  String get purchasePending =>
      'Google Play wartet auf deine Zahlung. Dein Tarif wird aktiviert, sobald sie eingegangen ist.';

  @override
  String get purchaseNotConfirmed =>
      'Der Server ist nicht erreichbar. Wenn du schon bezahlt hast, wird dein Tarif aktiviert, sobald du wieder online bist.';

  @override
  String get noPurchaseToRestore =>
      'Für dieses Google-Konto wurde kein gekaufter Tarif gefunden.';

  @override
  String get subscribePlan => 'Abonnieren';

  @override
  String pricePerMonth(String price) {
    return '$price pro Monat';
  }

  @override
  String pricePerYear(String price) {
    return '$price pro Jahr';
  }

  @override
  String get planAutoRenews =>
      'Dein Tarif verlängert sich über Google Play automatisch, bis du kündigst. Du kannst jederzeit in Google Play kündigen.';

  @override
  String get restorePurchase => 'Kauf wiederherstellen';

  @override
  String get manageInGooglePlay => 'Tarif in Google Play verwalten';

  @override
  String get changePlan => 'Tarif wechseln';

  @override
  String get changePlanNote =>
      'Google Play berechnet den neuen Tarif sofort und rechnet die Restzeit deines aktuellen Tarifs an. Dein aktueller Tarif verlängert sich nicht mehr.';

  @override
  String get planOnOtherGoogleAccount =>
      'Dein aktueller Tarif gehört nicht zu diesem Google-Konto. Wechsle zu dem Google-Konto, mit dem du ihn gekauft hast, und versuche es noch einmal.';

  @override
  String get deleteAccountKeepsPlan =>
      'Wenn du dein Konto löschst, wird dein Tarif bei Google Play nicht gekündigt. Kündige ihn zuerst dort, damit dir nichts mehr berechnet wird.';
}
