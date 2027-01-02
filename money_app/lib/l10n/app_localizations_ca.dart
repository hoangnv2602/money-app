// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Hola de nou';

  @override
  String get loginCreateAccount => 'Crea un compte nou';

  @override
  String get loginSubtitleLogin =>
      'Inicia la sessió per gestionar les teves finances';

  @override
  String get loginSubtitleRegister => 'Registra\'t per començar';

  @override
  String get fullName => 'Nom complet';

  @override
  String get pleaseEnterFullName => 'Introdueix el teu nom complet';

  @override
  String get email => 'Correu electrònic';

  @override
  String get pleaseEnterEmail => 'Introdueix el teu correu electrònic';

  @override
  String get pleaseEnterValidEmail => 'Introdueix un correu electrònic vàlid';

  @override
  String get password => 'Contrasenya';

  @override
  String get pleaseEnterPassword => 'Introdueix la contrasenya';

  @override
  String get passwordTooShort =>
      'La contrasenya ha de tenir com a mínim 6 caràcters';

  @override
  String get login => 'Inicia la sessió';

  @override
  String get createAccount => 'Crea un compte';

  @override
  String get or => 'O bé';

  @override
  String get continueWithGoogle => 'Continua amb Google';

  @override
  String get noAccountYetRegister => 'No tens cap compte? Registra\'t';

  @override
  String get alreadyHaveAccountLogin => 'Ja tens un compte? Inicia la sessió';

  @override
  String get language => 'Idioma';

  @override
  String get chooseLanguage => 'Tria l\'idioma';

  @override
  String get chooseWallet => 'Tria una cartera';

  @override
  String get noWalletsYetCreateOne =>
      'Encara no hi ha cap cartera. Crea\'n una primer!';

  @override
  String get note => 'Nota';

  @override
  String get enterNote => 'Escriu una nota';

  @override
  String get chooseCategory => 'Tria una categoria';

  @override
  String get tabExpense => 'Despesa';

  @override
  String get tabIncome => 'Ingrés';

  @override
  String get tabDebt => 'Deute';

  @override
  String get otherGroup => 'Altres';

  @override
  String get noCategoriesForThisType =>
      'Encara no hi ha categories d\'aquest tipus';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Cap categoria coincideix amb \"$keyword\"';
  }

  @override
  String get search => 'Cerca';

  @override
  String get account => 'Compte';

  @override
  String get reload => 'Torna a carregar';

  @override
  String get manageAccount => 'Gestiona el compte';

  @override
  String get savingsGoals => 'Objectius d\'estalvi';

  @override
  String get reminders => 'Recordatoris';

  @override
  String get loggedInDevices => 'Dispositius connectats';

  @override
  String get changePassword => 'Canvia la contrasenya';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Clar';

  @override
  String get support => 'Ajuda';

  @override
  String get aboutUs => 'Quant a';

  @override
  String get logout => 'Tanca la sessió';

  @override
  String appVersion(String version) {
    return 'Versió $version';
  }

  @override
  String get defaultUserName => 'Usuari';

  @override
  String get freeAccountUpgrade => 'Compte gratuït';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · fins al $until';
  }

  @override
  String get myWallets => 'Les meves carteres';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carteres',
      one: '$count cartera',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informació del compte';

  @override
  String fullNameValue(String name) {
    return 'Nom complet: $name';
  }

  @override
  String emailValue(String email) {
    return 'Correu electrònic: $email';
  }

  @override
  String get close => 'Tanca';

  @override
  String get currentPassword => 'Contrasenya actual';

  @override
  String get newPasswordMinLength => 'Contrasenya nova (mínim 6 caràcters)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Després del canvi, pots triar tancar la sessió als altres dispositius connectats.';

  @override
  String get logoutAllDevicesTitle =>
      'Vols tancar la sessió als altres dispositius?';

  @override
  String get logoutAllDevicesQuestion =>
      'Vols tancar la sessió a tots els altres dispositius connectats ara mateix?';

  @override
  String get keepAllDevicesLoggedIn => 'No, deixa-les obertes';

  @override
  String get logoutAllDevicesConfirm => 'Tanca-les totes';

  @override
  String get cancel => 'Cancel·la';

  @override
  String get change => 'Canvia';

  @override
  String get logoutConfirmMessage =>
      'Vols tancar la sessió en aquest dispositiu?';

  @override
  String get registerTitle => 'Registra\'t';

  @override
  String get confirmPassword => 'Confirma la contrasenya';

  @override
  String get pleaseConfirmPassword => 'Confirma la teva contrasenya';

  @override
  String get passwordsDoNotMatch => 'Les contrasenyes no coincideixen';

  @override
  String get navOverview => 'Resum';

  @override
  String get navTransactions => 'Transaccions';

  @override
  String get navBudget => 'Pressupost';

  @override
  String get navTransactionSingular => 'Transacció';

  @override
  String get transfer => 'Transferència';

  @override
  String get recurringShort => 'Recurrents';

  @override
  String get addNew => 'Afegeix';

  @override
  String get couldNotLoadOverview =>
      'No s\'han pogut carregar les dades del resum';

  @override
  String get retry => 'Torna-ho a provar';

  @override
  String get totalBalance => 'Saldo total';

  @override
  String totalBalanceExcluding(int count) {
    return 'Saldo total (carteres ocultes no incloses: $count)';
  }

  @override
  String get totalBalanceHelpText =>
      'És el saldo total de totes les teves carteres.';

  @override
  String viewAllCount(int count) {
    return 'Mostra-ho tot ($count)';
  }

  @override
  String get noWalletsYet => 'Encara no hi ha carteres';

  @override
  String get notEnoughDataThisMonth =>
      'No hi ha prou dades per analitzar aquest mes';

  @override
  String get totalExpense => 'Despesa total';

  @override
  String totalSpentValue(String amount) {
    return 'Total gastat: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Mes $month/$year';
  }

  @override
  String get average => 'Mitjana';

  @override
  String perDayValue(String amount) {
    return '$amount/dia';
  }

  @override
  String get viewDetails => 'Mostra els detalls';

  @override
  String get noPreviousMonthToCompare =>
      'no hi ha cap mes anterior per comparar';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% respecte al mes passat';
  }

  @override
  String get spendingInsight => 'Anàlisi d\'aquest mes';

  @override
  String get previousPeriod => 'Període anterior';

  @override
  String get nextPeriod => 'Període següent';

  @override
  String get choosePeriod => 'Tria el període';

  @override
  String get spendingInsightHelpText =>
      'La categoria en què més gastes aquest mes, la despesa mitjana diària i la comparació amb el mes passat.';

  @override
  String get reportThisMonth => 'Informe d\'aquest mes';

  @override
  String reportForMonth(int month, int year) {
    return 'Informe de $month/$year';
  }

  @override
  String get viewReport => 'Mostra l\'informe';

  @override
  String get totalSpentLabel => 'Total gastat';

  @override
  String get totalIncome => 'Ingressos totals';

  @override
  String get reportPageTitle => 'Informe';

  @override
  String get netIncomeLabel => 'Ingressos nets';

  @override
  String get viewDetailsAction => 'Mostra els detalls';

  @override
  String get netIncomeDetailTitle => 'Detalls dels ingressos nets';

  @override
  String get expenseDetailTitle => 'Detalls de les despeses';

  @override
  String get incomeDetailTitle => 'Detalls dels ingressos';

  @override
  String reportExcludedNote(int count) {
    return 'El saldo no inclou les carteres excloses del total ($count). Els ingressos i les despeses sí que inclouen totes les carteres.';
  }

  @override
  String get incomeShortLabel => 'Ingrés';

  @override
  String get expenseShortLabel => 'Despesa';

  @override
  String get reportByGroupLabel => 'Informe per grup';

  @override
  String get viewGroupReportAction => 'Mostra l\'informe per grup';

  @override
  String get debtLabel => 'Deute';

  @override
  String get lendLabel => 'Préstecs';

  @override
  String get otherShortLabel => 'Altres';

  @override
  String get chooseWalletScopeTitle => 'Tria l\'abast';

  @override
  String get reportHelpMessage =>
      'Les xifres surten de les transaccions registrades en aquest dispositiu, per al període i les carteres seleccionats a dalt. Els diners rebuts en préstec compten com a ingrés, i les devolucions i els préstecs concedits com a despesa, perquè tots dos canvien el saldo real de la cartera.';

  @override
  String get noDataForPeriod => 'No hi ha transaccions en aquest període';

  @override
  String get chooseGroupLabel => 'Tria un grup';

  @override
  String get chooseGroupToViewReport => 'Tria un grup per veure\'n l\'informe';

  @override
  String get dailyAverageLabel => 'Mitjana diària';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Compara amb la mitjana de 3 mesos';

  @override
  String get showAction => 'Mostra';

  @override
  String get hideAction => 'Amaga';

  @override
  String get detailsTabLabel => 'Detalls';

  @override
  String get trendTabLabel => 'Tendència';

  @override
  String get transactionListLink => 'Llista de transaccions';

  @override
  String get overspent => 'Gastat de més';

  @override
  String get remainingThisMonth => 'Restant aquest mes';

  @override
  String get noIncomeRecordedThisMonth => 'Cap ingrés registrat aquest mes';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Has gastat el $percent% dels ingressos';
  }

  @override
  String get quickActions => 'Accions ràpides';

  @override
  String get goals => 'Objectius';

  @override
  String get proPlan => 'Pla Pro';

  @override
  String get recentTransactions => 'Transaccions recents';

  @override
  String get viewAll => 'Mostra-ho tot';

  @override
  String get noTransactionsYet => 'Encara no hi ha transaccions';

  @override
  String get topSpending => 'Despeses principals';

  @override
  String get noExpensesThisMonth => 'Cap despesa registrada aquest mes';

  @override
  String get countedTowardTotal => 'Incloses al total';

  @override
  String get notCountedTowardTotal => 'No incloses al total';

  @override
  String get done => 'Fet';

  @override
  String get edit => 'Edita';

  @override
  String get grandTotal => 'Total general';

  @override
  String get grandTotalHelpText =>
      'El saldo total de les carteres incloses al total, sense les que has marcat com a excloses. Les carteres en moneda estrangera es mostren a part perquè l\'app no converteix els tipus de canvi.';

  @override
  String get addWallet => 'Afegeix una cartera';

  @override
  String get linkService => 'Enllaça un servei';

  @override
  String deleteWalletTitle(String name) {
    return 'Vols suprimir \"$name\"?';
  }

  @override
  String get deleteWalletMessage =>
      'Totes les transaccions d\'aquesta cartera se suprimiran amb ella i no es podran recuperar. Les transferències ja enviades a altres carteres s\'hi queden.';

  @override
  String get delete => 'Suprimeix';

  @override
  String get addWalletTitle => 'Afegeix una cartera';

  @override
  String get chooseWalletType => 'Tria el tipus de cartera';

  @override
  String get walletTypeCash => 'Efectiu';

  @override
  String get walletTypeCashSubtitle => 'Diners en mà';

  @override
  String get walletTypeBank => 'Banc';

  @override
  String get walletTypeBankSubtitle => 'Compte bancari, targeta de dèbit';

  @override
  String get walletTypeEWallet => 'Moneder electrònic';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Cartera d\'estalvi';

  @override
  String get walletTypeSavingsSubtitle => 'Diners estalviats';

  @override
  String get later => 'Més tard';

  @override
  String get currencyLabel => 'Moneda';

  @override
  String get currencyListLoadError =>
      'No s\'ha pogut carregar la llista de monedes. Comprova la connexió i torna-ho a provar.';

  @override
  String get linkedBank => 'Banc enllaçat';

  @override
  String get notLinked => 'No enllaçat';

  @override
  String get noNoteYet => 'Encara no hi ha cap nota';

  @override
  String get excludeFromTotal => 'Exclou del total';

  @override
  String get excludeFromTotalHelpText =>
      'Exclou aquesta cartera del saldo total que es mostra a la pantalla d\'inici';

  @override
  String get action => 'Acció';

  @override
  String get transferToAnotherWallet => 'Transfereix a una altra cartera';

  @override
  String get deleteWallet => 'Suprimeix la cartera';

  @override
  String get currencyVnd => 'Dong vietnamita';

  @override
  String get currencyUsd => 'Dòlar dels EUA';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'No s\'han pogut carregar els objectius';

  @override
  String get addGoal => 'Afegeix un objectiu';

  @override
  String get noGoalsYet => 'Encara no hi ha objectius';

  @override
  String get goalExplanation =>
      'Un objectiu és una cartera d\'estalvi amb un import fixat: quan hi poses diners, l\'objectiu avança automàticament, sense fer res més.';

  @override
  String get createGoal => 'Crea un objectiu';

  @override
  String get goalReached => 'Objectiu assolit 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'falten $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '$days dia',
    );
    return '$_temp0 de retard';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Queden $days dies',
      one: 'Queda $days dia',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'calen $amount/mes';
  }

  @override
  String get goalStatusCompleted => 'Completat';

  @override
  String get goalStatusOverdue => 'Endarrerit';

  @override
  String get goalStatusInProgress => 'En curs';

  @override
  String get editWallet => 'Edita la cartera';

  @override
  String addWalletTypeTitle(String type) {
    return 'Afegeix $type';
  }

  @override
  String get walletName => 'Nom de la cartera';

  @override
  String get walletNameHint => 'p. ex. Efectiu';

  @override
  String get currentAmount => 'Import actual';

  @override
  String get initialBalance => 'Saldo inicial';

  @override
  String get chooseBank => 'Tria un banc';

  @override
  String get goalTarget => 'Objectiu';

  @override
  String get endDate => 'Data de finalització';

  @override
  String get noDeadlineSet => 'Sense data límit';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Exclou aquesta cartera del saldo total';

  @override
  String get save => 'Desa';

  @override
  String get keypadDone => 'FET';

  @override
  String get needAtLeastTwoWallets =>
      'Necessites com a mínim 2 carteres per transferir diners.\nPrimer crea una altra cartera.';

  @override
  String get fromWallet => 'De la cartera';

  @override
  String get transferFromWalletTitle => 'Transfereix des de la cartera';

  @override
  String get toWallet => 'A la cartera';

  @override
  String get transferToWalletTitle => 'Transfereix a la cartera';

  @override
  String get transferAmount => 'Import a transferir';

  @override
  String get receivedAmount => 'Import rebut';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Les dues carteres tenen monedes diferents ($from → $to), així que has d\'introduir l\'import rebut realment.';
  }

  @override
  String get transferDate => 'Data de la transferència';

  @override
  String get afterTransfer => 'Després de la transferència';

  @override
  String get balanceAdjustmentTitle => 'Ajusta el saldo';

  @override
  String get currentBalanceLabel => 'Saldo actual';

  @override
  String get actualBalanceLabel => 'Saldo real';

  @override
  String get chooseWalletToAdjustTitle => 'Tria una cartera per ajustar';

  @override
  String get balanceAlreadyMatchesMessage =>
      'El saldo ja coincideix, no cal cap ajust.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'El saldo augmentarà en $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'El saldo disminuirà en $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo ajustat';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'No s\'ha pogut ajustar el saldo: $message';
  }

  @override
  String get duplicate => 'Duplica';

  @override
  String get deleteTransactionAction => 'Suprimeix la transacció';

  @override
  String get deleteTransferConfirmMessage =>
      'Vols suprimir aquesta transferència? Se suprimiran les dues parts a les dues carteres.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Vols suprimir \"$title\"? El saldo de la cartera es tornarà a calcular.';
  }

  @override
  String get editTransaction => 'Edita la transacció';

  @override
  String get addTransaction => 'Afegeix una transacció';

  @override
  String get chooseAccount => 'Tria un compte';

  @override
  String get amount => 'Import';

  @override
  String get category => 'Categoria';

  @override
  String get allWallets => 'Totes les carteres';

  @override
  String get selectedWalletFallback => 'Cartera seleccionada';

  @override
  String get searchTransactionsTooltip => 'Cerca transaccions';

  @override
  String get searchByNameNoteCategoryHint => 'Cerca per nom, nota o categoria';

  @override
  String get closeSearchTooltip => 'Tanca la cerca';

  @override
  String get optionsTooltip => 'Opcions';

  @override
  String get fromDate => 'Des de la data';

  @override
  String get toDate => 'Fins a la data';

  @override
  String get moneyIn => 'Entrades';

  @override
  String get moneyOut => 'Sortides';

  @override
  String get walletTransferRow => 'Transferència entre carteres';

  @override
  String get transferMovedInsideTooltip =>
      'Diners moguts entre les teves carteres.\nNo és ni ingrés ni despesa, per això no compta a les dues files de dalt.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Diners transferits des d\'una altra cartera teva.\nNo és ni ingrés ni despesa, per això no compta a les dues files de dalt.';

  @override
  String get balanceAdjustmentRow => 'Ajust de saldo';

  @override
  String get balanceAdjustmentTooltip =>
      'El saldo de la cartera s\'ha corregit perquè coincideixi amb la realitat.\nNo és ni ingrés ni despesa, per això no compta a les dues files de dalt.';

  @override
  String get viewByGroupMenuItem => 'Mostra per grup';

  @override
  String get bulkDeleteMenuItem => 'Suprimeix diverses transaccions';

  @override
  String get adjustBalanceMenuItem => 'Ajusta el saldo';

  @override
  String get syncWalletMenuItem => 'Sincronitza la cartera';

  @override
  String get syncWalletSuccessLog => 'Sincronitzat';

  @override
  String syncWalletFailedLog(String message) {
    return 'No s\'ha pogut sincronitzar: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Seleccionades: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Cancel·la la selecció';

  @override
  String get deleteSelectedAction => 'Suprimeix';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaccions',
      one: '$count transacció',
    );
    return 'Vols suprimir $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Els saldos de les carteres es tornaran a calcular. Si selecciones una transferència, també se suprimirà la part corresponent de l\'altra cartera.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'No s\'han pogut suprimir $failed/$total transaccions: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S\'han suprimit $count transaccions',
      one: 'S\'ha suprimit $count transacció',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Selecciona\'n diverses';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Cap transacció carregada coincideix amb \"$keyword\"';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Transaccions carregades que coincideixen amb \"$keyword\": $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Només es compten les transaccions en $currency. Les carteres en $walletNames no se sumen aquí.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Saldo de $name';
  }

  @override
  String get balanceLabel => 'Saldo';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carteres ocultes',
      one: '$count cartera oculta',
    );
    return 'Saldo (inclou $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'No s\'han pogut carregar les transaccions';

  @override
  String noTransactionsInPeriod(String period) {
    return 'No hi ha transaccions a \"$period\"';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Cap transacció coincideix amb \"$keyword\"';
  }

  @override
  String transferToWalletName(String name) {
    return 'A $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'De $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'S\'han mostrat totes les transaccions ($count)';
  }

  @override
  String get noWalletsShort => 'Encara no hi ha carteres';

  @override
  String get allWalletsSubtitle =>
      'Combina les transaccions de totes les teves carteres';

  @override
  String get budgetTitle => 'Pressupost';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes següent';

  @override
  String monthSlashYear(int month, int year) {
    return 'Mes $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'No s\'han pogut carregar els pressupostos';

  @override
  String get noBudgetsYet => 'Encara no hi ha pressupostos';

  @override
  String get createBudgetToTrackSpending =>
      'Crea un pressupost per controlar les despeses';

  @override
  String get createBudget => 'Crea un pressupost';

  @override
  String get spentLabel => 'Gastat';

  @override
  String get overLimit => 'Excedit';

  @override
  String get remaining => 'Restant';

  @override
  String get deleteBudgetTitle => 'Suprimeix el pressupost';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Vols suprimir el límit \"$name\"?';
  }

  @override
  String get overallTotal => 'Total general';

  @override
  String get editBudget => 'Edita el pressupost';

  @override
  String get addBudget => 'Afegeix un pressupost';

  @override
  String get lockedFieldsNote =>
      'La categoria i el període no es poden canviar després de la creació. Per canviar-los, suprimeix aquest pressupost i crea\'n un de nou.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Ja hi ha un pressupost general per al període $range. Edita\'l en lloc de crear-ne un de nou.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Un pressupost de la categoria $category ja coincideix amb el període $range.';
  }

  @override
  String get budgetCalculationTitle => 'Com es calcula el pressupost';

  @override
  String get budgetCalculationExplanation =>
      'L\'import gastat només compta les despeses dins del període exacte i de carteres amb la mateixa moneda. Les transaccions anotades per al període següent encara no compten. Cada categoria només pot tenir un pressupost per període, i els períodes no es poden encavalcar.';

  @override
  String get periodTypeLabel => 'Tipus de període';

  @override
  String get choosePeriodType => 'Tria el tipus de període';

  @override
  String get periodTypeDay => 'Dia';

  @override
  String get periodTypeWeek => 'Setmana';

  @override
  String get periodTypeMonth => 'Mes';

  @override
  String get periodTypeQuarter => 'Trimestre';

  @override
  String get periodTypeYear => 'Any';

  @override
  String get periodTypeAll => 'Tot';

  @override
  String get periodTypeCustom => 'Personalitzat';

  @override
  String get timeRangeSheetTitle => 'Interval de temps';

  @override
  String get periodAppliedLabel => 'Període aplicat';

  @override
  String get customStartDateLabel => 'Des de';

  @override
  String get customEndDateLabel => 'Fins a';

  @override
  String get repeatBudgetLabel => 'Repeteix';

  @override
  String get repeatBudgetHelpText =>
      'Quan acabi aquest període, el següent es crearà automàticament amb la mateixa durada i el mateix límit.';

  @override
  String get editRecurringTransactionTitle => 'Edita la transacció recurrent';

  @override
  String get recurringTransactionTitle => 'Transacció recurrent';

  @override
  String get descriptionLabel => 'Descripció';

  @override
  String get walletLabel => 'Cartera';

  @override
  String get loadingEllipsis => 'S\'està carregant...';

  @override
  String get repeatLabel => 'Repeteix';

  @override
  String get startFrom => 'Comença el';

  @override
  String get endLabel => 'Acaba';

  @override
  String get noLimit => 'Sense límit';

  @override
  String get dayOfMonthLabel => 'Dia del mes';

  @override
  String followStartDate(int day) {
    return 'El mateix que la data d\'inici ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Dia $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' el dia $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, registra automàticament $amount ($category) a la cartera $wallet.';
  }

  @override
  String get couldNotLoadList => 'No s\'ha pogut carregar la llista';

  @override
  String get addRule => 'Afegeix una regla';

  @override
  String get noRecurringTransactionsYet =>
      'Encara no hi ha transaccions recurrents';

  @override
  String get recurringTransactionExplanation =>
      'Crea regles per a conceptes que es repeteixen, com el lloguer, el sou o les subscripcions, i l\'app registrarà la transacció automàticament quan toqui.';

  @override
  String nextOccurrence(String date) {
    return 'Propera: $date';
  }

  @override
  String get paused => 'En pausa';

  @override
  String get holdToDelete => 'Mantén premut per suprimir';

  @override
  String get deleteRuleTitle => 'Suprimeix la regla';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Vols suprimir \"$description\"? Les transaccions ja generades es conserven.';
  }

  @override
  String get editReminder => 'Edita el recordatori';

  @override
  String get newReminder => 'Recordatori nou';

  @override
  String get whatToRemind => 'Què cal recordar';

  @override
  String get whatToRemindHint => 'P. ex. Pagar el lloguer';

  @override
  String get reminderTypeLabel => 'Tipus de recordatori';

  @override
  String get typeBill => 'Factura';

  @override
  String get typeCustom => 'Personalitzat';

  @override
  String get reminderDateLabel => 'Data del recordatori';

  @override
  String get reminderTimeLabel => 'Hora del recordatori';

  @override
  String get relatedBudgetLabel => 'Pressupost relacionat';

  @override
  String get relatedGoalLabel => 'Objectiu relacionat';

  @override
  String get notAttached => 'No vinculat';

  @override
  String get reminderHintText =>
      'El telèfon mostrarà una notificació a l\'hora del recordatori, fins i tot sense connexió.';

  @override
  String get noBudgetsToAttach => 'Encara no hi ha pressupostos per vincular.';

  @override
  String get noGoalsToAttach => 'Encara no hi ha objectius per vincular.';

  @override
  String get reminderHintWeb =>
      'La versió web no pot enviar notificacions: consulta Recordatoris per veure què venç. Fes servir l\'app del telèfon per rebre els avisos a temps.';

  @override
  String get remindersTitle => 'Recordatoris';

  @override
  String get couldNotLoadReminders =>
      'No s\'han pogut carregar els recordatoris';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Pendents';

  @override
  String get doneSection => 'Fet';

  @override
  String get addReminder => 'Afegeix un recordatori';

  @override
  String get noRemindersYet => 'Encara no hi ha recordatoris';

  @override
  String get reminderListExplanation =>
      'Controla el que venç, com el lloguer, els deutes o la revisió del pressupost, perquè no se t\'escapi res.';

  @override
  String get unmark => 'Desmarca';

  @override
  String get markDone => 'Marca com a fet';

  @override
  String get holdToDeleteMultiline => 'Mantén premut\nper suprimir';

  @override
  String dueNow(String time) {
    return 'Venç ara — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '$days dia',
    );
    return '$_temp0 de retard — $time';
  }

  @override
  String todayAt(String time) {
    return 'Avui $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Demà $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Queden $days dies',
      one: 'Queda $days dia',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Suprimeix el recordatori';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Vols suprimir \"$title\"?';
  }

  @override
  String get upgradePlanPageTitle => 'Millora el pla';

  @override
  String get upgradeAccountHeading => 'Millora el compte';

  @override
  String get inUse => 'En ús';

  @override
  String expiresOn(String date) {
    return 'Caduca el $date';
  }

  @override
  String get logoutDeviceTooltip => 'Tanca la sessió en aquest dispositiu';

  @override
  String get logoutDeviceTitle => 'Vols tancar la sessió en aquest dispositiu?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'Es tancarà la sessió a $deviceName i s\'hi haurà de tornar a iniciar.\n\nLes teves dades no es veuen afectades: les carteres, les transaccions i els pressupostos es conserven al servidor.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Dispositius en ús: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Has arribat al límit. Tanca la sessió en un dispositiu abans d\'afegir-ne un de nou.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max carteres',
      one: '$max cartera',
    );
    return 'El pla gratuït permet fins a $_temp0. Necessites Premium per crear-ne més.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Amb el pla gratuït no es poden crear categories de despesa. Pots continuar fent servir les integrades.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Amb el pla gratuït no es poden crear categories de despesa. Tria una categoria integrada per a: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'El nombre màxim de dispositius depèn del teu pla de subscripció.';

  @override
  String get deviceCalculationTitle => 'Com es compten els dispositius';

  @override
  String get deviceCalculationExplanation =>
      'Cada dispositiu compta una sola vegada, encara que hi iniciïs la sessió diverses vegades. En tancar la sessió, la plaça queda lliure de seguida. Si reinstal·les l\'app, compta com un dispositiu nou.';

  @override
  String get noDevicesRecordedYet => 'Encara no hi ha cap dispositiu registrat';

  @override
  String get pullToReloadHint =>
      'Llisca cap avall per tornar a carregar. Si continua buit, torna a iniciar la sessió.';

  @override
  String get currentDeviceBadge => 'Aquest dispositiu';

  @override
  String lastActive(String label) {
    return 'Actiu: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices dispositius',
      one: '$maxDevices dispositiu',
    );
    return 'Has arribat a $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Tria un dispositiu per tancar-hi la sessió i després s\'iniciarà en aquest.';

  @override
  String get phoneNumberLabel => 'Número de telèfon';

  @override
  String get phoneNumberHint => 'P. ex. 0912345678';

  @override
  String get dateOfBirthLabel => 'Data de naixement';

  @override
  String get notSetYet => 'Sense definir';

  @override
  String get addressLabel => 'Adreça';

  @override
  String get addressHint => 'P. ex. Carrer Major, 1, Barcelona';

  @override
  String get convertCurrencyTooltip => 'Converteix des d\'una altra moneda';

  @override
  String get convertCurrencyTitle => 'Conversió de moneda';

  @override
  String get convertFromLabel => 'Des de';

  @override
  String get convertAmountHint => 'Introdueix un import';

  @override
  String get applyAction => 'Aplica';

  @override
  String get checkRateAction => 'Consulta el canvi';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Convertit des de $amount amb un tipus de canvi de referència.';
  }

  @override
  String get convertHelperNote =>
      'Només és un suggeriment en introduir l\'import: no s\'aplica automàticament als saldos ni als totals.';

  @override
  String get insightWeekTitle => 'Aquesta setmana i la passada';

  @override
  String get insightMonthTitle => 'Aquest mes i el passat';

  @override
  String get thisWeekLabel => 'Aquesta setmana';

  @override
  String get lastWeekLabel => 'Setmana passada';

  @override
  String get thisMonthLabel => 'Aquest mes';

  @override
  String get noPreviousPeriodToCompare =>
      'Encara no hi ha dades del període anterior';

  @override
  String get insightHelpText =>
      'Compara les entrades i les sortides de diners de dos períodes consecutius. És només orientatiu: no afecta els saldos ni cap total desat.';

  @override
  String get settingsTitle => 'Configuració';

  @override
  String get displaySection => 'Visualització';

  @override
  String get systemSection => 'Sistema';

  @override
  String get databaseSection => 'Base de dades';

  @override
  String get firstDayOfWeekLabel => 'Primer dia de la setmana';

  @override
  String get weekdayMonday => 'Dilluns';

  @override
  String get weekdaySunday => 'Diumenge';

  @override
  String get moneyDisplayStyleLabel => 'Format dels imports';

  @override
  String get moneyAbbreviateLabel => 'Abreuja els imports grans';

  @override
  String get moneyShowCurrencyUnitLabel => 'Mostra la moneda';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Mostra sempre els decimals';

  @override
  String get moneyDecimalSeparatorSection => 'Separador decimal';

  @override
  String get moneyNegativeStyleSection =>
      'Format de números positius i negatius';

  @override
  String get moneyNegativeStyleDefault => 'Color per defecte';

  @override
  String get moneyNegativeStyleSign => 'Fes servir el signe +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Fes servir parèntesis ( )';

  @override
  String get dateFormatLabel => 'Format de data';

  @override
  String get overviewDisplayModeLabel => 'Mode de visualització del resum';

  @override
  String get chooseOverviewDisplayMode => 'Tria el mode de visualització';

  @override
  String get overviewModeMoneyInOut => 'Entrades/Sortides';

  @override
  String get overviewModeBalance => 'Saldo inicial/final';

  @override
  String get openingBalanceLabel => 'Saldo inicial';

  @override
  String get closingBalanceLabel => 'Saldo final';

  @override
  String get todayAllowance => 'Disponible per gastar avui';

  @override
  String get todayAllowanceOver => 'Pressupost d\'aquest mes superat';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'queden $days dies',
      one: 'queda $days dia',
    );
    return 'Segons els pressupostos mensuals, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Límits mensuals';

  @override
  String periodLimitTitle(String period) {
    return 'Límits: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Queden $days dies',
      one: 'Queda $days dia',
    );
    return '$_temp0, $amount al dia';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Queden $days dies',
      one: 'Queda $days dia',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Mensual';

  @override
  String get budgetGroupOther => 'Altres períodes';

  @override
  String budgetOverBy(String amount) {
    return 'Excedit en $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Queden $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Límit $amount';
  }

  @override
  String get budgetProjected => 'Previsió';

  @override
  String get noBudgetsForFilter =>
      'No hi ha pressupostos d\'aquest tipus de període';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Pressupost de $name: queden $left, $after després d\'això';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Pressupost de $name: queden $left, amb això l\'excedeixes en $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Pressupost de $name: ja excedit en $over';
  }

  @override
  String get filterAll => 'Tot';

  @override
  String get filterExpense => 'Despesa';

  @override
  String get filterIncome => 'Ingrés';

  @override
  String get filterDebt => 'Deute';

  @override
  String get filterTransfer => 'Transferència';

  @override
  String get noTransactionsOfType =>
      'No hi ha transaccions d\'aquest tipus en aquest període';

  @override
  String get moneyDifference => 'Diferència';

  @override
  String get otherCategory => 'Altres';

  @override
  String get accountGroupMoney => 'Els meus diners';

  @override
  String get accountGroupSecurity => 'Seguretat i configuració';

  @override
  String get freePlanShort => 'Gratuït';

  @override
  String get yesterdayShort => 'Ahir';

  @override
  String get todayShort => 'Avui';

  @override
  String get themeDark => 'Fosc';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get forgotPassword => 'Has oblidat la contrasenya?';

  @override
  String get forgotPasswordTitle => 'Contrasenya oblidada';

  @override
  String get forgotPasswordIntro =>
      'Introdueix el correu amb què et vas registrar. T\'enviarem un enllaç per definir una contrasenya nova.';

  @override
  String get sendResetLink => 'Envia l\'enllaç';

  @override
  String get backToLogin => 'Torna a l\'inici de sessió';

  @override
  String get resendResetLink => 'No l\'has rebut? Torna\'l a enviar';

  @override
  String get resetLinkSentTitle => 'Comprova la safata d\'entrada';

  @override
  String resetLinkSentMessage(String email) {
    return 'Si $email està registrat, d\'aquí a uns minuts arribarà un enllaç de restabliment. Comprova també el correu brossa.';
  }

  @override
  String get deleteAccount => 'Suprimeix el compte';

  @override
  String get deleteForever => 'Suprimeix per sempre';

  @override
  String get deleteAccountWarningTitle => 'Aquesta acció no es pot desfer';

  @override
  String get deleteAccountWarning =>
      'Totes les teves carteres, transaccions, pressupostos, objectius, recordatoris i el pla actual se suprimiran del servidor i d\'aquest dispositiu. Si en vols conservar una còpia, exporta abans un CSV.';

  @override
  String get deleteAccountPasswordHint =>
      'Introdueix la contrasenya per confirmar';

  @override
  String get deleteAccountGoogleHint =>
      'T\'has registrat amb Google i no tens contrasenya?';

  @override
  String get confirmWithGoogle => 'Confirma amb Google';

  @override
  String get deleteAccountConfirmTitle => 'Vols suprimir aquest compte?';

  @override
  String get deleteAccountConfirmMessage =>
      'Totes les dades s\'eliminen immediatament i no es poden recuperar.';

  @override
  String get newCategory => 'Categoria nova';

  @override
  String get parentCategoryLabel => 'Categoria principal';

  @override
  String get noParentCategory => 'Cap';

  @override
  String get futureTransactionHint =>
      'Programada: el saldo no canvia fins a aquesta data.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Inclou les despeses de les subcategories: $names';
  }

  @override
  String get addCategory => 'Afegeix una categoria';

  @override
  String get editCategory => 'Edita la categoria';

  @override
  String get categoryNameHint => 'Nom de la categoria';

  @override
  String get categoryGroupLabel => 'Grup';

  @override
  String get chooseCategoryGroup => 'Tria un grup';

  @override
  String get chooseIcon => 'Tria una icona';

  @override
  String get iconGroupFamily => 'Família';

  @override
  String get iconGroupMoney => 'Diners';

  @override
  String get iconLabel => 'Icona';

  @override
  String get myCategoriesSection => 'Teves';

  @override
  String get systemCategoriesSection => 'Integrades';

  @override
  String get noCustomCategories =>
      'No has creat cap categoria. Toca per afegir-ne una.';

  @override
  String get categoryHidden => 'Ocultes';

  @override
  String get hideCategory => 'Amaga';

  @override
  String get showCategory => 'Torna a mostrar';

  @override
  String deleteCategoryTitle(String name) {
    return 'Vols suprimir la categoria $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Les teves transaccions i pressupostos no es veuen afectats. Una categoria en ús només es pot amagar, no suprimir.';

  @override
  String get accountGroupInfo => 'Informació';

  @override
  String get contactUs => 'Contacta amb nosaltres';

  @override
  String get registerAgreement =>
      'En crear un compte, acceptes les [Condicions d\'ús] i la [Política de privadesa].';

  @override
  String get termsOfUse => 'Condicions d\'ús';

  @override
  String get privacyPolicy => 'Política de privadesa';

  @override
  String get openSourceLicenses => 'Llicències de codi obert';

  @override
  String get aboutDescription =>
      'Controla les teves despeses, carteres, pressupostos i objectius d\'estalvi.';

  @override
  String get faqCurrencyQ =>
      'Per què la meva cartera en USD no se suma al total?';

  @override
  String get faqCurrencyA =>
      'Cada moneda es compta per separat i mai no es converteix. Els canvis varien cada dia, així que un total combinat no seria un saldo real.';

  @override
  String get faqFutureQ => 'Les transaccions futures compten al pressupost?';

  @override
  String get faqFutureA =>
      'Encara no. Una transacció anotada per endavant només compta com a gastada quan n\'arriba la data.';

  @override
  String get faqAllowanceQ =>
      'Com es calcula el \"disponible per gastar avui\"?';

  @override
  String get faqAllowanceA =>
      'És el que queda del pressupost mensual dividit pels dies que falten, avui inclòs. La targeta s\'amaga si no tens cap pressupost mensual.';

  @override
  String get faqOfflineQ => 'Puc fer servir l\'app sense connexió?';

  @override
  String get faqOfflineA =>
      'Sí, per a carteres, transaccions i pressupostos: s\'envien quan tornes a tenir connexió. Les categories, els recordatoris i les transaccions recurrents necessiten connexió.';

  @override
  String get faqCategoryQ => 'Per què no puc suprimir una categoria?';

  @override
  String get faqCategoryA =>
      'Una categoria utilitzada en una transacció, un pressupost o una recurrència només es pot amagar. Ja no apareixerà a l\'hora de triar, però l\'historial es manté intacte.';

  @override
  String get faqDeviceQ => 'Perdré les dades si canvio de telèfon?';

  @override
  String get faqDeviceA =>
      'No. Inicia la sessió amb el mateix compte i es baixaran automàticament. Abans, obre l\'app amb connexió al telèfon antic perquè s\'enviï tot el que has anotat sense connexió.';

  @override
  String get comingSoon => 'Properament';

  @override
  String get plansComingSoonMessage =>
      'Aquests plans encara estan en preparació i no es poden comprar. Tot el que inclou la versió gratuïta continua funcionant com sempre.';

  @override
  String get transactionTypeLabel => 'Tipus de transacció';

  @override
  String get categoryTypeLabel => 'Tipus de categoria';

  @override
  String get clearFilter => 'Esborra el filtre';

  @override
  String get shareWallet => 'Comparteix la cartera';

  @override
  String get inviteByEmail => 'Convida per correu';

  @override
  String get shareWalletExplanation =>
      'Les persones que convides han d\'acceptar abans de veure la cartera. Poden veure\'n totes les transaccions i els noms de les categories que has creat. Només tu pots editar o suprimir la cartera i convidar altres persones.';

  @override
  String get shareWaiting => 'Pendent d\'acceptació';

  @override
  String get permissionView => 'Només visualització';

  @override
  String get permissionWrite => 'Pot afegir transaccions';

  @override
  String get permissionViewDescription =>
      'Pot veure el saldo i les transaccions, però no canviar res.';

  @override
  String get permissionWriteDescription =>
      'Pot afegir transaccions, i editar o suprimir les que ha afegit.';

  @override
  String get removeMember => 'Treu de la cartera';

  @override
  String get cancelInvitation => 'Cancel·la la invitació';

  @override
  String get shareEmptyTitle => 'Aquesta cartera encara no es comparteix';

  @override
  String get shareEmptyHint =>
      'Convida algú per correu per portar aquesta cartera plegats.';

  @override
  String get inviteEmailHint => 'Correu de la persona que vols convidar';

  @override
  String get inviteExplanation =>
      'Rebrà un correu i veurà la invitació a l\'app quan iniciï la sessió amb aquest mateix correu. Si no té compte, la veurà després de registrar-se amb aquest correu.';

  @override
  String get sendInvitation => 'Envia la invitació';

  @override
  String get walletInvitations => 'Invitacions a carteres';

  @override
  String get noInvitationsTitle => 'No hi ha invitacions';

  @override
  String get noInvitationsHint =>
      'Quan algú et convidi a compartir una cartera, apareixerà aquí.';

  @override
  String get declineInvitation => 'Rebutja';

  @override
  String get acceptInvitation => 'Accepta';

  @override
  String get sharedWithMe => 'Compartides amb tu';

  @override
  String get walletOwnerLabel => 'Propietari';

  @override
  String get yourPermissionLabel => 'El teu permís';

  @override
  String get leaveWallet => 'Surt d\'aquesta cartera';

  @override
  String get readOnlyTransactionNote =>
      'Aquesta transacció només la pots veure.';

  @override
  String changePermissionTo(String permission) {
    return 'Canvia a $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name ja no veurà aquesta cartera. Les transaccions que hi ha afegit es conserven.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'La invitació enviada a $email deixarà de funcionar.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Invitació de $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Pendents: $count';
  }

  @override
  String get walletEventsShared =>
      'Les persones que comparteixen una cartera també veuen els esdeveniments vinculats a aquella cartera.';

  @override
  String walletOfOwner(String name) {
    return 'Propietat de $name';
  }

  @override
  String recordedBy(String name) {
    return 'per $name';
  }

  @override
  String get recordedByMe => 'Afegida per tu';

  @override
  String get recorder => 'Afegida per';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Ja no veuràs $wallet. Les transaccions que has afegit es queden a la cartera de $owner.';
  }

  @override
  String get verifyEmail => 'Verifica el correu';

  @override
  String get emailNotVerified => 'No verificat';

  @override
  String get wrongEmailGoBack =>
      'Correu equivocat? Torna enrere i corregeix-lo';

  @override
  String get verifyEmailReason =>
      'Les invitacions a carteres s\'envien per correu, així que l\'app ha de saber que aquesta adreça és teva.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifica el correu per veure les invitacions';

  @override
  String verificationCodeSent(String email) {
    return 'Hem enviat un codi de 6 dígits a $email. És vàlid durant 15 minuts. Comprova també el correu brossa.';
  }

  @override
  String get resendCode => 'Torna a enviar el codi';

  @override
  String resendCodeIn(int seconds) {
    return 'Torna a enviar el codi d\'aquí a $seconds s';
  }

  @override
  String get confirmCode => 'Verifica';

  @override
  String get appLock => 'Bloqueig de l\'app';

  @override
  String get appLockWithPin => 'Bloqueja amb un PIN';

  @override
  String get appLockOn => 'Activat';

  @override
  String get appLockOff => 'Desactivat';

  @override
  String get appLockExplain =>
      'L\'app es bloqueja quan la tornes a obrir o quan en surts durant 30 segons o més. En tancar la sessió, el bloqueig es desactiva.';

  @override
  String get unlockWithBiometrics => 'Desbloqueja amb l\'empremta o la cara';

  @override
  String get biometricReason => 'Confirma que ets tu per obrir l\'app';

  @override
  String get changePin => 'Canvia el PIN';

  @override
  String get createPin => 'Crea un PIN';

  @override
  String get createPinHint => 'Tria uns dígits que només sàpigues tu';

  @override
  String get repeatPin => 'Repeteix el PIN';

  @override
  String get repeatPinHint => 'Torna a introduir els mateixos dígits';

  @override
  String get useFourDigitPin => 'Fes servir un PIN de 4 dígits';

  @override
  String get useSixDigitPin => 'Fes servir un PIN de 6 dígits';

  @override
  String get enterPin => 'Introdueix el PIN';

  @override
  String get enterCurrentPin => 'Introdueix el PIN actual';

  @override
  String get wrongPin => 'PIN incorrecte';

  @override
  String get pinMismatch => 'Els PIN no coincideixen. Torna a començar.';

  @override
  String get pinTooEasy =>
      'Aquest PIN és massa fàcil d\'endevinar. Tria\'n un altre.';

  @override
  String get pinErase => 'Esborra un dígit';

  @override
  String get forgotPin => 'He oblidat el PIN';

  @override
  String get forgotPinExplain =>
      'Es tancarà la sessió. Torna-la a iniciar per entrar i definir un PIN nou. Les dades d\'aquest dispositiu es conserven.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segons',
      one: '$seconds segon',
    );
    return 'Massa intents incorrectes. Torna-ho a provar d\'aquí a $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return 'Dígits introduïts: $count de $total';
  }

  @override
  String get debtBook => 'Llibre de deutes';

  @override
  String get addDebt => 'Afegeix un deute';

  @override
  String get debtOwedToMe => 'Em deuen';

  @override
  String get debtIOwe => 'Dec';

  @override
  String get debtSettled => 'Saldats';

  @override
  String get debtTheyOweMe => 'Encara em deu';

  @override
  String get debtIOweThem => 'Encara dec';

  @override
  String get debtCollect => 'Registra un cobrament';

  @override
  String get debtRepay => 'Registra una devolució';

  @override
  String get debtSetReminder => 'Crea un recordatori';

  @override
  String get debtPerson => 'Deutor/creditor';

  @override
  String get debtPersonHint => 'Introdueix un nom';

  @override
  String debtSamePerson(String name) {
    return 'Fes servir el nom que ja tens al llibre de deutes: $name';
  }

  @override
  String get debtRename => 'Canvia el nom o combina';

  @override
  String debtMergeWith(String target) {
    return 'Combina amb $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Vols canviar el nom de $source a $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Tots els préstecs i pagaments de $source passaran a tenir el nom nou.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Tots els préstecs i pagaments de $source passaran a $target. Combina\'ls només si són la mateixa persona, perquè no es pot desfer.';
  }

  @override
  String get debtDueDate => 'Data de venciment';

  @override
  String get debtNoDueDate => 'Sense venciment';

  @override
  String get debtClearDueDate => 'Esborra el venciment';

  @override
  String get debtDueToday => 'Venç avui';

  @override
  String get debtUnnamed => 'Sense nom';

  @override
  String get debtUnnamedHint =>
      'Afegeix un nom per incloure-ho al llibre de deutes';

  @override
  String get debtNotCountedYet => 'futura, encara no compta';

  @override
  String get debtPersonEmpty => 'Aquí no queda res.';

  @override
  String get debtBookEmpty =>
      'Encara no hi ha deutes. Registra diners prestats o rebuts en préstec amb un nom i l\'app controlarà què queda pendent.';

  @override
  String get debtBookExplain =>
      'Els saldos surten de les transaccions de deute que tenen un nom. Quan se\'n torni una part, registra un cobrament o una devolució amb el mateix nom. Registra els interessos com a ingrés o despesa a part.';

  @override
  String debtDueOn(String date) {
    return 'Venç $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies de retard',
      one: '$days dia de retard',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deutes sense nom',
      one: '$count deute sense nom',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Cobrar de $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Tornar a $name: $amount';
  }

  @override
  String get quickEntry => 'Entrada ràpida';

  @override
  String get quickEntryHint => 'p. ex. cafè 1,50';

  @override
  String get quickEntryExamples =>
      'Escriu una línia amb un import i l\'app tria la categoria:\n• dinar 12 ahir\n• benzina 40 dilluns\n• deixat 20 a Anna';

  @override
  String get quickEntryNoAmount => 'Encara no hi ha cap import';

  @override
  String get quickEntryEditMore => 'Edita més detalls';

  @override
  String get quickEntryDate => 'Data';

  @override
  String get importFile => 'Importa des de CSV/Excel';

  @override
  String get importIntro =>
      'Porta transaccions d\'una altra app o d\'un full de càlcul.';

  @override
  String get importHelp =>
      'Un fitxer .xlsx o .csv amb una columna de data i una d\'import. Si hi ha columnes de categoria, cartera i nota, també es fan servir.\n\nHo revises tot abans d\'importar i ho pots desfer just després.';

  @override
  String get importChooseFile => 'Tria un fitxer';

  @override
  String get importOtherFile => 'Tria un altre fitxer';

  @override
  String get importNeedWallet =>
      'Crea com a mínim una cartera abans d\'importar.';

  @override
  String get importColumns => 'Columnes del fitxer';

  @override
  String get importColumnsMissing =>
      'Indica a l\'app quines columnes contenen la data i l\'import.';

  @override
  String get importColumnNone => 'Cap';

  @override
  String get importFieldDate => 'Data';

  @override
  String get importFieldAmount => 'Import';

  @override
  String get importFieldMoneyIn => 'Entrades';

  @override
  String get importFieldMoneyOut => 'Sortides';

  @override
  String get importFieldType => 'Tipus (ingrés/despesa)';

  @override
  String get importFieldCategory => 'Categoria';

  @override
  String get importFieldWallet => 'Cartera';

  @override
  String get importFieldCurrency => 'Moneda';

  @override
  String get importFieldNote => 'Nota';

  @override
  String get importFieldPerson => 'Deutor/creditor';

  @override
  String get importFieldDueDate => 'Data de venciment';

  @override
  String get importWallets => 'Importa a la cartera';

  @override
  String get importWalletUnnamed => 'Totes les transaccions';

  @override
  String get importCategories => 'Categories que encara no són a l\'app';

  @override
  String get importCategoryUnnamed => 'Sense categoria indicada';

  @override
  String get importSimilarNames => 'Noms semblants';

  @override
  String get importSimilarNamesHelp =>
      'Activa-ho si són la mateixa persona, perquè el llibre de deutes no la separi en dues.';

  @override
  String importRecordAs(String name, String target) {
    return 'Registra $name com a $target';
  }

  @override
  String get importKeepBalance => 'Mantén els saldos de les carteres';

  @override
  String get importKeepBalanceHelp =>
      'Activa-ho si els saldos de les carteres ja són correctes: l\'app afegeix un ajust abans de la primera transacció. Desactiva-ho si la cartera és nova i buida.';

  @override
  String get importBalanceAfter => 'Saldo després d\'importar';

  @override
  String get importSample => 'Previsualització';

  @override
  String get importNothing => 'No hi ha transaccions noves per importar.';

  @override
  String get importTransfersNote =>
      'Les transferències es desen com a ajustos de saldo, no com a ingrés ni despesa.';

  @override
  String get importUndo => 'Desfés';

  @override
  String get importUndone =>
      'S\'ha desfet. Les categories acabades de crear es conserven.';

  @override
  String get importFinish => 'Fet';

  @override
  String get importNoGroup =>
      'Els grups de categories encara no s\'han carregat. Connecta\'t a internet i torna-ho a provar.';

  @override
  String importCategoryNew(String name) {
    return 'Crea \"$name\"';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaccions',
      one: '$count transacció',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No s\'han pogut importar $count files',
      one: 'No s\'ha pogut importar $count fila',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Fila $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S\'han omès $count transaccions que ja eren',
      one: 'S\'ha omès $count transacció que ja era',
    );
    return '$_temp0 als teus registres.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaccions',
      one: '$count transacció',
    );
    return 'Importa $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S\'han importat $count transaccions',
      one: 'S\'ha importat $count transacció',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaccions',
      one: '$count transacció',
    );
    return '$_temp0, del $from al $to';
  }

  @override
  String get events => 'Esdeveniments';

  @override
  String get eventAdd => 'Afegeix un esdeveniment';

  @override
  String get eventNew => 'Esdeveniment nou';

  @override
  String get eventEdit => 'Edita l\'esdeveniment';

  @override
  String get eventEmpty => 'Encara no hi ha esdeveniments';

  @override
  String get eventExplanation =>
      'Agrupa els ingressos i les despeses d\'una ocasió, com un viatge o un casament, per veure què ha costat.';

  @override
  String get eventRunning => 'En curs';

  @override
  String get eventFinished => 'Finalitzats';

  @override
  String get eventLoadFailed => 'No s\'han pogut carregar els esdeveniments';

  @override
  String get eventName => 'Nom de l\'esdeveniment';

  @override
  String get eventNameHint => 'Per exemple: Viatge a Da Nang';

  @override
  String get eventStart => 'Data d\'inici';

  @override
  String get eventEnd => 'Data de finalització';

  @override
  String get eventNoEnd => 'Sense definir';

  @override
  String get eventWallet => 'Cartera';

  @override
  String get eventAllWallets => 'Totes les meves carteres';

  @override
  String get eventEndBeforeStart =>
      'La data de finalització no pot ser anterior a la data d\'inici.';

  @override
  String eventFromDate(String date) {
    return 'De $date';
  }

  @override
  String get eventSpent => 'Gastat';

  @override
  String get eventReceived => 'Rebut';

  @override
  String get eventNothingYet => 'Sense transaccions';

  @override
  String get eventNoTransactions =>
      'Encara no hi ha transaccions. Tria aquest esdeveniment a Més detalls quan afegeixis una transacció, o activa el mode viatge perquè es triï automàticament.';

  @override
  String get eventNone => 'Cap esdeveniment';

  @override
  String get eventChoose => 'Tria un esdeveniment';

  @override
  String get eventDeleteTitle => 'Suprimeix l\'esdeveniment';

  @override
  String eventDeleteMessage(String name) {
    return 'Vols suprimir \"$name\"? Les transaccions es queden als teus registres.';
  }

  @override
  String get travelMode => 'Mode viatge';

  @override
  String get travelModeHelp =>
      'Les transaccions noves s\'afegeixen a aquest esdeveniment automàticament. Es desactiva quan l\'esdeveniment acaba.';

  @override
  String get travelModeOn => 'Activat';

  @override
  String get moreDetails => 'Més detalls';

  @override
  String get excludeFromReport => 'Exclou de l\'informe';

  @override
  String get excludeFromReportHelp =>
      'Continua canviant el saldo de la cartera, però no compta als ingressos, les despeses, els pressupostos ni els informes.';

  @override
  String get excludedIncomeRow => 'Ingressos exclosos de l\'informe';

  @override
  String get excludedExpenseRow => 'Despeses excloses de l\'informe';

  @override
  String get transferFee => 'Comissió de transferència';

  @override
  String get transferFeeAdd => 'Afegeix una comissió';

  @override
  String get transferFeeHelp =>
      'La comissió es registra com una despesa a part a la cartera d\'origen.';

  @override
  String get transferFeeCategory => 'Categoria de la comissió';

  @override
  String get transferFeeNote => 'Comissió de transferència';

  @override
  String suggestedCategory(String name) {
    return 'Suggeriment: $name';
  }

  @override
  String get walletTypeCredit => 'Targeta de crèdit';

  @override
  String get walletTypeCreditSubtitle =>
      'Controla el límit, el que deus i el venciment';

  @override
  String get creditLimit => 'Límit de crèdit';

  @override
  String get creditOwed => 'Import degut';

  @override
  String get creditOwedAtStart => 'Import degut inicial';

  @override
  String get creditOwedHelp =>
      'Introdueix el saldo de l\'últim extracte. Cada despesa amb la targeta augmenta el que deus; transferir diners a la targeta ho salda.';

  @override
  String get creditAvailable => 'Crèdit disponible';

  @override
  String get statementDay => 'Dia de l\'extracte';

  @override
  String get paymentDueDay => 'Dia de pagament';

  @override
  String dayOfEveryMonth(int day) {
    return 'El dia $day de cada mes';
  }

  @override
  String get dayOfMonthNote =>
      'En els mesos que no tenen aquest dia, es fa servir l\'últim dia del mes.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'd\'aquí a $days dies',
      one: 'demà',
      zero: 'avui',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'venç d\'aquí a $days dies',
      one: 'venç demà',
      zero: 'venç avui',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Deus $amount';
  }

  @override
  String get nextDueDate => 'Proper venciment';

  @override
  String get payCredit => 'Paga la targeta';

  @override
  String get archived => 'Arxivades';

  @override
  String get archiveWallet => 'Arxiva la cartera';

  @override
  String get unarchiveWallet => 'Torna a fer servir aquesta cartera';

  @override
  String archiveWalletTitle(String name) {
    return 'Vols arxivar la cartera $name?';
  }

  @override
  String get archiveWalletMessage =>
      'La cartera desapareix de les llistes de selecció i deixa de comptar al saldo total. Les transaccions anteriors es queden als registres i als informes.\n\nLes transaccions recurrents d\'aquesta cartera es desactiven. Si tornes a fer servir la cartera, les hauràs d\'activar tu.';

  @override
  String get archivedWalletNote =>
      'Aquesta cartera està arxivada i no s\'hi poden afegir transaccions.';

  @override
  String get walletEditHint =>
      'Arrossega la nansa de l\'esquerra per reordenar. Desactiva un interruptor per deixar la cartera fora del total.';

  @override
  String get walletCategories => 'Categories de la cartera';

  @override
  String get walletCategoriesAll => 'Fa servir totes les categories';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories desactivades',
      one: '$count categoria desactivada',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Les categories que desactivis ja no apareixeran quan afegeixis una transacció a aquesta cartera. Les transaccions anteriors i els informes no canvien.';

  @override
  String get turnAllOn => 'Activa-les totes';

  @override
  String get turnAllOff => 'Desactiva-les totes';

  @override
  String get categoryWallets => 'Carteres que la fan servir';

  @override
  String get categoryWalletsHelp =>
      'Si la desactives en una cartera, la categoria ja no apareixerà quan hi afegeixis una transacció. Les transaccions anteriors i els informes no canvien.';

  @override
  String get mergeCategory => 'Fusiona amb una altra';

  @override
  String get mergeAction => 'Fusiona';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Vols fusionar $source amb $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaccions passen',
      one: '$count transacció passa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategories passen',
      one: '$count subcategoria passa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pressupostos passen',
      one: '$count pressupost passa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S\'eliminen $count pressupostos',
      one: 'S\'elimina $count pressupost',
    );
    return '$_temp0 perquè $target ja en té un per a aquell període.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'La categoria $source se suprimeix. Aquesta acció no es pot desfer.';
  }

  @override
  String get noMergeTarget =>
      'No hi ha cap categoria del mateix tipus amb què fusionar-la.';

  @override
  String get sortCategories => 'Ordena';

  @override
  String get sortByName => 'Per nom';

  @override
  String get sortByFrequency => 'Més utilitzades';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transaccions',
      one: '$countString transacció',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo al final del dia';

  @override
  String get viewMode => 'Mostra com a';

  @override
  String get viewByTransaction => 'Per transacció';

  @override
  String get viewByCategory => 'Per categoria';

  @override
  String get viewCalendar => 'Calendari';

  @override
  String get calendarTitle => 'Calendari de transaccions';

  @override
  String get calendarDayEmpty => 'No hi ha transaccions aquest dia.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Les cel·les dels dies només mostren $currency. Toca un dia per veure\'n totes les transaccions.';
  }

  @override
  String get advancedSearch => 'Cerca avançada';

  @override
  String get searchResults => 'Resultats de la cerca';

  @override
  String get searchResetFilters => 'Restableix';

  @override
  String get allCategoriesOption => 'Totes les categories';

  @override
  String get amountFrom => 'Import mínim';

  @override
  String get amountTo => 'Import màxim';

  @override
  String get anyDate => 'Qualsevol';

  @override
  String get amountRangeInvalid =>
      'L\'import mínim no pot superar l\'import màxim.';

  @override
  String get searchNothingFound =>
      'No hi ha transaccions que coincideixin. Prova amb menys condicions.';

  @override
  String get searchTotalsNote =>
      'Les entrades i sortides no inclouen transferències, ajustos de saldo ni transaccions excloses dels informes.';

  @override
  String get duplicateTitle => 'Duplica la transacció';

  @override
  String get duplicateNotCopied => 'Les fotos i el venciment no es copien.';

  @override
  String get duplicateEditFirst => 'Edita abans de desar';

  @override
  String get duplicateDone => 'Transacció duplicada';

  @override
  String duplicateDoneOn(String date) {
    return 'La transacció nova té data del $date.';
  }

  @override
  String get viewAction => 'Mostra';

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Dia següent';

  @override
  String get photos => 'Fotos';

  @override
  String photosHelp(int max) {
    return 'Tiquets, factures... fins a $max fotos.';
  }

  @override
  String get addPhoto => 'Afegeix una foto';

  @override
  String get removePhoto => 'Treu la foto';

  @override
  String get takePhoto => 'Fes una foto';

  @override
  String get chooseFromLibrary => 'Tria de la galeria';

  @override
  String get photoOpenFailed =>
      'No s\'ha pogut obrir la càmera o la galeria. Comprova els permisos de l\'app a la configuració del dispositiu.';

  @override
  String photoUnsupported(int size) {
    return 'Aquesta foto no es pot fer servir. Tria un JPG, PNG o WebP de menys de $size MB.';
  }

  @override
  String get photoLoadFailed => 'Foto no carregada';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'El pressupost cobreix';

  @override
  String get budgetScopeTotalHelp => 'Totes les despeses del període';

  @override
  String get budgetScopeCategoriesHelp =>
      'Una o més categories amb un sol límit';

  @override
  String get remainingCategories => 'Categories restants';

  @override
  String get budgetScopeRemainingHelp =>
      'Despeses en categories sense pressupost propi per al mateix període';

  @override
  String doneWithCount(int count) {
    return 'Fet ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Inclòs a $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'El pressupost \"$name\" ja existeix per a $range. Edita\'l o tria altres categories o un altre període.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names i $count més';
  }

  @override
  String get finishedBudgets => 'Pressupostos finalitzats';

  @override
  String get noFinishedBudgets =>
      'Encara no hi ha pressupostos finalitzats. Els pressupostos apareixen aquí quan n\'acaba el període.';

  @override
  String get firstDayOfMonthLabel => 'Primer dia del mes';

  @override
  String get firstDayOfMonthHelp =>
      'Tria el dia de cobrament perquè \"aquest mes\" vagi des d\'aquell dia fins al dia abans del mes següent. S\'aplica al resum, les transaccions, els informes i els pressupostos nous d\'aquest dispositiu. Els pressupostos existents mantenen el seu període.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mitjana dels $count mesos anteriors',
      one: 'Mitjana del mes anterior',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Mes anterior';

  @override
  String get byMemberTitle => 'Per membre';

  @override
  String get byMemberMe => 'Tu';

  @override
  String get bills => 'Factures';

  @override
  String get billAdd => 'Afegeix una factura';

  @override
  String get billEdit => 'Edita la factura';

  @override
  String get billEmpty => 'Encara no hi ha factures';

  @override
  String get billExplanation =>
      'Llum, aigua, internet, matrícula... Rebràs un recordatori quan vencin i només es registraran quan toquis Paga.';

  @override
  String get billOverdue => 'Endarrerit';

  @override
  String get billDueSoon => 'Vencen en 7 dies';

  @override
  String get billLater => 'Properes';

  @override
  String get billFinished => 'Finalitzades';

  @override
  String get billPay => 'Paga';

  @override
  String get billSkip => 'Omet aquest període';

  @override
  String billSkipTitle(String date) {
    return 'Vols ometre el període $date?';
  }

  @override
  String get billSkipMessage =>
      'La factura passa al període següent i no es registra cap despesa.';

  @override
  String get billFinish => 'Finalitza la factura';

  @override
  String get billResume => 'Reprèn la factura';

  @override
  String get billDeleteTitle => 'Vols suprimir la factura?';

  @override
  String billDeleteMessage(String name) {
    return 'Vols suprimir \"$name\"? Els pagaments ja registrats es queden a les teves transaccions.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Venç $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '$days dia',
    );
    return '$_temp0 de retard';
  }

  @override
  String billLastPaid(String date) {
    return 'Últim període completat: $date';
  }

  @override
  String get billFirstDue => 'Primer venciment';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count factures',
      one: '$count factura',
    );
    return '$_temp0 per pagar';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, et recorda pagar $amount ($category) des de $wallet. Pots canviar l\'import cada vegada que paguis.';
  }

  @override
  String billActionFailed(String message) {
    return 'No ha funcionat: $message';
  }

  @override
  String get exportFile => 'Exporta a CSV/Excel';

  @override
  String get exportTitle => 'Exporta les transaccions';

  @override
  String get exportRange => 'Interval de temps';

  @override
  String get exportAllTime => 'Des de sempre';

  @override
  String get exportLastMonth => 'Mes passat';

  @override
  String get exportThisYear => 'Aquest any';

  @override
  String get exportCustomRange => 'Personalitzat';

  @override
  String get exportType => 'Tipus de transacció';

  @override
  String get exportAllTypes => 'Tot';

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
      other: 'S\'exportaran $count transaccions',
      one: 'S\'exportarà $count transacció',
    );
    return '$_temp0.';
  }

  @override
  String get exportNothing => 'Cap transacció coincideix amb aquesta selecció.';

  @override
  String get exportTypeNote =>
      'Les transferències i els ajustos de saldo només s\'inclouen amb \"Tot\".';

  @override
  String get exportOfflineNote =>
      'No tens connexió, així que el fitxer només té les dades que ja són en aquest dispositiu.';

  @override
  String get exportAction => 'Exporta';

  @override
  String exportFailed(String message) {
    return 'No s\'ha pogut exportar: $message';
  }

  @override
  String get widgetAdd => 'Afegeix una transacció';

  @override
  String get agree => 'Accepto';

  @override
  String get send => 'Envia';

  @override
  String get skip => 'Omet';

  @override
  String get viewPlans => 'Mostra els plans';

  @override
  String get aiUnavailable =>
      'Aquesta funció no està disponible. Comprova la connexió i torna-ho a provar més tard.';

  @override
  String get aiNeedsPremium =>
      'L\'escaneig de tiquets i l\'assistent d\'IA necessiten el pla Premium.';

  @override
  String get aiConsentTitle => 'Envia dades a un servei d\'IA';

  @override
  String get aiConsentBody =>
      'Per fer servir aquesta funció, l\'app envia les fotos dels tiquets que escaneges, les teves preguntes i les xifres relacionades dels teus registres (imports, categories, notes, noms de carteres, noms de persones a qui deus o prestes diners) al servei d\'IA Claude, gestionat per Anthropic als EUA.\n\nEl servidor de l\'app no desa la conversa. Anthropic pot conservar les dades fins a 30 dies.\n\nHo pots desactivar quan vulguis a Configuració.';

  @override
  String get aiConsentSetting => 'Envia dades a la IA';

  @override
  String get aiConsentOn => 'Permès';

  @override
  String get aiConsentOff => 'No permès';

  @override
  String get aiConsentRevoke =>
      'L\'escaneig de tiquets i l\'assistent deixen de funcionar fins que ho tornis a acceptar.';

  @override
  String get turnOff => 'Desactiva';

  @override
  String get scanReceipt => 'Escaneja un tiquet';

  @override
  String get readingReceipt => 'S\'està llegint el tiquet...';

  @override
  String get receiptNoAmount =>
      'L\'import del tiquet no es pot llegir. Introdueix-lo tu.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'El tiquet és en $currency, però no tens cap cartera en $currency. L\'import original és a la nota; introdueix l\'import convertit.';
  }

  @override
  String get assistant => 'Assistent d\'IA';

  @override
  String get assistantIntro =>
      'Pregunta sobre les teves despeses amb paraules senzilles. L\'assistent només llegeix els teus registres; mai no hi afegeix ni hi canvia res.';

  @override
  String get assistantSampleTop => 'En què he gastat més aquest mes?';

  @override
  String get assistantSampleCompare => 'On gasto més que el mes passat?';

  @override
  String get assistantSampleBudget => 'Quins pressupostos s\'estan acabant?';

  @override
  String get assistantHint => 'Escriu una pregunta';

  @override
  String get assistantThinking => 'S\'estan consultant els registres...';

  @override
  String get assistantDisclaimer =>
      'La IA es pot equivocar. Comprova les xifres importants.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queden $count preguntes',
      one: 'Queda $count pregunta',
    );
    return '$_temp0 per avui.';
  }

  @override
  String get bankInbox => 'Transaccions bancàries';

  @override
  String bankItemsWaiting(int count) {
    return 'Transaccions bancàries per revisar: $count';
  }

  @override
  String get bankInboxEmpty =>
      'No hi ha res per revisar. Quan el teu banc informi d\'una entrada o sortida de diners, apareixerà aquí perquè la confirmis.';

  @override
  String get bankRecord => 'Registra';

  @override
  String get bankMaybeRecorded =>
      'Als teus registres ja hi ha el mateix import aquest dia.';

  @override
  String get bankNeedsVndWallet =>
      'Necessites una cartera en VND que encara no estigui enllaçada.';

  @override
  String get bankReadTitle => 'Llegeix les notificacions bancàries';

  @override
  String get bankReadSubtitle => 'Es processa en aquest dispositiu';

  @override
  String get bankReadDisclosure =>
      'L\'app llegirà les notificacions de les apps de bancs i moneders electrònics per trobar entrades i sortides de diners, fins i tot quan l\'app està tancada.\n\nLes notificacions es queden en aquest dispositiu i mai no s\'envien al servidor. L\'app no desa les notificacions amb codis OTP i ignora les altres apps.\n\nA la pantalla següent, activa aquesta app a la llista d\'Android.';

  @override
  String get bankReadOffTitle => 'Deixa de llegir les notificacions';

  @override
  String get bankReadOffBody =>
      'Se suprimiran els elements de les notificacions que no has registrat. Les transaccions registrades es conserven.';

  @override
  String get bankLinks => 'Enllaços bancaris';

  @override
  String get bankLinksSubtitle => 'Rep transaccions amb SePay';

  @override
  String get bankLinkIntro =>
      'SePay és un servei que segueix els canvis de saldo. Hi obres un compte i hi connectes el teu banc. Aquesta app mai no et demana ni veu la contrasenya del banc.';

  @override
  String get bankLinkAdd => 'Enllaça una cartera';

  @override
  String get bankLinkPickWallet => 'Cartera per al compte bancari';

  @override
  String get bankLinkWaiting => 'Encara no s\'ha rebut cap transacció';

  @override
  String bankLinkLast(String date) {
    return 'Última recepció: $date';
  }

  @override
  String get bankLinkNewKey => 'Clau nova';

  @override
  String get bankLinkNewKeyConfirm =>
      'La clau antiga deixa de funcionar. Enganxa la clau nova a SePay per continuar rebent transaccions.';

  @override
  String get bankLinkRemove => 'Desenllaça';

  @override
  String get bankLinkRemoveConfirm =>
      'S\'eliminaran els elements d\'aquesta cartera que no has registrat. Les transaccions registrades es conserven.';

  @override
  String get bankLinkStep1 =>
      'Crea un compte a sepay.vn i afegeix-hi el teu compte bancari.';

  @override
  String get bankLinkStep2 =>
      'Obre WebHooks, afegeix un webhook i tria tant les entrades com les sortides de diners.';

  @override
  String get bankLinkStep3 => 'Enganxa l\'adreça de sota com a URL de crida.';

  @override
  String get bankLinkStep4 =>
      'Tria l\'autenticació amb API Key i enganxa la clau de sota.';

  @override
  String get bankLinkUrl => 'Adreça del webhook';

  @override
  String get bankLinkKey => 'Clau';

  @override
  String get bankLinkKeyOnce =>
      'La clau només es mostra una vegada. Qui la tingui pot enviar elements falsos a la teva llista de revisió, així que mantén-la en privat.';

  @override
  String get bankNeedsWallet =>
      'Necessites una cartera en VND per registrar-ho.';

  @override
  String get errorUnexpected =>
      'Alguna cosa ha anat malament. Torna-ho a provar.';

  @override
  String get errorTimeout =>
      'El servidor ha trigat massa a respondre. Comprova la connexió i torna-ho a provar.';

  @override
  String get errorOffline =>
      'No es pot accedir al servidor. Comprova la connexió i torna-ho a provar.';

  @override
  String get errorCancelled => 'La sol·licitud s\'ha cancel·lat.';

  @override
  String get errorInsecure => 'La connexió amb el servidor no és segura.';

  @override
  String get errorDeviceLimit =>
      'Has arribat al límit de dispositius del teu pla.';

  @override
  String get errorBadRequest => 'Part de la informació no és vàlida.';

  @override
  String get errorSessionExpired => 'La sessió ha caducat. Torna a iniciar-la.';

  @override
  String get errorForbidden => 'No tens permís per fer això.';

  @override
  String get errorNotFound => 'No s\'ha trobat res.';

  @override
  String get errorConflict => 'Això ja existeix.';

  @override
  String get errorServer =>
      'El servidor té un problema. Torna-ho a provar més tard.';

  @override
  String get typeDebt => 'Préstec';

  @override
  String get typeTransferOut => 'Transferència enviada';

  @override
  String get typeTransferIn => 'Transferència d\'entrada';

  @override
  String get transferInTitle => 'Transferència rebuda';

  @override
  String transferTo(String wallet) {
    return 'A $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'De $wallet';
  }

  @override
  String get periodFuture => 'Properes';

  @override
  String get periodThisQuarter => 'Aquest trimestre';

  @override
  String get periodLastQuarter => 'Trimestre passat';

  @override
  String get periodLastYear => 'Any passat';

  @override
  String get modeDay => 'Per dia';

  @override
  String get modeWeek => 'Per setmana';

  @override
  String get modeMonth => 'Per mes';

  @override
  String get modeQuarter => 'Per trimestre';

  @override
  String get modeYear => 'Per any';

  @override
  String get modeCustom => 'Interval personalitzat';

  @override
  String get periodAll => 'Des de sempre';

  @override
  String get freqDaily => 'Diari';

  @override
  String get freqWeekly => 'Setmanal';

  @override
  String get freqBiweekly => 'Cada dues setmanes';

  @override
  String get freqMonthly => 'Mensual';

  @override
  String get freqQuarterly => 'Trimestral';

  @override
  String get freqYearly => 'Anual';

  @override
  String get reminderTypeGoal => 'Objectiu';

  @override
  String get unknownDevice => 'Dispositiu sense nom';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fa $count dies',
      one: 'fa $count dia',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fa $count mesos',
      one: 'fa $count mes',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Compte bancari';

  @override
  String get walletTypeSavingsLabel => 'Estalvi';

  @override
  String get allWalletsScope => 'Totes les carteres';

  @override
  String get transactionsLoadFailed =>
      'No s\'han pogut carregar les transaccions';

  @override
  String get notificationChannel => 'Notificacions';

  @override
  String get notificationsTitle => 'Notificacions';

  @override
  String get noNotificationsYet => 'Encara no hi ha notificacions';

  @override
  String get notificationsExplanation =>
      'Aquí apareixeran els recordatoris, les factures, els pressupostos i els canvis a les carteres compartides.';

  @override
  String get couldNotLoadNotifications =>
      'No s\'han pogut carregar les notificacions';

  @override
  String get unreadLabel => 'No llegida';

  @override
  String get csvType => 'Tipus';

  @override
  String get csvCurrency => 'Moneda';

  @override
  String get importBadDate => 'No s\'ha pogut llegir la data';

  @override
  String get importBadAmount => 'No s\'ha pogut llegir l\'import';

  @override
  String get importZeroAmount => 'L\'import és 0';

  @override
  String get importAmountTooLarge => 'L\'import és massa gran';

  @override
  String get importEmptyFile => 'El fitxer és buit.';

  @override
  String get importFileTooLarge =>
      'El fitxer és massa gran (10 MB com a màxim). Divideix-lo en fitxers més petits.';

  @override
  String get importNoData => 'El fitxer no té dades.';

  @override
  String get importBadEncoding =>
      'No s\'ha pogut llegir el text d\'aquest fitxer. Torna\'l a desar com a .xlsx o «CSV UTF-8».';

  @override
  String get importOldExcel =>
      'Els fitxers d\'Excel antics (.xls) i els protegits amb contrasenya no es poden llegir. Obre\'l a Excel i desa\'l com a .xlsx o .csv.';

  @override
  String get importBadExcel =>
      'No s\'ha pogut llegir aquest fitxer d\'Excel. Obre\'l a Excel i torna\'l a desar.';

  @override
  String get importExcelTooLarge =>
      'El fitxer d\'Excel és massa gran. Divideix-lo en fitxers més petits.';

  @override
  String get importExcelNoData => 'El fitxer d\'Excel no té dades.';

  @override
  String importColumn(int number) {
    return 'Columna $number';
  }

  @override
  String get uncategorized => 'Sense categoria';

  @override
  String get importBalanceNote => 'Correcció de saldo per al fitxer importat';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from no es pot importar a una cartera en $to';
  }

  @override
  String get categoryInUse =>
      'Aquesta categoria està en ús i no es pot suprimir. En canvi, la pots amagar.';

  @override
  String get categoryPendingSync =>
      'Algunes transaccions d\'aquesta categoria encara no s\'han pujat. Comprova la connexió i torna-ho a provar.';

  @override
  String get googleNotConfigured =>
      'L\'inici de sessió amb Google no està configurat al web.';

  @override
  String get googleNoToken =>
      'Google no ha confirmat la teva identitat. Torna-ho a provar.';

  @override
  String get reminderNotFound => 'No s\'ha trobat el recordatori.';

  @override
  String get recurringNeedsWallet =>
      'Tria una cartera per a la transacció recurrent.';

  @override
  String get recurringNotFound => 'No s\'ha trobat la transacció recurrent.';

  @override
  String get walletNotFound => 'Aquesta cartera no és en aquest dispositiu.';

  @override
  String get budgetNotFound => 'Aquest pressupost no és en aquest dispositiu.';

  @override
  String get perkWallets => 'Carteres';

  @override
  String get perkDevices => 'Dispositius';

  @override
  String get perkCategories => 'Crea les teves categories de despesa';

  @override
  String get perkAi => 'Escaneig de tiquets i assistent d\'IA';

  @override
  String get upgradeToPremium => 'Passa a Premium';

  @override
  String get premiumPlan => 'Pla Premium';

  @override
  String get purchaseFailed =>
      'No s\'ha pogut completar la compra. Si no se t\'ha cobrat res, torna-ho a provar.';

  @override
  String get purchasePending =>
      'Google Play està esperant el pagament. El pla s\'activarà quan es completi.';

  @override
  String get purchaseNotConfirmed =>
      'No es pot connectar amb el servidor. Si ja has pagat, el pla s\'activarà quan tornis a tenir connexió.';

  @override
  String get noPurchaseToRestore =>
      'No s\'ha trobat cap pla comprat amb aquest compte de Google.';

  @override
  String get subscribePlan => 'Subscriu-t\'hi';

  @override
  String pricePerMonth(String price) {
    return '$price al mes';
  }

  @override
  String pricePerYear(String price) {
    return '$price a l\'any';
  }

  @override
  String get planAutoRenews =>
      'El pla es renova automàticament a través de Google Play fins que el cancel·lis. El pots cancel·lar quan vulguis a Google Play.';

  @override
  String get restorePurchase => 'Restaura la compra';

  @override
  String get manageInGooglePlay => 'Gestiona el pla a Google Play';

  @override
  String get changePlan => 'Canvia de pla';

  @override
  String get changePlanNote =>
      'Google Play cobra el pla nou de seguida i hi afegeix el temps que queda del pla actual. El pla actual deixa de renovar-se.';

  @override
  String get planOnOtherGoogleAccount =>
      'El pla actual no és en aquest compte de Google. Canvia al compte de Google amb què el vas comprar i torna-ho a provar.';

  @override
  String get deleteAccountKeepsPlan =>
      'Eliminar el compte no cancel·la el teu pla de Google Play. Cancel·la\'l primer allà perquè no se\'t torni a cobrar.';
}
