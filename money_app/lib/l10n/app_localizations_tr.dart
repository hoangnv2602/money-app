// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Tekrar hoş geldiniz';

  @override
  String get loginCreateAccount => 'Yeni hesap oluşturun';

  @override
  String get loginSubtitleLogin => 'Paranızı yönetmek için giriş yapın';

  @override
  String get loginSubtitleRegister => 'Başlamak için kaydolun';

  @override
  String get fullName => 'Ad soyad';

  @override
  String get pleaseEnterFullName => 'Lütfen adınızı ve soyadınızı girin';

  @override
  String get email => 'E-posta';

  @override
  String get pleaseEnterEmail => 'Lütfen e-postanızı girin';

  @override
  String get pleaseEnterValidEmail => 'Lütfen geçerli bir e-posta girin';

  @override
  String get password => 'Şifre';

  @override
  String get pleaseEnterPassword => 'Lütfen şifrenizi girin';

  @override
  String get passwordTooShort => 'Şifre en az 6 karakter olmalı';

  @override
  String get login => 'Giriş yap';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get or => 'Veya';

  @override
  String get continueWithGoogle => 'Google ile devam et';

  @override
  String get noAccountYetRegister => 'Hesabınız yok mu? Kaydolun';

  @override
  String get alreadyHaveAccountLogin => 'Zaten hesabınız var mı? Giriş yapın';

  @override
  String get language => 'Dil';

  @override
  String get chooseLanguage => 'Dil seçin';

  @override
  String get chooseWallet => 'Cüzdan seçin';

  @override
  String get noWalletsYetCreateOne =>
      'Henüz cüzdan yok. Önce bir tane oluşturun!';

  @override
  String get note => 'Not';

  @override
  String get enterNote => 'Not girin';

  @override
  String get chooseCategory => 'Kategori seçin';

  @override
  String get tabExpense => 'Gider';

  @override
  String get tabIncome => 'Gelir';

  @override
  String get tabDebt => 'Borç';

  @override
  String get otherGroup => 'Diğer';

  @override
  String get noCategoriesForThisType => 'Bu tür için henüz kategori yok';

  @override
  String noCategoriesMatching(String keyword) {
    return '“$keyword” ile eşleşen kategori yok';
  }

  @override
  String get search => 'Ara';

  @override
  String get account => 'Hesap';

  @override
  String get reload => 'Yenile';

  @override
  String get manageAccount => 'Hesabı yönet';

  @override
  String get savingsGoals => 'Birikim hedefleri';

  @override
  String get reminders => 'Hatırlatıcılar';

  @override
  String get loggedInDevices => 'Giriş yapılan cihazlar';

  @override
  String get changePassword => 'Şifreyi değiştir';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Açık';

  @override
  String get support => 'Destek';

  @override
  String get aboutUs => 'Hakkında';

  @override
  String get logout => 'Çıkış yap';

  @override
  String appVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get defaultUserName => 'Kullanıcı';

  @override
  String get freeAccountUpgrade => 'Ücretsiz hesap';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · $until tarihine kadar';
  }

  @override
  String get myWallets => 'Cüzdanlarım';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cüzdan',
      one: '$count cüzdan',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Hesap bilgileri';

  @override
  String fullNameValue(String name) {
    return 'Ad soyad: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-posta: $email';
  }

  @override
  String get close => 'Kapat';

  @override
  String get currentPassword => 'Mevcut şifre';

  @override
  String get newPasswordMinLength => 'Yeni şifre (en az 6 karakter)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Değiştirdikten sonra, giriş yapılmış diğer cihazlardan çıkış yapmayı seçebilirsiniz.';

  @override
  String get logoutAllDevicesTitle => 'Diğer cihazlardan çıkış yapılsın mı?';

  @override
  String get logoutAllDevicesQuestion =>
      'Şu anda giriş yapılmış diğer tüm cihazlardan çıkış yapmak istiyor musunuz?';

  @override
  String get keepAllDevicesLoggedIn => 'Hayır, açık kalsın';

  @override
  String get logoutAllDevicesConfirm => 'Tümünden çık';

  @override
  String get cancel => 'İptal';

  @override
  String get change => 'Değiştir';

  @override
  String get logoutConfirmMessage => 'Bu cihazdan çıkış yapılsın mı?';

  @override
  String get registerTitle => 'Kaydol';

  @override
  String get confirmPassword => 'Şifreyi onayla';

  @override
  String get pleaseConfirmPassword => 'Lütfen şifrenizi onaylayın';

  @override
  String get passwordsDoNotMatch => 'Şifreler eşleşmiyor';

  @override
  String get navOverview => 'Genel bakış';

  @override
  String get navTransactions => 'İşlemler';

  @override
  String get navBudget => 'Bütçe';

  @override
  String get navTransactionSingular => 'İşlem';

  @override
  String get transfer => 'Transfer';

  @override
  String get recurringShort => 'Yinelenen';

  @override
  String get addNew => 'Yeni ekle';

  @override
  String get couldNotLoadOverview => 'Genel bakış verileri yüklenemedi';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get totalBalance => 'Toplam bakiye';

  @override
  String totalBalanceExcluding(int count) {
    return 'Toplam bakiye ($count gizli cüzdan hariç)';
  }

  @override
  String get totalBalanceHelpText => 'Tüm cüzdanlarınızın toplam bakiyesi.';

  @override
  String viewAllCount(int count) {
    return 'Tümünü gör ($count)';
  }

  @override
  String get noWalletsYet => 'Henüz cüzdan yok';

  @override
  String get notEnoughDataThisMonth =>
      'Bu ayı analiz etmek için yeterli veri yok';

  @override
  String get totalExpense => 'Toplam gider';

  @override
  String totalSpentValue(String amount) {
    return 'Toplam harcanan: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Ay $month/$year';
  }

  @override
  String get average => 'Ortalama';

  @override
  String perDayValue(String amount) {
    return '$amount/gün';
  }

  @override
  String get viewDetails => 'Ayrıntıları gör';

  @override
  String get noPreviousMonthToCompare => 'karşılaştırılacak önceki ay yok';

  @override
  String percentVsLastMonth(String percent) {
    return 'geçen aya göre %$percent';
  }

  @override
  String get spendingInsight => 'Bu ayın özeti';

  @override
  String get previousPeriod => 'Önceki dönem';

  @override
  String get nextPeriod => 'Sonraki dönem';

  @override
  String get choosePeriod => 'Dönem seçin';

  @override
  String get spendingInsightHelpText =>
      'Bu ay en çok harcadığınız kategori, günlük ortalama harcamanız ve geçen ayla karşılaştırma.';

  @override
  String get reportThisMonth => 'Bu ayın raporu';

  @override
  String reportForMonth(int month, int year) {
    return '$month/$year raporu';
  }

  @override
  String get viewReport => 'Raporu gör';

  @override
  String get totalSpentLabel => 'Toplam harcanan';

  @override
  String get totalIncome => 'Toplam gelir';

  @override
  String get reportPageTitle => 'Rapor';

  @override
  String get netIncomeLabel => 'Net gelir';

  @override
  String get viewDetailsAction => 'Ayrıntıları gör';

  @override
  String get netIncomeDetailTitle => 'Net gelir ayrıntıları';

  @override
  String get expenseDetailTitle => 'Gider ayrıntıları';

  @override
  String get incomeDetailTitle => 'Gelir ayrıntıları';

  @override
  String reportExcludedNote(int count) {
    return 'Bakiyeye toplam dışında bırakılan $count cüzdan dahil değildir. Gelir ve giderler yine tüm cüzdanları kapsar.';
  }

  @override
  String get incomeShortLabel => 'Gelir';

  @override
  String get expenseShortLabel => 'Gider';

  @override
  String get reportByGroupLabel => 'Gruba göre rapor';

  @override
  String get viewGroupReportAction => 'Raporu gruba göre gör';

  @override
  String get debtLabel => 'Borç';

  @override
  String get lendLabel => 'Borç verme';

  @override
  String get otherShortLabel => 'Diğer';

  @override
  String get chooseWalletScopeTitle => 'Kapsam seçin';

  @override
  String get reportHelpMessage =>
      'Rakamlar, yukarıda seçilen dönem ve cüzdanlar için bu cihazda kayıtlı işlemlerden gelir. Cüzdanın gerçek bakiyesini değiştirdikleri için alınan borç Gelir, geri ödeme ve verilen borç Gider sayılır.';

  @override
  String get noDataForPeriod => 'Bu dönemde kayıtlı işlem yok';

  @override
  String get chooseGroupLabel => 'Grup seçin';

  @override
  String get chooseGroupToViewReport => 'Raporunu görmek için bir grup seçin';

  @override
  String get dailyAverageLabel => 'Günlük ortalama';

  @override
  String get compareToThreeMonthsAvgLabel => '3 aylık ortalamayla karşılaştır';

  @override
  String get showAction => 'Göster';

  @override
  String get hideAction => 'Gizle';

  @override
  String get detailsTabLabel => 'Ayrıntılar';

  @override
  String get trendTabLabel => 'Eğilim';

  @override
  String get transactionListLink => 'İşlem listesi';

  @override
  String get overspent => 'Fazla harcandı';

  @override
  String get remainingThisMonth => 'Bu ay kalan';

  @override
  String get noIncomeRecordedThisMonth => 'Bu ay gelir kaydedilmedi';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Gelirin %$percent kadarı harcandı';
  }

  @override
  String get quickActions => 'Hızlı işlemler';

  @override
  String get goals => 'Hedefler';

  @override
  String get proPlan => 'Pro plan';

  @override
  String get recentTransactions => 'Son işlemler';

  @override
  String get viewAll => 'Tümünü gör';

  @override
  String get noTransactionsYet => 'Henüz işlem yok';

  @override
  String get topSpending => 'En çok harcanan';

  @override
  String get noExpensesThisMonth => 'Bu ay gider kaydedilmedi';

  @override
  String get countedTowardTotal => 'Toplama dahil';

  @override
  String get notCountedTowardTotal => 'Toplama dahil değil';

  @override
  String get done => 'Tamam';

  @override
  String get edit => 'Düzenle';

  @override
  String get grandTotal => 'Genel toplam';

  @override
  String get grandTotalHelpText =>
      'Toplama dahil cüzdanların toplam bakiyesi; hariç tuttuğunuz cüzdanlar sayılmaz. Uygulama döviz çevirmediği için yabancı para cüzdanları ayrı gösterilir.';

  @override
  String get addWallet => 'Cüzdan ekle';

  @override
  String get linkService => 'Hizmet bağla';

  @override
  String deleteWalletTitle(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get deleteWalletMessage =>
      'Bu cüzdandaki tüm işlemler de silinir ve geri getirilemez. Diğer cüzdanlara gönderilmiş transferler orada kalır.';

  @override
  String get delete => 'Sil';

  @override
  String get addWalletTitle => 'Cüzdan ekle';

  @override
  String get chooseWalletType => 'Cüzdan türü seçin';

  @override
  String get walletTypeCash => 'Nakit';

  @override
  String get walletTypeCashSubtitle => 'Eldeki nakit';

  @override
  String get walletTypeBank => 'Banka';

  @override
  String get walletTypeBankSubtitle => 'Banka hesabı, banka kartı';

  @override
  String get walletTypeEWallet => 'E-cüzdan';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Birikim cüzdanı';

  @override
  String get walletTypeSavingsSubtitle => 'Birikim parası';

  @override
  String get later => 'Sonra';

  @override
  String get currencyLabel => 'Para birimi';

  @override
  String get currencyListLoadError =>
      'Para birimi listesi yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get linkedBank => 'Bağlı banka';

  @override
  String get notLinked => 'Bağlı değil';

  @override
  String get noNoteYet => 'Henüz not yok';

  @override
  String get excludeFromTotal => 'Toplam dışında bırak';

  @override
  String get excludeFromTotalHelpText =>
      'Bu cüzdanı ana ekrandaki toplam bakiyeye katma';

  @override
  String get action => 'İşlem seçenekleri';

  @override
  String get transferToAnotherWallet => 'Başka cüzdana transfer et';

  @override
  String get deleteWallet => 'Cüzdanı sil';

  @override
  String get currencyVnd => 'Vietnam dongu';

  @override
  String get currencyUsd => 'ABD doları';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Hedefler yüklenemedi';

  @override
  String get addGoal => 'Hedef ekle';

  @override
  String get noGoalsYet => 'Henüz hedef yok';

  @override
  String get goalExplanation =>
      'Hedef, hedef tutarı belirlenmiş bir birikim cüzdanıdır. İçine para koydukça hedef kendiliğinden ilerler, ayrıca bir şey yapmanız gerekmez.';

  @override
  String get createGoal => 'Hedef oluştur';

  @override
  String get goalReached => 'Hedefe ulaşıldı 🎉';

  @override
  String goalStillNeeds(String amount) {
    return '$amount daha gerekli';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return '$_temp0 gecikti';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return '$_temp0 kaldı';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'ayda $amount gerekli';
  }

  @override
  String get goalStatusCompleted => 'Tamamlandı';

  @override
  String get goalStatusOverdue => 'Gecikti';

  @override
  String get goalStatusInProgress => 'Devam ediyor';

  @override
  String get editWallet => 'Cüzdanı düzenle';

  @override
  String addWalletTypeTitle(String type) {
    return '$type ekle';
  }

  @override
  String get walletName => 'Cüzdan adı';

  @override
  String get walletNameHint => 'örn. Nakit';

  @override
  String get currentAmount => 'Mevcut tutar';

  @override
  String get initialBalance => 'Başlangıç bakiyesi';

  @override
  String get chooseBank => 'Banka seçin';

  @override
  String get goalTarget => 'Hedef tutar';

  @override
  String get endDate => 'Bitiş tarihi';

  @override
  String get noDeadlineSet => 'Son tarih belirlenmedi';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Bu cüzdanı toplam bakiyeye katma';

  @override
  String get save => 'Kaydet';

  @override
  String get keypadDone => 'TAMAM';

  @override
  String get needAtLeastTwoWallets =>
      'Para transferi için en az 2 cüzdan gerekir.\nÖnce bir cüzdan daha oluşturun.';

  @override
  String get fromWallet => 'Kaynak cüzdan';

  @override
  String get transferFromWalletTitle => 'Şu cüzdandan transfer et';

  @override
  String get toWallet => 'Hedef cüzdan';

  @override
  String get transferToWalletTitle => 'Şu cüzdana transfer et';

  @override
  String get transferAmount => 'Transfer tutarı';

  @override
  String get receivedAmount => 'Alınan tutar';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'İki cüzdanın para birimi farklı ($from → $to), bu yüzden gerçekte alınan tutarı girmelisiniz.';
  }

  @override
  String get transferDate => 'Transfer tarihi';

  @override
  String get afterTransfer => 'Transferden sonra';

  @override
  String get balanceAdjustmentTitle => 'Bakiyeyi düzelt';

  @override
  String get currentBalanceLabel => 'Mevcut bakiye';

  @override
  String get actualBalanceLabel => 'Gerçek bakiye';

  @override
  String get chooseWalletToAdjustTitle => 'Düzeltilecek cüzdanı seçin';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Bakiye zaten doğru, düzeltme gerekmiyor.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Bakiye $amount artacak';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Bakiye $amount azalacak';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Bakiye düzeltildi';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Bakiye düzeltilemedi: $message';
  }

  @override
  String get duplicate => 'Çoğalt';

  @override
  String get deleteTransactionAction => 'İşlemi sil';

  @override
  String get deleteTransferConfirmMessage =>
      'Bu transfer silinsin mi? Her iki cüzdandaki kaydı da silinecek.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '“$title” silinsin mi? Cüzdan bakiyesi yeniden hesaplanacak.';
  }

  @override
  String get editTransaction => 'İşlemi düzenle';

  @override
  String get addTransaction => 'İşlem ekle';

  @override
  String get chooseAccount => 'Hesap seçin';

  @override
  String get amount => 'Tutar';

  @override
  String get category => 'Kategori';

  @override
  String get allWallets => 'Tüm cüzdanlar';

  @override
  String get selectedWalletFallback => 'Seçili cüzdan';

  @override
  String get searchTransactionsTooltip => 'İşlem ara';

  @override
  String get searchByNameNoteCategoryHint => 'Ad, not veya kategori ara';

  @override
  String get closeSearchTooltip => 'Aramayı kapat';

  @override
  String get optionsTooltip => 'Seçenekler';

  @override
  String get fromDate => 'Başlangıç tarihi';

  @override
  String get toDate => 'Bitiş tarihi';

  @override
  String get moneyIn => 'Giren para';

  @override
  String get moneyOut => 'Çıkan para';

  @override
  String get walletTransferRow => 'Cüzdanlar arası transfer';

  @override
  String get transferMovedInsideTooltip =>
      'Kendi cüzdanlarınız arasında taşınan para.\nGelir ya da gider değildir, bu yüzden yukarıdaki iki satıra katılmaz.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Başka bir cüzdanınızdan gelen para.\nGelir ya da gider değildir, bu yüzden yukarıdaki iki satıra katılmaz.';

  @override
  String get balanceAdjustmentRow => 'Bakiye düzeltmesi';

  @override
  String get balanceAdjustmentTooltip =>
      'Cüzdan bakiyesi gerçeğe uyacak şekilde düzeltildi.\nGelir ya da gider değildir, bu yüzden yukarıdaki iki satıra katılmaz.';

  @override
  String get viewByGroupMenuItem => 'Gruba göre gör';

  @override
  String get bulkDeleteMenuItem => 'Birden çok işlemi sil';

  @override
  String get adjustBalanceMenuItem => 'Bakiyeyi düzelt';

  @override
  String get syncWalletMenuItem => 'Cüzdanı eşitle';

  @override
  String get syncWalletSuccessLog => 'Eşitlendi';

  @override
  String syncWalletFailedLog(String message) {
    return 'Eşitlenemedi: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count seçildi';
  }

  @override
  String get cancelSelectionTooltip => 'Seçimi iptal et';

  @override
  String get deleteSelectedAction => 'Sil';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$_temp0 silinsin mi?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Cüzdan bakiyeleri yeniden hesaplanacak. Seçilen transferlerin diğer cüzdandaki karşılığı da silinir.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return '$failed/$total işlem silinemedi: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$_temp0 silindi';
  }

  @override
  String get selectModeEnterTooltip => 'Birden çok seç';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Yüklenen işlemlerde “$keyword” bulunamadı';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Yüklenen $count işlem “$keyword” ile eşleşiyor';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Yalnızca $currency işlemleri sayılır. $walletNames cüzdanları buraya eklenmez.';
  }

  @override
  String balanceOfWallet(String name) {
    return '$name bakiyesi';
  }

  @override
  String get balanceLabel => 'Bakiye';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gizli cüzdan',
      one: '$count gizli cüzdan',
    );
    return 'Bakiye ($_temp0 dahil)';
  }

  @override
  String get couldNotLoadTransactions => 'İşlemler yüklenemedi';

  @override
  String noTransactionsInPeriod(String period) {
    return '“$period” döneminde işlem yok';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return '“$keyword” ile eşleşen işlem yok';
  }

  @override
  String transferToWalletName(String name) {
    return 'Alıcı: $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Kaynak: $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return '$count işlemin tümü gösteriliyor';
  }

  @override
  String get noWalletsShort => 'Henüz cüzdan yok';

  @override
  String get allWalletsSubtitle =>
      'Kendi cüzdanlarınızın tüm işlemlerini birleştirir';

  @override
  String get budgetTitle => 'Bütçe';

  @override
  String get previousMonth => 'Önceki ay';

  @override
  String get nextMonth => 'Sonraki ay';

  @override
  String monthSlashYear(int month, int year) {
    return 'Ay $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Bütçeler yüklenemedi';

  @override
  String get noBudgetsYet => 'Henüz bütçe yok';

  @override
  String get createBudgetToTrackSpending =>
      'Harcamalarınızı takip etmek için bütçe oluşturun';

  @override
  String get createBudget => 'Bütçe Oluştur';

  @override
  String get spentLabel => 'Harcanan';

  @override
  String get overLimit => 'Aşım';

  @override
  String get remaining => 'Kalan';

  @override
  String get deleteBudgetTitle => 'Bütçeyi sil';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return '“$name” limiti silinsin mi?';
  }

  @override
  String get overallTotal => 'Genel toplam';

  @override
  String get editBudget => 'Bütçeyi düzenle';

  @override
  String get addBudget => 'Bütçe ekle';

  @override
  String get lockedFieldsNote =>
      'Kategori ve geçerli dönem sonradan değiştirilemez. Değiştirmek için bu bütçeyi silip yenisini oluşturun.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return '$range dönemi için zaten genel bir bütçe var. Yenisini oluşturmak yerine onu düzenleyin.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return '$category kategorisinin $range dönemiyle çakışan bir bütçesi zaten var.';
  }

  @override
  String get budgetCalculationTitle => 'Bütçe nasıl hesaplanır?';

  @override
  String get budgetCalculationExplanation =>
      'Harcanan tutara yalnızca tam bu dönemdeki ve aynı para birimindeki cüzdanların giderleri katılır. Sonraki dönem için önceden kaydedilen işlemler henüz sayılmaz. Her kategorinin dönem başına tek bütçesi olabilir ve dönemler çakışamaz.';

  @override
  String get periodTypeLabel => 'Dönem türü';

  @override
  String get choosePeriodType => 'Dönem türü seçin';

  @override
  String get periodTypeDay => 'Gün';

  @override
  String get periodTypeWeek => 'Hafta';

  @override
  String get periodTypeMonth => 'Ay';

  @override
  String get periodTypeQuarter => 'Çeyrek';

  @override
  String get periodTypeYear => 'Yıl';

  @override
  String get periodTypeAll => 'Tümü';

  @override
  String get periodTypeCustom => 'Özel';

  @override
  String get timeRangeSheetTitle => 'Zaman aralığı';

  @override
  String get periodAppliedLabel => 'Geçerli dönem';

  @override
  String get customStartDateLabel => 'Başlangıç';

  @override
  String get customEndDateLabel => 'Bitiş';

  @override
  String get repeatBudgetLabel => 'Yinele';

  @override
  String get repeatBudgetHelpText =>
      'Bu dönem bitince aynı süre ve limitle yenisi otomatik oluşturulur.';

  @override
  String get editRecurringTransactionTitle => 'Yinelenen işlemi düzenle';

  @override
  String get recurringTransactionTitle => 'Yinelenen işlem';

  @override
  String get descriptionLabel => 'Açıklama';

  @override
  String get walletLabel => 'Cüzdan';

  @override
  String get loadingEllipsis => 'Yükleniyor...';

  @override
  String get repeatLabel => 'Yinele';

  @override
  String get startFrom => 'Başlangıç tarihi';

  @override
  String get endLabel => 'Bitiş';

  @override
  String get noLimit => 'Sınırsız';

  @override
  String get dayOfMonthLabel => 'Ayın günü';

  @override
  String followStartDate(int day) {
    return 'Başlangıç tarihiyle aynı ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Gün $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' (ayın $day. günü)';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor: $amount ($category) tutarı $wallet cüzdanına otomatik kaydedilir.';
  }

  @override
  String get couldNotLoadList => 'Liste yüklenemedi';

  @override
  String get addRule => 'Kural ekle';

  @override
  String get noRecurringTransactionsYet => 'Henüz yinelenen işlem yok';

  @override
  String get recurringTransactionExplanation =>
      'Kira, maaş veya abonelik gibi yinelenen kalemler için kural oluşturun; günü gelince uygulama işlemi otomatik kaydeder.';

  @override
  String nextOccurrence(String date) {
    return 'Sonraki: $date';
  }

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get holdToDelete => 'Silmek için basılı tutun';

  @override
  String get deleteRuleTitle => 'Kuralı sil';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '“$description” silinsin mi? Oluşturulmuş işlemler korunur.';
  }

  @override
  String get editReminder => 'Hatırlatıcıyı düzenle';

  @override
  String get newReminder => 'Yeni hatırlatıcı';

  @override
  String get whatToRemind => 'Ne hatırlatılsın?';

  @override
  String get whatToRemindHint => 'Örn. Kirayı öde';

  @override
  String get reminderTypeLabel => 'Hatırlatıcı türü';

  @override
  String get typeBill => 'Fatura';

  @override
  String get typeCustom => 'Özel';

  @override
  String get reminderDateLabel => 'Hatırlatma tarihi';

  @override
  String get reminderTimeLabel => 'Hatırlatma saati';

  @override
  String get relatedBudgetLabel => 'İlgili bütçe';

  @override
  String get relatedGoalLabel => 'İlgili hedef';

  @override
  String get notAttached => 'Bağlı değil';

  @override
  String get reminderHintText =>
      'Çevrimdışı olsanız bile telefonunuz hatırlatma saatinde bildirim gösterir.';

  @override
  String get noBudgetsToAttach => 'Bağlanacak bütçe henüz yok.';

  @override
  String get noGoalsToAttach => 'Bağlanacak hedef henüz yok.';

  @override
  String get reminderHintWeb =>
      'Web sürümü bildirim gönderemez; zamanı gelenleri Hatırlatıcılar bölümünden takip edin. Zamanında bildirim almak için telefon uygulamasını kullanın.';

  @override
  String get remindersTitle => 'Hatırlatıcılar';

  @override
  String get couldNotLoadReminders => 'Hatırlatıcılar yüklenemedi';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Yapılacak';

  @override
  String get doneSection => 'Tamam';

  @override
  String get addReminder => 'Hatırlatıcı ekle';

  @override
  String get noRemindersYet => 'Henüz hatırlatıcı yok';

  @override
  String get reminderListExplanation =>
      'Kira, borç veya bütçe kontrolü gibi zamanı gelen işleri takip edin, hiçbir şeyi kaçırmayın.';

  @override
  String get unmark => 'İşareti kaldır';

  @override
  String get markDone => 'Yapıldı olarak işaretle';

  @override
  String get holdToDeleteMultiline => 'Silmek için\nbasılı tutun';

  @override
  String dueNow(String time) {
    return 'Zamanı geldi — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return '$_temp0 gecikti — $time';
  }

  @override
  String todayAt(String time) {
    return 'Bugün $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Yarın $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return '$_temp0 kaldı — $time';
  }

  @override
  String get deleteReminderTitle => 'Hatırlatıcıyı sil';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '“$title” silinsin mi?';
  }

  @override
  String get upgradePlanPageTitle => 'Planı yükselt';

  @override
  String get upgradeAccountHeading => 'Hesabı yükselt';

  @override
  String get inUse => 'Kullanımda';

  @override
  String expiresOn(String date) {
    return 'Bitiş: $date';
  }

  @override
  String get logoutDeviceTooltip => 'Bu cihazdan çıkış yap';

  @override
  String get logoutDeviceTitle => 'Bu cihazdan çıkış yapılsın mı?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName cihazında oturum kapatılacak ve yeniden giriş yapılması gerekecek.\n\nVerileriniz etkilenmez: cüzdanlar, işlemler ve bütçeler sunucuda kalır.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '$used/$max cihaz kullanılıyor';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Sınıra ulaştınız. Yeni cihaz eklemeden önce birinden çıkış yapın.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max cüzdan',
      one: '$max cüzdan',
    );
    return 'Ücretsiz planda en fazla $_temp0 olabilir. Daha fazlası için Premium gerekir.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Ücretsiz planda gider kategorisi oluşturulamaz. Hazır kategorileri kullanmaya devam edebilirsiniz.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Ücretsiz planda gider kategorisi oluşturulamaz. Şunun için hazır bir kategori seçin: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'En fazla cihaz sayısı abonelik planınıza bağlıdır.';

  @override
  String get deviceCalculationTitle => 'Cihazlar nasıl sayılır?';

  @override
  String get deviceCalculationExplanation =>
      'Aynı cihazda birden çok kez giriş yapsanız da cihaz bir kez sayılır. Çıkış yapınca yeri hemen boşalır. Uygulamayı yeniden yüklemek yeni cihaz sayılır.';

  @override
  String get noDevicesRecordedYet => 'Henüz kayıtlı cihaz yok';

  @override
  String get pullToReloadHint =>
      'Yenilemek için aşağı çekin. Hâlâ boşsa tekrar giriş yapmayı deneyin.';

  @override
  String get currentDeviceBadge => 'Bu cihaz';

  @override
  String lastActive(String label) {
    return 'Etkin: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices cihaz',
      one: '$maxDevices cihaz',
    );
    return '$_temp0 sınırına ulaşıldı';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Çıkış yapılacak cihazı seçin; ardından bu cihazda oturum açılır.';

  @override
  String get phoneNumberLabel => 'Telefon numarası';

  @override
  String get phoneNumberHint => 'Örn. 0912345678';

  @override
  String get dateOfBirthLabel => 'Doğum tarihi';

  @override
  String get notSetYet => 'Belirlenmedi';

  @override
  String get addressLabel => 'Adres';

  @override
  String get addressHint => 'Örn. 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Başka para biriminden çevir';

  @override
  String get convertCurrencyTitle => 'Döviz çevir';

  @override
  String get convertFromLabel => 'Başlangıç';

  @override
  String get convertAmountHint => 'Tutar girin';

  @override
  String get applyAction => 'Uygula';

  @override
  String get checkRateAction => 'Kuru kontrol et';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return '$amount tutarından referans kurla çevrildi.';
  }

  @override
  String get convertHelperNote =>
      'Yalnızca tutar girerken bir öneridir; bakiyelere veya toplamlara otomatik uygulanmaz.';

  @override
  String get insightWeekTitle => 'Bu hafta ve geçen hafta';

  @override
  String get insightMonthTitle => 'Bu ay ve geçen ay';

  @override
  String get thisWeekLabel => 'Bu hafta';

  @override
  String get lastWeekLabel => 'Geçen hafta';

  @override
  String get thisMonthLabel => 'Bu ay';

  @override
  String get noPreviousPeriodToCompare => 'Önceki dönem için henüz veri yok';

  @override
  String get insightHelpText =>
      'Art arda iki dönemin giren ve çıkan parasını karşılaştırır. Yalnızca bilgi içindir, bakiyeleri veya kayıtlı toplamları etkilemez.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get displaySection => 'Görünüm';

  @override
  String get systemSection => 'Sistem';

  @override
  String get databaseSection => 'Veritabanı';

  @override
  String get firstDayOfWeekLabel => 'Haftanın ilk günü';

  @override
  String get weekdayMonday => 'Pazartesi';

  @override
  String get weekdaySunday => 'Pazar';

  @override
  String get moneyDisplayStyleLabel => 'Tutar gösterimi';

  @override
  String get moneyAbbreviateLabel => 'Büyük tutarları kısalt';

  @override
  String get moneyShowCurrencyUnitLabel => 'Para birimini göster';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Ondalıkları her zaman göster';

  @override
  String get moneyDecimalSeparatorSection => 'Ondalık ayırıcı';

  @override
  String get moneyNegativeStyleSection => 'Artı/eksi sayı gösterimi';

  @override
  String get moneyNegativeStyleDefault => 'Varsayılan renk';

  @override
  String get moneyNegativeStyleSign => '+/- işareti kullan';

  @override
  String get moneyNegativeStyleParentheses => '( ) parantez kullan';

  @override
  String get dateFormatLabel => 'Tarih biçimi';

  @override
  String get overviewDisplayModeLabel => 'Genel bakış görünümü';

  @override
  String get chooseOverviewDisplayMode => 'Görünüm seçin';

  @override
  String get overviewModeMoneyInOut => 'Giren/Çıkan para';

  @override
  String get overviewModeBalance => 'Açılış/Kapanış bakiyesi';

  @override
  String get openingBalanceLabel => 'Açılış bakiyesi';

  @override
  String get closingBalanceLabel => 'Kapanış bakiyesi';

  @override
  String get todayAllowance => 'Bugün harcanabilir';

  @override
  String get todayAllowanceOver => 'Bu ayın bütçesi aşıldı';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return 'Aylık bütçelere göre, $_temp0 kaldı';
  }

  @override
  String get monthlyLimitTitle => 'Aylık limitler';

  @override
  String periodLimitTitle(String period) {
    return '$period limitleri';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return '$_temp0 kaldı, günde $amount';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return '$_temp0 kaldı';
  }

  @override
  String get budgetGroupMonthly => 'Aylık';

  @override
  String get budgetGroupOther => 'Diğer dönemler';

  @override
  String budgetOverBy(String amount) {
    return '$amount aşıldı';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount kaldı';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limit $amount';
  }

  @override
  String get budgetProjected => 'Tahmini';

  @override
  String get noBudgetsForFilter => 'Bu dönem türünde bütçe yok';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return '$name bütçesinde $left kaldı, bundan sonra $after kalacak';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return '$name bütçesinde $left kaldı, bununla $over aşılacak';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return '$name bütçesi zaten $over aşıldı';
  }

  @override
  String get filterAll => 'Tümü';

  @override
  String get filterExpense => 'Gider';

  @override
  String get filterIncome => 'Gelir';

  @override
  String get filterDebt => 'Borç';

  @override
  String get filterTransfer => 'Transfer';

  @override
  String get noTransactionsOfType => 'Bu dönemde bu türden işlem yok';

  @override
  String get moneyDifference => 'Fark';

  @override
  String get otherCategory => 'Diğer';

  @override
  String get accountGroupMoney => 'Param';

  @override
  String get accountGroupSecurity => 'Güvenlik ve ayarlar';

  @override
  String get freePlanShort => 'Ücretsiz';

  @override
  String get yesterdayShort => 'Dün';

  @override
  String get todayShort => 'Bugün';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get forgotPassword => 'Şifrenizi mi unuttunuz?';

  @override
  String get forgotPasswordTitle => 'Şifremi unuttum';

  @override
  String get forgotPasswordIntro =>
      'Kaydolduğunuz e-postayı girin. Yeni şifre belirlemeniz için size bir bağlantı göndereceğiz.';

  @override
  String get sendResetLink => 'Bağlantı gönder';

  @override
  String get backToLogin => 'Girişe dön';

  @override
  String get resendResetLink => 'Gelmedi mi? Tekrar gönder';

  @override
  String get resetLinkSentTitle => 'Gelen kutunuzu kontrol edin';

  @override
  String resetLinkSentMessage(String email) {
    return '$email kayıtlıysa birkaç dakika içinde bir sıfırlama bağlantısı gelir. Spam klasörünü de kontrol edin.';
  }

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteForever => 'Kalıcı olarak sil';

  @override
  String get deleteAccountWarningTitle => 'Bu işlem geri alınamaz';

  @override
  String get deleteAccountWarning =>
      'Tüm cüzdanlarınız, işlemleriniz, bütçeleriniz, hedefleriniz, hatırlatıcılarınız ve mevcut planınız sunucudan ve bu cihazdan silinecek. Bir kopya saklamak isterseniz önce CSV olarak dışa aktarın.';

  @override
  String get deleteAccountPasswordHint => 'Onaylamak için şifrenizi girin';

  @override
  String get deleteAccountGoogleHint =>
      'Google ile kaydoldunuz ve şifreniz yok mu?';

  @override
  String get confirmWithGoogle => 'Google ile onayla';

  @override
  String get deleteAccountConfirmTitle => 'Bu hesap silinsin mi?';

  @override
  String get deleteAccountConfirmMessage =>
      'Tüm veriler hemen silinir ve geri getirilemez.';

  @override
  String get newCategory => 'Yeni kategori';

  @override
  String get parentCategoryLabel => 'Üst kategori';

  @override
  String get noParentCategory => 'Yok';

  @override
  String get futureTransactionHint =>
      'İleri tarihli: bakiye ancak bu tarihte değişir.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Alt kategorilerdeki harcamalar dahil: $names';
  }

  @override
  String get addCategory => 'Kategori ekle';

  @override
  String get editCategory => 'Kategoriyi düzenle';

  @override
  String get categoryNameHint => 'Kategori adı';

  @override
  String get categoryGroupLabel => 'Grup';

  @override
  String get chooseCategoryGroup => 'Bir grup seçin';

  @override
  String get chooseIcon => 'Bir simge seçin';

  @override
  String get iconGroupFamily => 'Aile';

  @override
  String get iconGroupMoney => 'Para';

  @override
  String get iconLabel => 'Simge';

  @override
  String get myCategoriesSection => 'Sizin';

  @override
  String get systemCategoriesSection => 'Hazır';

  @override
  String get noCustomCategories =>
      'Henüz kategori oluşturmadınız. Eklemek için dokunun.';

  @override
  String get categoryHidden => 'Gizli';

  @override
  String get hideCategory => 'Gizle';

  @override
  String get showCategory => 'Tekrar göster';

  @override
  String deleteCategoryTitle(String name) {
    return '$name kategorisi silinsin mi?';
  }

  @override
  String get deleteCategoryMessage =>
      'İşlemleriniz ve bütçeleriniz etkilenmez. Kullanımdaki bir kategori silinemez, yalnızca gizlenebilir.';

  @override
  String get accountGroupInfo => 'Bilgiler';

  @override
  String get contactUs => 'Bize ulaşın';

  @override
  String get registerAgreement =>
      'Hesap oluşturarak [Kullanım koşullarını] ve [Gizlilik politikasını] kabul etmiş olursunuz.';

  @override
  String get termsOfUse => 'Kullanım koşulları';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get openSourceLicenses => 'Açık kaynak lisansları';

  @override
  String get aboutDescription =>
      'Harcamalarınızı, cüzdanlarınızı, bütçelerinizi ve birikim hedeflerinizi takip edin.';

  @override
  String get faqCurrencyQ => 'USD cüzdanım neden toplama eklenmiyor?';

  @override
  String get faqCurrencyA =>
      'Her para birimi ayrı sayılır ve hiç çevrilmez. Kurlar her gün değiştiği için birleşik bir toplam gerçek bakiye olmaz.';

  @override
  String get faqFutureQ => 'İleri tarihli işlemler bütçemden düşer mi?';

  @override
  String get faqFutureA =>
      'Henüz değil. Önceden kaydettiğiniz işlem ancak tarihi gelince harcanmış sayılır.';

  @override
  String get faqAllowanceQ => '“Bugün harcanabilir” nasıl hesaplanır?';

  @override
  String get faqAllowanceA =>
      'Aylık bütçenizden kalanın, bugün dahil kalan gün sayısına bölümüdür. Aylık bütçeniz yoksa bu kart gösterilmez.';

  @override
  String get faqOfflineQ => 'Uygulamayı çevrimdışı kullanabilir miyim?';

  @override
  String get faqOfflineA =>
      'Cüzdanlar, işlemler ve bütçeler için evet: yeniden çevrimiçi olunca gönderilir. Kategoriler, hatırlatıcılar ve yinelenen işlemler bağlantı gerektirir.';

  @override
  String get faqCategoryQ => 'Bir kategoriyi neden silemiyorum?';

  @override
  String get faqCategoryA =>
      'Bir işlem, bütçe veya yinelenen işlemde kullanılan kategori yalnızca gizlenebilir. Artık seçim listesinde çıkmaz ama geçmişiniz aynen kalır.';

  @override
  String get faqDeviceQ => 'Telefon değiştirirsem verilerimi kaybeder miyim?';

  @override
  String get faqDeviceA =>
      'Hayır. Aynı hesapla giriş yapın, verileriniz otomatik indirilir. Çevrimdışı kaydettiklerinizin gönderilmesi için önce eski telefonda uygulamayı internete bağlıyken açın.';

  @override
  String get comingSoon => 'Çok yakında';

  @override
  String get plansComingSoonMessage =>
      'Bu planlar hâlâ hazırlanıyor ve henüz satın alınamıyor. Ücretsiz sürümdeki her şey eskisi gibi çalışmaya devam eder.';

  @override
  String get transactionTypeLabel => 'İşlem türü';

  @override
  String get categoryTypeLabel => 'Kategori türü';

  @override
  String get clearFilter => 'Filtreyi temizle';

  @override
  String get shareWallet => 'Cüzdanı paylaş';

  @override
  String get inviteByEmail => 'E-postayla davet et';

  @override
  String get shareWalletExplanation =>
      'Davet ettiğiniz kişiler cüzdanı görmeden önce daveti kabul etmelidir. Tüm işlemleri ve oluşturduğunuz kategorilerin adlarını görebilirler. Cüzdanı düzenlemek, silmek ve başkalarını davet etmek yalnızca size aittir.';

  @override
  String get shareWaiting => 'Kabul bekleniyor';

  @override
  String get permissionView => 'Yalnızca görüntüleme';

  @override
  String get permissionWrite => 'İşlem ekleyebilir';

  @override
  String get permissionViewDescription =>
      'Bakiyeyi ve işlemleri görebilir ama hiçbir şeyi değiştiremez.';

  @override
  String get permissionWriteDescription =>
      'İşlem ekleyebilir, kendi eklediklerini düzenleyip silebilir.';

  @override
  String get removeMember => 'Cüzdandan çıkar';

  @override
  String get cancelInvitation => 'Daveti iptal et';

  @override
  String get shareEmptyTitle => 'Bu cüzdan henüz paylaşılmadı';

  @override
  String get shareEmptyHint =>
      'Bu cüzdanı birlikte takip etmek için birini e-postayla davet edin.';

  @override
  String get inviteEmailHint => 'Davet edilecek kişinin e-postası';

  @override
  String get inviteExplanation =>
      'Bir e-posta alırlar ve tam bu e-postayla giriş yaptıklarında daveti uygulamada görürler. Hesapları yoksa bu e-postayla kaydolduktan sonra görürler.';

  @override
  String get sendInvitation => 'Davet gönder';

  @override
  String get walletInvitations => 'Cüzdan davetleri';

  @override
  String get noInvitationsTitle => 'Davet yok';

  @override
  String get noInvitationsHint =>
      'Biri sizi bir cüzdanı paylaşmaya davet ettiğinde burada görünür.';

  @override
  String get declineInvitation => 'Reddet';

  @override
  String get acceptInvitation => 'Kabul et';

  @override
  String get sharedWithMe => 'Sizinle paylaşılan';

  @override
  String get walletOwnerLabel => 'Sahibi';

  @override
  String get yourPermissionLabel => 'Yetkiniz';

  @override
  String get leaveWallet => 'Bu cüzdandan ayrıl';

  @override
  String get readOnlyTransactionNote =>
      'Bu işlemi yalnızca görüntüleyebilirsiniz.';

  @override
  String changePermissionTo(String permission) {
    return 'Şuna değiştir: $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name artık bu cüzdanı göremeyecek. Eklediği işlemler korunur.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return '$email adresine gönderilen davet artık geçerli olmayacak.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Davet eden: $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count beklemede';
  }

  @override
  String get walletEventsShared =>
      'Bir cüzdanı paylaşan kişiler, o cüzdana bağlı etkinlikleri de görür.';

  @override
  String walletOfOwner(String name) {
    return 'Sahibi: $name';
  }

  @override
  String recordedBy(String name) {
    return 'ekleyen: $name';
  }

  @override
  String get recordedByMe => 'Siz eklediniz';

  @override
  String get recorder => 'Ekleyen';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return '$wallet cüzdanını artık görmeyeceksiniz. Eklediğiniz işlemler cüzdanda kalır (sahibi: $owner).';
  }

  @override
  String get verifyEmail => 'E-postayı doğrula';

  @override
  String get emailNotVerified => 'Doğrulanmadı';

  @override
  String get wrongEmailGoBack => 'E-posta yanlış mı? Geri dönüp düzeltin';

  @override
  String get verifyEmailReason =>
      'Cüzdan davetleri e-postayla gönderilir, bu yüzden uygulamanın bu adresin size ait olduğunu bilmesi gerekir.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Davetleri görmek için e-postanızı doğrulayın';

  @override
  String verificationCodeSent(String email) {
    return '$email adresine 6 haneli bir kod gönderdik. Kod 15 dakika geçerlidir. Spam klasörünü de kontrol edin.';
  }

  @override
  String get resendCode => 'Kodu tekrar gönder';

  @override
  String resendCodeIn(int seconds) {
    return 'Tekrar gönder ($seconds sn)';
  }

  @override
  String get confirmCode => 'Doğrula';

  @override
  String get appLock => 'Uygulama kilidi';

  @override
  String get appLockWithPin => 'PIN ile kilitle';

  @override
  String get appLockOn => 'Açık';

  @override
  String get appLockOff => 'Kapalı';

  @override
  String get appLockExplain =>
      'Uygulama yeniden açıldığında veya 30 saniye ya da daha uzun süre ayrıldığınızda kilitlenir. Çıkış yapmak kilidi kapatır.';

  @override
  String get unlockWithBiometrics => 'Parmak izi veya yüzle aç';

  @override
  String get biometricReason => 'Uygulamayı açmak için kimliğinizi doğrulayın';

  @override
  String get changePin => 'PIN’i değiştir';

  @override
  String get createPin => 'PIN oluştur';

  @override
  String get createPinHint => 'Yalnızca sizin bildiğiniz rakamlar seçin';

  @override
  String get repeatPin => 'PIN’i tekrarla';

  @override
  String get repeatPinHint => 'Aynı rakamları tekrar girin';

  @override
  String get useFourDigitPin => '4 haneli PIN kullan';

  @override
  String get useSixDigitPin => '6 haneli PIN kullan';

  @override
  String get enterPin => 'PIN girin';

  @override
  String get enterCurrentPin => 'Mevcut PIN’i girin';

  @override
  String get wrongPin => 'PIN yanlış';

  @override
  String get pinMismatch => 'PIN’ler eşleşmiyor. Lütfen baştan başlayın.';

  @override
  String get pinTooEasy =>
      'Bu PIN çok kolay tahmin edilir. Başka bir tane seçin.';

  @override
  String get pinErase => 'Bir rakam sil';

  @override
  String get forgotPin => 'PIN’imi unuttum';

  @override
  String get forgotPinExplain =>
      'Çıkış yapılacak. Yeniden girmek ve yeni PIN belirlemek için tekrar giriş yapın. Bu cihazdaki veriler korunur.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds saniye',
      one: '$seconds saniye',
    );
    return 'Çok fazla yanlış deneme. $_temp0 sonra tekrar deneyin.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count/$total rakam girildi';
  }

  @override
  String get debtBook => 'Borç defteri';

  @override
  String get addDebt => 'Borç ekle';

  @override
  String get debtOwedToMe => 'Alacaklarım';

  @override
  String get debtIOwe => 'Borçlarım';

  @override
  String get debtSettled => 'Kapandı';

  @override
  String get debtTheyOweMe => 'Bana kalan borcu';

  @override
  String get debtIOweThem => 'Kalan borcum';

  @override
  String get debtCollect => 'Tahsilat kaydet';

  @override
  String get debtRepay => 'Geri ödeme kaydet';

  @override
  String get debtSetReminder => 'Hatırlatıcı kur';

  @override
  String get debtPerson => 'Borç alan/veren';

  @override
  String get debtPersonHint => 'Bir ad girin';

  @override
  String debtSamePerson(String name) {
    return 'Borç defterindeki mevcut adı kullan: $name';
  }

  @override
  String get debtRename => 'Yeniden adlandır veya birleştir';

  @override
  String debtMergeWith(String target) {
    return 'Birleştir: $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return '$source adı $target olarak değiştirilsin mi?';
  }

  @override
  String debtRenameNote(String source) {
    return '$source adına kayıtlı tüm borç ve geri ödemeler yeni adı alacak.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return '$source adına kayıtlı tüm borç ve geri ödemeler şu kişiye taşınacak: $target. Yalnızca aynı kişiyse birleştir, çünkü bu işlem geri alınamaz.';
  }

  @override
  String get debtDueDate => 'Son ödeme tarihi';

  @override
  String get debtNoDueDate => 'Son ödeme tarihi yok';

  @override
  String get debtClearDueDate => 'Son ödeme tarihini kaldır';

  @override
  String get debtDueToday => 'Son gün bugün';

  @override
  String get debtUnnamed => 'Adsız';

  @override
  String get debtUnnamedHint => 'Borç defterine katmak için bir ad ekleyin';

  @override
  String get debtNotCountedYet => 'ileri tarihli, henüz sayılmadı';

  @override
  String get debtPersonEmpty => 'Burada kalan bir şey yok.';

  @override
  String get debtBookEmpty =>
      'Henüz borç yok. Verilen veya alınan borcu bir adla kaydedin, uygulama kalanı takip etsin.';

  @override
  String get debtBookExplain =>
      'Bakiyeler, adı olan Borç işlemlerinden hesaplanır. Bir kısmı geri ödendiğinde aynı adla tahsilat veya geri ödeme kaydedin. Faizi ayrı bir gelir veya gider olarak kaydedin.';

  @override
  String debtDueOn(String date) {
    return 'Son ödeme: $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün gecikti',
      one: '$days gün gecikti',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adsız borç',
      one: '$count adsız borç',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Tahsil edilecek, $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Ödenecek, $name: $amount';
  }

  @override
  String get quickEntry => 'Hızlı giriş';

  @override
  String get quickEntryHint => 'örn. kahve 85';

  @override
  String get quickEntryExamples =>
      'Tutar içeren bir satır yazın, kategoriyi uygulama seçsin:\n• dün öğle yemeği 250\n• benzin 1500 pazartesi\n• Ali\'ye 500 borç verdim';

  @override
  String get quickEntryNoAmount => 'Henüz tutar yok';

  @override
  String get quickEntryEditMore => 'Daha fazla düzenle';

  @override
  String get quickEntryDate => 'Tarih';

  @override
  String get importFile => 'CSV/Excel’den içe aktar';

  @override
  String get importIntro =>
      'Başka bir uygulamadan veya tablodan işlemleri aktarın.';

  @override
  String get importHelp =>
      'Tarih ve tutar sütunu olan bir .xlsx veya .csv dosyası. Varsa kategori, cüzdan ve not sütunları da kullanılır.\n\nİçe aktarmadan önce her şeyi gözden geçirirsiniz ve hemen ardından geri alabilirsiniz.';

  @override
  String get importChooseFile => 'Dosya seç';

  @override
  String get importOtherFile => 'Başka dosya seç';

  @override
  String get importNeedWallet =>
      'İçe aktarmadan önce en az bir cüzdan oluşturun.';

  @override
  String get importColumns => 'Dosyadaki sütunlar';

  @override
  String get importColumnsMissing =>
      'Tarih ve tutarın hangi sütunlarda olduğunu belirtin.';

  @override
  String get importColumnNone => 'Yok';

  @override
  String get importFieldDate => 'Tarih';

  @override
  String get importFieldAmount => 'Tutar';

  @override
  String get importFieldMoneyIn => 'Giren para';

  @override
  String get importFieldMoneyOut => 'Çıkan para';

  @override
  String get importFieldType => 'Tür (gelir/gider)';

  @override
  String get importFieldCategory => 'Kategori';

  @override
  String get importFieldWallet => 'Cüzdan';

  @override
  String get importFieldCurrency => 'Para birimi';

  @override
  String get importFieldNote => 'Not';

  @override
  String get importFieldPerson => 'Borç alan/veren';

  @override
  String get importFieldDueDate => 'Son ödeme tarihi';

  @override
  String get importWallets => 'Aktarılacak cüzdan';

  @override
  String get importWalletUnnamed => 'Tüm işlemler';

  @override
  String get importCategories => 'Uygulamada henüz olmayan kategoriler';

  @override
  String get importCategoryUnnamed => 'Kategori belirtilmemiş';

  @override
  String get importSimilarNames => 'Benzer adlar';

  @override
  String get importSimilarNamesHelp =>
      'Aynı kişiyse aç, böylece borç defteri onu iki kişiye bölmez.';

  @override
  String importRecordAs(String name, String target) {
    return '$name adını $target olarak kaydet';
  }

  @override
  String get importKeepBalance => 'Cüzdan bakiyelerini koru';

  @override
  String get importKeepBalanceHelp =>
      'Cüzdan bakiyeleri zaten doğruysa açın: uygulama ilk işlemden önce bir düzeltme ekler. Yeni ve boş bir cüzdan için kapatın.';

  @override
  String get importBalanceAfter => 'İçe aktarma sonrası bakiye';

  @override
  String get importSample => 'Önizleme';

  @override
  String get importNothing => 'İçe aktarılacak yeni işlem yok.';

  @override
  String get importTransfersNote =>
      'Transferler gelir veya gider olarak değil, bakiye düzeltmesi olarak kaydedilir.';

  @override
  String get importUndo => 'Geri al';

  @override
  String get importUndone =>
      'Geri alındı. Yeni oluşturulan kategoriler korundu.';

  @override
  String get importFinish => 'Tamam';

  @override
  String get importNoGroup =>
      'Kategori grupları henüz yüklenmedi. İnternete bağlanıp tekrar deneyin.';

  @override
  String importCategoryNew(String name) {
    return '“$name” oluştur';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satır',
      one: '$count satır',
    );
    return '$_temp0 içe aktarılamadı';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Satır $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return 'Kayıtlarınızda zaten bulunan $_temp0 atlandı.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlemi',
      one: '$count işlemi',
    );
    return '$_temp0 içe aktar';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$_temp0 içe aktarıldı';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$_temp0, $from - $to';
  }

  @override
  String get events => 'Etkinlikler';

  @override
  String get eventAdd => 'Etkinlik ekle';

  @override
  String get eventNew => 'Yeni etkinlik';

  @override
  String get eventEdit => 'Etkinliği düzenle';

  @override
  String get eventEmpty => 'Henüz etkinlik yok';

  @override
  String get eventExplanation =>
      'Gezi veya düğün gibi bir olayın gelir ve giderlerini gruplayıp ne kadar tuttuğunu görün.';

  @override
  String get eventRunning => 'Devam ediyor';

  @override
  String get eventFinished => 'Bitti';

  @override
  String get eventLoadFailed => 'Etkinlikler yüklenemedi';

  @override
  String get eventName => 'Etkinlik adı';

  @override
  String get eventNameHint => 'Örneğin: Da Nang gezisi';

  @override
  String get eventStart => 'Başlangıç tarihi';

  @override
  String get eventEnd => 'Bitiş tarihi';

  @override
  String get eventNoEnd => 'Belirlenmedi';

  @override
  String get eventWallet => 'Cüzdan';

  @override
  String get eventAllWallets => 'Tüm cüzdanlarım';

  @override
  String get eventEndBeforeStart =>
      'Bitiş tarihi başlangıç tarihinden önce olamaz.';

  @override
  String eventFromDate(String date) {
    return 'Kaynak: $date';
  }

  @override
  String get eventSpent => 'Harcanan';

  @override
  String get eventReceived => 'Alınan';

  @override
  String get eventNothingYet => 'İşlem yok';

  @override
  String get eventNoTransactions =>
      'Henüz işlem yok. İşlem eklerken daha fazla ayrıntı altında bu etkinliği seçin veya otomatik seçilmesi için seyahat modunu açın.';

  @override
  String get eventNone => 'Etkinlik yok';

  @override
  String get eventChoose => 'Etkinlik seçin';

  @override
  String get eventDeleteTitle => 'Etkinliği sil';

  @override
  String eventDeleteMessage(String name) {
    return '“$name” silinsin mi? İşlemleri kayıtlarınızda kalır.';
  }

  @override
  String get travelMode => 'Seyahat modu';

  @override
  String get travelModeHelp =>
      'Yeni işlemler otomatik olarak bu etkinliğe eklenir. Etkinlik bitince kapanır.';

  @override
  String get travelModeOn => 'Açık';

  @override
  String get moreDetails => 'Daha fazla ayrıntı';

  @override
  String get excludeFromReport => 'Rapor dışında bırak';

  @override
  String get excludeFromReportHelp =>
      'Cüzdan bakiyesini yine değiştirir ama gelir, gider, bütçe ve raporlarda sayılmaz.';

  @override
  String get excludedIncomeRow => 'Rapor dışı gelir';

  @override
  String get excludedExpenseRow => 'Rapor dışı gider';

  @override
  String get transferFee => 'Transfer ücreti';

  @override
  String get transferFeeAdd => 'Ücret ekle';

  @override
  String get transferFeeHelp =>
      'Ücret, kaynak cüzdanda ayrı bir gider olarak kaydedilir.';

  @override
  String get transferFeeCategory => 'Ücret kategorisi';

  @override
  String get transferFeeNote => 'Transfer ücreti';

  @override
  String suggestedCategory(String name) {
    return 'Öneri: $name';
  }

  @override
  String get walletTypeCredit => 'Kredi kartı';

  @override
  String get walletTypeCreditSubtitle =>
      'Limiti, borcunuzu ve son ödeme tarihini takip edin';

  @override
  String get creditLimit => 'Kredi limiti';

  @override
  String get creditOwed => 'Borç tutarı';

  @override
  String get creditOwedAtStart => 'Başlangıç borcu';

  @override
  String get creditOwedHelp =>
      'Son ekstrenizdeki bakiyeyi girin. Her kart harcaması borcunuza eklenir; karta para transfer etmek borcu öder.';

  @override
  String get creditAvailable => 'Kullanılabilir limit';

  @override
  String get statementDay => 'Hesap kesim günü';

  @override
  String get paymentDueDay => 'Son ödeme günü';

  @override
  String dayOfEveryMonth(int day) {
    return 'Her ayın $day. günü';
  }

  @override
  String get dayOfMonthNote =>
      'Bu günün olmadığı aylarda ayın son günü kullanılır.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra',
      one: 'yarın',
      zero: 'bugün',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'son güne $days gün kaldı',
      one: 'son gün yarın',
      zero: 'son gün bugün',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Borcunuz $amount';
  }

  @override
  String get nextDueDate => 'Sonraki son ödeme tarihi';

  @override
  String get payCredit => 'Kart borcunu öde';

  @override
  String get archived => 'Arşivlendi';

  @override
  String get archiveWallet => 'Cüzdanı arşivle';

  @override
  String get unarchiveWallet => 'Bu cüzdanı tekrar kullan';

  @override
  String archiveWalletTitle(String name) {
    return '$name cüzdanı arşivlensin mi?';
  }

  @override
  String get archiveWalletMessage =>
      'Cüzdan seçim listelerinden çıkar ve toplam bakiyenize sayılmaz. Geçmiş işlemleri kayıtlarda ve raporlarda kalır.\n\nBu cüzdanın yinelenen işlemleri kapatılır. Cüzdanı tekrar kullanırsanız bunları kendiniz yeniden açmanız gerekir.';

  @override
  String get archivedWalletNote =>
      'Bu cüzdan arşivlendiği için işlem ekleyemezsiniz.';

  @override
  String get walletEditHint =>
      'Sıralamak için soldaki tutamacı sürükleyin. Cüzdanı toplam dışında bırakmak için anahtarını kapatın.';

  @override
  String get walletCategories => 'Cüzdan kategorileri';

  @override
  String get walletCategoriesAll => 'Tüm kategoriler kullanılıyor';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategori',
      one: '$count kategori',
    );
    return '$_temp0 kapalı';
  }

  @override
  String get walletCategoriesHelp =>
      'Kapattığınız kategoriler bu cüzdana işlem eklerken artık görünmez. Geçmiş işlemler ve raporlar değişmez.';

  @override
  String get turnAllOn => 'Tümünü aç';

  @override
  String get turnAllOff => 'Tümünü kapat';

  @override
  String get categoryWallets => 'Kullanan cüzdanlar';

  @override
  String get categoryWalletsHelp =>
      'Bir cüzdan için kapatırsanız kategori orada işlem eklerken artık görünmez. Geçmiş işlemler ve raporlar değişmez.';

  @override
  String get mergeCategory => 'Başkasıyla birleştir';

  @override
  String get mergeAction => 'Birleştir';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '$source, $target ile birleştirilsin mi?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$_temp0 şuraya taşınır: $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alt kategori',
      one: '$count alt kategori',
    );
    return '$_temp0 şuraya taşınır: $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bütçe',
      one: '$count bütçe',
    );
    return '$_temp0 şuraya taşınır: $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bütçe',
      one: '$count bütçe',
    );
    return '$target için o dönemde zaten bütçe olduğundan $_temp0 kaldırılır.';
  }

  @override
  String mergeFinalNote(String source) {
    return '$source kategorisi silinir. Bu işlem geri alınamaz.';
  }

  @override
  String get noMergeTarget => 'Birleştirilecek aynı türde kategori yok.';

  @override
  String get sortCategories => 'Sırala';

  @override
  String get sortByName => 'Ada göre';

  @override
  String get sortByFrequency => 'En çok kullanılan';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString işlem',
      one: '$countString işlem',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Gün sonu bakiyesi';

  @override
  String get viewMode => 'Görünüm';

  @override
  String get viewByTransaction => 'İşleme göre';

  @override
  String get viewByCategory => 'Kategoriye göre';

  @override
  String get viewCalendar => 'Takvim';

  @override
  String get calendarTitle => 'İşlem takvimi';

  @override
  String get calendarDayEmpty => 'Bu gün işlem yok.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Gün hücreleri yalnızca $currency gösterir. Tüm işlemleri görmek için bir güne dokunun.';
  }

  @override
  String get advancedSearch => 'Gelişmiş arama';

  @override
  String get searchResults => 'Arama sonuçları';

  @override
  String get searchResetFilters => 'Sıfırla';

  @override
  String get allCategoriesOption => 'Tüm kategoriler';

  @override
  String get amountFrom => 'En az tutar';

  @override
  String get amountTo => 'En çok tutar';

  @override
  String get anyDate => 'Herhangi';

  @override
  String get amountRangeInvalid => 'Alt tutar üst tutardan büyük olamaz.';

  @override
  String get searchNothingFound => 'Eşleşen işlem yok. Daha az koşul deneyin.';

  @override
  String get searchTotalsNote =>
      'Giren ve çıkan paraya transferler, bakiye düzeltmeleri ve rapor dışı işlemler dahil değildir.';

  @override
  String get duplicateTitle => 'İşlemi çoğalt';

  @override
  String get duplicateNotCopied =>
      'Fotoğraflar ve son ödeme tarihi kopyalanmaz.';

  @override
  String get duplicateEditFirst => 'Kaydetmeden önce düzenle';

  @override
  String get duplicateDone => 'İşlem çoğaltıldı';

  @override
  String duplicateDoneOn(String date) {
    return 'Yeni işlemin tarihi: $date.';
  }

  @override
  String get viewAction => 'Gör';

  @override
  String get previousDay => 'Önceki gün';

  @override
  String get nextDay => 'Sonraki gün';

  @override
  String get photos => 'Fotoğraflar';

  @override
  String photosHelp(int max) {
    return 'Fiş, fatura... en fazla $max fotoğraf.';
  }

  @override
  String get addPhoto => 'Fotoğraf ekle';

  @override
  String get removePhoto => 'Fotoğrafı kaldır';

  @override
  String get takePhoto => 'Fotoğraf çek';

  @override
  String get chooseFromLibrary => 'Galeriden seç';

  @override
  String get photoOpenFailed =>
      'Kamera veya galeri açılamadı. Cihaz ayarlarından uygulamanın izinlerini kontrol edin.';

  @override
  String photoUnsupported(int size) {
    return 'Bu fotoğraf kullanılamıyor. $size MB altında bir JPG, PNG veya WebP seçin.';
  }

  @override
  String get photoLoadFailed => 'Fotoğraf yüklenmedi';

  @override
  String photoCounter(int index, int total) {
    return 'Fotoğraf $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Bütçe kapsamı';

  @override
  String get budgetScopeTotalHelp => 'Dönemdeki tüm harcamalar';

  @override
  String get budgetScopeCategoriesHelp =>
      'Tek limiti paylaşan bir veya daha çok kategori';

  @override
  String get remainingCategories => 'Kalan kategoriler';

  @override
  String get budgetScopeRemainingHelp =>
      'Aynı dönemde kendi bütçesi olmayan kategorilerdeki harcamalar';

  @override
  String doneWithCount(int count) {
    return 'Tamam ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Dahil olduğu kategori: $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return '$range için “$name” bütçesi zaten var. Onu düzenleyin ya da başka kategori veya dönem seçin.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names ve $count tane daha';
  }

  @override
  String get finishedBudgets => 'Biten bütçeler';

  @override
  String get noFinishedBudgets =>
      'Henüz biten bütçe yok. Bütçeler dönemleri bitince burada görünür.';

  @override
  String get firstDayOfMonthLabel => 'Ayın ilk günü';

  @override
  String get firstDayOfMonthHelp =>
      'Maaş gününüzü seçin; “bu ay” o günden sonraki ayın bir önceki gününe kadar sürer. Bu cihazdaki genel bakış, işlemler, raporlar ve yeni bütçeler için geçerlidir. Mevcut bütçelerin dönemi değişmez.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Önceki $count ayın ortalaması',
      one: 'Önceki $count ayın ortalaması',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Önceki ay';

  @override
  String get byMemberTitle => 'Üyeye göre';

  @override
  String get byMemberMe => 'Siz';

  @override
  String get bills => 'Faturalar';

  @override
  String get billAdd => 'Fatura ekle';

  @override
  String get billEdit => 'Faturayı düzenle';

  @override
  String get billEmpty => 'Henüz fatura yok';

  @override
  String get billExplanation =>
      'Elektrik, su, internet, okul ücreti... Ödeme zamanı gelince hatırlatılır ve yalnızca Öde’ye dokunduğunuzda kaydedilir.';

  @override
  String get billOverdue => 'Gecikti';

  @override
  String get billDueSoon => '7 gün içinde ödenecek';

  @override
  String get billLater => 'Yaklaşan';

  @override
  String get billFinished => 'Bitti';

  @override
  String get billPay => 'Öde';

  @override
  String get billSkip => 'Bu dönemi atla';

  @override
  String billSkipTitle(String date) {
    return '$date dönemi atlansın mı?';
  }

  @override
  String get billSkipMessage =>
      'Fatura sonraki döneme geçer ve gider kaydedilmez.';

  @override
  String get billFinish => 'Faturayı bitir';

  @override
  String get billResume => 'Faturayı sürdür';

  @override
  String get billDeleteTitle => 'Fatura silinsin mi?';

  @override
  String billDeleteMessage(String name) {
    return '“$name” silinsin mi? Kaydedilmiş ödemeler işlemlerinizde kalır.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Son ödeme $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün',
      one: '$days gün',
    );
    return '$_temp0 gecikti';
  }

  @override
  String billLastPaid(String date) {
    return 'Son tamamlanan dönem: $date';
  }

  @override
  String get billFirstDue => 'İlk son ödeme tarihi';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fatura',
      one: '$count fatura',
    );
    return 'Ödenecek $_temp0';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor: $amount ($category) ödemesini hatırlatır, cüzdan: $wallet. Her ödemede tutarı değiştirebilirsiniz.';
  }

  @override
  String billActionFailed(String message) {
    return 'Olmadı: $message';
  }

  @override
  String get exportFile => 'CSV/Excel’e dışa aktar';

  @override
  String get exportTitle => 'İşlemleri dışa aktar';

  @override
  String get exportRange => 'Zaman aralığı';

  @override
  String get exportAllTime => 'Tüm zamanlar';

  @override
  String get exportLastMonth => 'Geçen ay';

  @override
  String get exportThisYear => 'Bu yıl';

  @override
  String get exportCustomRange => 'Özel';

  @override
  String get exportType => 'İşlem türü';

  @override
  String get exportAllTypes => 'Tümü';

  @override
  String get exportFormat => 'Biçim';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işlem',
      one: '$count işlem',
    );
    return '$_temp0 dışa aktarılacak.';
  }

  @override
  String get exportNothing => 'Bu seçime uyan işlem yok.';

  @override
  String get exportTypeNote =>
      'Transferler ve bakiye düzeltmeleri yalnızca “Tümü” seçiliyken dahil edilir.';

  @override
  String get exportOfflineNote =>
      'Çevrimdışısınız, bu yüzden dosyada yalnızca bu cihazdaki veriler olur.';

  @override
  String get exportAction => 'Dışa aktar';

  @override
  String exportFailed(String message) {
    return 'Dışa aktarılamadı: $message';
  }

  @override
  String get widgetAdd => 'İşlem ekle';

  @override
  String get agree => 'Kabul et';

  @override
  String get send => 'Gönder';

  @override
  String get skip => 'Atla';

  @override
  String get viewPlans => 'Planları gör';

  @override
  String get aiUnavailable =>
      'Bu özellik şu anda kullanılamıyor. Bağlantınızı kontrol edip daha sonra tekrar deneyin.';

  @override
  String get aiNeedsPremium =>
      'Fiş tarama ve yapay zeka asistanı için Premium plan gerekir.';

  @override
  String get aiConsentTitle => 'Yapay zeka hizmetine veri gönderme';

  @override
  String get aiConsentBody =>
      'Bu özelliği kullanmak için uygulama; taradığınız fiş fotoğraflarını, sorularınızı ve kayıtlarınızdaki ilgili bilgileri (tutarlar, kategoriler, notlar, cüzdan adları, borç aldığınız veya verdiğiniz kişilerin adları) ABD’deki Anthropic tarafından işletilen Claude yapay zeka hizmetine gönderir.\n\nUygulama sunucusu konuşmayı saklamaz. Anthropic verileri en fazla 30 gün tutabilir.\n\nBunu istediğiniz zaman Ayarlar’dan kapatabilirsiniz.';

  @override
  String get aiConsentSetting => 'Yapay zekaya veri gönder';

  @override
  String get aiConsentOn => 'İzin verildi';

  @override
  String get aiConsentOff => 'İzin verilmedi';

  @override
  String get aiConsentRevoke =>
      'Yeniden onay verene kadar fiş tarama ve asistan çalışmaz.';

  @override
  String get turnOff => 'Kapat';

  @override
  String get scanReceipt => 'Fiş tara';

  @override
  String get readingReceipt => 'Fiş okunuyor...';

  @override
  String get receiptNoAmount =>
      'Fişteki tutar okunamıyor. Lütfen kendiniz girin.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Fiş $currency cinsinden ama $currency cüzdanınız yok. Asıl tutar notta; lütfen çevrilmiş tutarı girin.';
  }

  @override
  String get assistant => 'Yapay zeka asistanı';

  @override
  String get assistantIntro =>
      'Harcamalarınızı kendi sözlerinizle sorun. Asistan kayıtlarınızı yalnızca okur; hiçbir şey eklemez veya değiştirmez.';

  @override
  String get assistantSampleTop => 'Bu ay en çok neye harcadım?';

  @override
  String get assistantSampleCompare => 'Nerede geçen aydan fazla harcıyorum?';

  @override
  String get assistantSampleBudget => 'Hangi bütçeler bitmek üzere?';

  @override
  String get assistantHint => 'Bir soru yazın';

  @override
  String get assistantThinking => 'Kayıtlarınıza bakılıyor...';

  @override
  String get assistantDisclaimer =>
      'Yapay zeka yanılabilir. Önemli rakamları tekrar kontrol edin.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
      one: '$count soru',
    );
    return 'Bugün $_temp0 hakkınız kaldı.';
  }

  @override
  String get bankInbox => 'Banka işlemleri';

  @override
  String bankItemsWaiting(int count) {
    return 'İncelenecek $count banka işlemi';
  }

  @override
  String get bankInboxEmpty =>
      'İncelenecek bir şey yok. Bankanız para girişi veya çıkışı bildirdiğinde onaylamanız için burada görünür.';

  @override
  String get bankRecord => 'Kaydet';

  @override
  String get bankMaybeRecorded =>
      'Kayıtlarınızda bu güne ait aynı tutar zaten var.';

  @override
  String get bankNeedsVndWallet =>
      'Henüz bağlanmamış bir VND cüzdanı gerekiyor.';

  @override
  String get bankReadTitle => 'Banka bildirimlerini oku';

  @override
  String get bankReadSubtitle => 'Bu cihazda işlenir';

  @override
  String get bankReadDisclosure =>
      'Uygulama, giren ve çıkan parayı bulmak için banka ve e-cüzdan uygulamalarının bildirimlerini kapalıyken bile okur.\n\nBildirimler bu cihazda kalır ve asla sunucuya gönderilmez. Uygulama OTP kodu içeren bildirimleri saklamaz ve diğer uygulamaları yok sayar.\n\nSonraki ekranda, Android listesinde bu uygulamayı açın.';

  @override
  String get bankReadOffTitle => 'Bildirimleri okumayı durdur';

  @override
  String get bankReadOffBody =>
      'Bildirimlerden gelen ve henüz kaydetmediğiniz kalemler silinecek. Kaydedilmiş işlemler kalır.';

  @override
  String get bankLinks => 'Banka bağlantıları';

  @override
  String get bankLinksSubtitle => 'İşlemleri SePay üzerinden al';

  @override
  String get bankLinkIntro =>
      'SePay bakiye değişikliklerini izleyen bir hizmettir. Hesabı orada açar ve bankanızı orada bağlarsınız. Bu uygulama banka şifrenizi asla istemez ve görmez.';

  @override
  String get bankLinkAdd => 'Cüzdan bağla';

  @override
  String get bankLinkPickWallet => 'Banka hesabının cüzdanı';

  @override
  String get bankLinkWaiting => 'Henüz işlem alınmadı';

  @override
  String bankLinkLast(String date) {
    return 'Son alınan: $date';
  }

  @override
  String get bankLinkNewKey => 'Yeni anahtar';

  @override
  String get bankLinkNewKeyConfirm =>
      'Eski anahtar çalışmaz olur. İşlem almaya devam etmek için yeni anahtarı SePay’e yapıştırın.';

  @override
  String get bankLinkRemove => 'Bağlantıyı kaldır';

  @override
  String get bankLinkRemoveConfirm =>
      'Bu cüzdan için kaydetmediğiniz kalemler kaldırılacak. Kaydedilmiş işlemler kalır.';

  @override
  String get bankLinkStep1 =>
      'sepay.vn adresinde hesap oluşturun ve banka hesabınızı ekleyin.';

  @override
  String get bankLinkStep2 =>
      'WebHooks bölümünü açın, bir webhook ekleyin ve hem para girişini hem para çıkışını seçin.';

  @override
  String get bankLinkStep3 =>
      'Aşağıdaki adresi çağrılacak URL olarak yapıştırın.';

  @override
  String get bankLinkStep4 =>
      'API Key kimlik doğrulamasını seçin ve aşağıdaki anahtarı yapıştırın.';

  @override
  String get bankLinkUrl => 'Webhook adresi';

  @override
  String get bankLinkKey => 'Anahtar';

  @override
  String get bankLinkKeyOnce =>
      'Anahtar yalnızca bir kez gösterilir. Anahtarı bilen herkes inceleme listenize sahte kalem gönderebilir, bu yüzden gizli tutun.';

  @override
  String get bankNeedsWallet =>
      'Bunu kaydetmek için bir VND cüzdanı gerekiyor.';

  @override
  String get errorUnexpected => 'Bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get errorTimeout =>
      'Sunucu çok geç yanıt verdi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get errorOffline =>
      'Sunucuya ulaşılamıyor. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get errorCancelled => 'İstek iptal edildi.';

  @override
  String get errorInsecure => 'Sunucu bağlantısı güvenli değil.';

  @override
  String get errorDeviceLimit => 'Planınızın cihaz sınırına ulaştınız.';

  @override
  String get errorBadRequest => 'Bazı bilgiler geçerli değil.';

  @override
  String get errorSessionExpired =>
      'Oturumunuzun süresi doldu. Lütfen tekrar giriş yapın.';

  @override
  String get errorForbidden => 'Bunu yapma yetkiniz yok.';

  @override
  String get errorNotFound => 'Hiçbir şey bulunamadı.';

  @override
  String get errorConflict => 'Bu zaten var.';

  @override
  String get errorServer =>
      'Sunucuda bir sorun var. Lütfen daha sonra tekrar deneyin.';

  @override
  String get typeDebt => 'Borç';

  @override
  String get typeTransferOut => 'Giden transfer';

  @override
  String get typeTransferIn => 'Gelen transfer';

  @override
  String get transferInTitle => 'Transfer alındı';

  @override
  String transferTo(String wallet) {
    return 'Alıcı: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Kaynak: $wallet';
  }

  @override
  String get periodFuture => 'Yaklaşan';

  @override
  String get periodThisQuarter => 'Bu çeyrek';

  @override
  String get periodLastQuarter => 'Geçen çeyrek';

  @override
  String get periodLastYear => 'Geçen yıl';

  @override
  String get modeDay => 'Güne göre';

  @override
  String get modeWeek => 'Haftaya göre';

  @override
  String get modeMonth => 'Aya göre';

  @override
  String get modeQuarter => 'Çeyreğe göre';

  @override
  String get modeYear => 'Yıla göre';

  @override
  String get modeCustom => 'Özel aralık';

  @override
  String get periodAll => 'Tüm zamanlar';

  @override
  String get freqDaily => 'Günlük';

  @override
  String get freqWeekly => 'Haftalık';

  @override
  String get freqBiweekly => 'İki haftada bir';

  @override
  String get freqMonthly => 'Aylık';

  @override
  String get freqQuarterly => 'Üç aylık';

  @override
  String get freqYearly => 'Yıllık';

  @override
  String get reminderTypeGoal => 'Hedef';

  @override
  String get unknownDevice => 'Adsız cihaz';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün önce',
      one: '$count gün önce',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay önce',
      one: '$count ay önce',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Banka hesabı';

  @override
  String get walletTypeSavingsLabel => 'Birikim';

  @override
  String get allWalletsScope => 'Tüm cüzdanlar';

  @override
  String get transactionsLoadFailed => 'İşlemler yüklenemedi';

  @override
  String get notificationChannel => 'Bildirimler';

  @override
  String get notificationsTitle => 'Bildirimler';

  @override
  String get noNotificationsYet => 'Henüz bildirim yok';

  @override
  String get notificationsExplanation =>
      'Hatırlatıcılar, faturalar, bütçeler ve ortak cüzdanlardaki değişiklikler burada görünür.';

  @override
  String get couldNotLoadNotifications => 'Bildirimler yüklenemedi';

  @override
  String get unreadLabel => 'Okunmadı';

  @override
  String get csvType => 'Tür';

  @override
  String get csvCurrency => 'Para birimi';

  @override
  String get importBadDate => 'Tarih okunamadı';

  @override
  String get importBadAmount => 'Tutar okunamadı';

  @override
  String get importZeroAmount => 'Tutar 0';

  @override
  String get importAmountTooLarge => 'Tutar çok büyük';

  @override
  String get importEmptyFile => 'Dosya boş.';

  @override
  String get importFileTooLarge =>
      'Dosya çok büyük (en fazla 10 MB). Daha küçük dosyalara bölün.';

  @override
  String get importNoData => 'Dosyada veri yok.';

  @override
  String get importBadEncoding =>
      'Bu dosyadaki metin okunamadı. .xlsx veya “CSV UTF-8” olarak yeniden kaydedin.';

  @override
  String get importOldExcel =>
      'Eski Excel dosyaları (.xls) ve şifre korumalı dosyalar okunamaz. Excel’de açıp .xlsx veya .csv olarak kaydedin.';

  @override
  String get importBadExcel =>
      'Bu Excel dosyası okunamadı. Excel’de açıp yeniden kaydedin.';

  @override
  String get importExcelTooLarge =>
      'Excel dosyası çok büyük. Daha küçük dosyalara bölün.';

  @override
  String get importExcelNoData => 'Excel dosyasında veri yok.';

  @override
  String importColumn(int number) {
    return 'Sütun $number';
  }

  @override
  String get uncategorized => 'Kategorisiz';

  @override
  String get importBalanceNote => 'İçe aktarılan dosya için bakiye düzeltmesi';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from, $to cüzdanına aktarılamaz';
  }

  @override
  String get categoryInUse =>
      'Bu kategori kullanımda olduğu için silinemez. Bunun yerine gizleyebilirsiniz.';

  @override
  String get categoryPendingSync =>
      'Bu kategorideki bazı işlemler henüz yüklenmedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get googleNotConfigured => 'Google ile giriş web’de ayarlanmamış.';

  @override
  String get googleNoToken =>
      'Google kimliğinizi doğrulamadı. Lütfen tekrar deneyin.';

  @override
  String get reminderNotFound => 'Hatırlatıcı bulunamadı.';

  @override
  String get recurringNeedsWallet => 'Yinelenen işlem için bir cüzdan seçin.';

  @override
  String get recurringNotFound => 'Yinelenen işlem bulunamadı.';

  @override
  String get walletNotFound => 'Bu cüzdan bu cihazda yok.';

  @override
  String get budgetNotFound => 'Bu bütçe bu cihazda yok.';

  @override
  String get perkWallets => 'Cüzdanlar';

  @override
  String get perkDevices => 'Cihazlar';

  @override
  String get perkCategories => 'Kendi gider kategorilerinizi oluşturun';

  @override
  String get perkAi => 'Fiş tarama ve yapay zeka asistanı';

  @override
  String get upgradeToPremium => 'Premium\'a geç';

  @override
  String get premiumPlan => 'Premium plan';

  @override
  String get purchaseFailed =>
      'Satın alma tamamlanamadı. Sizden ücret alınmadıysa lütfen tekrar deneyin.';

  @override
  String get purchasePending =>
      'Google Play ödemenizi bekliyor. Ödeme tamamlanınca planınız açılacak.';

  @override
  String get purchaseNotConfirmed =>
      'Sunucuya ulaşılamıyor. Ödeme yaptıysanız yeniden çevrimiçi olduğunuzda planınız açılacak.';

  @override
  String get noPurchaseToRestore =>
      'Bu Google hesabıyla satın alınmış bir plan bulunamadı.';

  @override
  String get subscribePlan => 'Abone ol';

  @override
  String pricePerMonth(String price) {
    return 'Ayda $price';
  }

  @override
  String pricePerYear(String price) {
    return 'Yılda $price';
  }

  @override
  String get planAutoRenews =>
      'Planınız siz iptal edene kadar Google Play üzerinden otomatik yenilenir. Google Play\'de istediğiniz zaman iptal edebilirsiniz.';

  @override
  String get restorePurchase => 'Satın alımı geri yükle';

  @override
  String get manageInGooglePlay => 'Planı Google Play\'de yönet';

  @override
  String get changePlan => 'Planı değiştir';

  @override
  String get changePlanNote =>
      'Google Play yeni planın ücretini hemen alır ve mevcut planınızdan kalan süreyi ekler. Mevcut planınız artık yenilenmez.';

  @override
  String get planOnOtherGoogleAccount =>
      'Mevcut planınız bu Google hesabında değil. Planı satın aldığınız Google hesabına geçip tekrar deneyin.';

  @override
  String get deleteAccountKeepsPlan =>
      'Hesabınızı silmek Google Play planınızı iptal etmez. Yeniden ücret alınmaması için önce oradan iptal edin.';
}
