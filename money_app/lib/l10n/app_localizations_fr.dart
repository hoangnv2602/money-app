// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Bon retour';

  @override
  String get loginCreateAccount => 'Créez un nouveau compte';

  @override
  String get loginSubtitleLogin => 'Connectez-vous pour gérer vos finances';

  @override
  String get loginSubtitleRegister => 'Inscrivez-vous pour commencer';

  @override
  String get fullName => 'Nom complet';

  @override
  String get pleaseEnterFullName => 'Saisissez votre nom complet';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Saisissez votre e-mail';

  @override
  String get pleaseEnterValidEmail => 'Saisissez un e-mail valide';

  @override
  String get password => 'Mot de passe';

  @override
  String get pleaseEnterPassword => 'Saisissez votre mot de passe';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit comporter au moins 6 caractères';

  @override
  String get login => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get or => 'Ou';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get noAccountYetRegister => 'Pas de compte ? Inscrivez-vous';

  @override
  String get alreadyHaveAccountLogin => 'Déjà un compte ? Connectez-vous';

  @override
  String get language => 'Langue';

  @override
  String get chooseLanguage => 'Choisir la langue';

  @override
  String get chooseWallet => 'Choisir un portefeuille';

  @override
  String get noWalletsYetCreateOne =>
      'Aucun portefeuille. Créez-en un d’abord !';

  @override
  String get note => 'Note';

  @override
  String get enterNote => 'Saisir une note';

  @override
  String get chooseCategory => 'Choisir une catégorie';

  @override
  String get tabExpense => 'Dépense';

  @override
  String get tabIncome => 'Revenu';

  @override
  String get tabDebt => 'Dette';

  @override
  String get otherGroup => 'Autre';

  @override
  String get noCategoriesForThisType =>
      'Aucune catégorie de ce type pour l’instant';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Aucune catégorie ne correspond à « $keyword »';
  }

  @override
  String get search => 'Rechercher';

  @override
  String get account => 'Compte';

  @override
  String get reload => 'Actualiser';

  @override
  String get manageAccount => 'Gérer le compte';

  @override
  String get savingsGoals => 'Objectifs d’épargne';

  @override
  String get reminders => 'Rappels';

  @override
  String get loggedInDevices => 'Appareils connectés';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get theme => 'Thème';

  @override
  String get themeLight => 'Clair';

  @override
  String get support => 'Assistance';

  @override
  String get aboutUs => 'À propos';

  @override
  String get logout => 'Se déconnecter';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get defaultUserName => 'Utilisateur';

  @override
  String get freeAccountUpgrade => 'Compte gratuit';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · jusqu’au $until';
  }

  @override
  String get myWallets => 'Mes portefeuilles';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portefeuilles',
      one: '$count portefeuille',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informations du compte';

  @override
  String fullNameValue(String name) {
    return 'Nom complet : $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail : $email';
  }

  @override
  String get close => 'Fermer';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPasswordMinLength =>
      'Nouveau mot de passe (6 caractères minimum)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Après le changement, vous pourrez déconnecter les autres appareils connectés.';

  @override
  String get logoutAllDevicesTitle => 'Déconnecter les autres appareils ?';

  @override
  String get logoutAllDevicesQuestion =>
      'Voulez-vous déconnecter tous les autres appareils actuellement connectés ?';

  @override
  String get keepAllDevicesLoggedIn => 'Non, les garder';

  @override
  String get logoutAllDevicesConfirm => 'Tout déconnecter';

  @override
  String get cancel => 'Annuler';

  @override
  String get change => 'Changer';

  @override
  String get logoutConfirmMessage => 'Se déconnecter de cet appareil ?';

  @override
  String get registerTitle => 'S’inscrire';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get pleaseConfirmPassword => 'Confirmez votre mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get navOverview => 'Aperçu';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudget => 'Budget';

  @override
  String get navTransactionSingular => 'Transaction';

  @override
  String get transfer => 'Virement';

  @override
  String get recurringShort => 'Récurrent';

  @override
  String get addNew => 'Ajouter';

  @override
  String get couldNotLoadOverview =>
      'Impossible de charger les données de l’aperçu';

  @override
  String get retry => 'Réessayer';

  @override
  String get totalBalance => 'Solde total';

  @override
  String totalBalanceExcluding(int count) {
    return 'Solde total (hors $count portefeuilles masqués)';
  }

  @override
  String get totalBalanceHelpText =>
      'Ceci est le solde total de tous vos portefeuilles.';

  @override
  String viewAllCount(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String get noWalletsYet => 'Aucun portefeuille pour l’instant';

  @override
  String get notEnoughDataThisMonth =>
      'Pas assez de données pour analyser ce mois';

  @override
  String get totalExpense => 'Total des dépenses';

  @override
  String totalSpentValue(String amount) {
    return 'Total dépensé : $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Mois $month/$year';
  }

  @override
  String get average => 'Moyenne';

  @override
  String perDayValue(String amount) {
    return '$amount/jour';
  }

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get noPreviousMonthToCompare => 'aucun mois précédent à comparer';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent % par rapport au mois dernier';
  }

  @override
  String get spendingInsight => 'Analyse du mois';

  @override
  String get previousPeriod => 'Période précédente';

  @override
  String get nextPeriod => 'Période suivante';

  @override
  String get choosePeriod => 'Choisir une période';

  @override
  String get spendingInsightHelpText =>
      'La catégorie où vous dépensez le plus ce mois-ci, votre dépense quotidienne moyenne et une comparaison avec le mois dernier.';

  @override
  String get reportThisMonth => 'Rapport du mois';

  @override
  String reportForMonth(int month, int year) {
    return 'Rapport de $month/$year';
  }

  @override
  String get viewReport => 'Voir le rapport';

  @override
  String get totalSpentLabel => 'Total dépensé';

  @override
  String get totalIncome => 'Total des revenus';

  @override
  String get reportPageTitle => 'Rapport';

  @override
  String get netIncomeLabel => 'Revenu net';

  @override
  String get viewDetailsAction => 'Voir les détails';

  @override
  String get netIncomeDetailTitle => 'Détails du revenu net';

  @override
  String get expenseDetailTitle => 'Détails des dépenses';

  @override
  String get incomeDetailTitle => 'Détails des revenus';

  @override
  String reportExcludedNote(int count) {
    return 'Le solde ne comprend pas $count portefeuille(s) exclu(s) du total. Les revenus et dépenses couvrent toujours tous les portefeuilles.';
  }

  @override
  String get incomeShortLabel => 'Revenu';

  @override
  String get expenseShortLabel => 'Dépense';

  @override
  String get reportByGroupLabel => 'Rapport par groupe';

  @override
  String get viewGroupReportAction => 'Voir le rapport par groupe';

  @override
  String get debtLabel => 'Dette';

  @override
  String get lendLabel => 'Prêts';

  @override
  String get otherShortLabel => 'Autre';

  @override
  String get chooseWalletScopeTitle => 'Choisir le périmètre';

  @override
  String get reportHelpMessage =>
      'Les chiffres proviennent des transactions enregistrées sur cet appareil, pour la période et les portefeuilles choisis ci-dessus. L’argent emprunté compte comme un revenu, et les prêts et remboursements comme des dépenses, car ils modifient le solde réel du portefeuille.';

  @override
  String get noDataForPeriod =>
      'Aucune transaction enregistrée pour cette période';

  @override
  String get chooseGroupLabel => 'Choisir un groupe';

  @override
  String get chooseGroupToViewReport =>
      'Choisissez un groupe pour voir son rapport';

  @override
  String get dailyAverageLabel => 'Moyenne quotidienne';

  @override
  String get compareToThreeMonthsAvgLabel => 'Comparer à la moyenne sur 3 mois';

  @override
  String get showAction => 'Afficher';

  @override
  String get hideAction => 'Masquer';

  @override
  String get detailsTabLabel => 'Détails';

  @override
  String get trendTabLabel => 'Tendance';

  @override
  String get transactionListLink => 'Liste des transactions';

  @override
  String get overspent => 'Trop dépensé';

  @override
  String get remainingThisMonth => 'Restant ce mois-ci';

  @override
  String get noIncomeRecordedThisMonth => 'Aucun revenu enregistré ce mois-ci';

  @override
  String percentOfIncomeSpent(String percent) {
    return '$percent % des revenus dépensés';
  }

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get goals => 'Objectifs';

  @override
  String get proPlan => 'Offre Pro';

  @override
  String get recentTransactions => 'Transactions récentes';

  @override
  String get viewAll => 'Tout voir';

  @override
  String get noTransactionsYet => 'Aucune transaction pour l’instant';

  @override
  String get topSpending => 'Principales dépenses';

  @override
  String get noExpensesThisMonth => 'Aucune dépense enregistrée ce mois-ci';

  @override
  String get countedTowardTotal => 'Comptés dans le total';

  @override
  String get notCountedTowardTotal => 'Non comptés dans le total';

  @override
  String get done => 'Terminé';

  @override
  String get edit => 'Modifier';

  @override
  String get grandTotal => 'Total général';

  @override
  String get grandTotalHelpText =>
      'Le solde total des portefeuilles comptés dans le total, hors ceux que vous avez exclus. Les portefeuilles en devises étrangères s’affichent à part, car l’app ne convertit pas les devises.';

  @override
  String get addWallet => 'Ajouter un portefeuille';

  @override
  String get linkService => 'Associer un service';

  @override
  String deleteWalletTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteWalletMessage =>
      'Toutes les transactions de ce portefeuille seront supprimées avec lui et ne pourront pas être restaurées. Les virements déjà envoyés vers d’autres portefeuilles y restent.';

  @override
  String get delete => 'Supprimer';

  @override
  String get addWalletTitle => 'Ajouter un portefeuille';

  @override
  String get chooseWalletType => 'Choisir le type de portefeuille';

  @override
  String get walletTypeCash => 'Espèces';

  @override
  String get walletTypeCashSubtitle => 'Argent liquide';

  @override
  String get walletTypeBank => 'Banque';

  @override
  String get walletTypeBankSubtitle => 'Compte bancaire, carte bancaire';

  @override
  String get walletTypeEWallet => 'Portefeuille électronique';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Portefeuille d’épargne';

  @override
  String get walletTypeSavingsSubtitle => 'Argent mis de côté';

  @override
  String get later => 'Plus tard';

  @override
  String get currencyLabel => 'Devise';

  @override
  String get currencyListLoadError =>
      'Impossible de charger la liste des devises. Vérifiez votre connexion et réessayez.';

  @override
  String get linkedBank => 'Banque associée';

  @override
  String get notLinked => 'Non associé';

  @override
  String get noNoteYet => 'Aucune note pour l’instant';

  @override
  String get excludeFromTotal => 'Exclure du total';

  @override
  String get excludeFromTotalHelpText =>
      'Exclure ce portefeuille du solde total affiché sur l’écran d’accueil';

  @override
  String get action => 'Action';

  @override
  String get transferToAnotherWallet => 'Virer vers un autre portefeuille';

  @override
  String get deleteWallet => 'Supprimer le portefeuille';

  @override
  String get currencyVnd => 'Dong vietnamien';

  @override
  String get currencyUsd => 'Dollar américain';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Impossible de charger les objectifs';

  @override
  String get addGoal => 'Ajouter un objectif';

  @override
  String get noGoalsYet => 'Aucun objectif pour l’instant';

  @override
  String get goalExplanation =>
      'Un objectif est un portefeuille d’épargne avec un montant cible : il suffit d’y mettre de l’argent pour que l’objectif progresse automatiquement.';

  @override
  String get createGoal => 'Créer un objectif';

  @override
  String get goalReached => 'Objectif atteint 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'il manque $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0 de retard';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '$days jour restant',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'il faut $amount/mois';
  }

  @override
  String get goalStatusCompleted => 'Atteints';

  @override
  String get goalStatusOverdue => 'En retard';

  @override
  String get goalStatusInProgress => 'En cours';

  @override
  String get editWallet => 'Modifier le portefeuille';

  @override
  String addWalletTypeTitle(String type) {
    return 'Ajouter $type';
  }

  @override
  String get walletName => 'Nom du portefeuille';

  @override
  String get walletNameHint => 'ex. : Espèces';

  @override
  String get currentAmount => 'Montant actuel';

  @override
  String get initialBalance => 'Solde initial';

  @override
  String get chooseBank => 'Choisir une banque';

  @override
  String get goalTarget => 'Cible';

  @override
  String get endDate => 'Date de fin';

  @override
  String get noDeadlineSet => 'Aucune échéance';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Exclure ce portefeuille du solde total';

  @override
  String get save => 'Enregistrer';

  @override
  String get keypadDone => 'OK';

  @override
  String get needAtLeastTwoWallets =>
      'Il vous faut au moins 2 portefeuilles pour virer de l’argent.\nCréez d’abord un autre portefeuille.';

  @override
  String get fromWallet => 'Du portefeuille';

  @override
  String get transferFromWalletTitle => 'Virer depuis le portefeuille';

  @override
  String get toWallet => 'Vers le portefeuille';

  @override
  String get transferToWalletTitle => 'Virer vers le portefeuille';

  @override
  String get transferAmount => 'Montant à virer';

  @override
  String get receivedAmount => 'Montant reçu';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Les deux portefeuilles utilisent des devises différentes ($from → $to), vous devez donc saisir le montant réellement reçu.';
  }

  @override
  String get transferDate => 'Date du virement';

  @override
  String get afterTransfer => 'Après le virement';

  @override
  String get balanceAdjustmentTitle => 'Ajuster le solde';

  @override
  String get currentBalanceLabel => 'Solde actuel';

  @override
  String get actualBalanceLabel => 'Solde réel';

  @override
  String get chooseWalletToAdjustTitle =>
      'Choisissez un portefeuille à ajuster';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Le solde correspond déjà, aucun ajustement nécessaire.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Le solde augmentera de $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Le solde diminuera de $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Solde ajusté';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Impossible d’ajuster le solde : $message';
  }

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get deleteTransactionAction => 'Supprimer la transaction';

  @override
  String get deleteTransferConfirmMessage =>
      'Supprimer ce virement ? Les deux côtés seront supprimés dans les deux portefeuilles.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Supprimer « $title » ? Le solde du portefeuille sera recalculé.';
  }

  @override
  String get editTransaction => 'Modifier la transaction';

  @override
  String get addTransaction => 'Ajouter une transaction';

  @override
  String get chooseAccount => 'Choisir un compte';

  @override
  String get amount => 'Montant';

  @override
  String get category => 'Catégorie';

  @override
  String get allWallets => 'Tous les portefeuilles';

  @override
  String get selectedWalletFallback => 'Portefeuille sélectionné';

  @override
  String get searchTransactionsTooltip => 'Rechercher des transactions';

  @override
  String get searchByNameNoteCategoryHint =>
      'Rechercher par nom, note, catégorie';

  @override
  String get closeSearchTooltip => 'Fermer la recherche';

  @override
  String get optionsTooltip => 'Options';

  @override
  String get fromDate => 'Date de début';

  @override
  String get toDate => 'Date de fin';

  @override
  String get moneyIn => 'Entrées';

  @override
  String get moneyOut => 'Sorties';

  @override
  String get walletTransferRow => 'Virement entre portefeuilles';

  @override
  String get transferMovedInsideTooltip =>
      'Argent déplacé entre vos propres portefeuilles.\nCe n’est ni un revenu ni une dépense, donc il n’est pas compté dans les deux lignes ci-dessus.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Argent viré depuis un autre de vos portefeuilles.\nCe n’est ni un revenu ni une dépense, donc il n’est pas compté dans les deux lignes ci-dessus.';

  @override
  String get balanceAdjustmentRow => 'Ajustement du solde';

  @override
  String get balanceAdjustmentTooltip =>
      'Le solde du portefeuille a été corrigé pour correspondre à la réalité.\nCe n’est ni un revenu ni une dépense, donc il n’est pas compté dans les deux lignes ci-dessus.';

  @override
  String get viewByGroupMenuItem => 'Voir par groupe';

  @override
  String get bulkDeleteMenuItem => 'Supprimer plusieurs transactions';

  @override
  String get adjustBalanceMenuItem => 'Ajuster le solde';

  @override
  String get syncWalletMenuItem => 'Synchroniser le portefeuille';

  @override
  String get syncWalletSuccessLog => 'Synchronisé';

  @override
  String syncWalletFailedLog(String message) {
    return 'Échec de la synchronisation : $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Sélection : $count';
  }

  @override
  String get cancelSelectionTooltip => 'Annuler la sélection';

  @override
  String get deleteSelectedAction => 'Supprimer';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '$count transaction',
    );
    return 'Supprimer $_temp0 ?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Les soldes des portefeuilles seront recalculés. Si un virement est sélectionné, son autre côté dans l’autre portefeuille sera aussi supprimé.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Impossible de supprimer $failed/$total transactions : $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions supprimées',
      one: '$count transaction supprimée',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Sélection multiple';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Aucune transaction chargée ne correspond à « $keyword »';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Transactions chargées correspondant à « $keyword » : $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Seules les transactions en $currency sont comptées. Les portefeuilles en $walletNames ne sont pas ajoutés ici.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Solde en $name';
  }

  @override
  String get balanceLabel => 'Solde';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portefeuilles masqués',
      one: '$count portefeuille masqué',
    );
    return 'Solde (y compris $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Impossible de charger les transactions';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Aucune transaction dans « $period »';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Aucune transaction ne correspond à « $keyword »';
  }

  @override
  String transferToWalletName(String name) {
    return 'Vers $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'De $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Toutes les transactions sont affichées ($count)';
  }

  @override
  String get noWalletsShort => 'Aucun portefeuille pour l’instant';

  @override
  String get allWalletsSubtitle =>
      'Regrouper les transactions de tous vos portefeuilles';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String monthSlashYear(int month, int year) {
    return 'Mois $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Impossible de charger les budgets';

  @override
  String get noBudgetsYet => 'Aucun budget pour l’instant';

  @override
  String get createBudgetToTrackSpending =>
      'Créez un budget pour suivre vos dépenses';

  @override
  String get createBudget => 'Créer un budget';

  @override
  String get spentLabel => 'Dépensé';

  @override
  String get overLimit => 'Dépassé';

  @override
  String get remaining => 'Restant';

  @override
  String get deleteBudgetTitle => 'Supprimer le budget';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Supprimer la limite « $name » ?';
  }

  @override
  String get overallTotal => 'Total global';

  @override
  String get editBudget => 'Modifier le budget';

  @override
  String get addBudget => 'Ajouter un budget';

  @override
  String get lockedFieldsNote =>
      'La catégorie et la période ne peuvent pas être modifiées après la création. Pour les changer, supprimez ce budget et créez-en un nouveau.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Un budget global couvre déjà la période $range. Modifiez-le au lieu d’en créer un nouveau.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Un budget pour la catégorie $category chevauche déjà la période $range.';
  }

  @override
  String get budgetCalculationTitle => 'Comment le budget est calculé';

  @override
  String get budgetCalculationExplanation =>
      'Le montant dépensé ne compte que les dépenses de la période exacte, dans les portefeuilles de la même devise. Les transactions enregistrées à l’avance pour la période suivante ne sont pas encore comptées. Chaque catégorie ne peut avoir qu’un budget par période, et les périodes ne peuvent pas se chevaucher.';

  @override
  String get periodTypeLabel => 'Type de période';

  @override
  String get choosePeriodType => 'Choisir le type de période';

  @override
  String get periodTypeDay => 'Jour';

  @override
  String get periodTypeWeek => 'Semaine';

  @override
  String get periodTypeMonth => 'Mois';

  @override
  String get periodTypeQuarter => 'Trimestre';

  @override
  String get periodTypeYear => 'Année';

  @override
  String get periodTypeAll => 'Tout';

  @override
  String get periodTypeCustom => 'Personnalisé';

  @override
  String get timeRangeSheetTitle => 'Intervalle';

  @override
  String get periodAppliedLabel => 'Période appliquée';

  @override
  String get customStartDateLabel => 'Du';

  @override
  String get customEndDateLabel => 'Au';

  @override
  String get repeatBudgetLabel => 'Répéter';

  @override
  String get repeatBudgetHelpText =>
      'À la fin de cette période, la suivante est créée automatiquement avec la même durée et la même limite.';

  @override
  String get editRecurringTransactionTitle =>
      'Modifier la transaction récurrente';

  @override
  String get recurringTransactionTitle => 'Transaction récurrente';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get walletLabel => 'Portefeuille';

  @override
  String get loadingEllipsis => 'Chargement...';

  @override
  String get repeatLabel => 'Répéter';

  @override
  String get startFrom => 'Commence le';

  @override
  String get endLabel => 'Se termine';

  @override
  String get noLimit => 'Sans limite';

  @override
  String get dayOfMonthLabel => 'Jour du mois';

  @override
  String followStartDate(int day) {
    return 'Identique à la date de début ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Jour $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' le $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, enregistre automatiquement $amount ($category) dans le portefeuille $wallet.';
  }

  @override
  String get couldNotLoadList => 'Impossible de charger la liste';

  @override
  String get addRule => 'Ajouter une règle';

  @override
  String get noRecurringTransactionsYet =>
      'Aucune transaction récurrente pour l’instant';

  @override
  String get recurringTransactionExplanation =>
      'Créez des règles pour ce qui revient régulièrement, comme le loyer, le salaire ou les abonnements : l’app enregistrera la transaction automatiquement à l’échéance.';

  @override
  String nextOccurrence(String date) {
    return 'Prochaine : $date';
  }

  @override
  String get paused => 'En pause';

  @override
  String get holdToDelete => 'Maintenir pour supprimer';

  @override
  String get deleteRuleTitle => 'Supprimer la règle';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Supprimer « $description » ? Les transactions déjà générées sont conservées.';
  }

  @override
  String get editReminder => 'Modifier le rappel';

  @override
  String get newReminder => 'Nouveau rappel';

  @override
  String get whatToRemind => 'Objet du rappel';

  @override
  String get whatToRemindHint => 'Ex. : Payer le loyer';

  @override
  String get reminderTypeLabel => 'Type de rappel';

  @override
  String get typeBill => 'Facture';

  @override
  String get typeCustom => 'Personnalisé';

  @override
  String get reminderDateLabel => 'Date du rappel';

  @override
  String get reminderTimeLabel => 'Heure du rappel';

  @override
  String get relatedBudgetLabel => 'Budget associé';

  @override
  String get relatedGoalLabel => 'Objectif associé';

  @override
  String get notAttached => 'Aucune association';

  @override
  String get reminderHintText =>
      'Votre téléphone affichera une notification à l’heure du rappel, même hors ligne.';

  @override
  String get noBudgetsToAttach => 'Aucun budget à associer pour l’instant.';

  @override
  String get noGoalsToAttach => 'Aucun objectif à associer pour l’instant.';

  @override
  String get reminderHintWeb =>
      'La version web ne peut pas envoyer de notifications : consultez les Rappels pour voir ce qui arrive à échéance. Utilisez l’app mobile pour être averti à temps.';

  @override
  String get remindersTitle => 'Rappels';

  @override
  String get couldNotLoadReminders => 'Impossible de charger les rappels';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'À faire';

  @override
  String get doneSection => 'Terminé';

  @override
  String get addReminder => 'Ajouter un rappel';

  @override
  String get noRemindersYet => 'Aucun rappel pour l’instant';

  @override
  String get reminderListExplanation =>
      'Suivez ce qui arrive à échéance, comme le loyer, les dettes ou la révision de votre budget, pour ne rien oublier.';

  @override
  String get unmark => 'Décocher';

  @override
  String get markDone => 'Marquer comme fait';

  @override
  String get holdToDeleteMultiline => 'Maintenir pour\nsupprimer';

  @override
  String dueNow(String time) {
    return 'À faire maintenant : $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0 de retard : $time';
  }

  @override
  String todayAt(String time) {
    return 'Aujourd’hui $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Demain $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '$days jour restant',
    );
    return '$_temp0 : $time';
  }

  @override
  String get deleteReminderTitle => 'Supprimer le rappel';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get upgradePlanPageTitle => 'Changer d’offre';

  @override
  String get upgradeAccountHeading => 'Passer à une offre supérieure';

  @override
  String get inUse => 'En cours d’utilisation';

  @override
  String expiresOn(String date) {
    return 'Expire le $date';
  }

  @override
  String get logoutDeviceTooltip => 'Déconnecter cet appareil';

  @override
  String get logoutDeviceTitle => 'Déconnecter cet appareil ?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName sera déconnecté et devra se reconnecter.\n\nVos données ne sont pas affectées : portefeuilles, transactions et budgets restent sur le serveur.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Appareils utilisés : $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Vous avez atteint la limite. Déconnectez un appareil avant d’en ajouter un autre.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max portefeuilles',
      one: '$max portefeuille',
    );
    return 'L’offre gratuite permet jusqu’à $_temp0. Il vous faut Premium pour en créer plus.';
  }

  @override
  String get freePlanCategoryLimit =>
      'L’offre gratuite ne permet pas de créer des catégories de dépenses. Vous pouvez toujours utiliser celles par défaut.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'L’offre gratuite ne permet pas de créer des catégories de dépenses. Choisissez une catégorie par défaut pour : $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Le nombre maximal d’appareils dépend de votre abonnement.';

  @override
  String get deviceCalculationTitle => 'Comment les appareils sont comptés';

  @override
  String get deviceCalculationExplanation =>
      'Chaque appareil est compté une seule fois, même si vous vous y connectez plusieurs fois. Se déconnecter libère la place immédiatement. Réinstaller l’app compte comme un nouvel appareil.';

  @override
  String get noDevicesRecordedYet => 'Aucun appareil enregistré pour l’instant';

  @override
  String get pullToReloadHint =>
      'Tirez vers le bas pour actualiser. Si la liste reste vide, reconnectez-vous.';

  @override
  String get currentDeviceBadge => 'Cet appareil';

  @override
  String lastActive(String label) {
    return 'Actif : $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices appareils atteinte',
      one: '$maxDevices appareil atteinte',
    );
    return 'Limite de $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Choisissez un appareil à déconnecter, puis celui-ci sera connecté.';

  @override
  String get phoneNumberLabel => 'Numéro de téléphone';

  @override
  String get phoneNumberHint => 'Ex. : 0912345678';

  @override
  String get dateOfBirthLabel => 'Date de naissance';

  @override
  String get notSetYet => 'Non défini';

  @override
  String get addressLabel => 'Adresse';

  @override
  String get addressHint => 'Ex. : 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Convertir depuis une autre devise';

  @override
  String get convertCurrencyTitle => 'Convertir au taux de change';

  @override
  String get convertFromLabel => 'Du';

  @override
  String get convertAmountHint => 'Saisissez un montant';

  @override
  String get applyAction => 'Appliquer';

  @override
  String get checkRateAction => 'Voir le taux';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Converti depuis $amount à un taux de référence.';
  }

  @override
  String get convertHelperNote =>
      'Simple suggestion lors de la saisie du montant : elle n’est pas appliquée automatiquement aux soldes ni aux totaux.';

  @override
  String get insightWeekTitle => 'Cette semaine et la semaine dernière';

  @override
  String get insightMonthTitle => 'Ce mois-ci et le mois dernier';

  @override
  String get thisWeekLabel => 'Cette semaine';

  @override
  String get lastWeekLabel => 'Semaine dernière';

  @override
  String get thisMonthLabel => 'Ce mois-ci';

  @override
  String get noPreviousPeriodToCompare =>
      'Pas encore de données pour la période précédente';

  @override
  String get insightHelpText =>
      'Compare les entrées et sorties d’argent entre deux périodes consécutives. À titre indicatif : cela ne modifie ni les soldes ni les totaux enregistrés.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get displaySection => 'Affichage';

  @override
  String get systemSection => 'Système';

  @override
  String get databaseSection => 'Base de données';

  @override
  String get firstDayOfWeekLabel => 'Premier jour de la semaine';

  @override
  String get weekdayMonday => 'Lundi';

  @override
  String get weekdaySunday => 'Dimanche';

  @override
  String get moneyDisplayStyleLabel => 'Format des montants';

  @override
  String get moneyAbbreviateLabel => 'Abréger les grands montants';

  @override
  String get moneyShowCurrencyUnitLabel => 'Afficher la devise';

  @override
  String get moneyAlwaysShowDecimalsSection =>
      'Toujours afficher les décimales';

  @override
  String get moneyDecimalSeparatorSection => 'Séparateur décimal';

  @override
  String get moneyNegativeStyleSection => 'Style des nombres positifs/négatifs';

  @override
  String get moneyNegativeStyleDefault => 'Couleur par défaut';

  @override
  String get moneyNegativeStyleSign => 'Utiliser le signe +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Utiliser des parenthèses ( )';

  @override
  String get dateFormatLabel => 'Format de date';

  @override
  String get overviewDisplayModeLabel => 'Mode d’affichage de l’aperçu';

  @override
  String get chooseOverviewDisplayMode => 'Choisir le mode d’affichage';

  @override
  String get overviewModeMoneyInOut => 'Entrées/Sorties';

  @override
  String get overviewModeBalance => 'Solde d’ouverture/de clôture';

  @override
  String get openingBalanceLabel => 'Solde d’ouverture';

  @override
  String get closingBalanceLabel => 'Solde de clôture';

  @override
  String get todayAllowance => 'À dépenser aujourd’hui';

  @override
  String get todayAllowanceOver => 'Budget du mois dépassé';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '$days jour restant',
    );
    return 'D’après les budgets mensuels, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Limites mensuelles';

  @override
  String periodLimitTitle(String period) {
    return 'Limites : $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '$days jour restant',
    );
    return '$_temp0, $amount par jour';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '$days jour restant',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Mensuel';

  @override
  String get budgetGroupOther => 'Autres périodes';

  @override
  String budgetOverBy(String amount) {
    return 'Dépassé de $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Reste $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limite : $amount';
  }

  @override
  String get budgetProjected => 'Prévu';

  @override
  String get noBudgetsForFilter => 'Aucun budget pour ce type de période';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Il reste $left au budget $name, $after après ceci';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Il reste $left au budget $name, ceci le dépasse de $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Le budget $name est déjà dépassé de $over';
  }

  @override
  String get filterAll => 'Tout';

  @override
  String get filterExpense => 'Dépense';

  @override
  String get filterIncome => 'Revenu';

  @override
  String get filterDebt => 'Dette';

  @override
  String get filterTransfer => 'Virement';

  @override
  String get noTransactionsOfType =>
      'Aucune transaction de ce type sur cette période';

  @override
  String get moneyDifference => 'Différence';

  @override
  String get otherCategory => 'Autre';

  @override
  String get accountGroupMoney => 'Mon argent';

  @override
  String get accountGroupSecurity => 'Sécurité et paramètres';

  @override
  String get freePlanShort => 'Gratuit';

  @override
  String get yesterdayShort => 'Hier';

  @override
  String get todayShort => 'Aujourd’hui';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordTitle => 'Mot de passe oublié';

  @override
  String get forgotPasswordIntro =>
      'Saisissez l’e-mail utilisé lors de l’inscription. Nous vous enverrons un lien pour définir un nouveau mot de passe.';

  @override
  String get sendResetLink => 'Envoyer le lien';

  @override
  String get backToLogin => 'Retour à la connexion';

  @override
  String get resendResetLink => 'Rien reçu ? Renvoyer';

  @override
  String get resetLinkSentTitle => 'Consultez votre boîte de réception';

  @override
  String resetLinkSentMessage(String email) {
    return 'Si $email est inscrit, un lien de réinitialisation arrivera dans quelques minutes. Vérifiez aussi vos spams.';
  }

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteForever => 'Supprimer pour toujours';

  @override
  String get deleteAccountWarningTitle => 'Cette action est irréversible';

  @override
  String get deleteAccountWarning =>
      'Tous vos portefeuilles, transactions, budgets, objectifs, rappels et votre offre actuelle seront supprimés du serveur et de cet appareil. Exportez d’abord un CSV si vous voulez en garder une copie.';

  @override
  String get deleteAccountPasswordHint =>
      'Saisissez votre mot de passe pour confirmer';

  @override
  String get deleteAccountGoogleHint =>
      'Inscrit avec Google et sans mot de passe ?';

  @override
  String get confirmWithGoogle => 'Confirmer avec Google';

  @override
  String get deleteAccountConfirmTitle => 'Supprimer ce compte ?';

  @override
  String get deleteAccountConfirmMessage =>
      'Toutes les données sont supprimées immédiatement et ne peuvent pas être récupérées.';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get parentCategoryLabel => 'Catégorie parente';

  @override
  String get noParentCategory => 'Aucune';

  @override
  String get futureTransactionHint =>
      'Programmé : le solde ne change qu’à cette date.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Comprend les dépenses des sous-catégories : $names';
  }

  @override
  String get addCategory => 'Ajouter une catégorie';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get categoryNameHint => 'Nom de la catégorie';

  @override
  String get categoryGroupLabel => 'Groupe';

  @override
  String get chooseCategoryGroup => 'Choisissez un groupe';

  @override
  String get chooseIcon => 'Choisir une icône';

  @override
  String get iconGroupFamily => 'Famille';

  @override
  String get iconGroupMoney => 'Argent';

  @override
  String get iconLabel => 'Icône';

  @override
  String get myCategoriesSection => 'Les vôtres';

  @override
  String get systemCategoriesSection => 'Par défaut';

  @override
  String get noCustomCategories =>
      'Vous n’avez créé aucune catégorie. Touchez pour en ajouter une.';

  @override
  String get categoryHidden => 'Masquées';

  @override
  String get hideCategory => 'Masquer';

  @override
  String get showCategory => 'Réafficher';

  @override
  String deleteCategoryTitle(String name) {
    return 'Supprimer la catégorie $name ?';
  }

  @override
  String get deleteCategoryMessage =>
      'Vos transactions et budgets ne sont pas affectés. Une catégorie utilisée peut seulement être masquée, pas supprimée.';

  @override
  String get accountGroupInfo => 'Informations';

  @override
  String get contactUs => 'Nous contacter';

  @override
  String get registerAgreement =>
      'En créant un compte, vous acceptez les [Conditions d\'utilisation] et la [Politique de confidentialité].';

  @override
  String get termsOfUse => 'Conditions d\'utilisation';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get openSourceLicenses => 'Licences open source';

  @override
  String get aboutDescription =>
      'Suivez vos dépenses, portefeuilles, budgets et objectifs d’épargne.';

  @override
  String get faqCurrencyQ =>
      'Pourquoi mon portefeuille en USD n’est-il pas ajouté au total ?';

  @override
  String get faqCurrencyA =>
      'Chaque devise est comptée séparément et jamais convertie. Les taux changent chaque jour, un total combiné ne serait donc pas un vrai solde.';

  @override
  String get faqFutureQ =>
      'Les transactions futures comptent-elles dans mon budget ?';

  @override
  String get faqFutureA =>
      'Pas encore. Une transaction enregistrée à l’avance n’est comptée comme dépensée qu’à sa date.';

  @override
  String get faqAllowanceQ =>
      'Comment « À dépenser aujourd’hui » est-il calculé ?';

  @override
  String get faqAllowanceA =>
      'C’est ce qui reste de votre budget mensuel divisé par les jours restants, aujourd’hui compris. La carte est masquée si vous n’avez pas de budget mensuel.';

  @override
  String get faqOfflineQ => 'Puis-je utiliser l’app hors ligne ?';

  @override
  String get faqOfflineA =>
      'Oui pour les portefeuilles, transactions et budgets : ils sont envoyés dès que vous êtes de nouveau en ligne. Les catégories, rappels et transactions récurrentes nécessitent une connexion.';

  @override
  String get faqCategoryQ =>
      'Pourquoi ne puis-je pas supprimer une catégorie ?';

  @override
  String get faqCategoryA =>
      'Une catégorie utilisée par une transaction, un budget ou une règle récurrente peut seulement être masquée. Elle n’apparaît plus dans les choix, mais votre historique reste intact.';

  @override
  String get faqDeviceQ =>
      'Vais-je perdre mes données si je change de téléphone ?';

  @override
  String get faqDeviceA =>
      'Non. Connectez-vous avec le même compte et elles se téléchargent automatiquement. Ouvrez d’abord l’app en ligne sur votre ancien téléphone pour envoyer ce qui a été enregistré hors ligne.';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get plansComingSoonMessage =>
      'Ces offres sont encore en préparation et ne peuvent pas être achetées pour le moment. Tout ce qui est dans la version gratuite continue de fonctionner normalement.';

  @override
  String get transactionTypeLabel => 'Type de transaction';

  @override
  String get categoryTypeLabel => 'Type de catégorie';

  @override
  String get clearFilter => 'Effacer le filtre';

  @override
  String get shareWallet => 'Partager le portefeuille';

  @override
  String get inviteByEmail => 'Inviter par e-mail';

  @override
  String get shareWalletExplanation =>
      'Les personnes invitées doivent accepter avant de voir le portefeuille. Elles voient toutes ses transactions et les noms des catégories que vous avez créées. Vous seul pouvez modifier ou supprimer le portefeuille et inviter d’autres personnes.';

  @override
  String get shareWaiting => 'En attente d’acceptation';

  @override
  String get permissionView => 'Lecture seule';

  @override
  String get permissionWrite => 'Peut ajouter des transactions';

  @override
  String get permissionViewDescription =>
      'Peut voir le solde et les transactions, sans rien modifier.';

  @override
  String get permissionWriteDescription =>
      'Peut ajouter des transactions, et modifier ou supprimer celles qu’il ou elle a ajoutées.';

  @override
  String get removeMember => 'Retirer du portefeuille';

  @override
  String get cancelInvitation => 'Annuler l’invitation';

  @override
  String get shareEmptyTitle => 'Ce portefeuille n’est pas encore partagé';

  @override
  String get shareEmptyHint =>
      'Invitez quelqu’un par e-mail pour suivre ce portefeuille ensemble.';

  @override
  String get inviteEmailHint => 'E-mail de la personne à inviter';

  @override
  String get inviteExplanation =>
      'Cette personne recevra un e-mail et verra l’invitation dans l’app en se connectant avec ce même e-mail. Sans compte, elle la verra après s’être inscrite avec cet e-mail.';

  @override
  String get sendInvitation => 'Envoyer l’invitation';

  @override
  String get walletInvitations => 'Invitations de portefeuille';

  @override
  String get noInvitationsTitle => 'Aucune invitation';

  @override
  String get noInvitationsHint =>
      'Quand quelqu’un vous invitera à partager un portefeuille, l’invitation apparaîtra ici.';

  @override
  String get declineInvitation => 'Refuser';

  @override
  String get acceptInvitation => 'Accepter';

  @override
  String get sharedWithMe => 'Partagés avec vous';

  @override
  String get walletOwnerLabel => 'Propriétaire';

  @override
  String get yourPermissionLabel => 'Votre autorisation';

  @override
  String get leaveWallet => 'Quitter ce portefeuille';

  @override
  String get readOnlyTransactionNote =>
      'Vous pouvez seulement consulter cette transaction.';

  @override
  String changePermissionTo(String permission) {
    return 'Passer à $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name ne verra plus ce portefeuille. Ses transactions ajoutées sont conservées.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'L’invitation envoyée à $email ne fonctionnera plus.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Invitation de $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'En attente : $count';
  }

  @override
  String get walletEventsShared =>
      'Les personnes qui partagent un portefeuille voient aussi les événements qui lui sont associés.';

  @override
  String walletOfOwner(String name) {
    return 'Appartient à $name';
  }

  @override
  String recordedBy(String name) {
    return 'par $name';
  }

  @override
  String get recordedByMe => 'Ajoutée par vous';

  @override
  String get recorder => 'Ajoutée par';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Vous ne verrez plus $wallet. Les transactions que vous avez ajoutées restent dans le portefeuille de $owner.';
  }

  @override
  String get verifyEmail => 'Vérifier l’e-mail';

  @override
  String get emailNotVerified => 'Non vérifié';

  @override
  String get wrongEmailGoBack =>
      'Mauvais e-mail ? Revenez en arrière pour le corriger';

  @override
  String get verifyEmailReason =>
      'Les invitations de portefeuille sont envoyées par e-mail, l’app doit donc savoir que cette adresse est la vôtre.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Vérifiez votre e-mail pour voir les invitations';

  @override
  String verificationCodeSent(String email) {
    return 'Nous avons envoyé un code à 6 chiffres à $email. Il est valable 15 minutes. Vérifiez aussi vos spams.';
  }

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String resendCodeIn(int seconds) {
    return 'Renvoyer le code dans $seconds s';
  }

  @override
  String get confirmCode => 'Vérifier';

  @override
  String get appLock => 'Verrouillage de l’app';

  @override
  String get appLockWithPin => 'Verrouiller avec un code PIN';

  @override
  String get appLockOn => 'Activé';

  @override
  String get appLockOff => 'Désactivé';

  @override
  String get appLockExplain =>
      'L’app se verrouille à la réouverture, ou après 30 secondes ou plus d’absence. Se déconnecter désactive le verrouillage.';

  @override
  String get unlockWithBiometrics => 'Déverrouiller par empreinte ou visage';

  @override
  String get biometricReason => 'Confirmez votre identité pour ouvrir l’app';

  @override
  String get changePin => 'Changer le code PIN';

  @override
  String get createPin => 'Créer un code PIN';

  @override
  String get createPinHint =>
      'Choisissez des chiffres que vous seul connaissez';

  @override
  String get repeatPin => 'Répétez le code PIN';

  @override
  String get repeatPinHint => 'Saisissez à nouveau les mêmes chiffres';

  @override
  String get useFourDigitPin => 'Utiliser un code PIN à 4 chiffres';

  @override
  String get useSixDigitPin => 'Utiliser un code PIN à 6 chiffres';

  @override
  String get enterPin => 'Saisissez le code PIN';

  @override
  String get enterCurrentPin => 'Saisissez le code PIN actuel';

  @override
  String get wrongPin => 'Code PIN incorrect';

  @override
  String get pinMismatch => 'Les codes PIN ne correspondent pas. Recommencez.';

  @override
  String get pinTooEasy =>
      'Ce code PIN est trop facile à deviner. Choisissez-en un autre.';

  @override
  String get pinErase => 'Effacer un chiffre';

  @override
  String get forgotPin => 'Code PIN oublié';

  @override
  String get forgotPinExplain =>
      'Vous serez déconnecté. Reconnectez-vous pour revenir et définir un nouveau code PIN. Les données de cet appareil sont conservées.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '$seconds seconde',
    );
    return 'Trop d’essais incorrects. Réessayez dans $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count chiffres saisis sur $total';
  }

  @override
  String get debtBook => 'Carnet de dettes';

  @override
  String get addDebt => 'Ajouter une dette';

  @override
  String get debtOwedToMe => 'On me doit';

  @override
  String get debtIOwe => 'Je dois';

  @override
  String get debtSettled => 'Réglées';

  @override
  String get debtTheyOweMe => 'Me doit encore';

  @override
  String get debtIOweThem => 'Je dois encore';

  @override
  String get debtCollect => 'Enregistrer un encaissement';

  @override
  String get debtRepay => 'Enregistrer un remboursement';

  @override
  String get debtSetReminder => 'Créer un rappel';

  @override
  String get debtPerson => 'Emprunteur/prêteur';

  @override
  String get debtPersonHint => 'Saisissez un nom';

  @override
  String debtSamePerson(String name) {
    return 'Utiliser le nom déjà présent dans le carnet de dettes : $name';
  }

  @override
  String get debtRename => 'Renommer ou fusionner';

  @override
  String debtMergeWith(String target) {
    return 'Fusionner avec $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Renommer $source en $target ?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Tous les prêts et remboursements au nom de $source porteront le nouveau nom.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Tous les prêts et remboursements au nom de $source passeront à $target. Ne fusionnez que s’il s’agit de la même personne, car cette action est irréversible.';
  }

  @override
  String get debtDueDate => 'Échéance';

  @override
  String get debtNoDueDate => 'Sans échéance';

  @override
  String get debtClearDueDate => 'Effacer l’échéance';

  @override
  String get debtDueToday => 'À régler aujourd’hui';

  @override
  String get debtUnnamed => 'Sans nom';

  @override
  String get debtUnnamedHint =>
      'Ajoutez un nom pour l’inclure dans le carnet de dettes';

  @override
  String get debtNotCountedYet => 'à venir, pas encore comptée';

  @override
  String get debtPersonEmpty => 'Plus rien ici.';

  @override
  String get debtBookEmpty =>
      'Aucune dette pour l’instant. Enregistrez l’argent prêté ou emprunté avec un nom et l’app suivra ce qui reste.';

  @override
  String get debtBookExplain =>
      'Les soldes proviennent des transactions de dette qui ont un nom. Quand une partie est remboursée, enregistrez un encaissement ou un remboursement avec le même nom. Enregistrez les intérêts comme un revenu ou une dépense à part.';

  @override
  String debtDueOn(String date) {
    return 'Échéance le $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de retard',
      one: '$days jour de retard',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dettes sans nom',
      one: '$count dette sans nom',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Encaisser de $name : $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Rembourser $name : $amount';
  }

  @override
  String get quickEntry => 'Saisie rapide';

  @override
  String get quickEntryHint => 'p. ex. café 4,50';

  @override
  String get quickEntryExamples =>
      'Tapez une ligne avec un montant et l’app choisit la catégorie :\n• déjeuner 12 hier\n• essence 40 lundi\n• prêté 20 à Anne';

  @override
  String get quickEntryNoAmount => 'Pas encore de montant';

  @override
  String get quickEntryEditMore => 'Modifier plus';

  @override
  String get quickEntryDate => 'Date';

  @override
  String get importFile => 'Importer depuis CSV/Excel';

  @override
  String get importIntro =>
      'Importez des transactions d’une autre app ou d’un tableur.';

  @override
  String get importHelp =>
      'Un fichier .xlsx ou .csv avec une colonne de date et une colonne de montant. Les colonnes catégorie, portefeuille et note sont aussi utilisées si elles existent.\n\nVous vérifiez tout avant l’import et pouvez annuler juste après.';

  @override
  String get importChooseFile => 'Choisir un fichier';

  @override
  String get importOtherFile => 'Choisir un autre fichier';

  @override
  String get importNeedWallet =>
      'Créez au moins un portefeuille avant d’importer.';

  @override
  String get importColumns => 'Colonnes du fichier';

  @override
  String get importColumnsMissing =>
      'Indiquez à l’app quelles colonnes contiennent la date et le montant.';

  @override
  String get importColumnNone => 'Aucune';

  @override
  String get importFieldDate => 'Date';

  @override
  String get importFieldAmount => 'Montant';

  @override
  String get importFieldMoneyIn => 'Entrées';

  @override
  String get importFieldMoneyOut => 'Sorties';

  @override
  String get importFieldType => 'Type (revenu/dépense)';

  @override
  String get importFieldCategory => 'Catégorie';

  @override
  String get importFieldWallet => 'Portefeuille';

  @override
  String get importFieldCurrency => 'Devise';

  @override
  String get importFieldNote => 'Note';

  @override
  String get importFieldPerson => 'Emprunteur/prêteur';

  @override
  String get importFieldDueDate => 'Échéance';

  @override
  String get importWallets => 'Importer dans le portefeuille';

  @override
  String get importWalletUnnamed => 'Toutes les transactions';

  @override
  String get importCategories => 'Catégories absentes de l’app';

  @override
  String get importCategoryUnnamed => 'Aucune catégorie indiquée';

  @override
  String get importSimilarNames => 'Noms similaires';

  @override
  String get importSimilarNamesHelp =>
      'Activez cette option s’il s’agit de la même personne, pour que le carnet de dettes ne la sépare pas en deux.';

  @override
  String importRecordAs(String name, String target) {
    return 'Enregistrer $name sous le nom $target';
  }

  @override
  String get importKeepBalance => 'Conserver les soldes des portefeuilles';

  @override
  String get importKeepBalanceHelp =>
      'Activez si les soldes sont déjà justes : l’app ajoute un ajustement avant la première transaction. Désactivez pour un portefeuille neuf et vide.';

  @override
  String get importBalanceAfter => 'Solde après l’import';

  @override
  String get importSample => 'Vérification';

  @override
  String get importNothing => 'Aucune nouvelle transaction à importer.';

  @override
  String get importTransfersNote =>
      'Les virements sont enregistrés comme des ajustements de solde, pas comme des revenus ou des dépenses.';

  @override
  String get importUndo => 'Annuler l’import';

  @override
  String get importUndone =>
      'Import annulé. Les catégories créées sont conservées.';

  @override
  String get importFinish => 'Terminé';

  @override
  String get importNoGroup =>
      'Les groupes de catégories ne sont pas encore chargés. Connectez-vous à Internet et réessayez.';

  @override
  String importCategoryNew(String name) {
    return 'Créer « $name »';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '$count transaction',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes n’ont pas pu être importées',
      one: '$count ligne n’a pas pu être importée',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Ligne $line : $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transactions déjà présentes dans votre registre ont été ignorées',
      one: '$count transaction déjà présente dans votre registre a été ignorée',
    );
    return '$_temp0.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '$count transaction',
    );
    return 'Importer $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions importées',
      one: '$count transaction importée',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '$count transaction',
    );
    return '$_temp0, du $from au $to';
  }

  @override
  String get events => 'Événements';

  @override
  String get eventAdd => 'Ajouter un événement';

  @override
  String get eventNew => 'Nouvel événement';

  @override
  String get eventEdit => 'Modifier l’événement';

  @override
  String get eventEmpty => 'Aucun événement pour l’instant';

  @override
  String get eventExplanation =>
      'Regroupez les revenus et dépenses d’une même occasion, comme un voyage ou un mariage, pour voir ce qu’elle a coûté.';

  @override
  String get eventRunning => 'En cours';

  @override
  String get eventFinished => 'Terminé';

  @override
  String get eventLoadFailed => 'Impossible de charger les événements';

  @override
  String get eventName => 'Nom de l’événement';

  @override
  String get eventNameHint => 'Par exemple : Voyage à Da Nang';

  @override
  String get eventStart => 'Date de début';

  @override
  String get eventEnd => 'Date de fin';

  @override
  String get eventNoEnd => 'Non défini';

  @override
  String get eventWallet => 'Portefeuille';

  @override
  String get eventAllWallets => 'Tous mes portefeuilles';

  @override
  String get eventEndBeforeStart =>
      'La date de fin ne doit pas précéder la date de début.';

  @override
  String eventFromDate(String date) {
    return 'De $date';
  }

  @override
  String get eventSpent => 'Dépensé';

  @override
  String get eventReceived => 'Reçu';

  @override
  String get eventNothingYet => 'Aucune transaction';

  @override
  String get eventNoTransactions =>
      'Aucune transaction pour l’instant. Choisissez cet événement dans Plus de détails en ajoutant une transaction, ou activez le mode voyage pour qu’il soit choisi automatiquement.';

  @override
  String get eventNone => 'Aucun événement';

  @override
  String get eventChoose => 'Choisir un événement';

  @override
  String get eventDeleteTitle => 'Supprimer l’événement';

  @override
  String eventDeleteMessage(String name) {
    return 'Supprimer « $name » ? Ses transactions restent dans votre registre.';
  }

  @override
  String get travelMode => 'Mode voyage';

  @override
  String get travelModeHelp =>
      'Les nouvelles transactions vont automatiquement dans cet événement. Le mode se désactive à la fin de l’événement.';

  @override
  String get travelModeOn => 'Activé';

  @override
  String get moreDetails => 'Plus de détails';

  @override
  String get excludeFromReport => 'Exclure des rapports';

  @override
  String get excludeFromReportHelp =>
      'Modifie toujours le solde du portefeuille, mais ne compte pas dans les revenus, dépenses, budgets ou rapports.';

  @override
  String get excludedIncomeRow => 'Revenus exclus des rapports';

  @override
  String get excludedExpenseRow => 'Dépenses exclues des rapports';

  @override
  String get transferFee => 'Frais de virement';

  @override
  String get transferFeeAdd => 'Ajouter des frais';

  @override
  String get transferFeeHelp =>
      'Les frais sont enregistrés comme une dépense à part dans le portefeuille source.';

  @override
  String get transferFeeCategory => 'Catégorie des frais';

  @override
  String get transferFeeNote => 'Frais de virement';

  @override
  String suggestedCategory(String name) {
    return 'Suggestion : $name';
  }

  @override
  String get walletTypeCredit => 'Carte de crédit';

  @override
  String get walletTypeCreditSubtitle =>
      'Suivez le plafond, ce que vous devez et l’échéance';

  @override
  String get creditLimit => 'Plafond de crédit';

  @override
  String get creditOwed => 'Montant dû';

  @override
  String get creditOwedAtStart => 'Montant dû initial';

  @override
  String get creditOwedHelp =>
      'Saisissez le solde de votre dernier relevé. Chaque dépense par carte augmente ce que vous devez ; virer de l’argent vers la carte le rembourse.';

  @override
  String get creditAvailable => 'Crédit disponible';

  @override
  String get statementDay => 'Jour du relevé';

  @override
  String get paymentDueDay => 'Jour d’échéance';

  @override
  String dayOfEveryMonth(int day) {
    return 'Le $day de chaque mois';
  }

  @override
  String get dayOfMonthNote =>
      'Les mois sans ce jour, le dernier jour du mois est utilisé.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
      one: 'demain',
      zero: 'aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'à payer dans $days jours',
      one: 'à payer demain',
      zero: 'à payer aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Vous devez $amount';
  }

  @override
  String get nextDueDate => 'Prochaine échéance';

  @override
  String get payCredit => 'Rembourser la carte';

  @override
  String get archived => 'Archivés';

  @override
  String get archiveWallet => 'Archiver le portefeuille';

  @override
  String get unarchiveWallet => 'Réutiliser ce portefeuille';

  @override
  String archiveWalletTitle(String name) {
    return 'Archiver le portefeuille $name ?';
  }

  @override
  String get archiveWalletMessage =>
      'Le portefeuille disparaît des listes de choix et ne compte plus dans votre solde total. Ses transactions passées restent dans le registre et les rapports.\n\nLes transactions récurrentes de ce portefeuille sont désactivées. Si vous le réutilisez, vous devrez les réactiver vous-même.';

  @override
  String get archivedWalletNote =>
      'Ce portefeuille est archivé, vous ne pouvez donc pas y ajouter de transactions.';

  @override
  String get walletEditHint =>
      'Faites glisser la poignée à gauche pour réorganiser. Désactivez un interrupteur pour exclure le portefeuille du total.';

  @override
  String get walletCategories => 'Catégories du portefeuille';

  @override
  String get walletCategoriesAll => 'Toutes les catégories sont utilisées';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories désactivées',
      one: '$count catégorie désactivée',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Les catégories désactivées n’apparaissent plus quand vous ajoutez une transaction à ce portefeuille. Les transactions passées et les rapports ne changent pas.';

  @override
  String get turnAllOn => 'Tout activer';

  @override
  String get turnAllOff => 'Tout désactiver';

  @override
  String get categoryWallets => 'Portefeuilles qui l’utilisent';

  @override
  String get categoryWalletsHelp =>
      'Désactivez-la pour un portefeuille et elle n’y apparaîtra plus quand vous ajoutez une transaction. Les transactions passées et les rapports ne changent pas.';

  @override
  String get mergeCategory => 'Fusionner avec une autre';

  @override
  String get mergeAction => 'Fusionner';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Fusionner $source avec $target ?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions passent',
      one: '$count transaction passe',
    );
    return '$_temp0 dans $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sous-catégories passent',
      one: '$count sous-catégorie passe',
    );
    return '$_temp0 dans $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets passent',
      one: '$count budget passe',
    );
    return '$_temp0 dans $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets sont supprimés',
      one: '$count budget est supprimé',
    );
    return '$_temp0 car $target en a déjà un pour cette période.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'La catégorie $source est supprimée. Cette action est irréversible.';
  }

  @override
  String get noMergeTarget =>
      'Il n’y a pas d’autre catégorie du même type avec laquelle fusionner.';

  @override
  String get sortCategories => 'Trier';

  @override
  String get sortByName => 'Par nom';

  @override
  String get sortByFrequency => 'Les plus utilisées';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transactions',
      one: '$countString transaction',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Solde en fin de journée';

  @override
  String get viewMode => 'Afficher';

  @override
  String get viewByTransaction => 'Par transaction';

  @override
  String get viewByCategory => 'Par catégorie';

  @override
  String get viewCalendar => 'Calendrier';

  @override
  String get calendarTitle => 'Calendrier des transactions';

  @override
  String get calendarDayEmpty => 'Aucune transaction ce jour-là.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Les cases n’affichent que les montants en $currency. Touchez un jour pour voir toutes les transactions.';
  }

  @override
  String get advancedSearch => 'Recherche avancée';

  @override
  String get searchResults => 'Résultats de la recherche';

  @override
  String get searchResetFilters => 'Réinitialiser';

  @override
  String get allCategoriesOption => 'Toutes les catégories';

  @override
  String get amountFrom => 'Montant à partir de';

  @override
  String get amountTo => 'Montant jusqu’à';

  @override
  String get anyDate => 'Tous';

  @override
  String get amountRangeInvalid =>
      'Le montant minimum ne doit pas dépasser le montant maximum.';

  @override
  String get searchNothingFound =>
      'Aucune transaction trouvée. Essayez avec moins de critères.';

  @override
  String get searchTotalsNote =>
      'Les entrées et sorties excluent les virements, les ajustements de solde et les transactions exclues des rapports.';

  @override
  String get duplicateTitle => 'Dupliquer la transaction';

  @override
  String get duplicateNotCopied =>
      'Les photos et l’échéance ne sont pas copiées.';

  @override
  String get duplicateEditFirst => 'Modifier avant d’enregistrer';

  @override
  String get duplicateDone => 'Transaction dupliquée';

  @override
  String duplicateDoneOn(String date) {
    return 'La nouvelle transaction est datée du $date.';
  }

  @override
  String get viewAction => 'Voir';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get photos => 'Photos';

  @override
  String photosHelp(int max) {
    return 'Reçus, factures... jusqu’à $max photos.';
  }

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromLibrary => 'Choisir dans la galerie';

  @override
  String get photoOpenFailed =>
      'Impossible d’ouvrir l’appareil photo ou la galerie. Vérifiez les autorisations de l’app dans les réglages de votre appareil.';

  @override
  String photoUnsupported(int size) {
    return 'Cette photo ne peut pas être utilisée. Choisissez un JPG, PNG ou WebP de moins de $size Mo.';
  }

  @override
  String get photoLoadFailed => 'Photo non chargée';

  @override
  String photoCounter(int index, int total) {
    return 'Photo $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Le budget couvre';

  @override
  String get budgetScopeTotalHelp => 'Toutes les dépenses de la période';

  @override
  String get budgetScopeCategoriesHelp =>
      'Une ou plusieurs catégories partageant une même limite';

  @override
  String get remainingCategories => 'Catégories restantes';

  @override
  String get budgetScopeRemainingHelp =>
      'Dépenses des catégories sans budget propre pour la même période';

  @override
  String doneWithCount(int count) {
    return 'Terminer ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Inclus dans $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Le budget « $name » existe déjà pour $range. Modifiez-le, ou choisissez d’autres catégories ou une autre période.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names et $count de plus';
  }

  @override
  String get finishedBudgets => 'Budgets terminés';

  @override
  String get noFinishedBudgets =>
      'Aucun budget terminé pour l’instant. Les budgets apparaissent ici à la fin de leur période.';

  @override
  String get firstDayOfMonthLabel => 'Premier jour du mois';

  @override
  String get firstDayOfMonthHelp =>
      'Choisissez votre jour de paie pour que « ce mois-ci » aille de ce jour à la veille du même jour le mois suivant. S’applique à l’aperçu, aux transactions, aux rapports et aux nouveaux budgets sur cet appareil. Les budgets existants gardent leur période.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moyenne des $count mois précédents',
      one: 'Moyenne du mois précédent',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Mois précédent';

  @override
  String get byMemberTitle => 'Par membre';

  @override
  String get byMemberMe => 'Vous';

  @override
  String get bills => 'Factures';

  @override
  String get billAdd => 'Ajouter une facture';

  @override
  String get billEdit => 'Modifier la facture';

  @override
  String get billEmpty => 'Aucune facture pour l’instant';

  @override
  String get billExplanation =>
      'Électricité, eau, Internet, scolarité... Vous recevez un rappel à l’échéance d’une facture, et elle n’est enregistrée que lorsque vous touchez Payer.';

  @override
  String get billOverdue => 'En retard';

  @override
  String get billDueSoon => 'À payer sous 7 jours';

  @override
  String get billLater => 'À venir';

  @override
  String get billFinished => 'Terminées';

  @override
  String get billPay => 'Payer';

  @override
  String get billSkip => 'Ignorer cette période';

  @override
  String billSkipTitle(String date) {
    return 'Ignorer la période $date ?';
  }

  @override
  String get billSkipMessage =>
      'La facture passe à la période suivante et aucune dépense n’est enregistrée.';

  @override
  String get billFinish => 'Terminer la facture';

  @override
  String get billResume => 'Reprendre la facture';

  @override
  String get billDeleteTitle => 'Supprimer la facture ?';

  @override
  String billDeleteMessage(String name) {
    return 'Supprimer « $name » ? Les paiements déjà enregistrés restent dans vos transactions.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Échéance le $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$_temp0 de retard';
  }

  @override
  String billLastPaid(String date) {
    return 'Dernière période réglée : $date';
  }

  @override
  String get billFirstDue => 'Première échéance';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count factures',
      one: '$count facture',
    );
    return '$_temp0 à payer';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, vous rappelle de payer $amount ($category) depuis $wallet. Vous pouvez changer le montant à chaque paiement.';
  }

  @override
  String billActionFailed(String message) {
    return 'Cela n’a pas fonctionné : $message';
  }

  @override
  String get exportFile => 'Exporter vers CSV/Excel';

  @override
  String get exportTitle => 'Exporter les transactions';

  @override
  String get exportRange => 'Intervalle';

  @override
  String get exportAllTime => 'Toute la période';

  @override
  String get exportLastMonth => 'Mois dernier';

  @override
  String get exportThisYear => 'Cette année';

  @override
  String get exportCustomRange => 'Personnalisé';

  @override
  String get exportType => 'Type de transaction';

  @override
  String get exportAllTypes => 'Tout';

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
      other: '$count transactions seront exportées.',
      one: '$count transaction sera exportée.',
    );
    return '$_temp0';
  }

  @override
  String get exportNothing =>
      'Aucune transaction ne correspond à cette sélection.';

  @override
  String get exportTypeNote =>
      'Les virements et ajustements de solde ne sont inclus qu’avec « Tout ».';

  @override
  String get exportOfflineNote =>
      'Vous êtes hors ligne, le fichier ne contient donc que les données déjà présentes sur cet appareil.';

  @override
  String get exportAction => 'Exporter';

  @override
  String exportFailed(String message) {
    return 'Impossible d’exporter : $message';
  }

  @override
  String get widgetAdd => 'Ajouter une transaction';

  @override
  String get agree => 'Accepter';

  @override
  String get send => 'Envoyer';

  @override
  String get skip => 'Ignorer';

  @override
  String get viewPlans => 'Voir les offres';

  @override
  String get aiUnavailable =>
      'Cette fonctionnalité n’est pas disponible. Vérifiez votre connexion et réessayez plus tard.';

  @override
  String get aiNeedsPremium =>
      'La numérisation de reçus et l’assistant IA nécessitent l’offre Premium.';

  @override
  String get aiConsentTitle => 'Envoyer des données à un service d’IA';

  @override
  String get aiConsentBody =>
      'Pour utiliser cette fonctionnalité, l’app envoie les photos de reçus que vous numérisez, vos questions et les chiffres associés de votre registre (montants, catégories, notes, noms de portefeuilles, noms des personnes à qui vous devez ou prêtez de l’argent) au service d’IA Claude, exploité par Anthropic aux États-Unis.\n\nLe serveur de l’app ne conserve pas la conversation. Anthropic peut conserver les données jusqu’à 30 jours.\n\nVous pouvez désactiver cela à tout moment dans les Paramètres.';

  @override
  String get aiConsentSetting => 'Envoyer des données à l’IA';

  @override
  String get aiConsentOn => 'Autorisé';

  @override
  String get aiConsentOff => 'Non autorisé';

  @override
  String get aiConsentRevoke =>
      'La numérisation de reçus et l’assistant cesseront de fonctionner jusqu’à ce que vous acceptiez à nouveau.';

  @override
  String get turnOff => 'Désactiver';

  @override
  String get scanReceipt => 'Numériser un reçu';

  @override
  String get readingReceipt => 'Lecture du reçu...';

  @override
  String get receiptNoAmount =>
      'Le montant du reçu est illisible. Veuillez le saisir vous-même.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Le reçu est en $currency mais vous n’avez pas de portefeuille en $currency. Le montant d’origine est dans la note ; veuillez saisir le montant converti.';
  }

  @override
  String get assistant => 'Assistant IA';

  @override
  String get assistantIntro =>
      'Posez vos questions sur vos dépenses avec vos propres mots. L’assistant ne fait que lire votre registre ; il n’ajoute et ne modifie jamais rien.';

  @override
  String get assistantSampleTop =>
      'Qu’est-ce qui m’a coûté le plus ce mois-ci ?';

  @override
  String get assistantSampleCompare =>
      'Où est-ce que je dépense plus que le mois dernier ?';

  @override
  String get assistantSampleBudget => 'Quels budgets sont bientôt épuisés ?';

  @override
  String get assistantHint => 'Posez une question';

  @override
  String get assistantThinking => 'Consultation de votre registre...';

  @override
  String get assistantDisclaimer =>
      'L’IA peut se tromper. Vérifiez les chiffres importants.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions restantes',
      one: '$count question restante',
    );
    return '$_temp0 aujourd’hui.';
  }

  @override
  String get bankInbox => 'Transactions bancaires';

  @override
  String bankItemsWaiting(int count) {
    return 'Transactions bancaires à vérifier : $count';
  }

  @override
  String get bankInboxEmpty =>
      'Rien à vérifier. Quand votre banque signale une entrée ou une sortie d’argent, elle apparaît ici pour que vous la confirmiez.';

  @override
  String get bankRecord => 'Enregistrer la transaction';

  @override
  String get bankMaybeRecorded =>
      'Votre registre contient déjà le même montant ce jour-là.';

  @override
  String get bankNeedsVndWallet =>
      'Il vous faut un portefeuille en VND qui n’est pas encore associé.';

  @override
  String get bankReadTitle => 'Lire les notifications bancaires';

  @override
  String get bankReadSubtitle => 'Traité sur cet appareil';

  @override
  String get bankReadDisclosure =>
      'L’app lira les notifications des apps bancaires et des portefeuilles électroniques pour repérer l’argent qui entre et sort, même quand l’app est fermée.\n\nLes notifications restent sur cet appareil et ne sont jamais envoyées au serveur. L’app ne conserve pas les notifications contenant des codes OTP et ignore les autres apps.\n\nSur l’écran suivant, activez cette app dans la liste Android.';

  @override
  String get bankReadOffTitle => 'Ne plus lire les notifications';

  @override
  String get bankReadOffBody =>
      'Les éléments issus des notifications que vous n’avez pas enregistrés seront supprimés. Les transactions enregistrées restent.';

  @override
  String get bankLinks => 'Liaisons bancaires';

  @override
  String get bankLinksSubtitle => 'Recevez vos transactions via SePay';

  @override
  String get bankLinkIntro =>
      'SePay est un service qui suit les changements de solde. Vous y ouvrez un compte et y connectez votre banque. Cette app ne demande et ne voit jamais votre mot de passe bancaire.';

  @override
  String get bankLinkAdd => 'Associer un portefeuille';

  @override
  String get bankLinkPickWallet => 'Portefeuille pour le compte bancaire';

  @override
  String get bankLinkWaiting => 'Aucune transaction reçue pour l’instant';

  @override
  String bankLinkLast(String date) {
    return 'Dernière réception : $date';
  }

  @override
  String get bankLinkNewKey => 'Nouvelle clé';

  @override
  String get bankLinkNewKeyConfirm =>
      'L’ancienne clé cesse de fonctionner. Collez la nouvelle clé dans SePay pour continuer à recevoir les transactions.';

  @override
  String get bankLinkRemove => 'Dissocier';

  @override
  String get bankLinkRemoveConfirm =>
      'Les éléments de ce portefeuille que vous n’avez pas enregistrés seront supprimés. Les transactions enregistrées restent.';

  @override
  String get bankLinkStep1 =>
      'Créez un compte sur sepay.vn et ajoutez votre compte bancaire.';

  @override
  String get bankLinkStep2 =>
      'Ouvrez WebHooks, ajoutez un webhook et choisissez à la fois les entrées et les sorties d’argent.';

  @override
  String get bankLinkStep3 =>
      'Collez l’adresse ci-dessous comme URL à appeler.';

  @override
  String get bankLinkStep4 =>
      'Choisissez l’authentification API Key et collez la clé ci-dessous.';

  @override
  String get bankLinkUrl => 'Adresse du webhook';

  @override
  String get bankLinkKey => 'Clé';

  @override
  String get bankLinkKeyOnce =>
      'La clé n’est affichée qu’une fois. Toute personne qui la possède peut envoyer de faux éléments dans votre liste à vérifier, gardez-la donc secrète.';

  @override
  String get bankNeedsWallet =>
      'Il vous faut un portefeuille en VND pour enregistrer ceci.';

  @override
  String get errorUnexpected =>
      'Une erreur s’est produite. Veuillez réessayer.';

  @override
  String get errorTimeout =>
      'Le serveur a mis trop de temps à répondre. Vérifiez votre connexion et réessayez.';

  @override
  String get errorOffline =>
      'Serveur inaccessible. Vérifiez votre connexion et réessayez.';

  @override
  String get errorCancelled => 'La requête a été annulée.';

  @override
  String get errorInsecure => 'La connexion au serveur n’est pas sécurisée.';

  @override
  String get errorDeviceLimit =>
      'Vous avez atteint la limite d’appareils de votre offre.';

  @override
  String get errorBadRequest => 'Certaines informations ne sont pas valides.';

  @override
  String get errorSessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get errorForbidden => 'Vous n’êtes pas autorisé à faire cela.';

  @override
  String get errorNotFound => 'Aucun résultat.';

  @override
  String get errorConflict => 'Cet élément existe déjà.';

  @override
  String get errorServer =>
      'Le serveur rencontre un problème. Veuillez réessayer plus tard.';

  @override
  String get typeDebt => 'Prêt/Emprunt';

  @override
  String get typeTransferOut => 'Virement sortant';

  @override
  String get typeTransferIn => 'Virement entrant';

  @override
  String get transferInTitle => 'Virement reçu';

  @override
  String transferTo(String wallet) {
    return 'Vers $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'De $wallet';
  }

  @override
  String get periodFuture => 'À venir';

  @override
  String get periodThisQuarter => 'Ce trimestre';

  @override
  String get periodLastQuarter => 'Trimestre dernier';

  @override
  String get periodLastYear => 'Année dernière';

  @override
  String get modeDay => 'Par jour';

  @override
  String get modeWeek => 'Par semaine';

  @override
  String get modeMonth => 'Par mois';

  @override
  String get modeQuarter => 'Par trimestre';

  @override
  String get modeYear => 'Par an';

  @override
  String get modeCustom => 'Période personnalisée';

  @override
  String get periodAll => 'Toute la période';

  @override
  String get freqDaily => 'Quotidien';

  @override
  String get freqWeekly => 'Hebdomadaire';

  @override
  String get freqBiweekly => 'Toutes les deux semaines';

  @override
  String get freqMonthly => 'Mensuel';

  @override
  String get freqQuarterly => 'Trimestriel';

  @override
  String get freqYearly => 'Annuel';

  @override
  String get reminderTypeGoal => 'Objectif';

  @override
  String get unknownDevice => 'Appareil sans nom';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a $count jour',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count mois',
      one: 'il y a $count mois',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Compte bancaire';

  @override
  String get walletTypeSavingsLabel => 'Épargne';

  @override
  String get allWalletsScope => 'Tous les portefeuilles';

  @override
  String get transactionsLoadFailed => 'Impossible de charger les transactions';

  @override
  String get notificationChannel => 'Notifications';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotificationsYet => 'Aucune notification pour le moment';

  @override
  String get notificationsExplanation =>
      'Les rappels, factures, budgets et changements dans les portefeuilles partagés s\'afficheront ici.';

  @override
  String get couldNotLoadNotifications =>
      'Impossible de charger les notifications';

  @override
  String get unreadLabel => 'Non lue';

  @override
  String get csvType => 'Type';

  @override
  String get csvCurrency => 'Devise';

  @override
  String get importBadDate => 'Impossible de lire la date';

  @override
  String get importBadAmount => 'Impossible de lire le montant';

  @override
  String get importZeroAmount => 'Le montant est 0';

  @override
  String get importAmountTooLarge => 'Le montant est trop élevé';

  @override
  String get importEmptyFile => 'Le fichier est vide.';

  @override
  String get importFileTooLarge =>
      'Le fichier est trop volumineux (10 Mo maximum). Divisez-le en fichiers plus petits.';

  @override
  String get importNoData => 'Le fichier ne contient aucune donnée.';

  @override
  String get importBadEncoding =>
      'Impossible de lire le texte de ce fichier. Enregistrez-le à nouveau en .xlsx ou « CSV UTF-8 ».';

  @override
  String get importOldExcel =>
      'Les anciens fichiers Excel (.xls) et les fichiers protégés par mot de passe ne peuvent pas être lus. Ouvrez-le dans Excel et enregistrez-le en .xlsx ou .csv.';

  @override
  String get importBadExcel =>
      'Impossible de lire ce fichier Excel. Ouvrez-le dans Excel et enregistrez-le à nouveau.';

  @override
  String get importExcelTooLarge =>
      'Le fichier Excel est trop volumineux. Divisez-le en fichiers plus petits.';

  @override
  String get importExcelNoData => 'Le fichier Excel ne contient aucune donnée.';

  @override
  String importColumn(int number) {
    return 'Colonne $number';
  }

  @override
  String get uncategorized => 'Sans catégorie';

  @override
  String get importBalanceNote => 'Correction du solde pour le fichier importé';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from ne peut pas être importé dans un portefeuille en $to';
  }

  @override
  String get categoryInUse =>
      'Cette catégorie est utilisée, elle ne peut donc pas être supprimée. Vous pouvez la masquer.';

  @override
  String get categoryPendingSync =>
      'Certaines transactions de cette catégorie n’ont pas encore été envoyées. Vérifiez votre connexion et réessayez.';

  @override
  String get googleNotConfigured =>
      'La connexion avec Google n’est pas configurée sur le web.';

  @override
  String get googleNoToken =>
      'Google n’a pas confirmé votre identité. Veuillez réessayer.';

  @override
  String get reminderNotFound => 'Rappel introuvable.';

  @override
  String get recurringNeedsWallet =>
      'Choisissez un portefeuille pour la transaction récurrente.';

  @override
  String get recurringNotFound => 'Transaction récurrente introuvable.';

  @override
  String get walletNotFound => 'Ce portefeuille n’est pas sur cet appareil.';

  @override
  String get budgetNotFound => 'Ce budget n’est pas sur cet appareil.';

  @override
  String get perkWallets => 'Portefeuilles';

  @override
  String get perkDevices => 'Appareils';

  @override
  String get perkCategories => 'Créez vos propres catégories de dépenses';

  @override
  String get perkAi => 'Numérisation de reçus et assistant IA';

  @override
  String get upgradeToPremium => 'Passer à Premium';

  @override
  String get premiumPlan => 'Offre Premium';

  @override
  String get purchaseFailed =>
      'L’achat n’a pas pu aboutir. Si vous n’avez pas été débité, veuillez réessayer.';

  @override
  String get purchasePending =>
      'Google Play attend votre paiement. Votre offre sera activée dès qu’il sera effectué.';

  @override
  String get purchaseNotConfirmed =>
      'Le serveur est injoignable. Si vous avez déjà payé, votre offre sera activée dès que vous serez de nouveau en ligne.';

  @override
  String get noPurchaseToRestore =>
      'Aucune offre achetée n’a été trouvée pour ce compte Google.';

  @override
  String get subscribePlan => 'S’abonner';

  @override
  String pricePerMonth(String price) {
    return '$price par mois';
  }

  @override
  String pricePerYear(String price) {
    return '$price par an';
  }

  @override
  String get planAutoRenews =>
      'Votre offre se renouvelle automatiquement via Google Play jusqu’à sa résiliation. Vous pouvez la résilier à tout moment dans Google Play.';

  @override
  String get restorePurchase => 'Restaurer l’achat';

  @override
  String get manageInGooglePlay => 'Gérer l’offre dans Google Play';

  @override
  String get changePlan => 'Changer d’offre';

  @override
  String get changePlanNote =>
      'Google Play facture la nouvelle offre immédiatement et y ajoute le temps restant de votre offre actuelle. Votre offre actuelle ne sera plus renouvelée.';

  @override
  String get planOnOtherGoogleAccount =>
      'Votre offre actuelle n’est pas liée à ce compte Google. Passez au compte Google utilisé pour l’achat, puis réessayez.';

  @override
  String get deleteAccountKeepsPlan =>
      'Supprimer votre compte ne résilie pas votre offre Google Play. Résiliez-la d’abord là-bas pour ne plus être débité.';
}
