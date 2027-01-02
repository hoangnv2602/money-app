// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Witaj ponownie';

  @override
  String get loginCreateAccount => 'Utwórz nowe konto';

  @override
  String get loginSubtitleLogin => 'Zaloguj się, aby zarządzać finansami';

  @override
  String get loginSubtitleRegister => 'Zarejestruj się, aby zacząć';

  @override
  String get fullName => 'Imię i nazwisko';

  @override
  String get pleaseEnterFullName => 'Podaj imię i nazwisko';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Podaj e-mail';

  @override
  String get pleaseEnterValidEmail => 'Podaj prawidłowy e-mail';

  @override
  String get password => 'Hasło';

  @override
  String get pleaseEnterPassword => 'Podaj hasło';

  @override
  String get passwordTooShort => 'Hasło musi mieć co najmniej 6 znaków';

  @override
  String get login => 'Zaloguj się';

  @override
  String get createAccount => 'Utwórz konto';

  @override
  String get or => 'Lub';

  @override
  String get continueWithGoogle => 'Kontynuuj z Google';

  @override
  String get noAccountYetRegister => 'Nie masz konta? Zarejestruj się';

  @override
  String get alreadyHaveAccountLogin => 'Masz już konto? Zaloguj się';

  @override
  String get language => 'Język';

  @override
  String get chooseLanguage => 'Wybierz język';

  @override
  String get chooseWallet => 'Wybierz portfel';

  @override
  String get noWalletsYetCreateOne =>
      'Nie masz jeszcze portfeli. Najpierw utwórz portfel!';

  @override
  String get note => 'Notatka';

  @override
  String get enterNote => 'Wpisz notatkę';

  @override
  String get chooseCategory => 'Wybierz kategorię';

  @override
  String get tabExpense => 'Wydatki';

  @override
  String get tabIncome => 'Przychody';

  @override
  String get tabDebt => 'Długi';

  @override
  String get otherGroup => 'Inne';

  @override
  String get noCategoriesForThisType => 'Brak kategorii tego typu';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Brak kategorii pasujących do „$keyword”';
  }

  @override
  String get search => 'Szukaj';

  @override
  String get account => 'Konto';

  @override
  String get reload => 'Odśwież';

  @override
  String get manageAccount => 'Zarządzaj kontem';

  @override
  String get savingsGoals => 'Cele oszczędnościowe';

  @override
  String get reminders => 'Przypomnienia';

  @override
  String get loggedInDevices => 'Zalogowane urządzenia';

  @override
  String get changePassword => 'Zmień hasło';

  @override
  String get theme => 'Motyw';

  @override
  String get themeLight => 'Jasny';

  @override
  String get support => 'Pomoc';

  @override
  String get aboutUs => 'O aplikacji';

  @override
  String get logout => 'Wyloguj się';

  @override
  String appVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get defaultUserName => 'Użytkownik';

  @override
  String get freeAccountUpgrade => 'Konto darmowe';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · do $until';
  }

  @override
  String get myWallets => 'Moje portfele';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portfela',
      many: '$count portfeli',
      few: '$count portfele',
      one: '$count portfel',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informacje o koncie';

  @override
  String fullNameValue(String name) {
    return 'Imię i nazwisko: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail: $email';
  }

  @override
  String get close => 'Zamknij';

  @override
  String get currentPassword => 'Obecne hasło';

  @override
  String get newPasswordMinLength => 'Nowe hasło (co najmniej 6 znaków)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Po zmianie możesz wylogować pozostałe zalogowane urządzenia.';

  @override
  String get logoutAllDevicesTitle => 'Wylogować inne urządzenia?';

  @override
  String get logoutAllDevicesQuestion =>
      'Czy chcesz wylogować wszystkie inne zalogowane urządzenia?';

  @override
  String get keepAllDevicesLoggedIn => 'Nie, pozostaw';

  @override
  String get logoutAllDevicesConfirm => 'Wyloguj wszystkie';

  @override
  String get cancel => 'Anuluj';

  @override
  String get change => 'Zmień';

  @override
  String get logoutConfirmMessage => 'Wylogować się na tym urządzeniu?';

  @override
  String get registerTitle => 'Zarejestruj się';

  @override
  String get confirmPassword => 'Potwierdź hasło';

  @override
  String get pleaseConfirmPassword => 'Potwierdź swoje hasło';

  @override
  String get passwordsDoNotMatch => 'Hasła nie są takie same';

  @override
  String get navOverview => 'Przegląd';

  @override
  String get navTransactions => 'Transakcje';

  @override
  String get navBudget => 'Budżet';

  @override
  String get navTransactionSingular => 'Transakcja';

  @override
  String get transfer => 'Przelew';

  @override
  String get recurringShort => 'Cykliczne';

  @override
  String get addNew => 'Dodaj';

  @override
  String get couldNotLoadOverview => 'Nie udało się wczytać przeglądu';

  @override
  String get retry => 'Ponów';

  @override
  String get totalBalance => 'Łączne saldo';

  @override
  String totalBalanceExcluding(int count) {
    return 'Łączne saldo (bez ukrytych portfeli: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'To łączne saldo wszystkich Twoich portfeli.';

  @override
  String viewAllCount(int count) {
    return 'Pokaż wszystkie ($count)';
  }

  @override
  String get noWalletsYet => 'Brak portfeli';

  @override
  String get notEnoughDataThisMonth =>
      'Za mało danych, aby przeanalizować ten miesiąc';

  @override
  String get totalExpense => 'Suma wydatków';

  @override
  String totalSpentValue(String amount) {
    return 'Suma wydatków: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Miesiąc $month/$year';
  }

  @override
  String get average => 'Średnia';

  @override
  String perDayValue(String amount) {
    return '$amount/dzień';
  }

  @override
  String get viewDetails => 'Zobacz szczegóły';

  @override
  String get noPreviousMonthToCompare =>
      'brak poprzedniego miesiąca do porównania';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% względem ostatniego miesiąca';
  }

  @override
  String get spendingInsight => 'Analiza tego miesiąca';

  @override
  String get previousPeriod => 'Poprzedni okres';

  @override
  String get nextPeriod => 'Następny okres';

  @override
  String get choosePeriod => 'Wybierz okres';

  @override
  String get spendingInsightHelpText =>
      'Kategoria, na którą wydajesz najwięcej w tym miesiącu, średnie dzienne wydatki i porównanie z poprzednim miesiącem.';

  @override
  String get reportThisMonth => 'Raport z tego miesiąca';

  @override
  String reportForMonth(int month, int year) {
    return 'Raport za $month/$year';
  }

  @override
  String get viewReport => 'Zobacz raport';

  @override
  String get totalSpentLabel => 'Suma wydatków';

  @override
  String get totalIncome => 'Suma przychodów';

  @override
  String get reportPageTitle => 'Raport';

  @override
  String get netIncomeLabel => 'Bilans';

  @override
  String get viewDetailsAction => 'Zobacz szczegóły';

  @override
  String get netIncomeDetailTitle => 'Szczegóły bilansu';

  @override
  String get expenseDetailTitle => 'Szczegóły wydatków';

  @override
  String get incomeDetailTitle => 'Szczegóły przychodów';

  @override
  String reportExcludedNote(int count) {
    return 'Saldo nie obejmuje portfeli wyłączonych z sumy ($count). Przychody i wydatki nadal obejmują wszystkie portfele.';
  }

  @override
  String get incomeShortLabel => 'Przychody';

  @override
  String get expenseShortLabel => 'Wydatki';

  @override
  String get reportByGroupLabel => 'Raport według grup';

  @override
  String get viewGroupReportAction => 'Zobacz raport według grup';

  @override
  String get debtLabel => 'Długi';

  @override
  String get lendLabel => 'Pożyczanie innym';

  @override
  String get otherShortLabel => 'Inne';

  @override
  String get chooseWalletScopeTitle => 'Wybierz zakres';

  @override
  String get reportHelpMessage =>
      'Dane pochodzą z transakcji zapisanych na tym urządzeniu, dla wybranego wyżej okresu i portfeli. Pożyczone od kogoś pieniądze liczą się jako przychód, a spłaty i pożyczki dla innych jako wydatek, bo zmieniają rzeczywiste saldo portfela.';

  @override
  String get noDataForPeriod => 'Brak transakcji w tym okresie';

  @override
  String get chooseGroupLabel => 'Wybierz grupę';

  @override
  String get chooseGroupToViewReport =>
      'Wybierz grupę, aby zobaczyć jej raport';

  @override
  String get dailyAverageLabel => 'Średnia dzienna';

  @override
  String get compareToThreeMonthsAvgLabel => 'Porównaj ze średnią z 3 miesięcy';

  @override
  String get showAction => 'Pokaż';

  @override
  String get hideAction => 'Ukryj';

  @override
  String get detailsTabLabel => 'Szczegóły';

  @override
  String get trendTabLabel => 'Trend';

  @override
  String get transactionListLink => 'Lista transakcji';

  @override
  String get overspent => 'Przekroczono';

  @override
  String get remainingThisMonth => 'Zostało w tym miesiącu';

  @override
  String get noIncomeRecordedThisMonth => 'Brak przychodów w tym miesiącu';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Wydano $percent% przychodów';
  }

  @override
  String get quickActions => 'Szybkie akcje';

  @override
  String get goals => 'Cele';

  @override
  String get proPlan => 'Plan Pro';

  @override
  String get recentTransactions => 'Ostatnie transakcje';

  @override
  String get viewAll => 'Pokaż wszystkie';

  @override
  String get noTransactionsYet => 'Brak transakcji';

  @override
  String get topSpending => 'Największe wydatki';

  @override
  String get noExpensesThisMonth => 'Brak wydatków w tym miesiącu';

  @override
  String get countedTowardTotal => 'Wliczane do sumy';

  @override
  String get notCountedTowardTotal => 'Niewliczane do sumy';

  @override
  String get done => 'Gotowe';

  @override
  String get edit => 'Edytuj';

  @override
  String get grandTotal => 'Suma całkowita';

  @override
  String get grandTotalHelpText =>
      'Łączne saldo portfeli wliczanych do sumy, bez portfeli oznaczonych jako wyłączone. Portfele w obcych walutach są pokazane osobno, bo aplikacja nie przelicza kursów.';

  @override
  String get addWallet => 'Dodaj portfel';

  @override
  String get linkService => 'Połącz usługę';

  @override
  String deleteWalletTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String get deleteWalletMessage =>
      'Wszystkie transakcje w tym portfelu zostaną usunięte razem z nim i nie będzie można ich przywrócić. Przelewy wysłane już do innych portfeli pozostaną w nich.';

  @override
  String get delete => 'Usuń';

  @override
  String get addWalletTitle => 'Dodaj portfel';

  @override
  String get chooseWalletType => 'Wybierz typ portfela';

  @override
  String get walletTypeCash => 'Gotówka';

  @override
  String get walletTypeCashSubtitle => 'Gotówka pod ręką';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeBankSubtitle => 'Konto bankowe, karta debetowa';

  @override
  String get walletTypeEWallet => 'E-portfel';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Portfel oszczędnościowy';

  @override
  String get walletTypeSavingsSubtitle => 'Oszczędności';

  @override
  String get later => 'Później';

  @override
  String get currencyLabel => 'Waluta';

  @override
  String get currencyListLoadError =>
      'Nie udało się wczytać listy walut. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get linkedBank => 'Połączony bank';

  @override
  String get notLinked => 'Niepołączony';

  @override
  String get noNoteYet => 'Brak notatki';

  @override
  String get excludeFromTotal => 'Wyłącz z sumy';

  @override
  String get excludeFromTotalHelpText =>
      'Nie wliczaj tego portfela do łącznego salda na ekranie głównym';

  @override
  String get action => 'Akcja';

  @override
  String get transferToAnotherWallet => 'Przelej do innego portfela';

  @override
  String get deleteWallet => 'Usuń portfel';

  @override
  String get currencyVnd => 'Dong wietnamski';

  @override
  String get currencyUsd => 'Dolar amerykański';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Nie udało się wczytać celów';

  @override
  String get addGoal => 'Dodaj cel';

  @override
  String get noGoalsYet => 'Brak celów';

  @override
  String get goalExplanation =>
      'Cel to portfel oszczędnościowy z ustaloną kwotą docelową. Gdy wpłacasz do niego pieniądze, postęp rośnie automatycznie.';

  @override
  String get createGoal => 'Utwórz cel';

  @override
  String get goalReached => 'Cel osiągnięty 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'brakuje $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return '$_temp0 po terminie';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostało $days dnia',
      many: 'Zostało $days dni',
      few: 'Zostały $days dni',
      one: 'Został $days dzień',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'potrzeba $amount/mies.';
  }

  @override
  String get goalStatusCompleted => 'Ukończone';

  @override
  String get goalStatusOverdue => 'Po terminie';

  @override
  String get goalStatusInProgress => 'W toku';

  @override
  String get editWallet => 'Edytuj portfel';

  @override
  String addWalletTypeTitle(String type) {
    return 'Dodaj: $type';
  }

  @override
  String get walletName => 'Nazwa portfela';

  @override
  String get walletNameHint => 'np. Gotówka';

  @override
  String get currentAmount => 'Obecna kwota';

  @override
  String get initialBalance => 'Saldo początkowe';

  @override
  String get chooseBank => 'Wybierz bank';

  @override
  String get goalTarget => 'Cel';

  @override
  String get endDate => 'Data końcowa';

  @override
  String get noDeadlineSet => 'Brak terminu';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Nie wliczaj tego portfela do łącznego salda';

  @override
  String get save => 'Zapisz';

  @override
  String get keypadDone => 'GOTOWE';

  @override
  String get needAtLeastTwoWallets =>
      'Do przelewu potrzebne są co najmniej 2 portfele.\nNajpierw utwórz kolejny portfel.';

  @override
  String get fromWallet => 'Z portfela';

  @override
  String get transferFromWalletTitle => 'Przelej z portfela';

  @override
  String get toWallet => 'Do portfela';

  @override
  String get transferToWalletTitle => 'Przelej do portfela';

  @override
  String get transferAmount => 'Kwota przelewu';

  @override
  String get receivedAmount => 'Kwota otrzymana';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Portfele mają różne waluty ($from → $to), więc musisz podać faktycznie otrzymaną kwotę.';
  }

  @override
  String get transferDate => 'Data przelewu';

  @override
  String get afterTransfer => 'Po przelewie';

  @override
  String get balanceAdjustmentTitle => 'Skoryguj saldo';

  @override
  String get currentBalanceLabel => 'Obecne saldo';

  @override
  String get actualBalanceLabel => 'Rzeczywiste saldo';

  @override
  String get chooseWalletToAdjustTitle => 'Wybierz portfel do korekty';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Saldo już się zgadza, korekta nie jest potrzebna.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Saldo wzrośnie o $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Saldo zmniejszy się o $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo skorygowane';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Nie udało się skorygować salda: $message';
  }

  @override
  String get duplicate => 'Duplikuj';

  @override
  String get deleteTransactionAction => 'Usuń transakcję';

  @override
  String get deleteTransferConfirmMessage =>
      'Usunąć ten przelew? Zostaną usunięte obie strony w obu portfelach.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Usunąć „$title”? Saldo portfela zostanie przeliczone.';
  }

  @override
  String get editTransaction => 'Edytuj transakcję';

  @override
  String get addTransaction => 'Dodaj transakcję';

  @override
  String get chooseAccount => 'Wybierz portfel';

  @override
  String get amount => 'Kwota';

  @override
  String get category => 'Kategoria';

  @override
  String get allWallets => 'Wszystkie portfele';

  @override
  String get selectedWalletFallback => 'Wybrany portfel';

  @override
  String get searchTransactionsTooltip => 'Szukaj transakcji';

  @override
  String get searchByNameNoteCategoryHint =>
      'Szukaj po nazwie, notatce, kategorii';

  @override
  String get closeSearchTooltip => 'Zamknij wyszukiwanie';

  @override
  String get optionsTooltip => 'Opcje';

  @override
  String get fromDate => 'Od dnia';

  @override
  String get toDate => 'Do dnia';

  @override
  String get moneyIn => 'Wpływy';

  @override
  String get moneyOut => 'Wypływy';

  @override
  String get walletTransferRow => 'Przelew między portfelami';

  @override
  String get transferMovedInsideTooltip =>
      'Pieniądze przeniesione między Twoimi portfelami.\nTo nie przychód ani wydatek, więc nie są wliczane w dwóch wierszach powyżej.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Pieniądze przelane z innego Twojego portfela.\nTo nie przychód ani wydatek, więc nie są wliczane w dwóch wierszach powyżej.';

  @override
  String get balanceAdjustmentRow => 'Korekta salda';

  @override
  String get balanceAdjustmentTooltip =>
      'Saldo portfela zostało wyrównane do stanu rzeczywistego.\nTo nie przychód ani wydatek, więc nie jest wliczane w dwóch wierszach powyżej.';

  @override
  String get viewByGroupMenuItem => 'Widok według grup';

  @override
  String get bulkDeleteMenuItem => 'Usuń wiele transakcji';

  @override
  String get adjustBalanceMenuItem => 'Skoryguj saldo';

  @override
  String get syncWalletMenuItem => 'Synchronizuj portfel';

  @override
  String get syncWalletSuccessLog => 'Zsynchronizowano';

  @override
  String syncWalletFailedLog(String message) {
    return 'Synchronizacja nie powiodła się: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Anuluj wybór';

  @override
  String get deleteSelectedAction => 'Usuń';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcję',
    );
    return 'Usunąć $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Salda portfeli zostaną przeliczone. Usunięcie przelewu usunie też jego drugą stronę w drugim portfelu.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Nie udało się usunąć transakcji ($failed/$total): $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcję',
    );
    return 'Usunięto $_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Wybierz wiele';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Brak wczytanych transakcji pasujących do „$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Wczytane transakcje pasujące do „$keyword”: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Uwzględniono tylko transakcje w $currency. Portfele w $walletNames nie są tu doliczane.';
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
      other: '$count ukrytego portfela',
      many: '$count ukrytych portfeli',
      few: '$count ukryte portfele',
      one: '$count ukryty portfel',
    );
    return 'Saldo (w tym $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Nie udało się wczytać transakcji';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Brak transakcji w „$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Brak transakcji pasujących do „$keyword”';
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
    return 'Pokazano wszystkie transakcje: $count';
  }

  @override
  String get noWalletsShort => 'Brak portfeli';

  @override
  String get allWalletsSubtitle =>
      'Połącz transakcje ze wszystkich własnych portfeli';

  @override
  String get budgetTitle => 'Budżet';

  @override
  String get previousMonth => 'Poprzedni miesiąc';

  @override
  String get nextMonth => 'Następny miesiąc';

  @override
  String monthSlashYear(int month, int year) {
    return 'Miesiąc $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Nie udało się wczytać budżetów';

  @override
  String get noBudgetsYet => 'Brak budżetów';

  @override
  String get createBudgetToTrackSpending =>
      'Utwórz budżet, aby śledzić wydatki';

  @override
  String get createBudget => 'Utwórz budżet';

  @override
  String get spentLabel => 'Wydano';

  @override
  String get overLimit => 'Ponad budżet';

  @override
  String get remaining => 'Zostało';

  @override
  String get deleteBudgetTitle => 'Usuń budżet';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Usunąć limit „$name”?';
  }

  @override
  String get overallTotal => 'Budżet ogólny';

  @override
  String get editBudget => 'Edytuj budżet';

  @override
  String get addBudget => 'Dodaj budżet';

  @override
  String get lockedFieldsNote =>
      'Po utworzeniu nie można zmienić kategorii ani okresu. Aby je zmienić, usuń ten budżet i utwórz nowy.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Budżet ogólny na okres $range już istnieje. Edytuj go zamiast tworzyć nowy.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Budżet kategorii $category już pokrywa się z okresem $range.';
  }

  @override
  String get budgetCalculationTitle => 'Jak liczony jest budżet';

  @override
  String get budgetCalculationExplanation =>
      'Do wydanej kwoty wliczają się tylko wydatki z danego okresu, z portfeli w tej samej walucie. Transakcje zapisane z góry na następny okres nie są jeszcze liczone. Każda kategoria może mieć tylko jeden budżet na okres, a okresy nie mogą się nakładać.';

  @override
  String get periodTypeLabel => 'Typ okresu';

  @override
  String get choosePeriodType => 'Wybierz typ okresu';

  @override
  String get periodTypeDay => 'Dzień';

  @override
  String get periodTypeWeek => 'Tydzień';

  @override
  String get periodTypeMonth => 'Miesiąc';

  @override
  String get periodTypeQuarter => 'Kwartał';

  @override
  String get periodTypeYear => 'Rok';

  @override
  String get periodTypeAll => 'Wszystko';

  @override
  String get periodTypeCustom => 'Własny';

  @override
  String get timeRangeSheetTitle => 'Zakres czasu';

  @override
  String get periodAppliedLabel => 'Okres obowiązywania';

  @override
  String get customStartDateLabel => 'Od';

  @override
  String get customEndDateLabel => 'Do';

  @override
  String get repeatBudgetLabel => 'Powtarzaj';

  @override
  String get repeatBudgetHelpText =>
      'Po zakończeniu okresu automatycznie powstanie następny o tej samej długości i z tym samym limitem.';

  @override
  String get editRecurringTransactionTitle => 'Edytuj transakcję cykliczną';

  @override
  String get recurringTransactionTitle => 'Transakcja cykliczna';

  @override
  String get descriptionLabel => 'Opis';

  @override
  String get walletLabel => 'Portfel';

  @override
  String get loadingEllipsis => 'Wczytywanie...';

  @override
  String get repeatLabel => 'Powtarzaj';

  @override
  String get startFrom => 'Początek';

  @override
  String get endLabel => 'Koniec';

  @override
  String get noLimit => 'Bez limitu';

  @override
  String get dayOfMonthLabel => 'Dzień miesiąca';

  @override
  String followStartDate(int day) {
    return 'Taki jak data początkowa ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Dzień $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' dnia $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, automatycznie zapisuje $amount ($category) w portfelu $wallet.';
  }

  @override
  String get couldNotLoadList => 'Nie udało się wczytać listy';

  @override
  String get addRule => 'Dodaj regułę';

  @override
  String get noRecurringTransactionsYet => 'Brak transakcji cyklicznych';

  @override
  String get recurringTransactionExplanation =>
      'Utwórz reguły dla powtarzających się pozycji, takich jak czynsz, pensja czy subskrypcje. Aplikacja zapisze transakcję automatycznie w terminie.';

  @override
  String nextOccurrence(String date) {
    return 'Następna: $date';
  }

  @override
  String get paused => 'Wstrzymane';

  @override
  String get holdToDelete => 'Przytrzymaj, aby usunąć';

  @override
  String get deleteRuleTitle => 'Usuń regułę';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Usunąć „$description”? Utworzone już transakcje zostaną zachowane.';
  }

  @override
  String get editReminder => 'Edytuj przypomnienie';

  @override
  String get newReminder => 'Nowe przypomnienie';

  @override
  String get whatToRemind => 'O czym przypomnieć';

  @override
  String get whatToRemindHint => 'Np. Zapłacić czynsz';

  @override
  String get reminderTypeLabel => 'Typ przypomnienia';

  @override
  String get typeBill => 'Rachunek';

  @override
  String get typeCustom => 'Własny';

  @override
  String get reminderDateLabel => 'Data przypomnienia';

  @override
  String get reminderTimeLabel => 'Godzina przypomnienia';

  @override
  String get relatedBudgetLabel => 'Powiązany budżet';

  @override
  String get relatedGoalLabel => 'Powiązany cel';

  @override
  String get notAttached => 'Brak powiązania';

  @override
  String get reminderHintText =>
      'Telefon pokaże powiadomienie o wybranej godzinie, nawet gdy jesteś offline.';

  @override
  String get noBudgetsToAttach => 'Brak budżetów do powiązania.';

  @override
  String get noGoalsToAttach => 'Brak celów do powiązania.';

  @override
  String get reminderHintWeb =>
      'Wersja webowa nie wysyła powiadomień, więc zaglądaj do Przypomnień, aby sprawdzić terminy. Aby dostawać powiadomienia na czas, korzystaj z aplikacji na telefonie.';

  @override
  String get remindersTitle => 'Przypomnienia';

  @override
  String get couldNotLoadReminders => 'Nie udało się wczytać przypomnień';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Do zrobienia';

  @override
  String get doneSection => 'Gotowe';

  @override
  String get addReminder => 'Dodaj przypomnienie';

  @override
  String get noRemindersYet => 'Brak przypomnień';

  @override
  String get reminderListExplanation =>
      'Pilnuj terminów, takich jak czynsz, długi czy przegląd budżetu, żeby nic Ci nie umknęło.';

  @override
  String get unmark => 'Cofnij oznaczenie';

  @override
  String get markDone => 'Oznacz jako zrobione';

  @override
  String get holdToDeleteMultiline => 'Przytrzymaj,\naby usunąć';

  @override
  String dueNow(String time) {
    return 'Termin teraz — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return '$_temp0 po terminie — $time';
  }

  @override
  String todayAt(String time) {
    return 'Dzisiaj $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Jutro $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostało $days dnia',
      many: 'Zostało $days dni',
      few: 'Zostały $days dni',
      one: 'Został $days dzień',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Usuń przypomnienie';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Usunąć „$title”?';
  }

  @override
  String get upgradePlanPageTitle => 'Ulepsz plan';

  @override
  String get upgradeAccountHeading => 'Ulepsz konto';

  @override
  String get inUse => 'W użyciu';

  @override
  String expiresOn(String date) {
    return 'Wygasa $date';
  }

  @override
  String get logoutDeviceTooltip => 'Wyloguj to urządzenie';

  @override
  String get logoutDeviceTitle => 'Wylogować to urządzenie?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'Urządzenie $deviceName zostanie wylogowane i trzeba będzie zalogować się na nim ponownie.\n\nTwoje dane są bezpieczne: portfele, transakcje i budżety pozostają na serwerze.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Urządzenia w użyciu: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Osiągnięto limit. Wyloguj jedno urządzenie, zanim dodasz nowe.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max portfela',
      many: '$max portfeli',
      few: '$max portfele',
      one: '$max portfel',
    );
    return 'Plan darmowy pozwala na maks. $_temp0. Aby utworzyć więcej, potrzebujesz Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'W planie darmowym nie można tworzyć kategorii wydatków. Nadal możesz używać wbudowanych.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'W planie darmowym nie można tworzyć kategorii wydatków. Wybierz wbudowaną kategorię dla: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Maksymalna liczba urządzeń zależy od Twojego planu.';

  @override
  String get deviceCalculationTitle => 'Jak liczone są urządzenia';

  @override
  String get deviceCalculationExplanation =>
      'Każde urządzenie liczy się raz, nawet przy wielu logowaniach. Wylogowanie od razu zwalnia miejsce. Ponowna instalacja aplikacji liczy się jako nowe urządzenie.';

  @override
  String get noDevicesRecordedYet => 'Brak zapisanych urządzeń';

  @override
  String get pullToReloadHint =>
      'Pociągnij w dół, aby odświeżyć. Jeśli lista nadal jest pusta, zaloguj się ponownie.';

  @override
  String get currentDeviceBadge => 'To urządzenie';

  @override
  String lastActive(String label) {
    return 'Aktywność: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices urządzenia',
      many: '$maxDevices urządzeń',
      few: '$maxDevices urządzenia',
      one: '$maxDevices urządzenie',
    );
    return 'Osiągnięto limit: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Wybierz urządzenie do wylogowania, a to zostanie zalogowane.';

  @override
  String get phoneNumberLabel => 'Numer telefonu';

  @override
  String get phoneNumberHint => 'Np. 0912345678';

  @override
  String get dateOfBirthLabel => 'Data urodzenia';

  @override
  String get notSetYet => 'Nie ustawiono';

  @override
  String get addressLabel => 'Adres';

  @override
  String get addressHint => 'Np. ul. Długa 1, Warszawa';

  @override
  String get convertCurrencyTooltip => 'Przelicz z innej waluty';

  @override
  String get convertCurrencyTitle => 'Przelicz walutę';

  @override
  String get convertFromLabel => 'Od';

  @override
  String get convertAmountHint => 'Wpisz kwotę';

  @override
  String get applyAction => 'Zastosuj';

  @override
  String get checkRateAction => 'Sprawdź kurs';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Przeliczono z $amount po kursie orientacyjnym.';
  }

  @override
  String get convertHelperNote =>
      'To tylko podpowiedź przy wpisywaniu kwoty. Nie zmienia automatycznie sald ani sum.';

  @override
  String get insightWeekTitle => 'Ten tydzień a poprzedni';

  @override
  String get insightMonthTitle => 'Ten miesiąc a poprzedni';

  @override
  String get thisWeekLabel => 'Ten tydzień';

  @override
  String get lastWeekLabel => 'Ostatni tydzień';

  @override
  String get thisMonthLabel => 'Ten miesiąc';

  @override
  String get noPreviousPeriodToCompare => 'Brak danych za poprzedni okres';

  @override
  String get insightHelpText =>
      'Porównuje wpływy i wypływy w dwóch kolejnych okresach. Służy tylko do wglądu, nie wpływa na salda ani zapisane sumy.';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get displaySection => 'Wyświetlanie';

  @override
  String get systemSection => 'System';

  @override
  String get databaseSection => 'Baza danych';

  @override
  String get firstDayOfWeekLabel => 'Pierwszy dzień tygodnia';

  @override
  String get weekdayMonday => 'Poniedziałek';

  @override
  String get weekdaySunday => 'Niedziela';

  @override
  String get moneyDisplayStyleLabel => 'Sposób wyświetlania kwot';

  @override
  String get moneyAbbreviateLabel => 'Skracaj duże kwoty';

  @override
  String get moneyShowCurrencyUnitLabel => 'Pokazuj walutę';

  @override
  String get moneyAlwaysShowDecimalsSection =>
      'Zawsze pokazuj miejsca dziesiętne';

  @override
  String get moneyDecimalSeparatorSection => 'Separator dziesiętny';

  @override
  String get moneyNegativeStyleSection => 'Zapis liczb dodatnich i ujemnych';

  @override
  String get moneyNegativeStyleDefault => 'Kolor domyślny';

  @override
  String get moneyNegativeStyleSign => 'Znak +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Nawiasy ( )';

  @override
  String get dateFormatLabel => 'Format daty';

  @override
  String get overviewDisplayModeLabel => 'Widok przeglądu';

  @override
  String get chooseOverviewDisplayMode => 'Wybierz widok';

  @override
  String get overviewModeMoneyInOut => 'Wpływy/Wypływy';

  @override
  String get overviewModeBalance => 'Saldo początkowe/końcowe';

  @override
  String get openingBalanceLabel => 'Saldo początkowe';

  @override
  String get closingBalanceLabel => 'Saldo końcowe';

  @override
  String get todayAllowance => 'Do wydania dzisiaj';

  @override
  String get todayAllowanceOver => 'Ponad budżet na ten miesiąc';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'zostało $days dnia',
      many: 'zostało $days dni',
      few: 'zostały $days dni',
      one: 'został $days dzień',
    );
    return 'Na podstawie budżetów miesięcznych, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Limity miesięczne';

  @override
  String periodLimitTitle(String period) {
    return 'Limity: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostało $days dnia',
      many: 'Zostało $days dni',
      few: 'Zostały $days dni',
      one: 'Został $days dzień',
    );
    return '$_temp0, $amount dziennie';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostało $days dnia',
      many: 'Zostało $days dni',
      few: 'Zostały $days dni',
      one: 'Został $days dzień',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Miesięcznie';

  @override
  String get budgetGroupOther => 'Inne okresy';

  @override
  String budgetOverBy(String amount) {
    return 'Przekroczono o $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Zostało $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limit $amount';
  }

  @override
  String get budgetProjected => 'Prognoza';

  @override
  String get noBudgetsForFilter => 'Brak budżetów dla tego typu okresu';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Budżet $name: zostało $left, po tej transakcji $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Budżet $name: zostało $left, ta transakcja przekroczy go o $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Budżet $name jest już przekroczony o $over';
  }

  @override
  String get filterAll => 'Wszystko';

  @override
  String get filterExpense => 'Wydatki';

  @override
  String get filterIncome => 'Przychody';

  @override
  String get filterDebt => 'Długi';

  @override
  String get filterTransfer => 'Przelew';

  @override
  String get noTransactionsOfType => 'Brak transakcji tego typu w tym okresie';

  @override
  String get moneyDifference => 'Różnica';

  @override
  String get otherCategory => 'Inne';

  @override
  String get accountGroupMoney => 'Moje pieniądze';

  @override
  String get accountGroupSecurity => 'Bezpieczeństwo i ustawienia';

  @override
  String get freePlanShort => 'Darmowy';

  @override
  String get yesterdayShort => 'Wczoraj';

  @override
  String get todayShort => 'Dzisiaj';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeSystem => 'System';

  @override
  String get forgotPassword => 'Nie pamiętasz hasła?';

  @override
  String get forgotPasswordTitle => 'Odzyskiwanie hasła';

  @override
  String get forgotPasswordIntro =>
      'Podaj e-mail użyty przy rejestracji. Wyślemy Ci link do ustawienia nowego hasła.';

  @override
  String get sendResetLink => 'Wyślij link';

  @override
  String get backToLogin => 'Wróć do logowania';

  @override
  String get resendResetLink => 'Nic nie przyszło? Wyślij ponownie';

  @override
  String get resetLinkSentTitle => 'Sprawdź skrzynkę';

  @override
  String resetLinkSentMessage(String email) {
    return 'Jeśli adres $email jest zarejestrowany, link dotrze w ciągu kilku minut. Sprawdź też folder ze spamem.';
  }

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deleteForever => 'Usuń na zawsze';

  @override
  String get deleteAccountWarningTitle => 'Tego nie można cofnąć';

  @override
  String get deleteAccountWarning =>
      'Wszystkie portfele, transakcje, budżety, cele, przypomnienia i obecny plan zostaną usunięte z serwera i z tego urządzenia. Jeśli chcesz zachować kopię, najpierw wyeksportuj plik CSV.';

  @override
  String get deleteAccountPasswordHint => 'Podaj hasło, aby potwierdzić';

  @override
  String get deleteAccountGoogleHint =>
      'Konto założone przez Google i bez hasła?';

  @override
  String get confirmWithGoogle => 'Potwierdź przez Google';

  @override
  String get deleteAccountConfirmTitle => 'Usunąć to konto?';

  @override
  String get deleteAccountConfirmMessage =>
      'Wszystkie dane zostaną usunięte od razu i nie będzie można ich odzyskać.';

  @override
  String get newCategory => 'Nowa kategoria';

  @override
  String get parentCategoryLabel => 'Kategoria nadrzędna';

  @override
  String get noParentCategory => 'Brak';

  @override
  String get futureTransactionHint =>
      'Zaplanowane: saldo zmieni się dopiero tego dnia.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Obejmuje wydatki w podkategoriach: $names';
  }

  @override
  String get addCategory => 'Dodaj kategorię';

  @override
  String get editCategory => 'Edytuj kategorię';

  @override
  String get categoryNameHint => 'Nazwa kategorii';

  @override
  String get categoryGroupLabel => 'Grupa';

  @override
  String get chooseCategoryGroup => 'Wybierz grupę';

  @override
  String get chooseIcon => 'Wybierz ikonę';

  @override
  String get iconGroupFamily => 'Rodzina';

  @override
  String get iconGroupMoney => 'Pieniądze';

  @override
  String get iconLabel => 'Ikona';

  @override
  String get myCategoriesSection => 'Twoje';

  @override
  String get systemCategoriesSection => 'Wbudowane';

  @override
  String get noCustomCategories =>
      'Nie masz własnych kategorii. Stuknij, aby dodać.';

  @override
  String get categoryHidden => 'Ukryte';

  @override
  String get hideCategory => 'Ukryj';

  @override
  String get showCategory => 'Pokaż ponownie';

  @override
  String deleteCategoryTitle(String name) {
    return 'Usunąć kategorię $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Nie wpłynie to na transakcje ani budżety. Używaną kategorię można tylko ukryć, nie usunąć.';

  @override
  String get accountGroupInfo => 'Informacje';

  @override
  String get contactUs => 'Kontakt';

  @override
  String get registerAgreement =>
      'Tworząc konto, akceptujesz [Warunki korzystania] i [Politykę prywatności].';

  @override
  String get termsOfUse => 'Warunki korzystania';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get openSourceLicenses => 'Licencje open source';

  @override
  String get aboutDescription =>
      'Śledź wydatki, portfele, budżety i cele oszczędnościowe.';

  @override
  String get faqCurrencyQ =>
      'Dlaczego mój portfel w USD nie jest wliczany do sumy?';

  @override
  String get faqCurrencyA =>
      'Każda waluta jest liczona osobno i nigdy nie jest przeliczana. Kursy zmieniają się codziennie, więc wspólna suma nie byłaby prawdziwym saldem.';

  @override
  String get faqFutureQ => 'Czy przyszłe transakcje obciążają budżet?';

  @override
  String get faqFutureA =>
      'Jeszcze nie. Transakcja zapisana z góry liczy się jako wydana dopiero, gdy nadejdzie jej data.';

  @override
  String get faqAllowanceQ => 'Jak obliczane jest „Do wydania dzisiaj”?';

  @override
  String get faqAllowanceA =>
      'To reszta budżetu miesięcznego podzielona przez liczbę pozostałych dni, łącznie z dzisiejszym. Karta jest ukryta, jeśli nie masz budżetu miesięcznego.';

  @override
  String get faqOfflineQ => 'Czy mogę używać aplikacji offline?';

  @override
  String get faqOfflineA =>
      'Tak, w przypadku portfeli, transakcji i budżetów: zostaną wysłane po powrocie online. Kategorie, przypomnienia i transakcje cykliczne wymagają połączenia.';

  @override
  String get faqCategoryQ => 'Dlaczego nie mogę usunąć kategorii?';

  @override
  String get faqCategoryA =>
      'Kategorię używaną w transakcji, budżecie lub regule cyklicznej można tylko ukryć. Nie pojawia się już na liście wyboru, ale historia pozostaje nienaruszona.';

  @override
  String get faqDeviceQ => 'Czy stracę dane po zmianie telefonu?';

  @override
  String get faqDeviceA =>
      'Nie. Zaloguj się na to samo konto, a dane pobiorą się automatycznie. Najpierw otwórz aplikację online na starym telefonie, aby wysłać wpisy dodane offline.';

  @override
  String get comingSoon => 'Wkrótce';

  @override
  String get plansComingSoonMessage =>
      'Te plany są jeszcze w przygotowaniu i nie można ich kupić. Wszystko w wersji darmowej działa jak dotąd.';

  @override
  String get transactionTypeLabel => 'Typ transakcji';

  @override
  String get categoryTypeLabel => 'Typ kategorii';

  @override
  String get clearFilter => 'Wyczyść filtr';

  @override
  String get shareWallet => 'Udostępnij portfel';

  @override
  String get inviteByEmail => 'Zaproś e-mailem';

  @override
  String get shareWalletExplanation =>
      'Zaproszone osoby muszą zaakceptować zaproszenie, zanim zobaczą portfel. Widzą wszystkie jego transakcje i nazwy utworzonych przez Ciebie kategorii. Tylko Ty możesz edytować lub usunąć portfel i zapraszać innych.';

  @override
  String get shareWaiting => 'Oczekuje na akceptację';

  @override
  String get permissionView => 'Tylko podgląd';

  @override
  String get permissionWrite => 'Może dodawać transakcje';

  @override
  String get permissionViewDescription =>
      'Widzi saldo i transakcje, ale nie może niczego zmieniać.';

  @override
  String get permissionWriteDescription =>
      'Może dodawać transakcje oraz edytować i usuwać własne.';

  @override
  String get removeMember => 'Usuń z portfela';

  @override
  String get cancelInvitation => 'Anuluj zaproszenie';

  @override
  String get shareEmptyTitle => 'Ten portfel nie jest jeszcze udostępniony';

  @override
  String get shareEmptyHint =>
      'Zaproś kogoś e-mailem, aby wspólnie prowadzić ten portfel.';

  @override
  String get inviteEmailHint => 'E-mail zapraszanej osoby';

  @override
  String get inviteExplanation =>
      'Ta osoba dostanie e-mail i zobaczy zaproszenie w aplikacji po zalogowaniu dokładnie tym adresem. Jeśli nie ma konta, zobaczy je po rejestracji na ten adres.';

  @override
  String get sendInvitation => 'Wyślij zaproszenie';

  @override
  String get walletInvitations => 'Zaproszenia do portfeli';

  @override
  String get noInvitationsTitle => 'Brak zaproszeń';

  @override
  String get noInvitationsHint =>
      'Gdy ktoś zaprosi Cię do wspólnego portfela, zobaczysz to tutaj.';

  @override
  String get declineInvitation => 'Odrzuć';

  @override
  String get acceptInvitation => 'Zaakceptuj';

  @override
  String get sharedWithMe => 'Udostępnione Tobie';

  @override
  String get walletOwnerLabel => 'Właściciel';

  @override
  String get yourPermissionLabel => 'Twoje uprawnienia';

  @override
  String get leaveWallet => 'Opuść ten portfel';

  @override
  String get readOnlyTransactionNote =>
      'Tę transakcję możesz tylko przeglądać.';

  @override
  String changePermissionTo(String permission) {
    return 'Zmień na: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name nie będzie już widzieć tego portfela. Dodane przez tę osobę transakcje zostaną zachowane.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Zaproszenie wysłane do $email przestanie działać.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Zaprasza $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Oczekujące: $count';
  }

  @override
  String get walletEventsShared =>
      'Osoby współdzielące portfel widzą też wydarzenia przypisane do tego portfela.';

  @override
  String walletOfOwner(String name) {
    return 'Właściciel: $name';
  }

  @override
  String recordedBy(String name) {
    return 'dodane przez: $name';
  }

  @override
  String get recordedByMe => 'Dodane przez Ciebie';

  @override
  String get recorder => 'Dodane przez';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Nie będziesz już widzieć portfela $wallet. Dodane przez Ciebie transakcje zostaną w portfelu użytkownika $owner.';
  }

  @override
  String get verifyEmail => 'Zweryfikuj e-mail';

  @override
  String get emailNotVerified => 'Niezweryfikowany';

  @override
  String get wrongEmailGoBack => 'Zły e-mail? Wróć i popraw';

  @override
  String get verifyEmailReason =>
      'Zaproszenia do portfeli są wysyłane e-mailem, więc aplikacja musi wiedzieć, że ten adres należy do Ciebie.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Zweryfikuj e-mail, aby zobaczyć zaproszenia';

  @override
  String verificationCodeSent(String email) {
    return 'Wysłaliśmy 6-cyfrowy kod na adres $email. Jest ważny przez 15 minut. Sprawdź też folder ze spamem.';
  }

  @override
  String get resendCode => 'Wyślij kod ponownie';

  @override
  String resendCodeIn(int seconds) {
    return 'Wyślij kod ponownie za $seconds s';
  }

  @override
  String get confirmCode => 'Zweryfikuj';

  @override
  String get appLock => 'Blokada aplikacji';

  @override
  String get appLockWithPin => 'Blokada kodem PIN';

  @override
  String get appLockOn => 'Wł.';

  @override
  String get appLockOff => 'Wył.';

  @override
  String get appLockExplain =>
      'Aplikacja blokuje się przy ponownym otwarciu lub po co najmniej 30 sekundach poza nią. Wylogowanie wyłącza blokadę.';

  @override
  String get unlockWithBiometrics => 'Odblokuj odciskiem palca lub twarzą';

  @override
  String get biometricReason => 'Potwierdź tożsamość, aby otworzyć aplikację';

  @override
  String get changePin => 'Zmień PIN';

  @override
  String get createPin => 'Utwórz PIN';

  @override
  String get createPinHint => 'Wybierz cyfry znane tylko Tobie';

  @override
  String get repeatPin => 'Powtórz PIN';

  @override
  String get repeatPinHint => 'Wpisz ponownie te same cyfry';

  @override
  String get useFourDigitPin => 'Użyj 4-cyfrowego kodu PIN';

  @override
  String get useSixDigitPin => 'Użyj 6-cyfrowego kodu PIN';

  @override
  String get enterPin => 'Wpisz PIN';

  @override
  String get enterCurrentPin => 'Wpisz obecny PIN';

  @override
  String get wrongPin => 'Nieprawidłowy PIN';

  @override
  String get pinMismatch => 'Kody PIN nie są takie same. Zacznij od nowa.';

  @override
  String get pinTooEasy => 'Ten PIN zbyt łatwo odgadnąć. Wybierz inny.';

  @override
  String get pinErase => 'Usuń jedną cyfrę';

  @override
  String get forgotPin => 'Nie pamiętam kodu PIN';

  @override
  String get forgotPinExplain =>
      'Nastąpi wylogowanie. Zaloguj się ponownie, aby wrócić i ustawić nowy PIN. Dane na tym urządzeniu zostaną zachowane.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekundy',
      many: '$seconds sekund',
      few: '$seconds sekundy',
      one: '$seconds sekundę',
    );
    return 'Zbyt wiele błędnych prób. Spróbuj ponownie za $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Wpisane cyfry: $count z $total';
  }

  @override
  String get debtBook => 'Rejestr długów';

  @override
  String get addDebt => 'Dodaj dług';

  @override
  String get debtOwedToMe => 'Należne mi';

  @override
  String get debtIOwe => 'Moje długi';

  @override
  String get debtSettled => 'Rozliczone';

  @override
  String get debtTheyOweMe => 'Do odzyskania';

  @override
  String get debtIOweThem => 'Do spłaty';

  @override
  String get debtCollect => 'Zapisz odzyskanie';

  @override
  String get debtRepay => 'Zapisz spłatę';

  @override
  String get debtSetReminder => 'Ustaw przypomnienie';

  @override
  String get debtPerson => 'Dłużnik/wierzyciel';

  @override
  String get debtPersonHint => 'Podaj nazwę';

  @override
  String debtSamePerson(String name) {
    return 'Użyj imienia, które jest już w rejestrze długów: $name';
  }

  @override
  String get debtRename => 'Zmień nazwę lub scal';

  @override
  String debtMergeWith(String target) {
    return 'Scal z: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Zmienić $source na $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Wszystkie pożyczki i spłaty zapisane jako $source otrzymają nowe imię.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Wszystkie pożyczki i spłaty zapisane jako $source przejdą do: $target. Scalaj tylko wtedy, gdy to ta sama osoba, bo tego nie można cofnąć.';
  }

  @override
  String get debtDueDate => 'Termin';

  @override
  String get debtNoDueDate => 'Bez terminu';

  @override
  String get debtClearDueDate => 'Wyczyść termin';

  @override
  String get debtDueToday => 'Termin dzisiaj';

  @override
  String get debtUnnamed => 'Bez nazwy';

  @override
  String get debtUnnamedHint =>
      'Dodaj nazwę, aby uwzględnić w rejestrze długów';

  @override
  String get debtNotCountedYet => 'nadchodzące, jeszcze niewliczone';

  @override
  String get debtPersonEmpty => 'Nic tu nie zostało.';

  @override
  String get debtBookEmpty =>
      'Brak długów. Zapisuj pożyczone pieniądze razem z nazwą osoby, a aplikacja będzie śledzić, ile zostało do zwrotu.';

  @override
  String get debtBookExplain =>
      'Salda wynikają z transakcji typu Długi, które mają podaną nazwę. Gdy część zostanie zwrócona, zapisz odzyskanie lub spłatę z tą samą nazwą. Odsetki zapisuj jako osobny przychód lub wydatek.';

  @override
  String debtDueOn(String date) {
    return 'Termin: $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia po terminie',
      many: '$days dni po terminie',
      few: '$days dni po terminie',
      one: '$days dzień po terminie',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count długu bez nazwy',
      many: '$count długów bez nazwy',
      few: '$count długi bez nazwy',
      one: '$count dług bez nazwy',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Odbierz od: $name ($amount)';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Spłać: $name ($amount)';
  }

  @override
  String get quickEntry => 'Szybki wpis';

  @override
  String get quickEntryHint => 'np. kawa 12';

  @override
  String get quickEntryExamples =>
      'Wpisz wiersz z kwotą, a aplikacja dobierze kategorię:\n• obiad 35 wczoraj\n• paliwo 200 w poniedziałek\n• pożyczyłem Anna 100';

  @override
  String get quickEntryNoAmount => 'Brak kwoty';

  @override
  String get quickEntryEditMore => 'Edytuj więcej';

  @override
  String get quickEntryDate => 'Data';

  @override
  String get importFile => 'Import z CSV/Excel';

  @override
  String get importIntro =>
      'Przenieś transakcje z innej aplikacji lub arkusza.';

  @override
  String get importHelp =>
      'Plik .xlsx lub .csv z kolumną daty i kolumną kwoty. Kolumny kategorii, portfela i notatki też zostaną użyte, jeśli są.\n\nPrzed importem wszystko sprawdzisz, a zaraz po nim możesz go cofnąć.';

  @override
  String get importChooseFile => 'Wybierz plik';

  @override
  String get importOtherFile => 'Wybierz inny plik';

  @override
  String get importNeedWallet =>
      'Przed importem utwórz co najmniej jeden portfel.';

  @override
  String get importColumns => 'Kolumny w pliku';

  @override
  String get importColumnsMissing =>
      'Wskaż, które kolumny zawierają datę i kwotę.';

  @override
  String get importColumnNone => 'Brak';

  @override
  String get importFieldDate => 'Data';

  @override
  String get importFieldAmount => 'Kwota';

  @override
  String get importFieldMoneyIn => 'Wpływy';

  @override
  String get importFieldMoneyOut => 'Wypływy';

  @override
  String get importFieldType => 'Typ (przychód/wydatek)';

  @override
  String get importFieldCategory => 'Kategoria';

  @override
  String get importFieldWallet => 'Portfel';

  @override
  String get importFieldCurrency => 'Waluta';

  @override
  String get importFieldNote => 'Notatka';

  @override
  String get importFieldPerson => 'Dłużnik/wierzyciel';

  @override
  String get importFieldDueDate => 'Termin';

  @override
  String get importWallets => 'Importuj do portfela';

  @override
  String get importWalletUnnamed => 'Wszystkie transakcje';

  @override
  String get importCategories =>
      'Kategorie, których nie ma jeszcze w aplikacji';

  @override
  String get importCategoryUnnamed => 'Nie podano kategorii';

  @override
  String get importSimilarNames => 'Podobne imiona';

  @override
  String get importSimilarNamesHelp =>
      'Włącz, jeśli to ta sama osoba, aby rejestr długów nie rozdzielił jej na dwie.';

  @override
  String importRecordAs(String name, String target) {
    return 'Zapisz $name jako $target';
  }

  @override
  String get importKeepBalance => 'Zachowaj salda portfeli';

  @override
  String get importKeepBalanceHelp =>
      'Włącz, jeśli salda portfeli są już prawidłowe: aplikacja doda jedną korektę przed pierwszą transakcją. Wyłącz dla nowego, pustego portfela.';

  @override
  String get importBalanceAfter => 'Saldo po imporcie';

  @override
  String get importSample => 'Podgląd';

  @override
  String get importNothing => 'Brak nowych transakcji do zaimportowania.';

  @override
  String get importTransfersNote =>
      'Przelewy są zapisywane jako korekty salda, a nie jako przychody czy wydatki.';

  @override
  String get importUndo => 'Cofnij';

  @override
  String get importUndone =>
      'Cofnięto. Nowo utworzone kategorie zostały zachowane.';

  @override
  String get importFinish => 'Gotowe';

  @override
  String get importNoGroup =>
      'Grupy kategorii nie są jeszcze wczytane. Połącz się z internetem i spróbuj ponownie.';

  @override
  String importCategoryNew(String name) {
    return 'Utwórz „$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcja',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wiersza',
      many: '$count wierszy',
      few: '$count wierszy',
      one: '$count wiersza',
    );
    return 'Nie udało się zaimportować $_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Wiersz $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji, które już są',
      many: '$count transakcji, które już są',
      few: '$count transakcje, które już są',
      one: '$count transakcję, która już jest',
    );
    return 'Pominięto $_temp0 w Twoich zapisach.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcję',
    );
    return 'Importuj $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcję',
    );
    return 'Zaimportowano $_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcja',
    );
    return '$_temp0, od $from do $to';
  }

  @override
  String get events => 'Wydarzenia';

  @override
  String get eventAdd => 'Dodaj wydarzenie';

  @override
  String get eventNew => 'Nowe wydarzenie';

  @override
  String get eventEdit => 'Edytuj wydarzenie';

  @override
  String get eventEmpty => 'Brak wydarzeń';

  @override
  String get eventExplanation =>
      'Zgrupuj przychody i wydatki związane z jedną okazją, np. podróżą lub weselem, aby zobaczyć, ile kosztowała.';

  @override
  String get eventRunning => 'Trwające';

  @override
  String get eventFinished => 'Zakończone';

  @override
  String get eventLoadFailed => 'Nie udało się wczytać wydarzeń';

  @override
  String get eventName => 'Nazwa wydarzenia';

  @override
  String get eventNameHint => 'Na przykład: Wyjazd do Da Nang';

  @override
  String get eventStart => 'Data początkowa';

  @override
  String get eventEnd => 'Data końcowa';

  @override
  String get eventNoEnd => 'Nie ustawiono';

  @override
  String get eventWallet => 'Portfel';

  @override
  String get eventAllWallets => 'Wszystkie moje portfele';

  @override
  String get eventEndBeforeStart =>
      'Data końcowa nie może być wcześniejsza niż początkowa.';

  @override
  String eventFromDate(String date) {
    return 'Z: $date';
  }

  @override
  String get eventSpent => 'Wydano';

  @override
  String get eventReceived => 'Otrzymano';

  @override
  String get eventNothingYet => 'Brak transakcji';

  @override
  String get eventNoTransactions =>
      'Brak transakcji. Wybierz to wydarzenie w sekcji Więcej szczegółów przy dodawaniu transakcji albo włącz tryb podróży, aby wybierało się samo.';

  @override
  String get eventNone => 'Bez wydarzenia';

  @override
  String get eventChoose => 'Wybierz wydarzenie';

  @override
  String get eventDeleteTitle => 'Usuń wydarzenie';

  @override
  String eventDeleteMessage(String name) {
    return 'Usunąć „$name”? Transakcje pozostaną w Twoich zapisach.';
  }

  @override
  String get travelMode => 'Tryb podróży';

  @override
  String get travelModeHelp =>
      'Nowe transakcje automatycznie trafiają do tego wydarzenia. Tryb wyłączy się po jego zakończeniu.';

  @override
  String get travelModeOn => 'Wł.';

  @override
  String get moreDetails => 'Więcej szczegółów';

  @override
  String get excludeFromReport => 'Wyklucz z raportu';

  @override
  String get excludeFromReportHelp =>
      'Nadal zmienia saldo portfela, ale nie wlicza się do przychodów, wydatków, budżetów ani raportów.';

  @override
  String get excludedIncomeRow => 'Przychody wykluczone z raportu';

  @override
  String get excludedExpenseRow => 'Wydatki wykluczone z raportu';

  @override
  String get transferFee => 'Opłata za przelew';

  @override
  String get transferFeeAdd => 'Dodaj opłatę';

  @override
  String get transferFeeHelp =>
      'Opłata jest zapisywana jako osobny wydatek w portfelu źródłowym.';

  @override
  String get transferFeeCategory => 'Kategoria opłaty';

  @override
  String get transferFeeNote => 'Opłata za przelew';

  @override
  String suggestedCategory(String name) {
    return 'Sugerowane: $name';
  }

  @override
  String get walletTypeCredit => 'Karta kredytowa';

  @override
  String get walletTypeCreditSubtitle =>
      'Śledź limit, zadłużenie i termin spłaty';

  @override
  String get creditLimit => 'Limit kredytowy';

  @override
  String get creditOwed => 'Zadłużenie';

  @override
  String get creditOwedAtStart => 'Początkowe zadłużenie';

  @override
  String get creditOwedHelp =>
      'Wpisz saldo z ostatniego wyciągu. Każdy wydatek kartą zwiększa zadłużenie, a przelew na kartę je spłaca.';

  @override
  String get creditAvailable => 'Dostępny limit';

  @override
  String get statementDay => 'Dzień wyciągu';

  @override
  String get paymentDueDay => 'Dzień spłaty';

  @override
  String dayOfEveryMonth(int day) {
    return '$day. dzień każdego miesiąca';
  }

  @override
  String get dayOfMonthNote =>
      'W miesiącach bez tego dnia używany jest ostatni dzień miesiąca.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'za $days dnia',
      many: 'za $days dni',
      few: 'za $days dni',
      one: 'jutro',
      zero: 'dzisiaj',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'termin za $days dnia',
      many: 'termin za $days dni',
      few: 'termin za $days dni',
      one: 'termin jutro',
      zero: 'termin dziś',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Zadłużenie: $amount';
  }

  @override
  String get nextDueDate => 'Następny termin';

  @override
  String get payCredit => 'Spłać kartę';

  @override
  String get archived => 'Zarchiwizowane';

  @override
  String get archiveWallet => 'Archiwizuj portfel';

  @override
  String get unarchiveWallet => 'Używaj ponownie tego portfela';

  @override
  String archiveWalletTitle(String name) {
    return 'Zarchiwizować portfel $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Portfel zniknie z list wyboru i nie będzie wliczany do łącznego salda. Jego dotychczasowe transakcje pozostaną w zapisach i raportach.\n\nTransakcje cykliczne tego portfela zostaną wyłączone. Jeśli wrócisz do portfela, trzeba będzie włączyć je ręcznie.';

  @override
  String get archivedWalletNote =>
      'Ten portfel jest zarchiwizowany, więc nie można dodawać do niego transakcji.';

  @override
  String get walletEditHint =>
      'Przeciągnij uchwyt po lewej, aby zmienić kolejność. Wyłącz przełącznik, aby nie wliczać portfela do sumy.';

  @override
  String get walletCategories => 'Kategorie portfela';

  @override
  String get walletCategoriesAll => 'Używane są wszystkie kategorie';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategorii wyłączonych',
      many: '$count kategorii wyłączonych',
      few: '$count kategorie wyłączone',
      one: '$count kategoria wyłączona',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Wyłączone kategorie nie pojawiają się przy dodawaniu transakcji do tego portfela. Dotychczasowe transakcje i raporty się nie zmienią.';

  @override
  String get turnAllOn => 'Włącz wszystkie';

  @override
  String get turnAllOff => 'Wyłącz wszystkie';

  @override
  String get categoryWallets => 'Portfele, które jej używają';

  @override
  String get categoryWalletsHelp =>
      'Po wyłączeniu kategorii dla portfela nie pojawi się ona przy dodawaniu w nim transakcji. Dotychczasowe transakcje i raporty się nie zmienią.';

  @override
  String get mergeCategory => 'Połącz z inną';

  @override
  String get mergeAction => 'Połącz';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Połączyć $source z $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transakcji przejdzie',
      many: '$count transakcji przejdzie',
      few: '$count transakcje przejdą',
      one: '$count transakcja przejdzie',
    );
    return '$_temp0 do: $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count podkategorii przejdzie',
      many: '$count podkategorii przejdzie',
      few: '$count podkategorie przejdą',
      one: '$count podkategoria przejdzie',
    );
    return '$_temp0 do: $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budżetu przejdzie',
      many: '$count budżetów przejdzie',
      few: '$count budżety przejdą',
      one: '$count budżet przejdzie',
    );
    return '$_temp0 do: $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budżetu zostanie usunięte',
      many: '$count budżetów zostanie usuniętych',
      few: '$count budżety zostaną usunięte',
      one: '$count budżet zostanie usunięty',
    );
    return '$_temp0, bo $target ma już budżet na ten okres.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Kategoria $source zostanie usunięta. Tego nie można cofnąć.';
  }

  @override
  String get noMergeTarget =>
      'Nie ma innej kategorii tego samego typu, z którą można połączyć.';

  @override
  String get sortCategories => 'Sortuj';

  @override
  String get sortByName => 'Według nazwy';

  @override
  String get sortByFrequency => 'Najczęściej używane';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transakcji',
      many: '$countString transakcji',
      few: '$countString transakcje',
      one: '$countString transakcja',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo na koniec dnia';

  @override
  String get viewMode => 'Wyświetl jako';

  @override
  String get viewByTransaction => 'Według transakcji';

  @override
  String get viewByCategory => 'Według kategorii';

  @override
  String get viewCalendar => 'Kalendarz';

  @override
  String get calendarTitle => 'Kalendarz transakcji';

  @override
  String get calendarDayEmpty => 'Brak transakcji tego dnia.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Komórki dni pokazują tylko $currency. Stuknij dzień, aby zobaczyć wszystkie transakcje.';
  }

  @override
  String get advancedSearch => 'Wyszukiwanie zaawansowane';

  @override
  String get searchResults => 'Wyniki wyszukiwania';

  @override
  String get searchResetFilters => 'Resetuj';

  @override
  String get allCategoriesOption => 'Wszystkie kategorie';

  @override
  String get amountFrom => 'Kwota od';

  @override
  String get amountTo => 'Kwota do';

  @override
  String get anyDate => 'Dowolna';

  @override
  String get amountRangeInvalid =>
      'Kwota minimalna nie może być większa niż maksymalna.';

  @override
  String get searchNothingFound =>
      'Brak pasujących transakcji. Spróbuj użyć mniej warunków.';

  @override
  String get searchTotalsNote =>
      'Wpływy i wypływy nie obejmują przelewów, korekt salda ani transakcji wykluczonych z raportów.';

  @override
  String get duplicateTitle => 'Duplikuj transakcję';

  @override
  String get duplicateNotCopied => 'Zdjęcia i termin nie są kopiowane.';

  @override
  String get duplicateEditFirst => 'Edytuj przed zapisaniem';

  @override
  String get duplicateDone => 'Transakcja zduplikowana';

  @override
  String duplicateDoneOn(String date) {
    return 'Data nowej transakcji: $date.';
  }

  @override
  String get viewAction => 'Zobacz';

  @override
  String get previousDay => 'Poprzedni dzień';

  @override
  String get nextDay => 'Następny dzień';

  @override
  String get photos => 'Zdjęcia';

  @override
  String photosHelp(int max) {
    return 'Paragony, faktury... maks. liczba zdjęć: $max.';
  }

  @override
  String get addPhoto => 'Dodaj zdjęcie';

  @override
  String get removePhoto => 'Usuń zdjęcie';

  @override
  String get takePhoto => 'Zrób zdjęcie';

  @override
  String get chooseFromLibrary => 'Wybierz z galerii';

  @override
  String get photoOpenFailed =>
      'Nie udało się otworzyć aparatu ani galerii. Sprawdź uprawnienia aplikacji w ustawieniach urządzenia.';

  @override
  String photoUnsupported(int size) {
    return 'Nie można użyć tego zdjęcia. Wybierz JPG, PNG lub WebP poniżej $size MB.';
  }

  @override
  String get photoLoadFailed => 'Nie wczytano zdjęcia';

  @override
  String photoCounter(int index, int total) {
    return 'Zdjęcie $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Budżet obejmuje';

  @override
  String get budgetScopeTotalHelp => 'Wszystkie wydatki w okresie';

  @override
  String get budgetScopeCategoriesHelp =>
      'Jedna lub więcej kategorii ze wspólnym limitem';

  @override
  String get remainingCategories => 'Pozostałe kategorie';

  @override
  String get budgetScopeRemainingHelp =>
      'Wydatki w kategoriach bez własnego budżetu na ten sam okres';

  @override
  String doneWithCount(int count) {
    return 'Gotowe ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Zawarte w: $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Budżet „$name” na okres $range już istnieje. Edytuj go albo wybierz inne kategorie lub inny okres.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names i jeszcze $count';
  }

  @override
  String get finishedBudgets => 'Zakończone budżety';

  @override
  String get noFinishedBudgets =>
      'Brak zakończonych budżetów. Budżety pojawią się tutaj po zakończeniu okresu.';

  @override
  String get firstDayOfMonthLabel => 'Pierwszy dzień miesiąca';

  @override
  String get firstDayOfMonthHelp =>
      'Wybierz dzień wypłaty, aby „ten miesiąc” trwał od tego dnia do dnia poprzedzającego go w następnym miesiącu. Dotyczy przeglądu, transakcji, raportów i nowych budżetów na tym urządzeniu. Istniejące budżety zachowają swój okres.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Średnia z poprzednich $count miesiąca',
      many: 'Średnia z poprzednich $count miesięcy',
      few: 'Średnia z poprzednich $count miesięcy',
      one: 'Średnia z poprzedniego miesiąca',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Poprzedni miesiąc';

  @override
  String get byMemberTitle => 'Według osób';

  @override
  String get byMemberMe => 'Ty';

  @override
  String get bills => 'Rachunki';

  @override
  String get billAdd => 'Dodaj rachunek';

  @override
  String get billEdit => 'Edytuj rachunek';

  @override
  String get billEmpty => 'Brak rachunków';

  @override
  String get billExplanation =>
      'Prąd, woda, internet, czesne... Otrzymasz przypomnienie o terminie rachunku, a zapisze się on dopiero, gdy stukniesz Zapłać.';

  @override
  String get billOverdue => 'Po terminie';

  @override
  String get billDueSoon => 'Termin w ciągu 7 dni';

  @override
  String get billLater => 'Nadchodzące';

  @override
  String get billFinished => 'Zakończone';

  @override
  String get billPay => 'Zapłać';

  @override
  String get billSkip => 'Pomiń ten okres';

  @override
  String billSkipTitle(String date) {
    return 'Pominąć okres $date?';
  }

  @override
  String get billSkipMessage =>
      'Rachunek przejdzie na następny okres, a wydatek nie zostanie zapisany.';

  @override
  String get billFinish => 'Zakończ rachunek';

  @override
  String get billResume => 'Wznów rachunek';

  @override
  String get billDeleteTitle => 'Usunąć rachunek?';

  @override
  String billDeleteMessage(String name) {
    return 'Usunąć „$name”? Zapisane już płatności pozostaną w transakcjach.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Termin $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return '$_temp0 po terminie';
  }

  @override
  String billLastPaid(String date) {
    return 'Ostatni zakończony okres: $date';
  }

  @override
  String get billFirstDue => 'Pierwszy termin';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rachunku',
      many: '$count rachunków',
      few: '$count rachunki',
      one: '$count rachunek',
    );
    return '$_temp0 do zapłaty';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, przypomina o zapłaceniu $amount ($category) z portfela $wallet. Kwotę możesz zmienić przy każdej płatności.';
  }

  @override
  String billActionFailed(String message) {
    return 'Nie udało się: $message';
  }

  @override
  String get exportFile => 'Eksport do CSV/Excel';

  @override
  String get exportTitle => 'Eksportuj transakcje';

  @override
  String get exportRange => 'Zakres czasu';

  @override
  String get exportAllTime => 'Cały czas';

  @override
  String get exportLastMonth => 'Ostatni miesiąc';

  @override
  String get exportThisYear => 'Ten rok';

  @override
  String get exportCustomRange => 'Własny';

  @override
  String get exportType => 'Typ transakcji';

  @override
  String get exportAllTypes => 'Wszystko';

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
      other: '$count transakcji',
      many: '$count transakcji',
      few: '$count transakcje',
      one: '$count transakcja',
    );
    return 'Do eksportu: $_temp0.';
  }

  @override
  String get exportNothing => 'Brak transakcji pasujących do wyboru.';

  @override
  String get exportTypeNote =>
      'Przelewy i korekty salda są uwzględniane tylko przy opcji „Wszystko”.';

  @override
  String get exportOfflineNote =>
      'Jesteś offline, więc plik zawiera tylko dane z tego urządzenia.';

  @override
  String get exportAction => 'Eksportuj';

  @override
  String exportFailed(String message) {
    return 'Nie udało się wyeksportować: $message';
  }

  @override
  String get widgetAdd => 'Dodaj transakcję';

  @override
  String get agree => 'Zgadzam się';

  @override
  String get send => 'Wyślij';

  @override
  String get skip => 'Pomiń';

  @override
  String get viewPlans => 'Zobacz plany';

  @override
  String get aiUnavailable =>
      'Ta funkcja jest niedostępna. Sprawdź połączenie i spróbuj później.';

  @override
  String get aiNeedsPremium =>
      'Skanowanie paragonów i asystent AI wymagają planu Premium.';

  @override
  String get aiConsentTitle => 'Wysyłanie danych do usługi AI';

  @override
  String get aiConsentBody =>
      'Aby korzystać z tej funkcji, aplikacja wysyła skanowane zdjęcia paragonów, Twoje pytania i powiązane dane z Twoich zapisów (kwoty, kategorie, notatki, nazwy portfeli, nazwy osób, którym pożyczasz lub od których pożyczasz) do usługi AI Claude prowadzonej przez Anthropic w USA.\n\nSerwer aplikacji nie przechowuje rozmowy. Anthropic może przechowywać dane do 30 dni.\n\nMożesz to wyłączyć w dowolnej chwili w Ustawieniach.';

  @override
  String get aiConsentSetting => 'Wysyłaj dane do AI';

  @override
  String get aiConsentOn => 'Dozwolone';

  @override
  String get aiConsentOff => 'Niedozwolone';

  @override
  String get aiConsentRevoke =>
      'Skanowanie paragonów i asystent przestaną działać do czasu ponownej zgody.';

  @override
  String get turnOff => 'Wyłącz';

  @override
  String get scanReceipt => 'Skanuj paragon';

  @override
  String get readingReceipt => 'Odczytywanie paragonu...';

  @override
  String get receiptNoAmount =>
      'Kwota na paragonie jest nieczytelna. Wpisz ją ręcznie.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Paragon jest w $currency, ale nie masz portfela w $currency. Oryginalna kwota jest w notatce; wpisz kwotę po przeliczeniu.';
  }

  @override
  String get assistant => 'Asystent AI';

  @override
  String get assistantIntro =>
      'Pytaj o swoje wydatki zwykłymi słowami. Asystent tylko czyta Twoje zapisy; niczego nie dodaje ani nie zmienia.';

  @override
  String get assistantSampleTop => 'Na co wydaję najwięcej w tym miesiącu?';

  @override
  String get assistantSampleCompare =>
      'Gdzie wydaję więcej niż w ostatnim miesiącu?';

  @override
  String get assistantSampleBudget => 'Które budżety się kończą?';

  @override
  String get assistantHint => 'Wpisz pytanie';

  @override
  String get assistantThinking => 'Przeglądam Twoje zapisy...';

  @override
  String get assistantDisclaimer =>
      'AI może się mylić. Sprawdzaj ważne liczby.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zostało dziś $count pytania',
      many: 'Zostało dziś $count pytań',
      few: 'Zostały dziś $count pytania',
      one: 'Zostało dziś $count pytanie',
    );
    return '$_temp0.';
  }

  @override
  String get bankInbox => 'Transakcje bankowe';

  @override
  String bankItemsWaiting(int count) {
    return 'Transakcje bankowe do sprawdzenia: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Nie ma nic do sprawdzenia. Gdy bank zgłosi wpływ lub wypływ, pojawi się tutaj do potwierdzenia.';

  @override
  String get bankRecord => 'Zapisz w portfelu';

  @override
  String get bankMaybeRecorded =>
      'W Twoich zapisach jest już taka sama kwota z tego dnia.';

  @override
  String get bankNeedsVndWallet =>
      'Potrzebujesz portfela w VND, który nie jest jeszcze połączony.';

  @override
  String get bankReadTitle => 'Odczytuj powiadomienia bankowe';

  @override
  String get bankReadSubtitle => 'Przetwarzane na tym urządzeniu';

  @override
  String get bankReadDisclosure =>
      'Aplikacja będzie odczytywać powiadomienia z aplikacji bankowych i e-portfeli, aby wykrywać wpływy i wypływy, nawet gdy jest zamknięta.\n\nPowiadomienia pozostają na tym urządzeniu i nigdy nie trafiają na serwer. Aplikacja nie przechowuje powiadomień z kodami OTP i ignoruje inne aplikacje.\n\nNa następnym ekranie włącz tę aplikację na liście Androida.';

  @override
  String get bankReadOffTitle => 'Przestań odczytywać powiadomienia';

  @override
  String get bankReadOffBody =>
      'Niezapisane pozycje z powiadomień zostaną usunięte. Zapisane transakcje pozostaną.';

  @override
  String get bankLinks => 'Połączenia z bankiem';

  @override
  String get bankLinksSubtitle => 'Odbieraj transakcje przez SePay';

  @override
  String get bankLinkIntro =>
      'SePay to usługa śledząca zmiany salda. Zakładasz w niej konto i łączysz swój bank. Ta aplikacja nigdy nie prosi o hasło do banku ani go nie widzi.';

  @override
  String get bankLinkAdd => 'Połącz portfel';

  @override
  String get bankLinkPickWallet => 'Portfel dla konta bankowego';

  @override
  String get bankLinkWaiting => 'Nie otrzymano jeszcze transakcji';

  @override
  String bankLinkLast(String date) {
    return 'Ostatnio otrzymano: $date';
  }

  @override
  String get bankLinkNewKey => 'Nowy klucz';

  @override
  String get bankLinkNewKeyConfirm =>
      'Stary klucz przestanie działać. Wklej nowy klucz w SePay, aby nadal otrzymywać transakcje.';

  @override
  String get bankLinkRemove => 'Odłącz';

  @override
  String get bankLinkRemoveConfirm =>
      'Niezapisane pozycje tego portfela zostaną usunięte. Zapisane transakcje pozostaną.';

  @override
  String get bankLinkStep1 =>
      'Załóż konto na sepay.vn i dodaj swoje konto bankowe.';

  @override
  String get bankLinkStep2 =>
      'Otwórz WebHooks, dodaj webhook i wybierz zarówno wpływy, jak i wypływy.';

  @override
  String get bankLinkStep3 => 'Wklej poniższy adres jako wywoływany URL.';

  @override
  String get bankLinkStep4 =>
      'Wybierz uwierzytelnianie API Key i wklej poniższy klucz.';

  @override
  String get bankLinkUrl => 'Adres webhooka';

  @override
  String get bankLinkKey => 'Klucz';

  @override
  String get bankLinkKeyOnce =>
      'Klucz jest pokazywany tylko raz. Każdy, kto go ma, może wysyłać fałszywe pozycje na Twoją listę, więc nikomu go nie udostępniaj.';

  @override
  String get bankNeedsWallet => 'Aby to zapisać, potrzebujesz portfela w VND.';

  @override
  String get errorUnexpected => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get errorTimeout =>
      'Serwer zbyt długo nie odpowiada. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get errorOffline =>
      'Brak połączenia z serwerem. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get errorCancelled => 'Żądanie zostało anulowane.';

  @override
  String get errorInsecure => 'Połączenie z serwerem nie jest bezpieczne.';

  @override
  String get errorDeviceLimit => 'Osiągnięto limit urządzeń w Twoim planie.';

  @override
  String get errorBadRequest => 'Niektóre informacje są nieprawidłowe.';

  @override
  String get errorSessionExpired => 'Sesja wygasła. Zaloguj się ponownie.';

  @override
  String get errorForbidden => 'Nie masz do tego uprawnień.';

  @override
  String get errorNotFound => 'Nic nie znaleziono.';

  @override
  String get errorConflict => 'To już istnieje.';

  @override
  String get errorServer => 'Serwer ma problem. Spróbuj ponownie później.';

  @override
  String get typeDebt => 'Pożyczka';

  @override
  String get typeTransferOut => 'Przelew wychodzący';

  @override
  String get typeTransferIn => 'Przelew przychodzący';

  @override
  String get transferInTitle => 'Otrzymany przelew';

  @override
  String transferTo(String wallet) {
    return 'Do: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Z: $wallet';
  }

  @override
  String get periodFuture => 'Nadchodzące';

  @override
  String get periodThisQuarter => 'Ten kwartał';

  @override
  String get periodLastQuarter => 'Ostatni kwartał';

  @override
  String get periodLastYear => 'Ostatni rok';

  @override
  String get modeDay => 'Według dni';

  @override
  String get modeWeek => 'Według tygodni';

  @override
  String get modeMonth => 'Według miesięcy';

  @override
  String get modeQuarter => 'Według kwartałów';

  @override
  String get modeYear => 'Według lat';

  @override
  String get modeCustom => 'Własny zakres';

  @override
  String get periodAll => 'Cały czas';

  @override
  String get freqDaily => 'Codziennie';

  @override
  String get freqWeekly => 'Co tydzień';

  @override
  String get freqBiweekly => 'Co dwa tygodnie';

  @override
  String get freqMonthly => 'Miesięcznie';

  @override
  String get freqQuarterly => 'Co kwartał';

  @override
  String get freqYearly => 'Co rok';

  @override
  String get reminderTypeGoal => 'Cel';

  @override
  String get unknownDevice => 'Urządzenie bez nazwy';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia temu',
      many: '$count dni temu',
      few: '$count dni temu',
      one: '$count dzień temu',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiąca temu',
      many: '$count miesięcy temu',
      few: '$count miesiące temu',
      one: '$count miesiąc temu',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Konto bankowe';

  @override
  String get walletTypeSavingsLabel => 'Oszczędności';

  @override
  String get allWalletsScope => 'Wszystkie portfele';

  @override
  String get transactionsLoadFailed => 'Nie udało się wczytać transakcji';

  @override
  String get notificationChannel => 'Powiadomienia';

  @override
  String get notificationsTitle => 'Powiadomienia';

  @override
  String get noNotificationsYet => 'Nie ma jeszcze powiadomień';

  @override
  String get notificationsExplanation =>
      'Tutaj pojawią się przypomnienia, rachunki, budżety i zmiany we wspólnych portfelach.';

  @override
  String get couldNotLoadNotifications => 'Nie udało się wczytać powiadomień';

  @override
  String get unreadLabel => 'Nieprzeczytane';

  @override
  String get csvType => 'Typ';

  @override
  String get csvCurrency => 'Waluta';

  @override
  String get importBadDate => 'Nie udało się odczytać daty';

  @override
  String get importBadAmount => 'Nie udało się odczytać kwoty';

  @override
  String get importZeroAmount => 'Kwota wynosi 0';

  @override
  String get importAmountTooLarge => 'Kwota jest za duża';

  @override
  String get importEmptyFile => 'Plik jest pusty.';

  @override
  String get importFileTooLarge =>
      'Plik jest za duży (maks. 10 MB). Podziel go na mniejsze pliki.';

  @override
  String get importNoData => 'Plik nie zawiera danych.';

  @override
  String get importBadEncoding =>
      'Nie udało się odczytać tekstu w tym pliku. Zapisz go ponownie jako .xlsx lub „CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'Nie można odczytać starych plików Excel (.xls) ani plików chronionych hasłem. Otwórz plik w programie Excel i zapisz jako .xlsx lub .csv.';

  @override
  String get importBadExcel =>
      'Nie udało się odczytać tego pliku Excel. Otwórz go w programie Excel i zapisz ponownie.';

  @override
  String get importExcelTooLarge =>
      'Plik Excel jest za duży. Podziel go na mniejsze pliki.';

  @override
  String get importExcelNoData => 'Plik Excel nie zawiera danych.';

  @override
  String importColumn(int number) {
    return 'Kolumna $number';
  }

  @override
  String get uncategorized => 'Bez kategorii';

  @override
  String get importBalanceNote => 'Korekta salda dla importowanego pliku';

  @override
  String importWrongCurrency(String from, String to) {
    return 'Nie można zaimportować $from do portfela w $to';
  }

  @override
  String get categoryInUse =>
      'Ta kategoria jest używana, więc nie można jej usunąć. Możesz ją ukryć.';

  @override
  String get categoryPendingSync =>
      'Niektóre transakcje w tej kategorii nie zostały jeszcze przesłane. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get googleNotConfigured =>
      'Logowanie przez Google nie jest skonfigurowane w wersji webowej.';

  @override
  String get googleNoToken =>
      'Google nie potwierdziło Twojej tożsamości. Spróbuj ponownie.';

  @override
  String get reminderNotFound => 'Nie znaleziono przypomnienia.';

  @override
  String get recurringNeedsWallet =>
      'Wybierz portfel dla transakcji cyklicznej.';

  @override
  String get recurringNotFound => 'Nie znaleziono transakcji cyklicznej.';

  @override
  String get walletNotFound => 'Tego portfela nie ma na tym urządzeniu.';

  @override
  String get budgetNotFound => 'Tego budżetu nie ma na tym urządzeniu.';

  @override
  String get perkWallets => 'Portfele';

  @override
  String get perkDevices => 'Urządzenia';

  @override
  String get perkCategories => 'Własne kategorie wydatków';

  @override
  String get perkAi => 'Skanowanie paragonów i asystent AI';

  @override
  String get upgradeToPremium => 'Przejdź na Premium';

  @override
  String get premiumPlan => 'Plan Premium';

  @override
  String get purchaseFailed =>
      'Nie udało się dokończyć zakupu. Jeśli nie pobrano opłaty, spróbuj ponownie.';

  @override
  String get purchasePending =>
      'Google Play czeka na Twoją płatność. Plan zostanie włączony, gdy zostanie zrealizowana.';

  @override
  String get purchaseNotConfirmed =>
      'Brak połączenia z serwerem. Jeśli płatność została już pobrana, plan włączy się, gdy znów będziesz online.';

  @override
  String get noPurchaseToRestore =>
      'Nie znaleziono planu kupionego na tym koncie Google.';

  @override
  String get subscribePlan => 'Subskrybuj';

  @override
  String pricePerMonth(String price) {
    return '$price miesięcznie';
  }

  @override
  String pricePerYear(String price) {
    return '$price rocznie';
  }

  @override
  String get planAutoRenews =>
      'Plan odnawia się automatycznie przez Google Play, dopóki go nie anulujesz. Możesz go anulować w każdej chwili w Google Play.';

  @override
  String get restorePurchase => 'Przywróć zakup';

  @override
  String get manageInGooglePlay => 'Zarządzaj planem w Google Play';

  @override
  String get changePlan => 'Zmień plan';

  @override
  String get changePlanNote =>
      'Google Play od razu pobiera opłatę za nowy plan i dolicza do niego czas pozostały z obecnego. Obecny plan nie będzie już odnawiany.';

  @override
  String get planOnOtherGoogleAccount =>
      'Twojego obecnego planu nie ma na tym koncie Google. Przełącz się na konto Google, na którym go kupiono, i spróbuj ponownie.';

  @override
  String get deleteAccountKeepsPlan =>
      'Usunięcie konta nie anuluje planu w Google Play. Najpierw anuluj go tam, aby uniknąć kolejnych opłat.';
}
