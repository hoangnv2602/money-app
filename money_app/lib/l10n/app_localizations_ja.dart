// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'おかえりなさい';

  @override
  String get loginCreateAccount => '新しいアカウントを作成';

  @override
  String get loginSubtitleLogin => 'ログインして家計を管理しましょう';

  @override
  String get loginSubtitleRegister => '登録して始めましょう';

  @override
  String get fullName => '氏名';

  @override
  String get pleaseEnterFullName => '氏名を入力してください';

  @override
  String get email => 'メールアドレス';

  @override
  String get pleaseEnterEmail => 'メールアドレスを入力してください';

  @override
  String get pleaseEnterValidEmail => '有効なメールアドレスを入力してください';

  @override
  String get password => 'パスワード';

  @override
  String get pleaseEnterPassword => 'パスワードを入力してください';

  @override
  String get passwordTooShort => 'パスワードは6文字以上にしてください';

  @override
  String get login => 'ログイン';

  @override
  String get createAccount => 'アカウントを作成';

  @override
  String get or => 'または';

  @override
  String get continueWithGoogle => 'Googleで続ける';

  @override
  String get noAccountYetRegister => 'アカウントをお持ちでない方は新規登録';

  @override
  String get alreadyHaveAccountLogin => 'アカウントをお持ちの方はログイン';

  @override
  String get language => '言語';

  @override
  String get chooseLanguage => '言語を選択';

  @override
  String get chooseWallet => 'ウォレットを選択';

  @override
  String get noWalletsYetCreateOne => 'ウォレットがまだありません。先に作成してください。';

  @override
  String get note => 'メモ';

  @override
  String get enterNote => 'メモを入力';

  @override
  String get chooseCategory => 'カテゴリを選択';

  @override
  String get tabExpense => '支出';

  @override
  String get tabIncome => '収入';

  @override
  String get tabDebt => '貸し借り';

  @override
  String get otherGroup => 'その他';

  @override
  String get noCategoriesForThisType => 'この種類のカテゴリはまだありません';

  @override
  String noCategoriesMatching(String keyword) {
    return '「$keyword」に一致するカテゴリはありません';
  }

  @override
  String get search => '検索';

  @override
  String get account => 'アカウント';

  @override
  String get reload => '再読み込み';

  @override
  String get manageAccount => 'アカウント管理';

  @override
  String get savingsGoals => '貯金目標';

  @override
  String get reminders => 'リマインダー';

  @override
  String get loggedInDevices => 'ログイン中の端末';

  @override
  String get changePassword => 'パスワードを変更';

  @override
  String get theme => 'テーマ';

  @override
  String get themeLight => 'ライト';

  @override
  String get support => 'サポート';

  @override
  String get aboutUs => 'このアプリについて';

  @override
  String get logout => 'ログアウト';

  @override
  String appVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get defaultUserName => 'ユーザー';

  @override
  String get freeAccountUpgrade => '無料アカウント';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · $untilまで';
  }

  @override
  String get myWallets => 'マイウォレット';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ウォレット$count個',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'アカウント情報';

  @override
  String fullNameValue(String name) {
    return '氏名：$name';
  }

  @override
  String emailValue(String email) {
    return 'メールアドレス：$email';
  }

  @override
  String get close => '閉じる';

  @override
  String get currentPassword => '現在のパスワード';

  @override
  String get newPasswordMinLength => '新しいパスワード（6文字以上）';

  @override
  String get changePasswordLogsOutOtherDevices =>
      '変更後、ログイン中の他の端末をログアウトするか選べます。';

  @override
  String get logoutAllDevicesTitle => '他の端末をログアウトしますか？';

  @override
  String get logoutAllDevicesQuestion => '現在ログイン中の他の端末をすべてログアウトしますか？';

  @override
  String get keepAllDevicesLoggedIn => 'いいえ、そのままにする';

  @override
  String get logoutAllDevicesConfirm => 'すべてログアウト';

  @override
  String get cancel => 'キャンセル';

  @override
  String get change => '変更';

  @override
  String get logoutConfirmMessage => 'この端末からログアウトしますか？';

  @override
  String get registerTitle => '新規登録';

  @override
  String get confirmPassword => 'パスワード（確認）';

  @override
  String get pleaseConfirmPassword => '確認用パスワードを入力してください';

  @override
  String get passwordsDoNotMatch => 'パスワードが一致しません';

  @override
  String get navOverview => '概要';

  @override
  String get navTransactions => '取引';

  @override
  String get navBudget => '予算';

  @override
  String get navTransactionSingular => '取引';

  @override
  String get transfer => '振替';

  @override
  String get recurringShort => '定期';

  @override
  String get addNew => '新規追加';

  @override
  String get couldNotLoadOverview => '概要データを読み込めませんでした';

  @override
  String get retry => '再試行';

  @override
  String get totalBalance => '総残高';

  @override
  String totalBalanceExcluding(int count) {
    return '総残高（非表示のウォレット$count個を除く）';
  }

  @override
  String get totalBalanceHelpText => 'すべてのウォレットの合計残高です。';

  @override
  String viewAllCount(int count) {
    return 'すべて表示（$count）';
  }

  @override
  String get noWalletsYet => 'ウォレットはまだありません';

  @override
  String get notEnoughDataThisMonth => '今月の分析に必要なデータが足りません';

  @override
  String get totalExpense => '支出合計';

  @override
  String totalSpentValue(String amount) {
    return '支出合計：$amount';
  }

  @override
  String monthYear(int month, int year) {
    return '$year年$month月';
  }

  @override
  String get average => '平均';

  @override
  String perDayValue(String amount) {
    return '$amount/日';
  }

  @override
  String get viewDetails => '詳細を見る';

  @override
  String get noPreviousMonthToCompare => '比較できる前月がありません';

  @override
  String percentVsLastMonth(String percent) {
    return '先月比 $percent%';
  }

  @override
  String get spendingInsight => '今月の傾向';

  @override
  String get previousPeriod => '前の期間';

  @override
  String get nextPeriod => '次の期間';

  @override
  String get choosePeriod => '期間を選択';

  @override
  String get spendingInsightHelpText => '今月最も支出が多いカテゴリ、1日の平均支出、先月との比較です。';

  @override
  String get reportThisMonth => '今月のレポート';

  @override
  String reportForMonth(int month, int year) {
    return '$year年$month月のレポート';
  }

  @override
  String get viewReport => 'レポートを見る';

  @override
  String get totalSpentLabel => '支出合計';

  @override
  String get totalIncome => '収入合計';

  @override
  String get reportPageTitle => 'レポート';

  @override
  String get netIncomeLabel => '収支';

  @override
  String get viewDetailsAction => '詳細を見る';

  @override
  String get netIncomeDetailTitle => '収支の詳細';

  @override
  String get expenseDetailTitle => '支出の詳細';

  @override
  String get incomeDetailTitle => '収入の詳細';

  @override
  String reportExcludedNote(int count) {
    return '残高には、合計から除外したウォレット（$count個）は含まれません。収入と支出はすべてのウォレットが対象です。';
  }

  @override
  String get incomeShortLabel => '収入';

  @override
  String get expenseShortLabel => '支出';

  @override
  String get reportByGroupLabel => 'グループ別レポート';

  @override
  String get viewGroupReportAction => 'グループ別レポートを見る';

  @override
  String get debtLabel => '貸し借り';

  @override
  String get lendLabel => '貸し借り';

  @override
  String get otherShortLabel => 'その他';

  @override
  String get chooseWalletScopeTitle => '対象範囲を選択';

  @override
  String get reportHelpMessage =>
      '上で選択した期間とウォレットについて、この端末に記録された取引から集計しています。ウォレットの実際の残高が変わるため、借りたお金は収入、返済や貸したお金は支出に含まれます。';

  @override
  String get noDataForPeriod => 'この期間に記録された取引はありません';

  @override
  String get chooseGroupLabel => 'グループを選択';

  @override
  String get chooseGroupToViewReport => 'グループを選ぶとレポートが表示されます';

  @override
  String get dailyAverageLabel => '1日の平均';

  @override
  String get compareToThreeMonthsAvgLabel => '3か月平均と比較';

  @override
  String get showAction => '表示';

  @override
  String get hideAction => '非表示';

  @override
  String get detailsTabLabel => '詳細';

  @override
  String get trendTabLabel => '推移';

  @override
  String get transactionListLink => '取引一覧';

  @override
  String get overspent => '使いすぎ';

  @override
  String get remainingThisMonth => '今月の残り';

  @override
  String get noIncomeRecordedThisMonth => '今月の収入の記録はありません';

  @override
  String percentOfIncomeSpent(String percent) {
    return '収入の$percent%を使用';
  }

  @override
  String get quickActions => 'クイック操作';

  @override
  String get goals => '目標';

  @override
  String get proPlan => 'Proプラン';

  @override
  String get recentTransactions => '最近の取引';

  @override
  String get viewAll => 'すべて表示';

  @override
  String get noTransactionsYet => '取引はまだありません';

  @override
  String get topSpending => '支出の多い項目';

  @override
  String get noExpensesThisMonth => '今月の支出の記録はありません';

  @override
  String get countedTowardTotal => '合計に含める';

  @override
  String get notCountedTowardTotal => '合計に含めない';

  @override
  String get done => '完了';

  @override
  String get edit => '編集';

  @override
  String get grandTotal => '総合計';

  @override
  String get grandTotalHelpText =>
      '合計に含めるウォレットの総残高です。除外したウォレットは含まれません。為替換算は行わないため、外貨のウォレットは別に表示されます。';

  @override
  String get addWallet => 'ウォレットを追加';

  @override
  String get linkService => 'サービスを連携';

  @override
  String deleteWalletTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get deleteWalletMessage =>
      'このウォレットの取引もすべて削除され、元に戻せません。他のウォレットへ送った振替は、そのウォレットに残ります。';

  @override
  String get delete => '削除';

  @override
  String get addWalletTitle => 'ウォレットを追加';

  @override
  String get chooseWalletType => 'ウォレットの種類を選択';

  @override
  String get walletTypeCash => '現金';

  @override
  String get walletTypeCashSubtitle => '手元の現金';

  @override
  String get walletTypeBank => '銀行';

  @override
  String get walletTypeBankSubtitle => '銀行口座、ATMカード';

  @override
  String get walletTypeEWallet => '電子マネー';

  @override
  String get walletTypeEWalletSubtitle => 'Momo、ZaloPayなど';

  @override
  String get walletTypeSavings => '貯金ウォレット';

  @override
  String get walletTypeSavingsSubtitle => '貯めているお金';

  @override
  String get later => 'あとで';

  @override
  String get currencyLabel => '通貨';

  @override
  String get currencyListLoadError => '通貨の一覧を読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get linkedBank => '連携中の銀行';

  @override
  String get notLinked => '未連携';

  @override
  String get noNoteYet => 'メモはまだありません';

  @override
  String get excludeFromTotal => '合計から除外';

  @override
  String get excludeFromTotalHelpText => 'ホーム画面の総残高にこのウォレットを含めません';

  @override
  String get action => '操作';

  @override
  String get transferToAnotherWallet => '他のウォレットへ振替';

  @override
  String get deleteWallet => 'ウォレットを削除';

  @override
  String get currencyVnd => 'ベトナムドン';

  @override
  String get currencyUsd => '米ドル';

  @override
  String get currencyEur => 'ユーロ';

  @override
  String get couldNotLoadGoals => '目標を読み込めませんでした';

  @override
  String get addGoal => '目標を追加';

  @override
  String get noGoalsYet => '目標はまだありません';

  @override
  String get goalExplanation =>
      '目標とは、目標金額を設定した貯金ウォレットのことです。お金を入れるだけで進み具合が自動的に更新されます。';

  @override
  String get createGoal => '目標を作成';

  @override
  String get goalReached => '目標達成 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'あと$amount必要';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
    );
    return '$_temp0超過';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '残り$days日',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return '毎月$amount必要';
  }

  @override
  String get goalStatusCompleted => '達成済み';

  @override
  String get goalStatusOverdue => '期限切れ';

  @override
  String get goalStatusInProgress => '進行中';

  @override
  String get editWallet => 'ウォレットを編集';

  @override
  String addWalletTypeTitle(String type) {
    return '$typeを追加';
  }

  @override
  String get walletName => 'ウォレット名';

  @override
  String get walletNameHint => '例：現金';

  @override
  String get currentAmount => '現在の金額';

  @override
  String get initialBalance => '初期残高';

  @override
  String get chooseBank => '銀行を選択';

  @override
  String get goalTarget => '目標';

  @override
  String get endDate => '終了日';

  @override
  String get noDeadlineSet => '期限なし';

  @override
  String get excludeFromTotalHelpTextShort => 'このウォレットを総残高から除外';

  @override
  String get save => '保存';

  @override
  String get keypadDone => '完了';

  @override
  String get needAtLeastTwoWallets =>
      '振替にはウォレットが2つ以上必要です。\n先に別のウォレットを作成してください。';

  @override
  String get fromWallet => '振替元';

  @override
  String get transferFromWalletTitle => '振替元のウォレット';

  @override
  String get toWallet => '振替先';

  @override
  String get transferToWalletTitle => '振替先のウォレット';

  @override
  String get transferAmount => '振替金額';

  @override
  String get receivedAmount => '受取金額';

  @override
  String differentCurrencyWarning(String from, String to) {
    return '2つのウォレットの通貨が異なるため（$from → $to）、実際の受取金額を入力してください。';
  }

  @override
  String get transferDate => '振替日';

  @override
  String get afterTransfer => '振替後';

  @override
  String get balanceAdjustmentTitle => '残高を調整';

  @override
  String get currentBalanceLabel => '現在の残高';

  @override
  String get actualBalanceLabel => '実際の残高';

  @override
  String get chooseWalletToAdjustTitle => '調整するウォレットを選択';

  @override
  String get balanceAlreadyMatchesMessage => '残高は一致しています。調整は不要です。';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return '残高が$amount増えます';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return '残高が$amount減ります';
  }

  @override
  String get balanceAdjustmentSavedLog => '残高を調整しました';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return '残高を調整できませんでした：$message';
  }

  @override
  String get duplicate => '複製';

  @override
  String get deleteTransactionAction => '取引を削除';

  @override
  String get deleteTransferConfirmMessage => 'この振替を削除しますか？両方のウォレットの記録が削除されます。';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '「$title」を削除しますか？ウォレットの残高は再計算されます。';
  }

  @override
  String get editTransaction => '取引を編集';

  @override
  String get addTransaction => '取引を追加';

  @override
  String get chooseAccount => '口座を選択';

  @override
  String get amount => '金額';

  @override
  String get category => 'カテゴリ';

  @override
  String get allWallets => 'すべてのウォレット';

  @override
  String get selectedWalletFallback => '選択中のウォレット';

  @override
  String get searchTransactionsTooltip => '取引を検索';

  @override
  String get searchByNameNoteCategoryHint => '名前、メモ、カテゴリで検索';

  @override
  String get closeSearchTooltip => '検索を閉じる';

  @override
  String get optionsTooltip => 'オプション';

  @override
  String get fromDate => '開始日';

  @override
  String get toDate => '終了日';

  @override
  String get moneyIn => '入金';

  @override
  String get moneyOut => '出金';

  @override
  String get walletTransferRow => 'ウォレット間の振替';

  @override
  String get transferMovedInsideTooltip =>
      '自分のウォレット間で移したお金です。\n収入でも支出でもないため、上の2行には含まれません。';

  @override
  String get transferFromOtherWalletTooltip =>
      '自分の別のウォレットから移したお金です。\n収入でも支出でもないため、上の2行には含まれません。';

  @override
  String get balanceAdjustmentRow => '残高調整';

  @override
  String get balanceAdjustmentTooltip =>
      'ウォレットの残高を実際の金額に合わせた調整です。\n収入でも支出でもないため、上の2行には含まれません。';

  @override
  String get viewByGroupMenuItem => 'グループ別に表示';

  @override
  String get bulkDeleteMenuItem => '複数の取引を削除';

  @override
  String get adjustBalanceMenuItem => '残高を調整';

  @override
  String get syncWalletMenuItem => 'ウォレットを同期';

  @override
  String get syncWalletSuccessLog => '同期しました';

  @override
  String syncWalletFailedLog(String message) {
    return '同期できませんでした：$message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count件選択中';
  }

  @override
  String get cancelSelectionTooltip => '選択を解除';

  @override
  String get deleteSelectedAction => '削除';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の取引',
    );
    return '$_temp0を削除しますか？';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'ウォレットの残高は再計算されます。選択した振替は、相手側のウォレットの記録も削除されます。';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return '$total件中$failed件の取引を削除できませんでした：$message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の取引',
    );
    return '$_temp0を削除しました';
  }

  @override
  String get selectModeEnterTooltip => '複数選択';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return '読み込み済みの取引に「$keyword」と一致するものはありません';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '読み込み済みの取引のうち$count件が「$keyword」に一致';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return '$currencyの取引だけを集計しています。$walletNamesのウォレットは含まれません。';
  }

  @override
  String balanceOfWallet(String name) {
    return '$nameの残高';
  }

  @override
  String get balanceLabel => '残高';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '非表示のウォレット$count個',
    );
    return '残高（$_temp0を含む）';
  }

  @override
  String get couldNotLoadTransactions => '取引を読み込めませんでした';

  @override
  String noTransactionsInPeriod(String period) {
    return '「$period」に取引はありません';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return '「$keyword」に一致する取引はありません';
  }

  @override
  String transferToWalletName(String name) {
    return '$nameへ';
  }

  @override
  String transferFromWalletName(String name) {
    return '$nameから';
  }

  @override
  String allTransactionsShownCount(int count) {
    return '全$count件の取引を表示しました';
  }

  @override
  String get noWalletsShort => 'ウォレットはまだありません';

  @override
  String get allWalletsSubtitle => '自分のすべてのウォレットの取引をまとめて表示';

  @override
  String get budgetTitle => '予算';

  @override
  String get previousMonth => '前の月';

  @override
  String get nextMonth => '次の月';

  @override
  String monthSlashYear(int month, int year) {
    return '$year年$month月';
  }

  @override
  String get couldNotLoadBudgets => '予算を読み込めませんでした';

  @override
  String get noBudgetsYet => '予算はまだありません';

  @override
  String get createBudgetToTrackSpending => '予算を作成して支出を管理しましょう';

  @override
  String get createBudget => '予算を作成';

  @override
  String get spentLabel => '支出済み';

  @override
  String get overLimit => '超過';

  @override
  String get remaining => '残り';

  @override
  String get deleteBudgetTitle => '予算を削除';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return '「$name」の上限を削除しますか？';
  }

  @override
  String get overallTotal => '全体の合計';

  @override
  String get editBudget => '予算を編集';

  @override
  String get addBudget => '予算を追加';

  @override
  String get lockedFieldsNote =>
      'カテゴリと対象期間は作成後に変更できません。変更するには、この予算を削除して新しく作成してください。';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return '$rangeの期間には全体の予算がすでにあります。新しく作成せず、そちらを編集してください。';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return '$categoryカテゴリの予算が$rangeの期間とすでに重なっています。';
  }

  @override
  String get budgetCalculationTitle => '予算の計算方法';

  @override
  String get budgetCalculationExplanation =>
      '支出済みの金額には、対象期間内で同じ通貨のウォレットの支出だけが含まれます。次の期間分として先に記録した取引はまだ含まれません。カテゴリごとに1期間1つの予算だけ設定でき、期間は重ねられません。';

  @override
  String get periodTypeLabel => '期間の種類';

  @override
  String get choosePeriodType => '期間の種類を選択';

  @override
  String get periodTypeDay => '日';

  @override
  String get periodTypeWeek => '週';

  @override
  String get periodTypeMonth => '月';

  @override
  String get periodTypeQuarter => '四半期';

  @override
  String get periodTypeYear => '年';

  @override
  String get periodTypeAll => 'すべて';

  @override
  String get periodTypeCustom => 'カスタム';

  @override
  String get timeRangeSheetTitle => '期間';

  @override
  String get periodAppliedLabel => '対象期間';

  @override
  String get customStartDateLabel => '開始';

  @override
  String get customEndDateLabel => '終了';

  @override
  String get repeatBudgetLabel => '繰り返し';

  @override
  String get repeatBudgetHelpText => 'この期間が終わると、同じ長さと上限で次の期間が自動的に作成されます。';

  @override
  String get editRecurringTransactionTitle => '定期取引を編集';

  @override
  String get recurringTransactionTitle => '定期取引';

  @override
  String get descriptionLabel => '内容';

  @override
  String get walletLabel => 'ウォレット';

  @override
  String get loadingEllipsis => '読み込み中...';

  @override
  String get repeatLabel => '繰り返し';

  @override
  String get startFrom => '開始日';

  @override
  String get endLabel => '終了日';

  @override
  String get noLimit => '期限なし';

  @override
  String get dayOfMonthLabel => '毎月の日付';

  @override
  String followStartDate(int day) {
    return '開始日と同じ（$day）';
  }

  @override
  String dayNumber(int day) {
    return '$day日';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' $day日';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor、$amount（$category）をウォレット「$wallet」に自動で記録します。';
  }

  @override
  String get couldNotLoadList => '一覧を読み込めませんでした';

  @override
  String get addRule => 'ルールを追加';

  @override
  String get noRecurringTransactionsYet => '定期取引はまだありません';

  @override
  String get recurringTransactionExplanation =>
      '家賃、給与、サブスクなど繰り返すもののルールを作成すると、期日にアプリが取引を自動で記録します。';

  @override
  String nextOccurrence(String date) {
    return '次回：$date';
  }

  @override
  String get paused => '一時停止中';

  @override
  String get holdToDelete => '長押しで削除';

  @override
  String get deleteRuleTitle => 'ルールを削除';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '「$description」を削除しますか？作成済みの取引は残ります。';
  }

  @override
  String get editReminder => 'リマインダーを編集';

  @override
  String get newReminder => '新しいリマインダー';

  @override
  String get whatToRemind => 'リマインドする内容';

  @override
  String get whatToRemindHint => '例：家賃を払う';

  @override
  String get reminderTypeLabel => 'リマインダーの種類';

  @override
  String get typeBill => '請求書';

  @override
  String get typeCustom => 'カスタム';

  @override
  String get reminderDateLabel => 'リマインド日';

  @override
  String get reminderTimeLabel => 'リマインド時刻';

  @override
  String get relatedBudgetLabel => '関連する予算';

  @override
  String get relatedGoalLabel => '関連する目標';

  @override
  String get notAttached => '関連付けなし';

  @override
  String get reminderHintText => 'オフラインでも、リマインド時刻にスマートフォンに通知が表示されます。';

  @override
  String get noBudgetsToAttach => '関連付けられる予算はまだありません。';

  @override
  String get noGoalsToAttach => '関連付けられる目標はまだありません。';

  @override
  String get reminderHintWeb =>
      'Web版では通知を送れません。予定はリマインダーで確認してください。時間どおりに通知を受け取るにはスマートフォンのアプリをご利用ください。';

  @override
  String get remindersTitle => 'リマインダー';

  @override
  String get couldNotLoadReminders => 'リマインダーを読み込めませんでした';

  @override
  String sectionCount(String title, int count) {
    return '$title（$count）';
  }

  @override
  String get toDoSection => '未完了';

  @override
  String get doneSection => '完了';

  @override
  String get addReminder => 'リマインダーを追加';

  @override
  String get noRemindersYet => 'リマインダーはまだありません';

  @override
  String get reminderListExplanation =>
      '家賃、借金の返済、予算の見直しなど、期限のあることを忘れないように記録しましょう。';

  @override
  String get unmark => '完了を取り消す';

  @override
  String get markDone => '完了にする';

  @override
  String get holdToDeleteMultiline => '長押しで\n削除';

  @override
  String dueNow(String time) {
    return '期限です — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
    );
    return '$_temp0超過 — $time';
  }

  @override
  String todayAt(String time) {
    return '今日 $time';
  }

  @override
  String tomorrowAt(String time) {
    return '明日 $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '残り$days日',
    );
    return '$_temp0 — $time';
  }

  @override
  String get deleteReminderTitle => 'リマインダーを削除';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '「$title」を削除しますか？';
  }

  @override
  String get upgradePlanPageTitle => 'プランをアップグレード';

  @override
  String get upgradeAccountHeading => 'アカウントをアップグレード';

  @override
  String get inUse => '利用中';

  @override
  String expiresOn(String date) {
    return '有効期限：$date';
  }

  @override
  String get logoutDeviceTooltip => 'この端末をログアウト';

  @override
  String get logoutDeviceTitle => 'この端末をログアウトしますか？';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceNameはログアウトされ、再度ログインが必要になります。\n\nデータに影響はありません。ウォレット、取引、予算はサーバーに残ります。';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '端末を$used/$max台使用中';
  }

  @override
  String get deviceQuotaFullMessage =>
      '上限に達しました。新しい端末を追加する前に、いずれかの端末をログアウトしてください。';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max個',
    );
    return '無料プランで作成できるウォレットは$_temp0までです。さらに作成するにはPremiumが必要です。';
  }

  @override
  String get freePlanCategoryLimit =>
      '無料プランでは支出カテゴリを作成できません。最初からあるカテゴリは引き続き使えます。';

  @override
  String importNeedsPremiumCategory(String names) {
    return '無料プランでは支出カテゴリを作成できません。次の項目には最初からあるカテゴリを選んでください：$names。';
  }

  @override
  String get deviceQuotaDependsOnPlan => '端末の最大台数はご利用のプランによって異なります。';

  @override
  String get deviceCalculationTitle => '端末の数え方';

  @override
  String get deviceCalculationExplanation =>
      '同じ端末で何度ログインしても1台と数えます。ログアウトするとすぐに枠が空きます。アプリを再インストールすると新しい端末として数えます。';

  @override
  String get noDevicesRecordedYet => '記録された端末はまだありません';

  @override
  String get pullToReloadHint =>
      '下に引いて再読み込みしてください。それでも表示されない場合は、もう一度ログインしてください。';

  @override
  String get currentDeviceBadge => 'この端末';

  @override
  String lastActive(String label) {
    return '最終利用：$label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices台',
    );
    return '端末数が上限（$_temp0）に達しました';
  }

  @override
  String get chooseDeviceToLogoutHint => 'ログアウトする端末を選ぶと、この端末でログインします。';

  @override
  String get phoneNumberLabel => '電話番号';

  @override
  String get phoneNumberHint => '例：0912345678';

  @override
  String get dateOfBirthLabel => '生年月日';

  @override
  String get notSetYet => '未設定';

  @override
  String get addressLabel => '住所';

  @override
  String get addressHint => '例：1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => '他の通貨から換算';

  @override
  String get convertCurrencyTitle => '為替換算';

  @override
  String get convertFromLabel => '開始';

  @override
  String get convertAmountHint => '金額を入力';

  @override
  String get applyAction => '適用';

  @override
  String get checkRateAction => 'レートを確認';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return '$amountから参考レートで換算しました。';
  }

  @override
  String get convertHelperNote => '金額入力時の目安です。残高や合計に自動で反映されることはありません。';

  @override
  String get insightWeekTitle => '今週と先週の比較';

  @override
  String get insightMonthTitle => '今月と先月の比較';

  @override
  String get thisWeekLabel => '今週';

  @override
  String get lastWeekLabel => '先週';

  @override
  String get thisMonthLabel => '今月';

  @override
  String get noPreviousPeriodToCompare => '前の期間のデータはまだありません';

  @override
  String get insightHelpText =>
      '連続する2つの期間の入金と出金を比較します。参考用であり、残高や保存済みの合計には影響しません。';

  @override
  String get settingsTitle => '設定';

  @override
  String get displaySection => '表示';

  @override
  String get systemSection => 'システム';

  @override
  String get databaseSection => 'データベース';

  @override
  String get firstDayOfWeekLabel => '週の始まり';

  @override
  String get weekdayMonday => '月曜日';

  @override
  String get weekdaySunday => '日曜日';

  @override
  String get moneyDisplayStyleLabel => '金額の表示形式';

  @override
  String get moneyAbbreviateLabel => '大きな金額を省略表示';

  @override
  String get moneyShowCurrencyUnitLabel => '通貨単位を表示';

  @override
  String get moneyAlwaysShowDecimalsSection => '小数を常に表示';

  @override
  String get moneyDecimalSeparatorSection => '小数点の記号';

  @override
  String get moneyNegativeStyleSection => 'プラス・マイナスの表示形式';

  @override
  String get moneyNegativeStyleDefault => '標準の色';

  @override
  String get moneyNegativeStyleSign => '+/-記号を使う';

  @override
  String get moneyNegativeStyleParentheses => '( )かっこを使う';

  @override
  String get dateFormatLabel => '日付の形式';

  @override
  String get overviewDisplayModeLabel => '概要の表示モード';

  @override
  String get chooseOverviewDisplayMode => '表示モードを選択';

  @override
  String get overviewModeMoneyInOut => '入金/出金';

  @override
  String get overviewModeBalance => '期首/期末残高';

  @override
  String get openingBalanceLabel => '期首残高';

  @override
  String get closingBalanceLabel => '期末残高';

  @override
  String get todayAllowance => '今日使える金額';

  @override
  String get todayAllowanceOver => '今月の予算を超過';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '残り$days日',
    );
    return '月間予算をもとに計算、$_temp0';
  }

  @override
  String get monthlyLimitTitle => '月間の上限';

  @override
  String periodLimitTitle(String period) {
    return '上限$period件';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '残り$days日',
    );
    return '$_temp0、1日あたり$amount';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '残り$days日',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => '毎月';

  @override
  String get budgetGroupOther => 'その他の期間';

  @override
  String budgetOverBy(String amount) {
    return '$amount超過';
  }

  @override
  String budgetLeft(String amount) {
    return '残り$amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return '上限 $amount';
  }

  @override
  String get budgetProjected => '予測';

  @override
  String get noBudgetsForFilter => 'この種類の期間の予算はありません';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return '$nameの予算は残り$left、この取引後は$after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return '$nameの予算は残り$left、この取引で$over超過します';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return '$nameの予算はすでに$over超過しています';
  }

  @override
  String get filterAll => 'すべて';

  @override
  String get filterExpense => '支出';

  @override
  String get filterIncome => '収入';

  @override
  String get filterDebt => '貸し借り';

  @override
  String get filterTransfer => '振替';

  @override
  String get noTransactionsOfType => 'この期間にこの種類の取引はありません';

  @override
  String get moneyDifference => '差額';

  @override
  String get otherCategory => 'その他';

  @override
  String get accountGroupMoney => '自分のお金';

  @override
  String get accountGroupSecurity => 'セキュリティと設定';

  @override
  String get freePlanShort => '無料';

  @override
  String get yesterdayShort => '昨日';

  @override
  String get todayShort => '今日';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeSystem => 'システム';

  @override
  String get forgotPassword => 'パスワードをお忘れですか？';

  @override
  String get forgotPasswordTitle => 'パスワードを忘れた場合';

  @override
  String get forgotPasswordIntro =>
      '登録したメールアドレスを入力してください。新しいパスワードを設定するためのリンクをお送りします。';

  @override
  String get sendResetLink => 'リンクを送信';

  @override
  String get backToLogin => 'ログインに戻る';

  @override
  String get resendResetLink => '届きませんか？再送信';

  @override
  String get resetLinkSentTitle => 'メールをご確認ください';

  @override
  String resetLinkSentMessage(String email) {
    return '$emailが登録済みの場合、数分以内に再設定用リンクが届きます。迷惑メールフォルダもご確認ください。';
  }

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteForever => '完全に削除';

  @override
  String get deleteAccountWarningTitle => 'この操作は元に戻せません';

  @override
  String get deleteAccountWarning =>
      'ウォレット、取引、予算、目標、リマインダー、現在のプランが、サーバーとこの端末からすべて削除されます。控えが必要な場合は、先にCSVを書き出してください。';

  @override
  String get deleteAccountPasswordHint => '確認のためパスワードを入力してください';

  @override
  String get deleteAccountGoogleHint => 'Googleで登録したためパスワードがない場合';

  @override
  String get confirmWithGoogle => 'Googleで確認';

  @override
  String get deleteAccountConfirmTitle => 'このアカウントを削除しますか？';

  @override
  String get deleteAccountConfirmMessage => 'すべてのデータがすぐに削除され、復元できません。';

  @override
  String get newCategory => '新しいカテゴリ';

  @override
  String get parentCategoryLabel => '親カテゴリ';

  @override
  String get noParentCategory => 'なし';

  @override
  String get futureTransactionHint => '予定：残高はこの日付になってから変わります。';

  @override
  String budgetIncludesChildren(String names) {
    return 'サブカテゴリの支出を含む：$names';
  }

  @override
  String get addCategory => 'カテゴリを追加';

  @override
  String get editCategory => 'カテゴリを編集';

  @override
  String get categoryNameHint => 'カテゴリ名';

  @override
  String get categoryGroupLabel => 'グループ';

  @override
  String get chooseCategoryGroup => 'グループを選択';

  @override
  String get chooseIcon => 'アイコンを選択';

  @override
  String get iconGroupFamily => '家族';

  @override
  String get iconGroupMoney => 'お金';

  @override
  String get iconLabel => 'アイコン';

  @override
  String get myCategoriesSection => '自分で作成';

  @override
  String get systemCategoriesSection => '最初からあるもの';

  @override
  String get noCustomCategories => '作成したカテゴリはありません。タップして追加してください。';

  @override
  String get categoryHidden => '非表示';

  @override
  String get hideCategory => '非表示';

  @override
  String get showCategory => '再表示';

  @override
  String deleteCategoryTitle(String name) {
    return 'カテゴリ「$name」を削除しますか？';
  }

  @override
  String get deleteCategoryMessage =>
      '取引と予算には影響しません。使用中のカテゴリは削除できず、非表示にのみできます。';

  @override
  String get accountGroupInfo => '情報';

  @override
  String get contactUs => 'お問い合わせ';

  @override
  String get registerAgreement =>
      'アカウントを作成すると、[利用規約]と[プライバシーポリシー]に同意したことになります。';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get openSourceLicenses => 'オープンソースライセンス';

  @override
  String get aboutDescription => '支出、ウォレット、予算、貯金目標を管理できます。';

  @override
  String get faqCurrencyQ => 'USDのウォレットが合計に含まれないのはなぜですか？';

  @override
  String get faqCurrencyA =>
      '通貨ごとに別々に集計し、換算は行いません。為替レートは毎日変わるため、合算しても実際の残高にはなりません。';

  @override
  String get faqFutureQ => '未来の取引は予算に含まれますか？';

  @override
  String get faqFutureA => 'まだ含まれません。先に記録した取引は、その日付になってから支出として計算されます。';

  @override
  String get faqAllowanceQ => '「今日使える金額」はどう計算されますか？';

  @override
  String get faqAllowanceA => '月間予算の残額を、今日を含む残り日数で割った金額です。月間予算がない場合は表示されません。';

  @override
  String get faqOfflineQ => 'オフラインでも使えますか？';

  @override
  String get faqOfflineA =>
      'ウォレット、取引、予算は使えます。オンラインに戻ると送信されます。カテゴリ、リマインダー、定期取引には接続が必要です。';

  @override
  String get faqCategoryQ => 'カテゴリを削除できないのはなぜですか？';

  @override
  String get faqCategoryA =>
      '取引、予算、定期取引で使われているカテゴリは、非表示にのみできます。選択肢には出なくなりますが、履歴はそのまま残ります。';

  @override
  String get faqDeviceQ => '機種変更するとデータは消えますか？';

  @override
  String get faqDeviceA =>
      'いいえ。同じアカウントでログインすると自動的にダウンロードされます。オフラインで記録した内容を送信するため、先に古い端末でオンラインの状態でアプリを開いてください。';

  @override
  String get comingSoon => '近日公開';

  @override
  String get plansComingSoonMessage =>
      'これらのプランは準備中のため、まだ購入できません。無料版の機能はこれまでどおり使えます。';

  @override
  String get transactionTypeLabel => '取引の種類';

  @override
  String get categoryTypeLabel => 'カテゴリの種類';

  @override
  String get clearFilter => '絞り込みを解除';

  @override
  String get shareWallet => 'ウォレットを共有';

  @override
  String get inviteByEmail => 'メールで招待';

  @override
  String get shareWalletExplanation =>
      '招待した相手は、承諾するまでウォレットを見られません。承諾すると、すべての取引とあなたが作成したカテゴリ名を見られます。ウォレットの編集・削除と招待ができるのはあなただけです。';

  @override
  String get shareWaiting => '承諾待ち';

  @override
  String get permissionView => '閲覧のみ';

  @override
  String get permissionWrite => '取引を追加できる';

  @override
  String get permissionViewDescription => '残高と取引を見られますが、変更はできません。';

  @override
  String get permissionWriteDescription => '取引を追加でき、自分が追加した取引を編集・削除できます。';

  @override
  String get removeMember => 'ウォレットから外す';

  @override
  String get cancelInvitation => '招待を取り消す';

  @override
  String get shareEmptyTitle => 'このウォレットはまだ共有されていません';

  @override
  String get shareEmptyHint => 'メールで招待して、このウォレットを一緒に管理しましょう。';

  @override
  String get inviteEmailHint => '招待する人のメールアドレス';

  @override
  String get inviteExplanation =>
      '相手にメールが届き、このメールアドレスでログインするとアプリにも招待が表示されます。アカウントがない場合は、このメールアドレスで登録すると表示されます。';

  @override
  String get sendInvitation => '招待を送信';

  @override
  String get walletInvitations => 'ウォレットの招待';

  @override
  String get noInvitationsTitle => '招待はありません';

  @override
  String get noInvitationsHint => 'ウォレットの共有に招待されると、ここに表示されます。';

  @override
  String get declineInvitation => '辞退';

  @override
  String get acceptInvitation => '承諾';

  @override
  String get sharedWithMe => '共有されたウォレット';

  @override
  String get walletOwnerLabel => 'オーナー';

  @override
  String get yourPermissionLabel => 'あなたの権限';

  @override
  String get leaveWallet => 'このウォレットから退出';

  @override
  String get readOnlyTransactionNote => 'この取引は閲覧のみ可能です。';

  @override
  String changePermissionTo(String permission) {
    return '「$permission」に変更';
  }

  @override
  String removeMemberMessage(String name) {
    return '$nameはこのウォレットを見られなくなります。その人が追加した取引は残ります。';
  }

  @override
  String cancelInvitationMessage(String email) {
    return '$emailに送った招待は使えなくなります。';
  }

  @override
  String invitedBy(String name, String email) {
    return '$name（$email）からの招待';
  }

  @override
  String invitationCount(int count) {
    return '保留中：$count件';
  }

  @override
  String get walletEventsShared => 'ウォレットを共有している人には、そのウォレットに設定したイベントも表示されます。';

  @override
  String walletOfOwner(String name) {
    return 'オーナー：$name';
  }

  @override
  String recordedBy(String name) {
    return '記録者：$name';
  }

  @override
  String get recordedByMe => '追加者：あなた';

  @override
  String get recorder => '追加者';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return '「$wallet」は表示されなくなります。あなたが追加した取引は$ownerさんのウォレットに残ります。';
  }

  @override
  String get verifyEmail => 'メールアドレスを確認';

  @override
  String get emailNotVerified => '未確認';

  @override
  String get wrongEmailGoBack => 'メールアドレスが違う場合は、戻って修正してください';

  @override
  String get verifyEmailReason =>
      'ウォレットの招待はメールで送られるため、このアドレスがご本人のものか確認する必要があります。';

  @override
  String get verifyEmailToSeeInvitations => '招待を見るにはメールアドレスを確認してください';

  @override
  String verificationCodeSent(String email) {
    return '$emailに6桁のコードを送りました。有効期間は15分です。迷惑メールフォルダもご確認ください。';
  }

  @override
  String get resendCode => 'コードを再送信';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds秒後に再送信できます';
  }

  @override
  String get confirmCode => '確認';

  @override
  String get appLock => 'アプリロック';

  @override
  String get appLockWithPin => 'PINでロック';

  @override
  String get appLockOn => 'オン';

  @override
  String get appLockOff => 'オフ';

  @override
  String get appLockExplain =>
      'アプリを開き直したとき、または30秒以上離れたときにロックされます。ログアウトするとロックはオフになります。';

  @override
  String get unlockWithBiometrics => '指紋または顔でロック解除';

  @override
  String get biometricReason => 'アプリを開くには本人確認が必要です';

  @override
  String get changePin => 'PINを変更';

  @override
  String get createPin => 'PINを作成';

  @override
  String get createPinHint => '自分だけがわかる数字を決めてください';

  @override
  String get repeatPin => 'PINを再入力';

  @override
  String get repeatPinHint => '同じ数字をもう一度入力してください';

  @override
  String get useFourDigitPin => '4桁のPINを使う';

  @override
  String get useSixDigitPin => '6桁のPINを使う';

  @override
  String get enterPin => 'PINを入力';

  @override
  String get enterCurrentPin => '現在のPINを入力';

  @override
  String get wrongPin => 'PINが違います';

  @override
  String get pinMismatch => 'PINが一致しません。最初からやり直してください。';

  @override
  String get pinTooEasy => 'このPINは推測されやすいです。別のPINにしてください。';

  @override
  String get pinErase => '1桁消す';

  @override
  String get forgotPin => 'PINを忘れた場合';

  @override
  String get forgotPinExplain =>
      'ログアウトされます。再度ログインして新しいPINを設定してください。この端末のデータは残ります。';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds秒',
    );
    return '入力ミスが多すぎます。$_temp0後にもう一度お試しください。';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$total桁中$count桁を入力済み';
  }

  @override
  String get debtBook => '貸し借り帳';

  @override
  String get addDebt => '貸し借りを追加';

  @override
  String get debtOwedToMe => '貸しているお金';

  @override
  String get debtIOwe => '借りているお金';

  @override
  String get debtSettled => '精算済み';

  @override
  String get debtTheyOweMe => '未回収の残り';

  @override
  String get debtIOweThem => '未返済の残り';

  @override
  String get debtCollect => '回収を記録';

  @override
  String get debtRepay => '返済を記録';

  @override
  String get debtSetReminder => 'リマインダーを設定';

  @override
  String get debtPerson => '借り手/貸し手';

  @override
  String get debtPersonHint => '名前を入力してください';

  @override
  String debtSamePerson(String name) {
    return '貸し借り帳にある名前を使う：$name';
  }

  @override
  String get debtRename => '名前の変更・統合';

  @override
  String debtMergeWith(String target) {
    return '$targetと統合';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return '$sourceを$targetに変更しますか？';
  }

  @override
  String debtRenameNote(String source) {
    return '$sourceの貸し借りと返済がすべて新しい名前になります。';
  }

  @override
  String debtMergeNote(String source, String target) {
    return '$sourceの貸し借りと返済がすべて$targetに移動します。元に戻せないため、同じ人の場合のみ統合してください。';
  }

  @override
  String get debtDueDate => '期日';

  @override
  String get debtNoDueDate => '期日なし';

  @override
  String get debtClearDueDate => '期日を消去';

  @override
  String get debtDueToday => '今日が期日';

  @override
  String get debtUnnamed => '名前なし';

  @override
  String get debtUnnamedHint => '名前を付けると貸し借り帳に含まれます';

  @override
  String get debtNotCountedYet => '予定、まだ集計に含まれません';

  @override
  String get debtPersonEmpty => '残っているものはありません。';

  @override
  String get debtBookEmpty => '貸し借りはまだありません。貸したお金や借りたお金を名前付きで記録すると、残額を管理できます。';

  @override
  String get debtBookExplain =>
      '残額は、名前のある貸し借りの取引から計算します。一部が返ってきたときや返したときは、同じ名前で回収または返済を記録してください。利息は別の収入または支出として記録してください。';

  @override
  String debtDueOn(String date) {
    return '期日 $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日超過',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '名前のない貸し借り$count件',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return '$nameから回収：$amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return '$nameに返済：$amount';
  }

  @override
  String get quickEntry => 'クイック入力';

  @override
  String get quickEntryHint => '例：コーヒー 450';

  @override
  String get quickEntryExamples =>
      '金額を含めて1行入力すると、カテゴリが自動で選ばれます：\n• 昨日 ランチ 850円\n• 電車 320 月曜日\n• アンに2000円貸した';

  @override
  String get quickEntryNoAmount => '金額がまだありません';

  @override
  String get quickEntryEditMore => '詳しく編集';

  @override
  String get quickEntryDate => '日付';

  @override
  String get importFile => 'CSV/Excelから取り込む';

  @override
  String get importIntro => '他のアプリや表計算ファイルから取引を取り込みます。';

  @override
  String get importHelp =>
      '日付の列と金額の列がある.xlsxまたは.csvファイルに対応しています。カテゴリ、ウォレット、メモの列があれば、それも使います。\n\n取り込む前にすべて確認でき、直後なら元に戻せます。';

  @override
  String get importChooseFile => 'ファイルを選択';

  @override
  String get importOtherFile => '別のファイルを選択';

  @override
  String get importNeedWallet => '取り込む前に、ウォレットを1つ以上作成してください。';

  @override
  String get importColumns => 'ファイルの列';

  @override
  String get importColumnsMissing => '日付と金額がどの列にあるか指定してください。';

  @override
  String get importColumnNone => 'なし';

  @override
  String get importFieldDate => '日付';

  @override
  String get importFieldAmount => '金額';

  @override
  String get importFieldMoneyIn => '入金';

  @override
  String get importFieldMoneyOut => '出金';

  @override
  String get importFieldType => '種類（収入/支出）';

  @override
  String get importFieldCategory => 'カテゴリ';

  @override
  String get importFieldWallet => 'ウォレット';

  @override
  String get importFieldCurrency => '通貨';

  @override
  String get importFieldNote => 'メモ';

  @override
  String get importFieldPerson => '借り手/貸し手';

  @override
  String get importFieldDueDate => '期日';

  @override
  String get importWallets => '取り込み先のウォレット';

  @override
  String get importWalletUnnamed => 'すべての取引';

  @override
  String get importCategories => 'アプリにまだないカテゴリ';

  @override
  String get importCategoryUnnamed => 'カテゴリの指定なし';

  @override
  String get importSimilarNames => '似ている名前';

  @override
  String get importSimilarNamesHelp => '同じ人の場合はオンにすると、貸し借り帳で2人に分かれません。';

  @override
  String importRecordAs(String name, String target) {
    return '$nameを$targetとして記録';
  }

  @override
  String get importKeepBalance => 'ウォレットの残高を維持';

  @override
  String get importKeepBalanceHelp =>
      'ウォレットの残高がすでに正しい場合はオンにしてください。最初の取引の前に調整を1件追加します。新しい空のウォレットの場合はオフにしてください。';

  @override
  String get importBalanceAfter => '取り込み後の残高';

  @override
  String get importSample => 'プレビュー';

  @override
  String get importNothing => '取り込む新しい取引はありません。';

  @override
  String get importTransfersNote => '振替は収入や支出ではなく、残高調整として保存されます。';

  @override
  String get importUndo => '元に戻す';

  @override
  String get importUndone => '元に戻しました。新しく作成したカテゴリは残ります。';

  @override
  String get importFinish => '完了';

  @override
  String get importNoGroup =>
      'カテゴリのグループがまだ読み込まれていません。インターネットに接続して、もう一度お試しください。';

  @override
  String importCategoryNew(String name) {
    return '「$name」を作成';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$count件',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count行',
    );
    return '$_temp0を取り込めませんでした';
  }

  @override
  String importIssueLine(int line, String reason) {
    return '$line行目：$reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$count件',
    );
    return 'すでに帳簿にある$_temp0をスキップしました。';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$count件',
    );
    return '$_temp0を取り込む';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$count件',
    );
    return '$_temp0を取り込みました';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$count件',
    );
    return '$_temp0、$from〜$to';
  }

  @override
  String get events => 'イベント';

  @override
  String get eventAdd => 'イベントを追加';

  @override
  String get eventNew => '新しいイベント';

  @override
  String get eventEdit => 'イベントを編集';

  @override
  String get eventEmpty => 'イベントはまだありません';

  @override
  String get eventExplanation => '旅行や結婚式など、1つの出来事の収入と支出をまとめて、かかった金額を確認できます。';

  @override
  String get eventRunning => '進行中';

  @override
  String get eventFinished => '終了';

  @override
  String get eventLoadFailed => 'イベントを読み込めませんでした';

  @override
  String get eventName => 'イベント名';

  @override
  String get eventNameHint => '例：ダナン旅行';

  @override
  String get eventStart => '開始日';

  @override
  String get eventEnd => '終了日';

  @override
  String get eventNoEnd => '未設定';

  @override
  String get eventWallet => 'ウォレット';

  @override
  String get eventAllWallets => '自分のすべてのウォレット';

  @override
  String get eventEndBeforeStart => '終了日は開始日より前にできません。';

  @override
  String eventFromDate(String date) {
    return '$dateから';
  }

  @override
  String get eventSpent => '支出済み';

  @override
  String get eventReceived => '受取';

  @override
  String get eventNothingYet => '取引はありません';

  @override
  String get eventNoTransactions =>
      '取引はまだありません。取引を追加するときに「詳細項目」でこのイベントを選ぶか、旅行モードをオンにすると自動で選ばれます。';

  @override
  String get eventNone => 'イベントなし';

  @override
  String get eventChoose => 'イベントを選択';

  @override
  String get eventDeleteTitle => 'イベントを削除';

  @override
  String eventDeleteMessage(String name) {
    return '「$name」を削除しますか？取引は帳簿に残ります。';
  }

  @override
  String get travelMode => '旅行モード';

  @override
  String get travelModeHelp => '新しい取引が自動的にこのイベントに入ります。イベントが終わるとオフになります。';

  @override
  String get travelModeOn => 'オン';

  @override
  String get moreDetails => '詳細項目';

  @override
  String get excludeFromReport => 'レポートから除外';

  @override
  String get excludeFromReportHelp => 'ウォレットの残高は変わりますが、収入、支出、予算、レポートには含まれません。';

  @override
  String get excludedIncomeRow => 'レポートから除外した収入';

  @override
  String get excludedExpenseRow => 'レポートから除外した支出';

  @override
  String get transferFee => '振替手数料';

  @override
  String get transferFeeAdd => '手数料を追加';

  @override
  String get transferFeeHelp => '手数料は振替元のウォレットに別の支出として記録されます。';

  @override
  String get transferFeeCategory => '手数料のカテゴリ';

  @override
  String get transferFeeNote => '振替手数料';

  @override
  String suggestedCategory(String name) {
    return '候補：$name';
  }

  @override
  String get walletTypeCredit => 'クレジットカード';

  @override
  String get walletTypeCreditSubtitle => '利用限度額、未払い額、支払日を管理';

  @override
  String get creditLimit => '利用限度額';

  @override
  String get creditOwed => '未払い額';

  @override
  String get creditOwedAtStart => '開始時の未払い額';

  @override
  String get creditOwedHelp =>
      '最新の明細の残高を入力してください。カードで支出すると未払い額が増え、カードへ振替すると返済になります。';

  @override
  String get creditAvailable => '利用可能額';

  @override
  String get statementDay => '締め日';

  @override
  String get paymentDueDay => '支払日';

  @override
  String dayOfEveryMonth(int day) {
    return '毎月$day日';
  }

  @override
  String get dayOfMonthNote => 'この日がない月は、月末日になります。';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日後',
      one: '明日',
      zero: '今日',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日後が期日',
      one: '明日が期日',
      zero: '本日が期日',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return '未払い額は$amountです';
  }

  @override
  String get nextDueDate => '次の支払日';

  @override
  String get payCredit => 'カードの返済';

  @override
  String get archived => 'アーカイブ済み';

  @override
  String get archiveWallet => 'ウォレットをアーカイブ';

  @override
  String get unarchiveWallet => 'このウォレットを再び使う';

  @override
  String archiveWalletTitle(String name) {
    return 'ウォレット「$name」をアーカイブしますか？';
  }

  @override
  String get archiveWalletMessage =>
      'このウォレットは選択肢に表示されなくなり、総残高にも含まれません。過去の取引は帳簿とレポートに残ります。\n\nこのウォレットの定期取引はオフになります。再び使う場合は、ご自身でオンに戻す必要があります。';

  @override
  String get archivedWalletNote => 'このウォレットはアーカイブ済みのため、取引を追加できません。';

  @override
  String get walletEditHint =>
      '左のハンドルをドラッグして並べ替えられます。スイッチをオフにすると、そのウォレットは合計から除外されます。';

  @override
  String get walletCategories => 'ウォレットのカテゴリ';

  @override
  String get walletCategoriesAll => 'すべてのカテゴリを使用中';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のカテゴリ',
    );
    return '$_temp0がオフ';
  }

  @override
  String get walletCategoriesHelp =>
      'オフにしたカテゴリは、このウォレットに取引を追加するときに表示されません。過去の取引とレポートは変わりません。';

  @override
  String get turnAllOn => 'すべてオン';

  @override
  String get turnAllOff => 'すべてオフ';

  @override
  String get categoryWallets => '使用するウォレット';

  @override
  String get categoryWalletsHelp =>
      'ウォレットでオフにすると、そこに取引を追加するときにこのカテゴリは表示されません。過去の取引とレポートは変わりません。';

  @override
  String get mergeCategory => '他のカテゴリに統合';

  @override
  String get mergeAction => '統合';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '「$source」を「$target」に統合しますか？';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$count件',
    );
    return '$_temp0が「$target」に移ります。';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'サブカテゴリ$count件',
    );
    return '$_temp0が「$target」に移ります。';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '予算$count件',
    );
    return '$_temp0が「$target」に移ります。';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '予算$count件',
    );
    return '「$target」にはその期間の予算がすでにあるため、$_temp0が削除されます。';
  }

  @override
  String mergeFinalNote(String source) {
    return 'カテゴリ「$source」は削除されます。この操作は元に戻せません。';
  }

  @override
  String get noMergeTarget => '統合先にできる同じ種類のカテゴリがありません。';

  @override
  String get sortCategories => '並べ替え';

  @override
  String get sortByName => '名前順';

  @override
  String get sortByFrequency => 'よく使う順';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$countString件',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => '1日の終わりの残高';

  @override
  String get viewMode => '表示方法';

  @override
  String get viewByTransaction => '取引別';

  @override
  String get viewByCategory => 'カテゴリ別';

  @override
  String get viewCalendar => 'カレンダー';

  @override
  String get calendarTitle => '取引カレンダー';

  @override
  String get calendarDayEmpty => 'この日の取引はありません。';

  @override
  String calendarCurrencyNote(String currency) {
    return '日付のマスには$currencyの金額だけが表示されます。日付をタップするとすべての取引を見られます。';
  }

  @override
  String get advancedSearch => '詳細検索';

  @override
  String get searchResults => '検索結果';

  @override
  String get searchResetFilters => 'リセット';

  @override
  String get allCategoriesOption => 'すべてのカテゴリ';

  @override
  String get amountFrom => '最小金額';

  @override
  String get amountTo => '最大金額';

  @override
  String get anyDate => '指定なし';

  @override
  String get amountRangeInvalid => '最小金額は最大金額以下にしてください。';

  @override
  String get searchNothingFound => '一致する取引はありません。条件を減らしてみてください。';

  @override
  String get searchTotalsNote => '入金と出金には、振替、残高調整、レポートから除外した取引は含まれません。';

  @override
  String get duplicateTitle => '取引を複製';

  @override
  String get duplicateNotCopied => '写真と期日はコピーされません。';

  @override
  String get duplicateEditFirst => '保存前に編集';

  @override
  String get duplicateDone => '取引を複製しました';

  @override
  String duplicateDoneOn(String date) {
    return '新しい取引の日付は$dateです。';
  }

  @override
  String get viewAction => '表示';

  @override
  String get previousDay => '前の日';

  @override
  String get nextDay => '次の日';

  @override
  String get photos => '写真';

  @override
  String photosHelp(int max) {
    return 'レシート、請求書など、$max枚まで。';
  }

  @override
  String get addPhoto => '写真を追加';

  @override
  String get removePhoto => '写真を削除';

  @override
  String get takePhoto => '写真を撮る';

  @override
  String get chooseFromLibrary => 'ライブラリから選択';

  @override
  String get photoOpenFailed => 'カメラまたはライブラリを開けませんでした。端末の設定でアプリの権限を確認してください。';

  @override
  String photoUnsupported(int size) {
    return 'この写真は使えません。$size MB未満のJPG、PNG、WebPを選んでください。';
  }

  @override
  String get photoLoadFailed => '写真を読み込めません';

  @override
  String photoCounter(int index, int total) {
    return '写真 $index/$total';
  }

  @override
  String get budgetScopeTitle => '予算の対象';

  @override
  String get budgetScopeTotalHelp => '期間内のすべての支出';

  @override
  String get budgetScopeCategoriesHelp => '1つの上限を共有する1つ以上のカテゴリ';

  @override
  String get remainingCategories => '残りのカテゴリ';

  @override
  String get budgetScopeRemainingHelp => '同じ期間に個別の予算がないカテゴリの支出';

  @override
  String doneWithCount(int count) {
    return '完了（$count）';
  }

  @override
  String includedInParent(String parent) {
    return '「$parent」に含まれています';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return '$rangeには予算「$name」がすでにあります。それを編集するか、別のカテゴリまたは期間を選んでください。';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names、他$count件';
  }

  @override
  String get finishedBudgets => '終了した予算';

  @override
  String get noFinishedBudgets => '終了した予算はまだありません。期間が終わった予算がここに表示されます。';

  @override
  String get firstDayOfMonthLabel => '月の開始日';

  @override
  String get firstDayOfMonthHelp =>
      '給料日を選ぶと、「今月」はその日から翌月の前日までになります。この端末の概要、取引、レポート、新しい予算に適用されます。既存の予算の期間は変わりません。';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '過去$countか月の平均',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => '前の月';

  @override
  String get byMemberTitle => 'メンバー別';

  @override
  String get byMemberMe => 'あなた';

  @override
  String get bills => '請求書';

  @override
  String get billAdd => '請求書を追加';

  @override
  String get billEdit => '請求書を編集';

  @override
  String get billEmpty => '請求書はまだありません';

  @override
  String get billExplanation =>
      '電気、水道、インターネット、学費など。期日になるとお知らせし、「支払う」をタップしたときだけ記録されます。';

  @override
  String get billOverdue => '期限切れ';

  @override
  String get billDueSoon => '7日以内に期日';

  @override
  String get billLater => '今後の予定';

  @override
  String get billFinished => '終了済み';

  @override
  String get billPay => '支払う';

  @override
  String get billSkip => '今回をスキップ';

  @override
  String billSkipTitle(String date) {
    return '$dateの分をスキップしますか？';
  }

  @override
  String get billSkipMessage => '請求書は次の期間に移り、支出は記録されません。';

  @override
  String get billFinish => '請求書を終了';

  @override
  String get billResume => '請求書を再開';

  @override
  String get billDeleteTitle => '請求書を削除しますか？';

  @override
  String billDeleteMessage(String name) {
    return '「$name」を削除しますか？記録済みの支払いは取引に残ります。';
  }

  @override
  String billDueOn(String date, String when) {
    return '期日 $date、$when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
    );
    return '$_temp0超過';
  }

  @override
  String billLastPaid(String date) {
    return '最後に完了した期間：$date';
  }

  @override
  String get billFirstDue => '最初の期日';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '請求書$count件',
    );
    return '未払いの$_temp0';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor、$walletから$amount（$category）を支払うようお知らせします。金額は支払いのたびに変更できます。';
  }

  @override
  String billActionFailed(String message) {
    return 'うまくいきませんでした：$message';
  }

  @override
  String get exportFile => 'CSV/Excelに書き出す';

  @override
  String get exportTitle => '取引を書き出す';

  @override
  String get exportRange => '期間';

  @override
  String get exportAllTime => '全期間';

  @override
  String get exportLastMonth => '先月';

  @override
  String get exportThisYear => '今年';

  @override
  String get exportCustomRange => 'カスタム';

  @override
  String get exportType => '取引の種類';

  @override
  String get exportAllTypes => 'すべて';

  @override
  String get exportFormat => '形式';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引$count件',
    );
    return '$_temp0を書き出します。';
  }

  @override
  String get exportNothing => '条件に一致する取引はありません。';

  @override
  String get exportTypeNote => '振替と残高調整は「すべて」を選んだときだけ含まれます。';

  @override
  String get exportOfflineNote => 'オフラインのため、この端末にあるデータだけがファイルに含まれます。';

  @override
  String get exportAction => '書き出す';

  @override
  String exportFailed(String message) {
    return '書き出せませんでした：$message';
  }

  @override
  String get widgetAdd => '取引を追加';

  @override
  String get agree => '同意する';

  @override
  String get send => '送信';

  @override
  String get skip => 'スキップ';

  @override
  String get viewPlans => 'プランを見る';

  @override
  String get aiUnavailable => 'この機能は利用できません。接続を確認して、あとでもう一度お試しください。';

  @override
  String get aiNeedsPremium => 'レシートの読み取りとAIアシスタントにはPremiumプランが必要です。';

  @override
  String get aiConsentTitle => 'AIサービスへのデータ送信';

  @override
  String get aiConsentBody =>
      'この機能を使うと、読み取るレシートの写真、質問、帳簿の関連データ（金額、カテゴリ、メモ、ウォレット名、貸し借りの相手の名前）が、米国のAnthropicが運営するAIサービスClaudeに送信されます。\n\nアプリのサーバーは会話を保存しません。Anthropicは最長30日間データを保持する場合があります。\n\n設定でいつでもオフにできます。';

  @override
  String get aiConsentSetting => 'AIにデータを送信';

  @override
  String get aiConsentOn => '許可';

  @override
  String get aiConsentOff => '許可しない';

  @override
  String get aiConsentRevoke => '再び同意するまで、レシートの読み取りとアシスタントは使えなくなります。';

  @override
  String get turnOff => 'オフにする';

  @override
  String get scanReceipt => 'レシートを読み取る';

  @override
  String get readingReceipt => 'レシートを読み取り中...';

  @override
  String get receiptNoAmount => 'レシートの金額を読み取れませんでした。ご自身で入力してください。';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'レシートは$currencyですが、$currencyのウォレットがありません。元の金額はメモにあります。換算後の金額を入力してください。';
  }

  @override
  String get assistant => 'AIアシスタント';

  @override
  String get assistantIntro => '支出について普段の言葉で質問できます。アシスタントは帳簿を読むだけで、追加や変更はしません。';

  @override
  String get assistantSampleTop => '今月一番お金を使ったのは何？';

  @override
  String get assistantSampleCompare => '先月より支出が増えているのは何？';

  @override
  String get assistantSampleBudget => '残り少ない予算はどれ？';

  @override
  String get assistantHint => '質問を入力';

  @override
  String get assistantThinking => '帳簿を確認しています...';

  @override
  String get assistantDisclaimer => 'AIは間違えることがあります。重要な数字はご確認ください。';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$count回',
    );
    return '今日は$_temp0質問できます。';
  }

  @override
  String get bankInbox => '銀行の取引';

  @override
  String bankItemsWaiting(int count) {
    return '確認待ちの銀行取引：$count件';
  }

  @override
  String get bankInboxEmpty => '確認するものはありません。銀行から入出金の通知が届くと、ここに表示されて確認できます。';

  @override
  String get bankRecord => '記録';

  @override
  String get bankMaybeRecorded => 'この日の帳簿に同じ金額がすでにあります。';

  @override
  String get bankNeedsVndWallet => 'まだ連携していないVNDのウォレットが必要です。';

  @override
  String get bankReadTitle => '銀行の通知を読み取る';

  @override
  String get bankReadSubtitle => 'この端末内で処理';

  @override
  String get bankReadDisclosure =>
      'アプリを閉じていても、銀行や電子マネーのアプリの通知を読み取り、入出金を見つけます。\n\n通知はこの端末に留まり、サーバーには送信されません。OTPコードを含む通知は保存せず、他のアプリは無視します。\n\n次の画面で、Androidの一覧からこのアプリをオンにしてください。';

  @override
  String get bankReadOffTitle => '通知の読み取りを停止';

  @override
  String get bankReadOffBody => '通知から見つかった未記録の項目は削除されます。記録済みの取引は残ります。';

  @override
  String get bankLinks => '銀行連携';

  @override
  String get bankLinksSubtitle => 'SePay経由で取引を受け取る';

  @override
  String get bankLinkIntro =>
      'SePayは残高の変動を追跡するサービスです。そこでアカウントを開設し、銀行を連携します。このアプリが銀行のパスワードを尋ねたり見たりすることはありません。';

  @override
  String get bankLinkAdd => 'ウォレットを連携';

  @override
  String get bankLinkPickWallet => '銀行口座のウォレット';

  @override
  String get bankLinkWaiting => '受け取った取引はまだありません';

  @override
  String bankLinkLast(String date) {
    return '最終受信：$date';
  }

  @override
  String get bankLinkNewKey => '新しいキー';

  @override
  String get bankLinkNewKeyConfirm =>
      '古いキーは使えなくなります。取引の受信を続けるには、新しいキーをSePayに貼り付けてください。';

  @override
  String get bankLinkRemove => '連携を解除';

  @override
  String get bankLinkRemoveConfirm => 'このウォレットの未記録の項目は削除されます。記録済みの取引は残ります。';

  @override
  String get bankLinkStep1 => 'sepay.vnでアカウントを作成し、銀行口座を追加します。';

  @override
  String get bankLinkStep2 => 'WebHooksを開いてWebhookを追加し、入金と出金の両方を選びます。';

  @override
  String get bankLinkStep3 => '下のアドレスを呼び出し先URLとして貼り付けます。';

  @override
  String get bankLinkStep4 => 'API Key認証を選び、下のキーを貼り付けます。';

  @override
  String get bankLinkUrl => 'Webhookのアドレス';

  @override
  String get bankLinkKey => 'キー';

  @override
  String get bankLinkKeyOnce =>
      'キーは一度だけ表示されます。知っている人は確認リストに偽の項目を送れるため、他人に教えないでください。';

  @override
  String get bankNeedsWallet => 'これを記録するにはVNDのウォレットが必要です。';

  @override
  String get errorUnexpected => '問題が発生しました。もう一度お試しください。';

  @override
  String get errorTimeout => 'サーバーの応答に時間がかかりすぎました。接続を確認して、もう一度お試しください。';

  @override
  String get errorOffline => 'サーバーに接続できません。接続を確認して、もう一度お試しください。';

  @override
  String get errorCancelled => 'リクエストはキャンセルされました。';

  @override
  String get errorInsecure => 'サーバーへの接続が安全ではありません。';

  @override
  String get errorDeviceLimit => 'プランの端末数の上限に達しました。';

  @override
  String get errorBadRequest => '入力内容に正しくないものがあります。';

  @override
  String get errorSessionExpired => 'セッションの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get errorForbidden => 'この操作を行う権限がありません。';

  @override
  String get errorNotFound => '見つかりませんでした。';

  @override
  String get errorConflict => 'すでに存在しています。';

  @override
  String get errorServer => 'サーバーに問題が発生しています。あとでもう一度お試しください。';

  @override
  String get typeDebt => '貸し借り';

  @override
  String get typeTransferOut => '振替（出）';

  @override
  String get typeTransferIn => '振替（入）';

  @override
  String get transferInTitle => '受け取った振替';

  @override
  String transferTo(String wallet) {
    return '$walletへ';
  }

  @override
  String transferFrom(String wallet) {
    return '$walletから';
  }

  @override
  String get periodFuture => '今後の予定';

  @override
  String get periodThisQuarter => '今四半期';

  @override
  String get periodLastQuarter => '前四半期';

  @override
  String get periodLastYear => '昨年';

  @override
  String get modeDay => '日別';

  @override
  String get modeWeek => '週別';

  @override
  String get modeMonth => '月別';

  @override
  String get modeQuarter => '四半期別';

  @override
  String get modeYear => '年別';

  @override
  String get modeCustom => '期間を指定';

  @override
  String get periodAll => '全期間';

  @override
  String get freqDaily => '毎日';

  @override
  String get freqWeekly => '毎週';

  @override
  String get freqBiweekly => '2週間ごと';

  @override
  String get freqMonthly => '毎月';

  @override
  String get freqQuarterly => '四半期ごと';

  @override
  String get freqYearly => '毎年';

  @override
  String get reminderTypeGoal => '目標';

  @override
  String get unknownDevice => '名前のない端末';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日前',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月前',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => '銀行口座';

  @override
  String get walletTypeSavingsLabel => '貯金';

  @override
  String get allWalletsScope => 'すべてのウォレット';

  @override
  String get transactionsLoadFailed => '取引を読み込めませんでした';

  @override
  String get notificationChannel => '通知';

  @override
  String get notificationsTitle => '通知';

  @override
  String get noNotificationsYet => 'まだ通知はありません';

  @override
  String get notificationsExplanation => 'リマインダー、請求書、予算、共有ウォレットの変更がここに表示されます。';

  @override
  String get couldNotLoadNotifications => '通知を読み込めませんでした';

  @override
  String get unreadLabel => '未読';

  @override
  String get csvType => '種類';

  @override
  String get csvCurrency => '通貨';

  @override
  String get importBadDate => '日付を読み取れませんでした';

  @override
  String get importBadAmount => '金額を読み取れませんでした';

  @override
  String get importZeroAmount => '金額が0です';

  @override
  String get importAmountTooLarge => '金額が大きすぎます';

  @override
  String get importEmptyFile => 'ファイルが空です。';

  @override
  String get importFileTooLarge => 'ファイルが大きすぎます（最大10 MB）。小さいファイルに分割してください。';

  @override
  String get importNoData => 'ファイルにデータがありません。';

  @override
  String get importBadEncoding =>
      'このファイルの文字を読み取れませんでした。.xlsxまたは「CSV UTF-8」で保存し直してください。';

  @override
  String get importOldExcel =>
      '古いExcelファイル（.xls）とパスワード付きのファイルは読み取れません。Excelで開き、.xlsxまたは.csvで保存してください。';

  @override
  String get importBadExcel => 'このExcelファイルを読み取れませんでした。Excelで開いて保存し直してください。';

  @override
  String get importExcelTooLarge => 'Excelファイルが大きすぎます。小さいファイルに分割してください。';

  @override
  String get importExcelNoData => 'Excelファイルにデータがありません。';

  @override
  String importColumn(int number) {
    return '列 $number';
  }

  @override
  String get uncategorized => '未分類';

  @override
  String get importBalanceNote => '取り込んだファイルの残高補正';

  @override
  String importWrongCurrency(String from, String to) {
    return '$fromは$toのウォレットに取り込めません';
  }

  @override
  String get categoryInUse => 'このカテゴリは使用中のため削除できません。代わりに非表示にできます。';

  @override
  String get categoryPendingSync =>
      'このカテゴリにはまだアップロードされていない取引があります。接続を確認して、もう一度お試しください。';

  @override
  String get googleNotConfigured => 'Web版ではGoogleログインが設定されていません。';

  @override
  String get googleNoToken => 'Googleで本人確認ができませんでした。もう一度お試しください。';

  @override
  String get reminderNotFound => 'リマインダーが見つかりません。';

  @override
  String get recurringNeedsWallet => '定期取引のウォレットを選択してください。';

  @override
  String get recurringNotFound => '定期取引が見つかりません。';

  @override
  String get walletNotFound => 'このウォレットはこの端末にありません。';

  @override
  String get budgetNotFound => 'この予算はこの端末にありません。';

  @override
  String get perkWallets => 'ウォレット';

  @override
  String get perkDevices => 'デバイス';

  @override
  String get perkCategories => '自分の支出カテゴリを作成';

  @override
  String get perkAi => 'レシートの読み取りとAIアシスタント';

  @override
  String get upgradeToPremium => 'Premiumにアップグレード';

  @override
  String get premiumPlan => 'Premiumプラン';

  @override
  String get purchaseFailed => '購入を完了できませんでした。請求されていない場合は、もう一度お試しください。';

  @override
  String get purchasePending => 'Google Playでお支払いの完了を待っています。完了するとプランが有効になります。';

  @override
  String get purchaseNotConfirmed =>
      'サーバーに接続できません。お支払い済みの場合は、オンラインに戻るとプランが有効になります。';

  @override
  String get noPurchaseToRestore => 'このGoogleアカウントで購入したプランは見つかりませんでした。';

  @override
  String get subscribePlan => '登録する';

  @override
  String pricePerMonth(String price) {
    return '月額 $price';
  }

  @override
  String pricePerYear(String price) {
    return '年額 $price';
  }

  @override
  String get planAutoRenews =>
      'プランは解約するまでGoogle Playで自動更新されます。Google Playでいつでも解約できます。';

  @override
  String get restorePurchase => '購入を復元';

  @override
  String get manageInGooglePlay => 'Google Playでプランを管理';

  @override
  String get changePlan => 'プランを変更';

  @override
  String get changePlanNote =>
      '新しいプランの料金はすぐに Google Play で請求され、現在のプランの残り期間が加算されます。現在のプランは更新されなくなります。';

  @override
  String get planOnOtherGoogleAccount =>
      '現在のプランはこの Google アカウントにありません。購入時の Google アカウントに切り替えて、もう一度お試しください。';

  @override
  String get deleteAccountKeepsPlan =>
      'アカウントを削除してもGoogle Playのプランは解約されません。今後請求されないよう、先にGoogle Playで解約してください。';
}
