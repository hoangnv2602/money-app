// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Bine ai revenit';

  @override
  String get loginCreateAccount => 'Creează un cont nou';

  @override
  String get loginSubtitleLogin => 'Conectează-te ca să-ți gestionezi banii';

  @override
  String get loginSubtitleRegister => 'Înregistrează-te ca să începi';

  @override
  String get fullName => 'Nume complet';

  @override
  String get pleaseEnterFullName => 'Introdu numele complet';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Introdu adresa de e-mail';

  @override
  String get pleaseEnterValidEmail => 'Introdu o adresă de e-mail validă';

  @override
  String get password => 'Parolă';

  @override
  String get pleaseEnterPassword => 'Introdu parola';

  @override
  String get passwordTooShort => 'Parola trebuie să aibă cel puțin 6 caractere';

  @override
  String get login => 'Conectare';

  @override
  String get createAccount => 'Creează cont';

  @override
  String get or => 'Sau';

  @override
  String get continueWithGoogle => 'Continuă cu Google';

  @override
  String get noAccountYetRegister => 'Nu ai cont? Înregistrează-te';

  @override
  String get alreadyHaveAccountLogin => 'Ai deja cont? Conectează-te';

  @override
  String get language => 'Limbă';

  @override
  String get chooseLanguage => 'Alege limba';

  @override
  String get chooseWallet => 'Alege portofelul';

  @override
  String get noWalletsYetCreateOne =>
      'Niciun portofel încă. Creează mai întâi unul!';

  @override
  String get note => 'Notă';

  @override
  String get enterNote => 'Scrie o notă';

  @override
  String get chooseCategory => 'Alege categoria';

  @override
  String get tabExpense => 'Cheltuială';

  @override
  String get tabIncome => 'Venit';

  @override
  String get tabDebt => 'Datorie';

  @override
  String get otherGroup => 'Altele';

  @override
  String get noCategoriesForThisType => 'Nicio categorie de acest tip încă';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Nicio categorie nu corespunde cu „$keyword”';
  }

  @override
  String get search => 'Caută';

  @override
  String get account => 'Cont';

  @override
  String get reload => 'Reîncarcă';

  @override
  String get manageAccount => 'Gestionează contul';

  @override
  String get savingsGoals => 'Obiective de economisire';

  @override
  String get reminders => 'Mementouri';

  @override
  String get loggedInDevices => 'Dispozitive conectate';

  @override
  String get changePassword => 'Schimbă parola';

  @override
  String get theme => 'Temă';

  @override
  String get themeLight => 'Luminoasă';

  @override
  String get support => 'Asistență';

  @override
  String get aboutUs => 'Despre';

  @override
  String get logout => 'Deconectare';

  @override
  String appVersion(String version) {
    return 'Versiunea $version';
  }

  @override
  String get defaultUserName => 'Utilizator';

  @override
  String get freeAccountUpgrade => 'Cont gratuit';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · până la $until';
  }

  @override
  String get myWallets => 'Portofelele mele';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de portofele',
      few: '$count portofele',
      one: '$count portofel',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informații despre cont';

  @override
  String fullNameValue(String name) {
    return 'Nume complet: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail: $email';
  }

  @override
  String get close => 'Închide';

  @override
  String get currentPassword => 'Parola actuală';

  @override
  String get newPasswordMinLength => 'Parola nouă (cel puțin 6 caractere)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'După schimbare, poți alege să deconectezi celelalte dispozitive.';

  @override
  String get logoutAllDevicesTitle => 'Deconectezi celelalte dispozitive?';

  @override
  String get logoutAllDevicesQuestion =>
      'Vrei să deconectezi toate celelalte dispozitive conectate acum?';

  @override
  String get keepAllDevicesLoggedIn => 'Nu, lasă-le';

  @override
  String get logoutAllDevicesConfirm => 'Deconectează tot';

  @override
  String get cancel => 'Anulează';

  @override
  String get change => 'Schimbă';

  @override
  String get logoutConfirmMessage => 'Te deconectezi de pe acest dispozitiv?';

  @override
  String get registerTitle => 'Înregistrare';

  @override
  String get confirmPassword => 'Confirmă parola';

  @override
  String get pleaseConfirmPassword => 'Confirmă parola';

  @override
  String get passwordsDoNotMatch => 'Parolele nu coincid';

  @override
  String get navOverview => 'Sumar';

  @override
  String get navTransactions => 'Tranzacții';

  @override
  String get navBudget => 'Buget';

  @override
  String get navTransactionSingular => 'Tranzacție';

  @override
  String get transfer => 'Transfer';

  @override
  String get recurringShort => 'Recurente';

  @override
  String get addNew => 'Adaugă';

  @override
  String get couldNotLoadOverview => 'Nu s-au putut încărca datele din sumar';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get totalBalance => 'Sold total';

  @override
  String totalBalanceExcluding(int count) {
    return 'Sold total (fără portofelele ascunse: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'Acesta este soldul total al tuturor portofelelor tale.';

  @override
  String viewAllCount(int count) {
    return 'Vezi tot ($count)';
  }

  @override
  String get noWalletsYet => 'Niciun portofel încă';

  @override
  String get notEnoughDataThisMonth =>
      'Nu sunt destule date pentru analiza acestei luni';

  @override
  String get totalExpense => 'Total cheltuieli';

  @override
  String totalSpentValue(String amount) {
    return 'Total cheltuit: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Luna $month/$year';
  }

  @override
  String get average => 'Medie';

  @override
  String perDayValue(String amount) {
    return '$amount/zi';
  }

  @override
  String get viewDetails => 'Vezi detalii';

  @override
  String get noPreviousMonthToCompare =>
      'nu există o lună anterioară pentru comparație';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% față de luna trecută';
  }

  @override
  String get spendingInsight => 'Analiza lunii';

  @override
  String get previousPeriod => 'Perioada anterioară';

  @override
  String get nextPeriod => 'Perioada următoare';

  @override
  String get choosePeriod => 'Alege perioada';

  @override
  String get spendingInsightHelpText =>
      'Categoria pe care cheltuiești cel mai mult luna aceasta, media zilnică și comparația cu luna trecută.';

  @override
  String get reportThisMonth => 'Raportul lunii';

  @override
  String reportForMonth(int month, int year) {
    return 'Raport pentru $month/$year';
  }

  @override
  String get viewReport => 'Vezi raportul';

  @override
  String get totalSpentLabel => 'Total cheltuit';

  @override
  String get totalIncome => 'Total venituri';

  @override
  String get reportPageTitle => 'Raport';

  @override
  String get netIncomeLabel => 'Venit net';

  @override
  String get viewDetailsAction => 'Vezi detalii';

  @override
  String get netIncomeDetailTitle => 'Detalii venit net';

  @override
  String get expenseDetailTitle => 'Detalii cheltuieli';

  @override
  String get incomeDetailTitle => 'Detalii venituri';

  @override
  String reportExcludedNote(int count) {
    return 'Soldul nu include portofelele excluse din total ($count). Veniturile și cheltuielile acoperă în continuare toate portofelele.';
  }

  @override
  String get incomeShortLabel => 'Venit';

  @override
  String get expenseShortLabel => 'Cheltuială';

  @override
  String get reportByGroupLabel => 'Raport pe grupuri';

  @override
  String get viewGroupReportAction => 'Vezi raportul pe grupuri';

  @override
  String get debtLabel => 'Datorie';

  @override
  String get lendLabel => 'Împrumuturi';

  @override
  String get otherShortLabel => 'Altele';

  @override
  String get chooseWalletScopeTitle => 'Alege ce incluzi';

  @override
  String get reportHelpMessage =>
      'Cifrele provin din tranzacțiile înregistrate pe acest dispozitiv, pentru perioada și portofelele alese mai sus. Banii luați cu împrumut apar la Venituri, iar banii restituiți sau dați cu împrumut la Cheltuieli, fiindcă ambele schimbă soldul real al portofelului.';

  @override
  String get noDataForPeriod =>
      'Nicio tranzacție înregistrată în această perioadă';

  @override
  String get chooseGroupLabel => 'Alege grupul';

  @override
  String get chooseGroupToViewReport => 'Alege un grup ca să-i vezi raportul';

  @override
  String get dailyAverageLabel => 'Media zilnică';

  @override
  String get compareToThreeMonthsAvgLabel => 'Compară cu media pe 3 luni';

  @override
  String get showAction => 'Arată';

  @override
  String get hideAction => 'Ascunde';

  @override
  String get detailsTabLabel => 'Detalii';

  @override
  String get trendTabLabel => 'Tendință';

  @override
  String get transactionListLink => 'Lista tranzacțiilor';

  @override
  String get overspent => 'Depășit';

  @override
  String get remainingThisMonth => 'Rămas luna aceasta';

  @override
  String get noIncomeRecordedThisMonth =>
      'Niciun venit înregistrat luna aceasta';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Ai cheltuit $percent% din venituri';
  }

  @override
  String get quickActions => 'Acțiuni rapide';

  @override
  String get goals => 'Obiective';

  @override
  String get proPlan => 'Plan Pro';

  @override
  String get recentTransactions => 'Tranzacții recente';

  @override
  String get viewAll => 'Vezi tot';

  @override
  String get noTransactionsYet => 'Nicio tranzacție încă';

  @override
  String get topSpending => 'Cele mai mari cheltuieli';

  @override
  String get noExpensesThisMonth =>
      'Nicio cheltuială înregistrată luna aceasta';

  @override
  String get countedTowardTotal => 'Incluse în total';

  @override
  String get notCountedTowardTotal => 'Neincluse în total';

  @override
  String get done => 'Gata';

  @override
  String get edit => 'Editează';

  @override
  String get grandTotal => 'Total general';

  @override
  String get grandTotalHelpText =>
      'Soldul total al portofelelor incluse în total, fără cele pe care le-ai exclus. Portofelele în alte monede apar separat, deoarece aplicația nu convertește valutele.';

  @override
  String get addWallet => 'Adaugă portofel';

  @override
  String get linkService => 'Conectează un serviciu';

  @override
  String deleteWalletTitle(String name) {
    return 'Ștergi „$name”?';
  }

  @override
  String get deleteWalletMessage =>
      'Toate tranzacțiile din acest portofel se șterg odată cu el și nu pot fi recuperate. Transferurile deja trimise în alte portofele rămân acolo.';

  @override
  String get delete => 'Șterge';

  @override
  String get addWalletTitle => 'Adaugă portofel';

  @override
  String get chooseWalletType => 'Alege tipul portofelului';

  @override
  String get walletTypeCash => 'Numerar';

  @override
  String get walletTypeCashSubtitle => 'Bani în mână';

  @override
  String get walletTypeBank => 'Bancă';

  @override
  String get walletTypeBankSubtitle => 'Cont bancar, card de debit';

  @override
  String get walletTypeEWallet => 'Portofel electronic';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Portofel de economii';

  @override
  String get walletTypeSavingsSubtitle => 'Bani economisiți';

  @override
  String get later => 'Mai târziu';

  @override
  String get currencyLabel => 'Monedă';

  @override
  String get currencyListLoadError =>
      'Lista monedelor nu a putut fi încărcată. Verifică conexiunea și încearcă din nou.';

  @override
  String get linkedBank => 'Bancă asociată';

  @override
  String get notLinked => 'Neasociat';

  @override
  String get noNoteYet => 'Nicio notă încă';

  @override
  String get excludeFromTotal => 'Exclude din total';

  @override
  String get excludeFromTotalHelpText =>
      'Exclude acest portofel din soldul total afișat pe ecranul principal';

  @override
  String get action => 'Acțiune';

  @override
  String get transferToAnotherWallet => 'Transferă în alt portofel';

  @override
  String get deleteWallet => 'Șterge portofelul';

  @override
  String get currencyVnd => 'Dong vietnamez';

  @override
  String get currencyUsd => 'Dolar american';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Obiectivele nu au putut fi încărcate';

  @override
  String get addGoal => 'Adaugă obiectiv';

  @override
  String get noGoalsYet => 'Niciun obiectiv încă';

  @override
  String get goalExplanation =>
      'Un obiectiv este un portofel de economii cu o sumă-țintă: când pui bani în el, obiectivul avansează automat, fără alți pași.';

  @override
  String get createGoal => 'Creează obiectiv';

  @override
  String get goalReached => 'Obiectiv atins 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'mai trebuie $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days de zile',
      few: '$days zile',
      one: '$days zi',
    );
    return 'întârziere de $_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'au mai rămas $days de zile',
      few: 'au mai rămas $days zile',
      one: 'a mai rămas $days zi',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'trebuie $amount/lună';
  }

  @override
  String get goalStatusCompleted => 'Finalizat';

  @override
  String get goalStatusOverdue => 'Întârziat';

  @override
  String get goalStatusInProgress => 'În curs';

  @override
  String get editWallet => 'Editează portofelul';

  @override
  String addWalletTypeTitle(String type) {
    return 'Adaugă $type';
  }

  @override
  String get walletName => 'Numele portofelului';

  @override
  String get walletNameHint => 'de ex. Numerar';

  @override
  String get currentAmount => 'Suma actuală';

  @override
  String get initialBalance => 'Sold inițial';

  @override
  String get chooseBank => 'Alege banca';

  @override
  String get goalTarget => 'Țintă';

  @override
  String get endDate => 'Data de încheiere';

  @override
  String get noDeadlineSet => 'Fără termen';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Exclude acest portofel din soldul total';

  @override
  String get save => 'Salvează';

  @override
  String get keypadDone => 'GATA';

  @override
  String get needAtLeastTwoWallets =>
      'Ai nevoie de cel puțin 2 portofele ca să transferi bani.\nCreează mai întâi încă un portofel.';

  @override
  String get fromWallet => 'Din portofelul';

  @override
  String get transferFromWalletTitle => 'Transferă din portofelul';

  @override
  String get toWallet => 'În portofelul';

  @override
  String get transferToWalletTitle => 'Transferă în portofelul';

  @override
  String get transferAmount => 'Suma de transferat';

  @override
  String get receivedAmount => 'Suma primită';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Cele două portofele au monede diferite ($from → $to), așa că trebuie să introduci suma primită efectiv.';
  }

  @override
  String get transferDate => 'Data transferului';

  @override
  String get afterTransfer => 'După transfer';

  @override
  String get balanceAdjustmentTitle => 'Ajustează soldul';

  @override
  String get currentBalanceLabel => 'Sold actual';

  @override
  String get actualBalanceLabel => 'Sold real';

  @override
  String get chooseWalletToAdjustTitle => 'Alege portofelul de ajustat';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Soldul corespunde deja, nu e nevoie de ajustare.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Soldul va crește cu $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Soldul va scădea cu $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Sold ajustat';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Soldul nu a putut fi ajustat: $message';
  }

  @override
  String get duplicate => 'Duplică';

  @override
  String get deleteTransactionAction => 'Șterge tranzacția';

  @override
  String get deleteTransferConfirmMessage =>
      'Ștergi acest transfer? Ambele părți, din ambele portofele, vor fi șterse.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Ștergi „$title”? Soldul portofelului va fi recalculat.';
  }

  @override
  String get editTransaction => 'Editează tranzacția';

  @override
  String get addTransaction => 'Adaugă tranzacție';

  @override
  String get chooseAccount => 'Alege contul';

  @override
  String get amount => 'Sumă';

  @override
  String get category => 'Categorie';

  @override
  String get allWallets => 'Toate portofelele';

  @override
  String get selectedWalletFallback => 'Portofelul selectat';

  @override
  String get searchTransactionsTooltip => 'Caută tranzacții';

  @override
  String get searchByNameNoteCategoryHint => 'Caută după nume, notă, categorie';

  @override
  String get closeSearchTooltip => 'Închide căutarea';

  @override
  String get optionsTooltip => 'Opțiuni';

  @override
  String get fromDate => 'De la data';

  @override
  String get toDate => 'Până la data';

  @override
  String get moneyIn => 'Intrări';

  @override
  String get moneyOut => 'Ieșiri';

  @override
  String get walletTransferRow => 'Transfer între portofele';

  @override
  String get transferMovedInsideTooltip =>
      'Bani mutați între propriile portofele.\nNu sunt venit sau cheltuială, deci nu apar în cele două rânduri de mai sus.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Bani transferați din alt portofel al tău.\nNu sunt venit sau cheltuială, deci nu apar în cele două rânduri de mai sus.';

  @override
  String get balanceAdjustmentRow => 'Ajustare de sold';

  @override
  String get balanceAdjustmentTooltip =>
      'Soldul portofelului a fost corectat ca să corespundă realității.\nNu e venit sau cheltuială, deci nu apare în cele două rânduri de mai sus.';

  @override
  String get viewByGroupMenuItem => 'Vezi pe grupuri';

  @override
  String get bulkDeleteMenuItem => 'Șterge mai multe tranzacții';

  @override
  String get adjustBalanceMenuItem => 'Ajustează soldul';

  @override
  String get syncWalletMenuItem => 'Sincronizează portofelul';

  @override
  String get syncWalletSuccessLog => 'Sincronizat';

  @override
  String syncWalletFailedLog(String message) {
    return 'Sincronizare eșuată: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Selectate: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Anulează selecția';

  @override
  String get deleteSelectedAction => 'Șterge';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții',
      few: '$count tranzacții',
      one: '$count tranzacție',
    );
    return 'Ștergi $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Soldurile portofelelor vor fi recalculate. Pentru transferurile selectate se șterge și partea corespunzătoare din celălalt portofel.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Tranzacții care nu au putut fi șterse: $failed/$total. $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții șterse',
      few: '$count tranzacții șterse',
      one: '$count tranzacție ștearsă',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Selectează mai multe';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Nicio tranzacție încărcată nu corespunde cu „$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Tranzacții încărcate care corespund cu „$keyword”: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Se iau în calcul doar tranzacțiile în $currency. Portofelele în $walletNames nu sunt adunate aici.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Sold $name';
  }

  @override
  String get balanceLabel => 'Sold';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de portofele ascunse',
      few: '$count portofele ascunse',
      one: '$count portofel ascuns',
    );
    return 'Sold (inclusiv $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Tranzacțiile nu au putut fi încărcate';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Nicio tranzacție în „$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Nicio tranzacție nu corespunde cu „$keyword”';
  }

  @override
  String transferToWalletName(String name) {
    return 'Către $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'De la $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Toate tranzacțiile sunt afișate ($count)';
  }

  @override
  String get noWalletsShort => 'Niciun portofel încă';

  @override
  String get allWalletsSubtitle =>
      'Reunește tranzacțiile din toate portofelele tale';

  @override
  String get budgetTitle => 'Buget';

  @override
  String get previousMonth => 'Luna anterioară';

  @override
  String get nextMonth => 'Luna următoare';

  @override
  String monthSlashYear(int month, int year) {
    return 'Luna $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Bugetele nu au putut fi încărcate';

  @override
  String get noBudgetsYet => 'Niciun buget încă';

  @override
  String get createBudgetToTrackSpending =>
      'Creează un buget ca să-ți urmărești cheltuielile';

  @override
  String get createBudget => 'Creează buget';

  @override
  String get spentLabel => 'Cheltuit';

  @override
  String get overLimit => 'Depășit';

  @override
  String get remaining => 'Rămas';

  @override
  String get deleteBudgetTitle => 'Șterge bugetul';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Ștergi limita „$name”?';
  }

  @override
  String get overallTotal => 'Total general';

  @override
  String get editBudget => 'Editează bugetul';

  @override
  String get addBudget => 'Adaugă buget';

  @override
  String get lockedFieldsNote =>
      'Categoria și perioada nu pot fi schimbate după creare. Ca să le schimbi, șterge bugetul și creează unul nou.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Există deja un buget general pentru perioada $range. Editează-l în loc să creezi altul.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Un buget pentru categoria $category se suprapune deja cu perioada $range.';
  }

  @override
  String get budgetCalculationTitle => 'Cum se calculează bugetul';

  @override
  String get budgetCalculationExplanation =>
      'Suma cheltuită include doar cheltuielile din perioada exactă și din portofelele în aceeași monedă. Tranzacțiile înregistrate în avans pentru perioada următoare nu se iau încă în calcul. Fiecare categorie poate avea un singur buget pe perioadă, iar perioadele nu se pot suprapune.';

  @override
  String get periodTypeLabel => 'Tip de perioadă';

  @override
  String get choosePeriodType => 'Alege tipul de perioadă';

  @override
  String get periodTypeDay => 'Zi';

  @override
  String get periodTypeWeek => 'Săptămână';

  @override
  String get periodTypeMonth => 'Lună';

  @override
  String get periodTypeQuarter => 'Trimestru';

  @override
  String get periodTypeYear => 'An';

  @override
  String get periodTypeAll => 'Toate';

  @override
  String get periodTypeCustom => 'Personalizat';

  @override
  String get timeRangeSheetTitle => 'Interval de timp';

  @override
  String get periodAppliedLabel => 'Perioada aplicată';

  @override
  String get customStartDateLabel => 'De la';

  @override
  String get customEndDateLabel => 'Până la';

  @override
  String get repeatBudgetLabel => 'Repetă';

  @override
  String get repeatBudgetHelpText =>
      'Când se încheie această perioadă, următoarea se creează automat, cu aceeași durată și aceeași limită.';

  @override
  String get editRecurringTransactionTitle => 'Editează tranzacția recurentă';

  @override
  String get recurringTransactionTitle => 'Tranzacție recurentă';

  @override
  String get descriptionLabel => 'Descriere';

  @override
  String get walletLabel => 'Portofel';

  @override
  String get loadingEllipsis => 'Se încarcă...';

  @override
  String get repeatLabel => 'Repetă';

  @override
  String get startFrom => 'Începe pe';

  @override
  String get endLabel => 'Se încheie';

  @override
  String get noLimit => 'Fără limită';

  @override
  String get dayOfMonthLabel => 'Ziua din lună';

  @override
  String followStartDate(int day) {
    return 'La fel ca data de început ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Ziua $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' în ziua $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, înregistrează automat $amount ($category) în portofelul $wallet.';
  }

  @override
  String get couldNotLoadList => 'Lista nu a putut fi încărcată';

  @override
  String get addRule => 'Adaugă regulă';

  @override
  String get noRecurringTransactionsYet => 'Nicio tranzacție recurentă încă';

  @override
  String get recurringTransactionExplanation =>
      'Creează reguli pentru lucruri care se repetă, precum chiria, salariul sau abonamentele: aplicația înregistrează automat tranzacția la scadență.';

  @override
  String nextOccurrence(String date) {
    return 'Următoarea: $date';
  }

  @override
  String get paused => 'În pauză';

  @override
  String get holdToDelete => 'Ține apăsat pentru a șterge';

  @override
  String get deleteRuleTitle => 'Șterge regula';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Ștergi „$description”? Tranzacțiile deja generate se păstrează.';
  }

  @override
  String get editReminder => 'Editează mementoul';

  @override
  String get newReminder => 'Memento nou';

  @override
  String get whatToRemind => 'Ce să-ți amintim';

  @override
  String get whatToRemindHint => 'De ex. Plata chiriei';

  @override
  String get reminderTypeLabel => 'Tip de memento';

  @override
  String get typeBill => 'Factură';

  @override
  String get typeCustom => 'Personalizat';

  @override
  String get reminderDateLabel => 'Data mementoului';

  @override
  String get reminderTimeLabel => 'Ora mementoului';

  @override
  String get relatedBudgetLabel => 'Buget asociat';

  @override
  String get relatedGoalLabel => 'Obiectiv asociat';

  @override
  String get notAttached => 'Neasociat';

  @override
  String get reminderHintText =>
      'Telefonul îți va afișa o notificare la ora mementoului, chiar și offline.';

  @override
  String get noBudgetsToAttach => 'Niciun buget de asociat încă.';

  @override
  String get noGoalsToAttach => 'Niciun obiectiv de asociat încă.';

  @override
  String get reminderHintWeb =>
      'Versiunea web nu poate trimite notificări, așa că verifică secțiunea Mementouri ca să vezi ce e scadent. Folosește aplicația de pe telefon ca să fii anunțat la timp.';

  @override
  String get remindersTitle => 'Mementouri';

  @override
  String get couldNotLoadReminders => 'Mementourile nu au putut fi încărcate';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'De făcut';

  @override
  String get doneSection => 'Gata';

  @override
  String get addReminder => 'Adaugă memento';

  @override
  String get noRemindersYet => 'Niciun memento încă';

  @override
  String get reminderListExplanation =>
      'Ține evidența lucrurilor cu termen, precum chiria, datoriile sau verificarea bugetului, ca să nu uiți nimic.';

  @override
  String get unmark => 'Debifează';

  @override
  String get markDone => 'Marchează ca făcut';

  @override
  String get holdToDeleteMultiline => 'Ține apăsat\npentru a șterge';

  @override
  String dueNow(String time) {
    return 'Scadent acum — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days de zile întârziere',
      few: '$days zile întârziere',
      one: '$days zi întârziere',
    );
    return '$_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'Astăzi $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Mâine $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'au mai rămas $days de zile',
      few: 'au mai rămas $days zile',
      one: 'a mai rămas $days zi',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Șterge mementoul';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Ștergi „$title”?';
  }

  @override
  String get upgradePlanPageTitle => 'Treci la alt plan';

  @override
  String get upgradeAccountHeading => 'Treci la un cont superior';

  @override
  String get inUse => 'În uz';

  @override
  String expiresOn(String date) {
    return 'Expiră pe $date';
  }

  @override
  String get logoutDeviceTooltip => 'Deconectează acest dispozitiv';

  @override
  String get logoutDeviceTitle => 'Deconectezi acest dispozitiv?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName va fi deconectat și va trebui să te conectezi din nou pe el.\n\nDatele tale nu sunt afectate: portofelele, tranzacțiile și bugetele rămân pe server.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Dispozitive folosite: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Ai atins limita. Deconectează un dispozitiv înainte să adaugi altul.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max de portofele',
      few: '$max portofele',
      one: '$max portofel',
    );
    return 'Planul gratuit permite cel mult $_temp0. Ai nevoie de Premium ca să creezi mai multe.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Planul gratuit nu permite crearea de categorii de cheltuieli. Le poți folosi în continuare pe cele incluse.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Planul gratuit nu permite crearea de categorii de cheltuieli. Alege o categorie inclusă pentru: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Numărul maxim de dispozitive depinde de abonamentul tău.';

  @override
  String get deviceCalculationTitle => 'Cum se numără dispozitivele';

  @override
  String get deviceCalculationExplanation =>
      'Fiecare dispozitiv se numără o singură dată, chiar dacă te conectezi de mai multe ori pe el. Deconectarea eliberează locul imediat. Reinstalarea aplicației contează ca dispozitiv nou.';

  @override
  String get noDevicesRecordedYet => 'Niciun dispozitiv înregistrat încă';

  @override
  String get pullToReloadHint =>
      'Trage în jos ca să reîncarci. Dacă lista e tot goală, încearcă să te conectezi din nou.';

  @override
  String get currentDeviceBadge => 'Acest dispozitiv';

  @override
  String lastActive(String label) {
    return 'Activ: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices de dispozitive',
      few: '$maxDevices dispozitive',
      one: '$maxDevices dispozitiv',
    );
    return 'Ai atins limita de $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Alege un dispozitiv de deconectat, apoi acesta va fi conectat.';

  @override
  String get phoneNumberLabel => 'Număr de telefon';

  @override
  String get phoneNumberHint => 'De ex. 0912345678';

  @override
  String get dateOfBirthLabel => 'Data nașterii';

  @override
  String get notSetYet => 'Nesetat';

  @override
  String get addressLabel => 'Adresă';

  @override
  String get addressHint => 'De ex. Str. ABC nr. 1, Sectorul 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Convertește din altă monedă';

  @override
  String get convertCurrencyTitle => 'Convertește la cursul valutar';

  @override
  String get convertFromLabel => 'De la';

  @override
  String get convertAmountHint => 'Introdu o sumă';

  @override
  String get applyAction => 'Aplică';

  @override
  String get checkRateAction => 'Vezi cursul';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Convertit din $amount la un curs de referință.';
  }

  @override
  String get convertHelperNote =>
      'Doar o sugestie la introducerea sumei — nu se aplică automat soldurilor sau totalurilor.';

  @override
  String get insightWeekTitle => 'Săptămâna aceasta față de cea trecută';

  @override
  String get insightMonthTitle => 'Luna aceasta față de cea trecută';

  @override
  String get thisWeekLabel => 'Săptămâna aceasta';

  @override
  String get lastWeekLabel => 'Săptămâna trecută';

  @override
  String get thisMonthLabel => 'Luna aceasta';

  @override
  String get noPreviousPeriodToCompare =>
      'Nicio informație pentru perioada anterioară';

  @override
  String get insightHelpText =>
      'Compară intrările și ieșirile dintre două perioade consecutive — doar orientativ, fără efect asupra soldurilor sau a totalurilor salvate.';

  @override
  String get settingsTitle => 'Setări';

  @override
  String get displaySection => 'Afișare';

  @override
  String get systemSection => 'Sistem';

  @override
  String get databaseSection => 'Bază de date';

  @override
  String get firstDayOfWeekLabel => 'Prima zi a săptămânii';

  @override
  String get weekdayMonday => 'Luni';

  @override
  String get weekdaySunday => 'Duminică';

  @override
  String get moneyDisplayStyleLabel => 'Afișarea sumelor';

  @override
  String get moneyAbbreviateLabel => 'Prescurtează sumele mari';

  @override
  String get moneyShowCurrencyUnitLabel => 'Afișează moneda';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Afișează mereu zecimalele';

  @override
  String get moneyDecimalSeparatorSection => 'Separator zecimal';

  @override
  String get moneyNegativeStyleSection => 'Stilul numerelor pozitive/negative';

  @override
  String get moneyNegativeStyleDefault => 'Culoare implicită';

  @override
  String get moneyNegativeStyleSign => 'Folosește semnul +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Folosește paranteze ( )';

  @override
  String get dateFormatLabel => 'Formatul datei';

  @override
  String get overviewDisplayModeLabel => 'Modul de afișare al sumarului';

  @override
  String get chooseOverviewDisplayMode => 'Alege modul de afișare';

  @override
  String get overviewModeMoneyInOut => 'Intrări/Ieșiri';

  @override
  String get overviewModeBalance => 'Sold inițial/final';

  @override
  String get openingBalanceLabel => 'Sold inițial';

  @override
  String get closingBalanceLabel => 'Sold final';

  @override
  String get todayAllowance => 'De cheltuit azi';

  @override
  String get todayAllowanceOver => 'Peste bugetul lunii';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'au mai rămas $days de zile',
      few: 'au mai rămas $days zile',
      one: 'a mai rămas $days zi',
    );
    return 'Pe baza bugetelor lunare, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Limite lunare';

  @override
  String periodLimitTitle(String period) {
    return 'Limite: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days de zile rămase',
      few: '$days zile rămase',
      one: '$days zi rămasă',
    );
    return '$_temp0, $amount pe zi';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'au mai rămas $days de zile',
      few: 'au mai rămas $days zile',
      one: 'a mai rămas $days zi',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Lunare';

  @override
  String get budgetGroupOther => 'Alte perioade';

  @override
  String budgetOverBy(String amount) {
    return 'Depășit cu $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Rămas: $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limită $amount';
  }

  @override
  String get budgetProjected => 'Estimat';

  @override
  String get noBudgetsForFilter => 'Niciun buget cu acest tip de perioadă';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Buget $name: mai ai $left, după aceasta $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Buget $name: mai ai $left, aceasta îl depășește cu $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Buget $name: deja depășit cu $over';
  }

  @override
  String get filterAll => 'Toate';

  @override
  String get filterExpense => 'Cheltuială';

  @override
  String get filterIncome => 'Venit';

  @override
  String get filterDebt => 'Datorie';

  @override
  String get filterTransfer => 'Transfer';

  @override
  String get noTransactionsOfType =>
      'Nicio tranzacție de acest tip în această perioadă';

  @override
  String get moneyDifference => 'Diferență';

  @override
  String get otherCategory => 'Altele';

  @override
  String get accountGroupMoney => 'Banii mei';

  @override
  String get accountGroupSecurity => 'Securitate și setări';

  @override
  String get freePlanShort => 'Gratuit';

  @override
  String get yesterdayShort => 'Ieri';

  @override
  String get todayShort => 'Astăzi';

  @override
  String get themeDark => 'Întunecată';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get forgotPassword => 'Ai uitat parola?';

  @override
  String get forgotPasswordTitle => 'Parolă uitată';

  @override
  String get forgotPasswordIntro =>
      'Introdu adresa de e-mail cu care te-ai înregistrat. Îți trimitem un link pentru o parolă nouă.';

  @override
  String get sendResetLink => 'Trimite linkul';

  @override
  String get backToLogin => 'Înapoi la conectare';

  @override
  String get resendResetLink => 'Nu l-ai primit? Trimite din nou';

  @override
  String get resetLinkSentTitle => 'Verifică-ți e-mailul';

  @override
  String resetLinkSentMessage(String email) {
    return 'Dacă $email este înregistrat, vei primi un link de resetare în câteva minute. Verifică și dosarul Spam.';
  }

  @override
  String get deleteAccount => 'Șterge contul';

  @override
  String get deleteForever => 'Șterge definitiv';

  @override
  String get deleteAccountWarningTitle => 'Această acțiune nu poate fi anulată';

  @override
  String get deleteAccountWarning =>
      'Toate portofelele, tranzacțiile, bugetele, obiectivele, mementourile și planul tău actual vor fi șterse de pe server și de pe acest dispozitiv. Exportă mai întâi un CSV dacă vrei să păstrezi o copie.';

  @override
  String get deleteAccountPasswordHint => 'Introdu parola pentru confirmare';

  @override
  String get deleteAccountGoogleHint =>
      'Te-ai înregistrat cu Google și nu ai parolă?';

  @override
  String get confirmWithGoogle => 'Confirmă cu Google';

  @override
  String get deleteAccountConfirmTitle => 'Ștergi acest cont?';

  @override
  String get deleteAccountConfirmMessage =>
      'Toate datele se șterg imediat și nu pot fi recuperate.';

  @override
  String get newCategory => 'Categorie nouă';

  @override
  String get parentCategoryLabel => 'Categorie părinte';

  @override
  String get noParentCategory => 'Niciuna';

  @override
  String get futureTransactionHint =>
      'Programată: soldul se schimbă abia la această dată.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Include cheltuielile din subcategorii: $names';
  }

  @override
  String get addCategory => 'Adaugă categorie';

  @override
  String get editCategory => 'Editează categoria';

  @override
  String get categoryNameHint => 'Numele categoriei';

  @override
  String get categoryGroupLabel => 'Grup';

  @override
  String get chooseCategoryGroup => 'Alege un grup';

  @override
  String get chooseIcon => 'Alege o pictogramă';

  @override
  String get iconGroupFamily => 'Familie';

  @override
  String get iconGroupMoney => 'Bani';

  @override
  String get iconLabel => 'Pictogramă';

  @override
  String get myCategoriesSection => 'Ale tale';

  @override
  String get systemCategoriesSection => 'Incluse';

  @override
  String get noCustomCategories =>
      'Nu ai creat nicio categorie. Atinge ca să adaugi una.';

  @override
  String get categoryHidden => 'Ascunse';

  @override
  String get hideCategory => 'Ascunde';

  @override
  String get showCategory => 'Afișează din nou';

  @override
  String deleteCategoryTitle(String name) {
    return 'Ștergi categoria $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Tranzacțiile și bugetele tale nu sunt afectate. O categorie folosită poate fi doar ascunsă, nu ștearsă.';

  @override
  String get accountGroupInfo => 'Informații';

  @override
  String get contactUs => 'Contactează-ne';

  @override
  String get registerAgreement =>
      'Prin crearea unui cont, accepți [Termenii de utilizare] și [Politica de confidențialitate].';

  @override
  String get termsOfUse => 'Termeni de utilizare';

  @override
  String get privacyPolicy => 'Politica de confidențialitate';

  @override
  String get openSourceLicenses => 'Licențe open source';

  @override
  String get aboutDescription =>
      'Urmărește-ți cheltuielile, portofelele, bugetele și obiectivele de economisire.';

  @override
  String get faqCurrencyQ =>
      'De ce portofelul meu în USD nu e adunat la total?';

  @override
  String get faqCurrencyA =>
      'Fiecare monedă se calculează separat și nu se convertește niciodată. Cursurile se schimbă zilnic, deci un total combinat nu ar fi un sold real.';

  @override
  String get faqFutureQ => 'Tranzacțiile viitoare se scad din buget?';

  @override
  String get faqFutureA =>
      'Încă nu. O tranzacție înregistrată în avans contează ca cheltuită abia când îi vine data.';

  @override
  String get faqAllowanceQ => 'Cum se calculează „de cheltuit azi”?';

  @override
  String get faqAllowanceA =>
      'Este ce a rămas din bugetul lunar împărțit la zilele rămase, inclusiv astăzi. Cardul e ascuns dacă nu ai un buget lunar.';

  @override
  String get faqOfflineQ => 'Pot folosi aplicația offline?';

  @override
  String get faqOfflineA =>
      'Da, pentru portofele, tranzacții și bugete: se trimit când revii online. Categoriile, mementourile și tranzacțiile recurente au nevoie de conexiune.';

  @override
  String get faqCategoryQ => 'De ce nu pot șterge o categorie?';

  @override
  String get faqCategoryA =>
      'O categorie folosită de o tranzacție, un buget sau o regulă recurentă poate fi doar ascunsă. Nu mai apare la alegere, dar istoricul rămâne intact.';

  @override
  String get faqDeviceQ => 'Îmi pierd datele dacă schimb telefonul?';

  @override
  String get faqDeviceA =>
      'Nu. Conectează-te cu același cont și datele se descarcă automat. Deschide mai întâi aplicația online pe telefonul vechi, ca să se trimită ce ai înregistrat offline.';

  @override
  String get comingSoon => 'În curând';

  @override
  String get plansComingSoonMessage =>
      'Aceste planuri sunt încă în lucru și nu pot fi cumpărate. Tot ce e în versiunea gratuită funcționează ca de obicei.';

  @override
  String get transactionTypeLabel => 'Tip de tranzacție';

  @override
  String get categoryTypeLabel => 'Tip de categorie';

  @override
  String get clearFilter => 'Șterge filtrul';

  @override
  String get shareWallet => 'Partajează portofelul';

  @override
  String get inviteByEmail => 'Invită prin e-mail';

  @override
  String get shareWalletExplanation =>
      'Persoanele invitate trebuie să accepte înainte să vadă portofelul. Pot vedea toate tranzacțiile lui și numele categoriilor create de tine. Doar tu poți edita sau șterge portofelul și poți invita alte persoane.';

  @override
  String get shareWaiting => 'Se așteaptă acceptarea';

  @override
  String get permissionView => 'Doar vizualizare';

  @override
  String get permissionWrite => 'Poate adăuga tranzacții';

  @override
  String get permissionViewDescription =>
      'Poate vedea soldul și tranzacțiile, dar nu poate schimba nimic.';

  @override
  String get permissionWriteDescription =>
      'Poate adăuga tranzacții și le poate edita sau șterge pe ale sale.';

  @override
  String get removeMember => 'Elimină din portofel';

  @override
  String get cancelInvitation => 'Anulează invitația';

  @override
  String get shareEmptyTitle => 'Acest portofel nu e partajat încă';

  @override
  String get shareEmptyHint =>
      'Invită pe cineva prin e-mail ca să urmăriți împreună acest portofel.';

  @override
  String get inviteEmailHint => 'E-mailul persoanei invitate';

  @override
  String get inviteExplanation =>
      'Va primi un e-mail și va vedea invitația în aplicație când se conectează exact cu această adresă. Dacă nu are cont, o va vedea după ce se înregistrează cu această adresă.';

  @override
  String get sendInvitation => 'Trimite invitația';

  @override
  String get walletInvitations => 'Invitații la portofele';

  @override
  String get noInvitationsTitle => 'Nicio invitație';

  @override
  String get noInvitationsHint =>
      'Când cineva te invită la un portofel comun, invitația apare aici.';

  @override
  String get declineInvitation => 'Refuză';

  @override
  String get acceptInvitation => 'Acceptă';

  @override
  String get sharedWithMe => 'Partajate cu tine';

  @override
  String get walletOwnerLabel => 'Proprietar';

  @override
  String get yourPermissionLabel => 'Permisiunea ta';

  @override
  String get leaveWallet => 'Părăsește acest portofel';

  @override
  String get readOnlyTransactionNote => 'Poți doar să vezi această tranzacție.';

  @override
  String changePermissionTo(String permission) {
    return 'Schimbă în $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name nu va mai vedea acest portofel. Tranzacțiile adăugate de această persoană se păstrează.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Invitația trimisă la $email nu va mai funcționa.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Invitație de la $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'În așteptare: $count';
  }

  @override
  String get walletEventsShared =>
      'Persoanele care folosesc același portofel văd și evenimentele asociate acelui portofel.';

  @override
  String walletOfOwner(String name) {
    return 'Proprietar: $name';
  }

  @override
  String recordedBy(String name) {
    return 'de $name';
  }

  @override
  String get recordedByMe => 'Adăugat de tine';

  @override
  String get recorder => 'Adăugat de';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Nu vei mai vedea $wallet. Tranzacțiile adăugate de tine rămân în portofelul lui $owner.';
  }

  @override
  String get verifyEmail => 'Verifică adresa de e-mail';

  @override
  String get emailNotVerified => 'Neverificat';

  @override
  String get wrongEmailGoBack => 'Adresă greșită? Înapoi, ca s-o corectezi';

  @override
  String get verifyEmailReason =>
      'Invitațiile la portofele se trimit prin e-mail, așa că aplicația trebuie să știe că această adresă e a ta.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifică-ți e-mailul ca să vezi invitațiile';

  @override
  String verificationCodeSent(String email) {
    return 'Am trimis un cod din 6 cifre la $email. Este valabil 15 minute. Verifică și dosarul Spam.';
  }

  @override
  String get resendCode => 'Retrimite codul';

  @override
  String resendCodeIn(int seconds) {
    return 'Retrimite codul în $seconds s';
  }

  @override
  String get confirmCode => 'Verifică';

  @override
  String get appLock => 'Blocarea aplicației';

  @override
  String get appLockWithPin => 'Blochează cu PIN';

  @override
  String get appLockOn => 'Activat';

  @override
  String get appLockOff => 'Dezactivat';

  @override
  String get appLockExplain =>
      'Aplicația se blochează la redeschidere sau după ce ieși din ea 30 de secunde ori mai mult. Deconectarea dezactivează blocarea.';

  @override
  String get unlockWithBiometrics => 'Deblochează cu amprenta sau fața';

  @override
  String get biometricReason => 'Confirmă că ești tu ca să deschizi aplicația';

  @override
  String get changePin => 'Schimbă PIN-ul';

  @override
  String get createPin => 'Creează un PIN';

  @override
  String get createPinHint => 'Alege cifre pe care le știi doar tu';

  @override
  String get repeatPin => 'Repetă PIN-ul';

  @override
  String get repeatPinHint => 'Introdu din nou aceleași cifre';

  @override
  String get useFourDigitPin => 'Folosește un PIN de 4 cifre';

  @override
  String get useSixDigitPin => 'Folosește un PIN de 6 cifre';

  @override
  String get enterPin => 'Introdu PIN-ul';

  @override
  String get enterCurrentPin => 'Introdu PIN-ul actual';

  @override
  String get wrongPin => 'PIN greșit';

  @override
  String get pinMismatch => 'PIN-urile nu coincid. Ia-o de la capăt.';

  @override
  String get pinTooEasy => 'Acest PIN e prea ușor de ghicit. Alege altul.';

  @override
  String get pinErase => 'Șterge o cifră';

  @override
  String get forgotPin => 'Am uitat PIN-ul';

  @override
  String get forgotPinExplain =>
      'Contul se va deconecta. Conectează-te din nou ca să intri și să setezi un PIN nou. Datele de pe acest dispozitiv se păstrează.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds de secunde',
      few: '$seconds secunde',
      one: '$seconds secundă',
    );
    return 'Prea multe încercări greșite. Încearcă din nou peste $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Cifre introduse: $count din $total';
  }

  @override
  String get debtBook => 'Registru de datorii';

  @override
  String get addDebt => 'Adaugă datorie';

  @override
  String get debtOwedToMe => 'Mi se datorează';

  @override
  String get debtIOwe => 'Datorez';

  @override
  String get debtSettled => 'Achitate';

  @override
  String get debtTheyOweMe => 'Încă îmi datorează';

  @override
  String get debtIOweThem => 'Încă datorez';

  @override
  String get debtCollect => 'Înregistrează încasarea';

  @override
  String get debtRepay => 'Înregistrează plata';

  @override
  String get debtSetReminder => 'Setează memento';

  @override
  String get debtPerson => 'Cine dă/ia împrumutul';

  @override
  String get debtPersonHint => 'Introdu un nume';

  @override
  String debtSamePerson(String name) {
    return 'Folosește numele existent în registrul de datorii: $name';
  }

  @override
  String get debtRename => 'Redenumește sau combină';

  @override
  String debtMergeWith(String target) {
    return 'Combină cu $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Redenumești $source în $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Toate împrumuturile și rambursările lui $source vor avea numele nou.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Toate împrumuturile și rambursările lui $source vor trece la $target. Combină doar dacă este aceeași persoană, deoarece acțiunea nu poate fi anulată.';
  }

  @override
  String get debtDueDate => 'Scadență';

  @override
  String get debtNoDueDate => 'Fără scadență';

  @override
  String get debtClearDueDate => 'Șterge scadența';

  @override
  String get debtDueToday => 'Scadent astăzi';

  @override
  String get debtUnnamed => 'Fără nume';

  @override
  String get debtUnnamedHint =>
      'Adaugă un nume ca să apară în registrul de datorii';

  @override
  String get debtNotCountedYet => 'viitoare, încă neinclusă';

  @override
  String get debtPersonEmpty => 'Nimic rămas aici.';

  @override
  String get debtBookEmpty =>
      'Nicio datorie încă. Înregistrează banii dați sau luați cu împrumut, cu un nume, iar aplicația urmărește ce a rămas.';

  @override
  String get debtBookExplain =>
      'Soldurile vin din tranzacțiile de tip Datorie care au un nume. Când se restituie o parte, înregistrează o încasare sau o plată cu același nume. Dobânda se înregistrează separat, ca venit sau cheltuială.';

  @override
  String debtDueOn(String date) {
    return 'Scadent pe $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days de zile întârziere',
      few: '$days zile întârziere',
      one: '$days zi întârziere',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de datorii fără nume',
      few: '$count datorii fără nume',
      one: '$count datorie fără nume',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'De încasat de la $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'De plătit către $name: $amount';
  }

  @override
  String get quickEntry => 'Adăugare rapidă';

  @override
  String get quickEntryHint => 'de ex. cafea 12';

  @override
  String get quickEntryExamples =>
      'Scrie un rând cu o sumă și aplicația alege categoria:\n• prânz 35 ieri\n• benzină 200 luni\n• împrumutat 100 lui Andrei';

  @override
  String get quickEntryNoAmount => 'Nicio sumă încă';

  @override
  String get quickEntryEditMore => 'Editează mai mult';

  @override
  String get quickEntryDate => 'Dată';

  @override
  String get importFile => 'Importă din CSV/Excel';

  @override
  String get importIntro =>
      'Adu tranzacții din altă aplicație sau dintr-o foaie de calcul.';

  @override
  String get importHelp =>
      'Un fișier .xlsx sau .csv cu o coloană pentru dată și una pentru sumă. Coloanele pentru categorie, portofel și notă sunt folosite și ele, dacă există.\n\nVerifici totul înainte de import și poți anula imediat după.';

  @override
  String get importChooseFile => 'Alege fișierul';

  @override
  String get importOtherFile => 'Alege alt fișier';

  @override
  String get importNeedWallet =>
      'Creează cel puțin un portofel înainte de import.';

  @override
  String get importColumns => 'Coloanele din fișier';

  @override
  String get importColumnsMissing =>
      'Spune aplicației în ce coloane se află data și suma.';

  @override
  String get importColumnNone => 'Niciuna';

  @override
  String get importFieldDate => 'Dată';

  @override
  String get importFieldAmount => 'Sumă';

  @override
  String get importFieldMoneyIn => 'Intrări';

  @override
  String get importFieldMoneyOut => 'Ieșiri';

  @override
  String get importFieldType => 'Tip (venit/cheltuială)';

  @override
  String get importFieldCategory => 'Categorie';

  @override
  String get importFieldWallet => 'Portofel';

  @override
  String get importFieldCurrency => 'Monedă';

  @override
  String get importFieldNote => 'Notă';

  @override
  String get importFieldPerson => 'Cine dă/ia împrumutul';

  @override
  String get importFieldDueDate => 'Scadență';

  @override
  String get importWallets => 'Importă în portofelul';

  @override
  String get importWalletUnnamed => 'Toate tranzacțiile';

  @override
  String get importCategories => 'Categorii care nu sunt încă în aplicație';

  @override
  String get importCategoryUnnamed => 'Fără categorie indicată';

  @override
  String get importSimilarNames => 'Nume asemănătoare';

  @override
  String get importSimilarNamesHelp =>
      'Activează dacă este aceeași persoană, ca registrul de datorii să nu o împartă în două.';

  @override
  String importRecordAs(String name, String target) {
    return 'Înregistrează $name ca $target';
  }

  @override
  String get importKeepBalance => 'Păstrează soldurile portofelelor';

  @override
  String get importKeepBalanceHelp =>
      'Activează dacă soldurile sunt deja corecte: aplicația adaugă o ajustare înainte de prima tranzacție. Dezactivează pentru un portofel nou și gol.';

  @override
  String get importBalanceAfter => 'Sold după import';

  @override
  String get importSample => 'Previzualizare';

  @override
  String get importNothing => 'Nicio tranzacție nouă de importat.';

  @override
  String get importTransfersNote =>
      'Transferurile se salvează ca ajustări de sold, nu ca venit sau cheltuială.';

  @override
  String get importUndo => 'Anulează importul';

  @override
  String get importUndone => 'Import anulat. Categoriile noi se păstrează.';

  @override
  String get importFinish => 'Gata';

  @override
  String get importNoGroup =>
      'Grupurile de categorii nu sunt încărcate încă. Conectează-te la internet și încearcă din nou.';

  @override
  String importCategoryNew(String name) {
    return 'Creează „$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții',
      few: '$count tranzacții',
      one: '$count tranzacție',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de rânduri nu au putut fi importate',
      few: '$count rânduri nu au putut fi importate',
      one: '$count rând nu a putut fi importat',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Rândul $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții omise, sunt',
      few: '$count tranzacții omise, sunt',
      one: '$count tranzacție omisă, este',
    );
    return '$_temp0 deja în evidența ta.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții',
      few: '$count tranzacții',
      one: '$count tranzacție',
    );
    return 'Importă $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții importate',
      few: '$count tranzacții importate',
      one: '$count tranzacție importată',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții',
      few: '$count tranzacții',
      one: '$count tranzacție',
    );
    return '$_temp0, $from – $to';
  }

  @override
  String get events => 'Evenimente';

  @override
  String get eventAdd => 'Adaugă eveniment';

  @override
  String get eventNew => 'Eveniment nou';

  @override
  String get eventEdit => 'Editează evenimentul';

  @override
  String get eventEmpty => 'Niciun eveniment încă';

  @override
  String get eventExplanation =>
      'Grupează veniturile și cheltuielile unei ocazii, cum ar fi o călătorie sau o nuntă, ca să vezi cât a costat.';

  @override
  String get eventRunning => 'În desfășurare';

  @override
  String get eventFinished => 'Încheiate';

  @override
  String get eventLoadFailed => 'Evenimentele nu au putut fi încărcate';

  @override
  String get eventName => 'Numele evenimentului';

  @override
  String get eventNameHint => 'De exemplu: Excursie la Da Nang';

  @override
  String get eventStart => 'Data de început';

  @override
  String get eventEnd => 'Data de încheiere';

  @override
  String get eventNoEnd => 'Nesetat';

  @override
  String get eventWallet => 'Portofel';

  @override
  String get eventAllWallets => 'Toate portofelele mele';

  @override
  String get eventEndBeforeStart =>
      'Data de încheiere nu poate fi înaintea datei de început.';

  @override
  String eventFromDate(String date) {
    return 'De la $date';
  }

  @override
  String get eventSpent => 'Cheltuit';

  @override
  String get eventReceived => 'Primit';

  @override
  String get eventNothingYet => 'Nicio tranzacție';

  @override
  String get eventNoTransactions =>
      'Nicio tranzacție încă. Alege acest eveniment la „Mai multe detalii” când adaugi o tranzacție sau activează modul călătorie ca să fie ales automat.';

  @override
  String get eventNone => 'Niciun eveniment';

  @override
  String get eventChoose => 'Alege evenimentul';

  @override
  String get eventDeleteTitle => 'Șterge evenimentul';

  @override
  String eventDeleteMessage(String name) {
    return 'Ștergi „$name”? Tranzacțiile lui rămân în evidența ta.';
  }

  @override
  String get travelMode => 'Mod călătorie';

  @override
  String get travelModeHelp =>
      'Tranzacțiile noi intră automat în acest eveniment. Se dezactivează când evenimentul se încheie.';

  @override
  String get travelModeOn => 'Activat';

  @override
  String get moreDetails => 'Mai multe detalii';

  @override
  String get excludeFromReport => 'Exclude din raport';

  @override
  String get excludeFromReportHelp =>
      'Schimbă în continuare soldul portofelului, dar nu se ia în calcul la venituri, cheltuieli, bugete sau rapoarte.';

  @override
  String get excludedIncomeRow => 'Venituri excluse din raport';

  @override
  String get excludedExpenseRow => 'Cheltuieli excluse din raport';

  @override
  String get transferFee => 'Comision de transfer';

  @override
  String get transferFeeAdd => 'Adaugă un comision';

  @override
  String get transferFeeHelp =>
      'Comisionul se înregistrează ca o cheltuială separată în portofelul sursă.';

  @override
  String get transferFeeCategory => 'Categoria comisionului';

  @override
  String get transferFeeNote => 'Comision de transfer';

  @override
  String suggestedCategory(String name) {
    return 'Sugestie: $name';
  }

  @override
  String get walletTypeCredit => 'Card de credit';

  @override
  String get walletTypeCreditSubtitle =>
      'Urmărește limita, cât datorezi și scadența';

  @override
  String get creditLimit => 'Limită de credit';

  @override
  String get creditOwed => 'Suma datorată';

  @override
  String get creditOwedAtStart => 'Suma datorată inițial';

  @override
  String get creditOwedHelp =>
      'Introdu soldul de pe ultimul extras. Fiecare cheltuială cu cardul crește datoria; banii transferați pe card o achită.';

  @override
  String get creditAvailable => 'Credit disponibil';

  @override
  String get statementDay => 'Ziua extrasului';

  @override
  String get paymentDueDay => 'Ziua scadenței';

  @override
  String dayOfEveryMonth(int day) {
    return 'Ziua $day a fiecărei luni';
  }

  @override
  String get dayOfMonthNote =>
      'În lunile fără această zi se folosește ultima zi a lunii.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'în $days de zile',
      few: 'în $days zile',
      one: 'mâine',
      zero: 'astăzi',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'scadent în $days de zile',
      few: 'scadent în $days zile',
      one: 'scadent mâine',
      zero: 'scadent azi',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Datorezi $amount';
  }

  @override
  String get nextDueDate => 'Următoarea scadență';

  @override
  String get payCredit => 'Achită cardul';

  @override
  String get archived => 'Arhivate';

  @override
  String get archiveWallet => 'Arhivează portofelul';

  @override
  String get unarchiveWallet => 'Folosește din nou acest portofel';

  @override
  String archiveWalletTitle(String name) {
    return 'Arhivezi portofelul $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Portofelul dispare din listele de selecție și nu mai intră în soldul total. Tranzacțiile lui vechi rămân în evidență și în rapoarte.\n\nTranzacțiile recurente ale acestui portofel se dezactivează. Dacă îl folosești din nou, trebuie să le reactivezi tu.';

  @override
  String get archivedWalletNote =>
      'Acest portofel e arhivat, așa că nu poți adăuga tranzacții în el.';

  @override
  String get walletEditHint =>
      'Trage de mânerul din stânga ca să schimbi ordinea. Dezactivează comutatorul ca să lași portofelul în afara totalului.';

  @override
  String get walletCategories => 'Categoriile portofelului';

  @override
  String get walletCategoriesAll => 'Folosește toate categoriile';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de categorii dezactivate',
      few: '$count categorii dezactivate',
      one: '$count categorie dezactivată',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Categoriile dezactivate nu mai apar când adaugi o tranzacție în acest portofel. Tranzacțiile vechi și rapoartele nu se schimbă.';

  @override
  String get turnAllOn => 'Activează tot';

  @override
  String get turnAllOff => 'Dezactivează tot';

  @override
  String get categoryWallets => 'Portofele care o folosesc';

  @override
  String get categoryWalletsHelp =>
      'Dacă o dezactivezi pentru un portofel, categoria nu mai apare când adaugi o tranzacție acolo. Tranzacțiile vechi și rapoartele nu se schimbă.';

  @override
  String get mergeCategory => 'Îmbină cu alta';

  @override
  String get mergeAction => 'Îmbină';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Îmbini $source cu $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de tranzacții se mută',
      few: '$count tranzacții se mută',
      one: '$count tranzacție se mută',
    );
    return '$_temp0 în $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de subcategorii se mută',
      few: '$count subcategorii se mută',
      one: '$count subcategorie se mută',
    );
    return '$_temp0 în $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de bugete se mută',
      few: '$count bugete se mută',
      one: '$count buget se mută',
    );
    return '$_temp0 în $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de bugete se șterg',
      few: '$count bugete se șterg',
      one: '$count buget se șterge',
    );
    return '$_temp0, deoarece $target are deja unul pentru acea perioadă.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Categoria $source se șterge. Această acțiune nu poate fi anulată.';
  }

  @override
  String get noMergeTarget =>
      'Nu există o categorie de același tip cu care să fie îmbinată.';

  @override
  String get sortCategories => 'Sortează';

  @override
  String get sortByName => 'După nume';

  @override
  String get sortByFrequency => 'Cele mai folosite';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de tranzacții',
      few: '$countString tranzacții',
      one: '$countString tranzacție',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Sold la sfârșitul zilei';

  @override
  String get viewMode => 'Mod de vizualizare';

  @override
  String get viewByTransaction => 'Pe tranzacții';

  @override
  String get viewByCategory => 'Pe categorii';

  @override
  String get viewCalendar => 'Calendar';

  @override
  String get calendarTitle => 'Calendarul tranzacțiilor';

  @override
  String get calendarDayEmpty => 'Nicio tranzacție în această zi.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Zilele din calendar arată doar $currency. Atinge o zi ca să vezi toate tranzacțiile.';
  }

  @override
  String get advancedSearch => 'Căutare avansată';

  @override
  String get searchResults => 'Rezultatele căutării';

  @override
  String get searchResetFilters => 'Resetează';

  @override
  String get allCategoriesOption => 'Toate categoriile';

  @override
  String get amountFrom => 'Sumă de la';

  @override
  String get amountTo => 'Sumă până la';

  @override
  String get anyDate => 'Oricare';

  @override
  String get amountRangeInvalid => 'Suma minimă nu poate depăși suma maximă.';

  @override
  String get searchNothingFound =>
      'Nicio tranzacție găsită. Încearcă mai puține condiții.';

  @override
  String get searchTotalsNote =>
      'Intrările și ieșirile nu includ transferurile, ajustările de sold și tranzacțiile excluse din rapoarte.';

  @override
  String get duplicateTitle => 'Duplică tranzacția';

  @override
  String get duplicateNotCopied => 'Fotografiile și scadența nu se copiază.';

  @override
  String get duplicateEditFirst => 'Editează înainte de salvare';

  @override
  String get duplicateDone => 'Tranzacție duplicată';

  @override
  String duplicateDoneOn(String date) {
    return 'Tranzacția nouă are data $date.';
  }

  @override
  String get viewAction => 'Vezi';

  @override
  String get previousDay => 'Ziua anterioară';

  @override
  String get nextDay => 'Ziua următoare';

  @override
  String get photos => 'Fotografii';

  @override
  String photosHelp(int max) {
    return 'Bonuri, facturi... fotografii: cel mult $max.';
  }

  @override
  String get addPhoto => 'Adaugă fotografie';

  @override
  String get removePhoto => 'Elimină fotografia';

  @override
  String get takePhoto => 'Fă o fotografie';

  @override
  String get chooseFromLibrary => 'Alege din galerie';

  @override
  String get photoOpenFailed =>
      'Camera sau galeria nu a putut fi deschisă. Verifică permisiunile aplicației în setările dispozitivului.';

  @override
  String photoUnsupported(int size) {
    return 'Această fotografie nu poate fi folosită. Alege un fișier JPG, PNG sau WebP sub $size MB.';
  }

  @override
  String get photoLoadFailed => 'Fotografie neîncărcată';

  @override
  String photoCounter(int index, int total) {
    return 'Fotografia $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Bugetul acoperă';

  @override
  String get budgetScopeTotalHelp => 'Toate cheltuielile din perioadă';

  @override
  String get budgetScopeCategoriesHelp =>
      'Una sau mai multe categorii cu o limită comună';

  @override
  String get remainingCategories => 'Categoriile rămase';

  @override
  String get budgetScopeRemainingHelp =>
      'Cheltuielile din categoriile fără buget propriu pentru aceeași perioadă';

  @override
  String doneWithCount(int count) {
    return 'Gata ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Inclus în $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Bugetul „$name” există deja pentru $range. Editează-l sau alege alte categorii ori altă perioadă.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names și încă $count';
  }

  @override
  String get finishedBudgets => 'Bugete încheiate';

  @override
  String get noFinishedBudgets =>
      'Niciun buget încheiat încă. Bugetele apar aici după ce li se termină perioada.';

  @override
  String get firstDayOfMonthLabel => 'Prima zi a lunii';

  @override
  String get firstDayOfMonthHelp =>
      'Alege ziua de salariu, astfel încât „luna aceasta” să țină din acea zi până în ziua dinaintea ei din luna următoare. Se aplică sumarului, tranzacțiilor, rapoartelor și bugetelor noi de pe acest dispozitiv. Bugetele existente își păstrează perioada.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Media ultimelor $count de luni',
      few: 'Media ultimelor $count luni',
      one: 'Media lunii precedente',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Luna anterioară';

  @override
  String get byMemberTitle => 'Pe membri';

  @override
  String get byMemberMe => 'Tu';

  @override
  String get bills => 'Facturi';

  @override
  String get billAdd => 'Adaugă factură';

  @override
  String get billEdit => 'Editează factura';

  @override
  String get billEmpty => 'Nicio factură încă';

  @override
  String get billExplanation =>
      'Curent, apă, internet, taxe școlare... Primești un memento când o factură e scadentă și se înregistrează doar când apeși Plătește.';

  @override
  String get billOverdue => 'Întârziat';

  @override
  String get billDueSoon => 'Scadente în 7 zile';

  @override
  String get billLater => 'Viitoare';

  @override
  String get billFinished => 'Încheiate';

  @override
  String get billPay => 'Plătește';

  @override
  String get billSkip => 'Sari peste această perioadă';

  @override
  String billSkipTitle(String date) {
    return 'Sari peste perioada $date?';
  }

  @override
  String get billSkipMessage =>
      'Factura trece la perioada următoare și nu se înregistrează nicio cheltuială.';

  @override
  String get billFinish => 'Încheie factura';

  @override
  String get billResume => 'Reia factura';

  @override
  String get billDeleteTitle => 'Ștergi factura?';

  @override
  String billDeleteMessage(String name) {
    return 'Ștergi „$name”? Plățile deja înregistrate rămân în tranzacții.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Scadent pe $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days de zile',
      few: '$days zile',
      one: '$days zi',
    );
    return 'întârziere de $_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Ultima perioadă încheiată: $date';
  }

  @override
  String get billFirstDue => 'Prima scadență';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de facturi',
      few: '$count facturi',
      one: '$count factură',
    );
    return '$_temp0 de plătit';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, îți amintește să plătești $amount ($category) din $wallet. Poți schimba suma la fiecare plată.';
  }

  @override
  String billActionFailed(String message) {
    return 'Nu a funcționat: $message';
  }

  @override
  String get exportFile => 'Exportă în CSV/Excel';

  @override
  String get exportTitle => 'Exportă tranzacțiile';

  @override
  String get exportRange => 'Interval de timp';

  @override
  String get exportAllTime => 'Toată perioada';

  @override
  String get exportLastMonth => 'Luna trecută';

  @override
  String get exportThisYear => 'Anul acesta';

  @override
  String get exportCustomRange => 'Personalizat';

  @override
  String get exportType => 'Tip de tranzacție';

  @override
  String get exportAllTypes => 'Toate';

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
      other: '$count de tranzacții vor fi exportate',
      few: '$count tranzacții vor fi exportate',
      one: '$count tranzacție va fi exportată',
    );
    return '$_temp0.';
  }

  @override
  String get exportNothing =>
      'Nicio tranzacție nu corespunde acestei selecții.';

  @override
  String get exportTypeNote =>
      'Transferurile și ajustările de sold sunt incluse doar cu „Toate”.';

  @override
  String get exportOfflineNote =>
      'Ești offline, așa că fișierul conține doar datele aflate deja pe acest dispozitiv.';

  @override
  String get exportAction => 'Exportă';

  @override
  String exportFailed(String message) {
    return 'Exportul a eșuat: $message';
  }

  @override
  String get widgetAdd => 'Adaugă tranzacție';

  @override
  String get agree => 'Accept';

  @override
  String get send => 'Trimite';

  @override
  String get skip => 'Omite';

  @override
  String get viewPlans => 'Vezi planurile';

  @override
  String get aiUnavailable =>
      'Această funcție nu e disponibilă. Verifică conexiunea și încearcă mai târziu.';

  @override
  String get aiNeedsPremium =>
      'Scanarea bonurilor și asistentul AI necesită planul Premium.';

  @override
  String get aiConsentTitle => 'Trimiterea datelor către un serviciu AI';

  @override
  String get aiConsentBody =>
      'Pentru această funcție, aplicația trimite fotografiile bonurilor scanate, întrebările tale și cifrele relevante din evidența ta (sume, categorii, note, nume de portofele, numele persoanelor cărora le datorezi sau le dai bani cu împrumut) către serviciul AI Claude, operat de Anthropic în SUA.\n\nServerul aplicației nu stochează conversația. Anthropic poate păstra datele până la 30 de zile.\n\nPoți dezactiva oricând acest lucru din Setări.';

  @override
  String get aiConsentSetting => 'Trimite date către AI';

  @override
  String get aiConsentOn => 'Permis';

  @override
  String get aiConsentOff => 'Nepermis';

  @override
  String get aiConsentRevoke =>
      'Scanarea bonurilor și asistentul nu mai funcționează până nu accepți din nou.';

  @override
  String get turnOff => 'Dezactivează';

  @override
  String get scanReceipt => 'Scanează bonul';

  @override
  String get readingReceipt => 'Se citește bonul...';

  @override
  String get receiptNoAmount =>
      'Suma de pe bon nu poate fi citită. Introdu-o manual.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Bonul este în $currency, dar nu ai niciun portofel în $currency. Suma originală e în notă; introdu suma convertită.';
  }

  @override
  String get assistant => 'Asistent AI';

  @override
  String get assistantIntro =>
      'Întreabă despre cheltuielile tale în cuvinte simple. Asistentul doar citește evidența ta; nu adaugă și nu schimbă nimic.';

  @override
  String get assistantSampleTop =>
      'Pe ce am cheltuit cel mai mult luna aceasta?';

  @override
  String get assistantSampleCompare =>
      'Unde cheltuiesc mai mult decât luna trecută?';

  @override
  String get assistantSampleBudget => 'Ce bugete sunt pe terminate?';

  @override
  String get assistantHint => 'Scrie o întrebare';

  @override
  String get assistantThinking => 'Se verifică evidența ta...';

  @override
  String get assistantDisclaimer =>
      'AI-ul poate greși. Verifică cifrele importante.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Au mai rămas $count de întrebări',
      few: 'Au mai rămas $count întrebări',
      one: 'A mai rămas $count întrebare',
    );
    return '$_temp0 pentru astăzi.';
  }

  @override
  String get bankInbox => 'Tranzacții bancare';

  @override
  String bankItemsWaiting(int count) {
    return 'Tranzacții bancare de verificat: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Nimic de verificat. Când banca anunță bani intrați sau ieșiți, apar aici ca să-i confirmi.';

  @override
  String get bankRecord => 'Înregistrează';

  @override
  String get bankMaybeRecorded =>
      'În evidența ta există deja aceeași sumă în această zi.';

  @override
  String get bankNeedsVndWallet =>
      'Ai nevoie de un portofel în VND care nu e asociat încă.';

  @override
  String get bankReadTitle => 'Citește notificările bancare';

  @override
  String get bankReadSubtitle => 'Procesate pe acest dispozitiv';

  @override
  String get bankReadDisclosure =>
      'Aplicația va citi notificările aplicațiilor bancare și de portofel electronic ca să găsească banii intrați și ieșiți, chiar și când este închisă.\n\nNotificările rămân pe acest dispozitiv și nu sunt trimise niciodată la server. Aplicația nu păstrează notificările cu coduri OTP și ignoră celelalte aplicații.\n\nPe ecranul următor, activează această aplicație în lista Android.';

  @override
  String get bankReadOffTitle => 'Oprește citirea notificărilor';

  @override
  String get bankReadOffBody =>
      'Elementele din notificări pe care nu le-ai înregistrat vor fi șterse. Tranzacțiile înregistrate rămân.';

  @override
  String get bankLinks => 'Conexiuni bancare';

  @override
  String get bankLinksSubtitle => 'Primește tranzacții prin SePay';

  @override
  String get bankLinkIntro =>
      'SePay este un serviciu care urmărește modificările de sold. Îți deschizi un cont și îți conectezi banca acolo. Aplicația nu îți cere și nu vede niciodată parola de la bancă.';

  @override
  String get bankLinkAdd => 'Asociază un portofel';

  @override
  String get bankLinkPickWallet => 'Portofel pentru contul bancar';

  @override
  String get bankLinkWaiting => 'Nicio tranzacție primită încă';

  @override
  String bankLinkLast(String date) {
    return 'Ultima primită: $date';
  }

  @override
  String get bankLinkNewKey => 'Cheie nouă';

  @override
  String get bankLinkNewKeyConfirm =>
      'Cheia veche nu mai funcționează. Lipește cheia nouă în SePay ca să primești în continuare tranzacții.';

  @override
  String get bankLinkRemove => 'Anulează asocierea';

  @override
  String get bankLinkRemoveConfirm =>
      'Elementele neînregistrate pentru acest portofel vor fi eliminate. Tranzacțiile înregistrate rămân.';

  @override
  String get bankLinkStep1 =>
      'Creează un cont pe sepay.vn și adaugă-ți contul bancar.';

  @override
  String get bankLinkStep2 =>
      'Deschide WebHooks, adaugă un webhook și alege atât intrările, cât și ieșirile de bani.';

  @override
  String get bankLinkStep3 => 'Lipește adresa de mai jos ca URL de apelat.';

  @override
  String get bankLinkStep4 =>
      'Alege autentificarea API Key și lipește cheia de mai jos.';

  @override
  String get bankLinkUrl => 'Adresa webhookului';

  @override
  String get bankLinkKey => 'Cheie';

  @override
  String get bankLinkKeyOnce =>
      'Cheia se afișează o singură dată. Oricine o are poate trimite elemente false în lista ta de verificat, așa că păstreaz-o în siguranță.';

  @override
  String get bankNeedsWallet =>
      'Ai nevoie de un portofel în VND ca să înregistrezi asta.';

  @override
  String get errorUnexpected => 'Ceva nu a mers bine. Încearcă din nou.';

  @override
  String get errorTimeout =>
      'Serverul a răspuns prea greu. Verifică conexiunea și încearcă din nou.';

  @override
  String get errorOffline =>
      'Serverul nu poate fi contactat. Verifică conexiunea și încearcă din nou.';

  @override
  String get errorCancelled => 'Solicitarea a fost anulată.';

  @override
  String get errorInsecure => 'Conexiunea la server nu este sigură.';

  @override
  String get errorDeviceLimit =>
      'Ai atins limita de dispozitive a planului tău.';

  @override
  String get errorBadRequest => 'Unele informații nu sunt valide.';

  @override
  String get errorSessionExpired =>
      'Sesiunea a expirat. Conectează-te din nou.';

  @override
  String get errorForbidden => 'Nu ai permisiunea să faci asta.';

  @override
  String get errorNotFound => 'Nu s-a găsit nimic.';

  @override
  String get errorConflict => 'Există deja.';

  @override
  String get errorServer =>
      'Serverul are o problemă. Încearcă din nou mai târziu.';

  @override
  String get typeDebt => 'Împrumut';

  @override
  String get typeTransferOut => 'Transfer trimis';

  @override
  String get typeTransferIn => 'Transfer primit';

  @override
  String get transferInTitle => 'Transfer încasat';

  @override
  String transferTo(String wallet) {
    return 'Către $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'De la $wallet';
  }

  @override
  String get periodFuture => 'Viitoare';

  @override
  String get periodThisQuarter => 'Trimestrul acesta';

  @override
  String get periodLastQuarter => 'Trimestrul trecut';

  @override
  String get periodLastYear => 'Anul trecut';

  @override
  String get modeDay => 'Pe zile';

  @override
  String get modeWeek => 'Pe săptămâni';

  @override
  String get modeMonth => 'Pe luni';

  @override
  String get modeQuarter => 'Pe trimestre';

  @override
  String get modeYear => 'Pe ani';

  @override
  String get modeCustom => 'Interval personalizat';

  @override
  String get periodAll => 'Toată perioada';

  @override
  String get freqDaily => 'Zilnic';

  @override
  String get freqWeekly => 'Săptămânal';

  @override
  String get freqBiweekly => 'La două săptămâni';

  @override
  String get freqMonthly => 'Lunare';

  @override
  String get freqQuarterly => 'Trimestrial';

  @override
  String get freqYearly => 'Anual';

  @override
  String get reminderTypeGoal => 'Obiectiv';

  @override
  String get unknownDevice => 'Dispozitiv fără nume';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count de zile',
      few: 'acum $count zile',
      one: 'acum $count zi',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count de luni',
      few: 'acum $count luni',
      one: 'acum $count lună',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Cont bancar';

  @override
  String get walletTypeSavingsLabel => 'Economii';

  @override
  String get allWalletsScope => 'Toate portofelele';

  @override
  String get transactionsLoadFailed => 'Tranzacțiile nu au putut fi încărcate';

  @override
  String get notificationChannel => 'Notificări';

  @override
  String get notificationsTitle => 'Notificări';

  @override
  String get noNotificationsYet => 'Nu există încă notificări';

  @override
  String get notificationsExplanation =>
      'Aici vor apărea mementourile, facturile, bugetele și modificările din portofelele comune.';

  @override
  String get couldNotLoadNotifications =>
      'Notificările nu au putut fi încărcate';

  @override
  String get unreadLabel => 'Necitită';

  @override
  String get csvType => 'Tip';

  @override
  String get csvCurrency => 'Monedă';

  @override
  String get importBadDate => 'Data nu a putut fi citită';

  @override
  String get importBadAmount => 'Suma nu a putut fi citită';

  @override
  String get importZeroAmount => 'Suma este 0';

  @override
  String get importAmountTooLarge => 'Suma este prea mare';

  @override
  String get importEmptyFile => 'Fișierul este gol.';

  @override
  String get importFileTooLarge =>
      'Fișierul este prea mare (cel mult 10 MB). Împarte-l în fișiere mai mici.';

  @override
  String get importNoData => 'Fișierul nu conține date.';

  @override
  String get importBadEncoding =>
      'Textul din acest fișier nu a putut fi citit. Salvează-l din nou ca .xlsx sau „CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'Fișierele Excel vechi (.xls) și cele protejate cu parolă nu pot fi citite. Deschide-l în Excel și salvează-l ca .xlsx sau .csv.';

  @override
  String get importBadExcel =>
      'Acest fișier Excel nu a putut fi citit. Deschide-l în Excel și salvează-l din nou.';

  @override
  String get importExcelTooLarge =>
      'Fișierul Excel este prea mare. Împarte-l în fișiere mai mici.';

  @override
  String get importExcelNoData => 'Fișierul Excel nu conține date.';

  @override
  String importColumn(int number) {
    return 'Coloana $number';
  }

  @override
  String get uncategorized => 'Fără categorie';

  @override
  String get importBalanceNote => 'Corecție de sold pentru fișierul importat';

  @override
  String importWrongCurrency(String from, String to) {
    return 'Sumele în $from nu pot fi importate într-un portofel în $to';
  }

  @override
  String get categoryInUse =>
      'Această categorie este folosită, deci nu poate fi ștearsă. O poți ascunde.';

  @override
  String get categoryPendingSync =>
      'Unele tranzacții din această categorie nu au fost încă încărcate. Verifică conexiunea și încearcă din nou.';

  @override
  String get googleNotConfigured =>
      'Conectarea cu Google nu este configurată pe web.';

  @override
  String get googleNoToken =>
      'Google nu ți-a confirmat identitatea. Încearcă din nou.';

  @override
  String get reminderNotFound => 'Mementoul nu a fost găsit.';

  @override
  String get recurringNeedsWallet =>
      'Alege un portofel pentru tranzacția recurentă.';

  @override
  String get recurringNotFound => 'Tranzacția recurentă nu a fost găsită.';

  @override
  String get walletNotFound => 'Acest portofel nu se află pe acest dispozitiv.';

  @override
  String get budgetNotFound => 'Acest buget nu se află pe acest dispozitiv.';

  @override
  String get perkWallets => 'Portofele';

  @override
  String get perkDevices => 'Dispozitive';

  @override
  String get perkCategories => 'Creează-ți propriile categorii de cheltuieli';

  @override
  String get perkAi => 'Scanarea bonurilor și asistent AI';

  @override
  String get upgradeToPremium => 'Treci la Premium';

  @override
  String get premiumPlan => 'Plan Premium';

  @override
  String get purchaseFailed =>
      'Achiziția nu a putut fi finalizată. Dacă nu ți s-au luat bani, încearcă din nou.';

  @override
  String get purchasePending =>
      'Google Play așteaptă plata ta. Planul se va activa după ce aceasta este procesată.';

  @override
  String get purchaseNotConfirmed =>
      'Serverul nu poate fi contactat. Dacă ai plătit deja, planul se va activa când revii online.';

  @override
  String get noPurchaseToRestore =>
      'Nu s-a găsit niciun plan cumpărat cu acest cont Google.';

  @override
  String get subscribePlan => 'Abonează-te';

  @override
  String pricePerMonth(String price) {
    return '$price pe lună';
  }

  @override
  String pricePerYear(String price) {
    return '$price pe an';
  }

  @override
  String get planAutoRenews =>
      'Planul se reînnoiește automat prin Google Play până îl anulezi. Îl poți anula oricând în Google Play.';

  @override
  String get restorePurchase => 'Restabilește achiziția';

  @override
  String get manageInGooglePlay => 'Gestionează planul în Google Play';

  @override
  String get changePlan => 'Schimbă planul';

  @override
  String get changePlanNote =>
      'Google Play taxează imediat noul plan și îi adaugă timpul rămas din planul actual. Planul actual nu se va mai reînnoi.';

  @override
  String get planOnOtherGoogleAccount =>
      'Planul tău actual nu este pe acest cont Google. Treci la contul Google cu care l-ai cumpărat și încearcă din nou.';

  @override
  String get deleteAccountKeepsPlan =>
      'Ștergerea contului nu anulează planul din Google Play. Anulează-l mai întâi acolo, ca să nu ți se mai ia bani.';
}
