// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Ti diamo il bentornato';

  @override
  String get loginCreateAccount => 'Crea un nuovo account';

  @override
  String get loginSubtitleLogin => 'Accedi per gestire le tue finanze';

  @override
  String get loginSubtitleRegister => 'Registrati per iniziare';

  @override
  String get fullName => 'Nome e cognome';

  @override
  String get pleaseEnterFullName => 'Inserisci nome e cognome';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Inserisci la tua email';

  @override
  String get pleaseEnterValidEmail => 'Inserisci un\'email valida';

  @override
  String get password => 'Password';

  @override
  String get pleaseEnterPassword => 'Inserisci la password';

  @override
  String get passwordTooShort => 'La password deve avere almeno 6 caratteri';

  @override
  String get login => 'Accedi';

  @override
  String get createAccount => 'Crea account';

  @override
  String get or => 'Oppure';

  @override
  String get continueWithGoogle => 'Continua con Google';

  @override
  String get noAccountYetRegister => 'Non hai un account? Registrati';

  @override
  String get alreadyHaveAccountLogin => 'Hai già un account? Accedi';

  @override
  String get language => 'Lingua';

  @override
  String get chooseLanguage => 'Scegli la lingua';

  @override
  String get chooseWallet => 'Scegli portafoglio';

  @override
  String get noWalletsYetCreateOne =>
      'Ancora nessun portafoglio. Creane prima uno!';

  @override
  String get note => 'Nota';

  @override
  String get enterNote => 'Inserisci una nota';

  @override
  String get chooseCategory => 'Scegli categoria';

  @override
  String get tabExpense => 'Spese';

  @override
  String get tabIncome => 'Entrate';

  @override
  String get tabDebt => 'Debiti';

  @override
  String get otherGroup => 'Altro';

  @override
  String get noCategoriesForThisType =>
      'Ancora nessuna categoria per questo tipo';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Nessuna categoria corrisponde a “$keyword”';
  }

  @override
  String get search => 'Cerca';

  @override
  String get account => 'Account';

  @override
  String get reload => 'Ricarica';

  @override
  String get manageAccount => 'Gestisci account';

  @override
  String get savingsGoals => 'Obiettivi di risparmio';

  @override
  String get reminders => 'Promemoria';

  @override
  String get loggedInDevices => 'Dispositivi connessi';

  @override
  String get changePassword => 'Cambia password';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get support => 'Assistenza';

  @override
  String get aboutUs => 'Informazioni sull\'app';

  @override
  String get logout => 'Esci';

  @override
  String appVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get defaultUserName => 'Utente';

  @override
  String get freeAccountUpgrade => 'Account gratuito';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · fino al $until';
  }

  @override
  String get myWallets => 'I miei portafogli';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portafogli',
      one: '$count portafoglio',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Dati dell\'account';

  @override
  String fullNameValue(String name) {
    return 'Nome e cognome: $name';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get close => 'Chiudi';

  @override
  String get currentPassword => 'Password attuale';

  @override
  String get newPasswordMinLength => 'Nuova password (almeno 6 caratteri)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Dopo la modifica potrai scollegare gli altri dispositivi connessi.';

  @override
  String get logoutAllDevicesTitle => 'Scollegare gli altri dispositivi?';

  @override
  String get logoutAllDevicesQuestion =>
      'Vuoi scollegare tutti gli altri dispositivi attualmente connessi?';

  @override
  String get keepAllDevicesLoggedIn => 'No, mantienili';

  @override
  String get logoutAllDevicesConfirm => 'Scollega tutti';

  @override
  String get cancel => 'Annulla';

  @override
  String get change => 'Cambia';

  @override
  String get logoutConfirmMessage => 'Uscire da questo dispositivo?';

  @override
  String get registerTitle => 'Registrati';

  @override
  String get confirmPassword => 'Conferma password';

  @override
  String get pleaseConfirmPassword => 'Conferma la password';

  @override
  String get passwordsDoNotMatch => 'Le password non coincidono';

  @override
  String get navOverview => 'Panoramica';

  @override
  String get navTransactions => 'Transazioni';

  @override
  String get navBudget => 'Budget';

  @override
  String get navTransactionSingular => 'Transazione';

  @override
  String get transfer => 'Trasferimento';

  @override
  String get recurringShort => 'Ricorrenti';

  @override
  String get addNew => 'Aggiungi';

  @override
  String get couldNotLoadOverview => 'Impossibile caricare la panoramica';

  @override
  String get retry => 'Riprova';

  @override
  String get totalBalance => 'Saldo totale';

  @override
  String totalBalanceExcluding(int count) {
    return 'Saldo totale (esclusi $count portafogli nascosti)';
  }

  @override
  String get totalBalanceHelpText =>
      'È il saldo totale di tutti i tuoi portafogli.';

  @override
  String viewAllCount(int count) {
    return 'Vedi tutti ($count)';
  }

  @override
  String get noWalletsYet => 'Ancora nessun portafoglio';

  @override
  String get notEnoughDataThisMonth =>
      'Dati insufficienti per analizzare questo mese';

  @override
  String get totalExpense => 'Spese totali';

  @override
  String totalSpentValue(String amount) {
    return 'Totale speso: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Mese $month/$year';
  }

  @override
  String get average => 'Media';

  @override
  String perDayValue(String amount) {
    return '$amount/giorno';
  }

  @override
  String get viewDetails => 'Vedi dettagli';

  @override
  String get noPreviousMonthToCompare =>
      'nessun mese precedente da confrontare';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% rispetto al mese scorso';
  }

  @override
  String get spendingInsight => 'Il mese in sintesi';

  @override
  String get previousPeriod => 'Periodo precedente';

  @override
  String get nextPeriod => 'Periodo successivo';

  @override
  String get choosePeriod => 'Scegli periodo';

  @override
  String get spendingInsightHelpText =>
      'La categoria in cui spendi di più questo mese, la spesa media giornaliera e il confronto con il mese scorso.';

  @override
  String get reportThisMonth => 'Report di questo mese';

  @override
  String reportForMonth(int month, int year) {
    return 'Report di $month/$year';
  }

  @override
  String get viewReport => 'Vedi report';

  @override
  String get totalSpentLabel => 'Totale speso';

  @override
  String get totalIncome => 'Entrate totali';

  @override
  String get reportPageTitle => 'Report';

  @override
  String get netIncomeLabel => 'Entrate nette';

  @override
  String get viewDetailsAction => 'Vedi dettagli';

  @override
  String get netIncomeDetailTitle => 'Dettagli entrate nette';

  @override
  String get expenseDetailTitle => 'Dettagli spese';

  @override
  String get incomeDetailTitle => 'Dettagli entrate';

  @override
  String reportExcludedNote(int count) {
    return 'Il saldo non comprende $count portafogli esclusi dal totale. Entrate e spese riguardano comunque tutti i portafogli.';
  }

  @override
  String get incomeShortLabel => 'Entrate';

  @override
  String get expenseShortLabel => 'Spese';

  @override
  String get reportByGroupLabel => 'Report per gruppo';

  @override
  String get viewGroupReportAction => 'Vedi report per gruppo';

  @override
  String get debtLabel => 'Debiti';

  @override
  String get lendLabel => 'Prestiti';

  @override
  String get otherShortLabel => 'Altro';

  @override
  String get chooseWalletScopeTitle => 'Scegli ambito';

  @override
  String get reportHelpMessage =>
      'I dati provengono dalle transazioni registrate su questo dispositivo, per il periodo e i portafogli scelti sopra. Il denaro preso in prestito conta come entrata, i rimborsi e i prestiti concessi contano come spesa, perché entrambi modificano il saldo reale del portafoglio.';

  @override
  String get noDataForPeriod =>
      'Nessuna transazione registrata in questo periodo';

  @override
  String get chooseGroupLabel => 'Scegli gruppo';

  @override
  String get chooseGroupToViewReport =>
      'Scegli un gruppo per vederne il report';

  @override
  String get dailyAverageLabel => 'Media giornaliera';

  @override
  String get compareToThreeMonthsAvgLabel => 'Confronta con la media di 3 mesi';

  @override
  String get showAction => 'Mostra';

  @override
  String get hideAction => 'Nascondi';

  @override
  String get detailsTabLabel => 'Dettagli';

  @override
  String get trendTabLabel => 'Andamento';

  @override
  String get transactionListLink => 'Elenco transazioni';

  @override
  String get overspent => 'Hai speso troppo';

  @override
  String get remainingThisMonth => 'Rimasto questo mese';

  @override
  String get noIncomeRecordedThisMonth =>
      'Nessuna entrata registrata questo mese';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Speso il $percent% delle entrate';
  }

  @override
  String get quickActions => 'Azioni rapide';

  @override
  String get goals => 'Obiettivi';

  @override
  String get proPlan => 'Piano Pro';

  @override
  String get recentTransactions => 'Transazioni recenti';

  @override
  String get viewAll => 'Vedi tutte';

  @override
  String get noTransactionsYet => 'Ancora nessuna transazione';

  @override
  String get topSpending => 'Spese principali';

  @override
  String get noExpensesThisMonth => 'Nessuna spesa registrata questo mese';

  @override
  String get countedTowardTotal => 'Incluso nel totale';

  @override
  String get notCountedTowardTotal => 'Escluso dal totale';

  @override
  String get done => 'Fatto';

  @override
  String get edit => 'Modifica';

  @override
  String get grandTotal => 'Totale complessivo';

  @override
  String get grandTotalHelpText =>
      'Il saldo totale dei portafogli inclusi nel totale, senza quelli che hai escluso. I portafogli in altre valute sono mostrati a parte, perché l\'app non converte i cambi.';

  @override
  String get addWallet => 'Aggiungi portafoglio';

  @override
  String get linkService => 'Collega un servizio';

  @override
  String deleteWalletTitle(String name) {
    return 'Eliminare “$name”?';
  }

  @override
  String get deleteWalletMessage =>
      'Tutte le transazioni di questo portafoglio verranno eliminate e non potranno essere ripristinate. I trasferimenti già inviati ad altri portafogli restano lì.';

  @override
  String get delete => 'Elimina';

  @override
  String get addWalletTitle => 'Aggiungi portafoglio';

  @override
  String get chooseWalletType => 'Scegli il tipo di portafoglio';

  @override
  String get walletTypeCash => 'Contanti';

  @override
  String get walletTypeCashSubtitle => 'Denaro contante';

  @override
  String get walletTypeBank => 'Banca';

  @override
  String get walletTypeBankSubtitle => 'Conto bancario, carta bancomat';

  @override
  String get walletTypeEWallet => 'Portafoglio elettronico';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Portafoglio risparmi';

  @override
  String get walletTypeSavingsSubtitle => 'Denaro risparmiato';

  @override
  String get later => 'Più tardi';

  @override
  String get currencyLabel => 'Valuta';

  @override
  String get currencyListLoadError =>
      'Impossibile caricare l\'elenco delle valute. Controlla la connessione e riprova.';

  @override
  String get linkedBank => 'Banca collegata';

  @override
  String get notLinked => 'Non collegato';

  @override
  String get noNoteYet => 'Ancora nessuna nota';

  @override
  String get excludeFromTotal => 'Escludi dal totale';

  @override
  String get excludeFromTotalHelpText =>
      'Escludi questo portafoglio dal saldo totale mostrato nella schermata iniziale';

  @override
  String get action => 'Azione';

  @override
  String get transferToAnotherWallet => 'Trasferisci a un altro portafoglio';

  @override
  String get deleteWallet => 'Elimina portafoglio';

  @override
  String get currencyVnd => 'Dong vietnamita';

  @override
  String get currencyUsd => 'Dollaro USA';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Impossibile caricare gli obiettivi';

  @override
  String get addGoal => 'Aggiungi obiettivo';

  @override
  String get noGoalsYet => 'Ancora nessun obiettivo';

  @override
  String get goalExplanation =>
      'Un obiettivo è un portafoglio risparmi con un importo da raggiungere: quando ci metti denaro, l\'obiettivo avanza da solo, senza fare altro.';

  @override
  String get createGoal => 'Crea obiettivo';

  @override
  String get goalReached => 'Obiettivo raggiunto 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'mancano $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'in ritardo di $_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni rimasti',
      one: '$days giorno rimasto',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'servono $amount/mese';
  }

  @override
  String get goalStatusCompleted => 'Completato';

  @override
  String get goalStatusOverdue => 'In ritardo';

  @override
  String get goalStatusInProgress => 'In corso';

  @override
  String get editWallet => 'Modifica portafoglio';

  @override
  String addWalletTypeTitle(String type) {
    return 'Aggiungi $type';
  }

  @override
  String get walletName => 'Nome del portafoglio';

  @override
  String get walletNameHint => 'es. Contanti';

  @override
  String get currentAmount => 'Importo attuale';

  @override
  String get initialBalance => 'Saldo iniziale';

  @override
  String get chooseBank => 'Scegli una banca';

  @override
  String get goalTarget => 'Obiettivo';

  @override
  String get endDate => 'Data di fine';

  @override
  String get noDeadlineSet => 'Nessuna scadenza impostata';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Escludi questo portafoglio dal saldo totale';

  @override
  String get save => 'Salva';

  @override
  String get keypadDone => 'FATTO';

  @override
  String get needAtLeastTwoWallets =>
      'Servono almeno 2 portafogli per trasferire denaro.\nCrea prima un altro portafoglio.';

  @override
  String get fromWallet => 'Dal portafoglio';

  @override
  String get transferFromWalletTitle => 'Trasferisci dal portafoglio';

  @override
  String get toWallet => 'Al portafoglio';

  @override
  String get transferToWalletTitle => 'Trasferisci al portafoglio';

  @override
  String get transferAmount => 'Importo da trasferire';

  @override
  String get receivedAmount => 'Importo ricevuto';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'I due portafogli usano valute diverse ($from → $to), quindi devi inserire l\'importo effettivamente ricevuto.';
  }

  @override
  String get transferDate => 'Data del trasferimento';

  @override
  String get afterTransfer => 'Dopo il trasferimento';

  @override
  String get balanceAdjustmentTitle => 'Rettifica saldo';

  @override
  String get currentBalanceLabel => 'Saldo attuale';

  @override
  String get actualBalanceLabel => 'Saldo effettivo';

  @override
  String get chooseWalletToAdjustTitle =>
      'Scegli un portafoglio da rettificare';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Il saldo corrisponde già, nessuna rettifica necessaria.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Il saldo aumenterà di $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Il saldo diminuirà di $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo rettificato';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Impossibile rettificare il saldo: $message';
  }

  @override
  String get duplicate => 'Duplica';

  @override
  String get deleteTransactionAction => 'Elimina transazione';

  @override
  String get deleteTransferConfirmMessage =>
      'Eliminare questo trasferimento? Verranno eliminati entrambi i lati nei due portafogli.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Eliminare “$title”? Il saldo del portafoglio verrà ricalcolato.';
  }

  @override
  String get editTransaction => 'Modifica transazione';

  @override
  String get addTransaction => 'Aggiungi transazione';

  @override
  String get chooseAccount => 'Scegli conto';

  @override
  String get amount => 'Importo';

  @override
  String get category => 'Categoria';

  @override
  String get allWallets => 'Tutti i portafogli';

  @override
  String get selectedWalletFallback => 'Portafoglio selezionato';

  @override
  String get searchTransactionsTooltip => 'Cerca transazioni';

  @override
  String get searchByNameNoteCategoryHint => 'Cerca per nome, nota, categoria';

  @override
  String get closeSearchTooltip => 'Chiudi ricerca';

  @override
  String get optionsTooltip => 'Opzioni';

  @override
  String get fromDate => 'Dalla data';

  @override
  String get toDate => 'Alla data';

  @override
  String get moneyIn => 'Denaro in entrata';

  @override
  String get moneyOut => 'Denaro in uscita';

  @override
  String get walletTransferRow => 'Trasferimento tra portafogli';

  @override
  String get transferMovedInsideTooltip =>
      'Denaro spostato tra i tuoi portafogli.\nNon è un\'entrata né una spesa, quindi non è conteggiato nelle due righe sopra.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Denaro trasferito da un altro tuo portafoglio.\nNon è un\'entrata né una spesa, quindi non è conteggiato nelle due righe sopra.';

  @override
  String get balanceAdjustmentRow => 'Rettifica del saldo';

  @override
  String get balanceAdjustmentTooltip =>
      'Il saldo del portafoglio è stato corretto per corrispondere alla realtà.\nNon è un\'entrata né una spesa, quindi non è conteggiato nelle due righe sopra.';

  @override
  String get viewByGroupMenuItem => 'Vedi per gruppo';

  @override
  String get bulkDeleteMenuItem => 'Elimina più transazioni';

  @override
  String get adjustBalanceMenuItem => 'Rettifica saldo';

  @override
  String get syncWalletMenuItem => 'Sincronizza portafoglio';

  @override
  String get syncWalletSuccessLog => 'Sincronizzato';

  @override
  String syncWalletFailedLog(String message) {
    return 'Sincronizzazione non riuscita: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Selezionati: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Annulla selezione';

  @override
  String get deleteSelectedAction => 'Elimina';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni',
      one: '$count transazione',
    );
    return 'Eliminare $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'I saldi dei portafogli verranno ricalcolati. Per ogni trasferimento selezionato verrà eliminato anche il lato corrispondente nell\'altro portafoglio.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Impossibile eliminare $failed/$total transazioni: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni eliminate',
      one: '$count transazione eliminata',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Seleziona più elementi';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Nessuna transazione caricata corrisponde a “$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Transazioni caricate che corrispondono a “$keyword”: $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Sono conteggiate solo le transazioni in $currency. I portafogli in $walletNames non sono sommati qui.';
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
      other: '$count portafogli nascosti',
      one: '$count portafoglio nascosto',
    );
    return 'Saldo (incluso $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Impossibile caricare le transazioni';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Nessuna transazione in “$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Nessuna transazione corrisponde a “$keyword”';
  }

  @override
  String transferToWalletName(String name) {
    return 'A $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Da $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Tutte le $count transazioni visualizzate';
  }

  @override
  String get noWalletsShort => 'Ancora nessun portafoglio';

  @override
  String get allWalletsSubtitle =>
      'Riunisci le transazioni di tutti i tuoi portafogli';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get previousMonth => 'Mese precedente';

  @override
  String get nextMonth => 'Mese successivo';

  @override
  String monthSlashYear(int month, int year) {
    return 'Mese $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Impossibile caricare i budget';

  @override
  String get noBudgetsYet => 'Ancora nessun budget';

  @override
  String get createBudgetToTrackSpending =>
      'Crea un budget per tenere sotto controllo le spese';

  @override
  String get createBudget => 'Crea budget';

  @override
  String get spentLabel => 'Speso';

  @override
  String get overLimit => 'Sforato';

  @override
  String get remaining => 'Rimanente';

  @override
  String get deleteBudgetTitle => 'Elimina budget';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Eliminare il limite “$name”?';
  }

  @override
  String get overallTotal => 'Totale generale';

  @override
  String get editBudget => 'Modifica budget';

  @override
  String get addBudget => 'Aggiungi budget';

  @override
  String get lockedFieldsNote =>
      'Categoria e periodo non si possono cambiare dopo la creazione. Per cambiarli, elimina questo budget e creane uno nuovo.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Un budget generale copre già il periodo $range. Modifica quello invece di crearne uno nuovo.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Un budget per la categoria $category si sovrappone già al periodo $range.';
  }

  @override
  String get budgetCalculationTitle => 'Come si calcola il budget';

  @override
  String get budgetCalculationExplanation =>
      'L\'importo speso conta solo le spese nel periodo esatto e nei portafogli con la stessa valuta. Le transazioni registrate in anticipo per il periodo successivo non sono ancora conteggiate. Ogni categoria può avere un solo budget per periodo e i periodi non possono sovrapporsi.';

  @override
  String get periodTypeLabel => 'Tipo di periodo';

  @override
  String get choosePeriodType => 'Scegli il tipo di periodo';

  @override
  String get periodTypeDay => 'Giorno';

  @override
  String get periodTypeWeek => 'Settimana';

  @override
  String get periodTypeMonth => 'Mese';

  @override
  String get periodTypeQuarter => 'Trimestre';

  @override
  String get periodTypeYear => 'Anno';

  @override
  String get periodTypeAll => 'Tutto';

  @override
  String get periodTypeCustom => 'Personalizzato';

  @override
  String get timeRangeSheetTitle => 'Intervallo di tempo';

  @override
  String get periodAppliedLabel => 'Periodo di validità';

  @override
  String get customStartDateLabel => 'Dal';

  @override
  String get customEndDateLabel => 'Al';

  @override
  String get repeatBudgetLabel => 'Ripeti';

  @override
  String get repeatBudgetHelpText =>
      'Alla fine di questo periodo, il successivo viene creato automaticamente con la stessa durata e lo stesso limite.';

  @override
  String get editRecurringTransactionTitle => 'Modifica transazione ricorrente';

  @override
  String get recurringTransactionTitle => 'Transazione ricorrente';

  @override
  String get descriptionLabel => 'Descrizione';

  @override
  String get walletLabel => 'Portafoglio';

  @override
  String get loadingEllipsis => 'Caricamento...';

  @override
  String get repeatLabel => 'Ripeti';

  @override
  String get startFrom => 'Inizia il';

  @override
  String get endLabel => 'Termina';

  @override
  String get noLimit => 'Nessun limite';

  @override
  String get dayOfMonthLabel => 'Giorno del mese';

  @override
  String followStartDate(int day) {
    return 'Come la data di inizio ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Giorno $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' il giorno $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, registra automaticamente $amount ($category) nel portafoglio $wallet.';
  }

  @override
  String get couldNotLoadList => 'Impossibile caricare l\'elenco';

  @override
  String get addRule => 'Aggiungi regola';

  @override
  String get noRecurringTransactionsYet =>
      'Ancora nessuna transazione ricorrente';

  @override
  String get recurringTransactionExplanation =>
      'Crea regole per le voci ricorrenti come affitto, stipendio o abbonamenti: l\'app registrerà la transazione automaticamente alla scadenza.';

  @override
  String nextOccurrence(String date) {
    return 'Prossima: $date';
  }

  @override
  String get paused => 'In pausa';

  @override
  String get holdToDelete => 'Tieni premuto per eliminare';

  @override
  String get deleteRuleTitle => 'Elimina regola';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Eliminare “$description”? Le transazioni già generate restano.';
  }

  @override
  String get editReminder => 'Modifica promemoria';

  @override
  String get newReminder => 'Nuovo promemoria';

  @override
  String get whatToRemind => 'Cosa ricordare';

  @override
  String get whatToRemindHint => 'Es. pagare l\'affitto';

  @override
  String get reminderTypeLabel => 'Tipo di promemoria';

  @override
  String get typeBill => 'Bolletta';

  @override
  String get typeCustom => 'Personalizzato';

  @override
  String get reminderDateLabel => 'Data del promemoria';

  @override
  String get reminderTimeLabel => 'Ora del promemoria';

  @override
  String get relatedBudgetLabel => 'Budget collegato';

  @override
  String get relatedGoalLabel => 'Obiettivo collegato';

  @override
  String get notAttached => 'Non collegato';

  @override
  String get reminderHintText =>
      'Il telefono mostrerà una notifica all\'ora del promemoria, anche quando sei offline.';

  @override
  String get noBudgetsToAttach => 'Ancora nessun budget da collegare.';

  @override
  String get noGoalsToAttach => 'Ancora nessun obiettivo da collegare.';

  @override
  String get reminderHintWeb =>
      'La versione web non può inviare notifiche: controlla Promemoria per vedere cosa è in scadenza, oppure usa l\'app sul telefono per ricevere gli avvisi in tempo.';

  @override
  String get remindersTitle => 'Promemoria';

  @override
  String get couldNotLoadReminders => 'Impossibile caricare i promemoria';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Da fare';

  @override
  String get doneSection => 'Fatto';

  @override
  String get addReminder => 'Aggiungi promemoria';

  @override
  String get noRemindersYet => 'Ancora nessun promemoria';

  @override
  String get reminderListExplanation =>
      'Tieni traccia delle scadenze, come affitto, debiti o controllo del budget, così non ti sfugge nulla.';

  @override
  String get unmark => 'Togli spunta';

  @override
  String get markDone => 'Segna come fatto';

  @override
  String get holdToDeleteMultiline => 'Tieni premuto\nper eliminare';

  @override
  String dueNow(String time) {
    return 'Scade ora — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'In ritardo di $_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'Oggi $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Domani $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni rimasti',
      one: '$days giorno rimasto',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Elimina promemoria';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Eliminare “$title”?';
  }

  @override
  String get upgradePlanPageTitle => 'Passa a un piano superiore';

  @override
  String get upgradeAccountHeading => 'Potenzia account';

  @override
  String get inUse => 'In uso';

  @override
  String expiresOn(String date) {
    return 'Scade il $date';
  }

  @override
  String get logoutDeviceTooltip => 'Scollega questo dispositivo';

  @override
  String get logoutDeviceTitle => 'Scollegare questo dispositivo?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName verrà scollegato e dovrà accedere di nuovo.\n\nI tuoi dati non cambiano: portafogli, transazioni e budget restano sul server.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Dispositivi in uso: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Hai raggiunto il limite. Scollega un dispositivo prima di aggiungerne uno nuovo.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max portafogli',
      one: '$max portafoglio',
    );
    return 'Il piano gratuito consente fino a $_temp0. Per crearne altri ti serve Premium.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Con il piano gratuito non puoi creare categorie di spesa. Puoi comunque usare quelle predefinite.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Con il piano gratuito non puoi creare categorie di spesa. Scegli una categoria predefinita per: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Il numero massimo di dispositivi dipende dal tuo piano.';

  @override
  String get deviceCalculationTitle => 'Come vengono contati i dispositivi';

  @override
  String get deviceCalculationExplanation =>
      'Ogni dispositivo conta una sola volta, anche se accedi più volte. Quando esci, il posto si libera subito. Se reinstalli l\'app, conta come un nuovo dispositivo.';

  @override
  String get noDevicesRecordedYet => 'Ancora nessun dispositivo registrato';

  @override
  String get pullToReloadHint =>
      'Trascina in basso per ricaricare. Se l\'elenco è ancora vuoto, prova ad accedere di nuovo.';

  @override
  String get currentDeviceBadge => 'Questo dispositivo';

  @override
  String lastActive(String label) {
    return 'Attività: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices dispositivi',
      one: '$maxDevices dispositivo',
    );
    return 'Raggiunto il limite di $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Scegli un dispositivo da scollegare, poi l\'accesso verrà effettuato su questo.';

  @override
  String get phoneNumberLabel => 'Numero di telefono';

  @override
  String get phoneNumberHint => 'Es. 0912345678';

  @override
  String get dateOfBirthLabel => 'Data di nascita';

  @override
  String get notSetYet => 'Non impostata';

  @override
  String get addressLabel => 'Indirizzo';

  @override
  String get addressHint => 'Es. Via Roma 1, 00184 Roma';

  @override
  String get convertCurrencyTooltip => 'Converti da un\'altra valuta';

  @override
  String get convertCurrencyTitle => 'Converti al tasso di cambio';

  @override
  String get convertFromLabel => 'Dal';

  @override
  String get convertAmountHint => 'Inserisci un importo';

  @override
  String get applyAction => 'Applica';

  @override
  String get checkRateAction => 'Controlla il cambio';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Convertito da $amount a un tasso di riferimento.';
  }

  @override
  String get convertHelperNote =>
      'È solo un suggerimento mentre inserisci l\'importo: non viene applicato automaticamente a saldi o totali.';

  @override
  String get insightWeekTitle => 'Questa settimana e la scorsa';

  @override
  String get insightMonthTitle => 'Questo mese e il mese scorso';

  @override
  String get thisWeekLabel => 'Questa settimana';

  @override
  String get lastWeekLabel => 'Settimana scorsa';

  @override
  String get thisMonthLabel => 'Questo mese';

  @override
  String get noPreviousPeriodToCompare =>
      'Ancora nessun dato per il periodo precedente';

  @override
  String get insightHelpText =>
      'Confronta il denaro in entrata e in uscita di due periodi consecutivi. È solo indicativo e non influisce su saldi o totali salvati.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get displaySection => 'Visualizzazione';

  @override
  String get systemSection => 'Sistema';

  @override
  String get databaseSection => 'Database';

  @override
  String get firstDayOfWeekLabel => 'Primo giorno della settimana';

  @override
  String get weekdayMonday => 'Lunedì';

  @override
  String get weekdaySunday => 'Domenica';

  @override
  String get moneyDisplayStyleLabel => 'Formato degli importi';

  @override
  String get moneyAbbreviateLabel => 'Abbrevia gli importi grandi';

  @override
  String get moneyShowCurrencyUnitLabel => 'Mostra la valuta';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Mostra sempre i decimali';

  @override
  String get moneyDecimalSeparatorSection => 'Separatore decimale';

  @override
  String get moneyNegativeStyleSection => 'Stile dei numeri positivi/negativi';

  @override
  String get moneyNegativeStyleDefault => 'Colore predefinito';

  @override
  String get moneyNegativeStyleSign => 'Usa il segno +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Usa le parentesi ( )';

  @override
  String get dateFormatLabel => 'Formato della data';

  @override
  String get overviewDisplayModeLabel => 'Visualizzazione della panoramica';

  @override
  String get chooseOverviewDisplayMode => 'Scegli la visualizzazione';

  @override
  String get overviewModeMoneyInOut => 'Denaro in entrata/in uscita';

  @override
  String get overviewModeBalance => 'Saldo iniziale/finale';

  @override
  String get openingBalanceLabel => 'Saldo iniziale';

  @override
  String get closingBalanceLabel => 'Saldo finale';

  @override
  String get todayAllowance => 'Puoi spendere ancora oggi';

  @override
  String get todayAllowanceOver => 'Budget di questo mese superato';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni rimasti',
      one: '$days giorno rimasto',
    );
    return 'In base ai budget mensili, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Limiti mensili';

  @override
  String periodLimitTitle(String period) {
    return 'Limiti: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni rimasti',
      one: '$days giorno rimasto',
    );
    return '$_temp0, $amount al giorno';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni rimasti',
      one: '$days giorno rimasto',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Ogni mese';

  @override
  String get budgetGroupOther => 'Altri periodi';

  @override
  String budgetOverBy(String amount) {
    return 'Superato di $amount';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount rimasti';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limite $amount';
  }

  @override
  String get budgetProjected => 'Previsto';

  @override
  String get noBudgetsForFilter => 'Nessun budget per questo tipo di periodo';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Budget $name: restano $left, dopo questa $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Budget $name: restano $left, con questa lo superi di $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Il budget $name è già superato di $over';
  }

  @override
  String get filterAll => 'Tutto';

  @override
  String get filterExpense => 'Spese';

  @override
  String get filterIncome => 'Entrate';

  @override
  String get filterDebt => 'Debiti';

  @override
  String get filterTransfer => 'Trasferimento';

  @override
  String get noTransactionsOfType =>
      'Nessuna transazione di questo tipo in questo periodo';

  @override
  String get moneyDifference => 'Differenza';

  @override
  String get otherCategory => 'Altro';

  @override
  String get accountGroupMoney => 'I miei soldi';

  @override
  String get accountGroupSecurity => 'Sicurezza e impostazioni';

  @override
  String get freePlanShort => 'Gratis';

  @override
  String get yesterdayShort => 'Ieri';

  @override
  String get todayShort => 'Oggi';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get forgotPassword => 'Password dimenticata?';

  @override
  String get forgotPasswordTitle => 'Password dimenticata';

  @override
  String get forgotPasswordIntro =>
      'Inserisci l\'email usata per la registrazione. Ti invieremo un link per impostare una nuova password.';

  @override
  String get sendResetLink => 'Invia link';

  @override
  String get backToLogin => 'Torna all\'accesso';

  @override
  String get resendResetLink => 'Non ti è arrivato? Invia di nuovo';

  @override
  String get resetLinkSentTitle => 'Controlla la posta';

  @override
  String resetLinkSentMessage(String email) {
    return 'Se $email è registrata, tra pochi minuti arriverà un link di reimpostazione. Controlla anche la cartella spam.';
  }

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteForever => 'Elimina per sempre';

  @override
  String get deleteAccountWarningTitle =>
      'L\'operazione non può essere annullata';

  @override
  String get deleteAccountWarning =>
      'Tutti i tuoi portafogli, transazioni, budget, obiettivi, promemoria e il piano attuale verranno eliminati dal server e da questo dispositivo. Esporta prima un CSV se vuoi conservarne una copia.';

  @override
  String get deleteAccountPasswordHint =>
      'Inserisci la password per confermare';

  @override
  String get deleteAccountGoogleHint =>
      'Registrazione con Google e nessuna password?';

  @override
  String get confirmWithGoogle => 'Conferma con Google';

  @override
  String get deleteAccountConfirmTitle => 'Eliminare questo account?';

  @override
  String get deleteAccountConfirmMessage =>
      'Tutti i dati vengono rimossi subito e non si possono recuperare.';

  @override
  String get newCategory => 'Nuova categoria';

  @override
  String get parentCategoryLabel => 'Categoria principale';

  @override
  String get noParentCategory => 'Nessuna';

  @override
  String get futureTransactionHint =>
      'Programmata: il saldo cambia solo in questa data.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Include le spese nelle sottocategorie: $names';
  }

  @override
  String get addCategory => 'Aggiungi categoria';

  @override
  String get editCategory => 'Modifica categoria';

  @override
  String get categoryNameHint => 'Nome della categoria';

  @override
  String get categoryGroupLabel => 'Gruppo';

  @override
  String get chooseCategoryGroup => 'Scegli un gruppo';

  @override
  String get chooseIcon => 'Scegli un\'icona';

  @override
  String get iconGroupFamily => 'Famiglia';

  @override
  String get iconGroupMoney => 'Denaro';

  @override
  String get iconLabel => 'Icona';

  @override
  String get myCategoriesSection => 'Tue';

  @override
  String get systemCategoriesSection => 'Predefinite';

  @override
  String get noCustomCategories =>
      'Non hai creato nessuna categoria. Tocca per aggiungerne una.';

  @override
  String get categoryHidden => 'Nascoste';

  @override
  String get hideCategory => 'Nascondi';

  @override
  String get showCategory => 'Mostra di nuovo';

  @override
  String deleteCategoryTitle(String name) {
    return 'Eliminare la categoria $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Le tue transazioni e i tuoi budget non cambiano. Una categoria in uso può solo essere nascosta, non eliminata.';

  @override
  String get accountGroupInfo => 'Informazioni';

  @override
  String get contactUs => 'Contattaci';

  @override
  String get registerAgreement =>
      'Creando un account, accetti i [Termini di utilizzo] e l\'[Informativa sulla privacy].';

  @override
  String get termsOfUse => 'Termini di utilizzo';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get openSourceLicenses => 'Licenze open source';

  @override
  String get aboutDescription =>
      'Tieni sotto controllo spese, portafogli, budget e obiettivi di risparmio.';

  @override
  String get faqCurrencyQ =>
      'Perché il mio portafoglio in USD non è sommato al totale?';

  @override
  String get faqCurrencyA =>
      'Ogni valuta è conteggiata a parte e mai convertita. I cambi variano ogni giorno, quindi un totale unico non sarebbe un saldo reale.';

  @override
  String get faqFutureQ => 'Le transazioni future contano nel budget?';

  @override
  String get faqFutureA =>
      'Non ancora. Una transazione registrata in anticipo conta come spesa solo quando arriva la sua data.';

  @override
  String get faqAllowanceQ => 'Come si calcola “Puoi spendere ancora oggi”?';

  @override
  String get faqAllowanceA =>
      'È quanto resta del budget mensile diviso per i giorni rimanenti, oggi compreso. Se non hai un budget mensile, la scheda è nascosta.';

  @override
  String get faqOfflineQ => 'Posso usare l\'app offline?';

  @override
  String get faqOfflineA =>
      'Sì per portafogli, transazioni e budget: vengono inviati quando torni online. Categorie, promemoria e transazioni ricorrenti richiedono una connessione.';

  @override
  String get faqCategoryQ => 'Perché non posso eliminare una categoria?';

  @override
  String get faqCategoryA =>
      'Una categoria usata da una transazione, un budget o una ricorrenza può solo essere nascosta. Non compare più tra le scelte, ma lo storico resta intatto.';

  @override
  String get faqDeviceQ => 'Perdo i dati se cambio telefono?';

  @override
  String get faqDeviceA =>
      'No. Accedi con lo stesso account e vengono scaricati automaticamente. Prima apri l\'app online sul vecchio telefono, così viene inviato ciò che hai registrato offline.';

  @override
  String get comingSoon => 'In arrivo';

  @override
  String get plansComingSoonMessage =>
      'Questi piani sono ancora in preparazione e non si possono acquistare. Nella versione gratuita tutto continua a funzionare come sempre.';

  @override
  String get transactionTypeLabel => 'Tipo di transazione';

  @override
  String get categoryTypeLabel => 'Tipo di categoria';

  @override
  String get clearFilter => 'Cancella filtro';

  @override
  String get shareWallet => 'Condividi portafoglio';

  @override
  String get inviteByEmail => 'Invita tramite email';

  @override
  String get shareWalletExplanation =>
      'Le persone invitate devono accettare prima di vedere il portafoglio. Possono vedere tutte le sue transazioni e i nomi delle categorie che hai creato. Solo tu puoi modificare o eliminare il portafoglio e invitare altri.';

  @override
  String get shareWaiting => 'In attesa di accettazione';

  @override
  String get permissionView => 'Sola lettura';

  @override
  String get permissionWrite => 'Può aggiungere transazioni';

  @override
  String get permissionViewDescription =>
      'Può vedere saldo e transazioni, ma non modificare nulla.';

  @override
  String get permissionWriteDescription =>
      'Può aggiungere transazioni e modificare o eliminare quelle che ha aggiunto.';

  @override
  String get removeMember => 'Rimuovi dal portafoglio';

  @override
  String get cancelInvitation => 'Annulla invito';

  @override
  String get shareEmptyTitle => 'Questo portafoglio non è ancora condiviso';

  @override
  String get shareEmptyHint =>
      'Invita qualcuno via email per gestire insieme questo portafoglio.';

  @override
  String get inviteEmailHint => 'Email della persona da invitare';

  @override
  String get inviteExplanation =>
      'Riceverà un\'email e vedrà l\'invito nell\'app dopo l\'accesso con questa esatta email. Se non ha un account, lo vedrà dopo essersi registrata con questa email.';

  @override
  String get sendInvitation => 'Invia invito';

  @override
  String get walletInvitations => 'Inviti ai portafogli';

  @override
  String get noInvitationsTitle => 'Nessun invito';

  @override
  String get noInvitationsHint =>
      'Quando qualcuno ti invita a condividere un portafoglio, l\'invito compare qui.';

  @override
  String get declineInvitation => 'Rifiuta';

  @override
  String get acceptInvitation => 'Accetta';

  @override
  String get sharedWithMe => 'Condivisi con te';

  @override
  String get walletOwnerLabel => 'Proprietario';

  @override
  String get yourPermissionLabel => 'Le tue autorizzazioni';

  @override
  String get leaveWallet => 'Lascia questo portafoglio';

  @override
  String get readOnlyTransactionNote =>
      'Puoi solo visualizzare questa transazione.';

  @override
  String changePermissionTo(String permission) {
    return 'Cambia in $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name non vedrà più questo portafoglio. Le transazioni che ha aggiunto restano.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'L\'invito inviato a $email non funzionerà più.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Invito da $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count in attesa';
  }

  @override
  String get walletEventsShared =>
      'Chi condivide un portafoglio vede anche gli eventi associati a quel portafoglio.';

  @override
  String walletOfOwner(String name) {
    return 'Di proprietà di $name';
  }

  @override
  String recordedBy(String name) {
    return 'di $name';
  }

  @override
  String get recordedByMe => 'Aggiunta da te';

  @override
  String get recorder => 'Aggiunta da';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Non vedrai più $wallet. Le transazioni che hai aggiunto restano nel portafoglio di $owner.';
  }

  @override
  String get verifyEmail => 'Verifica email';

  @override
  String get emailNotVerified => 'Non verificata';

  @override
  String get wrongEmailGoBack => 'Email sbagliata? Torna indietro e correggila';

  @override
  String get verifyEmailReason =>
      'Gli inviti ai portafogli si inviano via email, quindi l\'app deve sapere che questo indirizzo è tuo.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifica la tua email per vedere gli inviti';

  @override
  String verificationCodeSent(String email) {
    return 'Abbiamo inviato un codice di 6 cifre a $email. È valido per 15 minuti. Controlla anche la cartella spam.';
  }

  @override
  String get resendCode => 'Invia di nuovo il codice';

  @override
  String resendCodeIn(int seconds) {
    return 'Invia di nuovo tra ${seconds}s';
  }

  @override
  String get confirmCode => 'Verifica';

  @override
  String get appLock => 'Blocco app';

  @override
  String get appLockWithPin => 'Blocca con un PIN';

  @override
  String get appLockOn => 'Attivo';

  @override
  String get appLockOff => 'Disattivato';

  @override
  String get appLockExplain =>
      'L\'app si blocca quando la riapri o dopo che la lasci per almeno 30 secondi. Se esci dall\'account, il blocco si disattiva.';

  @override
  String get unlockWithBiometrics => 'Sblocca con impronta o volto';

  @override
  String get biometricReason => 'Conferma la tua identità per aprire l\'app';

  @override
  String get changePin => 'Cambia PIN';

  @override
  String get createPin => 'Crea un PIN';

  @override
  String get createPinHint => 'Scegli cifre che conosci solo tu';

  @override
  String get repeatPin => 'Ripeti il PIN';

  @override
  String get repeatPinHint => 'Inserisci di nuovo le stesse cifre';

  @override
  String get useFourDigitPin => 'Usa un PIN di 4 cifre';

  @override
  String get useSixDigitPin => 'Usa un PIN di 6 cifre';

  @override
  String get enterPin => 'Inserisci il PIN';

  @override
  String get enterCurrentPin => 'Inserisci il PIN attuale';

  @override
  String get wrongPin => 'PIN errato';

  @override
  String get pinMismatch => 'I PIN non coincidono. Ricomincia.';

  @override
  String get pinTooEasy =>
      'Questo PIN è troppo facile da indovinare. Scegline un altro.';

  @override
  String get pinErase => 'Cancella una cifra';

  @override
  String get forgotPin => 'PIN dimenticato';

  @override
  String get forgotPinExplain =>
      'Uscirai dall\'account. Accedi di nuovo per rientrare e impostare un nuovo PIN. I dati su questo dispositivo restano.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondi',
      one: '$seconds secondo',
    );
    return 'Troppi tentativi errati. Riprova tra $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count cifre inserite su $total';
  }

  @override
  String get debtBook => 'Libro debiti';

  @override
  String get addDebt => 'Aggiungi debito';

  @override
  String get debtOwedToMe => 'Mi devono';

  @override
  String get debtIOwe => 'Devo';

  @override
  String get debtSettled => 'Saldati';

  @override
  String get debtTheyOweMe => 'Mi deve ancora';

  @override
  String get debtIOweThem => 'Devo ancora';

  @override
  String get debtCollect => 'Registra riscossione';

  @override
  String get debtRepay => 'Registra rimborso';

  @override
  String get debtSetReminder => 'Imposta promemoria';

  @override
  String get debtPerson => 'Debitore/creditore';

  @override
  String get debtPersonHint => 'Inserisci un nome';

  @override
  String debtSamePerson(String name) {
    return 'Usa il nome già presente nel libro debiti: $name';
  }

  @override
  String get debtRename => 'Rinomina o unisci';

  @override
  String debtMergeWith(String target) {
    return 'Unisci a $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Rinominare $source in $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Tutti i prestiti e i rimborsi di $source avranno il nuovo nome.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Tutti i prestiti e i rimborsi di $source passeranno a $target. Unisci solo se si tratta della stessa persona, perché non si può annullare.';
  }

  @override
  String get debtDueDate => 'Scadenza';

  @override
  String get debtNoDueDate => 'Nessuna scadenza';

  @override
  String get debtClearDueDate => 'Rimuovi scadenza';

  @override
  String get debtDueToday => 'Scade oggi';

  @override
  String get debtUnnamed => 'Senza nome';

  @override
  String get debtUnnamedHint =>
      'Aggiungi un nome per includerlo nel libro debiti';

  @override
  String get debtNotCountedYet => 'futura, non ancora conteggiata';

  @override
  String get debtPersonEmpty => 'Qui non resta nulla.';

  @override
  String get debtBookEmpty =>
      'Ancora nessun debito. Registra il denaro prestato o preso in prestito con un nome e l\'app terrà traccia di quanto resta.';

  @override
  String get debtBookExplain =>
      'I saldi derivano dalle transazioni di tipo Debiti che hanno un nome. Quando una parte viene restituita, registra una riscossione o un rimborso con lo stesso nome. Registra gli interessi a parte, come entrata o spesa.';

  @override
  String debtDueOn(String date) {
    return 'Scade il $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni di ritardo',
      one: '$days giorno di ritardo',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count debiti senza nome',
      one: '$count debito senza nome',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Riscuoti da $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Rimborsa $name: $amount';
  }

  @override
  String get quickEntry => 'Inserimento rapido';

  @override
  String get quickEntryHint => 'es. caffè 1,20';

  @override
  String get quickEntryExamples =>
      'Scrivi una riga con un importo e l\'app sceglie la categoria:\n• pranzo 12 ieri\n• benzina 40 lunedì\n• prestato 20 a Anna';

  @override
  String get quickEntryNoAmount => 'Ancora nessun importo';

  @override
  String get quickEntryEditMore => 'Modifica altro';

  @override
  String get quickEntryDate => 'Data';

  @override
  String get importFile => 'Importa da CSV/Excel';

  @override
  String get importIntro =>
      'Porta qui le transazioni da un\'altra app o da un foglio di calcolo.';

  @override
  String get importHelp =>
      'Un file .xlsx o .csv con una colonna per la data e una per l\'importo. Se presenti, vengono usate anche le colonne categoria, portafoglio e nota.\n\nControlli tutto prima di importare e puoi annullare subito dopo.';

  @override
  String get importChooseFile => 'Scegli file';

  @override
  String get importOtherFile => 'Scegli un altro file';

  @override
  String get importNeedWallet =>
      'Crea almeno un portafoglio prima di importare.';

  @override
  String get importColumns => 'Colonne del file';

  @override
  String get importColumnsMissing =>
      'Indica quali colonne contengono la data e l\'importo.';

  @override
  String get importColumnNone => 'Nessuna';

  @override
  String get importFieldDate => 'Data';

  @override
  String get importFieldAmount => 'Importo';

  @override
  String get importFieldMoneyIn => 'Denaro in entrata';

  @override
  String get importFieldMoneyOut => 'Denaro in uscita';

  @override
  String get importFieldType => 'Tipo (entrata/spesa)';

  @override
  String get importFieldCategory => 'Categoria';

  @override
  String get importFieldWallet => 'Portafoglio';

  @override
  String get importFieldCurrency => 'Valuta';

  @override
  String get importFieldNote => 'Nota';

  @override
  String get importFieldPerson => 'Debitore/creditore';

  @override
  String get importFieldDueDate => 'Scadenza';

  @override
  String get importWallets => 'Importa nel portafoglio';

  @override
  String get importWalletUnnamed => 'Tutte le transazioni';

  @override
  String get importCategories => 'Categorie non ancora presenti nell\'app';

  @override
  String get importCategoryUnnamed => 'Nessuna categoria indicata';

  @override
  String get importSimilarNames => 'Nomi simili';

  @override
  String get importSimilarNamesHelp =>
      'Attiva se si tratta della stessa persona, così il libro debiti non la divide in due.';

  @override
  String importRecordAs(String name, String target) {
    return 'Registra $name come $target';
  }

  @override
  String get importKeepBalance => 'Mantieni i saldi dei portafogli';

  @override
  String get importKeepBalanceHelp =>
      'Attiva se i saldi sono già corretti: l\'app aggiunge una rettifica prima della prima transazione. Disattiva per un portafoglio nuovo e vuoto.';

  @override
  String get importBalanceAfter => 'Saldo dopo l\'importazione';

  @override
  String get importSample => 'Anteprima';

  @override
  String get importNothing => 'Nessuna nuova transazione da importare.';

  @override
  String get importTransfersNote =>
      'I trasferimenti vengono salvati come rettifiche del saldo, non come entrate o spese.';

  @override
  String get importUndo => 'Annulla importazione';

  @override
  String get importUndone => 'Annullato. Le nuove categorie create restano.';

  @override
  String get importFinish => 'Fatto';

  @override
  String get importNoGroup =>
      'I gruppi di categorie non sono ancora caricati. Connettiti a internet e riprova.';

  @override
  String importCategoryNew(String name) {
    return 'Crea “$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni',
      one: '$count transazione',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe non importate',
      one: '$count riga non importata',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Riga $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni già presenti nel registro ignorate',
      one: '$count transazione già presente nel registro ignorata',
    );
    return '$_temp0.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni',
      one: '$count transazione',
    );
    return 'Importa $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni importate',
      one: '$count transazione importata',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni',
      one: '$count transazione',
    );
    return '$_temp0, dal $from al $to';
  }

  @override
  String get events => 'Eventi';

  @override
  String get eventAdd => 'Aggiungi evento';

  @override
  String get eventNew => 'Nuovo evento';

  @override
  String get eventEdit => 'Modifica evento';

  @override
  String get eventEmpty => 'Ancora nessun evento';

  @override
  String get eventExplanation =>
      'Raggruppa entrate e spese di un\'occasione, come un viaggio o un matrimonio, per vedere quanto è costata.';

  @override
  String get eventRunning => 'In corso';

  @override
  String get eventFinished => 'Terminati';

  @override
  String get eventLoadFailed => 'Impossibile caricare gli eventi';

  @override
  String get eventName => 'Nome dell\'evento';

  @override
  String get eventNameHint => 'Ad esempio: Viaggio a Da Nang';

  @override
  String get eventStart => 'Data di inizio';

  @override
  String get eventEnd => 'Data di fine';

  @override
  String get eventNoEnd => 'Non impostata';

  @override
  String get eventWallet => 'Portafoglio';

  @override
  String get eventAllWallets => 'Tutti i miei portafogli';

  @override
  String get eventEndBeforeStart =>
      'La data di fine non può precedere la data di inizio.';

  @override
  String eventFromDate(String date) {
    return 'Da $date';
  }

  @override
  String get eventSpent => 'Speso';

  @override
  String get eventReceived => 'Ricevuto';

  @override
  String get eventNothingYet => 'Nessuna transazione';

  @override
  String get eventNoTransactions =>
      'Ancora nessuna transazione. Scegli questo evento in “Altri dettagli” quando aggiungi una transazione, oppure attiva la modalità viaggio per sceglierlo in automatico.';

  @override
  String get eventNone => 'Nessun evento';

  @override
  String get eventChoose => 'Scegli evento';

  @override
  String get eventDeleteTitle => 'Elimina evento';

  @override
  String eventDeleteMessage(String name) {
    return 'Eliminare “$name”? Le sue transazioni restano nel registro.';
  }

  @override
  String get travelMode => 'Modalità viaggio';

  @override
  String get travelModeHelp =>
      'Le nuove transazioni finiscono automaticamente in questo evento. Si disattiva al termine dell\'evento.';

  @override
  String get travelModeOn => 'Attivo';

  @override
  String get moreDetails => 'Altri dettagli';

  @override
  String get excludeFromReport => 'Escludi dal report';

  @override
  String get excludeFromReportHelp =>
      'Modifica comunque il saldo del portafoglio, ma non conta in entrate, spese, budget o report.';

  @override
  String get excludedIncomeRow => 'Entrate escluse dal report';

  @override
  String get excludedExpenseRow => 'Spese escluse dal report';

  @override
  String get transferFee => 'Commissione di trasferimento';

  @override
  String get transferFeeAdd => 'Aggiungi commissione';

  @override
  String get transferFeeHelp =>
      'La commissione viene registrata come spesa separata nel portafoglio di origine.';

  @override
  String get transferFeeCategory => 'Categoria della commissione';

  @override
  String get transferFeeNote => 'Commissione di trasferimento';

  @override
  String suggestedCategory(String name) {
    return 'Suggerimento: $name';
  }

  @override
  String get walletTypeCredit => 'Carta di credito';

  @override
  String get walletTypeCreditSubtitle =>
      'Tieni traccia di limite, importo dovuto e scadenza';

  @override
  String get creditLimit => 'Limite di credito';

  @override
  String get creditOwed => 'Importo dovuto';

  @override
  String get creditOwedAtStart => 'Importo dovuto iniziale';

  @override
  String get creditOwedHelp =>
      'Inserisci il saldo del tuo ultimo estratto conto. Ogni spesa con la carta aumenta l\'importo dovuto; i trasferimenti verso la carta lo riducono.';

  @override
  String get creditAvailable => 'Credito disponibile';

  @override
  String get statementDay => 'Giorno dell\'estratto conto';

  @override
  String get paymentDueDay => 'Giorno di pagamento';

  @override
  String dayOfEveryMonth(int day) {
    return 'Il giorno $day di ogni mese';
  }

  @override
  String get dayOfMonthNote =>
      'Nei mesi senza questo giorno si usa l\'ultimo giorno del mese.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'tra $days giorni',
      one: 'domani',
      zero: 'oggi',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'scade tra $days giorni',
      one: 'scade domani',
      zero: 'scade oggi',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Devi $amount';
  }

  @override
  String get nextDueDate => 'Prossima scadenza';

  @override
  String get payCredit => 'Salda la carta';

  @override
  String get archived => 'Archiviati';

  @override
  String get archiveWallet => 'Archivia portafoglio';

  @override
  String get unarchiveWallet => 'Usa di nuovo questo portafoglio';

  @override
  String archiveWalletTitle(String name) {
    return 'Archiviare il portafoglio $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Il portafoglio sparisce dagli elenchi di scelta e non conta più nel saldo totale. Le transazioni passate restano nel registro e nei report.\n\nLe transazioni ricorrenti di questo portafoglio vengono disattivate. Se torni a usarlo, dovrai riattivarle tu.';

  @override
  String get archivedWalletNote =>
      'Questo portafoglio è archiviato, quindi non puoi aggiungervi transazioni.';

  @override
  String get walletEditHint =>
      'Trascina la maniglia a sinistra per riordinare. Disattiva un interruttore per escludere il portafoglio dal totale.';

  @override
  String get walletCategories => 'Categorie del portafoglio';

  @override
  String get walletCategoriesAll => 'Tutte le categorie in uso';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie disattivate',
      one: '$count categoria disattivata',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Le categorie disattivate non compaiono più quando aggiungi una transazione a questo portafoglio. Transazioni passate e report non cambiano.';

  @override
  String get turnAllOn => 'Attiva tutte';

  @override
  String get turnAllOff => 'Disattiva tutte';

  @override
  String get categoryWallets => 'Portafogli che la usano';

  @override
  String get categoryWalletsHelp =>
      'Disattivala per un portafoglio e la categoria non comparirà più quando vi aggiungi una transazione. Transazioni passate e report non cambiano.';

  @override
  String get mergeCategory => 'Unisci a un\'altra';

  @override
  String get mergeAction => 'Unisci';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Unire $source a $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni passano',
      one: '$count transazione passa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sottocategorie passano',
      one: '$count sottocategoria passa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budget passano',
      one: '$count budget passa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budget vengono rimossi',
      one: '$count budget viene rimosso',
    );
    return '$_temp0 perché $target ne ha già uno per quel periodo.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'La categoria $source viene eliminata. L\'operazione non può essere annullata.';
  }

  @override
  String get noMergeTarget =>
      'Non c\'è una categoria dello stesso tipo a cui unirla.';

  @override
  String get sortCategories => 'Ordina';

  @override
  String get sortByName => 'Per nome';

  @override
  String get sortByFrequency => 'Più usate';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transazioni',
      one: '$countString transazione',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo a fine giornata';

  @override
  String get viewMode => 'Visualizza come';

  @override
  String get viewByTransaction => 'Per transazione';

  @override
  String get viewByCategory => 'Per categoria';

  @override
  String get viewCalendar => 'Calendario';

  @override
  String get calendarTitle => 'Calendario transazioni';

  @override
  String get calendarDayEmpty => 'Nessuna transazione in questo giorno.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Le caselle dei giorni mostrano solo $currency. Tocca un giorno per vedere tutte le transazioni.';
  }

  @override
  String get advancedSearch => 'Ricerca avanzata';

  @override
  String get searchResults => 'Risultati della ricerca';

  @override
  String get searchResetFilters => 'Reimposta';

  @override
  String get allCategoriesOption => 'Tutte le categorie';

  @override
  String get amountFrom => 'Importo da';

  @override
  String get amountTo => 'Importo a';

  @override
  String get anyDate => 'Qualsiasi';

  @override
  String get amountRangeInvalid =>
      'L\'importo minimo non può superare quello massimo.';

  @override
  String get searchNothingFound =>
      'Nessuna transazione corrispondente. Prova con meno condizioni.';

  @override
  String get searchTotalsNote =>
      'Il denaro in entrata e in uscita non include trasferimenti, rettifiche del saldo e transazioni escluse dai report.';

  @override
  String get duplicateTitle => 'Duplica transazione';

  @override
  String get duplicateNotCopied => 'Foto e scadenza non vengono copiate.';

  @override
  String get duplicateEditFirst => 'Modifica prima di salvare';

  @override
  String get duplicateDone => 'Transazione duplicata';

  @override
  String duplicateDoneOn(String date) {
    return 'La nuova transazione ha data $date.';
  }

  @override
  String get viewAction => 'Vedi';

  @override
  String get previousDay => 'Giorno precedente';

  @override
  String get nextDay => 'Giorno successivo';

  @override
  String get photos => 'Foto';

  @override
  String photosHelp(int max) {
    return 'Scontrini, fatture... fino a $max foto.';
  }

  @override
  String get addPhoto => 'Aggiungi foto';

  @override
  String get removePhoto => 'Rimuovi foto';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get chooseFromLibrary => 'Scegli dalla galleria';

  @override
  String get photoOpenFailed =>
      'Impossibile aprire la fotocamera o la galleria. Controlla le autorizzazioni dell\'app nelle impostazioni del dispositivo.';

  @override
  String photoUnsupported(int size) {
    return 'Questa foto non può essere usata. Scegli un JPG, PNG o WebP sotto i $size MB.';
  }

  @override
  String get photoLoadFailed => 'Foto non caricata';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Il budget copre';

  @override
  String get budgetScopeTotalHelp => 'Tutte le spese del periodo';

  @override
  String get budgetScopeCategoriesHelp =>
      'Una o più categorie con un limite in comune';

  @override
  String get remainingCategories => 'Categorie rimanenti';

  @override
  String get budgetScopeRemainingHelp =>
      'Spese nelle categorie senza un proprio budget per lo stesso periodo';

  @override
  String doneWithCount(int count) {
    return 'Fatto ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Incluso in $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Il budget “$name” esiste già per $range. Modificalo oppure scegli altre categorie o un altro periodo.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names e altre $count';
  }

  @override
  String get finishedBudgets => 'Budget conclusi';

  @override
  String get noFinishedBudgets =>
      'Ancora nessun budget concluso. I budget compaiono qui al termine del loro periodo.';

  @override
  String get firstDayOfMonthLabel => 'Primo giorno del mese';

  @override
  String get firstDayOfMonthHelp =>
      'Scegli il tuo giorno di paga, così “Questo mese” va da quel giorno al giorno prima del mese successivo. Vale per panoramica, transazioni, report e nuovi budget su questo dispositivo. I budget esistenti mantengono il loro periodo.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Media dei $count mesi precedenti',
      one: 'Media del mese precedente',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Mese precedente';

  @override
  String get byMemberTitle => 'Per membro';

  @override
  String get byMemberMe => 'Tu';

  @override
  String get bills => 'Bollette';

  @override
  String get billAdd => 'Aggiungi bolletta';

  @override
  String get billEdit => 'Modifica bolletta';

  @override
  String get billEmpty => 'Ancora nessuna bolletta';

  @override
  String get billExplanation =>
      'Luce, acqua, internet, tasse scolastiche... Ricevi un promemoria quando una bolletta scade e viene registrata solo quando tocchi Paga.';

  @override
  String get billOverdue => 'In ritardo';

  @override
  String get billDueSoon => 'In scadenza entro 7 giorni';

  @override
  String get billLater => 'In arrivo';

  @override
  String get billFinished => 'Concluse';

  @override
  String get billPay => 'Paga';

  @override
  String get billSkip => 'Salta questo periodo';

  @override
  String billSkipTitle(String date) {
    return 'Saltare il periodo $date?';
  }

  @override
  String get billSkipMessage =>
      'La bolletta passa al periodo successivo e non viene registrata alcuna spesa.';

  @override
  String get billFinish => 'Concludi bolletta';

  @override
  String get billResume => 'Riprendi bolletta';

  @override
  String get billDeleteTitle => 'Eliminare la bolletta?';

  @override
  String billDeleteMessage(String name) {
    return 'Eliminare “$name”? I pagamenti già registrati restano tra le tue transazioni.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Scade il $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '$days giorno',
    );
    return 'in ritardo di $_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Ultimo periodo completato: $date';
  }

  @override
  String get billFirstDue => 'Prima scadenza';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bollette',
      one: '$count bolletta',
    );
    return '$_temp0 da pagare';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, ti ricorda di pagare $amount ($category) da $wallet. Puoi cambiare l\'importo a ogni pagamento.';
  }

  @override
  String billActionFailed(String message) {
    return 'Non ha funzionato: $message';
  }

  @override
  String get exportFile => 'Esporta in CSV/Excel';

  @override
  String get exportTitle => 'Esporta transazioni';

  @override
  String get exportRange => 'Intervallo di tempo';

  @override
  String get exportAllTime => 'Sempre';

  @override
  String get exportLastMonth => 'Mese scorso';

  @override
  String get exportThisYear => 'Quest\'anno';

  @override
  String get exportCustomRange => 'Personalizzato';

  @override
  String get exportType => 'Tipo di transazione';

  @override
  String get exportAllTypes => 'Tutto';

  @override
  String get exportFormat => 'Formato';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verranno esportate $count transazioni',
      one: 'Verrà esportata $count transazione',
    );
    return '$_temp0.';
  }

  @override
  String get exportNothing =>
      'Nessuna transazione corrisponde a questa selezione.';

  @override
  String get exportTypeNote =>
      'Trasferimenti e rettifiche del saldo sono inclusi solo con “Tutto”.';

  @override
  String get exportOfflineNote =>
      'Sei offline, quindi il file contiene solo i dati già presenti su questo dispositivo.';

  @override
  String get exportAction => 'Esporta';

  @override
  String exportFailed(String message) {
    return 'Esportazione non riuscita: $message';
  }

  @override
  String get widgetAdd => 'Aggiungi transazione';

  @override
  String get agree => 'Accetto';

  @override
  String get send => 'Invia';

  @override
  String get skip => 'Salta';

  @override
  String get viewPlans => 'Vedi piani';

  @override
  String get aiUnavailable =>
      'Questa funzione non è disponibile. Controlla la connessione e riprova più tardi.';

  @override
  String get aiNeedsPremium =>
      'La scansione degli scontrini e l\'assistente IA richiedono il piano Premium.';

  @override
  String get aiConsentTitle => 'Inviare dati a un servizio IA';

  @override
  String get aiConsentBody =>
      'Per usare questa funzione, l\'app invia le foto degli scontrini che scansioni, le tue domande e i relativi dati del tuo registro (importi, categorie, note, nomi dei portafogli, nomi delle persone a cui devi o presti denaro) al servizio di IA Claude gestito da Anthropic negli Stati Uniti.\n\nIl server dell\'app non conserva la conversazione. Anthropic può conservare i dati fino a 30 giorni.\n\nPuoi disattivarla in qualsiasi momento nelle Impostazioni.';

  @override
  String get aiConsentSetting => 'Invia dati all\'IA';

  @override
  String get aiConsentOn => 'Consentito';

  @override
  String get aiConsentOff => 'Non consentito';

  @override
  String get aiConsentRevoke =>
      'La scansione degli scontrini e l\'assistente smettono di funzionare finché non accetti di nuovo.';

  @override
  String get turnOff => 'Disattiva';

  @override
  String get scanReceipt => 'Scansiona scontrino';

  @override
  String get readingReceipt => 'Lettura dello scontrino...';

  @override
  String get receiptNoAmount =>
      'L\'importo sullo scontrino non è leggibile. Inseriscilo tu.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Lo scontrino è in $currency ma non hai un portafoglio in $currency. L\'importo originale è nella nota; inserisci l\'importo convertito.';
  }

  @override
  String get assistant => 'Assistente IA';

  @override
  String get assistantIntro =>
      'Chiedi delle tue spese con parole semplici. L\'assistente legge soltanto il tuo registro: non aggiunge né modifica mai nulla.';

  @override
  String get assistantSampleTop => 'In cosa ho speso di più questo mese?';

  @override
  String get assistantSampleCompare =>
      'Dove sto spendendo più del mese scorso?';

  @override
  String get assistantSampleBudget => 'Quali budget stanno per finire?';

  @override
  String get assistantHint => 'Scrivi una domanda';

  @override
  String get assistantThinking => 'Sto guardando il tuo registro...';

  @override
  String get assistantDisclaimer =>
      'L\'IA può sbagliare. Ricontrolla le cifre importanti.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domande rimaste',
      one: '$count domanda rimasta',
    );
    return '$_temp0 per oggi.';
  }

  @override
  String get bankInbox => 'Transazioni bancarie';

  @override
  String bankItemsWaiting(int count) {
    return 'Transazioni bancarie da controllare: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Niente da controllare. Quando la banca segnala denaro in entrata o in uscita, compare qui perché tu lo confermi.';

  @override
  String get bankRecord => 'Registra';

  @override
  String get bankMaybeRecorded =>
      'Il tuo registro ha già lo stesso importo in questo giorno.';

  @override
  String get bankNeedsVndWallet =>
      'Ti serve un portafoglio in VND non ancora collegato.';

  @override
  String get bankReadTitle => 'Leggi le notifiche della banca';

  @override
  String get bankReadSubtitle => 'Elaborate su questo dispositivo';

  @override
  String get bankReadDisclosure =>
      'L\'app leggerà le notifiche delle app bancarie e dei portafogli elettronici per trovare il denaro in entrata e in uscita, anche quando l\'app è chiusa.\n\nLe notifiche restano su questo dispositivo e non vengono mai inviate al server. L\'app non conserva le notifiche con codici OTP e ignora le altre app.\n\nNella prossima schermata, attiva questa app nell\'elenco di Android.';

  @override
  String get bankReadOffTitle => 'Smetti di leggere le notifiche';

  @override
  String get bankReadOffBody =>
      'Le voci ricavate dalle notifiche e non ancora registrate verranno eliminate. Le transazioni registrate restano.';

  @override
  String get bankLinks => 'Collegamenti bancari';

  @override
  String get bankLinksSubtitle => 'Ricevi transazioni tramite SePay';

  @override
  String get bankLinkIntro =>
      'SePay è un servizio che segue le variazioni del saldo. Apri un account e colleghi lì la tua banca. Questa app non chiede né vede mai la password della tua banca.';

  @override
  String get bankLinkAdd => 'Collega un portafoglio';

  @override
  String get bankLinkPickWallet => 'Portafoglio per il conto bancario';

  @override
  String get bankLinkWaiting => 'Ancora nessuna transazione ricevuta';

  @override
  String bankLinkLast(String date) {
    return 'Ultima ricezione: $date';
  }

  @override
  String get bankLinkNewKey => 'Nuova chiave';

  @override
  String get bankLinkNewKeyConfirm =>
      'La vecchia chiave smette di funzionare. Incolla la nuova chiave in SePay per continuare a ricevere transazioni.';

  @override
  String get bankLinkRemove => 'Scollega';

  @override
  String get bankLinkRemoveConfirm =>
      'Le voci di questo portafoglio non ancora registrate verranno rimosse. Le transazioni registrate restano.';

  @override
  String get bankLinkStep1 =>
      'Crea un account su sepay.vn e aggiungi il tuo conto bancario.';

  @override
  String get bankLinkStep2 =>
      'Apri WebHooks, aggiungi un webhook e scegli sia denaro in entrata sia denaro in uscita.';

  @override
  String get bankLinkStep3 =>
      'Incolla l\'indirizzo qui sotto come URL da chiamare.';

  @override
  String get bankLinkStep4 =>
      'Scegli l\'autenticazione API Key e incolla la chiave qui sotto.';

  @override
  String get bankLinkUrl => 'Indirizzo del webhook';

  @override
  String get bankLinkKey => 'Chiave';

  @override
  String get bankLinkKeyOnce =>
      'La chiave viene mostrata una sola volta. Chi la possiede può inviare voci false al tuo elenco da controllare, quindi tienila segreta.';

  @override
  String get bankNeedsWallet =>
      'Ti serve un portafoglio in VND per registrarla.';

  @override
  String get errorUnexpected => 'Qualcosa è andato storto. Riprova.';

  @override
  String get errorTimeout =>
      'Il server ha impiegato troppo a rispondere. Controlla la connessione e riprova.';

  @override
  String get errorOffline =>
      'Impossibile raggiungere il server. Controlla la connessione e riprova.';

  @override
  String get errorCancelled => 'La richiesta è stata annullata.';

  @override
  String get errorInsecure => 'La connessione al server non è sicura.';

  @override
  String get errorDeviceLimit =>
      'Hai raggiunto il limite di dispositivi del tuo piano.';

  @override
  String get errorBadRequest => 'Alcune informazioni non sono valide.';

  @override
  String get errorSessionExpired => 'La sessione è scaduta. Accedi di nuovo.';

  @override
  String get errorForbidden => 'Non hai l\'autorizzazione per farlo.';

  @override
  String get errorNotFound => 'Nessun risultato trovato.';

  @override
  String get errorConflict => 'Esiste già.';

  @override
  String get errorServer => 'Il server ha un problema. Riprova più tardi.';

  @override
  String get typeDebt => 'Prestito';

  @override
  String get typeTransferOut => 'Trasferimento in uscita';

  @override
  String get typeTransferIn => 'Trasferimento in entrata';

  @override
  String get transferInTitle => 'Trasferimento ricevuto';

  @override
  String transferTo(String wallet) {
    return 'A $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Da $wallet';
  }

  @override
  String get periodFuture => 'In arrivo';

  @override
  String get periodThisQuarter => 'Questo trimestre';

  @override
  String get periodLastQuarter => 'Trimestre scorso';

  @override
  String get periodLastYear => 'Anno scorso';

  @override
  String get modeDay => 'Per giorno';

  @override
  String get modeWeek => 'Per settimana';

  @override
  String get modeMonth => 'Per mese';

  @override
  String get modeQuarter => 'Per trimestre';

  @override
  String get modeYear => 'Per anno';

  @override
  String get modeCustom => 'Intervallo personalizzato';

  @override
  String get periodAll => 'Sempre';

  @override
  String get freqDaily => 'Ogni giorno';

  @override
  String get freqWeekly => 'Ogni settimana';

  @override
  String get freqBiweekly => 'Ogni due settimane';

  @override
  String get freqMonthly => 'Ogni mese';

  @override
  String get freqQuarterly => 'Ogni trimestre';

  @override
  String get freqYearly => 'Ogni anno';

  @override
  String get reminderTypeGoal => 'Obiettivo';

  @override
  String get unknownDevice => 'Dispositivo senza nome';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni fa',
      one: '$count giorno fa',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi fa',
      one: '$count mese fa',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Conto bancario';

  @override
  String get walletTypeSavingsLabel => 'Risparmi';

  @override
  String get allWalletsScope => 'Tutti i portafogli';

  @override
  String get transactionsLoadFailed => 'Impossibile caricare le transazioni';

  @override
  String get notificationChannel => 'Notifiche';

  @override
  String get notificationsTitle => 'Notifiche';

  @override
  String get noNotificationsYet => 'Ancora nessuna notifica';

  @override
  String get notificationsExplanation =>
      'Qui compariranno promemoria, bollette, budget e modifiche nei portafogli condivisi.';

  @override
  String get couldNotLoadNotifications => 'Impossibile caricare le notifiche';

  @override
  String get unreadLabel => 'Non letta';

  @override
  String get csvType => 'Tipo';

  @override
  String get csvCurrency => 'Valuta';

  @override
  String get importBadDate => 'Impossibile leggere la data';

  @override
  String get importBadAmount => 'Impossibile leggere l\'importo';

  @override
  String get importZeroAmount => 'L\'importo è 0';

  @override
  String get importAmountTooLarge => 'L\'importo è troppo grande';

  @override
  String get importEmptyFile => 'Il file è vuoto.';

  @override
  String get importFileTooLarge =>
      'Il file è troppo grande (massimo 10 MB). Dividilo in file più piccoli.';

  @override
  String get importNoData => 'Il file non contiene dati.';

  @override
  String get importBadEncoding =>
      'Impossibile leggere il testo di questo file. Salvalo di nuovo come .xlsx o “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'I vecchi file Excel (.xls) e quelli protetti da password non si possono leggere. Apri il file in Excel e salvalo come .xlsx o .csv.';

  @override
  String get importBadExcel =>
      'Impossibile leggere questo file Excel. Aprilo in Excel e salvalo di nuovo.';

  @override
  String get importExcelTooLarge =>
      'Il file Excel è troppo grande. Dividilo in file più piccoli.';

  @override
  String get importExcelNoData => 'Il file Excel non contiene dati.';

  @override
  String importColumn(int number) {
    return 'Colonna $number';
  }

  @override
  String get uncategorized => 'Senza categoria';

  @override
  String get importBalanceNote => 'Correzione del saldo per file importato';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from non può essere importato in un portafoglio in $to';
  }

  @override
  String get categoryInUse =>
      'Questa categoria è in uso, quindi non può essere eliminata. Puoi invece nasconderla.';

  @override
  String get categoryPendingSync =>
      'Alcune transazioni di questa categoria non sono ancora state caricate. Controlla la connessione e riprova.';

  @override
  String get googleNotConfigured =>
      'L\'accesso con Google non è configurato sul web.';

  @override
  String get googleNoToken =>
      'Google non ha confermato la tua identità. Riprova.';

  @override
  String get reminderNotFound => 'Promemoria non trovato.';

  @override
  String get recurringNeedsWallet =>
      'Scegli un portafoglio per la transazione ricorrente.';

  @override
  String get recurringNotFound => 'Transazione ricorrente non trovata.';

  @override
  String get walletNotFound =>
      'Questo portafoglio non è su questo dispositivo.';

  @override
  String get budgetNotFound => 'Questo budget non è su questo dispositivo.';

  @override
  String get perkWallets => 'Portafogli';

  @override
  String get perkDevices => 'Dispositivi';

  @override
  String get perkCategories => 'Crea le tue categorie di spesa';

  @override
  String get perkAi => 'Scansione scontrini e assistente IA';

  @override
  String get upgradeToPremium => 'Passa a Premium';

  @override
  String get premiumPlan => 'Piano Premium';

  @override
  String get purchaseFailed =>
      'Non è stato possibile completare l\'acquisto. Se non ti è stato addebitato nulla, riprova.';

  @override
  String get purchasePending =>
      'Google Play è in attesa del pagamento. Il piano si attiverà appena sarà completato.';

  @override
  String get purchaseNotConfirmed =>
      'Impossibile raggiungere il server. Se hai già pagato, il piano si attiverà quando tornerai online.';

  @override
  String get noPurchaseToRestore =>
      'Nessun piano acquistato trovato per questo account Google.';

  @override
  String get subscribePlan => 'Abbonati';

  @override
  String pricePerMonth(String price) {
    return '$price al mese';
  }

  @override
  String pricePerYear(String price) {
    return '$price all\'anno';
  }

  @override
  String get planAutoRenews =>
      'Il piano si rinnova automaticamente tramite Google Play finché non lo annulli. Puoi annullarlo in qualsiasi momento su Google Play.';

  @override
  String get restorePurchase => 'Ripristina acquisto';

  @override
  String get manageInGooglePlay => 'Gestisci il piano su Google Play';

  @override
  String get changePlan => 'Cambia piano';

  @override
  String get changePlanNote =>
      'Google Play addebita subito il nuovo piano e vi aggiunge il tempo rimasto di quello attuale. Il piano attuale non si rinnoverà più.';

  @override
  String get planOnOtherGoogleAccount =>
      'Il tuo piano attuale non è su questo account Google. Passa all’account Google con cui l’hai acquistato e riprova.';

  @override
  String get deleteAccountKeepsPlan =>
      'Eliminare l\'account non annulla il piano su Google Play. Annullalo prima lì per non ricevere altri addebiti.';
}
