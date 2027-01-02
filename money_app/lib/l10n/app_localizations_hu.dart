// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Üdv újra!';

  @override
  String get loginCreateAccount => 'Új fiók létrehozása';

  @override
  String get loginSubtitleLogin => 'Jelentkezz be a pénzügyeid kezeléséhez';

  @override
  String get loginSubtitleRegister => 'Regisztrálj a kezdéshez';

  @override
  String get fullName => 'Teljes név';

  @override
  String get pleaseEnterFullName => 'Add meg a teljes neved';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Add meg az e-mail-címed';

  @override
  String get pleaseEnterValidEmail => 'Adj meg egy érvényes e-mail-címet';

  @override
  String get password => 'Jelszó';

  @override
  String get pleaseEnterPassword => 'Add meg a jelszavad';

  @override
  String get passwordTooShort => 'A jelszó legalább 6 karakter legyen';

  @override
  String get login => 'Bejelentkezés';

  @override
  String get createAccount => 'Fiók létrehozása';

  @override
  String get or => 'Vagy';

  @override
  String get continueWithGoogle => 'Folytatás Google-fiókkal';

  @override
  String get noAccountYetRegister => 'Nincs még fiókod? Regisztrálj';

  @override
  String get alreadyHaveAccountLogin => 'Van már fiókod? Jelentkezz be';

  @override
  String get language => 'Nyelv';

  @override
  String get chooseLanguage => 'Válassz nyelvet';

  @override
  String get chooseWallet => 'Válassz tárcát';

  @override
  String get noWalletsYetCreateOne =>
      'Még nincs tárcád. Előbb hozz létre egyet!';

  @override
  String get note => 'Megjegyzés';

  @override
  String get enterNote => 'Írj megjegyzést';

  @override
  String get chooseCategory => 'Válassz kategóriát';

  @override
  String get tabExpense => 'Kiadás';

  @override
  String get tabIncome => 'Bevétel';

  @override
  String get tabDebt => 'Tartozás';

  @override
  String get otherGroup => 'Egyéb';

  @override
  String get noCategoriesForThisType => 'Ehhez a típushoz még nincs kategória';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Nincs találat a kategóriák között erre: „$keyword”';
  }

  @override
  String get search => 'Keresés';

  @override
  String get account => 'Fiók';

  @override
  String get reload => 'Frissítés';

  @override
  String get manageAccount => 'Fiók kezelése';

  @override
  String get savingsGoals => 'Megtakarítási célok';

  @override
  String get reminders => 'Emlékeztetők';

  @override
  String get loggedInDevices => 'Bejelentkezett eszközök';

  @override
  String get changePassword => 'Jelszó módosítása';

  @override
  String get theme => 'Téma';

  @override
  String get themeLight => 'Világos';

  @override
  String get support => 'Támogatás';

  @override
  String get aboutUs => 'Névjegy';

  @override
  String get logout => 'Kijelentkezés';

  @override
  String appVersion(String version) {
    return 'Verzió: $version';
  }

  @override
  String get defaultUserName => 'Felhasználó';

  @override
  String get freeAccountUpgrade => 'Ingyenes fiók';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · eddig: $until';
  }

  @override
  String get myWallets => 'Tárcáim';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tárca',
      one: '$count tárca',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Fiókadatok';

  @override
  String fullNameValue(String name) {
    return 'Teljes név: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail: $email';
  }

  @override
  String get close => 'Bezárás';

  @override
  String get currentPassword => 'Jelenlegi jelszó';

  @override
  String get newPasswordMinLength => 'Új jelszó (legalább 6 karakter)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'A módosítás után kijelentkeztetheted a többi bejelentkezett eszközt.';

  @override
  String get logoutAllDevicesTitle => 'Kijelentkezteted a többi eszközt?';

  @override
  String get logoutAllDevicesQuestion =>
      'Kijelentkezteted az összes többi, jelenleg bejelentkezett eszközt?';

  @override
  String get keepAllDevicesLoggedIn => 'Nem, maradjanak';

  @override
  String get logoutAllDevicesConfirm => 'Mind kijelentkeztetése';

  @override
  String get cancel => 'Mégse';

  @override
  String get change => 'Módosítás';

  @override
  String get logoutConfirmMessage => 'Kijelentkezel erről az eszközről?';

  @override
  String get registerTitle => 'Regisztráció';

  @override
  String get confirmPassword => 'Jelszó megerősítése';

  @override
  String get pleaseConfirmPassword => 'Erősítsd meg a jelszavad';

  @override
  String get passwordsDoNotMatch => 'A jelszavak nem egyeznek';

  @override
  String get navOverview => 'Áttekintés';

  @override
  String get navTransactions => 'Tranzakciók';

  @override
  String get navBudget => 'Költségkeret';

  @override
  String get navTransactionSingular => 'Tranzakció';

  @override
  String get transfer => 'Átvezetés';

  @override
  String get recurringShort => 'Ismétlődő';

  @override
  String get addNew => 'Új hozzáadása';

  @override
  String get couldNotLoadOverview => 'Nem sikerült betölteni az áttekintést';

  @override
  String get retry => 'Újra';

  @override
  String get totalBalance => 'Teljes egyenleg';

  @override
  String totalBalanceExcluding(int count) {
    return 'Teljes egyenleg ($count rejtett tárca nélkül)';
  }

  @override
  String get totalBalanceHelpText => 'Az összes tárcád együttes egyenlege.';

  @override
  String viewAllCount(int count) {
    return 'Összes megtekintése ($count)';
  }

  @override
  String get noWalletsYet => 'Még nincs tárcád';

  @override
  String get notEnoughDataThisMonth => 'Nincs elég adat a hónap elemzéséhez';

  @override
  String get totalExpense => 'Összes kiadás';

  @override
  String totalSpentValue(String amount) {
    return 'Összes költés: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return '$month/$year. hónap';
  }

  @override
  String get average => 'Átlag';

  @override
  String perDayValue(String amount) {
    return '$amount/nap';
  }

  @override
  String get viewDetails => 'Részletek';

  @override
  String get noPreviousMonthToCompare =>
      'nincs korábbi hónap az összehasonlításhoz';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% az előző hónaphoz képest';
  }

  @override
  String get spendingInsight => 'A hónap röviden';

  @override
  String get previousPeriod => 'Előző időszak';

  @override
  String get nextPeriod => 'Következő időszak';

  @override
  String get choosePeriod => 'Válassz időszakot';

  @override
  String get spendingInsightHelpText =>
      'A kategória, amelyre ebben a hónapban a legtöbbet költöd, a napi átlagos költésed és összevetés az előző hónappal.';

  @override
  String get reportThisMonth => 'A hónap jelentése';

  @override
  String reportForMonth(int month, int year) {
    return 'Jelentés: $month/$year';
  }

  @override
  String get viewReport => 'Jelentés megtekintése';

  @override
  String get totalSpentLabel => 'Összes költés';

  @override
  String get totalIncome => 'Összes bevétel';

  @override
  String get reportPageTitle => 'Jelentés';

  @override
  String get netIncomeLabel => 'Nettó bevétel';

  @override
  String get viewDetailsAction => 'Részletek';

  @override
  String get netIncomeDetailTitle => 'Nettó bevétel részletei';

  @override
  String get expenseDetailTitle => 'Kiadások részletei';

  @override
  String get incomeDetailTitle => 'Bevételek részletei';

  @override
  String reportExcludedNote(int count) {
    return 'Az egyenlegben nincs benne $count, az összesítésből kizárt tárca. A bevételek és kiadások továbbra is minden tárcára vonatkoznak.';
  }

  @override
  String get incomeShortLabel => 'Bevétel';

  @override
  String get expenseShortLabel => 'Kiadás';

  @override
  String get reportByGroupLabel => 'Jelentés csoportonként';

  @override
  String get viewGroupReportAction => 'Jelentés megtekintése csoportonként';

  @override
  String get debtLabel => 'Tartozás';

  @override
  String get lendLabel => 'Kölcsönadás';

  @override
  String get otherShortLabel => 'Egyéb';

  @override
  String get chooseWalletScopeTitle => 'Válassz kört';

  @override
  String get reportHelpMessage =>
      'Az adatok az ezen az eszközön rögzített tranzakciókból származnak, a fent választott időszakra és tárcákra. A kölcsönkért pénz Bevételnek, a törlesztés és a kölcsönadás Kiadásnak számít, mert ezek módosítják a tárca valódi egyenlegét.';

  @override
  String get noDataForPeriod =>
      'Ebben az időszakban nincs rögzített tranzakció';

  @override
  String get chooseGroupLabel => 'Válassz csoportot';

  @override
  String get chooseGroupToViewReport => 'Válassz egy csoportot a jelentéséhez';

  @override
  String get dailyAverageLabel => 'Napi átlag';

  @override
  String get compareToThreeMonthsAvgLabel => 'Összevetés a 3 havi átlaggal';

  @override
  String get showAction => 'Megjelenítés';

  @override
  String get hideAction => 'Elrejtés';

  @override
  String get detailsTabLabel => 'Részletek';

  @override
  String get trendTabLabel => 'Trend';

  @override
  String get transactionListLink => 'Tranzakciólista';

  @override
  String get overspent => 'Túlköltés';

  @override
  String get remainingThisMonth => 'Ebben a hónapban maradt';

  @override
  String get noIncomeRecordedThisMonth =>
      'Ebben a hónapban nincs rögzített bevétel';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'A bevétel $percent%-a elköltve';
  }

  @override
  String get quickActions => 'Gyorsműveletek';

  @override
  String get goals => 'Célok';

  @override
  String get proPlan => 'Pro csomag';

  @override
  String get recentTransactions => 'Legutóbbi tranzakciók';

  @override
  String get viewAll => 'Összes megtekintése';

  @override
  String get noTransactionsYet => 'Még nincs tranzakció';

  @override
  String get topSpending => 'Legnagyobb költések';

  @override
  String get noExpensesThisMonth => 'Ebben a hónapban nincs rögzített kiadás';

  @override
  String get countedTowardTotal => 'Beleszámít az összesítésbe';

  @override
  String get notCountedTowardTotal => 'Nem számít bele az összesítésbe';

  @override
  String get done => 'Kész';

  @override
  String get edit => 'Szerkesztés';

  @override
  String get grandTotal => 'Végösszeg';

  @override
  String get grandTotalHelpText =>
      'Az összesítésbe beleszámító tárcák teljes egyenlege, a kizárt tárcák nélkül. A más pénznemű tárcák külön jelennek meg, mert az app nem vált át pénznemeket.';

  @override
  String get addWallet => 'Tárca hozzáadása';

  @override
  String get linkService => 'Szolgáltatás összekapcsolása';

  @override
  String deleteWalletTitle(String name) {
    return 'Törlöd ezt: „$name”?';
  }

  @override
  String get deleteWalletMessage =>
      'A tárca összes tranzakciója is törlődik, és nem állítható vissza. A más tárcákba már átvezetett összegek ott maradnak.';

  @override
  String get delete => 'Törlés';

  @override
  String get addWalletTitle => 'Tárca hozzáadása';

  @override
  String get chooseWalletType => 'Válassz tárcatípust';

  @override
  String get walletTypeCash => 'Készpénz';

  @override
  String get walletTypeCashSubtitle => 'Nálad lévő készpénz';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeBankSubtitle => 'Bankszámla, bankkártya';

  @override
  String get walletTypeEWallet => 'E-tárca';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Megtakarítási tárca';

  @override
  String get walletTypeSavingsSubtitle => 'Félretett pénz';

  @override
  String get later => 'Később';

  @override
  String get currencyLabel => 'Pénznem';

  @override
  String get currencyListLoadError =>
      'Nem sikerült betölteni a pénznemeket. Ellenőrizd a kapcsolatot, és próbáld újra.';

  @override
  String get linkedBank => 'Összekapcsolt bank';

  @override
  String get notLinked => 'Nincs összekapcsolva';

  @override
  String get noNoteYet => 'Még nincs megjegyzés';

  @override
  String get excludeFromTotal => 'Kizárás az összesítésből';

  @override
  String get excludeFromTotalHelpText =>
      'Ez a tárca ne számítson bele a kezdőképernyő teljes egyenlegébe';

  @override
  String get action => 'Művelet';

  @override
  String get transferToAnotherWallet => 'Átvezetés másik tárcába';

  @override
  String get deleteWallet => 'Tárca törlése';

  @override
  String get currencyVnd => 'Vietnámi dong';

  @override
  String get currencyUsd => 'Amerikai dollár';

  @override
  String get currencyEur => 'Euró';

  @override
  String get couldNotLoadGoals => 'Nem sikerült betölteni a célokat';

  @override
  String get addGoal => 'Cél hozzáadása';

  @override
  String get noGoalsYet => 'Még nincs célod';

  @override
  String get goalExplanation =>
      'A cél egy megtakarítási tárca célösszeggel: ha pénzt teszel bele, a cél magától halad, nincs más teendőd.';

  @override
  String get createGoal => 'Cél létrehozása';

  @override
  String get goalReached => 'Cél elérve 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'még $amount kell';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days napja',
      one: '$days napja',
    );
    return '$_temp0 lejárt';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days nap',
      one: '$days nap',
    );
    return 'még $_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'havi $amount kell';
  }

  @override
  String get goalStatusCompleted => 'Teljesítve';

  @override
  String get goalStatusOverdue => 'Lejárt';

  @override
  String get goalStatusInProgress => 'Folyamatban';

  @override
  String get editWallet => 'Tárca szerkesztése';

  @override
  String addWalletTypeTitle(String type) {
    return 'Hozzáadás: $type';
  }

  @override
  String get walletName => 'Tárca neve';

  @override
  String get walletNameHint => 'pl. Készpénz';

  @override
  String get currentAmount => 'Jelenlegi összeg';

  @override
  String get initialBalance => 'Kezdő egyenleg';

  @override
  String get chooseBank => 'Válassz bankot';

  @override
  String get goalTarget => 'Célösszeg';

  @override
  String get endDate => 'Záró dátum';

  @override
  String get noDeadlineSet => 'Nincs határidő';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Ez a tárca ne számítson bele a teljes egyenlegbe';

  @override
  String get save => 'Mentés';

  @override
  String get keypadDone => 'KÉSZ';

  @override
  String get needAtLeastTwoWallets =>
      'Az átvezetéshez legalább 2 tárca kell.\nElőbb hozz létre még egyet.';

  @override
  String get fromWallet => 'Forrástárca';

  @override
  String get transferFromWalletTitle => 'Átvezetés ebből a tárcából';

  @override
  String get toWallet => 'Céltárca';

  @override
  String get transferToWalletTitle => 'Átvezetés ebbe a tárcába';

  @override
  String get transferAmount => 'Átvezetendő összeg';

  @override
  String get receivedAmount => 'Kapott összeg';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'A két tárca pénzneme eltér ($from → $to), ezért meg kell adnod a ténylegesen kapott összeget.';
  }

  @override
  String get transferDate => 'Átvezetés dátuma';

  @override
  String get afterTransfer => 'Átvezetés után';

  @override
  String get balanceAdjustmentTitle => 'Egyenleg kiigazítása';

  @override
  String get currentBalanceLabel => 'Jelenlegi egyenleg';

  @override
  String get actualBalanceLabel => 'Tényleges egyenleg';

  @override
  String get chooseWalletToAdjustTitle => 'Válaszd ki a kiigazítandó tárcát';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Az egyenleg már egyezik, nincs szükség kiigazításra.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Az egyenleg ennyivel nő: $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Az egyenleg ennyivel csökken: $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Egyenleg kiigazítva';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Nem sikerült kiigazítani az egyenleget: $message';
  }

  @override
  String get duplicate => 'Másolat készítése';

  @override
  String get deleteTransactionAction => 'Tranzakció törlése';

  @override
  String get deleteTransferConfirmMessage =>
      'Törlöd ezt az átvezetést? Mindkét tárcából törlődik a hozzá tartozó tétel.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Törlöd ezt: „$title”? A tárca egyenlegét újraszámoljuk.';
  }

  @override
  String get editTransaction => 'Tranzakció szerkesztése';

  @override
  String get addTransaction => 'Tranzakció hozzáadása';

  @override
  String get chooseAccount => 'Válassz számlát';

  @override
  String get amount => 'Összeg';

  @override
  String get category => 'Kategória';

  @override
  String get allWallets => 'Összes tárca';

  @override
  String get selectedWalletFallback => 'Kiválasztott tárca';

  @override
  String get searchTransactionsTooltip => 'Tranzakciók keresése';

  @override
  String get searchByNameNoteCategoryHint =>
      'Keresés név, megjegyzés, kategória szerint';

  @override
  String get closeSearchTooltip => 'Keresés bezárása';

  @override
  String get optionsTooltip => 'Beállítások';

  @override
  String get fromDate => 'Kezdő dátum';

  @override
  String get toDate => 'Záró dátum';

  @override
  String get moneyIn => 'Bejövő pénz';

  @override
  String get moneyOut => 'Kimenő pénz';

  @override
  String get walletTransferRow => 'Átvezetés tárcák között';

  @override
  String get transferMovedInsideTooltip =>
      'A saját tárcáid között mozgatott pénz.\nNem bevétel és nem kiadás, ezért nem számít bele a fenti két sorba.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Egy másik saját tárcádból átvezetett pénz.\nNem bevétel és nem kiadás, ezért nem számít bele a fenti két sorba.';

  @override
  String get balanceAdjustmentRow => 'Egyenlegkiigazítás';

  @override
  String get balanceAdjustmentTooltip =>
      'A tárca egyenlegét a valósághoz igazítottad.\nNem bevétel és nem kiadás, ezért nem számít bele a fenti két sorba.';

  @override
  String get viewByGroupMenuItem => 'Megtekintés csoportonként';

  @override
  String get bulkDeleteMenuItem => 'Több tranzakció törlése';

  @override
  String get adjustBalanceMenuItem => 'Egyenleg kiigazítása';

  @override
  String get syncWalletMenuItem => 'Tárca szinkronizálása';

  @override
  String get syncWalletSuccessLog => 'Szinkronizálva';

  @override
  String syncWalletFailedLog(String message) {
    return 'A szinkronizálás nem sikerült: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count kiválasztva';
  }

  @override
  String get cancelSelectionTooltip => 'Kijelölés megszüntetése';

  @override
  String get deleteSelectedAction => 'Törlés';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakciót',
      one: '$count tranzakciót',
    );
    return 'Törölsz $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'A tárcák egyenlegét újraszámoljuk. A kijelölt átvezetések párja a másik tárcából is törlődik.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Nem sikerült törölni $failed/$total tranzakciót: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakció',
      one: '$count tranzakció',
    );
    return '$_temp0 törölve';
  }

  @override
  String get selectModeEnterTooltip => 'Több kijelölése';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'A betöltött tranzakciók között nincs találat erre: „$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '$count betöltött tranzakció illik erre: „$keyword”';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Csak a(z) $currency tranzakciók számítanak. A(z) $walletNames tárcákat itt nem adjuk hozzá.';
  }

  @override
  String balanceOfWallet(String name) {
    return '$name egyenleg';
  }

  @override
  String get balanceLabel => 'Egyenleg';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rejtett tárcával',
      one: '$count rejtett tárcával',
    );
    return 'Egyenleg ($_temp0 együtt)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Nem sikerült betölteni a tranzakciókat';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Nincs tranzakció itt: „$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Nincs találat erre: „$keyword”';
  }

  @override
  String transferToWalletName(String name) {
    return 'Ide: $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Innen: $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Mind a(z) $count tranzakció látható';
  }

  @override
  String get noWalletsShort => 'Még nincs tárcád';

  @override
  String get allWalletsSubtitle => 'Az összes saját tárcád tranzakciói együtt';

  @override
  String get budgetTitle => 'Költségkeret';

  @override
  String get previousMonth => 'Előző hónap';

  @override
  String get nextMonth => 'Következő hónap';

  @override
  String monthSlashYear(int month, int year) {
    return '$month/$year. hónap';
  }

  @override
  String get couldNotLoadBudgets => 'Nem sikerült betölteni a költségkereteket';

  @override
  String get noBudgetsYet => 'Még nincs költségkeret';

  @override
  String get createBudgetToTrackSpending =>
      'Hozz létre költségkeretet a költéseid követéséhez';

  @override
  String get createBudget => 'Költségkeret létrehozása';

  @override
  String get spentLabel => 'Elköltve';

  @override
  String get overLimit => 'Túllépés';

  @override
  String get remaining => 'Maradt';

  @override
  String get deleteBudgetTitle => 'Költségkeret törlése';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Törlöd ezt a keretet: „$name”?';
  }

  @override
  String get overallTotal => 'Teljes összeg';

  @override
  String get editBudget => 'Költségkeret szerkesztése';

  @override
  String get addBudget => 'Költségkeret hozzáadása';

  @override
  String get lockedFieldsNote =>
      'A kategória és az időszak létrehozás után nem módosítható. Ha változtatnál rajtuk, töröld ezt a költségkeretet, és hozz létre újat.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Erre az időszakra már van átfogó költségkeret: $range. Új létrehozása helyett azt szerkeszd.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'A(z) $category kategóriának már van olyan költségkerete, amely átfedi ezt az időszakot: $range.';
  }

  @override
  String get budgetCalculationTitle => 'Hogyan számoljuk a költségkeretet?';

  @override
  String get budgetCalculationExplanation =>
      'Az elköltött összegbe csak a pontosan ebbe az időszakba eső, azonos pénznemű tárcákban lévő kiadások számítanak. A következő időszakra előre rögzített tranzakciók még nem. Egy kategóriának időszakonként egy költségkerete lehet, és az időszakok nem fedhetik át egymást.';

  @override
  String get periodTypeLabel => 'Időszak típusa';

  @override
  String get choosePeriodType => 'Válassz időszaktípust';

  @override
  String get periodTypeDay => 'Nap';

  @override
  String get periodTypeWeek => 'Hét';

  @override
  String get periodTypeMonth => 'Hónap';

  @override
  String get periodTypeQuarter => 'Negyedév';

  @override
  String get periodTypeYear => 'Év';

  @override
  String get periodTypeAll => 'Összes';

  @override
  String get periodTypeCustom => 'Egyéni';

  @override
  String get timeRangeSheetTitle => 'Időtartam';

  @override
  String get periodAppliedLabel => 'Érvényes időszak';

  @override
  String get customStartDateLabel => 'Ettől';

  @override
  String get customEndDateLabel => 'Eddig';

  @override
  String get repeatBudgetLabel => 'Ismétlés';

  @override
  String get repeatBudgetHelpText =>
      'Amikor ez az időszak véget ér, a következő automatikusan létrejön ugyanilyen hosszal és kerettel.';

  @override
  String get editRecurringTransactionTitle =>
      'Ismétlődő tranzakció szerkesztése';

  @override
  String get recurringTransactionTitle => 'Ismétlődő tranzakció';

  @override
  String get descriptionLabel => 'Leírás';

  @override
  String get walletLabel => 'Tárca';

  @override
  String get loadingEllipsis => 'Betöltés...';

  @override
  String get repeatLabel => 'Ismétlés';

  @override
  String get startFrom => 'Kezdete';

  @override
  String get endLabel => 'Vége';

  @override
  String get noLimit => 'Korlátlan';

  @override
  String get dayOfMonthLabel => 'A hónap napja';

  @override
  String followStartDate(int day) {
    return 'A kezdő dátummal egyező ($day)';
  }

  @override
  String dayNumber(int day) {
    return '$day. nap';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' ($day. nap)';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor: automatikusan rögzíti ezt: $amount ($category), tárca: $wallet.';
  }

  @override
  String get couldNotLoadList => 'Nem sikerült betölteni a listát';

  @override
  String get addRule => 'Szabály hozzáadása';

  @override
  String get noRecurringTransactionsYet => 'Még nincs ismétlődő tranzakció';

  @override
  String get recurringTransactionExplanation =>
      'Hozz létre szabályt az ismétlődő tételekhez, például lakbérhez, fizetéshez vagy előfizetésekhez, és az app esedékességkor magától rögzíti a tranzakciót.';

  @override
  String nextOccurrence(String date) {
    return 'Következő: $date';
  }

  @override
  String get paused => 'Szüneteltetve';

  @override
  String get holdToDelete => 'Törléshez tartsd nyomva';

  @override
  String get deleteRuleTitle => 'Szabály törlése';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Törlöd ezt: „$description”? A már létrejött tranzakciók megmaradnak.';
  }

  @override
  String get editReminder => 'Emlékeztető szerkesztése';

  @override
  String get newReminder => 'Új emlékeztető';

  @override
  String get whatToRemind => 'Mire emlékeztessünk?';

  @override
  String get whatToRemindHint => 'Pl. Lakbér befizetése';

  @override
  String get reminderTypeLabel => 'Emlékeztető típusa';

  @override
  String get typeBill => 'Számla';

  @override
  String get typeCustom => 'Egyéni';

  @override
  String get reminderDateLabel => 'Emlékeztető dátuma';

  @override
  String get reminderTimeLabel => 'Emlékeztető időpontja';

  @override
  String get relatedBudgetLabel => 'Kapcsolódó költségkeret';

  @override
  String get relatedGoalLabel => 'Kapcsolódó cél';

  @override
  String get notAttached => 'Nincs hozzárendelve';

  @override
  String get reminderHintText =>
      'A telefonod az emlékeztető idejében értesítést jelenít meg, még akkor is, ha offline vagy.';

  @override
  String get noBudgetsToAttach => 'Még nincs hozzárendelhető költségkeret.';

  @override
  String get noGoalsToAttach => 'Még nincs hozzárendelhető cél.';

  @override
  String get reminderHintWeb =>
      'A webes verzió nem tud értesítést küldeni, ezért az esedékes teendőket az Emlékeztetőknél nézd meg. Ha időben szeretnél értesülni, használd a telefonos appot.';

  @override
  String get remindersTitle => 'Emlékeztetők';

  @override
  String get couldNotLoadReminders =>
      'Nem sikerült betölteni az emlékeztetőket';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Teendő';

  @override
  String get doneSection => 'Kész';

  @override
  String get addReminder => 'Emlékeztető hozzáadása';

  @override
  String get noRemindersYet => 'Még nincs emlékeztető';

  @override
  String get reminderListExplanation =>
      'Kövesd az esedékes dolgokat, például a lakbért, a tartozásokat vagy a költségkeret átnézését, hogy semmi ne maradjon ki.';

  @override
  String get unmark => 'Jelölés törlése';

  @override
  String get markDone => 'Megjelölés késznek';

  @override
  String get holdToDeleteMultiline => 'Törléshez\ntartsd nyomva';

  @override
  String dueNow(String time) {
    return 'Most esedékes — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days napja',
      one: '$days napja',
    );
    return '$_temp0 lejárt — $time';
  }

  @override
  String todayAt(String time) {
    return 'Ma $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Holnap $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days nap',
      one: '$days nap',
    );
    return 'Még $_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Emlékeztető törlése';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Törlöd ezt: „$title”?';
  }

  @override
  String get upgradePlanPageTitle => 'Csomag bővítése';

  @override
  String get upgradeAccountHeading => 'Fiók bővítése';

  @override
  String get inUse => 'Használatban';

  @override
  String expiresOn(String date) {
    return 'Lejár: $date';
  }

  @override
  String get logoutDeviceTooltip => 'Eszköz kijelentkeztetése';

  @override
  String get logoutDeviceTitle => 'Kijelentkezteted ezt az eszközt?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName: ezt az eszközt kijelentkeztetjük, és újra be kell majd jelentkezni rajta.\n\nAz adataidat ez nem érinti: a tárcák, a tranzakciók és a költségkeretek a szerveren maradnak.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '$used/$max eszköz használatban';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Elérted a korlátot. Új eszköz hozzáadása előtt jelentkeztess ki egyet.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max tárca',
      one: '$max tárca',
    );
    return 'Az ingyenes csomagban legfeljebb $_temp0 lehet. Többhöz Premium kell.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Az ingyenes csomagban nem hozhatsz létre kiadási kategóriát. A beépítetteket továbbra is használhatod.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Az ingyenes csomagban nem hozhatsz létre kiadási kategóriát. Válassz beépített kategóriát ehhez: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Az eszközök maximális száma az előfizetésedtől függ.';

  @override
  String get deviceCalculationTitle => 'Hogyan számoljuk az eszközöket?';

  @override
  String get deviceCalculationExplanation =>
      'Minden eszköz egyszer számít, akkor is, ha többször jelentkezel be rajta. Kijelentkezéskor a hely azonnal felszabadul. Az app újratelepítése új eszköznek számít.';

  @override
  String get noDevicesRecordedYet => 'Még nincs rögzített eszköz';

  @override
  String get pullToReloadHint =>
      'Húzd le a frissítéshez. Ha továbbra is üres, próbálj újra bejelentkezni.';

  @override
  String get currentDeviceBadge => 'Ez az eszköz';

  @override
  String lastActive(String label) {
    return 'Aktív: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices eszköz',
      one: '$maxDevices eszköz',
    );
    return 'Elérted a korlátot: $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Válaszd ki a kijelentkeztetendő eszközt, utána ez az eszköz bejelentkezik.';

  @override
  String get phoneNumberLabel => 'Telefonszám';

  @override
  String get phoneNumberHint => 'Pl. 0912345678';

  @override
  String get dateOfBirthLabel => 'Születési dátum';

  @override
  String get notSetYet => 'Nincs megadva';

  @override
  String get addressLabel => 'Cím';

  @override
  String get addressHint => 'Pl. 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Átváltás más pénznemből';

  @override
  String get convertCurrencyTitle => 'Pénznem átváltása';

  @override
  String get convertFromLabel => 'Ettől';

  @override
  String get convertAmountHint => 'Adj meg egy összeget';

  @override
  String get applyAction => 'Alkalmazás';

  @override
  String get checkRateAction => 'Árfolyam megnézése';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Átváltva ebből: $amount, tájékoztató árfolyamon.';
  }

  @override
  String get convertHelperNote =>
      'Csak javaslat az összeg beírásához, az egyenlegeket és az összesítéseket nem módosítja automatikusan.';

  @override
  String get insightWeekTitle => 'Ez a hét és az előző hét';

  @override
  String get insightMonthTitle => 'Ez a hónap és az előző hónap';

  @override
  String get thisWeekLabel => 'Ez a hét';

  @override
  String get lastWeekLabel => 'Előző hét';

  @override
  String get thisMonthLabel => 'Ez a hónap';

  @override
  String get noPreviousPeriodToCompare => 'Az előző időszakról még nincs adat';

  @override
  String get insightHelpText =>
      'Két egymást követő időszak bejövő és kimenő pénzét veti össze. Csak tájékoztató, az egyenlegeket és a mentett összesítéseket nem érinti.';

  @override
  String get settingsTitle => 'Beállítások';

  @override
  String get displaySection => 'Megjelenítés';

  @override
  String get systemSection => 'Rendszer';

  @override
  String get databaseSection => 'Adatbázis';

  @override
  String get firstDayOfWeekLabel => 'A hét első napja';

  @override
  String get weekdayMonday => 'Hétfő';

  @override
  String get weekdaySunday => 'Vasárnap';

  @override
  String get moneyDisplayStyleLabel => 'Összegek megjelenítése';

  @override
  String get moneyAbbreviateLabel => 'Nagy összegek rövidítése';

  @override
  String get moneyShowCurrencyUnitLabel => 'Pénznem megjelenítése';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Tizedesjegyek mindig';

  @override
  String get moneyDecimalSeparatorSection => 'Tizedeselválasztó';

  @override
  String get moneyNegativeStyleSection => 'Pozitív/negatív számok stílusa';

  @override
  String get moneyNegativeStyleDefault => 'Alapértelmezett szín';

  @override
  String get moneyNegativeStyleSign => '+/- előjel használata';

  @override
  String get moneyNegativeStyleParentheses => 'Zárójel használata ( )';

  @override
  String get dateFormatLabel => 'Dátumformátum';

  @override
  String get overviewDisplayModeLabel => 'Áttekintés nézete';

  @override
  String get chooseOverviewDisplayMode => 'Válassz nézetet';

  @override
  String get overviewModeMoneyInOut => 'Bejövő/Kimenő pénz';

  @override
  String get overviewModeBalance => 'Nyitó/Záró egyenleg';

  @override
  String get openingBalanceLabel => 'Nyitó egyenleg';

  @override
  String get closingBalanceLabel => 'Záró egyenleg';

  @override
  String get todayAllowance => 'Ma még elkölthető';

  @override
  String get todayAllowanceOver => 'Túllépted a havi költségkeretet';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days nap',
      one: '$days nap',
    );
    return 'A havi költségkeretek alapján, még $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Havi keretek';

  @override
  String periodLimitTitle(String period) {
    return 'Keretek: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days nap',
      one: '$days nap',
    );
    return 'Még $_temp0, naponta $amount';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days nap',
      one: '$days nap',
    );
    return 'még $_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Havonta';

  @override
  String get budgetGroupOther => 'Más időszakok';

  @override
  String budgetOverBy(String amount) {
    return 'Túllépés: $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Maradt: $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Keret: $amount';
  }

  @override
  String get budgetProjected => 'Várható';

  @override
  String get noBudgetsForFilter =>
      'Ehhez az időszaktípushoz nincs költségkeret';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return '$name költségkeret: maradt $left, ezután $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return '$name költségkeret: maradt $left, ezzel túllépnéd ennyivel: $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return '$name költségkeret: már túllépted ennyivel: $over';
  }

  @override
  String get filterAll => 'Összes';

  @override
  String get filterExpense => 'Kiadás';

  @override
  String get filterIncome => 'Bevétel';

  @override
  String get filterDebt => 'Tartozás';

  @override
  String get filterTransfer => 'Átvezetés';

  @override
  String get noTransactionsOfType =>
      'Ebben az időszakban nincs ilyen típusú tranzakció';

  @override
  String get moneyDifference => 'Különbség';

  @override
  String get otherCategory => 'Egyéb';

  @override
  String get accountGroupMoney => 'A pénzem';

  @override
  String get accountGroupSecurity => 'Biztonság és beállítások';

  @override
  String get freePlanShort => 'Ingyenes';

  @override
  String get yesterdayShort => 'Tegnap';

  @override
  String get todayShort => 'Ma';

  @override
  String get themeDark => 'Sötét';

  @override
  String get themeSystem => 'Rendszer';

  @override
  String get forgotPassword => 'Elfelejtetted a jelszavad?';

  @override
  String get forgotPasswordTitle => 'Elfelejtett jelszó';

  @override
  String get forgotPasswordIntro =>
      'Add meg a regisztrációkor használt e-mail-címed. Küldünk egy linket, amellyel új jelszót állíthatsz be.';

  @override
  String get sendResetLink => 'Link küldése';

  @override
  String get backToLogin => 'Vissza a bejelentkezéshez';

  @override
  String get resendResetLink => 'Nem érkezett meg? Küldés újra';

  @override
  String get resetLinkSentTitle => 'Nézd meg a postafiókod';

  @override
  String resetLinkSentMessage(String email) {
    return 'Ha a(z) $email cím regisztrálva van, pár percen belül megérkezik a visszaállító link. Nézd meg a spam mappát is.';
  }

  @override
  String get deleteAccount => 'Fiók törlése';

  @override
  String get deleteForever => 'Végleges törlés';

  @override
  String get deleteAccountWarningTitle => 'Ez nem vonható vissza';

  @override
  String get deleteAccountWarning =>
      'Az összes tárcád, tranzakciód, költségkereted, célod, emlékeztetőd és a jelenlegi csomagod törlődik a szerverről és erről az eszközről. Ha szeretnél másolatot, előbb exportálj CSV-t.';

  @override
  String get deleteAccountPasswordHint =>
      'A megerősítéshez add meg a jelszavad';

  @override
  String get deleteAccountGoogleHint =>
      'Google-fiókkal regisztráltál, és nincs jelszavad?';

  @override
  String get confirmWithGoogle => 'Megerősítés Google-fiókkal';

  @override
  String get deleteAccountConfirmTitle => 'Törlöd ezt a fiókot?';

  @override
  String get deleteAccountConfirmMessage =>
      'Minden adat azonnal törlődik, és nem állítható vissza.';

  @override
  String get newCategory => 'Új kategória';

  @override
  String get parentCategoryLabel => 'Főkategória';

  @override
  String get noParentCategory => 'Nincs';

  @override
  String get futureTransactionHint =>
      'Ütemezett: az egyenleg csak ezen a napon változik.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Az alkategóriák költéseivel együtt: $names';
  }

  @override
  String get addCategory => 'Kategória hozzáadása';

  @override
  String get editCategory => 'Kategória szerkesztése';

  @override
  String get categoryNameHint => 'Kategória neve';

  @override
  String get categoryGroupLabel => 'Csoport';

  @override
  String get chooseCategoryGroup => 'Válassz egy csoportot';

  @override
  String get chooseIcon => 'Válassz ikont';

  @override
  String get iconGroupFamily => 'Család';

  @override
  String get iconGroupMoney => 'Pénz';

  @override
  String get iconLabel => 'Ikon';

  @override
  String get myCategoriesSection => 'Saját';

  @override
  String get systemCategoriesSection => 'Beépített';

  @override
  String get noCustomCategories =>
      'Még nem hoztál létre kategóriát. Koppints a hozzáadáshoz.';

  @override
  String get categoryHidden => 'Rejtett';

  @override
  String get hideCategory => 'Elrejtés';

  @override
  String get showCategory => 'Megjelenítés újra';

  @override
  String deleteCategoryTitle(String name) {
    return 'Törlöd ezt a kategóriát: $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'A tranzakcióidat és a költségkereteidet ez nem érinti. A használatban lévő kategória csak elrejthető, nem törölhető.';

  @override
  String get accountGroupInfo => 'Információ';

  @override
  String get contactUs => 'Kapcsolat';

  @override
  String get registerAgreement =>
      'A fiók létrehozásával elfogadod a [Felhasználási feltételeket] és az [Adatvédelmi szabályzatot].';

  @override
  String get termsOfUse => 'Felhasználási feltételek';

  @override
  String get privacyPolicy => 'Adatvédelmi szabályzat';

  @override
  String get openSourceLicenses => 'Nyílt forráskódú licencek';

  @override
  String get aboutDescription =>
      'Kövesd a költéseidet, tárcáidat, költségkereteidet és megtakarítási céljaidat.';

  @override
  String get faqCurrencyQ =>
      'Miért nem számít bele az USD tárcám az összesítésbe?';

  @override
  String get faqCurrencyA =>
      'Minden pénznemet külön számolunk, és soha nem váltunk át. Az árfolyamok naponta változnak, így az összevont összeg nem lenne valódi egyenleg.';

  @override
  String get faqFutureQ =>
      'A jövőbeli tranzakciók beleszámítanak a költségkeretembe?';

  @override
  String get faqFutureA =>
      'Még nem. Az előre rögzített tranzakció csak akkor számít elköltöttnek, amikor eljön a napja.';

  @override
  String get faqAllowanceQ =>
      'Hogyan számoljuk a „Ma még elkölthető” összeget?';

  @override
  String get faqAllowanceA =>
      'A havi költségkeretedből megmaradt összeg elosztva a hátralévő napokkal, a mait is beleértve. Ha nincs havi költségkereted, a kártya nem jelenik meg.';

  @override
  String get faqOfflineQ => 'Használhatom az appot offline?';

  @override
  String get faqOfflineA =>
      'Igen, a tárcákat, a tranzakciókat és a költségkereteket: ezeket elküldjük, amint újra online leszel. A kategóriákhoz, az emlékeztetőkhöz és az ismétlődő tranzakciókhoz kapcsolat kell.';

  @override
  String get faqCategoryQ => 'Miért nem törölhetek egy kategóriát?';

  @override
  String get faqCategoryA =>
      'A tranzakcióban, költségkeretben vagy ismétlődésben használt kategória csak elrejthető. Választáskor már nem jelenik meg, de az előzményeid érintetlenek maradnak.';

  @override
  String get faqDeviceQ => 'Elvesznek az adataim, ha telefont cserélek?';

  @override
  String get faqDeviceA =>
      'Nem. Jelentkezz be ugyanazzal a fiókkal, és az adatok maguktól letöltődnek. Előbb nyisd meg az appot online a régi telefonon, hogy az offline rögzített tételek is elmenjenek.';

  @override
  String get comingSoon => 'Hamarosan';

  @override
  String get plansComingSoonMessage =>
      'Ezek a csomagok még készülnek, egyelőre nem vásárolhatók meg. Az ingyenes verzióban minden a megszokott módon működik tovább.';

  @override
  String get transactionTypeLabel => 'Tranzakció típusa';

  @override
  String get categoryTypeLabel => 'Kategória típusa';

  @override
  String get clearFilter => 'Szűrő törlése';

  @override
  String get shareWallet => 'Tárca megosztása';

  @override
  String get inviteByEmail => 'Meghívás e-mailben';

  @override
  String get shareWalletExplanation =>
      'A meghívottaknak el kell fogadniuk a meghívást, mielőtt látnák a tárcát. Láthatják az összes tranzakcióját és az általad létrehozott kategóriák nevét. A tárcát csak te szerkesztheted vagy törölheted, és csak te hívhatsz meg másokat.';

  @override
  String get shareWaiting => 'Elfogadásra vár';

  @override
  String get permissionView => 'Csak megtekintés';

  @override
  String get permissionWrite => 'Hozzáadhat tranzakciókat';

  @override
  String get permissionViewDescription =>
      'Látja az egyenleget és a tranzakciókat, de semmit nem módosíthat.';

  @override
  String get permissionWriteDescription =>
      'Hozzáadhat tranzakciókat, és a sajátjait szerkesztheti vagy törölheti.';

  @override
  String get removeMember => 'Eltávolítás a tárcából';

  @override
  String get cancelInvitation => 'Meghívás visszavonása';

  @override
  String get shareEmptyTitle => 'Ez a tárca még nincs megosztva';

  @override
  String get shareEmptyHint =>
      'Hívj meg valakit e-mailben, hogy együtt kövessétek ezt a tárcát.';

  @override
  String get inviteEmailHint => 'A meghívott e-mail-címe';

  @override
  String get inviteExplanation =>
      'E-mailt kap, és az appban is látja a meghívást, ha pontosan ezzel az e-mail-címmel van bejelentkezve. Ha nincs fiókja, akkor látja, miután ezzel az e-mail-címmel regisztrált.';

  @override
  String get sendInvitation => 'Meghívás küldése';

  @override
  String get walletInvitations => 'Tárcameghívások';

  @override
  String get noInvitationsTitle => 'Nincs meghívás';

  @override
  String get noInvitationsHint =>
      'Ha valaki meghív egy közös tárcába, itt fog megjelenni.';

  @override
  String get declineInvitation => 'Elutasítás';

  @override
  String get acceptInvitation => 'Elfogadás';

  @override
  String get sharedWithMe => 'Veled megosztva';

  @override
  String get walletOwnerLabel => 'Tulajdonos';

  @override
  String get yourPermissionLabel => 'A jogosultságod';

  @override
  String get leaveWallet => 'Kilépés a tárcából';

  @override
  String get readOnlyTransactionNote =>
      'Ezt a tranzakciót csak megtekintheted.';

  @override
  String changePermissionTo(String permission) {
    return 'Módosítás erre: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name többé nem látja ezt a tárcát. Az általa hozzáadott tranzakciók megmaradnak.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'A(z) $email címre küldött meghívás többé nem lesz érvényes.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Meghívó: $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count függőben';
  }

  @override
  String get walletEventsShared =>
      'Akik közösen használnak egy tárcát, az ahhoz rendelt eseményeket is látják.';

  @override
  String walletOfOwner(String name) {
    return 'Tulajdonos: $name';
  }

  @override
  String recordedBy(String name) {
    return 'rögzítette: $name';
  }

  @override
  String get recordedByMe => 'Te adtad hozzá';

  @override
  String get recorder => 'Hozzáadta';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Többé nem látod ezt a tárcát: $wallet. Az általad hozzáadott tranzakciók a tárcában maradnak (tulajdonos: $owner).';
  }

  @override
  String get verifyEmail => 'E-mail-cím megerősítése';

  @override
  String get emailNotVerified => 'Nincs megerősítve';

  @override
  String get wrongEmailGoBack =>
      'Rossz az e-mail-cím? Menj vissza, és javítsd ki';

  @override
  String get verifyEmailReason =>
      'A tárcameghívásokat e-mailben küldjük, ezért az appnak tudnia kell, hogy ez a cím a tiéd.';

  @override
  String get verifyEmailToSeeInvitations =>
      'A meghívások megtekintéséhez erősítsd meg az e-mail-címed';

  @override
  String verificationCodeSent(String email) {
    return '6 jegyű kódot küldtünk ide: $email. A kód 15 percig érvényes. Nézd meg a spam mappát is.';
  }

  @override
  String get resendCode => 'Kód újraküldése';

  @override
  String resendCodeIn(int seconds) {
    return 'Újraküldés $seconds mp múlva';
  }

  @override
  String get confirmCode => 'Megerősítés';

  @override
  String get appLock => 'Alkalmazászár';

  @override
  String get appLockWithPin => 'Zárolás PIN-kóddal';

  @override
  String get appLockOn => 'Be';

  @override
  String get appLockOff => 'Ki';

  @override
  String get appLockExplain =>
      'Az app zárolódik, ha újra megnyitod, vagy ha legalább 30 másodpercre elhagyod. A kijelentkezés kikapcsolja a zárat.';

  @override
  String get unlockWithBiometrics => 'Feloldás ujjlenyomattal vagy arccal';

  @override
  String get biometricReason => 'Igazold magad az app megnyitásához';

  @override
  String get changePin => 'PIN-kód módosítása';

  @override
  String get createPin => 'PIN-kód létrehozása';

  @override
  String get createPinHint =>
      'Válassz olyan számjegyeket, amelyeket csak te tudsz';

  @override
  String get repeatPin => 'PIN-kód ismétlése';

  @override
  String get repeatPinHint => 'Add meg újra ugyanazokat a számjegyeket';

  @override
  String get useFourDigitPin => '4 számjegyű PIN-kód használata';

  @override
  String get useSixDigitPin => '6 számjegyű PIN-kód használata';

  @override
  String get enterPin => 'Add meg a PIN-kódot';

  @override
  String get enterCurrentPin => 'Add meg a jelenlegi PIN-kódot';

  @override
  String get wrongPin => 'Hibás PIN-kód';

  @override
  String get pinMismatch => 'A PIN-kódok nem egyeznek. Kezdd elölről.';

  @override
  String get pinTooEasy =>
      'Ez a PIN-kód túl könnyen kitalálható. Válassz másikat.';

  @override
  String get pinErase => 'Egy számjegy törlése';

  @override
  String get forgotPin => 'Elfelejtett PIN-kód';

  @override
  String get forgotPinExplain =>
      'Kijelentkeztetünk. Jelentkezz be újra a belépéshez és új PIN-kód beállításához. Az eszközön lévő adatok megmaradnak.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds másodperc',
      one: '$seconds másodperc',
    );
    return 'Túl sok hibás próbálkozás. Próbáld újra $_temp0 múlva.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count/$total számjegy megadva';
  }

  @override
  String get debtBook => 'Adósságnapló';

  @override
  String get addDebt => 'Tartozás hozzáadása';

  @override
  String get debtOwedToMe => 'Nekem tartoznak';

  @override
  String get debtIOwe => 'Én tartozom';

  @override
  String get debtSettled => 'Rendezve';

  @override
  String get debtTheyOweMe => 'Még tartozik nekem';

  @override
  String get debtIOweThem => 'Még tartozom';

  @override
  String get debtCollect => 'Visszakapott összeg rögzítése';

  @override
  String get debtRepay => 'Törlesztés rögzítése';

  @override
  String get debtSetReminder => 'Emlékeztető beállítása';

  @override
  String get debtPerson => 'Adós/hitelező';

  @override
  String get debtPersonHint => 'Adj meg egy nevet';

  @override
  String debtSamePerson(String name) {
    return 'Az adósságnaplóban már szereplő név használata: $name';
  }

  @override
  String get debtRename => 'Átnevezés vagy összevonás';

  @override
  String debtMergeWith(String target) {
    return 'Összevonás vele: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Átnevezed? $source → $target';
  }

  @override
  String debtRenameNote(String source) {
    return '$source összes kölcsöne és törlesztése az új nevet kapja.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return '$source összes kölcsöne és törlesztése átkerül ide: $target. Csak akkor vond össze őket, ha ugyanarról a személyről van szó, mert ez nem vonható vissza.';
  }

  @override
  String get debtDueDate => 'Határidő';

  @override
  String get debtNoDueDate => 'Nincs határidő';

  @override
  String get debtClearDueDate => 'Határidő törlése';

  @override
  String get debtDueToday => 'Ma esedékes';

  @override
  String get debtUnnamed => 'Nincs név';

  @override
  String get debtUnnamedHint =>
      'Adj meg nevet, hogy bekerüljön az adósságnaplóba';

  @override
  String get debtNotCountedYet => 'jövőbeli, még nem számít bele';

  @override
  String get debtPersonEmpty => 'Itt nem maradt semmi.';

  @override
  String get debtBookEmpty =>
      'Még nincs tartozás. Rögzítsd névvel a kölcsönadott vagy kölcsönkért pénzt, és az app követi, mennyi van hátra.';

  @override
  String get debtBookExplain =>
      'Az egyenlegek a névvel ellátott Tartozás tranzakciókból adódnak. Ha egy részt visszafizettek, rögzítsd ugyanazzal a névvel a visszakapott összeget vagy a törlesztést. A kamatot külön bevételként vagy kiadásként rögzítsd.';

  @override
  String debtDueOn(String date) {
    return 'Esedékes: $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days napja lejárt',
      one: '$days napja lejárt',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tartozás név nélkül',
      one: '$count tartozás név nélkül',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Visszakérés tőle: $name, $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Törlesztés neki: $name, $amount';
  }

  @override
  String get quickEntry => 'Gyors bevitel';

  @override
  String get quickEntryHint => 'pl. kávé 800';

  @override
  String get quickEntryExamples =>
      'Írj be egy sort összeggel, és az app kiválasztja a kategóriát:\n• ebéd 2500 tegnap\n• benzin 15000 hétfőn\n• kölcsönadtam Péternek 5000';

  @override
  String get quickEntryNoAmount => 'Még nincs összeg';

  @override
  String get quickEntryEditMore => 'További szerkesztés';

  @override
  String get quickEntryDate => 'Dátum';

  @override
  String get importFile => 'Importálás CSV/Excel fájlból';

  @override
  String get importIntro =>
      'Hozd át a tranzakciókat másik appból vagy táblázatból.';

  @override
  String get importHelp =>
      '.xlsx vagy .csv fájl dátum- és összegoszloppal. Ha van kategória-, tárca- és megjegyzésoszlop, azokat is felhasználjuk.\n\nImportálás előtt mindent átnézhetsz, és közvetlenül utána vissza is vonhatod.';

  @override
  String get importChooseFile => 'Fájl kiválasztása';

  @override
  String get importOtherFile => 'Másik fájl kiválasztása';

  @override
  String get importNeedWallet =>
      'Importálás előtt hozz létre legalább egy tárcát.';

  @override
  String get importColumns => 'A fájl oszlopai';

  @override
  String get importColumnsMissing =>
      'Add meg, melyik oszlopban van a dátum és az összeg.';

  @override
  String get importColumnNone => 'Nincs';

  @override
  String get importFieldDate => 'Dátum';

  @override
  String get importFieldAmount => 'Összeg';

  @override
  String get importFieldMoneyIn => 'Bejövő pénz';

  @override
  String get importFieldMoneyOut => 'Kimenő pénz';

  @override
  String get importFieldType => 'Típus (bevétel/kiadás)';

  @override
  String get importFieldCategory => 'Kategória';

  @override
  String get importFieldWallet => 'Tárca';

  @override
  String get importFieldCurrency => 'Pénznem';

  @override
  String get importFieldNote => 'Megjegyzés';

  @override
  String get importFieldPerson => 'Adós/hitelező';

  @override
  String get importFieldDueDate => 'Határidő';

  @override
  String get importWallets => 'Importálás ebbe a tárcába';

  @override
  String get importWalletUnnamed => 'Összes tranzakció';

  @override
  String get importCategories => 'Az appban még nem szereplő kategóriák';

  @override
  String get importCategoryUnnamed => 'Nincs megadva kategória';

  @override
  String get importSimilarNames => 'Hasonló nevek';

  @override
  String get importSimilarNamesHelp =>
      'Kapcsold be, ha ugyanarról a személyről van szó, hogy az adósságnapló ne vegye két embernek.';

  @override
  String importRecordAs(String name, String target) {
    return 'Rögzítés más néven: $name → $target';
  }

  @override
  String get importKeepBalance => 'Tárcaegyenlegek megtartása';

  @override
  String get importKeepBalanceHelp =>
      'Kapcsold be, ha a tárcák egyenlege már helyes: az app az első tranzakció elé egy kiigazítást tesz. Új, üres tárcánál kapcsold ki.';

  @override
  String get importBalanceAfter => 'Egyenleg importálás után';

  @override
  String get importSample => 'Előnézet';

  @override
  String get importNothing => 'Nincs új importálható tranzakció.';

  @override
  String get importTransfersNote =>
      'Az átvezetéseket egyenlegkiigazításként mentjük, nem bevételként vagy kiadásként.';

  @override
  String get importUndo => 'Visszavonás';

  @override
  String get importUndone =>
      'Visszavonva. Az újonnan létrehozott kategóriák megmaradtak.';

  @override
  String get importFinish => 'Kész';

  @override
  String get importNoGroup =>
      'A kategóriacsoportok még nem töltődtek be. Csatlakozz az internethez, és próbáld újra.';

  @override
  String importCategoryNew(String name) {
    return 'Létrehozás: „$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakció',
      one: '$count tranzakció',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sort',
      one: '$count sort',
    );
    return '$_temp0 nem sikerült importálni';
  }

  @override
  String importIssueLine(int line, String reason) {
    return '$line. sor: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakció',
      one: '$count tranzakció',
    );
    return 'Kihagyva $_temp0, amely már szerepel a nyilvántartásodban.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakció',
      one: '$count tranzakció',
    );
    return '$_temp0 importálása';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakció',
      one: '$count tranzakció',
    );
    return '$_temp0 importálva';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakció',
      one: '$count tranzakció',
    );
    return '$_temp0, $from – $to';
  }

  @override
  String get events => 'Események';

  @override
  String get eventAdd => 'Esemény hozzáadása';

  @override
  String get eventNew => 'Új esemény';

  @override
  String get eventEdit => 'Esemény szerkesztése';

  @override
  String get eventEmpty => 'Még nincs esemény';

  @override
  String get eventExplanation =>
      'Gyűjtsd egybe egy alkalom, például egy utazás vagy esküvő bevételeit és kiadásait, hogy lásd, mennyibe került.';

  @override
  String get eventRunning => 'Folyamatban';

  @override
  String get eventFinished => 'Véget ért';

  @override
  String get eventLoadFailed => 'Nem sikerült betölteni az eseményeket';

  @override
  String get eventName => 'Esemény neve';

  @override
  String get eventNameHint => 'Például: Utazás Da Nangba';

  @override
  String get eventStart => 'Kezdő dátum';

  @override
  String get eventEnd => 'Záró dátum';

  @override
  String get eventNoEnd => 'Nincs megadva';

  @override
  String get eventWallet => 'Tárca';

  @override
  String get eventAllWallets => 'Összes tárcám';

  @override
  String get eventEndBeforeStart =>
      'A záró dátum nem lehet korábbi a kezdő dátumnál.';

  @override
  String eventFromDate(String date) {
    return 'Innen: $date';
  }

  @override
  String get eventSpent => 'Elköltve';

  @override
  String get eventReceived => 'Beérkezett';

  @override
  String get eventNothingYet => 'Nincs tranzakció';

  @override
  String get eventNoTransactions =>
      'Még nincs tranzakció. Tranzakció hozzáadásakor a további részleteknél válaszd ki ezt az eseményt, vagy kapcsold be az utazási módot, és magától kiválasztódik.';

  @override
  String get eventNone => 'Nincs esemény';

  @override
  String get eventChoose => 'Válassz eseményt';

  @override
  String get eventDeleteTitle => 'Esemény törlése';

  @override
  String eventDeleteMessage(String name) {
    return 'Törlöd ezt: „$name”? A tranzakciói megmaradnak a nyilvántartásodban.';
  }

  @override
  String get travelMode => 'Utazási mód';

  @override
  String get travelModeHelp =>
      'Az új tranzakciók automatikusan ehhez az eseményhez kerülnek. Az esemény végén kikapcsol.';

  @override
  String get travelModeOn => 'Be';

  @override
  String get moreDetails => 'További részletek';

  @override
  String get excludeFromReport => 'Kizárás a jelentésből';

  @override
  String get excludeFromReportHelp =>
      'A tárca egyenlegét módosítja, de nem számít bele a bevételbe, a kiadásba, a költségkeretekbe és a jelentésekbe.';

  @override
  String get excludedIncomeRow => 'Jelentésből kizárt bevétel';

  @override
  String get excludedExpenseRow => 'Jelentésből kizárt kiadás';

  @override
  String get transferFee => 'Átvezetési díj';

  @override
  String get transferFeeAdd => 'Díj hozzáadása';

  @override
  String get transferFeeHelp =>
      'A díjat külön kiadásként rögzítjük a forrástárcában.';

  @override
  String get transferFeeCategory => 'Díj kategóriája';

  @override
  String get transferFeeNote => 'Átvezetési díj';

  @override
  String suggestedCategory(String name) {
    return 'Javaslat: $name';
  }

  @override
  String get walletTypeCredit => 'Hitelkártya';

  @override
  String get walletTypeCreditSubtitle =>
      'Kövesd a keretet, a tartozásodat és a fizetési határidőt';

  @override
  String get creditLimit => 'Hitelkeret';

  @override
  String get creditOwed => 'Tartozás összege';

  @override
  String get creditOwedAtStart => 'Kezdő tartozás';

  @override
  String get creditOwedHelp =>
      'Add meg a legutóbbi számlakivonatod egyenlegét. Minden kártyás kiadás növeli a tartozásod; ha pénzt vezetsz át a kártyára, azzal törlesztesz.';

  @override
  String get creditAvailable => 'Elérhető hitelkeret';

  @override
  String get statementDay => 'Zárónap';

  @override
  String get paymentDueDay => 'Fizetési határnap';

  @override
  String dayOfEveryMonth(int day) {
    return 'Minden hónap $day. napja';
  }

  @override
  String get dayOfMonthNote =>
      'Ha egy hónapban nincs ilyen nap, a hónap utolsó napja érvényes.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days nap múlva',
      one: 'holnap',
      zero: 'ma',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days nap múlva esedékes',
      one: 'holnap esedékes',
      zero: 'ma esedékes',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Tartozásod: $amount';
  }

  @override
  String get nextDueDate => 'Következő fizetési határidő';

  @override
  String get payCredit => 'Kártya törlesztése';

  @override
  String get archived => 'Archivált';

  @override
  String get archiveWallet => 'Tárca archiválása';

  @override
  String get unarchiveWallet => 'Tárca használata újra';

  @override
  String archiveWalletTitle(String name) {
    return 'Archiválod ezt a tárcát: $name?';
  }

  @override
  String get archiveWalletMessage =>
      'A tárca eltűnik a választólistákból, és nem számít bele a teljes egyenlegedbe. Korábbi tranzakciói a nyilvántartásban és a jelentésekben maradnak.\n\nA tárca ismétlődő tranzakciói kikapcsolnak. Ha újra használod a tárcát, neked kell visszakapcsolnod őket.';

  @override
  String get archivedWalletNote =>
      'Ez a tárca archivált, ezért nem adhatsz hozzá tranzakciót.';

  @override
  String get walletEditHint =>
      'Az átrendezéshez húzd a bal oldali fogantyút. Kapcsold ki a kapcsolót, ha a tárca ne számítson bele az összesítésbe.';

  @override
  String get walletCategories => 'Tárca kategóriái';

  @override
  String get walletCategoriesAll => 'Minden kategória használatban';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategória',
      one: '$count kategória',
    );
    return '$_temp0 kikapcsolva';
  }

  @override
  String get walletCategoriesHelp =>
      'A kikapcsolt kategóriák többé nem jelennek meg, amikor tranzakciót adsz ehhez a tárcához. A korábbi tranzakciók és jelentések nem változnak.';

  @override
  String get turnAllOn => 'Mind bekapcsolása';

  @override
  String get turnAllOff => 'Mind kikapcsolása';

  @override
  String get categoryWallets => 'Ezt használó tárcák';

  @override
  String get categoryWalletsHelp =>
      'Ha egy tárcánál kikapcsolod, a kategória ott többé nem jelenik meg tranzakció hozzáadásakor. A korábbi tranzakciók és jelentések nem változnak.';

  @override
  String get mergeCategory => 'Egyesítés másikkal';

  @override
  String get mergeAction => 'Egyesítés';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Egyesíted ezt: $source, ezzel: $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakció',
      one: '$count tranzakció',
    );
    return '$_temp0 átkerül ide: $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alkategória',
      one: '$count alkategória',
    );
    return '$_temp0 átkerül ide: $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count költségkeret',
      one: '$count költségkeret',
    );
    return '$_temp0 átkerül ide: $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count költségkeret',
      one: '$count költségkeret',
    );
    return '$_temp0 törlődik, mert ennek már van költségkerete arra az időszakra: $target.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'A(z) $source kategória törlődik. Ez nem vonható vissza.';
  }

  @override
  String get noMergeTarget =>
      'Nincs azonos típusú kategória, amellyel egyesíthetnéd.';

  @override
  String get sortCategories => 'Rendezés';

  @override
  String get sortByName => 'Név szerint';

  @override
  String get sortByFrequency => 'Leggyakoribb';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tranzakció',
      one: '$countString tranzakció',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Nap végi egyenleg';

  @override
  String get viewMode => 'Nézet';

  @override
  String get viewByTransaction => 'Tranzakciónként';

  @override
  String get viewByCategory => 'Kategóriánként';

  @override
  String get viewCalendar => 'Naptár';

  @override
  String get calendarTitle => 'Tranzakciónaptár';

  @override
  String get calendarDayEmpty => 'Ezen a napon nincs tranzakció.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'A napok cellái csak ezt mutatják: $currency. Koppints egy napra az összes tranzakcióhoz.';
  }

  @override
  String get advancedSearch => 'Részletes keresés';

  @override
  String get searchResults => 'Keresési találatok';

  @override
  String get searchResetFilters => 'Visszaállítás';

  @override
  String get allCategoriesOption => 'Összes kategória';

  @override
  String get amountFrom => 'Összeg ettől';

  @override
  String get amountTo => 'Összeg eddig';

  @override
  String get anyDate => 'Bármennyi';

  @override
  String get amountRangeInvalid =>
      'Az alsó összeg nem haladhatja meg a felsőt.';

  @override
  String get searchNothingFound =>
      'Nincs találat. Próbáld kevesebb feltétellel.';

  @override
  String get searchTotalsNote =>
      'A bejövő és kimenő pénzben nincsenek benne az átvezetések, az egyenlegkiigazítások és a jelentésből kizárt tranzakciók.';

  @override
  String get duplicateTitle => 'Tranzakció másolása';

  @override
  String get duplicateNotCopied => 'A fotókat és a határidőt nem másoljuk.';

  @override
  String get duplicateEditFirst => 'Szerkesztés mentés előtt';

  @override
  String get duplicateDone => 'Tranzakció lemásolva';

  @override
  String duplicateDoneOn(String date) {
    return 'Az új tranzakció dátuma: $date.';
  }

  @override
  String get viewAction => 'Megtekintés';

  @override
  String get previousDay => 'Előző nap';

  @override
  String get nextDay => 'Következő nap';

  @override
  String get photos => 'Fotók';

  @override
  String photosHelp(int max) {
    return 'Nyugták, számlák... legfeljebb $max fotó.';
  }

  @override
  String get addPhoto => 'Fotó hozzáadása';

  @override
  String get removePhoto => 'Fotó eltávolítása';

  @override
  String get takePhoto => 'Fotó készítése';

  @override
  String get chooseFromLibrary => 'Választás a galériából';

  @override
  String get photoOpenFailed =>
      'Nem sikerült megnyitni a kamerát vagy a galériát. Ellenőrizd az app engedélyeit az eszköz beállításaiban.';

  @override
  String photoUnsupported(int size) {
    return 'Ez a fotó nem használható. Válassz $size MB alatti JPG, PNG vagy WebP képet.';
  }

  @override
  String get photoLoadFailed => 'A fotó nem töltődött be';

  @override
  String photoCounter(int index, int total) {
    return '$index/$total. fotó';
  }

  @override
  String get budgetScopeTitle => 'Mire vonatkozik a költségkeret?';

  @override
  String get budgetScopeTotalHelp => 'Az időszak összes költése';

  @override
  String get budgetScopeCategoriesHelp =>
      'Egy vagy több kategória közös kerettel';

  @override
  String get remainingCategories => 'Többi kategória';

  @override
  String get budgetScopeRemainingHelp =>
      'Költések azokban a kategóriákban, amelyeknek erre az időszakra nincs saját költségkeretük';

  @override
  String doneWithCount(int count) {
    return 'Kész ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Ebbe tartozik: $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Már van „$name” költségkeret erre: $range. Szerkeszd azt, vagy válassz más kategóriát vagy időszakot.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names és még $count';
  }

  @override
  String get finishedBudgets => 'Lezárult költségkeretek';

  @override
  String get noFinishedBudgets =>
      'Még nincs lezárult költségkeret. Az időszakuk végén itt jelennek meg.';

  @override
  String get firstDayOfMonthLabel => 'A hónap első napja';

  @override
  String get firstDayOfMonthHelp =>
      'Válaszd ki a fizetésnapodat, így az „Ez a hónap” attól a naptól a következő hónapban az azt megelőző napig tart. Az áttekintésre, a tranzakciókra, a jelentésekre és az új költségkeretekre vonatkozik ezen az eszközön. A meglévő költségkeretek időszaka nem változik.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Az előző $count hónap átlaga',
      one: 'Az előző hónap átlaga',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Előző hónap';

  @override
  String get byMemberTitle => 'Tagonként';

  @override
  String get byMemberMe => 'Te';

  @override
  String get bills => 'Számlák';

  @override
  String get billAdd => 'Számla hozzáadása';

  @override
  String get billEdit => 'Számla szerkesztése';

  @override
  String get billEmpty => 'Még nincs számla';

  @override
  String get billExplanation =>
      'Áram, víz, internet, tandíj... Emlékeztetőt kapsz, ha egy számla esedékes, és csak akkor rögzítjük, ha a Fizetés gombra koppintasz.';

  @override
  String get billOverdue => 'Lejárt';

  @override
  String get billDueSoon => '7 napon belül esedékes';

  @override
  String get billLater => 'Közelgő';

  @override
  String get billFinished => 'Befejezett';

  @override
  String get billPay => 'Fizetés';

  @override
  String get billSkip => 'Időszak kihagyása';

  @override
  String billSkipTitle(String date) {
    return 'Kihagyod ezt az időszakot: $date?';
  }

  @override
  String get billSkipMessage =>
      'A számla a következő időszakra lép, és nem rögzítünk kiadást.';

  @override
  String get billFinish => 'Számla befejezése';

  @override
  String get billResume => 'Számla folytatása';

  @override
  String get billDeleteTitle => 'Törlöd a számlát?';

  @override
  String billDeleteMessage(String name) {
    return 'Törlöd ezt: „$name”? A már rögzített fizetések a tranzakcióid között maradnak.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Esedékes: $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days napja',
      one: '$days napja',
    );
    return '$_temp0 lejárt';
  }

  @override
  String billLastPaid(String date) {
    return 'Utolsó lezárt időszak: $date';
  }

  @override
  String get billFirstDue => 'Első határidő';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count befizetendő számla',
      one: '$count befizetendő számla',
    );
    return '$_temp0';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor: emlékeztet a fizetésre: $amount ($category), innen: $wallet. Az összeget minden fizetéskor módosíthatod.';
  }

  @override
  String billActionFailed(String message) {
    return 'Nem sikerült: $message';
  }

  @override
  String get exportFile => 'Exportálás CSV/Excel fájlba';

  @override
  String get exportTitle => 'Tranzakciók exportálása';

  @override
  String get exportRange => 'Időtartam';

  @override
  String get exportAllTime => 'Teljes időszak';

  @override
  String get exportLastMonth => 'Előző hónap';

  @override
  String get exportThisYear => 'Ez az év';

  @override
  String get exportCustomRange => 'Egyéni';

  @override
  String get exportType => 'Tranzakció típusa';

  @override
  String get exportAllTypes => 'Összes';

  @override
  String get exportFormat => 'Formátum';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranzakciót',
      one: '$count tranzakciót',
    );
    return '$_temp0 exportálunk.';
  }

  @override
  String get exportNothing => 'Nincs a választásnak megfelelő tranzakció.';

  @override
  String get exportTypeNote =>
      'Az átvezetések és az egyenlegkiigazítások csak az „Összes” beállításnál kerülnek bele.';

  @override
  String get exportOfflineNote =>
      'Offline vagy, ezért a fájlban csak az ezen az eszközön meglévő adatok lesznek.';

  @override
  String get exportAction => 'Exportálás';

  @override
  String exportFailed(String message) {
    return 'Nem sikerült exportálni: $message';
  }

  @override
  String get widgetAdd => 'Tranzakció hozzáadása';

  @override
  String get agree => 'Elfogadom';

  @override
  String get send => 'Küldés';

  @override
  String get skip => 'Kihagyás';

  @override
  String get viewPlans => 'Csomagok megtekintése';

  @override
  String get aiUnavailable =>
      'Ez a funkció nem érhető el. Ellenőrizd a kapcsolatot, és próbáld újra később.';

  @override
  String get aiNeedsPremium =>
      'A nyugtaszkenneléshez és az AI-asszisztenshez Premium csomag kell.';

  @override
  String get aiConsentTitle => 'Adatok küldése AI-szolgáltatásnak';

  @override
  String get aiConsentBody =>
      'A funkció használatához az app elküldi a beszkennelt nyugták fotóit, a kérdéseidet és a nyilvántartásod kapcsolódó adatait (összegek, kategóriák, megjegyzések, tárcanevek, azok neve, akiknek tartozol vagy kölcsönadsz) a Claude AI-szolgáltatásnak, amelyet az Anthropic üzemeltet az USA-ban.\n\nAz app szervere nem tárolja a beszélgetést. Az Anthropic legfeljebb 30 napig őrizheti meg az adatokat.\n\nEzt bármikor kikapcsolhatod a Beállításokban.';

  @override
  String get aiConsentSetting => 'Adatok küldése az AI-nak';

  @override
  String get aiConsentOn => 'Engedélyezve';

  @override
  String get aiConsentOff => 'Nincs engedélyezve';

  @override
  String get aiConsentRevoke =>
      'A nyugtaszkennelés és az asszisztens nem működik, amíg újra el nem fogadod.';

  @override
  String get turnOff => 'Kikapcsolás';

  @override
  String get scanReceipt => 'Nyugta szkennelése';

  @override
  String get readingReceipt => 'Nyugta beolvasása...';

  @override
  String get receiptNoAmount =>
      'A nyugtán lévő összeg nem olvasható. Add meg kézzel.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'A nyugta pénzneme $currency, de nincs $currency tárcád. Az eredeti összeg a megjegyzésben van; add meg az átváltott összeget.';
  }

  @override
  String get assistant => 'AI-asszisztens';

  @override
  String get assistantIntro =>
      'Kérdezz a költéseidről a saját szavaiddal. Az asszisztens csak olvassa a nyilvántartásodat, soha nem ad hozzá és nem módosít semmit.';

  @override
  String get assistantSampleTop =>
      'Mire költöttem a legtöbbet ebben a hónapban?';

  @override
  String get assistantSampleCompare =>
      'Hol költök többet, mint az előző hónapban?';

  @override
  String get assistantSampleBudget => 'Melyik költségkeret fogy el hamarosan?';

  @override
  String get assistantHint => 'Írj be egy kérdést';

  @override
  String get assistantThinking => 'Nyilvántartás átnézése...';

  @override
  String get assistantDisclaimer =>
      'Az AI tévedhet. A fontos számokat ellenőrizd.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kérdésed',
      one: '$count kérdésed',
    );
    return 'Ma még $_temp0 maradt.';
  }

  @override
  String get bankInbox => 'Banki tranzakciók';

  @override
  String bankItemsWaiting(int count) {
    return '$count átnézendő banki tranzakció';
  }

  @override
  String get bankInboxEmpty =>
      'Nincs átnéznivaló. Ha a bankod bejövő vagy kimenő pénzt jelez, itt jelenik meg, hogy jóváhagyd.';

  @override
  String get bankRecord => 'Rögzítés';

  @override
  String get bankMaybeRecorded =>
      'A nyilvántartásodban erre a napra már szerepel ugyanez az összeg.';

  @override
  String get bankNeedsVndWallet => 'Kell egy még nem összekapcsolt VND tárca.';

  @override
  String get bankReadTitle => 'Banki értesítések olvasása';

  @override
  String get bankReadSubtitle => 'Ezen az eszközön dolgozzuk fel';

  @override
  String get bankReadDisclosure =>
      'Az app a banki és e-tárca-alkalmazások értesítéseit olvassa, hogy megtalálja a bejövő és kimenő pénzt, akkor is, ha az app be van zárva.\n\nAz értesítések ezen az eszközön maradnak, soha nem kerülnek a szerverre. Az app nem őrzi meg az OTP-kódot tartalmazó értesítéseket, és a többi alkalmazást figyelmen kívül hagyja.\n\nA következő képernyőn kapcsold be ezt az appot az Android listájában.';

  @override
  String get bankReadOffTitle => 'Értesítések olvasásának leállítása';

  @override
  String get bankReadOffBody =>
      'Az értesítésekből származó, még nem rögzített tételek törlődnek. A rögzített tranzakciók megmaradnak.';

  @override
  String get bankLinks => 'Bankkapcsolatok';

  @override
  String get bankLinksSubtitle => 'Tranzakciók fogadása SePayen keresztül';

  @override
  String get bankLinkIntro =>
      'A SePay egyenlegváltozásokat követő szolgáltatás. Ott nyitsz fiókot, és ott kapcsolod össze a bankodat. Ez az app soha nem kéri és nem látja a banki jelszavad.';

  @override
  String get bankLinkAdd => 'Tárca összekapcsolása';

  @override
  String get bankLinkPickWallet => 'A bankszámla tárcája';

  @override
  String get bankLinkWaiting => 'Még nem érkezett tranzakció';

  @override
  String bankLinkLast(String date) {
    return 'Utoljára érkezett: $date';
  }

  @override
  String get bankLinkNewKey => 'Új kulcs';

  @override
  String get bankLinkNewKeyConfirm =>
      'A régi kulcs nem működik többé. Illeszd be az új kulcsot a SePaybe, hogy továbbra is érkezzenek a tranzakciók.';

  @override
  String get bankLinkRemove => 'Leválasztás';

  @override
  String get bankLinkRemoveConfirm =>
      'A tárcához tartozó, még nem rögzített tételek törlődnek. A rögzített tranzakciók megmaradnak.';

  @override
  String get bankLinkStep1 =>
      'Hozz létre fiókot a sepay.vn oldalon, és add hozzá a bankszámládat.';

  @override
  String get bankLinkStep2 =>
      'Nyisd meg a WebHooks részt, adj hozzá egy webhookot, és válaszd a bejövő és a kimenő pénzt is.';

  @override
  String get bankLinkStep3 => 'Illeszd be az alábbi címet hívandó URL-ként.';

  @override
  String get bankLinkStep4 =>
      'Válaszd az API Key hitelesítést, és illeszd be az alábbi kulcsot.';

  @override
  String get bankLinkUrl => 'Webhook címe';

  @override
  String get bankLinkKey => 'Kulcs';

  @override
  String get bankLinkKeyOnce =>
      'A kulcs csak egyszer látható. Akinél megvan, hamis tételeket küldhet az átnézendő listádra, ezért tartsd titokban.';

  @override
  String get bankNeedsWallet => 'A rögzítéshez VND tárca kell.';

  @override
  String get errorUnexpected => 'Valami hiba történt. Próbáld újra.';

  @override
  String get errorTimeout =>
      'A szerver túl lassan válaszolt. Ellenőrizd a kapcsolatot, és próbáld újra.';

  @override
  String get errorOffline =>
      'A szerver nem érhető el. Ellenőrizd a kapcsolatot, és próbáld újra.';

  @override
  String get errorCancelled => 'A kérés megszakadt.';

  @override
  String get errorInsecure => 'A szerverkapcsolat nem biztonságos.';

  @override
  String get errorDeviceLimit => 'Elérted a csomagod eszközkorlátját.';

  @override
  String get errorBadRequest => 'Néhány adat érvénytelen.';

  @override
  String get errorSessionExpired =>
      'A munkameneted lejárt. Jelentkezz be újra.';

  @override
  String get errorForbidden => 'Ehhez nincs jogosultságod.';

  @override
  String get errorNotFound => 'Nincs találat.';

  @override
  String get errorConflict => 'Ez már létezik.';

  @override
  String get errorServer => 'A szerver hibába ütközött. Próbáld újra később.';

  @override
  String get typeDebt => 'Kölcsön';

  @override
  String get typeTransferOut => 'Kimenő átvezetés';

  @override
  String get typeTransferIn => 'Bejövő átvezetés';

  @override
  String get transferInTitle => 'Átvezetés érkezett';

  @override
  String transferTo(String wallet) {
    return 'Ide: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Innen: $wallet';
  }

  @override
  String get periodFuture => 'Közelgő';

  @override
  String get periodThisQuarter => 'Ez a negyedév';

  @override
  String get periodLastQuarter => 'Előző negyedév';

  @override
  String get periodLastYear => 'Előző év';

  @override
  String get modeDay => 'Naponként';

  @override
  String get modeWeek => 'Hetenként';

  @override
  String get modeMonth => 'Havonként';

  @override
  String get modeQuarter => 'Negyedévenként';

  @override
  String get modeYear => 'Évenként';

  @override
  String get modeCustom => 'Egyéni időszak';

  @override
  String get periodAll => 'Teljes időszak';

  @override
  String get freqDaily => 'Naponta';

  @override
  String get freqWeekly => 'Hetente';

  @override
  String get freqBiweekly => 'Kéthetente';

  @override
  String get freqMonthly => 'Havonta';

  @override
  String get freqQuarterly => 'Negyedévente';

  @override
  String get freqYearly => 'Évente';

  @override
  String get reminderTypeGoal => 'Cél';

  @override
  String get unknownDevice => 'Névtelen eszköz';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count napja',
      one: '$count napja',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hónapja',
      one: '$count hónapja',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Bankszámla';

  @override
  String get walletTypeSavingsLabel => 'Megtakarítás';

  @override
  String get allWalletsScope => 'Összes tárca';

  @override
  String get transactionsLoadFailed => 'Nem sikerült betölteni a tranzakciókat';

  @override
  String get notificationChannel => 'Értesítések';

  @override
  String get notificationsTitle => 'Értesítések';

  @override
  String get noNotificationsYet => 'Még nincsenek értesítések';

  @override
  String get notificationsExplanation =>
      'Itt jelennek meg az emlékeztetők, a számlák, a költségkeretek és a közös tárcák változásai.';

  @override
  String get couldNotLoadNotifications =>
      'Nem sikerült betölteni az értesítéseket';

  @override
  String get unreadLabel => 'Olvasatlan';

  @override
  String get csvType => 'Típus';

  @override
  String get csvCurrency => 'Pénznem';

  @override
  String get importBadDate => 'A dátum nem olvasható';

  @override
  String get importBadAmount => 'Az összeg nem olvasható';

  @override
  String get importZeroAmount => 'Az összeg 0';

  @override
  String get importAmountTooLarge => 'Az összeg túl nagy';

  @override
  String get importEmptyFile => 'A fájl üres.';

  @override
  String get importFileTooLarge =>
      'A fájl túl nagy (legfeljebb 10 MB). Bontsd kisebb fájlokra.';

  @override
  String get importNoData => 'A fájlban nincs adat.';

  @override
  String get importBadEncoding =>
      'A fájl szövege nem olvasható. Mentsd el újra .xlsx vagy „CSV UTF-8” formátumban.';

  @override
  String get importOldExcel =>
      'A régi Excel-fájlok (.xls) és a jelszóval védett fájlok nem olvashatók. Nyisd meg Excelben, és mentsd .xlsx vagy .csv formátumban.';

  @override
  String get importBadExcel =>
      'Ez az Excel-fájl nem olvasható. Nyisd meg Excelben, és mentsd el újra.';

  @override
  String get importExcelTooLarge =>
      'Az Excel-fájl túl nagy. Bontsd kisebb fájlokra.';

  @override
  String get importExcelNoData => 'Az Excel-fájlban nincs adat.';

  @override
  String importColumn(int number) {
    return '$number. oszlop';
  }

  @override
  String get uncategorized => 'Nincs kategória';

  @override
  String get importBalanceNote => 'Egyenlegkiigazítás importált fájlhoz';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from nem importálható $to tárcába';
  }

  @override
  String get categoryInUse =>
      'Ez a kategória használatban van, ezért nem törölhető. Helyette elrejtheted.';

  @override
  String get categoryPendingSync =>
      'A kategória néhány tranzakciója még nincs feltöltve. Ellenőrizd a kapcsolatot, és próbáld újra.';

  @override
  String get googleNotConfigured =>
      'A Google-bejelentkezés nincs beállítva a weben.';

  @override
  String get googleNoToken =>
      'A Google nem igazolta a személyazonosságod. Próbáld újra.';

  @override
  String get reminderNotFound => 'Az emlékeztető nem található.';

  @override
  String get recurringNeedsWallet =>
      'Válassz tárcát az ismétlődő tranzakcióhoz.';

  @override
  String get recurringNotFound => 'Az ismétlődő tranzakció nem található.';

  @override
  String get walletNotFound => 'Ez a tárca nincs ezen az eszközön.';

  @override
  String get budgetNotFound => 'Ez a költségkeret nincs ezen az eszközön.';

  @override
  String get perkWallets => 'Tárcák';

  @override
  String get perkDevices => 'Eszközök';

  @override
  String get perkCategories => 'Saját kiadási kategóriák létrehozása';

  @override
  String get perkAi => 'Nyugtaszkennelés és AI-asszisztens';

  @override
  String get upgradeToPremium => 'Váltás Premiumra';

  @override
  String get premiumPlan => 'Premium csomag';

  @override
  String get purchaseFailed =>
      'A vásárlást nem sikerült befejezni. Ha nem terheltek meg, próbáld újra.';

  @override
  String get purchasePending =>
      'A Google Play a fizetésedre vár. A csomagod aktiválódik, amint megérkezik.';

  @override
  String get purchaseNotConfirmed =>
      'A szerver nem érhető el. Ha már fizettél, a csomagod aktiválódik, amint újra online leszel.';

  @override
  String get noPurchaseToRestore =>
      'Ehhez a Google-fiókhoz nem találtunk megvásárolt csomagot.';

  @override
  String get subscribePlan => 'Előfizetés';

  @override
  String pricePerMonth(String price) {
    return '$price havonta';
  }

  @override
  String pricePerYear(String price) {
    return '$price évente';
  }

  @override
  String get planAutoRenews =>
      'A csomag a Google Playen keresztül automatikusan megújul, amíg le nem mondod. A Google Playen bármikor lemondhatod.';

  @override
  String get restorePurchase => 'Vásárlás visszaállítása';

  @override
  String get manageInGooglePlay => 'Csomag kezelése a Google Playen';

  @override
  String get changePlan => 'Csomagváltás';

  @override
  String get changePlanNote =>
      'A Google Play azonnal felszámítja az új csomag díját, és hozzáadja a jelenlegi csomagból hátralévő időt. A jelenlegi csomag többé nem újul meg.';

  @override
  String get planOnOtherGoogleAccount =>
      'A jelenlegi csomagod nem ehhez a Google-fiókhoz tartozik. Válts arra a Google-fiókra, amellyel vásároltad, majd próbáld újra.';

  @override
  String get deleteAccountKeepsPlan =>
      'A fiók törlése nem mondja le a Google Play-csomagodat. Előbb ott mondd le, hogy ne terheljenek meg újra.';
}
