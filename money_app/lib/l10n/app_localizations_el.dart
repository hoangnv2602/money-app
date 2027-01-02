// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Καλώς ήρθες ξανά';

  @override
  String get loginCreateAccount => 'Δημιούργησε νέο λογαριασμό';

  @override
  String get loginSubtitleLogin =>
      'Συνδέσου για να διαχειριστείς τα οικονομικά σου';

  @override
  String get loginSubtitleRegister => 'Κάνε εγγραφή για να ξεκινήσεις';

  @override
  String get fullName => 'Ονοματεπώνυμο';

  @override
  String get pleaseEnterFullName => 'Συμπλήρωσε το ονοματεπώνυμό σου';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Συμπλήρωσε το email σου';

  @override
  String get pleaseEnterValidEmail => 'Συμπλήρωσε ένα έγκυρο email';

  @override
  String get password => 'Κωδικός';

  @override
  String get pleaseEnterPassword => 'Συμπλήρωσε τον κωδικό σου';

  @override
  String get passwordTooShort =>
      'Ο κωδικός πρέπει να έχει τουλάχιστον 6 χαρακτήρες';

  @override
  String get login => 'Σύνδεση';

  @override
  String get createAccount => 'Δημιουργία λογαριασμού';

  @override
  String get or => 'Ή';

  @override
  String get continueWithGoogle => 'Συνέχεια με Google';

  @override
  String get noAccountYetRegister => 'Δεν έχεις λογαριασμό; Κάνε εγγραφή';

  @override
  String get alreadyHaveAccountLogin => 'Έχεις ήδη λογαριασμό; Συνδέσου';

  @override
  String get language => 'Γλώσσα';

  @override
  String get chooseLanguage => 'Επιλογή γλώσσας';

  @override
  String get chooseWallet => 'Επιλογή πορτοφολιού';

  @override
  String get noWalletsYetCreateOne =>
      'Δεν υπάρχουν πορτοφόλια. Δημιούργησε πρώτα ένα!';

  @override
  String get note => 'Σημείωση';

  @override
  String get enterNote => 'Γράψε μια σημείωση';

  @override
  String get chooseCategory => 'Επιλογή κατηγορίας';

  @override
  String get tabExpense => 'Έξοδο';

  @override
  String get tabIncome => 'Έσοδο';

  @override
  String get tabDebt => 'Χρέος';

  @override
  String get otherGroup => 'Άλλο';

  @override
  String get noCategoriesForThisType =>
      'Δεν υπάρχουν ακόμη κατηγορίες για αυτόν τον τύπο';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Καμία κατηγορία δεν ταιριάζει με «$keyword»';
  }

  @override
  String get search => 'Αναζήτηση';

  @override
  String get account => 'Λογαριασμός';

  @override
  String get reload => 'Ανανέωση';

  @override
  String get manageAccount => 'Διαχείριση λογαριασμού';

  @override
  String get savingsGoals => 'Στόχοι αποταμίευσης';

  @override
  String get reminders => 'Υπενθυμίσεις';

  @override
  String get loggedInDevices => 'Συνδεδεμένες συσκευές';

  @override
  String get changePassword => 'Αλλαγή κωδικού';

  @override
  String get theme => 'Θέμα';

  @override
  String get themeLight => 'Φωτεινό';

  @override
  String get support => 'Υποστήριξη';

  @override
  String get aboutUs => 'Σχετικά';

  @override
  String get logout => 'Αποσύνδεση';

  @override
  String appVersion(String version) {
    return 'Έκδοση $version';
  }

  @override
  String get defaultUserName => 'Χρήστης';

  @override
  String get freeAccountUpgrade => 'Δωρεάν λογαριασμός';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · έως $until';
  }

  @override
  String get myWallets => 'Τα πορτοφόλια μου';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count πορτοφόλια',
      one: '$count πορτοφόλι',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Στοιχεία λογαριασμού';

  @override
  String fullNameValue(String name) {
    return 'Ονοματεπώνυμο: $name';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get close => 'Κλείσιμο';

  @override
  String get currentPassword => 'Τρέχων κωδικός';

  @override
  String get newPasswordMinLength => 'Νέος κωδικός (τουλάχιστον 6 χαρακτήρες)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Μετά την αλλαγή, μπορείς να αποσυνδέσεις τις άλλες συνδεδεμένες συσκευές.';

  @override
  String get logoutAllDevicesTitle => 'Αποσύνδεση άλλων συσκευών;';

  @override
  String get logoutAllDevicesQuestion =>
      'Θέλεις να αποσυνδέσεις όλες τις άλλες συσκευές που είναι συνδεδεμένες;';

  @override
  String get keepAllDevicesLoggedIn => 'Όχι, να μείνουν';

  @override
  String get logoutAllDevicesConfirm => 'Αποσύνδεση όλων';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get change => 'Αλλαγή';

  @override
  String get logoutConfirmMessage => 'Αποσύνδεση από αυτή τη συσκευή;';

  @override
  String get registerTitle => 'Εγγραφή';

  @override
  String get confirmPassword => 'Επιβεβαίωση κωδικού';

  @override
  String get pleaseConfirmPassword => 'Επιβεβαίωσε τον κωδικό σου';

  @override
  String get passwordsDoNotMatch => 'Οι κωδικοί δεν ταιριάζουν';

  @override
  String get navOverview => 'Επισκόπηση';

  @override
  String get navTransactions => 'Συναλλαγές';

  @override
  String get navBudget => 'Προϋπολογισμός';

  @override
  String get navTransactionSingular => 'Συναλλαγή';

  @override
  String get transfer => 'Μεταφορά';

  @override
  String get recurringShort => 'Επαναλαμβανόμενα';

  @override
  String get addNew => 'Προσθήκη';

  @override
  String get couldNotLoadOverview =>
      'Δεν ήταν δυνατή η φόρτωση της επισκόπησης';

  @override
  String get retry => 'Δοκίμασε ξανά';

  @override
  String get totalBalance => 'Συνολικό υπόλοιπο';

  @override
  String totalBalanceExcluding(int count) {
    return 'Συνολικό υπόλοιπο (χωρίς κρυφά πορτοφόλια: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'Το συνολικό υπόλοιπο όλων των πορτοφολιών σου.';

  @override
  String viewAllCount(int count) {
    return 'Προβολή όλων ($count)';
  }

  @override
  String get noWalletsYet => 'Δεν υπάρχουν πορτοφόλια';

  @override
  String get notEnoughDataThisMonth =>
      'Δεν υπάρχουν αρκετά δεδομένα για ανάλυση αυτού του μήνα';

  @override
  String get totalExpense => 'Σύνολο εξόδων';

  @override
  String totalSpentValue(String amount) {
    return 'Σύνολο δαπανών: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Μήνας $month/$year';
  }

  @override
  String get average => 'Μέσος όρος';

  @override
  String perDayValue(String amount) {
    return '$amount/ημέρα';
  }

  @override
  String get viewDetails => 'Λεπτομέρειες';

  @override
  String get noPreviousMonthToCompare =>
      'δεν υπάρχει προηγούμενος μήνας για σύγκριση';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% σε σχέση με τον προηγούμενο μήνα';
  }

  @override
  String get spendingInsight => 'Ο μήνας με μια ματιά';

  @override
  String get previousPeriod => 'Προηγούμενη περίοδος';

  @override
  String get nextPeriod => 'Επόμενη περίοδος';

  @override
  String get choosePeriod => 'Επιλογή περιόδου';

  @override
  String get spendingInsightHelpText =>
      'Η κατηγορία όπου ξοδεύεις τα περισσότερα αυτόν τον μήνα, τα μέσα ημερήσια έξοδά σου και σύγκριση με τον προηγούμενο μήνα.';

  @override
  String get reportThisMonth => 'Αναφορά μήνα';

  @override
  String reportForMonth(int month, int year) {
    return 'Αναφορά για $month/$year';
  }

  @override
  String get viewReport => 'Προβολή αναφοράς';

  @override
  String get totalSpentLabel => 'Σύνολο δαπανών';

  @override
  String get totalIncome => 'Σύνολο εσόδων';

  @override
  String get reportPageTitle => 'Αναφορά';

  @override
  String get netIncomeLabel => 'Καθαρό εισόδημα';

  @override
  String get viewDetailsAction => 'Λεπτομέρειες';

  @override
  String get netIncomeDetailTitle => 'Λεπτομέρειες καθαρού εισοδήματος';

  @override
  String get expenseDetailTitle => 'Λεπτομέρειες εξόδων';

  @override
  String get incomeDetailTitle => 'Λεπτομέρειες εσόδων';

  @override
  String reportExcludedNote(int count) {
    return 'Το υπόλοιπο δεν περιλαμβάνει όσα πορτοφόλια εξαιρούνται από το σύνολο ($count). Τα έσοδα και τα έξοδα καλύπτουν όλα τα πορτοφόλια.';
  }

  @override
  String get incomeShortLabel => 'Έσοδο';

  @override
  String get expenseShortLabel => 'Έξοδο';

  @override
  String get reportByGroupLabel => 'Αναφορά ανά ομάδα';

  @override
  String get viewGroupReportAction => 'Προβολή αναφοράς ανά ομάδα';

  @override
  String get debtLabel => 'Χρέος';

  @override
  String get lendLabel => 'Δανεισμός σε άλλους';

  @override
  String get otherShortLabel => 'Άλλο';

  @override
  String get chooseWalletScopeTitle => 'Επιλογή εύρους';

  @override
  String get reportHelpMessage =>
      'Τα ποσά προκύπτουν από τις συναλλαγές αυτής της συσκευής, για την περίοδο και τα πορτοφόλια που επέλεξες πιο πάνω. Τα χρήματα που δανείστηκες μετρούν ως Έσοδα, ενώ οι αποπληρωμές και όσα δάνεισες ως Έξοδα, επειδή αλλάζουν το πραγματικό υπόλοιπο του πορτοφολιού.';

  @override
  String get noDataForPeriod => 'Δεν υπάρχουν συναλλαγές σε αυτή την περίοδο';

  @override
  String get chooseGroupLabel => 'Επιλογή ομάδας';

  @override
  String get chooseGroupToViewReport =>
      'Επίλεξε ομάδα για να δεις την αναφορά της';

  @override
  String get dailyAverageLabel => 'Ημερήσιος μέσος όρος';

  @override
  String get compareToThreeMonthsAvgLabel => 'Σύγκριση με τον μέσο όρο 3 μηνών';

  @override
  String get showAction => 'Εμφάνιση';

  @override
  String get hideAction => 'Απόκρυψη';

  @override
  String get detailsTabLabel => 'Λεπτομέρειες';

  @override
  String get trendTabLabel => 'Τάση';

  @override
  String get transactionListLink => 'Λίστα συναλλαγών';

  @override
  String get overspent => 'Υπέρβαση';

  @override
  String get remainingThisMonth => 'Απομένουν αυτόν τον μήνα';

  @override
  String get noIncomeRecordedThisMonth => 'Δεν υπάρχουν έσοδα αυτόν τον μήνα';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Ξόδεψες το $percent% των εσόδων';
  }

  @override
  String get quickActions => 'Γρήγορες ενέργειες';

  @override
  String get goals => 'Στόχοι';

  @override
  String get proPlan => 'Πρόγραμμα Pro';

  @override
  String get recentTransactions => 'Πρόσφατες συναλλαγές';

  @override
  String get viewAll => 'Προβολή όλων';

  @override
  String get noTransactionsYet => 'Δεν υπάρχουν συναλλαγές';

  @override
  String get topSpending => 'Κορυφαία έξοδα';

  @override
  String get noExpensesThisMonth => 'Δεν υπάρχουν έξοδα αυτόν τον μήνα';

  @override
  String get countedTowardTotal => 'Μετρά στο σύνολο';

  @override
  String get notCountedTowardTotal => 'Δεν μετρά στο σύνολο';

  @override
  String get done => 'Τέλος';

  @override
  String get edit => 'Επεξεργασία';

  @override
  String get grandTotal => 'Γενικό σύνολο';

  @override
  String get grandTotalHelpText =>
      'Το συνολικό υπόλοιπο των πορτοφολιών που μετρούν στο σύνολο, χωρίς όσα έχεις εξαιρέσει. Τα πορτοφόλια σε ξένο νόμισμα εμφανίζονται χωριστά, επειδή η εφαρμογή δεν μετατρέπει νομίσματα.';

  @override
  String get addWallet => 'Προσθήκη πορτοφολιού';

  @override
  String get linkService => 'Σύνδεση υπηρεσίας';

  @override
  String deleteWalletTitle(String name) {
    return 'Διαγραφή «$name»;';
  }

  @override
  String get deleteWalletMessage =>
      'Όλες οι συναλλαγές αυτού του πορτοφολιού διαγράφονται μαζί του και δεν μπορούν να ανακτηθούν. Οι μεταφορές που έχουν γίνει σε άλλα πορτοφόλια παραμένουν εκεί.';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get addWalletTitle => 'Προσθήκη πορτοφολιού';

  @override
  String get chooseWalletType => 'Επιλογή τύπου πορτοφολιού';

  @override
  String get walletTypeCash => 'Μετρητά';

  @override
  String get walletTypeCashSubtitle => 'Μετρητά στο χέρι';

  @override
  String get walletTypeBank => 'Τράπεζα';

  @override
  String get walletTypeBankSubtitle =>
      'Τραπεζικός λογαριασμός, χρεωστική κάρτα';

  @override
  String get walletTypeEWallet => 'Ηλεκτρονικό πορτοφόλι';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Πορτοφόλι αποταμίευσης';

  @override
  String get walletTypeSavingsSubtitle => 'Χρήματα για αποταμίευση';

  @override
  String get later => 'Αργότερα';

  @override
  String get currencyLabel => 'Νόμισμα';

  @override
  String get currencyListLoadError =>
      'Δεν ήταν δυνατή η φόρτωση των νομισμάτων. Έλεγξε τη σύνδεσή σου και δοκίμασε ξανά.';

  @override
  String get linkedBank => 'Συνδεδεμένη τράπεζα';

  @override
  String get notLinked => 'Χωρίς σύνδεση';

  @override
  String get noNoteYet => 'Χωρίς σημείωση';

  @override
  String get excludeFromTotal => 'Εξαίρεση από το σύνολο';

  @override
  String get excludeFromTotalHelpText =>
      'Να μη μετρά αυτό το πορτοφόλι στο συνολικό υπόλοιπο της αρχικής οθόνης';

  @override
  String get action => 'Ενέργεια';

  @override
  String get transferToAnotherWallet => 'Μεταφορά σε άλλο πορτοφόλι';

  @override
  String get deleteWallet => 'Διαγραφή πορτοφολιού';

  @override
  String get currencyVnd => 'Ντονγκ Βιετνάμ';

  @override
  String get currencyUsd => 'Δολάριο ΗΠΑ';

  @override
  String get currencyEur => 'Ευρώ';

  @override
  String get couldNotLoadGoals => 'Δεν ήταν δυνατή η φόρτωση των στόχων';

  @override
  String get addGoal => 'Προσθήκη στόχου';

  @override
  String get noGoalsYet => 'Δεν υπάρχουν στόχοι';

  @override
  String get goalExplanation =>
      'Στόχος είναι ένα πορτοφόλι αποταμίευσης με ποσό-στόχο. Όσο βάζεις χρήματα σε αυτό, ο στόχος προχωρά αυτόματα, χωρίς άλλη ενέργεια.';

  @override
  String get createGoal => 'Δημιουργία στόχου';

  @override
  String get goalReached => 'Ο στόχος επιτεύχθηκε 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'λείπουν $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ημέρες',
      one: '$days ημέρα',
    );
    return '$_temp0 καθυστέρηση';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'απομένουν $days ημέρες',
      one: 'απομένει $days ημέρα',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'χρειάζονται $amount/μήνα';
  }

  @override
  String get goalStatusCompleted => 'Ολοκληρώθηκε';

  @override
  String get goalStatusOverdue => 'Εκπρόθεσμο';

  @override
  String get goalStatusInProgress => 'Σε εξέλιξη';

  @override
  String get editWallet => 'Επεξεργασία πορτοφολιού';

  @override
  String addWalletTypeTitle(String type) {
    return 'Προσθήκη: $type';
  }

  @override
  String get walletName => 'Όνομα πορτοφολιού';

  @override
  String get walletNameHint => 'π.χ. Μετρητά';

  @override
  String get currentAmount => 'Τρέχον ποσό';

  @override
  String get initialBalance => 'Αρχικό υπόλοιπο';

  @override
  String get chooseBank => 'Επιλογή τράπεζας';

  @override
  String get goalTarget => 'Ποσό-στόχος';

  @override
  String get endDate => 'Ημερομηνία λήξης';

  @override
  String get noDeadlineSet => 'Χωρίς προθεσμία';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Να μη μετρά αυτό το πορτοφόλι στο συνολικό υπόλοιπο';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get keypadDone => 'ΤΕΛΟΣ';

  @override
  String get needAtLeastTwoWallets =>
      'Χρειάζεσαι τουλάχιστον 2 πορτοφόλια για μεταφορά χρημάτων.\nΔημιούργησε πρώτα άλλο ένα.';

  @override
  String get fromWallet => 'Από πορτοφόλι';

  @override
  String get transferFromWalletTitle => 'Μεταφορά από πορτοφόλι';

  @override
  String get toWallet => 'Σε πορτοφόλι';

  @override
  String get transferToWalletTitle => 'Μεταφορά σε πορτοφόλι';

  @override
  String get transferAmount => 'Ποσό μεταφοράς';

  @override
  String get receivedAmount => 'Ποσό που λήφθηκε';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Τα δύο πορτοφόλια έχουν διαφορετικό νόμισμα ($from → $to), οπότε πρέπει να συμπληρώσεις το ποσό που λήφθηκε πραγματικά.';
  }

  @override
  String get transferDate => 'Ημερομηνία μεταφοράς';

  @override
  String get afterTransfer => 'Μετά τη μεταφορά';

  @override
  String get balanceAdjustmentTitle => 'Διόρθωση υπολοίπου';

  @override
  String get currentBalanceLabel => 'Τρέχον υπόλοιπο';

  @override
  String get actualBalanceLabel => 'Πραγματικό υπόλοιπο';

  @override
  String get chooseWalletToAdjustTitle => 'Επίλεξε πορτοφόλι για διόρθωση';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Το υπόλοιπο είναι ήδη σωστό, δεν χρειάζεται διόρθωση.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Το υπόλοιπο θα αυξηθεί κατά $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Το υπόλοιπο θα μειωθεί κατά $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Το υπόλοιπο διορθώθηκε';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Δεν ήταν δυνατή η διόρθωση του υπολοίπου: $message';
  }

  @override
  String get duplicate => 'Αντίγραφο';

  @override
  String get deleteTransactionAction => 'Διαγραφή συναλλαγής';

  @override
  String get deleteTransferConfirmMessage =>
      'Διαγραφή αυτής της μεταφοράς; Θα διαγραφούν και οι δύο πλευρές, σε αμφότερα τα πορτοφόλια.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Διαγραφή «$title»; Το υπόλοιπο του πορτοφολιού θα υπολογιστεί ξανά.';
  }

  @override
  String get editTransaction => 'Επεξεργασία συναλλαγής';

  @override
  String get addTransaction => 'Προσθήκη συναλλαγής';

  @override
  String get chooseAccount => 'Επιλογή λογαριασμού';

  @override
  String get amount => 'Ποσό';

  @override
  String get category => 'Κατηγορία';

  @override
  String get allWallets => 'Όλα τα πορτοφόλια';

  @override
  String get selectedWalletFallback => 'Επιλεγμένο πορτοφόλι';

  @override
  String get searchTransactionsTooltip => 'Αναζήτηση συναλλαγών';

  @override
  String get searchByNameNoteCategoryHint =>
      'Αναζήτηση με όνομα, σημείωση, κατηγορία';

  @override
  String get closeSearchTooltip => 'Κλείσιμο αναζήτησης';

  @override
  String get optionsTooltip => 'Επιλογές';

  @override
  String get fromDate => 'Από ημερομηνία';

  @override
  String get toDate => 'Έως ημερομηνία';

  @override
  String get moneyIn => 'Εισροές';

  @override
  String get moneyOut => 'Εκροές';

  @override
  String get walletTransferRow => 'Μεταφορά μεταξύ πορτοφολιών';

  @override
  String get transferMovedInsideTooltip =>
      'Χρήματα που μετακινήθηκαν μεταξύ των δικών σου πορτοφολιών.\nΔεν είναι έσοδο ή έξοδο, γι’ αυτό δεν μετρούν στις δύο παραπάνω γραμμές.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Χρήματα που ήρθαν από άλλο δικό σου πορτοφόλι.\nΔεν είναι έσοδο ή έξοδο, γι’ αυτό δεν μετρούν στις δύο παραπάνω γραμμές.';

  @override
  String get balanceAdjustmentRow => 'Διόρθωση υπολοίπου';

  @override
  String get balanceAdjustmentTooltip =>
      'Το υπόλοιπο του πορτοφολιού διορθώθηκε ώστε να ταιριάζει με το πραγματικό.\nΔεν είναι έσοδο ή έξοδο, γι’ αυτό δεν μετρά στις δύο παραπάνω γραμμές.';

  @override
  String get viewByGroupMenuItem => 'Προβολή ανά ομάδα';

  @override
  String get bulkDeleteMenuItem => 'Διαγραφή πολλών συναλλαγών';

  @override
  String get adjustBalanceMenuItem => 'Διόρθωση υπολοίπου';

  @override
  String get syncWalletMenuItem => 'Συγχρονισμός πορτοφολιού';

  @override
  String get syncWalletSuccessLog => 'Συγχρονίστηκε';

  @override
  String syncWalletFailedLog(String message) {
    return 'Ο συγχρονισμός απέτυχε: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Επιλεγμένα: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Ακύρωση επιλογής';

  @override
  String get deleteSelectedAction => 'Διαγραφή';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count συναλλαγών',
      one: '$count συναλλαγής',
    );
    return 'Διαγραφή $_temp0;';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Τα υπόλοιπα των πορτοφολιών θα υπολογιστούν ξανά. Για κάθε επιλεγμένη μεταφορά θα διαγραφεί και η αντίστοιχη πλευρά στο άλλο πορτοφόλι.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Δεν διαγράφηκαν $failed/$total συναλλαγές: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Διαγράφηκαν $count συναλλαγές',
      one: 'Διαγράφηκε $count συναλλαγή',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Επιλογή πολλών';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Καμία φορτωμένη συναλλαγή δεν ταιριάζει με «$keyword»';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Φορτωμένες συναλλαγές που ταιριάζουν με «$keyword»: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Μετρούν μόνο οι συναλλαγές σε $currency. Τα πορτοφόλια σε $walletNames δεν προστίθενται εδώ.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Υπόλοιπο $name';
  }

  @override
  String get balanceLabel => 'Υπόλοιπο';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count κρυφά πορτοφόλια',
      one: '$count κρυφό πορτοφόλι',
    );
    return 'Υπόλοιπο (μαζί με $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Δεν ήταν δυνατή η φόρτωση των συναλλαγών';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Δεν υπάρχουν συναλλαγές για «$period»';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Καμία συναλλαγή δεν ταιριάζει με «$keyword»';
  }

  @override
  String transferToWalletName(String name) {
    return 'Προς $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Από $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Εμφανίζονται όλες οι συναλλαγές ($count)';
  }

  @override
  String get noWalletsShort => 'Δεν υπάρχουν πορτοφόλια';

  @override
  String get allWalletsSubtitle =>
      'Συνδύασε τις συναλλαγές από όλα τα δικά σου πορτοφόλια';

  @override
  String get budgetTitle => 'Προϋπολογισμός';

  @override
  String get previousMonth => 'Προηγούμενος μήνας';

  @override
  String get nextMonth => 'Επόμενος μήνας';

  @override
  String monthSlashYear(int month, int year) {
    return 'Μήνας $month/$year';
  }

  @override
  String get couldNotLoadBudgets =>
      'Δεν ήταν δυνατή η φόρτωση των προϋπολογισμών';

  @override
  String get noBudgetsYet => 'Δεν υπάρχουν προϋπολογισμοί';

  @override
  String get createBudgetToTrackSpending =>
      'Δημιούργησε έναν προϋπολογισμό για να παρακολουθείς τα έξοδά σου';

  @override
  String get createBudget => 'Δημιουργία προϋπολογισμού';

  @override
  String get spentLabel => 'Ξοδεύτηκαν';

  @override
  String get overLimit => 'Υπέρβαση';

  @override
  String get remaining => 'Απομένουν';

  @override
  String get deleteBudgetTitle => 'Διαγραφή προϋπολογισμού';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Διαγραφή ορίου «$name»;';
  }

  @override
  String get overallTotal => 'Γενικό σύνολο';

  @override
  String get editBudget => 'Επεξεργασία προϋπολογισμού';

  @override
  String get addBudget => 'Προσθήκη προϋπολογισμού';

  @override
  String get lockedFieldsNote =>
      'Η κατηγορία και η περίοδος δεν αλλάζουν μετά τη δημιουργία. Για να τις αλλάξεις, διέγραψε αυτόν τον προϋπολογισμό και δημιούργησε νέο.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Υπάρχει ήδη γενικός προϋπολογισμός για την περίοδο $range. Επεξεργάσου εκείνον αντί να δημιουργήσεις νέο.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Υπάρχει ήδη προϋπολογισμός για την κατηγορία $category που επικαλύπτει την περίοδο $range.';
  }

  @override
  String get budgetCalculationTitle => 'Πώς υπολογίζεται ο προϋπολογισμός';

  @override
  String get budgetCalculationExplanation =>
      'Στο ποσό που ξοδεύτηκε μετρούν μόνο τα έξοδα μέσα στην ακριβή περίοδο και σε πορτοφόλια με το ίδιο νόμισμα. Όσα έχεις καταχωρίσει για την επόμενη περίοδο δεν μετρούν ακόμη. Κάθε κατηγορία έχει έναν μόνο προϋπολογισμό ανά περίοδο και οι περίοδοι δεν επικαλύπτονται.';

  @override
  String get periodTypeLabel => 'Τύπος περιόδου';

  @override
  String get choosePeriodType => 'Επιλογή τύπου περιόδου';

  @override
  String get periodTypeDay => 'Ημέρα';

  @override
  String get periodTypeWeek => 'Εβδομάδα';

  @override
  String get periodTypeMonth => 'Μήνας';

  @override
  String get periodTypeQuarter => 'Τρίμηνο';

  @override
  String get periodTypeYear => 'Έτος';

  @override
  String get periodTypeAll => 'Όλα';

  @override
  String get periodTypeCustom => 'Προσαρμογή';

  @override
  String get timeRangeSheetTitle => 'Χρονικό διάστημα';

  @override
  String get periodAppliedLabel => 'Περίοδος ισχύος';

  @override
  String get customStartDateLabel => 'Από';

  @override
  String get customEndDateLabel => 'Έως';

  @override
  String get repeatBudgetLabel => 'Επανάληψη';

  @override
  String get repeatBudgetHelpText =>
      'Όταν λήξει αυτή η περίοδος, δημιουργείται αυτόματα η επόμενη με την ίδια διάρκεια και το ίδιο όριο.';

  @override
  String get editRecurringTransactionTitle =>
      'Επεξεργασία επαναλαμβανόμενης συναλλαγής';

  @override
  String get recurringTransactionTitle => 'Επαναλαμβανόμενη συναλλαγή';

  @override
  String get descriptionLabel => 'Περιγραφή';

  @override
  String get walletLabel => 'Πορτοφόλι';

  @override
  String get loadingEllipsis => 'Φόρτωση...';

  @override
  String get repeatLabel => 'Επανάληψη';

  @override
  String get startFrom => 'Έναρξη';

  @override
  String get endLabel => 'Λήξη';

  @override
  String get noLimit => 'Χωρίς όριο';

  @override
  String get dayOfMonthLabel => 'Ημέρα του μήνα';

  @override
  String followStartDate(int day) {
    return 'Ίδια με την ημερομηνία έναρξης ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Ημέρα $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' την ημέρα $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, καταχωρίζονται αυτόματα $amount ($category) στο πορτοφόλι $wallet.';
  }

  @override
  String get couldNotLoadList => 'Δεν ήταν δυνατή η φόρτωση της λίστας';

  @override
  String get addRule => 'Προσθήκη κανόνα';

  @override
  String get noRecurringTransactionsYet =>
      'Δεν υπάρχουν επαναλαμβανόμενες συναλλαγές';

  @override
  String get recurringTransactionExplanation =>
      'Δημιούργησε κανόνες για όσα επαναλαμβάνονται, όπως ενοίκιο, μισθός ή συνδρομές. Η εφαρμογή θα καταχωρίζει τη συναλλαγή αυτόματα όταν έρθει η ώρα.';

  @override
  String nextOccurrence(String date) {
    return 'Επόμενη: $date';
  }

  @override
  String get paused => 'Σε παύση';

  @override
  String get holdToDelete => 'Κράτησε πατημένο για διαγραφή';

  @override
  String get deleteRuleTitle => 'Διαγραφή κανόνα';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Διαγραφή «$description»; Οι συναλλαγές που έχουν ήδη δημιουργηθεί διατηρούνται.';
  }

  @override
  String get editReminder => 'Επεξεργασία υπενθύμισης';

  @override
  String get newReminder => 'Νέα υπενθύμιση';

  @override
  String get whatToRemind => 'Τι να σου υπενθυμίσουμε';

  @override
  String get whatToRemindHint => 'Π.χ. Πληρωμή ενοικίου';

  @override
  String get reminderTypeLabel => 'Τύπος υπενθύμισης';

  @override
  String get typeBill => 'Λογαριασμός πληρωμής';

  @override
  String get typeCustom => 'Προσαρμογή';

  @override
  String get reminderDateLabel => 'Ημερομηνία υπενθύμισης';

  @override
  String get reminderTimeLabel => 'Ώρα υπενθύμισης';

  @override
  String get relatedBudgetLabel => 'Σχετικός προϋπολογισμός';

  @override
  String get relatedGoalLabel => 'Σχετικός στόχος';

  @override
  String get notAttached => 'Χωρίς σύνδεση';

  @override
  String get reminderHintText =>
      'Το τηλέφωνό σου θα εμφανίσει ειδοποίηση την ώρα της υπενθύμισης, ακόμη κι όταν είσαι εκτός σύνδεσης.';

  @override
  String get noBudgetsToAttach =>
      'Δεν υπάρχουν ακόμη προϋπολογισμοί για σύνδεση.';

  @override
  String get noGoalsToAttach => 'Δεν υπάρχουν ακόμη στόχοι για σύνδεση.';

  @override
  String get reminderHintWeb =>
      'Η έκδοση web δεν στέλνει ειδοποιήσεις, οπότε δες τις Υπενθυμίσεις για ό,τι λήγει. Για έγκαιρες ειδοποιήσεις, χρησιμοποίησε την εφαρμογή στο τηλέφωνο.';

  @override
  String get remindersTitle => 'Υπενθυμίσεις';

  @override
  String get couldNotLoadReminders =>
      'Δεν ήταν δυνατή η φόρτωση των υπενθυμίσεων';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Εκκρεμούν';

  @override
  String get doneSection => 'Τέλος';

  @override
  String get addReminder => 'Προσθήκη υπενθύμισης';

  @override
  String get noRemindersYet => 'Δεν υπάρχουν υπενθυμίσεις';

  @override
  String get reminderListExplanation =>
      'Παρακολούθησε όσα έχουν προθεσμία, όπως ενοίκιο, χρέη ή έλεγχο προϋπολογισμού, για να μη σου ξεφύγει τίποτα.';

  @override
  String get unmark => 'Αναίρεση σήμανσης';

  @override
  String get markDone => 'Σήμανση ως ολοκληρωμένη';

  @override
  String get holdToDeleteMultiline => 'Κράτησε πατημένο\nγια διαγραφή';

  @override
  String dueNow(String time) {
    return 'Λήγει τώρα — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ημέρες',
      one: '$days ημέρα',
    );
    return '$_temp0 καθυστέρηση — $time';
  }

  @override
  String todayAt(String time) {
    return 'Σήμερα $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Αύριο $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Απομένουν $days ημέρες',
      one: 'Απομένει $days ημέρα',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Διαγραφή υπενθύμισης';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Διαγραφή «$title»;';
  }

  @override
  String get upgradePlanPageTitle => 'Αναβάθμιση προγράμματος';

  @override
  String get upgradeAccountHeading => 'Αναβάθμιση λογαριασμού';

  @override
  String get inUse => 'Σε χρήση';

  @override
  String expiresOn(String date) {
    return 'Λήγει $date';
  }

  @override
  String get logoutDeviceTooltip => 'Αποσύνδεση αυτής της συσκευής';

  @override
  String get logoutDeviceTitle => 'Αποσύνδεση αυτής της συσκευής;';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'Η συσκευή $deviceName θα αποσυνδεθεί και θα χρειαστεί νέα σύνδεση.\n\nΤα δεδομένα σου δεν επηρεάζονται: πορτοφόλια, συναλλαγές και προϋπολογισμοί παραμένουν στον διακομιστή.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Χρησιμοποιούνται $used/$max συσκευές';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Έφτασες το όριο. Αποσύνδεσε μια συσκευή πριν προσθέσεις νέα.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max πορτοφόλια',
      one: '$max πορτοφόλι',
    );
    return 'Το δωρεάν πρόγραμμα επιτρέπει έως $_temp0. Για περισσότερα χρειάζεσαι Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Στο δωρεάν πρόγραμμα δεν δημιουργούνται κατηγορίες εξόδων. Μπορείς να χρησιμοποιείς τις έτοιμες.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Στο δωρεάν πρόγραμμα δεν δημιουργούνται κατηγορίες εξόδων. Επίλεξε μια έτοιμη κατηγορία για: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Ο μέγιστος αριθμός συσκευών εξαρτάται από τη συνδρομή σου.';

  @override
  String get deviceCalculationTitle => 'Πώς μετρούν οι συσκευές';

  @override
  String get deviceCalculationExplanation =>
      'Κάθε συσκευή μετρά μία φορά, ακόμη κι αν συνδεθείς πολλές φορές σε αυτή. Με την αποσύνδεση ελευθερώνεται αμέσως η θέση. Η επανεγκατάσταση της εφαρμογής μετρά ως νέα συσκευή.';

  @override
  String get noDevicesRecordedYet => 'Δεν έχουν καταγραφεί συσκευές';

  @override
  String get pullToReloadHint =>
      'Τράβα προς τα κάτω για ανανέωση. Αν παραμένει κενό, δοκίμασε να συνδεθείς ξανά.';

  @override
  String get currentDeviceBadge => 'Αυτή η συσκευή';

  @override
  String lastActive(String label) {
    return 'Ενεργή: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices συσκευές',
      one: '$maxDevices συσκευή',
    );
    return 'Συμπληρώθηκε το όριο: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Επίλεξε μια συσκευή για αποσύνδεση και μετά θα συνδεθεί αυτή εδώ.';

  @override
  String get phoneNumberLabel => 'Αριθμός τηλεφώνου';

  @override
  String get phoneNumberHint => 'Π.χ. 0912345678';

  @override
  String get dateOfBirthLabel => 'Ημερομηνία γέννησης';

  @override
  String get notSetYet => 'Δεν έχει οριστεί';

  @override
  String get addressLabel => 'Διεύθυνση';

  @override
  String get addressHint => 'Π.χ. 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Μετατροπή από άλλο νόμισμα';

  @override
  String get convertCurrencyTitle => 'Μετατροπή νομίσματος';

  @override
  String get convertFromLabel => 'Από';

  @override
  String get convertAmountHint => 'Συμπλήρωσε ένα ποσό';

  @override
  String get applyAction => 'Εφαρμογή';

  @override
  String get checkRateAction => 'Έλεγχος ισοτιμίας';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Μετατροπή από $amount με ενδεικτική ισοτιμία.';
  }

  @override
  String get convertHelperNote =>
      'Απλή πρόταση για τη συμπλήρωση του ποσού. Δεν εφαρμόζεται αυτόματα σε υπόλοιπα ή σύνολα.';

  @override
  String get insightWeekTitle => 'Αυτή η εβδομάδα και η προηγούμενη';

  @override
  String get insightMonthTitle => 'Αυτός ο μήνας και ο προηγούμενος';

  @override
  String get thisWeekLabel => 'Αυτή η εβδομάδα';

  @override
  String get lastWeekLabel => 'Προηγούμενη εβδομάδα';

  @override
  String get thisMonthLabel => 'Αυτός ο μήνας';

  @override
  String get noPreviousPeriodToCompare =>
      'Δεν υπάρχουν δεδομένα για την προηγούμενη περίοδο';

  @override
  String get insightHelpText =>
      'Συγκρίνει εισροές και εκροές δύο διαδοχικών περιόδων. Μόνο για ενημέρωση, δεν επηρεάζει υπόλοιπα ή αποθηκευμένα σύνολα.';

  @override
  String get settingsTitle => 'Ρυθμίσεις';

  @override
  String get displaySection => 'Εμφάνιση';

  @override
  String get systemSection => 'Σύστημα';

  @override
  String get databaseSection => 'Βάση δεδομένων';

  @override
  String get firstDayOfWeekLabel => 'Πρώτη ημέρα της εβδομάδας';

  @override
  String get weekdayMonday => 'Δευτέρα';

  @override
  String get weekdaySunday => 'Κυριακή';

  @override
  String get moneyDisplayStyleLabel => 'Μορφή ποσών';

  @override
  String get moneyAbbreviateLabel => 'Σύντμηση μεγάλων ποσών';

  @override
  String get moneyShowCurrencyUnitLabel => 'Εμφάνιση νομίσματος';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Πάντα εμφάνιση δεκαδικών';

  @override
  String get moneyDecimalSeparatorSection => 'Υποδιαστολή';

  @override
  String get moneyNegativeStyleSection => 'Μορφή θετικών/αρνητικών ποσών';

  @override
  String get moneyNegativeStyleDefault => 'Προεπιλεγμένο χρώμα';

  @override
  String get moneyNegativeStyleSign => 'Χρήση προσήμου +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Χρήση παρενθέσεων ( )';

  @override
  String get dateFormatLabel => 'Μορφή ημερομηνίας';

  @override
  String get overviewDisplayModeLabel => 'Εμφάνιση επισκόπησης';

  @override
  String get chooseOverviewDisplayMode => 'Επιλογή εμφάνισης';

  @override
  String get overviewModeMoneyInOut => 'Εισροές/Εκροές';

  @override
  String get overviewModeBalance => 'Αρχικό/Τελικό υπόλοιπο';

  @override
  String get openingBalanceLabel => 'Αρχικό υπόλοιπο';

  @override
  String get closingBalanceLabel => 'Τελικό υπόλοιπο';

  @override
  String get todayAllowance => 'Διαθέσιμα για σήμερα';

  @override
  String get todayAllowanceOver => 'Πάνω από τον προϋπολογισμό του μήνα';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'απομένουν $days ημέρες',
      one: 'απομένει $days ημέρα',
    );
    return 'Με βάση τους μηνιαίους προϋπολογισμούς, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Μηνιαία όρια';

  @override
  String periodLimitTitle(String period) {
    return 'Όρια: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Απομένουν $days ημέρες',
      one: 'Απομένει $days ημέρα',
    );
    return '$_temp0, $amount την ημέρα';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'απομένουν $days ημέρες',
      one: 'απομένει $days ημέρα',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Μηνιαία';

  @override
  String get budgetGroupOther => 'Άλλες περίοδοι';

  @override
  String budgetOverBy(String amount) {
    return 'Υπέρβαση κατά $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Απομένουν $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Όριο $amount';
  }

  @override
  String get budgetProjected => 'Πρόβλεψη';

  @override
  String get noBudgetsForFilter =>
      'Δεν υπάρχουν προϋπολογισμοί αυτού του τύπου περιόδου';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Στον προϋπολογισμό $name απομένουν $left, μετά από αυτό $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Στον προϋπολογισμό $name απομένουν $left, με αυτό τον ξεπερνάς κατά $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Ο προϋπολογισμός $name έχει ήδη ξεπεραστεί κατά $over';
  }

  @override
  String get filterAll => 'Όλα';

  @override
  String get filterExpense => 'Έξοδο';

  @override
  String get filterIncome => 'Έσοδο';

  @override
  String get filterDebt => 'Χρέος';

  @override
  String get filterTransfer => 'Μεταφορά';

  @override
  String get noTransactionsOfType =>
      'Δεν υπάρχουν συναλλαγές αυτού του τύπου στην περίοδο';

  @override
  String get moneyDifference => 'Διαφορά';

  @override
  String get otherCategory => 'Άλλο';

  @override
  String get accountGroupMoney => 'Τα χρήματά μου';

  @override
  String get accountGroupSecurity => 'Ασφάλεια και ρυθμίσεις';

  @override
  String get freePlanShort => 'Δωρεάν';

  @override
  String get yesterdayShort => 'Χθες';

  @override
  String get todayShort => 'Σήμερα';

  @override
  String get themeDark => 'Σκούρο';

  @override
  String get themeSystem => 'Σύστημα';

  @override
  String get forgotPassword => 'Ξέχασες τον κωδικό;';

  @override
  String get forgotPasswordTitle => 'Ξέχασα τον κωδικό';

  @override
  String get forgotPasswordIntro =>
      'Συμπλήρωσε το email της εγγραφής σου. Θα σου στείλουμε σύνδεσμο για να ορίσεις νέο κωδικό.';

  @override
  String get sendResetLink => 'Αποστολή συνδέσμου';

  @override
  String get backToLogin => 'Πίσω στη σύνδεση';

  @override
  String get resendResetLink => 'Δεν ήρθε; Στείλε ξανά';

  @override
  String get resetLinkSentTitle => 'Έλεγξε τα εισερχόμενά σου';

  @override
  String resetLinkSentMessage(String email) {
    return 'Αν το $email είναι εγγεγραμμένο, θα έρθει σύνδεσμος επαναφοράς σε λίγα λεπτά. Έλεγξε και τα ανεπιθύμητα.';
  }

  @override
  String get deleteAccount => 'Διαγραφή λογαριασμού';

  @override
  String get deleteForever => 'Οριστική διαγραφή';

  @override
  String get deleteAccountWarningTitle => 'Δεν μπορεί να αναιρεθεί';

  @override
  String get deleteAccountWarning =>
      'Όλα τα πορτοφόλια, οι συναλλαγές, οι προϋπολογισμοί, οι στόχοι, οι υπενθυμίσεις και το τρέχον πρόγραμμά σου θα διαγραφούν από τον διακομιστή και από αυτή τη συσκευή. Αν θέλεις αντίγραφο, κάνε πρώτα εξαγωγή σε CSV.';

  @override
  String get deleteAccountPasswordHint =>
      'Συμπλήρωσε τον κωδικό σου για επιβεβαίωση';

  @override
  String get deleteAccountGoogleHint =>
      'Έκανες εγγραφή με Google και δεν έχεις κωδικό;';

  @override
  String get confirmWithGoogle => 'Επιβεβαίωση με Google';

  @override
  String get deleteAccountConfirmTitle => 'Διαγραφή αυτού του λογαριασμού;';

  @override
  String get deleteAccountConfirmMessage =>
      'Όλα τα δεδομένα διαγράφονται αμέσως και δεν μπορούν να ανακτηθούν.';

  @override
  String get newCategory => 'Νέα κατηγορία';

  @override
  String get parentCategoryLabel => 'Γονική κατηγορία';

  @override
  String get noParentCategory => 'Καμία';

  @override
  String get futureTransactionHint =>
      'Προγραμματισμένη: το υπόλοιπο αλλάζει μόνο αυτή την ημερομηνία.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Περιλαμβάνει έξοδα σε υποκατηγορίες: $names';
  }

  @override
  String get addCategory => 'Προσθήκη κατηγορίας';

  @override
  String get editCategory => 'Επεξεργασία κατηγορίας';

  @override
  String get categoryNameHint => 'Όνομα κατηγορίας';

  @override
  String get categoryGroupLabel => 'Ομάδα';

  @override
  String get chooseCategoryGroup => 'Επίλεξε ομάδα';

  @override
  String get chooseIcon => 'Επιλέξτε εικονίδιο';

  @override
  String get iconGroupFamily => 'Οικογένεια';

  @override
  String get iconGroupMoney => 'Χρήματα';

  @override
  String get iconLabel => 'Εικονίδιο';

  @override
  String get myCategoriesSection => 'Δικές σου';

  @override
  String get systemCategoriesSection => 'Έτοιμες';

  @override
  String get noCustomCategories =>
      'Δεν έχεις δημιουργήσει κατηγορίες. Πάτησε για προσθήκη.';

  @override
  String get categoryHidden => 'Κρυφές';

  @override
  String get hideCategory => 'Απόκρυψη';

  @override
  String get showCategory => 'Εμφάνιση ξανά';

  @override
  String deleteCategoryTitle(String name) {
    return 'Διαγραφή κατηγορίας $name;';
  }

  @override
  String get deleteCategoryMessage =>
      'Οι συναλλαγές και οι προϋπολογισμοί σου δεν επηρεάζονται. Μια κατηγορία που χρησιμοποιείται μπορεί μόνο να αποκρυφτεί, όχι να διαγραφεί.';

  @override
  String get accountGroupInfo => 'Πληροφορίες';

  @override
  String get contactUs => 'Επικοινωνία';

  @override
  String get registerAgreement =>
      'Δημιουργώντας λογαριασμό, αποδέχεστε τους [Όρους χρήσης] και την [Πολιτική απορρήτου].';

  @override
  String get termsOfUse => 'Όροι χρήσης';

  @override
  String get privacyPolicy => 'Πολιτική απορρήτου';

  @override
  String get openSourceLicenses => 'Άδειες ανοιχτού κώδικα';

  @override
  String get aboutDescription =>
      'Παρακολούθησε έξοδα, πορτοφόλια, προϋπολογισμούς και στόχους αποταμίευσης.';

  @override
  String get faqCurrencyQ =>
      'Γιατί το πορτοφόλι μου σε USD δεν προστίθεται στο σύνολο;';

  @override
  String get faqCurrencyA =>
      'Κάθε νόμισμα υπολογίζεται χωριστά και δεν μετατρέπεται ποτέ. Οι ισοτιμίες αλλάζουν καθημερινά, οπότε ένα κοινό σύνολο δεν θα ήταν πραγματικό υπόλοιπο.';

  @override
  String get faqFutureQ =>
      'Οι μελλοντικές συναλλαγές μετρούν στον προϋπολογισμό μου;';

  @override
  String get faqFutureA =>
      'Όχι ακόμη. Μια συναλλαγή που καταχωρίζεις από πριν μετρά ως έξοδο μόνο όταν έρθει η ημερομηνία της.';

  @override
  String get faqAllowanceQ => 'Πώς υπολογίζονται τα «Διαθέσιμα για σήμερα»;';

  @override
  String get faqAllowanceA =>
      'Είναι ό,τι απομένει από τον μηνιαίο προϋπολογισμό σου διά τις ημέρες που απομένουν, μαζί με τη σημερινή. Η κάρτα δεν εμφανίζεται αν δεν έχεις μηνιαίο προϋπολογισμό.';

  @override
  String get faqOfflineQ => 'Μπορώ να χρησιμοποιώ την εφαρμογή εκτός σύνδεσης;';

  @override
  String get faqOfflineA =>
      'Ναι για πορτοφόλια, συναλλαγές και προϋπολογισμούς: στέλνονται μόλις συνδεθείς ξανά. Οι κατηγορίες, οι υπενθυμίσεις και οι επαναλαμβανόμενες συναλλαγές χρειάζονται σύνδεση.';

  @override
  String get faqCategoryQ => 'Γιατί δεν μπορώ να διαγράψω μια κατηγορία;';

  @override
  String get faqCategoryA =>
      'Μια κατηγορία που χρησιμοποιείται σε συναλλαγή, προϋπολογισμό ή επανάληψη μπορεί μόνο να αποκρυφτεί. Δεν εμφανίζεται πια στις επιλογές, αλλά το ιστορικό σου μένει ανέπαφο.';

  @override
  String get faqDeviceQ => 'Θα χάσω τα δεδομένα μου αν αλλάξω τηλέφωνο;';

  @override
  String get faqDeviceA =>
      'Όχι. Συνδέσου με τον ίδιο λογαριασμό και θα ληφθούν αυτόματα. Άνοιξε πρώτα την εφαρμογή με σύνδεση στο παλιό τηλέφωνο, για να σταλούν όσα καταχώρισες εκτός σύνδεσης.';

  @override
  String get comingSoon => 'Έρχεται σύντομα';

  @override
  String get plansComingSoonMessage =>
      'Αυτά τα προγράμματα ετοιμάζονται και δεν μπορείς ακόμη να τα αγοράσεις. Ό,τι υπάρχει στη δωρεάν έκδοση συνεχίζει να λειτουργεί κανονικά.';

  @override
  String get transactionTypeLabel => 'Τύπος συναλλαγής';

  @override
  String get categoryTypeLabel => 'Τύπος κατηγορίας';

  @override
  String get clearFilter => 'Καθαρισμός φίλτρου';

  @override
  String get shareWallet => 'Κοινή χρήση πορτοφολιού';

  @override
  String get inviteByEmail => 'Πρόσκληση με email';

  @override
  String get shareWalletExplanation =>
      'Όσοι προσκαλείς πρέπει να αποδεχτούν πριν δουν το πορτοφόλι. Βλέπουν όλες τις συναλλαγές του και τα ονόματα των κατηγοριών που δημιούργησες. Μόνο εσύ μπορείς να επεξεργαστείς ή να διαγράψεις το πορτοφόλι και να προσκαλέσεις άλλους.';

  @override
  String get shareWaiting => 'Αναμονή αποδοχής';

  @override
  String get permissionView => 'Μόνο προβολή';

  @override
  String get permissionWrite => 'Μπορεί να προσθέτει συναλλαγές';

  @override
  String get permissionViewDescription =>
      'Βλέπει το υπόλοιπο και τις συναλλαγές αλλά δεν αλλάζει τίποτα.';

  @override
  String get permissionWriteDescription =>
      'Προσθέτει συναλλαγές και επεξεργάζεται ή διαγράφει όσες πρόσθεσε.';

  @override
  String get removeMember => 'Αφαίρεση από το πορτοφόλι';

  @override
  String get cancelInvitation => 'Ακύρωση πρόσκλησης';

  @override
  String get shareEmptyTitle => 'Αυτό το πορτοφόλι δεν είναι ακόμη κοινόχρηστο';

  @override
  String get shareEmptyHint =>
      'Προσκάλεσε κάποιον με email για να παρακολουθείτε μαζί αυτό το πορτοφόλι.';

  @override
  String get inviteEmailHint => 'Email του ατόμου που προσκαλείς';

  @override
  String get inviteExplanation =>
      'Θα λάβει email και θα δει την πρόσκληση στην εφαρμογή όταν συνδεθεί με αυτό ακριβώς το email. Αν δεν έχει λογαριασμό, θα τη δει αφού κάνει εγγραφή με αυτό το email.';

  @override
  String get sendInvitation => 'Αποστολή πρόσκλησης';

  @override
  String get walletInvitations => 'Προσκλήσεις πορτοφολιών';

  @override
  String get noInvitationsTitle => 'Δεν υπάρχουν προσκλήσεις';

  @override
  String get noInvitationsHint =>
      'Όταν κάποιος σε προσκαλέσει σε κοινό πορτοφόλι, θα εμφανιστεί εδώ.';

  @override
  String get declineInvitation => 'Απόρριψη';

  @override
  String get acceptInvitation => 'Αποδοχή';

  @override
  String get sharedWithMe => 'Κοινόχρηστα με εσένα';

  @override
  String get walletOwnerLabel => 'Κάτοχος';

  @override
  String get yourPermissionLabel => 'Το δικαίωμά σου';

  @override
  String get leaveWallet => 'Αποχώρηση από το πορτοφόλι';

  @override
  String get readOnlyTransactionNote =>
      'Μπορείς μόνο να δεις αυτή τη συναλλαγή.';

  @override
  String changePermissionTo(String permission) {
    return 'Αλλαγή σε: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name: δεν θα βλέπει πια αυτό το πορτοφόλι. Οι συναλλαγές που πρόσθεσε διατηρούνται.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Η πρόσκληση που στάλθηκε στο $email δεν θα ισχύει πια.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Πρόσκληση από $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count σε εκκρεμότητα';
  }

  @override
  String get walletEventsShared =>
      'Όσοι μοιράζονται ένα πορτοφόλι βλέπουν και τις εκδηλώσεις που έχουν οριστεί για αυτό.';

  @override
  String walletOfOwner(String name) {
    return 'Κάτοχος: $name';
  }

  @override
  String recordedBy(String name) {
    return 'από $name';
  }

  @override
  String get recordedByMe => 'Προστέθηκε από εσένα';

  @override
  String get recorder => 'Προστέθηκε από';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Δεν θα βλέπεις πια το πορτοφόλι $wallet. Οι συναλλαγές που πρόσθεσες μένουν στο πορτοφόλι (κάτοχος: $owner).';
  }

  @override
  String get verifyEmail => 'Επαλήθευση email';

  @override
  String get emailNotVerified => 'Δεν έχει επαληθευτεί';

  @override
  String get wrongEmailGoBack => 'Λάθος email; Γύρνα πίσω και διόρθωσέ το';

  @override
  String get verifyEmailReason =>
      'Οι προσκλήσεις πορτοφολιών στέλνονται με email, οπότε η εφαρμογή πρέπει να ξέρει ότι η διεύθυνση είναι δική σου.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Επαλήθευσε το email σου για να δεις προσκλήσεις';

  @override
  String verificationCodeSent(String email) {
    return 'Στείλαμε έναν 6ψήφιο κωδικό στο $email. Ισχύει για 15 λεπτά. Έλεγξε και τα ανεπιθύμητα.';
  }

  @override
  String get resendCode => 'Νέα αποστολή κωδικού';

  @override
  String resendCodeIn(int seconds) {
    return 'Νέα αποστολή σε $seconds δ.';
  }

  @override
  String get confirmCode => 'Επαλήθευση';

  @override
  String get appLock => 'Κλείδωμα εφαρμογής';

  @override
  String get appLockWithPin => 'Κλείδωμα με PIN';

  @override
  String get appLockOn => 'Ναι';

  @override
  String get appLockOff => 'Όχι';

  @override
  String get appLockExplain =>
      'Η εφαρμογή κλειδώνει όταν την ανοίγεις ξανά ή αφού λείψεις για 30 δευτερόλεπτα ή περισσότερο. Η αποσύνδεση απενεργοποιεί το κλείδωμα.';

  @override
  String get unlockWithBiometrics =>
      'Ξεκλείδωμα με δακτυλικό αποτύπωμα ή πρόσωπο';

  @override
  String get biometricReason =>
      'Επιβεβαίωσε ότι είσαι εσύ για να ανοίξει η εφαρμογή';

  @override
  String get changePin => 'Αλλαγή PIN';

  @override
  String get createPin => 'Δημιουργία PIN';

  @override
  String get createPinHint => 'Επίλεξε ψηφία που ξέρεις μόνο εσύ';

  @override
  String get repeatPin => 'Επανάληψη PIN';

  @override
  String get repeatPinHint => 'Βάλε ξανά τα ίδια ψηφία';

  @override
  String get useFourDigitPin => 'Χρήση PIN 4 ψηφίων';

  @override
  String get useSixDigitPin => 'Χρήση PIN 6 ψηφίων';

  @override
  String get enterPin => 'Βάλε το PIN';

  @override
  String get enterCurrentPin => 'Βάλε το τρέχον PIN';

  @override
  String get wrongPin => 'Λάθος PIN';

  @override
  String get pinMismatch => 'Τα PIN δεν ταιριάζουν. Ξεκίνα από την αρχή.';

  @override
  String get pinTooEasy => 'Αυτό το PIN μαντεύεται πολύ εύκολα. Διάλεξε άλλο.';

  @override
  String get pinErase => 'Διαγραφή ενός ψηφίου';

  @override
  String get forgotPin => 'Ξέχασα το PIN';

  @override
  String get forgotPinExplain =>
      'Θα γίνει αποσύνδεση. Συνδέσου ξανά για να μπεις και να ορίσεις νέο PIN. Τα δεδομένα αυτής της συσκευής διατηρούνται.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds δευτερόλεπτα',
      one: '$seconds δευτερόλεπτο',
    );
    return 'Πάρα πολλές λάθος προσπάθειες. Δοκίμασε ξανά σε $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Ψηφία: $count από $total';
  }

  @override
  String get debtBook => 'Βιβλίο χρεών';

  @override
  String get addDebt => 'Προσθήκη χρέους';

  @override
  String get debtOwedToMe => 'Μου χρωστούν';

  @override
  String get debtIOwe => 'Χρωστάω';

  @override
  String get debtSettled => 'Εξοφλημένα';

  @override
  String get debtTheyOweMe => 'Μου χρωστά ακόμη';

  @override
  String get debtIOweThem => 'Χρωστάω ακόμη';

  @override
  String get debtCollect => 'Καταχώριση είσπραξης';

  @override
  String get debtRepay => 'Καταχώριση αποπληρωμής';

  @override
  String get debtSetReminder => 'Ορισμός υπενθύμισης';

  @override
  String get debtPerson => 'Οφειλέτης/δανειστής';

  @override
  String get debtPersonHint => 'Συμπλήρωσε ένα όνομα';

  @override
  String debtSamePerson(String name) {
    return 'Χρήση του ονόματος που υπάρχει ήδη στο βιβλίο χρεών: $name';
  }

  @override
  String get debtRename => 'Μετονομασία ή συγχώνευση';

  @override
  String debtMergeWith(String target) {
    return 'Συγχώνευση με: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Μετονομασία από $source σε $target;';
  }

  @override
  String debtRenameNote(String source) {
    return 'Όλα τα δάνεια και οι εξοφλήσεις με το όνομα $source θα πάρουν το νέο όνομα.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Όλα τα δάνεια και οι εξοφλήσεις με το όνομα $source θα μεταφερθούν στο όνομα $target. Κάνε συγχώνευση μόνο αν είναι το ίδιο άτομο, γιατί δεν αναιρείται.';
  }

  @override
  String get debtDueDate => 'Προθεσμία';

  @override
  String get debtNoDueDate => 'Χωρίς προθεσμία';

  @override
  String get debtClearDueDate => 'Αφαίρεση προθεσμίας';

  @override
  String get debtDueToday => 'Λήγει σήμερα';

  @override
  String get debtUnnamed => 'Χωρίς όνομα';

  @override
  String get debtUnnamedHint => 'Πρόσθεσε όνομα για να μπει στο βιβλίο χρεών';

  @override
  String get debtNotCountedYet => 'μελλοντική, δεν μετρά ακόμη';

  @override
  String get debtPersonEmpty => 'Δεν απομένει τίποτα εδώ.';

  @override
  String get debtBookEmpty =>
      'Δεν υπάρχουν χρέη. Καταχώρισε χρήματα που δάνεισες ή δανείστηκες με ένα όνομα και η εφαρμογή θα παρακολουθεί τι απομένει.';

  @override
  String get debtBookExplain =>
      'Τα υπόλοιπα προκύπτουν από συναλλαγές Χρέους με όνομα. Όταν επιστραφεί ένα μέρος, καταχώρισε είσπραξη ή αποπληρωμή με το ίδιο όνομα. Τους τόκους καταχώρισέ τους χωριστά ως έσοδο ή έξοδο.';

  @override
  String debtDueOn(String date) {
    return 'Λήγει $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ημέρες καθυστέρηση',
      one: '$days ημέρα καθυστέρηση',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count χρέη χωρίς όνομα',
      one: '$count χρέος χωρίς όνομα',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Είσπραξη από $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Αποπληρωμή σε $name: $amount';
  }

  @override
  String get quickEntry => 'Γρήγορη καταχώριση';

  @override
  String get quickEntryHint => 'π.χ. καφές 3,50';

  @override
  String get quickEntryExamples =>
      'Γράψε μια γραμμή με ένα ποσό και η εφαρμογή βρίσκει την κατηγορία:\n• μεσημεριανό 12 χθες\n• βενζίνη 40 τη Δευτέρα\n• δάνεισα 20 στην Άννα';

  @override
  String get quickEntryNoAmount => 'Δεν υπάρχει ποσό ακόμη';

  @override
  String get quickEntryEditMore => 'Περισσότερα πεδία';

  @override
  String get quickEntryDate => 'Ημερομηνία';

  @override
  String get importFile => 'Εισαγωγή από CSV/Excel';

  @override
  String get importIntro =>
      'Φέρε συναλλαγές από άλλη εφαρμογή ή υπολογιστικό φύλλο.';

  @override
  String get importHelp =>
      'Αρχείο .xlsx ή .csv με στήλη ημερομηνίας και στήλη ποσού. Χρησιμοποιούνται και οι στήλες κατηγορίας, πορτοφολιού και σημείωσης, αν υπάρχουν.\n\nΕλέγχεις τα πάντα πριν από την εισαγωγή και μπορείς να την αναιρέσεις αμέσως μετά.';

  @override
  String get importChooseFile => 'Επιλογή αρχείου';

  @override
  String get importOtherFile => 'Επιλογή άλλου αρχείου';

  @override
  String get importNeedWallet =>
      'Δημιούργησε τουλάχιστον ένα πορτοφόλι πριν από την εισαγωγή.';

  @override
  String get importColumns => 'Στήλες του αρχείου';

  @override
  String get importColumnsMissing =>
      'Δείξε στην εφαρμογή ποιες στήλες έχουν την ημερομηνία και το ποσό.';

  @override
  String get importColumnNone => 'Καμία';

  @override
  String get importFieldDate => 'Ημερομηνία';

  @override
  String get importFieldAmount => 'Ποσό';

  @override
  String get importFieldMoneyIn => 'Εισροές';

  @override
  String get importFieldMoneyOut => 'Εκροές';

  @override
  String get importFieldType => 'Τύπος (έσοδο/έξοδο)';

  @override
  String get importFieldCategory => 'Κατηγορία';

  @override
  String get importFieldWallet => 'Πορτοφόλι';

  @override
  String get importFieldCurrency => 'Νόμισμα';

  @override
  String get importFieldNote => 'Σημείωση';

  @override
  String get importFieldPerson => 'Οφειλέτης/δανειστής';

  @override
  String get importFieldDueDate => 'Προθεσμία';

  @override
  String get importWallets => 'Εισαγωγή στο πορτοφόλι';

  @override
  String get importWalletUnnamed => 'Όλες οι συναλλαγές';

  @override
  String get importCategories => 'Κατηγορίες που δεν υπάρχουν στην εφαρμογή';

  @override
  String get importCategoryUnnamed => 'Χωρίς κατηγορία';

  @override
  String get importSimilarNames => 'Παρόμοια ονόματα';

  @override
  String get importSimilarNamesHelp =>
      'Ενεργοποίησέ το αν είναι το ίδιο άτομο, ώστε το βιβλίο χρεών να μην το χωρίσει στα δύο.';

  @override
  String importRecordAs(String name, String target) {
    return 'Καταχώριση: $name ως $target';
  }

  @override
  String get importKeepBalance => 'Διατήρηση υπολοίπων πορτοφολιών';

  @override
  String get importKeepBalanceHelp =>
      'Ενεργοποίησέ το αν τα υπόλοιπα είναι ήδη σωστά: η εφαρμογή προσθέτει μία διόρθωση πριν από την πρώτη συναλλαγή. Απενεργοποίησέ το για νέο, άδειο πορτοφόλι.';

  @override
  String get importBalanceAfter => 'Υπόλοιπο μετά την εισαγωγή';

  @override
  String get importSample => 'Προεπισκόπηση';

  @override
  String get importNothing => 'Δεν υπάρχουν νέες συναλλαγές για εισαγωγή.';

  @override
  String get importTransfersNote =>
      'Οι μεταφορές αποθηκεύονται ως διορθώσεις υπολοίπου, όχι ως έσοδα ή έξοδα.';

  @override
  String get importUndo => 'Αναίρεση';

  @override
  String get importUndone => 'Αναιρέθηκε. Οι νέες κατηγορίες διατηρήθηκαν.';

  @override
  String get importFinish => 'Τέλος';

  @override
  String get importNoGroup =>
      'Οι ομάδες κατηγοριών δεν έχουν φορτωθεί. Συνδέσου στο διαδίκτυο και δοκίμασε ξανά.';

  @override
  String importCategoryNew(String name) {
    return 'Δημιουργία «$name»';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count συναλλαγές',
      one: '$count συναλλαγή',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count γραμμές δεν εισήχθησαν',
      one: '$count γραμμή δεν εισήχθη',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Γραμμή $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Παραλείφθηκαν $count συναλλαγές που υπάρχουν',
      one: 'Παραλείφθηκε $count συναλλαγή που υπάρχει',
    );
    return '$_temp0 ήδη στις καταχωρίσεις σου.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count συναλλαγών',
      one: '$count συναλλαγής',
    );
    return 'Εισαγωγή $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Εισήχθησαν $count συναλλαγές',
      one: 'Εισήχθη $count συναλλαγή',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count συναλλαγές',
      one: '$count συναλλαγή',
    );
    return '$_temp0, $from έως $to';
  }

  @override
  String get events => 'Εκδηλώσεις';

  @override
  String get eventAdd => 'Προσθήκη εκδήλωσης';

  @override
  String get eventNew => 'Νέα εκδήλωση';

  @override
  String get eventEdit => 'Επεξεργασία εκδήλωσης';

  @override
  String get eventEmpty => 'Δεν υπάρχουν εκδηλώσεις';

  @override
  String get eventExplanation =>
      'Ομαδοποίησε τα έσοδα και τα έξοδα μιας περίστασης, όπως ένα ταξίδι ή ένας γάμος, για να δεις πόσο κόστισε.';

  @override
  String get eventRunning => 'Σε εξέλιξη';

  @override
  String get eventFinished => 'Έληξε';

  @override
  String get eventLoadFailed => 'Δεν ήταν δυνατή η φόρτωση των εκδηλώσεων';

  @override
  String get eventName => 'Όνομα εκδήλωσης';

  @override
  String get eventNameHint => 'Για παράδειγμα: Ταξίδι στο Ντα Νανγκ';

  @override
  String get eventStart => 'Ημερομηνία έναρξης';

  @override
  String get eventEnd => 'Ημερομηνία λήξης';

  @override
  String get eventNoEnd => 'Δεν έχει οριστεί';

  @override
  String get eventWallet => 'Πορτοφόλι';

  @override
  String get eventAllWallets => 'Όλα τα πορτοφόλια μου';

  @override
  String get eventEndBeforeStart =>
      'Η ημερομηνία λήξης δεν μπορεί να είναι πριν από την ημερομηνία έναρξης.';

  @override
  String eventFromDate(String date) {
    return 'Από $date';
  }

  @override
  String get eventSpent => 'Ξοδεύτηκαν';

  @override
  String get eventReceived => 'Εισπράχθηκαν';

  @override
  String get eventNothingYet => 'Δεν υπάρχουν συναλλαγές';

  @override
  String get eventNoTransactions =>
      'Δεν υπάρχουν συναλλαγές. Επίλεξε αυτή την εκδήλωση στα περισσότερα στοιχεία όταν προσθέτεις συναλλαγή ή ενεργοποίησε τη λειτουργία ταξιδιού για αυτόματη επιλογή.';

  @override
  String get eventNone => 'Καμία εκδήλωση';

  @override
  String get eventChoose => 'Επιλογή εκδήλωσης';

  @override
  String get eventDeleteTitle => 'Διαγραφή εκδήλωσης';

  @override
  String eventDeleteMessage(String name) {
    return 'Διαγραφή «$name»; Οι συναλλαγές της μένουν στις καταχωρίσεις σου.';
  }

  @override
  String get travelMode => 'Λειτουργία ταξιδιού';

  @override
  String get travelModeHelp =>
      'Οι νέες συναλλαγές μπαίνουν αυτόματα σε αυτή την εκδήλωση. Απενεργοποιείται όταν λήξει η εκδήλωση.';

  @override
  String get travelModeOn => 'Ναι';

  @override
  String get moreDetails => 'Περισσότερα στοιχεία';

  @override
  String get excludeFromReport => 'Εξαίρεση από τις αναφορές';

  @override
  String get excludeFromReportHelp =>
      'Αλλάζει το υπόλοιπο του πορτοφολιού, αλλά δεν μετρά σε έσοδα, έξοδα, προϋπολογισμούς ή αναφορές.';

  @override
  String get excludedIncomeRow => 'Έσοδα εκτός αναφορών';

  @override
  String get excludedExpenseRow => 'Έξοδα εκτός αναφορών';

  @override
  String get transferFee => 'Προμήθεια μεταφοράς';

  @override
  String get transferFeeAdd => 'Προσθήκη προμήθειας';

  @override
  String get transferFeeHelp =>
      'Η προμήθεια καταχωρίζεται ως ξεχωριστό έξοδο στο πορτοφόλι προέλευσης.';

  @override
  String get transferFeeCategory => 'Κατηγορία προμήθειας';

  @override
  String get transferFeeNote => 'Προμήθεια μεταφοράς';

  @override
  String suggestedCategory(String name) {
    return 'Πρόταση: $name';
  }

  @override
  String get walletTypeCredit => 'Πιστωτική κάρτα';

  @override
  String get walletTypeCreditSubtitle =>
      'Παρακολούθησε το όριο, την οφειλή και την προθεσμία πληρωμής';

  @override
  String get creditLimit => 'Πιστωτικό όριο';

  @override
  String get creditOwed => 'Οφειλή';

  @override
  String get creditOwedAtStart => 'Αρχική οφειλή';

  @override
  String get creditOwedHelp =>
      'Συμπλήρωσε το υπόλοιπο του τελευταίου λογαριασμού της κάρτας. Κάθε έξοδο με την κάρτα αυξάνει την οφειλή· η μεταφορά χρημάτων στην κάρτα την εξοφλεί.';

  @override
  String get creditAvailable => 'Διαθέσιμο όριο';

  @override
  String get statementDay => 'Ημέρα έκδοσης λογαριασμού';

  @override
  String get paymentDueDay => 'Ημέρα πληρωμής';

  @override
  String dayOfEveryMonth(int day) {
    return 'Ημέρα $day κάθε μήνα';
  }

  @override
  String get dayOfMonthNote =>
      'Στους μήνες χωρίς αυτή την ημέρα ισχύει η τελευταία του μήνα.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'σε $days ημέρες',
      one: 'αύριο',
      zero: 'σήμερα',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'λήγει σε $days ημέρες',
      one: 'λήγει αύριο',
      zero: 'λήγει σήμερα',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Χρωστάς $amount';
  }

  @override
  String get nextDueDate => 'Επόμενη προθεσμία πληρωμής';

  @override
  String get payCredit => 'Εξόφληση κάρτας';

  @override
  String get archived => 'Αρχειοθετημένα';

  @override
  String get archiveWallet => 'Αρχειοθέτηση πορτοφολιού';

  @override
  String get unarchiveWallet => 'Χρήση ξανά αυτού του πορτοφολιού';

  @override
  String archiveWalletTitle(String name) {
    return 'Αρχειοθέτηση πορτοφολιού $name;';
  }

  @override
  String get archiveWalletMessage =>
      'Το πορτοφόλι φεύγει από τις λίστες επιλογής και δεν μετρά πια στο συνολικό υπόλοιπο. Οι παλιές συναλλαγές του μένουν στις καταχωρίσεις και τις αναφορές.\n\nΟι επαναλαμβανόμενες συναλλαγές του απενεργοποιούνται. Αν χρησιμοποιήσεις ξανά το πορτοφόλι, πρέπει να τις ενεργοποιήσεις εσύ.';

  @override
  String get archivedWalletNote =>
      'Αυτό το πορτοφόλι είναι αρχειοθετημένο, οπότε δεν μπορείς να προσθέσεις συναλλαγές.';

  @override
  String get walletEditHint =>
      'Σύρε τη λαβή αριστερά για αλλαγή σειράς. Κλείσε τον διακόπτη για να μη μετρά το πορτοφόλι στο σύνολο.';

  @override
  String get walletCategories => 'Κατηγορίες πορτοφολιού';

  @override
  String get walletCategoriesAll => 'Χρησιμοποιούνται όλες οι κατηγορίες';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count κατηγορίες ανενεργές',
      one: '$count κατηγορία ανενεργή',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Οι κατηγορίες που απενεργοποιείς δεν εμφανίζονται πια όταν προσθέτεις συναλλαγή σε αυτό το πορτοφόλι. Οι παλιές συναλλαγές και οι αναφορές δεν αλλάζουν.';

  @override
  String get turnAllOn => 'Ενεργοποίηση όλων';

  @override
  String get turnAllOff => 'Απενεργοποίηση όλων';

  @override
  String get categoryWallets => 'Πορτοφόλια που τη χρησιμοποιούν';

  @override
  String get categoryWalletsHelp =>
      'Αν την απενεργοποιήσεις για ένα πορτοφόλι, η κατηγορία δεν εμφανίζεται πια όταν προσθέτεις συναλλαγή εκεί. Οι παλιές συναλλαγές και οι αναφορές δεν αλλάζουν.';

  @override
  String get mergeCategory => 'Συγχώνευση με άλλη';

  @override
  String get mergeAction => 'Συγχώνευση';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Συγχώνευση $source με $target;';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count συναλλαγές μεταφέρονται',
      one: '$count συναλλαγή μεταφέρεται',
    );
    return '$_temp0 στην κατηγορία $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count υποκατηγορίες μεταφέρονται',
      one: '$count υποκατηγορία μεταφέρεται',
    );
    return '$_temp0 στην κατηγορία $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count προϋπολογισμοί μεταφέρονται',
      one: '$count προϋπολογισμός μεταφέρεται',
    );
    return '$_temp0 στην κατηγορία $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count προϋπολογισμοί αφαιρούνται',
      one: '$count προϋπολογισμός αφαιρείται',
    );
    return '$_temp0, επειδή η κατηγορία $target έχει ήδη για την ίδια περίοδο.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Η κατηγορία $source διαγράφεται. Δεν μπορεί να αναιρεθεί.';
  }

  @override
  String get noMergeTarget =>
      'Δεν υπάρχει κατηγορία ίδιου τύπου για συγχώνευση.';

  @override
  String get sortCategories => 'Ταξινόμηση';

  @override
  String get sortByName => 'Κατά όνομα';

  @override
  String get sortByFrequency => 'Πιο συχνές';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString συναλλαγές',
      one: '$countString συναλλαγή',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Υπόλοιπο τέλους ημέρας';

  @override
  String get viewMode => 'Προβολή ως';

  @override
  String get viewByTransaction => 'Ανά συναλλαγή';

  @override
  String get viewByCategory => 'Ανά κατηγορία';

  @override
  String get viewCalendar => 'Ημερολόγιο';

  @override
  String get calendarTitle => 'Ημερολόγιο συναλλαγών';

  @override
  String get calendarDayEmpty => 'Δεν υπάρχουν συναλλαγές αυτή την ημέρα.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Τα κελιά δείχνουν μόνο $currency. Πάτησε μια ημέρα για να δεις όλες τις συναλλαγές.';
  }

  @override
  String get advancedSearch => 'Σύνθετη αναζήτηση';

  @override
  String get searchResults => 'Αποτελέσματα αναζήτησης';

  @override
  String get searchResetFilters => 'Επαναφορά';

  @override
  String get allCategoriesOption => 'Όλες οι κατηγορίες';

  @override
  String get amountFrom => 'Ποσό από';

  @override
  String get amountTo => 'Ποσό έως';

  @override
  String get anyDate => 'Οποιοδήποτε';

  @override
  String get amountRangeInvalid =>
      'Το μικρότερο ποσό δεν μπορεί να ξεπερνά το μεγαλύτερο.';

  @override
  String get searchNothingFound =>
      'Δεν βρέθηκαν συναλλαγές. Δοκίμασε λιγότερα κριτήρια.';

  @override
  String get searchTotalsNote =>
      'Οι εισροές και οι εκροές δεν περιλαμβάνουν μεταφορές, διορθώσεις υπολοίπου και συναλλαγές εκτός αναφορών.';

  @override
  String get duplicateTitle => 'Αντίγραφο συναλλαγής';

  @override
  String get duplicateNotCopied =>
      'Οι φωτογραφίες και η προθεσμία δεν αντιγράφονται.';

  @override
  String get duplicateEditFirst => 'Επεξεργασία πριν την αποθήκευση';

  @override
  String get duplicateDone => 'Η συναλλαγή αντιγράφηκε';

  @override
  String duplicateDoneOn(String date) {
    return 'Η νέα συναλλαγή έχει ημερομηνία $date.';
  }

  @override
  String get viewAction => 'Προβολή';

  @override
  String get previousDay => 'Προηγούμενη ημέρα';

  @override
  String get nextDay => 'Επόμενη ημέρα';

  @override
  String get photos => 'Φωτογραφίες';

  @override
  String photosHelp(int max) {
    return 'Αποδείξεις, τιμολόγια... έως $max φωτογραφίες.';
  }

  @override
  String get addPhoto => 'Προσθήκη φωτογραφίας';

  @override
  String get removePhoto => 'Αφαίρεση φωτογραφίας';

  @override
  String get takePhoto => 'Λήψη φωτογραφίας';

  @override
  String get chooseFromLibrary => 'Επιλογή από τη συλλογή';

  @override
  String get photoOpenFailed =>
      'Δεν ήταν δυνατό το άνοιγμα της κάμερας ή της συλλογής. Έλεγξε τα δικαιώματα της εφαρμογής στις ρυθμίσεις της συσκευής.';

  @override
  String photoUnsupported(int size) {
    return 'Αυτή η φωτογραφία δεν μπορεί να χρησιμοποιηθεί. Επίλεξε JPG, PNG ή WebP κάτω από $size MB.';
  }

  @override
  String get photoLoadFailed => 'Η φωτογραφία δεν φορτώθηκε';

  @override
  String photoCounter(int index, int total) {
    return 'Φωτογραφία $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Τι καλύπτει ο προϋπολογισμός';

  @override
  String get budgetScopeTotalHelp => 'Όλα τα έξοδα της περιόδου';

  @override
  String get budgetScopeCategoriesHelp =>
      'Μία ή περισσότερες κατηγορίες με κοινό όριο';

  @override
  String get remainingCategories => 'Υπόλοιπες κατηγορίες';

  @override
  String get budgetScopeRemainingHelp =>
      'Έξοδα σε κατηγορίες χωρίς δικό τους προϋπολογισμό για την ίδια περίοδο';

  @override
  String doneWithCount(int count) {
    return 'Τέλος ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Περιλαμβάνεται στην κατηγορία $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Ο προϋπολογισμός «$name» υπάρχει ήδη για $range. Επεξεργάσου τον ή επίλεξε άλλες κατηγορίες ή άλλη περίοδο.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names και $count ακόμη';
  }

  @override
  String get finishedBudgets => 'Ολοκληρωμένοι προϋπολογισμοί';

  @override
  String get noFinishedBudgets =>
      'Δεν υπάρχουν ολοκληρωμένοι προϋπολογισμοί. Εμφανίζονται εδώ όταν λήξει η περίοδός τους.';

  @override
  String get firstDayOfMonthLabel => 'Πρώτη ημέρα του μήνα';

  @override
  String get firstDayOfMonthHelp =>
      'Επίλεξε την ημέρα που πληρώνεσαι, ώστε «αυτός ο μήνας» να τρέχει από εκείνη την ημέρα έως την προηγούμενή της τον επόμενο μήνα. Ισχύει για επισκόπηση, συναλλαγές, αναφορές και νέους προϋπολογισμούς σε αυτή τη συσκευή. Οι υπάρχοντες προϋπολογισμοί διατηρούν την περίοδό τους.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Μέσος όρος των προηγούμενων $count μηνών',
      one: 'Μέσος όρος του προηγούμενου μήνα',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Προηγούμενος μήνας';

  @override
  String get byMemberTitle => 'Ανά μέλος';

  @override
  String get byMemberMe => 'Εσύ';

  @override
  String get bills => 'Λογαριασμοί πληρωμής';

  @override
  String get billAdd => 'Προσθήκη λογαριασμού πληρωμής';

  @override
  String get billEdit => 'Επεξεργασία λογαριασμού πληρωμής';

  @override
  String get billEmpty => 'Δεν υπάρχουν λογαριασμοί πληρωμής';

  @override
  String get billExplanation =>
      'Ρεύμα, νερό, ίντερνετ, δίδακτρα... Λαμβάνεις υπενθύμιση όταν λήγει ένας λογαριασμός και καταχωρίζεται μόνο όταν πατήσεις Πληρωμή.';

  @override
  String get billOverdue => 'Εκπρόθεσμο';

  @override
  String get billDueSoon => 'Λήγουν μέσα σε 7 ημέρες';

  @override
  String get billLater => 'Προσεχώς';

  @override
  String get billFinished => 'Ολοκληρωμένοι';

  @override
  String get billPay => 'Πληρωμή';

  @override
  String get billSkip => 'Παράλειψη αυτής της περιόδου';

  @override
  String billSkipTitle(String date) {
    return 'Παράλειψη της περιόδου $date;';
  }

  @override
  String get billSkipMessage =>
      'Ο λογαριασμός περνά στην επόμενη περίοδο και δεν καταχωρίζεται έξοδο.';

  @override
  String get billFinish => 'Λήξη λογαριασμού πληρωμής';

  @override
  String get billResume => 'Συνέχιση λογαριασμού πληρωμής';

  @override
  String get billDeleteTitle => 'Διαγραφή λογαριασμού πληρωμής;';

  @override
  String billDeleteMessage(String name) {
    return 'Διαγραφή «$name»; Οι πληρωμές που έχουν καταχωριστεί μένουν στις συναλλαγές σου.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Λήγει $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ημέρες',
      one: '$days ημέρα',
    );
    return '$_temp0 καθυστέρηση';
  }

  @override
  String billLastPaid(String date) {
    return 'Τελευταία ολοκληρωμένη περίοδος: $date';
  }

  @override
  String get billFirstDue => 'Πρώτη προθεσμία';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count λογαριασμοί',
      one: '$count λογαριασμός',
    );
    return '$_temp0 για πληρωμή';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, σου υπενθυμίζει να πληρώσεις $amount ($category) από $wallet. Μπορείς να αλλάζεις το ποσό σε κάθε πληρωμή.';
  }

  @override
  String billActionFailed(String message) {
    return 'Δεν πέτυχε: $message';
  }

  @override
  String get exportFile => 'Εξαγωγή σε CSV/Excel';

  @override
  String get exportTitle => 'Εξαγωγή συναλλαγών';

  @override
  String get exportRange => 'Χρονικό διάστημα';

  @override
  String get exportAllTime => 'Όλο το διάστημα';

  @override
  String get exportLastMonth => 'Προηγούμενος μήνας';

  @override
  String get exportThisYear => 'Αυτό το έτος';

  @override
  String get exportCustomRange => 'Προσαρμογή';

  @override
  String get exportType => 'Τύπος συναλλαγής';

  @override
  String get exportAllTypes => 'Όλα';

  @override
  String get exportFormat => 'Μορφή';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Θα εξαχθούν $count συναλλαγές',
      one: 'Θα εξαχθεί $count συναλλαγή',
    );
    return '$_temp0.';
  }

  @override
  String get exportNothing =>
      'Καμία συναλλαγή δεν ταιριάζει με αυτή την επιλογή.';

  @override
  String get exportTypeNote =>
      'Οι μεταφορές και οι διορθώσεις υπολοίπου περιλαμβάνονται μόνο με την επιλογή «Όλα».';

  @override
  String get exportOfflineNote =>
      'Είσαι εκτός σύνδεσης, οπότε το αρχείο έχει μόνο όσα δεδομένα υπάρχουν ήδη σε αυτή τη συσκευή.';

  @override
  String get exportAction => 'Εξαγωγή';

  @override
  String exportFailed(String message) {
    return 'Η εξαγωγή απέτυχε: $message';
  }

  @override
  String get widgetAdd => 'Προσθήκη συναλλαγής';

  @override
  String get agree => 'Συμφωνώ';

  @override
  String get send => 'Αποστολή';

  @override
  String get skip => 'Παράλειψη';

  @override
  String get viewPlans => 'Προβολή προγραμμάτων';

  @override
  String get aiUnavailable =>
      'Αυτή η λειτουργία δεν είναι διαθέσιμη. Έλεγξε τη σύνδεσή σου και δοκίμασε αργότερα.';

  @override
  String get aiNeedsPremium =>
      'Η σάρωση αποδείξεων και ο βοηθός AI χρειάζονται το πρόγραμμα Premium.';

  @override
  String get aiConsentTitle => 'Αποστολή δεδομένων σε υπηρεσία AI';

  @override
  String get aiConsentBody =>
      'Για αυτή τη λειτουργία, η εφαρμογή στέλνει τις φωτογραφίες αποδείξεων που σαρώνεις, τις ερωτήσεις σου και τα σχετικά στοιχεία από τις καταχωρίσεις σου (ποσά, κατηγορίες, σημειώσεις, ονόματα πορτοφολιών, ονόματα ατόμων στα οποία χρωστάς ή δανείζεις) στην υπηρεσία AI Claude της Anthropic στις ΗΠΑ.\n\nΟ διακομιστής της εφαρμογής δεν αποθηκεύει τη συνομιλία. Η Anthropic μπορεί να διατηρήσει τα δεδομένα έως 30 ημέρες.\n\nΜπορείς να το απενεργοποιήσεις όποτε θέλεις στις Ρυθμίσεις.';

  @override
  String get aiConsentSetting => 'Αποστολή δεδομένων στην AI';

  @override
  String get aiConsentOn => 'Επιτρέπεται';

  @override
  String get aiConsentOff => 'Δεν επιτρέπεται';

  @override
  String get aiConsentRevoke =>
      'Η σάρωση αποδείξεων και ο βοηθός σταματούν μέχρι να συμφωνήσεις ξανά.';

  @override
  String get turnOff => 'Απενεργοποίηση';

  @override
  String get scanReceipt => 'Σάρωση απόδειξης';

  @override
  String get readingReceipt => 'Ανάγνωση απόδειξης...';

  @override
  String get receiptNoAmount =>
      'Το ποσό της απόδειξης δεν διαβάζεται. Συμπλήρωσέ το εσύ.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Η απόδειξη είναι σε $currency, αλλά δεν έχεις πορτοφόλι σε $currency. Το αρχικό ποσό είναι στη σημείωση· συμπλήρωσε το ποσό μετά τη μετατροπή.';
  }

  @override
  String get assistant => 'Βοηθός AI';

  @override
  String get assistantIntro =>
      'Ρώτησε για τα έξοδά σου με απλά λόγια. Ο βοηθός μόνο διαβάζει τις καταχωρίσεις σου· δεν προσθέτει ούτε αλλάζει τίποτα.';

  @override
  String get assistantSampleTop => 'Πού ξόδεψα τα περισσότερα αυτόν τον μήνα;';

  @override
  String get assistantSampleCompare =>
      'Πού ξοδεύω περισσότερα από τον προηγούμενο μήνα;';

  @override
  String get assistantSampleBudget => 'Ποιοι προϋπολογισμοί εξαντλούνται;';

  @override
  String get assistantHint => 'Γράψε μια ερώτηση';

  @override
  String get assistantThinking => 'Έλεγχος καταχωρίσεων...';

  @override
  String get assistantDisclaimer =>
      'Η AI μπορεί να κάνει λάθος. Έλεγξε ξανά τα σημαντικά ποσά.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Απομένουν $count ερωτήσεις',
      one: 'Απομένει $count ερώτηση',
    );
    return '$_temp0 για σήμερα.';
  }

  @override
  String get bankInbox => 'Τραπεζικές συναλλαγές';

  @override
  String bankItemsWaiting(int count) {
    return 'Τραπεζικές συναλλαγές για έλεγχο: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Δεν υπάρχει κάτι για έλεγχο. Όταν η τράπεζά σου αναφέρει εισροή ή εκροή, εμφανίζεται εδώ για επιβεβαίωση.';

  @override
  String get bankRecord => 'Καταχώριση';

  @override
  String get bankMaybeRecorded =>
      'Υπάρχει ήδη το ίδιο ποσό στις καταχωρίσεις σου αυτή την ημέρα.';

  @override
  String get bankNeedsVndWallet =>
      'Χρειάζεσαι πορτοφόλι σε VND που δεν έχει συνδεθεί ακόμη.';

  @override
  String get bankReadTitle => 'Ανάγνωση τραπεζικών ειδοποιήσεων';

  @override
  String get bankReadSubtitle => 'Επεξεργασία σε αυτή τη συσκευή';

  @override
  String get bankReadDisclosure =>
      'Η εφαρμογή θα διαβάζει ειδοποιήσεις από τραπεζικές εφαρμογές και ηλεκτρονικά πορτοφόλια για να βρίσκει εισροές και εκροές, ακόμη κι όταν είναι κλειστή.\n\nΟι ειδοποιήσεις μένουν σε αυτή τη συσκευή και δεν στέλνονται ποτέ στον διακομιστή. Η εφαρμογή δεν κρατά ειδοποιήσεις με κωδικούς OTP και αγνοεί άλλες εφαρμογές.\n\nΣτην επόμενη οθόνη, ενεργοποίησε αυτή την εφαρμογή στη λίστα του Android.';

  @override
  String get bankReadOffTitle => 'Διακοπή ανάγνωσης ειδοποιήσεων';

  @override
  String get bankReadOffBody =>
      'Τα στοιχεία από ειδοποιήσεις που δεν έχεις καταχωρίσει θα διαγραφούν. Οι καταχωρισμένες συναλλαγές μένουν.';

  @override
  String get bankLinks => 'Συνδέσεις τραπεζών';

  @override
  String get bankLinksSubtitle => 'Λήψη συναλλαγών μέσω SePay';

  @override
  String get bankLinkIntro =>
      'Το SePay είναι υπηρεσία που παρακολουθεί τις αλλαγές υπολοίπου. Ανοίγεις λογαριασμό και συνδέεις την τράπεζά σου εκεί. Αυτή η εφαρμογή δεν ζητά ούτε βλέπει ποτέ τον κωδικό της τράπεζάς σου.';

  @override
  String get bankLinkAdd => 'Σύνδεση πορτοφολιού';

  @override
  String get bankLinkPickWallet => 'Πορτοφόλι για τον τραπεζικό λογαριασμό';

  @override
  String get bankLinkWaiting => 'Δεν έχουν ληφθεί συναλλαγές';

  @override
  String bankLinkLast(String date) {
    return 'Τελευταία λήψη: $date';
  }

  @override
  String get bankLinkNewKey => 'Νέο κλειδί';

  @override
  String get bankLinkNewKeyConfirm =>
      'Το παλιό κλειδί παύει να λειτουργεί. Επικόλλησε το νέο κλειδί στο SePay για να συνεχίσεις να λαμβάνεις συναλλαγές.';

  @override
  String get bankLinkRemove => 'Αποσύνδεση';

  @override
  String get bankLinkRemoveConfirm =>
      'Όσα δεν έχεις καταχωρίσει για αυτό το πορτοφόλι θα αφαιρεθούν. Οι καταχωρισμένες συναλλαγές μένουν.';

  @override
  String get bankLinkStep1 =>
      'Δημιούργησε λογαριασμό στο sepay.vn και πρόσθεσε τον τραπεζικό σου λογαριασμό.';

  @override
  String get bankLinkStep2 =>
      'Άνοιξε τα WebHooks, πρόσθεσε ένα webhook και επίλεξε και εισροές και εκροές.';

  @override
  String get bankLinkStep3 =>
      'Επικόλλησε την παρακάτω διεύθυνση ως URL κλήσης.';

  @override
  String get bankLinkStep4 =>
      'Επίλεξε έλεγχο ταυτότητας API Key και επικόλλησε το παρακάτω κλειδί.';

  @override
  String get bankLinkUrl => 'Διεύθυνση webhook';

  @override
  String get bankLinkKey => 'Κλειδί';

  @override
  String get bankLinkKeyOnce =>
      'Το κλειδί εμφανίζεται μόνο μία φορά. Όποιος το έχει μπορεί να στείλει ψεύτικα στοιχεία στη λίστα ελέγχου σου, οπότε κράτησέ το μυστικό.';

  @override
  String get bankNeedsWallet =>
      'Χρειάζεσαι πορτοφόλι σε VND για να το καταχωρίσεις.';

  @override
  String get errorUnexpected => 'Κάτι πήγε στραβά. Δοκίμασε ξανά.';

  @override
  String get errorTimeout =>
      'Ο διακομιστής άργησε να απαντήσει. Έλεγξε τη σύνδεσή σου και δοκίμασε ξανά.';

  @override
  String get errorOffline =>
      'Δεν υπάρχει επικοινωνία με τον διακομιστή. Έλεγξε τη σύνδεσή σου και δοκίμασε ξανά.';

  @override
  String get errorCancelled => 'Το αίτημα ακυρώθηκε.';

  @override
  String get errorInsecure => 'Η σύνδεση με τον διακομιστή δεν είναι ασφαλής.';

  @override
  String get errorDeviceLimit =>
      'Έφτασες το όριο συσκευών του προγράμματός σου.';

  @override
  String get errorBadRequest => 'Κάποια στοιχεία δεν είναι έγκυρα.';

  @override
  String get errorSessionExpired => 'Η συνεδρία σου έληξε. Συνδέσου ξανά.';

  @override
  String get errorForbidden => 'Δεν έχεις δικαίωμα να το κάνεις αυτό.';

  @override
  String get errorNotFound => 'Δεν βρέθηκε τίποτα.';

  @override
  String get errorConflict => 'Υπάρχει ήδη.';

  @override
  String get errorServer =>
      'Ο διακομιστής αντιμετωπίζει πρόβλημα. Δοκίμασε αργότερα.';

  @override
  String get typeDebt => 'Δάνειο';

  @override
  String get typeTransferOut => 'Εξερχόμενη μεταφορά';

  @override
  String get typeTransferIn => 'Εισερχόμενη μεταφορά';

  @override
  String get transferInTitle => 'Λήψη μεταφοράς';

  @override
  String transferTo(String wallet) {
    return 'Προς $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Από $wallet';
  }

  @override
  String get periodFuture => 'Προσεχώς';

  @override
  String get periodThisQuarter => 'Αυτό το τρίμηνο';

  @override
  String get periodLastQuarter => 'Προηγούμενο τρίμηνο';

  @override
  String get periodLastYear => 'Προηγούμενο έτος';

  @override
  String get modeDay => 'Ανά ημέρα';

  @override
  String get modeWeek => 'Ανά εβδομάδα';

  @override
  String get modeMonth => 'Ανά μήνα';

  @override
  String get modeQuarter => 'Ανά τρίμηνο';

  @override
  String get modeYear => 'Ανά έτος';

  @override
  String get modeCustom => 'Προσαρμοσμένο διάστημα';

  @override
  String get periodAll => 'Όλο το διάστημα';

  @override
  String get freqDaily => 'Κάθε ημέρα';

  @override
  String get freqWeekly => 'Κάθε εβδομάδα';

  @override
  String get freqBiweekly => 'Κάθε δύο εβδομάδες';

  @override
  String get freqMonthly => 'Μηνιαία';

  @override
  String get freqQuarterly => 'Κάθε τρίμηνο';

  @override
  String get freqYearly => 'Κάθε έτος';

  @override
  String get reminderTypeGoal => 'Στόχος';

  @override
  String get unknownDevice => 'Συσκευή χωρίς όνομα';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'πριν από $count ημέρες',
      one: 'πριν από $count ημέρα',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'πριν από $count μήνες',
      one: 'πριν από $count μήνα',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Τραπεζικός λογαριασμός';

  @override
  String get walletTypeSavingsLabel => 'Αποταμίευση';

  @override
  String get allWalletsScope => 'Όλα τα πορτοφόλια';

  @override
  String get transactionsLoadFailed =>
      'Δεν ήταν δυνατή η φόρτωση των συναλλαγών';

  @override
  String get notificationChannel => 'Ειδοποιήσεις';

  @override
  String get notificationsTitle => 'Ειδοποιήσεις';

  @override
  String get noNotificationsYet => 'Δεν υπάρχουν ακόμη ειδοποιήσεις';

  @override
  String get notificationsExplanation =>
      'Εδώ θα εμφανίζονται υπενθυμίσεις, λογαριασμοί πληρωμής, προϋπολογισμοί και αλλαγές στα κοινά πορτοφόλια.';

  @override
  String get couldNotLoadNotifications =>
      'Δεν ήταν δυνατή η φόρτωση των ειδοποιήσεων';

  @override
  String get unreadLabel => 'Μη αναγνωσμένη';

  @override
  String get csvType => 'Τύπος';

  @override
  String get csvCurrency => 'Νόμισμα';

  @override
  String get importBadDate => 'Δεν διαβάζεται η ημερομηνία';

  @override
  String get importBadAmount => 'Δεν διαβάζεται το ποσό';

  @override
  String get importZeroAmount => 'Το ποσό είναι 0';

  @override
  String get importAmountTooLarge => 'Το ποσό είναι πολύ μεγάλο';

  @override
  String get importEmptyFile => 'Το αρχείο είναι κενό.';

  @override
  String get importFileTooLarge =>
      'Το αρχείο είναι πολύ μεγάλο (έως 10 MB). Χώρισέ το σε μικρότερα αρχεία.';

  @override
  String get importNoData => 'Το αρχείο δεν έχει δεδομένα.';

  @override
  String get importBadEncoding =>
      'Δεν διαβάζεται το κείμενο αυτού του αρχείου. Αποθήκευσέ το ξανά ως .xlsx ή «CSV UTF-8».';

  @override
  String get importOldExcel =>
      'Παλιά αρχεία Excel (.xls) και αρχεία με κωδικό δεν διαβάζονται. Άνοιξέ το στο Excel και αποθήκευσέ το ως .xlsx ή .csv.';

  @override
  String get importBadExcel =>
      'Δεν διαβάζεται αυτό το αρχείο Excel. Άνοιξέ το στο Excel και αποθήκευσέ το ξανά.';

  @override
  String get importExcelTooLarge =>
      'Το αρχείο Excel είναι πολύ μεγάλο. Χώρισέ το σε μικρότερα αρχεία.';

  @override
  String get importExcelNoData => 'Το αρχείο Excel δεν έχει δεδομένα.';

  @override
  String importColumn(int number) {
    return 'Στήλη $number';
  }

  @override
  String get uncategorized => 'Χωρίς κατηγορία';

  @override
  String get importBalanceNote => 'Διόρθωση υπολοίπου για εισαγόμενο αρχείο';

  @override
  String importWrongCurrency(String from, String to) {
    return 'Ποσά σε $from δεν εισάγονται σε πορτοφόλι $to';
  }

  @override
  String get categoryInUse =>
      'Αυτή η κατηγορία χρησιμοποιείται, οπότε δεν διαγράφεται. Μπορείς να την αποκρύψεις.';

  @override
  String get categoryPendingSync =>
      'Κάποιες συναλλαγές αυτής της κατηγορίας δεν έχουν σταλεί ακόμη. Έλεγξε τη σύνδεσή σου και δοκίμασε ξανά.';

  @override
  String get googleNotConfigured =>
      'Η σύνδεση με Google δεν έχει ρυθμιστεί στο web.';

  @override
  String get googleNoToken =>
      'Η Google δεν επιβεβαίωσε την ταυτότητά σου. Δοκίμασε ξανά.';

  @override
  String get reminderNotFound => 'Η υπενθύμιση δεν βρέθηκε.';

  @override
  String get recurringNeedsWallet =>
      'Επίλεξε πορτοφόλι για την επαναλαμβανόμενη συναλλαγή.';

  @override
  String get recurringNotFound => 'Η επαναλαμβανόμενη συναλλαγή δεν βρέθηκε.';

  @override
  String get walletNotFound =>
      'Αυτό το πορτοφόλι δεν υπάρχει σε αυτή τη συσκευή.';

  @override
  String get budgetNotFound =>
      'Αυτός ο προϋπολογισμός δεν υπάρχει σε αυτή τη συσκευή.';

  @override
  String get perkWallets => 'Πορτοφόλια';

  @override
  String get perkDevices => 'Συσκευές';

  @override
  String get perkCategories => 'Δημιούργησε δικές σου κατηγορίες εξόδων';

  @override
  String get perkAi => 'Σάρωση αποδείξεων και βοηθός AI';

  @override
  String get upgradeToPremium => 'Αναβάθμιση σε Premium';

  @override
  String get premiumPlan => 'Πρόγραμμα Premium';

  @override
  String get purchaseFailed =>
      'Η αγορά δεν ολοκληρώθηκε. Αν δεν χρεώθηκες, δοκίμασε ξανά.';

  @override
  String get purchasePending =>
      'Το Google Play περιμένει την πληρωμή σου. Το πρόγραμμα θα ενεργοποιηθεί μόλις ολοκληρωθεί.';

  @override
  String get purchaseNotConfirmed =>
      'Δεν υπάρχει σύνδεση με τον διακομιστή. Αν έχεις ήδη πληρώσει, το πρόγραμμα θα ενεργοποιηθεί όταν συνδεθείς ξανά.';

  @override
  String get noPurchaseToRestore =>
      'Δεν βρέθηκε αγορασμένο πρόγραμμα για αυτόν τον λογαριασμό Google.';

  @override
  String get subscribePlan => 'Εγγραφή';

  @override
  String pricePerMonth(String price) {
    return '$price τον μήνα';
  }

  @override
  String pricePerYear(String price) {
    return '$price τον χρόνο';
  }

  @override
  String get planAutoRenews =>
      'Το πρόγραμμα ανανεώνεται αυτόματα μέσω του Google Play μέχρι να το ακυρώσεις. Μπορείς να το ακυρώσεις όποτε θέλεις στο Google Play.';

  @override
  String get restorePurchase => 'Επαναφορά αγοράς';

  @override
  String get manageInGooglePlay => 'Διαχείριση προγράμματος στο Google Play';

  @override
  String get changePlan => 'Αλλαγή πακέτου';

  @override
  String get changePlanNote =>
      'Το Google Play χρεώνει αμέσως το νέο πακέτο και προσθέτει σε αυτό τον χρόνο που απομένει στο τρέχον. Το τρέχον πακέτο δεν θα ανανεωθεί ξανά.';

  @override
  String get planOnOtherGoogleAccount =>
      'Το τρέχον πακέτο σας δεν βρίσκεται σε αυτόν τον λογαριασμό Google. Μεταβείτε στον λογαριασμό Google με τον οποίο το αγοράσατε και δοκιμάστε ξανά.';

  @override
  String get deleteAccountKeepsPlan =>
      'Η διαγραφή του λογαριασμού δεν ακυρώνει το πρόγραμμά σου στο Google Play. Ακύρωσέ το πρώτα εκεί για να μη χρεωθείς ξανά.';
}
