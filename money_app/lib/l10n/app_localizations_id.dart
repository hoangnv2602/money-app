// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Selamat datang kembali';

  @override
  String get loginCreateAccount => 'Buat akun baru';

  @override
  String get loginSubtitleLogin => 'Masuk untuk mengelola keuangan Anda';

  @override
  String get loginSubtitleRegister => 'Daftar untuk memulai';

  @override
  String get fullName => 'Nama lengkap';

  @override
  String get pleaseEnterFullName => 'Masukkan nama lengkap Anda';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Masukkan email Anda';

  @override
  String get pleaseEnterValidEmail => 'Masukkan email yang valid';

  @override
  String get password => 'Kata sandi';

  @override
  String get pleaseEnterPassword => 'Masukkan kata sandi Anda';

  @override
  String get passwordTooShort => 'Kata sandi minimal 6 karakter';

  @override
  String get login => 'Masuk';

  @override
  String get createAccount => 'Buat akun';

  @override
  String get or => 'Atau';

  @override
  String get continueWithGoogle => 'Lanjutkan dengan Google';

  @override
  String get noAccountYetRegister => 'Belum punya akun? Daftar';

  @override
  String get alreadyHaveAccountLogin => 'Sudah punya akun? Masuk';

  @override
  String get language => 'Bahasa';

  @override
  String get chooseLanguage => 'Pilih bahasa';

  @override
  String get chooseWallet => 'Pilih dompet';

  @override
  String get noWalletsYetCreateOne => 'Belum ada dompet. Buat satu dulu!';

  @override
  String get note => 'Catatan';

  @override
  String get enterNote => 'Masukkan catatan';

  @override
  String get chooseCategory => 'Pilih kategori';

  @override
  String get tabExpense => 'Pengeluaran';

  @override
  String get tabIncome => 'Pemasukan';

  @override
  String get tabDebt => 'Utang';

  @override
  String get otherGroup => 'Lainnya';

  @override
  String get noCategoriesForThisType => 'Belum ada kategori untuk jenis ini';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Tidak ada kategori yang cocok dengan “$keyword”';
  }

  @override
  String get search => 'Cari';

  @override
  String get account => 'Akun';

  @override
  String get reload => 'Muat ulang';

  @override
  String get manageAccount => 'Kelola akun';

  @override
  String get savingsGoals => 'Target tabungan';

  @override
  String get reminders => 'Pengingat';

  @override
  String get loggedInDevices => 'Perangkat yang masuk';

  @override
  String get changePassword => 'Ubah kata sandi';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Terang';

  @override
  String get support => 'Bantuan';

  @override
  String get aboutUs => 'Tentang';

  @override
  String get logout => 'Keluar';

  @override
  String appVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get defaultUserName => 'Pengguna';

  @override
  String get freeAccountUpgrade => 'Akun gratis';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · hingga $until';
  }

  @override
  String get myWallets => 'Dompet saya';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dompet',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informasi akun';

  @override
  String fullNameValue(String name) {
    return 'Nama lengkap: $name';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get close => 'Tutup';

  @override
  String get currentPassword => 'Kata sandi saat ini';

  @override
  String get newPasswordMinLength => 'Kata sandi baru (minimal 6 karakter)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Setelah diubah, Anda dapat memilih untuk mengeluarkan perangkat lain yang sedang masuk.';

  @override
  String get logoutAllDevicesTitle => 'Keluarkan perangkat lain?';

  @override
  String get logoutAllDevicesQuestion =>
      'Keluarkan semua perangkat lain yang sedang masuk?';

  @override
  String get keepAllDevicesLoggedIn => 'Tidak, biarkan';

  @override
  String get logoutAllDevicesConfirm => 'Keluarkan semua';

  @override
  String get cancel => 'Batal';

  @override
  String get change => 'Ubah';

  @override
  String get logoutConfirmMessage => 'Keluar dari perangkat ini?';

  @override
  String get registerTitle => 'Daftar';

  @override
  String get confirmPassword => 'Konfirmasi kata sandi';

  @override
  String get pleaseConfirmPassword => 'Konfirmasi kata sandi Anda';

  @override
  String get passwordsDoNotMatch => 'Kata sandi tidak cocok';

  @override
  String get navOverview => 'Ringkasan';

  @override
  String get navTransactions => 'Transaksi';

  @override
  String get navBudget => 'Anggaran';

  @override
  String get navTransactionSingular => 'Transaksi';

  @override
  String get transfer => 'Transfer';

  @override
  String get recurringShort => 'Berulang';

  @override
  String get addNew => 'Tambah baru';

  @override
  String get couldNotLoadOverview => 'Gagal memuat data ringkasan';

  @override
  String get retry => 'Coba lagi';

  @override
  String get totalBalance => 'Total saldo';

  @override
  String totalBalanceExcluding(int count) {
    return 'Total saldo (tanpa $count dompet tersembunyi)';
  }

  @override
  String get totalBalanceHelpText =>
      'Ini adalah total saldo semua dompet Anda.';

  @override
  String viewAllCount(int count) {
    return 'Lihat semua ($count)';
  }

  @override
  String get noWalletsYet => 'Belum ada dompet';

  @override
  String get notEnoughDataThisMonth =>
      'Data bulan ini belum cukup untuk dianalisis';

  @override
  String get totalExpense => 'Total pengeluaran';

  @override
  String totalSpentValue(String amount) {
    return 'Total pengeluaran: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Bulan $month/$year';
  }

  @override
  String get average => 'Rata-rata';

  @override
  String perDayValue(String amount) {
    return '$amount/hari';
  }

  @override
  String get viewDetails => 'Lihat detail';

  @override
  String get noPreviousMonthToCompare =>
      'tidak ada bulan sebelumnya untuk dibandingkan';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% dibanding bulan lalu';
  }

  @override
  String get spendingInsight => 'Analisis bulan ini';

  @override
  String get previousPeriod => 'Periode sebelumnya';

  @override
  String get nextPeriod => 'Periode berikutnya';

  @override
  String get choosePeriod => 'Pilih periode';

  @override
  String get spendingInsightHelpText =>
      'Kategori dengan pengeluaran terbesar bulan ini, rata-rata pengeluaran harian, dan perbandingan dengan bulan lalu.';

  @override
  String get reportThisMonth => 'Laporan bulan ini';

  @override
  String reportForMonth(int month, int year) {
    return 'Laporan $month/$year';
  }

  @override
  String get viewReport => 'Lihat laporan';

  @override
  String get totalSpentLabel => 'Total pengeluaran';

  @override
  String get totalIncome => 'Total pemasukan';

  @override
  String get reportPageTitle => 'Laporan';

  @override
  String get netIncomeLabel => 'Pemasukan bersih';

  @override
  String get viewDetailsAction => 'Lihat detail';

  @override
  String get netIncomeDetailTitle => 'Detail pemasukan bersih';

  @override
  String get expenseDetailTitle => 'Detail pengeluaran';

  @override
  String get incomeDetailTitle => 'Detail pemasukan';

  @override
  String reportExcludedNote(int count) {
    return 'Saldo tidak termasuk $count dompet yang dikecualikan dari total. Pemasukan dan pengeluaran tetap mencakup semua dompet.';
  }

  @override
  String get incomeShortLabel => 'Pemasukan';

  @override
  String get expenseShortLabel => 'Pengeluaran';

  @override
  String get reportByGroupLabel => 'Laporan per kelompok';

  @override
  String get viewGroupReportAction => 'Lihat laporan per kelompok';

  @override
  String get debtLabel => 'Utang';

  @override
  String get lendLabel => 'Meminjamkan';

  @override
  String get otherShortLabel => 'Lainnya';

  @override
  String get chooseWalletScopeTitle => 'Pilih cakupan';

  @override
  String get reportHelpMessage =>
      'Angka diambil dari transaksi yang dicatat di perangkat ini, sesuai periode dan cakupan dompet yang dipilih di atas. Uang pinjaman dihitung sebagai Pemasukan, sedangkan pembayaran utang/pemberian pinjaman dihitung sebagai Pengeluaran, karena keduanya mengubah saldo dompet yang sebenarnya.';

  @override
  String get noDataForPeriod =>
      'Tidak ada transaksi yang dicatat pada periode ini';

  @override
  String get chooseGroupLabel => 'Pilih kelompok';

  @override
  String get chooseGroupToViewReport =>
      'Pilih kelompok untuk melihat laporannya';

  @override
  String get dailyAverageLabel => 'Rata-rata harian';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Bandingkan dengan rata-rata 3 bulan';

  @override
  String get showAction => 'Tampilkan';

  @override
  String get hideAction => 'Sembunyikan';

  @override
  String get detailsTabLabel => 'Detail';

  @override
  String get trendTabLabel => 'Tren';

  @override
  String get transactionListLink => 'Daftar transaksi';

  @override
  String get overspent => 'Pengeluaran berlebih';

  @override
  String get remainingThisMonth => 'Sisa bulan ini';

  @override
  String get noIncomeRecordedThisMonth =>
      'Tidak ada pemasukan yang dicatat bulan ini';

  @override
  String percentOfIncomeSpent(String percent) {
    return '$percent% dari pemasukan terpakai';
  }

  @override
  String get quickActions => 'Aksi cepat';

  @override
  String get goals => 'Target';

  @override
  String get proPlan => 'Paket Pro';

  @override
  String get recentTransactions => 'Transaksi terbaru';

  @override
  String get viewAll => 'Lihat semua';

  @override
  String get noTransactionsYet => 'Belum ada transaksi';

  @override
  String get topSpending => 'Pengeluaran terbesar';

  @override
  String get noExpensesThisMonth =>
      'Tidak ada pengeluaran yang dicatat bulan ini';

  @override
  String get countedTowardTotal => 'Dihitung dalam total';

  @override
  String get notCountedTowardTotal => 'Tidak dihitung dalam total';

  @override
  String get done => 'Selesai';

  @override
  String get edit => 'Edit';

  @override
  String get grandTotal => 'Total keseluruhan';

  @override
  String get grandTotalHelpText =>
      'Total saldo dompet yang dihitung dalam total, tanpa dompet yang Anda kecualikan. Dompet mata uang asing ditampilkan terpisah karena aplikasi tidak mengonversi kurs.';

  @override
  String get addWallet => 'Tambah dompet';

  @override
  String get linkService => 'Hubungkan layanan';

  @override
  String deleteWalletTitle(String name) {
    return 'Hapus “$name”?';
  }

  @override
  String get deleteWalletMessage =>
      'Semua transaksi di dompet ini ikut terhapus dan tidak dapat dipulihkan. Transfer yang sudah dikirim ke dompet lain tetap ada di sana.';

  @override
  String get delete => 'Hapus';

  @override
  String get addWalletTitle => 'Tambah dompet';

  @override
  String get chooseWalletType => 'Pilih jenis dompet';

  @override
  String get walletTypeCash => 'Tunai';

  @override
  String get walletTypeCashSubtitle => 'Uang tunai di tangan';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeBankSubtitle => 'Rekening bank, kartu ATM';

  @override
  String get walletTypeEWallet => 'Dompet digital';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Dompet tabungan';

  @override
  String get walletTypeSavingsSubtitle => 'Uang tabungan';

  @override
  String get later => 'Nanti';

  @override
  String get currencyLabel => 'Mata uang';

  @override
  String get currencyListLoadError =>
      'Gagal memuat daftar mata uang. Periksa koneksi Anda dan coba lagi.';

  @override
  String get linkedBank => 'Bank terhubung';

  @override
  String get notLinked => 'Belum terhubung';

  @override
  String get noNoteYet => 'Belum ada catatan';

  @override
  String get excludeFromTotal => 'Kecualikan dari total';

  @override
  String get excludeFromTotalHelpText =>
      'Kecualikan dompet ini dari total saldo di layar utama';

  @override
  String get action => 'Tindakan';

  @override
  String get transferToAnotherWallet => 'Transfer ke dompet lain';

  @override
  String get deleteWallet => 'Hapus dompet';

  @override
  String get currencyVnd => 'Dong Vietnam';

  @override
  String get currencyUsd => 'Dolar AS';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Gagal memuat target';

  @override
  String get addGoal => 'Tambah target';

  @override
  String get noGoalsYet => 'Belum ada target';

  @override
  String get goalExplanation =>
      'Target adalah dompet tabungan dengan nominal target. Cukup masukkan uang ke dompet itu dan progresnya bertambah otomatis, tanpa langkah lain.';

  @override
  String get createGoal => 'Buat target';

  @override
  String get goalReached => 'Target tercapai 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'kurang $amount lagi';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'terlambat $days hari',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'perlu $amount/bulan';
  }

  @override
  String get goalStatusCompleted => 'Selesai';

  @override
  String get goalStatusOverdue => 'Terlambat';

  @override
  String get goalStatusInProgress => 'Berjalan';

  @override
  String get editWallet => 'Edit dompet';

  @override
  String addWalletTypeTitle(String type) {
    return 'Tambah $type';
  }

  @override
  String get walletName => 'Nama dompet';

  @override
  String get walletNameHint => 'mis. Tunai';

  @override
  String get currentAmount => 'Jumlah saat ini';

  @override
  String get initialBalance => 'Saldo awal';

  @override
  String get chooseBank => 'Pilih bank';

  @override
  String get goalTarget => 'Target';

  @override
  String get endDate => 'Tanggal akhir';

  @override
  String get noDeadlineSet => 'Tenggat belum diatur';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Kecualikan dompet ini dari total saldo';

  @override
  String get save => 'Simpan';

  @override
  String get keypadDone => 'SELESAI';

  @override
  String get needAtLeastTwoWallets =>
      'Anda memerlukan minimal 2 dompet untuk mentransfer uang.\nBuat dompet lain terlebih dahulu.';

  @override
  String get fromWallet => 'Dari dompet';

  @override
  String get transferFromWalletTitle => 'Transfer dari dompet';

  @override
  String get toWallet => 'Ke dompet';

  @override
  String get transferToWalletTitle => 'Transfer ke dompet';

  @override
  String get transferAmount => 'Jumlah yang ditransfer';

  @override
  String get receivedAmount => 'Jumlah diterima';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Kedua dompet memakai mata uang berbeda ($from → $to), jadi Anda harus memasukkan jumlah yang benar-benar diterima.';
  }

  @override
  String get transferDate => 'Tanggal transfer';

  @override
  String get afterTransfer => 'Setelah transfer';

  @override
  String get balanceAdjustmentTitle => 'Sesuaikan saldo';

  @override
  String get currentBalanceLabel => 'Saldo saat ini';

  @override
  String get actualBalanceLabel => 'Saldo sebenarnya';

  @override
  String get chooseWalletToAdjustTitle => 'Pilih dompet yang akan disesuaikan';

  @override
  String get balanceAlreadyMatchesMessage =>
      'Saldo sudah cocok, tidak perlu disesuaikan.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'Saldo akan bertambah $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'Saldo akan berkurang $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo disesuaikan';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Gagal menyesuaikan saldo: $message';
  }

  @override
  String get duplicate => 'Duplikat';

  @override
  String get deleteTransactionAction => 'Hapus transaksi';

  @override
  String get deleteTransferConfirmMessage =>
      'Hapus transfer ini? Catatan di kedua dompet akan dihapus.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Hapus “$title”? Saldo dompet akan dihitung ulang.';
  }

  @override
  String get editTransaction => 'Edit transaksi';

  @override
  String get addTransaction => 'Tambah transaksi';

  @override
  String get chooseAccount => 'Pilih rekening';

  @override
  String get amount => 'Jumlah';

  @override
  String get category => 'Kategori';

  @override
  String get allWallets => 'Semua dompet';

  @override
  String get selectedWalletFallback => 'Dompet yang dipilih';

  @override
  String get searchTransactionsTooltip => 'Cari transaksi';

  @override
  String get searchByNameNoteCategoryHint =>
      'Cari berdasarkan nama, catatan, kategori';

  @override
  String get closeSearchTooltip => 'Tutup pencarian';

  @override
  String get optionsTooltip => 'Opsi';

  @override
  String get fromDate => 'Dari tanggal';

  @override
  String get toDate => 'Sampai tanggal';

  @override
  String get moneyIn => 'Uang masuk';

  @override
  String get moneyOut => 'Uang keluar';

  @override
  String get walletTransferRow => 'Transfer antardompet';

  @override
  String get transferMovedInsideTooltip =>
      'Uang yang dipindahkan antardompet Anda sendiri.\nBukan pemasukan atau pengeluaran, jadi tidak dihitung di dua baris di atas.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Uang yang ditransfer dari dompet Anda yang lain.\nBukan pemasukan atau pengeluaran, jadi tidak dihitung di dua baris di atas.';

  @override
  String get balanceAdjustmentRow => 'Penyesuaian saldo';

  @override
  String get balanceAdjustmentTooltip =>
      'Saldo dompet dikoreksi agar sesuai kenyataan.\nBukan pemasukan atau pengeluaran, jadi tidak dihitung di dua baris di atas.';

  @override
  String get viewByGroupMenuItem => 'Lihat per kelompok';

  @override
  String get bulkDeleteMenuItem => 'Hapus beberapa transaksi';

  @override
  String get adjustBalanceMenuItem => 'Sesuaikan saldo';

  @override
  String get syncWalletMenuItem => 'Sinkronkan dompet';

  @override
  String get syncWalletSuccessLog => 'Tersinkron';

  @override
  String syncWalletFailedLog(String message) {
    return 'Sinkronisasi gagal: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count dipilih';
  }

  @override
  String get cancelSelectionTooltip => 'Batalkan pilihan';

  @override
  String get deleteSelectedAction => 'Hapus';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return 'Hapus $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Saldo dompet akan dihitung ulang. Transfer yang dipilih juga akan menghapus pasangannya di dompet lain.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Gagal menghapus $failed/$total transaksi: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$_temp0 dihapus';
  }

  @override
  String get selectModeEnterTooltip => 'Pilih beberapa';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Tidak ada transaksi termuat yang cocok dengan “$keyword”';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '$count transaksi termuat cocok dengan “$keyword”';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Hanya menghitung transaksi dalam $currency. Dompet dalam $walletNames tidak ditambahkan di sini.';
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
      other: '$count dompet tersembunyi',
    );
    return 'Saldo (termasuk $_temp0)';
  }

  @override
  String get couldNotLoadTransactions => 'Gagal memuat transaksi';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Tidak ada transaksi di “$period”';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Tidak ada transaksi yang cocok dengan “$keyword”';
  }

  @override
  String transferToWalletName(String name) {
    return 'Ke $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'Dari $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Semua $count transaksi ditampilkan';
  }

  @override
  String get noWalletsShort => 'Belum ada dompet';

  @override
  String get allWalletsSubtitle =>
      'Gabungkan transaksi dari semua dompet Anda sendiri';

  @override
  String get budgetTitle => 'Anggaran';

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get nextMonth => 'Bulan berikutnya';

  @override
  String monthSlashYear(int month, int year) {
    return 'Bulan $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Gagal memuat anggaran';

  @override
  String get noBudgetsYet => 'Belum ada anggaran';

  @override
  String get createBudgetToTrackSpending =>
      'Buat anggaran untuk memantau pengeluaran Anda';

  @override
  String get createBudget => 'Buat Anggaran';

  @override
  String get spentLabel => 'Terpakai';

  @override
  String get overLimit => 'Lebih';

  @override
  String get remaining => 'Sisa';

  @override
  String get deleteBudgetTitle => 'Hapus anggaran';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Hapus batas “$name”?';
  }

  @override
  String get overallTotal => 'Total keseluruhan';

  @override
  String get editBudget => 'Edit anggaran';

  @override
  String get addBudget => 'Tambah anggaran';

  @override
  String get lockedFieldsNote =>
      'Kategori dan periode tidak dapat diubah setelah dibuat. Untuk mengubahnya, hapus anggaran ini dan buat yang baru.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Anggaran keseluruhan sudah mencakup periode $range. Edit anggaran itu, tidak perlu membuat yang baru.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Anggaran untuk kategori $category sudah tumpang tindih dengan periode $range.';
  }

  @override
  String get budgetCalculationTitle => 'Cara anggaran dihitung';

  @override
  String get budgetCalculationExplanation =>
      'Jumlah terpakai hanya menghitung transaksi pengeluaran dalam periode tersebut dan di dompet dengan mata uang yang sama. Transaksi yang dicatat lebih awal untuk periode berikutnya belum dihitung. Setiap kategori hanya boleh memiliki satu anggaran per periode, dan periode tidak boleh tumpang tindih.';

  @override
  String get periodTypeLabel => 'Jenis periode';

  @override
  String get choosePeriodType => 'Pilih jenis periode';

  @override
  String get periodTypeDay => 'Hari';

  @override
  String get periodTypeWeek => 'Minggu';

  @override
  String get periodTypeMonth => 'Bulan';

  @override
  String get periodTypeQuarter => 'Triwulan';

  @override
  String get periodTypeYear => 'Tahun';

  @override
  String get periodTypeAll => 'Semua';

  @override
  String get periodTypeCustom => 'Kustom';

  @override
  String get timeRangeSheetTitle => 'Rentang waktu';

  @override
  String get periodAppliedLabel => 'Periode berlaku';

  @override
  String get customStartDateLabel => 'Dari';

  @override
  String get customEndDateLabel => 'Sampai';

  @override
  String get repeatBudgetLabel => 'Ulangi';

  @override
  String get repeatBudgetHelpText =>
      'Saat periode ini berakhir, periode berikutnya dibuat otomatis dengan durasi dan batas yang sama.';

  @override
  String get editRecurringTransactionTitle => 'Edit transaksi berulang';

  @override
  String get recurringTransactionTitle => 'Transaksi berulang';

  @override
  String get descriptionLabel => 'Deskripsi';

  @override
  String get walletLabel => 'Dompet';

  @override
  String get loadingEllipsis => 'Memuat...';

  @override
  String get repeatLabel => 'Ulangi';

  @override
  String get startFrom => 'Mulai pada';

  @override
  String get endLabel => 'Berakhir';

  @override
  String get noLimit => 'Tanpa batas';

  @override
  String get dayOfMonthLabel => 'Tanggal dalam bulan';

  @override
  String followStartDate(int day) {
    return 'Sama dengan tanggal mulai ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Tanggal $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' pada tanggal $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, otomatis mencatat $amount ($category) ke dompet $wallet.';
  }

  @override
  String get couldNotLoadList => 'Gagal memuat daftar';

  @override
  String get addRule => 'Tambah aturan';

  @override
  String get noRecurringTransactionsYet => 'Belum ada transaksi berulang';

  @override
  String get recurringTransactionExplanation =>
      'Buat aturan untuk hal rutin seperti sewa, gaji, atau langganan. Aplikasi akan mencatat transaksinya otomatis saat waktunya tiba.';

  @override
  String nextOccurrence(String date) {
    return 'Berikutnya: $date';
  }

  @override
  String get paused => 'Dijeda';

  @override
  String get holdToDelete => 'Tahan untuk menghapus';

  @override
  String get deleteRuleTitle => 'Hapus aturan';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Hapus “$description”? Transaksi yang sudah dibuat tetap disimpan.';
  }

  @override
  String get editReminder => 'Edit pengingat';

  @override
  String get newReminder => 'Pengingat baru';

  @override
  String get whatToRemind => 'Yang perlu diingatkan';

  @override
  String get whatToRemindHint => 'Mis. Bayar sewa';

  @override
  String get reminderTypeLabel => 'Jenis pengingat';

  @override
  String get typeBill => 'Tagihan';

  @override
  String get typeCustom => 'Kustom';

  @override
  String get reminderDateLabel => 'Tanggal pengingat';

  @override
  String get reminderTimeLabel => 'Jam pengingat';

  @override
  String get relatedBudgetLabel => 'Anggaran terkait';

  @override
  String get relatedGoalLabel => 'Target terkait';

  @override
  String get notAttached => 'Tidak dikaitkan';

  @override
  String get reminderHintText =>
      'Ponsel Anda akan menampilkan notifikasi pada waktunya, bahkan saat Anda offline.';

  @override
  String get noBudgetsToAttach => 'Belum ada anggaran untuk dikaitkan.';

  @override
  String get noGoalsToAttach => 'Belum ada target untuk dikaitkan.';

  @override
  String get reminderHintWeb =>
      'Versi web tidak dapat mengirim notifikasi, jadi periksa Pengingat untuk melihat yang jatuh tempo. Gunakan aplikasi ponsel agar diberi tahu tepat waktu.';

  @override
  String get remindersTitle => 'Pengingat';

  @override
  String get couldNotLoadReminders => 'Gagal memuat pengingat';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Perlu dilakukan';

  @override
  String get doneSection => 'Selesai';

  @override
  String get addReminder => 'Tambah pengingat';

  @override
  String get noRemindersYet => 'Belum ada pengingat';

  @override
  String get reminderListExplanation =>
      'Catat hal yang ada tenggatnya, seperti sewa, utang, atau meninjau anggaran, agar tidak ada yang terlewat.';

  @override
  String get unmark => 'Batalkan tanda';

  @override
  String get markDone => 'Tandai selesai';

  @override
  String get holdToDeleteMultiline => 'Tahan untuk\nmenghapus';

  @override
  String dueNow(String time) {
    return 'Sudah waktunya — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Terlambat $days hari',
    );
    return '$_temp0 — $time';
  }

  @override
  String todayAt(String time) {
    return 'Hari ini $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Besok $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'Hapus pengingat';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Hapus “$title”?';
  }

  @override
  String get upgradePlanPageTitle => 'Tingkatkan paket';

  @override
  String get upgradeAccountHeading => 'Tingkatkan akun';

  @override
  String get inUse => 'Sedang digunakan';

  @override
  String expiresOn(String date) {
    return 'Berakhir $date';
  }

  @override
  String get logoutDeviceTooltip => 'Keluarkan perangkat ini';

  @override
  String get logoutDeviceTitle => 'Keluarkan perangkat ini?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName akan dikeluarkan dan harus masuk lagi.\n\nData Anda tidak terpengaruh: dompet, transaksi, dan anggaran tetap ada di server.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Menggunakan $used/$max perangkat';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Batas sudah tercapai. Keluarkan satu perangkat sebelum menambahkan yang baru.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max dompet',
    );
    return 'Paket gratis mengizinkan hingga $_temp0. Anda memerlukan Premium untuk membuat lebih banyak.';
  }

  @override
  String get freePlanCategoryLimit =>
      'Paket gratis tidak dapat membuat kategori pengeluaran. Anda tetap bisa memakai kategori bawaan.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'Paket gratis tidak dapat membuat kategori pengeluaran. Pilih kategori bawaan untuk: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'Jumlah maksimum perangkat bergantung pada paket langganan Anda.';

  @override
  String get deviceCalculationTitle => 'Cara perangkat dihitung';

  @override
  String get deviceCalculationExplanation =>
      'Setiap perangkat dihitung sekali, meski Anda masuk berkali-kali. Keluar akan langsung mengosongkan slotnya. Menginstal ulang aplikasi dihitung sebagai perangkat baru.';

  @override
  String get noDevicesRecordedYet => 'Belum ada perangkat yang tercatat';

  @override
  String get pullToReloadHint =>
      'Tarik ke bawah untuk memuat ulang. Jika masih kosong, coba masuk lagi.';

  @override
  String get currentDeviceBadge => 'Perangkat ini';

  @override
  String lastActive(String label) {
    return 'Aktif: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: 'Batas $maxDevices perangkat',
    );
    return '$_temp0 tercapai';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Pilih perangkat yang akan dikeluarkan, lalu perangkat ini akan masuk.';

  @override
  String get phoneNumberLabel => 'Nomor telepon';

  @override
  String get phoneNumberHint => 'Mis. 0912345678';

  @override
  String get dateOfBirthLabel => 'Tanggal lahir';

  @override
  String get notSetYet => 'Belum diatur';

  @override
  String get addressLabel => 'Alamat';

  @override
  String get addressHint => 'Mis. Jl. ABC No. 1, Distrik 1, Kota Ho Chi Minh';

  @override
  String get convertCurrencyTooltip => 'Konversi dari mata uang lain';

  @override
  String get convertCurrencyTitle => 'Konversi kurs';

  @override
  String get convertFromLabel => 'Dari';

  @override
  String get convertAmountHint => 'Masukkan jumlah';

  @override
  String get applyAction => 'Terapkan';

  @override
  String get checkRateAction => 'Cek kurs';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Dikonversi dari $amount dengan kurs referensi.';
  }

  @override
  String get convertHelperNote =>
      'Hanya saran saat memasukkan jumlah. Tidak diterapkan otomatis ke saldo atau total.';

  @override
  String get insightWeekTitle => 'Minggu ini vs minggu lalu';

  @override
  String get insightMonthTitle => 'Bulan ini vs bulan lalu';

  @override
  String get thisWeekLabel => 'Minggu ini';

  @override
  String get lastWeekLabel => 'Minggu lalu';

  @override
  String get thisMonthLabel => 'Bulan ini';

  @override
  String get noPreviousPeriodToCompare =>
      'Belum ada data untuk periode sebelumnya';

  @override
  String get insightHelpText =>
      'Membandingkan uang masuk dan keluar antara dua periode berurutan. Hanya sebagai referensi, tidak memengaruhi saldo atau total yang tersimpan.';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get displaySection => 'Tampilan';

  @override
  String get systemSection => 'Sistem';

  @override
  String get databaseSection => 'Basis data';

  @override
  String get firstDayOfWeekLabel => 'Hari pertama dalam seminggu';

  @override
  String get weekdayMonday => 'Senin';

  @override
  String get weekdaySunday => 'Minggu';

  @override
  String get moneyDisplayStyleLabel => 'Gaya tampilan jumlah';

  @override
  String get moneyAbbreviateLabel => 'Singkat jumlah besar';

  @override
  String get moneyShowCurrencyUnitLabel => 'Tampilkan satuan mata uang';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Selalu tampilkan desimal';

  @override
  String get moneyDecimalSeparatorSection => 'Pemisah desimal';

  @override
  String get moneyNegativeStyleSection => 'Gaya angka positif/negatif';

  @override
  String get moneyNegativeStyleDefault => 'Warna default';

  @override
  String get moneyNegativeStyleSign => 'Gunakan tanda +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Gunakan tanda kurung ( )';

  @override
  String get dateFormatLabel => 'Format tanggal';

  @override
  String get overviewDisplayModeLabel => 'Mode tampilan ringkasan';

  @override
  String get chooseOverviewDisplayMode => 'Pilih mode tampilan';

  @override
  String get overviewModeMoneyInOut => 'Uang masuk/Uang keluar';

  @override
  String get overviewModeBalance => 'Saldo awal/akhir';

  @override
  String get openingBalanceLabel => 'Saldo awal';

  @override
  String get closingBalanceLabel => 'Saldo akhir';

  @override
  String get todayAllowance => 'Sisa untuk hari ini';

  @override
  String get todayAllowanceOver => 'Melebihi anggaran bulan ini';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
    );
    return 'Berdasarkan anggaran bulanan, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Batas bulanan';

  @override
  String periodLimitTitle(String period) {
    return 'Batas $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
    );
    return '$_temp0, $amount per hari';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Bulanan';

  @override
  String get budgetGroupOther => 'Periode lain';

  @override
  String budgetOverBy(String amount) {
    return 'Lebih $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Sisa $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Batas $amount';
  }

  @override
  String get budgetProjected => 'Perkiraan';

  @override
  String get noBudgetsForFilter =>
      'Tidak ada anggaran dengan jenis periode ini';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Anggaran $name tersisa $left, menjadi $after setelah ini';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Anggaran $name tersisa $left, setelah ini lebih $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'Anggaran $name sudah lebih $over';
  }

  @override
  String get filterAll => 'Semua';

  @override
  String get filterExpense => 'Pengeluaran';

  @override
  String get filterIncome => 'Pemasukan';

  @override
  String get filterDebt => 'Utang';

  @override
  String get filterTransfer => 'Transfer';

  @override
  String get noTransactionsOfType =>
      'Tidak ada transaksi jenis ini pada periode ini';

  @override
  String get moneyDifference => 'Selisih';

  @override
  String get otherCategory => 'Lainnya';

  @override
  String get accountGroupMoney => 'Uang saya';

  @override
  String get accountGroupSecurity => 'Keamanan dan pengaturan';

  @override
  String get freePlanShort => 'Gratis';

  @override
  String get yesterdayShort => 'Kemarin';

  @override
  String get todayShort => 'Hari ini';

  @override
  String get themeDark => 'Gelap';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get forgotPassword => 'Lupa kata sandi?';

  @override
  String get forgotPasswordTitle => 'Lupa kata sandi';

  @override
  String get forgotPasswordIntro =>
      'Masukkan email yang Anda pakai saat mendaftar. Kami akan mengirim tautan untuk membuat kata sandi baru.';

  @override
  String get sendResetLink => 'Kirim tautan';

  @override
  String get backToLogin => 'Kembali ke halaman masuk';

  @override
  String get resendResetLink => 'Belum menerimanya? Kirim lagi';

  @override
  String get resetLinkSentTitle => 'Periksa kotak masuk Anda';

  @override
  String resetLinkSentMessage(String email) {
    return 'Jika $email terdaftar, tautan pengaturan ulang akan tiba dalam beberapa menit. Periksa juga folder spam Anda.';
  }

  @override
  String get deleteAccount => 'Hapus akun';

  @override
  String get deleteForever => 'Hapus selamanya';

  @override
  String get deleteAccountWarningTitle => 'Tindakan ini tidak dapat dibatalkan';

  @override
  String get deleteAccountWarning =>
      'Semua dompet, transaksi, anggaran, target, pengingat, dan paket Anda saat ini akan dihapus dari server dan perangkat ini. Ekspor CSV dulu jika Anda ingin menyimpan salinannya.';

  @override
  String get deleteAccountPasswordHint =>
      'Masukkan kata sandi untuk konfirmasi';

  @override
  String get deleteAccountGoogleHint =>
      'Mendaftar dengan Google dan tidak punya kata sandi?';

  @override
  String get confirmWithGoogle => 'Konfirmasi dengan Google';

  @override
  String get deleteAccountConfirmTitle => 'Hapus akun ini?';

  @override
  String get deleteAccountConfirmMessage =>
      'Semua data langsung dihapus dan tidak dapat dipulihkan.';

  @override
  String get newCategory => 'Kategori baru';

  @override
  String get parentCategoryLabel => 'Kategori induk';

  @override
  String get noParentCategory => 'Tidak ada';

  @override
  String get futureTransactionHint =>
      'Terjadwal: saldo baru berubah pada tanggal ini.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Termasuk pengeluaran di subkategori: $names';
  }

  @override
  String get addCategory => 'Tambah kategori';

  @override
  String get editCategory => 'Edit kategori';

  @override
  String get categoryNameHint => 'Nama kategori';

  @override
  String get categoryGroupLabel => 'Kelompok';

  @override
  String get chooseCategoryGroup => 'Pilih kelompok';

  @override
  String get chooseIcon => 'Pilih ikon';

  @override
  String get iconGroupFamily => 'Keluarga';

  @override
  String get iconGroupMoney => 'Uang';

  @override
  String get iconLabel => 'Ikon';

  @override
  String get myCategoriesSection => 'Milik Anda';

  @override
  String get systemCategoriesSection => 'Bawaan';

  @override
  String get noCustomCategories =>
      'Anda belum membuat kategori. Ketuk untuk menambahkan.';

  @override
  String get categoryHidden => 'Tersembunyi';

  @override
  String get hideCategory => 'Sembunyikan';

  @override
  String get showCategory => 'Tampilkan lagi';

  @override
  String deleteCategoryTitle(String name) {
    return 'Hapus kategori $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Transaksi dan anggaran Anda tidak terpengaruh. Kategori yang sedang dipakai hanya bisa disembunyikan, tidak bisa dihapus.';

  @override
  String get accountGroupInfo => 'Informasi';

  @override
  String get contactUs => 'Hubungi kami';

  @override
  String get registerAgreement =>
      'Dengan membuat akun, Anda menyetujui [Ketentuan penggunaan] dan [Kebijakan privasi].';

  @override
  String get termsOfUse => 'Ketentuan penggunaan';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get openSourceLicenses => 'Lisensi sumber terbuka';

  @override
  String get aboutDescription =>
      'Pantau pengeluaran, dompet, anggaran, dan target tabungan Anda.';

  @override
  String get faqCurrencyQ =>
      'Mengapa dompet USD saya tidak ditambahkan ke total?';

  @override
  String get faqCurrencyA =>
      'Setiap mata uang dihitung terpisah dan tidak pernah dikonversi. Kurs berubah setiap hari, jadi total gabungan bukan saldo yang sebenarnya.';

  @override
  String get faqFutureQ =>
      'Apakah transaksi mendatang dihitung dalam anggaran saya?';

  @override
  String get faqFutureA =>
      'Belum. Transaksi yang Anda catat lebih awal baru dihitung sebagai pengeluaran saat tanggalnya tiba.';

  @override
  String get faqAllowanceQ => 'Bagaimana “sisa untuk hari ini” dihitung?';

  @override
  String get faqAllowanceA =>
      'Sisa anggaran bulanan Anda dibagi jumlah hari yang tersisa, termasuk hari ini. Kartu ini disembunyikan jika Anda tidak punya anggaran bulanan.';

  @override
  String get faqOfflineQ => 'Bisakah saya memakai aplikasi saat offline?';

  @override
  String get faqOfflineA =>
      'Bisa untuk dompet, transaksi, dan anggaran: semuanya dikirim saat Anda online kembali. Kategori, pengingat, dan transaksi berulang memerlukan koneksi.';

  @override
  String get faqCategoryQ => 'Mengapa saya tidak bisa menghapus kategori?';

  @override
  String get faqCategoryA =>
      'Kategori yang dipakai oleh transaksi, anggaran, atau transaksi berulang hanya bisa disembunyikan. Kategori itu tidak muncul lagi saat memilih, tetapi riwayat Anda tetap utuh.';

  @override
  String get faqDeviceQ => 'Apakah data saya hilang jika ganti ponsel?';

  @override
  String get faqDeviceA =>
      'Tidak. Masuk dengan akun yang sama dan data akan diunduh otomatis. Buka dulu aplikasi secara online di ponsel lama agar semua yang dicatat saat offline terkirim.';

  @override
  String get comingSoon => 'Segera hadir';

  @override
  String get plansComingSoonMessage =>
      'Paket ini masih disiapkan dan belum bisa dibeli. Semua fitur di versi gratis tetap berfungsi seperti biasa.';

  @override
  String get transactionTypeLabel => 'Jenis transaksi';

  @override
  String get categoryTypeLabel => 'Jenis kategori';

  @override
  String get clearFilter => 'Hapus filter';

  @override
  String get shareWallet => 'Bagikan dompet';

  @override
  String get inviteByEmail => 'Undang lewat email';

  @override
  String get shareWalletExplanation =>
      'Orang yang Anda undang harus menerima undangan sebelum melihat dompet. Mereka dapat melihat semua transaksinya dan nama kategori yang Anda buat. Hanya Anda yang dapat mengedit atau menghapus dompet dan mengundang orang lain.';

  @override
  String get shareWaiting => 'Menunggu diterima';

  @override
  String get permissionView => 'Hanya lihat';

  @override
  String get permissionWrite => 'Dapat menambah transaksi';

  @override
  String get permissionViewDescription =>
      'Dapat melihat saldo dan transaksi, tetapi tidak dapat mengubah apa pun.';

  @override
  String get permissionWriteDescription =>
      'Dapat menambah transaksi, serta mengedit atau menghapus yang mereka tambahkan.';

  @override
  String get removeMember => 'Keluarkan dari dompet';

  @override
  String get cancelInvitation => 'Batalkan undangan';

  @override
  String get shareEmptyTitle => 'Dompet ini belum dibagikan';

  @override
  String get shareEmptyHint =>
      'Undang seseorang lewat email untuk mengelola dompet ini bersama.';

  @override
  String get inviteEmailHint => 'Email orang yang diundang';

  @override
  String get inviteExplanation =>
      'Mereka akan menerima email dan melihat undangan di aplikasi saat masuk dengan email yang sama persis. Jika belum punya akun, mereka akan melihatnya setelah mendaftar dengan email ini.';

  @override
  String get sendInvitation => 'Kirim undangan';

  @override
  String get walletInvitations => 'Undangan dompet';

  @override
  String get noInvitationsTitle => 'Tidak ada undangan';

  @override
  String get noInvitationsHint =>
      'Saat seseorang mengundang Anda berbagi dompet, undangannya akan muncul di sini.';

  @override
  String get declineInvitation => 'Tolak';

  @override
  String get acceptInvitation => 'Terima';

  @override
  String get sharedWithMe => 'Dibagikan kepada Anda';

  @override
  String get walletOwnerLabel => 'Pemilik';

  @override
  String get yourPermissionLabel => 'Izin Anda';

  @override
  String get leaveWallet => 'Keluar dari dompet ini';

  @override
  String get readOnlyTransactionNote =>
      'Anda hanya dapat melihat transaksi ini.';

  @override
  String changePermissionTo(String permission) {
    return 'Ubah ke $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name tidak akan bisa melihat dompet ini lagi. Transaksi yang ditambahkannya tetap disimpan.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'Undangan yang dikirim ke $email tidak akan berlaku lagi.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Diundang oleh $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return '$count tertunda';
  }

  @override
  String get walletEventsShared =>
      'Orang yang berbagi dompet juga melihat acara yang terkait dengan dompet itu.';

  @override
  String walletOfOwner(String name) {
    return 'Milik $name';
  }

  @override
  String recordedBy(String name) {
    return 'oleh $name';
  }

  @override
  String get recordedByMe => 'Ditambahkan oleh Anda';

  @override
  String get recorder => 'Ditambahkan oleh';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Anda tidak akan melihat $wallet lagi. Transaksi yang Anda tambahkan tetap ada di dompet $owner.';
  }

  @override
  String get verifyEmail => 'Verifikasi email';

  @override
  String get emailNotVerified => 'Belum diverifikasi';

  @override
  String get wrongEmailGoBack => 'Email salah? Kembali dan perbaiki';

  @override
  String get verifyEmailReason =>
      'Undangan dompet dikirim lewat email, jadi aplikasi perlu memastikan alamat ini milik Anda.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifikasi email untuk melihat undangan';

  @override
  String verificationCodeSent(String email) {
    return 'Kami mengirim kode 6 digit ke $email. Kode berlaku selama 15 menit. Periksa juga folder spam Anda.';
  }

  @override
  String get resendCode => 'Kirim ulang kode';

  @override
  String resendCodeIn(int seconds) {
    return 'Kirim ulang kode dalam $seconds dtk';
  }

  @override
  String get confirmCode => 'Verifikasi';

  @override
  String get appLock => 'Kunci aplikasi';

  @override
  String get appLockWithPin => 'Kunci dengan PIN';

  @override
  String get appLockOn => 'Aktif';

  @override
  String get appLockOff => 'Nonaktif';

  @override
  String get appLockExplain =>
      'Aplikasi terkunci saat dibuka kembali, atau setelah Anda meninggalkannya selama 30 detik atau lebih. Keluar dari akun akan mematikan kunci.';

  @override
  String get unlockWithBiometrics => 'Buka dengan sidik jari atau wajah';

  @override
  String get biometricReason =>
      'Konfirmasi bahwa ini Anda untuk membuka aplikasi';

  @override
  String get changePin => 'Ubah PIN';

  @override
  String get createPin => 'Buat PIN';

  @override
  String get createPinHint => 'Pilih angka yang hanya Anda ketahui';

  @override
  String get repeatPin => 'Ulangi PIN';

  @override
  String get repeatPinHint => 'Masukkan lagi angka yang sama';

  @override
  String get useFourDigitPin => 'Gunakan PIN 4 digit';

  @override
  String get useSixDigitPin => 'Gunakan PIN 6 digit';

  @override
  String get enterPin => 'Masukkan PIN';

  @override
  String get enterCurrentPin => 'Masukkan PIN saat ini';

  @override
  String get wrongPin => 'PIN salah';

  @override
  String get pinMismatch => 'PIN tidak cocok. Silakan mulai lagi.';

  @override
  String get pinTooEasy => 'PIN ini terlalu mudah ditebak. Pilih yang lain.';

  @override
  String get pinErase => 'Hapus satu digit';

  @override
  String get forgotPin => 'Lupa PIN';

  @override
  String get forgotPinExplain =>
      'Anda akan keluar dari akun. Masuk lagi untuk kembali dan membuat PIN baru. Data di perangkat ini tetap disimpan.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds detik',
    );
    return 'Terlalu banyak percobaan salah. Coba lagi dalam $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count dari $total digit dimasukkan';
  }

  @override
  String get debtBook => 'Buku utang';

  @override
  String get addDebt => 'Tambah utang';

  @override
  String get debtOwedToMe => 'Piutang saya';

  @override
  String get debtIOwe => 'Utang saya';

  @override
  String get debtSettled => 'Lunas';

  @override
  String get debtTheyOweMe => 'Masih berutang kepada saya';

  @override
  String get debtIOweThem => 'Saya masih berutang';

  @override
  String get debtCollect => 'Catat penagihan';

  @override
  String get debtRepay => 'Catat pembayaran';

  @override
  String get debtSetReminder => 'Atur pengingat';

  @override
  String get debtPerson => 'Peminjam/pemberi pinjaman';

  @override
  String get debtPersonHint => 'Masukkan nama';

  @override
  String debtSamePerson(String name) {
    return 'Pakai nama yang sudah ada di buku utang: $name';
  }

  @override
  String get debtRename => 'Ganti nama atau gabungkan';

  @override
  String debtMergeWith(String target) {
    return 'Gabungkan dengan $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Ganti nama $source menjadi $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Semua pinjaman dan pembayaran atas nama $source akan memakai nama baru.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Semua pinjaman dan pembayaran atas nama $source akan dipindahkan ke $target. Gabungkan hanya jika orangnya sama, karena tidak bisa dibatalkan.';
  }

  @override
  String get debtDueDate => 'Tanggal jatuh tempo';

  @override
  String get debtNoDueDate => 'Tanpa jatuh tempo';

  @override
  String get debtClearDueDate => 'Hapus jatuh tempo';

  @override
  String get debtDueToday => 'Jatuh tempo hari ini';

  @override
  String get debtUnnamed => 'Tanpa nama';

  @override
  String get debtUnnamedHint => 'Tambahkan nama agar masuk ke buku utang';

  @override
  String get debtNotCountedYet => 'akan datang, belum dihitung';

  @override
  String get debtPersonEmpty => 'Tidak ada yang tersisa di sini.';

  @override
  String get debtBookEmpty =>
      'Belum ada utang. Catat uang yang dipinjamkan atau dipinjam beserta namanya, dan aplikasi akan memantau sisanya.';

  @override
  String get debtBookExplain =>
      'Saldo dihitung dari transaksi Utang yang memiliki nama. Saat sebagian dibayar, catat penagihan atau pembayaran dengan nama yang sama. Catat bunga sebagai pemasukan atau pengeluaran terpisah.';

  @override
  String debtDueOn(String date) {
    return 'Jatuh tempo $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'terlambat $days hari',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utang tanpa nama',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Tagih dari $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Bayar ke $name: $amount';
  }

  @override
  String get quickEntry => 'Catat cepat';

  @override
  String get quickEntryHint => 'mis. kopi 25rb';

  @override
  String get quickEntryExamples =>
      'Ketik satu baris berisi jumlah dan aplikasi akan memilih kategorinya:\n• makan siang 35rb kemarin\n• bensin 50rb hari senin\n• pinjamkan 200rb ke Budi';

  @override
  String get quickEntryNoAmount => 'Belum ada jumlah';

  @override
  String get quickEntryEditMore => 'Edit lainnya';

  @override
  String get quickEntryDate => 'Tanggal';

  @override
  String get importFile => 'Impor dari CSV/Excel';

  @override
  String get importIntro =>
      'Masukkan transaksi dari aplikasi lain atau spreadsheet.';

  @override
  String get importHelp =>
      'File .xlsx atau .csv dengan kolom tanggal dan kolom jumlah. Kolom kategori, dompet, dan catatan juga dipakai jika ada.\n\nAnda meninjau semuanya sebelum mengimpor, dan bisa langsung mengurungkannya setelah itu.';

  @override
  String get importChooseFile => 'Pilih file';

  @override
  String get importOtherFile => 'Pilih file lain';

  @override
  String get importNeedWallet => 'Buat minimal satu dompet sebelum mengimpor.';

  @override
  String get importColumns => 'Kolom dalam file';

  @override
  String get importColumnsMissing =>
      'Beri tahu aplikasi kolom mana yang berisi tanggal dan jumlah.';

  @override
  String get importColumnNone => 'Tidak ada';

  @override
  String get importFieldDate => 'Tanggal';

  @override
  String get importFieldAmount => 'Jumlah';

  @override
  String get importFieldMoneyIn => 'Uang masuk';

  @override
  String get importFieldMoneyOut => 'Uang keluar';

  @override
  String get importFieldType => 'Jenis (pemasukan/pengeluaran)';

  @override
  String get importFieldCategory => 'Kategori';

  @override
  String get importFieldWallet => 'Dompet';

  @override
  String get importFieldCurrency => 'Mata uang';

  @override
  String get importFieldNote => 'Catatan';

  @override
  String get importFieldPerson => 'Peminjam/pemberi pinjaman';

  @override
  String get importFieldDueDate => 'Tanggal jatuh tempo';

  @override
  String get importWallets => 'Impor ke dompet';

  @override
  String get importWalletUnnamed => 'Semua transaksi';

  @override
  String get importCategories => 'Kategori yang belum ada di aplikasi';

  @override
  String get importCategoryUnnamed => 'Tanpa kategori';

  @override
  String get importSimilarNames => 'Nama yang mirip';

  @override
  String get importSimilarNamesHelp =>
      'Aktifkan jika orangnya sama, agar buku utang tidak memisahkannya menjadi dua.';

  @override
  String importRecordAs(String name, String target) {
    return 'Catat $name sebagai $target';
  }

  @override
  String get importKeepBalance => 'Pertahankan saldo dompet';

  @override
  String get importKeepBalanceHelp =>
      'Aktifkan jika saldo dompet sudah benar: aplikasi menambahkan satu penyesuaian sebelum transaksi pertama. Nonaktifkan untuk dompet baru yang kosong.';

  @override
  String get importBalanceAfter => 'Saldo setelah impor';

  @override
  String get importSample => 'Pratinjau';

  @override
  String get importNothing => 'Tidak ada transaksi baru untuk diimpor.';

  @override
  String get importTransfersNote =>
      'Transfer disimpan sebagai penyesuaian saldo, bukan pemasukan atau pengeluaran.';

  @override
  String get importUndo => 'Urungkan';

  @override
  String get importUndone =>
      'Diurungkan. Kategori yang baru dibuat tetap disimpan.';

  @override
  String get importFinish => 'Selesai';

  @override
  String get importNoGroup =>
      'Kelompok kategori belum dimuat. Sambungkan ke internet dan coba lagi.';

  @override
  String importCategoryNew(String name) {
    return 'Buat “$name”';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris',
    );
    return '$_temp0 tidak dapat diimpor';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Baris $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return 'Melewati $_temp0 yang sudah ada di catatan Anda.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return 'Impor $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$_temp0 diimpor';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$_temp0, $from sampai $to';
  }

  @override
  String get events => 'Acara';

  @override
  String get eventAdd => 'Tambah acara';

  @override
  String get eventNew => 'Acara baru';

  @override
  String get eventEdit => 'Edit acara';

  @override
  String get eventEmpty => 'Belum ada acara';

  @override
  String get eventExplanation =>
      'Kelompokkan pemasukan dan pengeluaran satu kesempatan, seperti liburan atau pernikahan, untuk melihat total biayanya.';

  @override
  String get eventRunning => 'Berlangsung';

  @override
  String get eventFinished => 'Berakhir';

  @override
  String get eventLoadFailed => 'Gagal memuat acara';

  @override
  String get eventName => 'Nama acara';

  @override
  String get eventNameHint => 'Misalnya: Liburan ke Da Nang';

  @override
  String get eventStart => 'Tanggal mulai';

  @override
  String get eventEnd => 'Tanggal akhir';

  @override
  String get eventNoEnd => 'Belum diatur';

  @override
  String get eventWallet => 'Dompet';

  @override
  String get eventAllWallets => 'Semua dompet saya';

  @override
  String get eventEndBeforeStart =>
      'Tanggal akhir tidak boleh sebelum tanggal mulai.';

  @override
  String eventFromDate(String date) {
    return 'Dari $date';
  }

  @override
  String get eventSpent => 'Terpakai';

  @override
  String get eventReceived => 'Diterima';

  @override
  String get eventNothingYet => 'Tidak ada transaksi';

  @override
  String get eventNoTransactions =>
      'Belum ada transaksi. Pilih acara ini di detail lainnya saat menambah transaksi, atau aktifkan mode perjalanan agar dipilih otomatis.';

  @override
  String get eventNone => 'Tanpa acara';

  @override
  String get eventChoose => 'Pilih acara';

  @override
  String get eventDeleteTitle => 'Hapus acara';

  @override
  String eventDeleteMessage(String name) {
    return 'Hapus “$name”? Transaksinya tetap ada di catatan Anda.';
  }

  @override
  String get travelMode => 'Mode perjalanan';

  @override
  String get travelModeHelp =>
      'Transaksi baru otomatis masuk ke acara ini. Mode ini mati saat acara berakhir.';

  @override
  String get travelModeOn => 'Aktif';

  @override
  String get moreDetails => 'Detail lainnya';

  @override
  String get excludeFromReport => 'Kecualikan dari laporan';

  @override
  String get excludeFromReportHelp =>
      'Tetap mengubah saldo dompet, tetapi tidak dihitung dalam pemasukan, pengeluaran, anggaran, atau laporan.';

  @override
  String get excludedIncomeRow => 'Pemasukan di luar laporan';

  @override
  String get excludedExpenseRow => 'Pengeluaran di luar laporan';

  @override
  String get transferFee => 'Biaya transfer';

  @override
  String get transferFeeAdd => 'Tambah biaya';

  @override
  String get transferFeeHelp =>
      'Biaya dicatat sebagai pengeluaran terpisah di dompet asal.';

  @override
  String get transferFeeCategory => 'Kategori biaya';

  @override
  String get transferFeeNote => 'Biaya transfer';

  @override
  String suggestedCategory(String name) {
    return 'Saran: $name';
  }

  @override
  String get walletTypeCredit => 'Kartu kredit';

  @override
  String get walletTypeCreditSubtitle =>
      'Pantau limit, tagihan, dan tanggal jatuh tempo';

  @override
  String get creditLimit => 'Limit kredit';

  @override
  String get creditOwed => 'Jumlah terutang';

  @override
  String get creditOwedAtStart => 'Utang awal';

  @override
  String get creditOwedHelp =>
      'Masukkan saldo tagihan terakhir Anda. Setiap pengeluaran kartu menambah utang; mentransfer uang ke kartu akan melunasinya.';

  @override
  String get creditAvailable => 'Kredit tersedia';

  @override
  String get statementDay => 'Tanggal cetak tagihan';

  @override
  String get paymentDueDay => 'Tanggal jatuh tempo pembayaran';

  @override
  String dayOfEveryMonth(int day) {
    return 'Tanggal $day setiap bulan';
  }

  @override
  String get dayOfMonthNote =>
      'Pada bulan tanpa tanggal ini, hari terakhir bulan tersebut yang dipakai.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
      one: 'besok',
      zero: 'hari ini',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'jatuh tempo dalam $days hari',
      one: 'jatuh tempo besok',
      zero: 'jatuh tempo hari ini',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Anda berutang $amount';
  }

  @override
  String get nextDueDate => 'Jatuh tempo berikutnya';

  @override
  String get payCredit => 'Lunasi kartu';

  @override
  String get archived => 'Diarsipkan';

  @override
  String get archiveWallet => 'Arsipkan dompet';

  @override
  String get unarchiveWallet => 'Gunakan lagi dompet ini';

  @override
  String archiveWalletTitle(String name) {
    return 'Arsipkan dompet $name?';
  }

  @override
  String get archiveWalletMessage =>
      'Dompet tidak lagi muncul di daftar pilihan dan tidak dihitung dalam total saldo. Transaksi lamanya tetap ada di catatan dan laporan.\n\nTransaksi berulang untuk dompet ini dimatikan. Jika Anda memakai dompet ini lagi, Anda perlu mengaktifkannya kembali sendiri.';

  @override
  String get archivedWalletNote =>
      'Dompet ini diarsipkan, jadi Anda tidak bisa menambah transaksi ke dalamnya.';

  @override
  String get walletEditHint =>
      'Seret pegangan di kiri untuk mengurutkan. Matikan sakelar untuk mengecualikan dompet dari total.';

  @override
  String get walletCategories => 'Kategori dompet';

  @override
  String get walletCategoriesAll => 'Memakai semua kategori';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategori',
    );
    return '$_temp0 dimatikan';
  }

  @override
  String get walletCategoriesHelp =>
      'Kategori yang dimatikan tidak muncul lagi saat Anda menambah transaksi ke dompet ini. Transaksi lama dan laporan tidak berubah.';

  @override
  String get turnAllOn => 'Aktifkan semua';

  @override
  String get turnAllOff => 'Matikan semua';

  @override
  String get categoryWallets => 'Dompet yang memakainya';

  @override
  String get categoryWalletsHelp =>
      'Matikan untuk suatu dompet dan kategori ini tidak muncul lagi saat Anda menambah transaksi di sana. Transaksi lama dan laporan tidak berubah.';

  @override
  String get mergeCategory => 'Gabungkan ke kategori lain';

  @override
  String get mergeAction => 'Gabungkan';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Gabungkan $source ke $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$_temp0 dipindahkan ke $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subkategori',
    );
    return '$_temp0 dipindahkan ke $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anggaran',
    );
    return '$_temp0 dipindahkan ke $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anggaran',
    );
    return '$_temp0 dihapus karena $target sudah punya anggaran untuk periode itu.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'Kategori $source dihapus. Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get noMergeTarget => 'Tidak ada kategori sejenis untuk digabungkan.';

  @override
  String get sortCategories => 'Urutkan';

  @override
  String get sortByName => 'Menurut nama';

  @override
  String get sortByFrequency => 'Paling sering dipakai';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transaksi',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo akhir hari';

  @override
  String get viewMode => 'Tampilkan sebagai';

  @override
  String get viewByTransaction => 'Per transaksi';

  @override
  String get viewByCategory => 'Per kategori';

  @override
  String get viewCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Kalender transaksi';

  @override
  String get calendarDayEmpty => 'Tidak ada transaksi pada hari ini.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Sel hari hanya menampilkan $currency. Ketuk suatu hari untuk melihat semua transaksi.';
  }

  @override
  String get advancedSearch => 'Pencarian lanjutan';

  @override
  String get searchResults => 'Hasil pencarian';

  @override
  String get searchResetFilters => 'Atur ulang';

  @override
  String get allCategoriesOption => 'Semua kategori';

  @override
  String get amountFrom => 'Jumlah dari';

  @override
  String get amountTo => 'Jumlah sampai';

  @override
  String get anyDate => 'Bebas';

  @override
  String get amountRangeInvalid =>
      'Jumlah minimum tidak boleh melebihi jumlah maksimum.';

  @override
  String get searchNothingFound =>
      'Tidak ada transaksi yang cocok. Coba kurangi syaratnya.';

  @override
  String get searchTotalsNote =>
      'Uang masuk dan keluar tidak termasuk transfer, penyesuaian saldo, dan transaksi di luar laporan.';

  @override
  String get duplicateTitle => 'Duplikat transaksi';

  @override
  String get duplicateNotCopied =>
      'Foto dan tanggal jatuh tempo tidak disalin.';

  @override
  String get duplicateEditFirst => 'Edit sebelum menyimpan';

  @override
  String get duplicateDone => 'Transaksi diduplikat';

  @override
  String duplicateDoneOn(String date) {
    return 'Transaksi baru bertanggal $date.';
  }

  @override
  String get viewAction => 'Lihat';

  @override
  String get previousDay => 'Hari sebelumnya';

  @override
  String get nextDay => 'Hari berikutnya';

  @override
  String get photos => 'Foto';

  @override
  String photosHelp(int max) {
    return 'Struk, faktur... hingga $max foto.';
  }

  @override
  String get addPhoto => 'Tambah foto';

  @override
  String get removePhoto => 'Hapus foto';

  @override
  String get takePhoto => 'Ambil foto';

  @override
  String get chooseFromLibrary => 'Pilih dari galeri';

  @override
  String get photoOpenFailed =>
      'Tidak dapat membuka kamera atau galeri. Periksa izin aplikasi di pengaturan perangkat Anda.';

  @override
  String photoUnsupported(int size) {
    return 'Foto ini tidak dapat digunakan. Pilih JPG, PNG, atau WebP di bawah $size MB.';
  }

  @override
  String get photoLoadFailed => 'Foto tidak dimuat';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'Cakupan anggaran';

  @override
  String get budgetScopeTotalHelp => 'Semua pengeluaran dalam periode';

  @override
  String get budgetScopeCategoriesHelp =>
      'Satu atau beberapa kategori dengan satu batas bersama';

  @override
  String get remainingCategories => 'Kategori lainnya';

  @override
  String get budgetScopeRemainingHelp =>
      'Pengeluaran di kategori tanpa anggaran sendiri untuk periode yang sama';

  @override
  String doneWithCount(int count) {
    return 'Selesai ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Termasuk dalam $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'Anggaran “$name” sudah ada untuk $range. Edit anggaran itu, atau pilih kategori atau periode lain.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names dan $count lainnya';
  }

  @override
  String get finishedBudgets => 'Anggaran selesai';

  @override
  String get noFinishedBudgets =>
      'Belum ada anggaran yang selesai. Anggaran muncul di sini setelah periodenya berakhir.';

  @override
  String get firstDayOfMonthLabel => 'Hari pertama dalam bulan';

  @override
  String get firstDayOfMonthHelp =>
      'Pilih tanggal gajian Anda agar “bulan ini” dihitung dari tanggal itu hingga sehari sebelumnya di bulan berikutnya. Berlaku untuk ringkasan, transaksi, laporan, dan anggaran baru di perangkat ini. Anggaran yang sudah ada tidak berubah periodenya.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rata-rata $count bulan sebelumnya',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Bulan sebelumnya';

  @override
  String get byMemberTitle => 'Per anggota';

  @override
  String get byMemberMe => 'Anda';

  @override
  String get bills => 'Tagihan';

  @override
  String get billAdd => 'Tambah tagihan';

  @override
  String get billEdit => 'Edit tagihan';

  @override
  String get billEmpty => 'Belum ada tagihan';

  @override
  String get billExplanation =>
      'Listrik, air, internet, uang sekolah... Anda diingatkan saat tagihan jatuh tempo, dan baru dicatat ketika Anda mengetuk Bayar.';

  @override
  String get billOverdue => 'Terlambat';

  @override
  String get billDueSoon => 'Jatuh tempo dalam 7 hari';

  @override
  String get billLater => 'Akan datang';

  @override
  String get billFinished => 'Selesai';

  @override
  String get billPay => 'Bayar';

  @override
  String get billSkip => 'Lewati periode ini';

  @override
  String billSkipTitle(String date) {
    return 'Lewati periode $date?';
  }

  @override
  String get billSkipMessage =>
      'Tagihan pindah ke periode berikutnya dan tidak ada pengeluaran yang dicatat.';

  @override
  String get billFinish => 'Akhiri tagihan';

  @override
  String get billResume => 'Lanjutkan tagihan';

  @override
  String get billDeleteTitle => 'Hapus tagihan?';

  @override
  String billDeleteMessage(String name) {
    return 'Hapus “$name”? Pembayaran yang sudah dicatat tetap ada di transaksi Anda.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Jatuh tempo $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'terlambat $days hari',
    );
    return '$_temp0';
  }

  @override
  String billLastPaid(String date) {
    return 'Periode terakhir yang selesai: $date';
  }

  @override
  String get billFirstDue => 'Jatuh tempo pertama';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tagihan',
    );
    return '$_temp0 harus dibayar';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, mengingatkan Anda membayar $amount ($category) dari $wallet. Jumlahnya bisa diubah setiap kali membayar.';
  }

  @override
  String billActionFailed(String message) {
    return 'Tidak berhasil: $message';
  }

  @override
  String get exportFile => 'Ekspor ke CSV/Excel';

  @override
  String get exportTitle => 'Ekspor transaksi';

  @override
  String get exportRange => 'Rentang waktu';

  @override
  String get exportAllTime => 'Sepanjang waktu';

  @override
  String get exportLastMonth => 'Bulan lalu';

  @override
  String get exportThisYear => 'Tahun ini';

  @override
  String get exportCustomRange => 'Kustom';

  @override
  String get exportType => 'Jenis transaksi';

  @override
  String get exportAllTypes => 'Semua';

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
      other: '$count transaksi',
    );
    return '$_temp0 akan diekspor.';
  }

  @override
  String get exportNothing =>
      'Tidak ada transaksi yang cocok dengan pilihan ini.';

  @override
  String get exportTypeNote =>
      'Transfer dan penyesuaian saldo hanya disertakan dengan “Semua”.';

  @override
  String get exportOfflineNote =>
      'Anda sedang offline, jadi file hanya berisi data yang sudah ada di perangkat ini.';

  @override
  String get exportAction => 'Ekspor';

  @override
  String exportFailed(String message) {
    return 'Gagal mengekspor: $message';
  }

  @override
  String get widgetAdd => 'Tambah transaksi';

  @override
  String get agree => 'Setuju';

  @override
  String get send => 'Kirim';

  @override
  String get skip => 'Lewati';

  @override
  String get viewPlans => 'Lihat paket';

  @override
  String get aiUnavailable =>
      'Fitur ini tidak tersedia. Periksa koneksi Anda dan coba lagi nanti.';

  @override
  String get aiNeedsPremium =>
      'Pemindaian struk dan asisten AI memerlukan paket Premium.';

  @override
  String get aiConsentTitle => 'Kirim data ke layanan AI';

  @override
  String get aiConsentBody =>
      'Untuk memakai fitur ini, aplikasi mengirim foto struk yang Anda pindai, pertanyaan Anda, dan angka terkait dari catatan Anda (jumlah, kategori, catatan, nama dompet, nama orang yang berutang atau memberi pinjaman) ke layanan AI Claude yang dijalankan oleh Anthropic di AS.\n\nServer aplikasi tidak menyimpan percakapan. Anthropic dapat menyimpan data hingga 30 hari.\n\nAnda bisa mematikannya kapan saja di Pengaturan.';

  @override
  String get aiConsentSetting => 'Kirim data ke AI';

  @override
  String get aiConsentOn => 'Diizinkan';

  @override
  String get aiConsentOff => 'Tidak diizinkan';

  @override
  String get aiConsentRevoke =>
      'Pemindaian struk dan asisten berhenti berfungsi sampai Anda menyetujuinya lagi.';

  @override
  String get turnOff => 'Matikan';

  @override
  String get scanReceipt => 'Pindai struk';

  @override
  String get readingReceipt => 'Membaca struk...';

  @override
  String get receiptNoAmount =>
      'Jumlah pada struk tidak terbaca. Silakan masukkan sendiri.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'Struk memakai $currency tetapi Anda tidak punya dompet $currency. Jumlah aslinya ada di catatan; masukkan jumlah hasil konversinya.';
  }

  @override
  String get assistant => 'Asisten AI';

  @override
  String get assistantIntro =>
      'Tanyakan pengeluaran Anda dengan bahasa sehari-hari. Asisten hanya membaca catatan Anda dan tidak pernah menambah atau mengubah apa pun.';

  @override
  String get assistantSampleTop => 'Apa pengeluaran terbesar saya bulan ini?';

  @override
  String get assistantSampleCompare =>
      'Di mana pengeluaran saya lebih besar dari bulan lalu?';

  @override
  String get assistantSampleBudget => 'Anggaran mana yang hampir habis?';

  @override
  String get assistantHint => 'Ketik pertanyaan';

  @override
  String get assistantThinking => 'Melihat catatan Anda...';

  @override
  String get assistantDisclaimer =>
      'AI bisa salah. Periksa kembali angka penting.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pertanyaan',
    );
    return '$_temp0 tersisa hari ini.';
  }

  @override
  String get bankInbox => 'Transaksi bank';

  @override
  String bankItemsWaiting(int count) {
    return '$count transaksi bank perlu ditinjau';
  }

  @override
  String get bankInboxEmpty =>
      'Tidak ada yang perlu ditinjau. Saat bank melaporkan uang masuk atau keluar, transaksinya muncul di sini untuk Anda konfirmasi.';

  @override
  String get bankRecord => 'Catat';

  @override
  String get bankMaybeRecorded =>
      'Catatan Anda sudah memiliki jumlah yang sama pada hari ini.';

  @override
  String get bankNeedsVndWallet =>
      'Anda memerlukan dompet VND yang belum terhubung.';

  @override
  String get bankReadTitle => 'Baca notifikasi bank';

  @override
  String get bankReadSubtitle => 'Diproses di perangkat ini';

  @override
  String get bankReadDisclosure =>
      'Aplikasi akan membaca notifikasi dari aplikasi perbankan dan dompet digital untuk menemukan uang masuk dan keluar, bahkan saat aplikasi ditutup.\n\nNotifikasi tetap di perangkat ini dan tidak pernah dikirim ke server. Aplikasi tidak menyimpan notifikasi berisi kode OTP dan mengabaikan aplikasi lain.\n\nDi layar berikutnya, aktifkan aplikasi ini di daftar Android.';

  @override
  String get bankReadOffTitle => 'Berhenti membaca notifikasi';

  @override
  String get bankReadOffBody =>
      'Item dari notifikasi yang belum Anda catat akan dihapus. Transaksi yang sudah dicatat tetap ada.';

  @override
  String get bankLinks => 'Tautan bank';

  @override
  String get bankLinksSubtitle => 'Terima transaksi melalui SePay';

  @override
  String get bankLinkIntro =>
      'SePay adalah layanan yang memantau perubahan saldo. Anda membuka akun dan menghubungkan bank di sana. Aplikasi ini tidak pernah meminta atau melihat kata sandi bank Anda.';

  @override
  String get bankLinkAdd => 'Hubungkan dompet';

  @override
  String get bankLinkPickWallet => 'Dompet untuk rekening bank';

  @override
  String get bankLinkWaiting => 'Belum ada transaksi yang diterima';

  @override
  String bankLinkLast(String date) {
    return 'Terakhir diterima: $date';
  }

  @override
  String get bankLinkNewKey => 'Kunci baru';

  @override
  String get bankLinkNewKeyConfirm =>
      'Kunci lama tidak berlaku lagi. Tempelkan kunci baru ke SePay untuk terus menerima transaksi.';

  @override
  String get bankLinkRemove => 'Putuskan tautan';

  @override
  String get bankLinkRemoveConfirm =>
      'Item yang belum Anda catat untuk dompet ini akan dihapus. Transaksi yang sudah dicatat tetap ada.';

  @override
  String get bankLinkStep1 =>
      'Buat akun di sepay.vn dan tambahkan rekening bank Anda.';

  @override
  String get bankLinkStep2 =>
      'Buka WebHooks, tambahkan webhook, dan pilih uang masuk serta uang keluar.';

  @override
  String get bankLinkStep3 =>
      'Tempelkan alamat di bawah sebagai URL yang dipanggil.';

  @override
  String get bankLinkStep4 =>
      'Pilih autentikasi API Key dan tempelkan kunci di bawah.';

  @override
  String get bankLinkUrl => 'Alamat webhook';

  @override
  String get bankLinkKey => 'Kunci';

  @override
  String get bankLinkKeyOnce =>
      'Kunci hanya ditampilkan sekali. Siapa pun yang memilikinya dapat mengirim item palsu ke daftar tinjauan Anda, jadi jaga kerahasiaannya.';

  @override
  String get bankNeedsWallet =>
      'Anda memerlukan dompet VND untuk mencatat ini.';

  @override
  String get errorUnexpected => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get errorTimeout =>
      'Server terlalu lama merespons. Periksa koneksi Anda dan coba lagi.';

  @override
  String get errorOffline =>
      'Tidak dapat terhubung ke server. Periksa koneksi Anda dan coba lagi.';

  @override
  String get errorCancelled => 'Permintaan dibatalkan.';

  @override
  String get errorInsecure => 'Koneksi ke server tidak aman.';

  @override
  String get errorDeviceLimit =>
      'Anda telah mencapai batas perangkat paket Anda.';

  @override
  String get errorBadRequest => 'Beberapa informasi tidak valid.';

  @override
  String get errorSessionExpired =>
      'Sesi Anda telah berakhir. Silakan masuk lagi.';

  @override
  String get errorForbidden => 'Anda tidak punya izin untuk melakukan ini.';

  @override
  String get errorNotFound => 'Tidak ada yang ditemukan.';

  @override
  String get errorConflict => 'Ini sudah ada.';

  @override
  String get errorServer =>
      'Server sedang bermasalah. Silakan coba lagi nanti.';

  @override
  String get typeDebt => 'Utang';

  @override
  String get typeTransferOut => 'Transfer keluar';

  @override
  String get typeTransferIn => 'Transfer masuk';

  @override
  String get transferInTitle => 'Transfer diterima';

  @override
  String transferTo(String wallet) {
    return 'Ke $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'Dari $wallet';
  }

  @override
  String get periodFuture => 'Akan datang';

  @override
  String get periodThisQuarter => 'Triwulan ini';

  @override
  String get periodLastQuarter => 'Triwulan lalu';

  @override
  String get periodLastYear => 'Tahun lalu';

  @override
  String get modeDay => 'Per hari';

  @override
  String get modeWeek => 'Per minggu';

  @override
  String get modeMonth => 'Per bulan';

  @override
  String get modeQuarter => 'Per triwulan';

  @override
  String get modeYear => 'Per tahun';

  @override
  String get modeCustom => 'Rentang kustom';

  @override
  String get periodAll => 'Sepanjang waktu';

  @override
  String get freqDaily => 'Harian';

  @override
  String get freqWeekly => 'Mingguan';

  @override
  String get freqBiweekly => 'Setiap dua minggu';

  @override
  String get freqMonthly => 'Bulanan';

  @override
  String get freqQuarterly => 'Triwulanan';

  @override
  String get freqYearly => 'Tahunan';

  @override
  String get reminderTypeGoal => 'Target';

  @override
  String get unknownDevice => 'Perangkat tanpa nama';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lalu',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulan lalu',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Rekening bank';

  @override
  String get walletTypeSavingsLabel => 'Tabungan';

  @override
  String get allWalletsScope => 'Semua dompet';

  @override
  String get transactionsLoadFailed => 'Gagal memuat transaksi';

  @override
  String get notificationChannel => 'Notifikasi';

  @override
  String get notificationsTitle => 'Notifikasi';

  @override
  String get noNotificationsYet => 'Belum ada notifikasi';

  @override
  String get notificationsExplanation =>
      'Pengingat, tagihan, anggaran, dan perubahan di dompet bersama akan muncul di sini.';

  @override
  String get couldNotLoadNotifications => 'Gagal memuat notifikasi';

  @override
  String get unreadLabel => 'Belum dibaca';

  @override
  String get csvType => 'Jenis';

  @override
  String get csvCurrency => 'Mata uang';

  @override
  String get importBadDate => 'Tanggal tidak terbaca';

  @override
  String get importBadAmount => 'Jumlah tidak terbaca';

  @override
  String get importZeroAmount => 'Jumlahnya 0';

  @override
  String get importAmountTooLarge => 'Jumlahnya terlalu besar';

  @override
  String get importEmptyFile => 'File kosong.';

  @override
  String get importFileTooLarge =>
      'File terlalu besar (maksimal 10 MB). Bagi menjadi beberapa file yang lebih kecil.';

  @override
  String get importNoData => 'File tidak berisi data.';

  @override
  String get importBadEncoding =>
      'Teks dalam file ini tidak terbaca. Simpan ulang sebagai .xlsx atau “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'File Excel lama (.xls) dan file yang dilindungi kata sandi tidak dapat dibaca. Buka di Excel dan simpan sebagai .xlsx atau .csv.';

  @override
  String get importBadExcel =>
      'File Excel ini tidak dapat dibaca. Buka di Excel dan simpan ulang.';

  @override
  String get importExcelTooLarge =>
      'File Excel terlalu besar. Bagi menjadi beberapa file yang lebih kecil.';

  @override
  String get importExcelNoData => 'File Excel tidak berisi data.';

  @override
  String importColumn(int number) {
    return 'Kolom $number';
  }

  @override
  String get uncategorized => 'Tanpa kategori';

  @override
  String get importBalanceNote => 'Koreksi saldo untuk file yang diimpor';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from tidak dapat diimpor ke dompet $to';
  }

  @override
  String get categoryInUse =>
      'Kategori ini sedang dipakai, jadi tidak dapat dihapus. Anda bisa menyembunyikannya.';

  @override
  String get categoryPendingSync =>
      'Beberapa transaksi di kategori ini belum diunggah. Periksa koneksi Anda dan coba lagi.';

  @override
  String get googleNotConfigured =>
      'Masuk dengan Google belum disiapkan di web.';

  @override
  String get googleNoToken =>
      'Google tidak mengonfirmasi identitas Anda. Silakan coba lagi.';

  @override
  String get reminderNotFound => 'Pengingat tidak ditemukan.';

  @override
  String get recurringNeedsWallet => 'Pilih dompet untuk transaksi berulang.';

  @override
  String get recurringNotFound => 'Transaksi berulang tidak ditemukan.';

  @override
  String get walletNotFound => 'Dompet ini tidak ada di perangkat ini.';

  @override
  String get budgetNotFound => 'Anggaran ini tidak ada di perangkat ini.';

  @override
  String get perkWallets => 'Dompet';

  @override
  String get perkDevices => 'Perangkat';

  @override
  String get perkCategories => 'Buat kategori pengeluaran sendiri';

  @override
  String get perkAi => 'Pemindaian struk dan asisten AI';

  @override
  String get upgradeToPremium => 'Tingkatkan ke Premium';

  @override
  String get premiumPlan => 'Paket Premium';

  @override
  String get purchaseFailed =>
      'Pembelian tidak dapat diselesaikan. Jika Anda belum ditagih, silakan coba lagi.';

  @override
  String get purchasePending =>
      'Google Play sedang menunggu pembayaran Anda. Paket akan aktif setelah pembayaran berhasil.';

  @override
  String get purchaseNotConfirmed =>
      'Tidak dapat terhubung ke server. Jika Anda sudah membayar, paket akan aktif saat Anda kembali online.';

  @override
  String get noPurchaseToRestore =>
      'Tidak ada paket yang dibeli dengan akun Google ini.';

  @override
  String get subscribePlan => 'Berlangganan';

  @override
  String pricePerMonth(String price) {
    return '$price per bulan';
  }

  @override
  String pricePerYear(String price) {
    return '$price per tahun';
  }

  @override
  String get planAutoRenews =>
      'Paket diperpanjang otomatis lewat Google Play sampai Anda membatalkannya. Anda bisa membatalkan kapan saja di Google Play.';

  @override
  String get restorePurchase => 'Pulihkan pembelian';

  @override
  String get manageInGooglePlay => 'Kelola paket di Google Play';

  @override
  String get changePlan => 'Ganti paket';

  @override
  String get changePlanNote =>
      'Google Play langsung menagih paket baru dan menambahkan sisa waktu paket Anda saat ini. Paket saat ini tidak akan diperpanjang lagi.';

  @override
  String get planOnOtherGoogleAccount =>
      'Paket Anda saat ini tidak ada di akun Google ini. Beralihlah ke akun Google yang dipakai untuk membelinya, lalu coba lagi.';

  @override
  String get deleteAccountKeepsPlan =>
      'Menghapus akun tidak membatalkan paket Google Play Anda. Batalkan dulu di sana agar tidak ditagih lagi.';
}
