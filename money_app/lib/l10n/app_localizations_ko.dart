// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => '다시 오신 것을 환영합니다';

  @override
  String get loginCreateAccount => '새 계정 만들기';

  @override
  String get loginSubtitleLogin => '로그인하여 재정을 관리하세요';

  @override
  String get loginSubtitleRegister => '가입하고 시작하세요';

  @override
  String get fullName => '이름';

  @override
  String get pleaseEnterFullName => '이름을 입력하세요';

  @override
  String get email => '이메일';

  @override
  String get pleaseEnterEmail => '이메일을 입력하세요';

  @override
  String get pleaseEnterValidEmail => '올바른 이메일을 입력하세요';

  @override
  String get password => '비밀번호';

  @override
  String get pleaseEnterPassword => '비밀번호를 입력하세요';

  @override
  String get passwordTooShort => '비밀번호는 6자 이상이어야 합니다';

  @override
  String get login => '로그인';

  @override
  String get createAccount => '계정 만들기';

  @override
  String get or => '또는';

  @override
  String get continueWithGoogle => 'Google로 계속하기';

  @override
  String get noAccountYetRegister => '계정이 없으신가요? 가입하기';

  @override
  String get alreadyHaveAccountLogin => '이미 계정이 있으신가요? 로그인';

  @override
  String get language => '언어';

  @override
  String get chooseLanguage => '언어 선택';

  @override
  String get chooseWallet => '지갑 선택';

  @override
  String get noWalletsYetCreateOne => '아직 지갑이 없습니다. 먼저 만들어 주세요!';

  @override
  String get note => '메모';

  @override
  String get enterNote => '메모 입력';

  @override
  String get chooseCategory => '카테고리 선택';

  @override
  String get tabExpense => '지출';

  @override
  String get tabIncome => '수입';

  @override
  String get tabDebt => '대여/차입';

  @override
  String get otherGroup => '기타';

  @override
  String get noCategoriesForThisType => '이 유형의 카테고리가 아직 없습니다';

  @override
  String noCategoriesMatching(String keyword) {
    return '“$keyword”에 맞는 카테고리가 없습니다';
  }

  @override
  String get search => '검색';

  @override
  String get account => '계정';

  @override
  String get reload => '새로고침';

  @override
  String get manageAccount => '계정 관리';

  @override
  String get savingsGoals => '저축 목표';

  @override
  String get reminders => '알림';

  @override
  String get loggedInDevices => '로그인된 기기';

  @override
  String get changePassword => '비밀번호 변경';

  @override
  String get theme => '테마';

  @override
  String get themeLight => '라이트';

  @override
  String get support => '지원';

  @override
  String get aboutUs => '앱 정보';

  @override
  String get logout => '로그아웃';

  @override
  String appVersion(String version) {
    return '버전 $version';
  }

  @override
  String get defaultUserName => '사용자';

  @override
  String get freeAccountUpgrade => '무료 계정';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · $until까지';
  }

  @override
  String get myWallets => '내 지갑';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지갑 $count개',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => '계정 정보';

  @override
  String fullNameValue(String name) {
    return '이름: $name';
  }

  @override
  String emailValue(String email) {
    return '이메일: $email';
  }

  @override
  String get close => '닫기';

  @override
  String get currentPassword => '현재 비밀번호';

  @override
  String get newPasswordMinLength => '새 비밀번호(6자 이상)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      '변경 후 로그인된 다른 기기를 로그아웃할지 선택할 수 있습니다.';

  @override
  String get logoutAllDevicesTitle => '다른 기기를 로그아웃할까요?';

  @override
  String get logoutAllDevicesQuestion => '현재 로그인된 다른 모든 기기에서 로그아웃할까요?';

  @override
  String get keepAllDevicesLoggedIn => '아니요, 유지할게요';

  @override
  String get logoutAllDevicesConfirm => '모두 로그아웃';

  @override
  String get cancel => '취소';

  @override
  String get change => '변경';

  @override
  String get logoutConfirmMessage => '이 기기에서 로그아웃할까요?';

  @override
  String get registerTitle => '가입하기';

  @override
  String get confirmPassword => '비밀번호 확인';

  @override
  String get pleaseConfirmPassword => '비밀번호를 한 번 더 입력하세요';

  @override
  String get passwordsDoNotMatch => '비밀번호가 일치하지 않습니다';

  @override
  String get navOverview => '개요';

  @override
  String get navTransactions => '거래';

  @override
  String get navBudget => '예산';

  @override
  String get navTransactionSingular => '거래';

  @override
  String get transfer => '이체';

  @override
  String get recurringShort => '반복';

  @override
  String get addNew => '새로 추가';

  @override
  String get couldNotLoadOverview => '개요 데이터를 불러오지 못했습니다';

  @override
  String get retry => '다시 시도';

  @override
  String get totalBalance => '총 잔액';

  @override
  String totalBalanceExcluding(int count) {
    return '총 잔액(숨긴 지갑 $count개 제외)';
  }

  @override
  String get totalBalanceHelpText => '모든 지갑의 총 잔액입니다.';

  @override
  String viewAllCount(int count) {
    return '모두 보기($count)';
  }

  @override
  String get noWalletsYet => '아직 지갑이 없습니다';

  @override
  String get notEnoughDataThisMonth => '이번 달을 분석할 데이터가 부족합니다';

  @override
  String get totalExpense => '총 지출';

  @override
  String totalSpentValue(String amount) {
    return '총 지출: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return '$year년 $month월';
  }

  @override
  String get average => '평균';

  @override
  String perDayValue(String amount) {
    return '$amount/일';
  }

  @override
  String get viewDetails => '자세히 보기';

  @override
  String get noPreviousMonthToCompare => '비교할 지난달이 없습니다';

  @override
  String percentVsLastMonth(String percent) {
    return '지난달 대비 $percent%';
  }

  @override
  String get spendingInsight => '이번 달 인사이트';

  @override
  String get previousPeriod => '이전 기간';

  @override
  String get nextPeriod => '다음 기간';

  @override
  String get choosePeriod => '기간 선택';

  @override
  String get spendingInsightHelpText =>
      '이번 달 가장 많이 지출한 카테고리, 하루 평균 지출, 지난달과의 비교입니다.';

  @override
  String get reportThisMonth => '이번 달 보고서';

  @override
  String reportForMonth(int month, int year) {
    return '$year년 $month월 보고서';
  }

  @override
  String get viewReport => '보고서 보기';

  @override
  String get totalSpentLabel => '총 지출';

  @override
  String get totalIncome => '총 수입';

  @override
  String get reportPageTitle => '보고서';

  @override
  String get netIncomeLabel => '순수입';

  @override
  String get viewDetailsAction => '자세히 보기';

  @override
  String get netIncomeDetailTitle => '순수입 상세';

  @override
  String get expenseDetailTitle => '지출 상세';

  @override
  String get incomeDetailTitle => '수입 상세';

  @override
  String reportExcludedNote(int count) {
    return '잔액에는 합계에서 제외한 지갑 $count개가 포함되지 않습니다. 수입과 지출은 모든 지갑을 포함합니다.';
  }

  @override
  String get incomeShortLabel => '수입';

  @override
  String get expenseShortLabel => '지출';

  @override
  String get reportByGroupLabel => '그룹별 보고서';

  @override
  String get viewGroupReportAction => '그룹별 보고서 보기';

  @override
  String get debtLabel => '대여/차입';

  @override
  String get lendLabel => '대여/차입';

  @override
  String get otherShortLabel => '기타';

  @override
  String get chooseWalletScopeTitle => '범위 선택';

  @override
  String get reportHelpMessage =>
      '위에서 선택한 기간과 지갑 범위에 대해 이 기기에 기록된 거래를 집계한 값입니다. 지갑의 실제 잔액이 바뀌므로 빌린 돈은 수입으로, 갚은 돈과 빌려준 돈은 지출로 계산합니다.';

  @override
  String get noDataForPeriod => '이 기간에 기록된 거래가 없습니다';

  @override
  String get chooseGroupLabel => '그룹 선택';

  @override
  String get chooseGroupToViewReport => '그룹을 선택하면 보고서가 표시됩니다';

  @override
  String get dailyAverageLabel => '하루 평균';

  @override
  String get compareToThreeMonthsAvgLabel => '3개월 평균과 비교';

  @override
  String get showAction => '표시';

  @override
  String get hideAction => '숨기기';

  @override
  String get detailsTabLabel => '상세';

  @override
  String get trendTabLabel => '추이';

  @override
  String get transactionListLink => '거래 목록';

  @override
  String get overspent => '초과 지출';

  @override
  String get remainingThisMonth => '이번 달 남은 금액';

  @override
  String get noIncomeRecordedThisMonth => '이번 달 기록된 수입이 없습니다';

  @override
  String percentOfIncomeSpent(String percent) {
    return '수입의 $percent% 지출';
  }

  @override
  String get quickActions => '빠른 작업';

  @override
  String get goals => '목표';

  @override
  String get proPlan => 'Pro 요금제';

  @override
  String get recentTransactions => '최근 거래';

  @override
  String get viewAll => '모두 보기';

  @override
  String get noTransactionsYet => '아직 거래가 없습니다';

  @override
  String get topSpending => '지출 상위';

  @override
  String get noExpensesThisMonth => '이번 달 기록된 지출이 없습니다';

  @override
  String get countedTowardTotal => '합계에 포함';

  @override
  String get notCountedTowardTotal => '합계에 미포함';

  @override
  String get done => '완료';

  @override
  String get edit => '편집';

  @override
  String get grandTotal => '전체 합계';

  @override
  String get grandTotalHelpText =>
      '합계에 포함된 지갑의 총 잔액이며, 제외로 표시한 지갑은 빠집니다. 앱은 환율을 변환하지 않으므로 외화 지갑은 따로 표시됩니다.';

  @override
  String get addWallet => '지갑 추가';

  @override
  String get linkService => '서비스 연결';

  @override
  String deleteWalletTitle(String name) {
    return '“$name” 항목을 삭제할까요?';
  }

  @override
  String get deleteWalletMessage =>
      '이 지갑의 모든 거래가 함께 삭제되며 복원할 수 없습니다. 다른 지갑으로 이미 보낸 이체는 그대로 남습니다.';

  @override
  String get delete => '삭제';

  @override
  String get addWalletTitle => '지갑 추가';

  @override
  String get chooseWalletType => '지갑 유형 선택';

  @override
  String get walletTypeCash => '현금';

  @override
  String get walletTypeCashSubtitle => '보유 현금';

  @override
  String get walletTypeBank => '은행';

  @override
  String get walletTypeBankSubtitle => '은행 계좌, ATM 카드';

  @override
  String get walletTypeEWallet => '전자지갑';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => '저축 지갑';

  @override
  String get walletTypeSavingsSubtitle => '저축한 돈';

  @override
  String get later => '나중에';

  @override
  String get currencyLabel => '통화';

  @override
  String get currencyListLoadError => '통화 목록을 불러오지 못했습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get linkedBank => '연결된 은행';

  @override
  String get notLinked => '연결 안 됨';

  @override
  String get noNoteYet => '아직 메모가 없습니다';

  @override
  String get excludeFromTotal => '합계에서 제외';

  @override
  String get excludeFromTotalHelpText => '홈 화면의 총 잔액에서 이 지갑을 제외합니다';

  @override
  String get action => '작업';

  @override
  String get transferToAnotherWallet => '다른 지갑으로 이체';

  @override
  String get deleteWallet => '지갑 삭제';

  @override
  String get currencyVnd => '베트남 동';

  @override
  String get currencyUsd => '미국 달러';

  @override
  String get currencyEur => '유로';

  @override
  String get couldNotLoadGoals => '목표를 불러오지 못했습니다';

  @override
  String get addGoal => '목표 추가';

  @override
  String get noGoalsYet => '아직 목표가 없습니다';

  @override
  String get goalExplanation =>
      '목표는 목표 금액을 정해 둔 저축 지갑입니다. 돈을 넣으면 진행률이 자동으로 올라가며 따로 할 일은 없습니다.';

  @override
  String get createGoal => '목표 만들기';

  @override
  String get goalReached => '목표 달성 🎉';

  @override
  String goalStillNeeds(String amount) {
    return '$amount 더 필요';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 지남';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 남음';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return '매월 $amount 필요';
  }

  @override
  String get goalStatusCompleted => '완료됨';

  @override
  String get goalStatusOverdue => '기한 지남';

  @override
  String get goalStatusInProgress => '진행 중';

  @override
  String get editWallet => '지갑 편집';

  @override
  String addWalletTypeTitle(String type) {
    return '$type 추가';
  }

  @override
  String get walletName => '지갑 이름';

  @override
  String get walletNameHint => '예: 현금';

  @override
  String get currentAmount => '현재 금액';

  @override
  String get initialBalance => '초기 잔액';

  @override
  String get chooseBank => '은행 선택';

  @override
  String get goalTarget => '목표';

  @override
  String get endDate => '종료일';

  @override
  String get noDeadlineSet => '기한 없음';

  @override
  String get excludeFromTotalHelpTextShort => '총 잔액에서 이 지갑 제외';

  @override
  String get save => '저장';

  @override
  String get keypadDone => '완료';

  @override
  String get needAtLeastTwoWallets => '이체하려면 지갑이 2개 이상 필요합니다.\n먼저 다른 지갑을 만드세요.';

  @override
  String get fromWallet => '보내는 지갑';

  @override
  String get transferFromWalletTitle => '이체할 지갑';

  @override
  String get toWallet => '받는 지갑';

  @override
  String get transferToWalletTitle => '이체받을 지갑';

  @override
  String get transferAmount => '이체 금액';

  @override
  String get receivedAmount => '받은 금액';

  @override
  String differentCurrencyWarning(String from, String to) {
    return '두 지갑의 통화가 다르므로($from → $to) 실제로 받은 금액을 입력해야 합니다.';
  }

  @override
  String get transferDate => '이체 날짜';

  @override
  String get afterTransfer => '이체 후';

  @override
  String get balanceAdjustmentTitle => '잔액 조정';

  @override
  String get currentBalanceLabel => '현재 잔액';

  @override
  String get actualBalanceLabel => '실제 잔액';

  @override
  String get chooseWalletToAdjustTitle => '조정할 지갑 선택';

  @override
  String get balanceAlreadyMatchesMessage => '잔액이 이미 일치하여 조정할 필요가 없습니다.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return '잔액이 $amount 늘어납니다';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return '잔액이 $amount 줄어듭니다';
  }

  @override
  String get balanceAdjustmentSavedLog => '잔액을 조정했습니다';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return '잔액을 조정하지 못했습니다: $message';
  }

  @override
  String get duplicate => '복제';

  @override
  String get deleteTransactionAction => '거래 삭제';

  @override
  String get deleteTransferConfirmMessage => '이 이체를 삭제할까요? 두 지갑의 기록이 모두 삭제됩니다.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '“$title” 거래를 삭제할까요? 지갑 잔액이 다시 계산됩니다.';
  }

  @override
  String get editTransaction => '거래 편집';

  @override
  String get addTransaction => '거래 추가';

  @override
  String get chooseAccount => '계좌 선택';

  @override
  String get amount => '금액';

  @override
  String get category => '카테고리';

  @override
  String get allWallets => '모든 지갑';

  @override
  String get selectedWalletFallback => '선택한 지갑';

  @override
  String get searchTransactionsTooltip => '거래 검색';

  @override
  String get searchByNameNoteCategoryHint => '이름, 메모, 카테고리로 검색';

  @override
  String get closeSearchTooltip => '검색 닫기';

  @override
  String get optionsTooltip => '옵션';

  @override
  String get fromDate => '시작 날짜';

  @override
  String get toDate => '종료 날짜';

  @override
  String get moneyIn => '들어온 돈';

  @override
  String get moneyOut => '나간 돈';

  @override
  String get walletTransferRow => '지갑 간 이체';

  @override
  String get transferMovedInsideTooltip =>
      '내 지갑 사이에서 옮긴 돈입니다.\n수입이나 지출이 아니므로 위 두 줄에 포함되지 않습니다.';

  @override
  String get transferFromOtherWalletTooltip =>
      '내 다른 지갑에서 이체된 돈입니다.\n수입이나 지출이 아니므로 위 두 줄에 포함되지 않습니다.';

  @override
  String get balanceAdjustmentRow => '잔액 조정';

  @override
  String get balanceAdjustmentTooltip =>
      '지갑 잔액을 실제 금액에 맞게 조정했습니다.\n수입이나 지출이 아니므로 위 두 줄에 포함되지 않습니다.';

  @override
  String get viewByGroupMenuItem => '그룹별 보기';

  @override
  String get bulkDeleteMenuItem => '여러 거래 삭제';

  @override
  String get adjustBalanceMenuItem => '잔액 조정';

  @override
  String get syncWalletMenuItem => '지갑 동기화';

  @override
  String get syncWalletSuccessLog => '동기화했습니다';

  @override
  String syncWalletFailedLog(String message) {
    return '동기화 실패: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return '$count개 선택됨';
  }

  @override
  String get cancelSelectionTooltip => '선택 취소';

  @override
  String get deleteSelectedAction => '삭제';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$_temp0을 삭제할까요?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      '지갑 잔액이 다시 계산됩니다. 선택한 이체는 상대 지갑의 기록도 함께 삭제됩니다.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return '거래 $total건 중 $failed건을 삭제하지 못했습니다: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$_temp0을 삭제했습니다';
  }

  @override
  String get selectModeEnterTooltip => '여러 개 선택';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return '불러온 거래 중 “$keyword”에 맞는 항목이 없습니다';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return '불러온 거래 중 $count건이 “$keyword”에 맞습니다';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return '$currency 거래만 집계합니다. $walletNames 지갑은 여기에 더하지 않습니다.';
  }

  @override
  String balanceOfWallet(String name) {
    return '$name 잔액';
  }

  @override
  String get balanceLabel => '잔액';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '숨긴 지갑 $count개',
    );
    return '잔액($_temp0 포함)';
  }

  @override
  String get couldNotLoadTransactions => '거래를 불러오지 못했습니다';

  @override
  String noTransactionsInPeriod(String period) {
    return '“$period”에 거래가 없습니다';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return '“$keyword”에 맞는 거래가 없습니다';
  }

  @override
  String transferToWalletName(String name) {
    return '받는 곳: $name';
  }

  @override
  String transferFromWalletName(String name) {
    return '보낸 곳: $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return '거래 $count건을 모두 표시했습니다';
  }

  @override
  String get noWalletsShort => '아직 지갑이 없습니다';

  @override
  String get allWalletsSubtitle => '내 모든 지갑의 거래를 함께 보기';

  @override
  String get budgetTitle => '예산';

  @override
  String get previousMonth => '이전 달';

  @override
  String get nextMonth => '다음 달';

  @override
  String monthSlashYear(int month, int year) {
    return '$year년 $month월';
  }

  @override
  String get couldNotLoadBudgets => '예산을 불러오지 못했습니다';

  @override
  String get noBudgetsYet => '아직 예산이 없습니다';

  @override
  String get createBudgetToTrackSpending => '예산을 만들어 지출을 관리하세요';

  @override
  String get createBudget => '예산 만들기';

  @override
  String get spentLabel => '지출';

  @override
  String get overLimit => '초과';

  @override
  String get remaining => '남음';

  @override
  String get deleteBudgetTitle => '예산 삭제';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return '“$name” 한도를 삭제할까요?';
  }

  @override
  String get overallTotal => '전체 합계';

  @override
  String get editBudget => '예산 편집';

  @override
  String get addBudget => '예산 추가';

  @override
  String get lockedFieldsNote =>
      '카테고리와 적용 기간은 만든 후에 바꿀 수 없습니다. 바꾸려면 이 예산을 삭제하고 새로 만드세요.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return '$range 기간에는 이미 전체 예산이 있습니다. 새로 만들지 말고 기존 예산을 편집하세요.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return '$category 카테고리의 예산이 이미 $range 기간과 겹칩니다.';
  }

  @override
  String get budgetCalculationTitle => '예산 계산 방법';

  @override
  String get budgetCalculationExplanation =>
      '지출 금액에는 해당 기간 내, 같은 통화 지갑의 지출 거래만 포함됩니다. 다음 기간으로 미리 기록한 거래는 아직 포함되지 않습니다. 카테고리마다 기간당 예산 하나만 만들 수 있고 기간은 겹칠 수 없습니다.';

  @override
  String get periodTypeLabel => '기간 유형';

  @override
  String get choosePeriodType => '기간 유형 선택';

  @override
  String get periodTypeDay => '일';

  @override
  String get periodTypeWeek => '주';

  @override
  String get periodTypeMonth => '월';

  @override
  String get periodTypeQuarter => '분기';

  @override
  String get periodTypeYear => '년';

  @override
  String get periodTypeAll => '전체';

  @override
  String get periodTypeCustom => '직접 설정';

  @override
  String get timeRangeSheetTitle => '기간';

  @override
  String get periodAppliedLabel => '적용 기간';

  @override
  String get customStartDateLabel => '시작';

  @override
  String get customEndDateLabel => '종료';

  @override
  String get repeatBudgetLabel => '반복';

  @override
  String get repeatBudgetHelpText => '이 기간이 끝나면 같은 길이와 한도로 다음 기간이 자동으로 만들어집니다.';

  @override
  String get editRecurringTransactionTitle => '반복 거래 편집';

  @override
  String get recurringTransactionTitle => '반복 거래';

  @override
  String get descriptionLabel => '내용';

  @override
  String get walletLabel => '지갑';

  @override
  String get loadingEllipsis => '불러오는 중...';

  @override
  String get repeatLabel => '반복';

  @override
  String get startFrom => '시작일';

  @override
  String get endLabel => '종료일';

  @override
  String get noLimit => '제한 없음';

  @override
  String get dayOfMonthLabel => '매월 날짜';

  @override
  String followStartDate(int day) {
    return '시작일과 같음($day)';
  }

  @override
  String dayNumber(int day) {
    return '$day일';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' $day일';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, $amount($category)을(를) $wallet 지갑에 자동으로 기록합니다.';
  }

  @override
  String get couldNotLoadList => '목록을 불러오지 못했습니다';

  @override
  String get addRule => '규칙 추가';

  @override
  String get noRecurringTransactionsYet => '아직 반복 거래가 없습니다';

  @override
  String get recurringTransactionExplanation =>
      '월세, 급여, 구독처럼 반복되는 항목의 규칙을 만드세요. 날짜가 되면 앱이 거래를 자동으로 기록합니다.';

  @override
  String nextOccurrence(String date) {
    return '다음: $date';
  }

  @override
  String get paused => '일시중지됨';

  @override
  String get holdToDelete => '길게 눌러 삭제';

  @override
  String get deleteRuleTitle => '규칙 삭제';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '“$description” 규칙을 삭제할까요? 이미 만들어진 거래는 유지됩니다.';
  }

  @override
  String get editReminder => '알림 편집';

  @override
  String get newReminder => '새 알림';

  @override
  String get whatToRemind => '알림 내용';

  @override
  String get whatToRemindHint => '예: 월세 내기';

  @override
  String get reminderTypeLabel => '알림 유형';

  @override
  String get typeBill => '청구서';

  @override
  String get typeCustom => '직접 설정';

  @override
  String get reminderDateLabel => '알림 날짜';

  @override
  String get reminderTimeLabel => '알림 시간';

  @override
  String get relatedBudgetLabel => '관련 예산';

  @override
  String get relatedGoalLabel => '관련 목표';

  @override
  String get notAttached => '연결 안 함';

  @override
  String get reminderHintText => '오프라인 상태여도 알림 시간에 휴대전화에 알림이 표시됩니다.';

  @override
  String get noBudgetsToAttach => '아직 연결할 예산이 없습니다.';

  @override
  String get noGoalsToAttach => '아직 연결할 목표가 없습니다.';

  @override
  String get reminderHintWeb =>
      '웹 버전은 푸시 알림을 보낼 수 없으므로 알림 페이지에서 예정된 항목을 확인하세요. 제때 알림을 받으려면 휴대전화 앱을 사용하세요.';

  @override
  String get remindersTitle => '알림';

  @override
  String get couldNotLoadReminders => '알림을 불러오지 못했습니다';

  @override
  String sectionCount(String title, int count) {
    return '$title($count)';
  }

  @override
  String get toDoSection => '할 일';

  @override
  String get doneSection => '완료';

  @override
  String get addReminder => '알림 추가';

  @override
  String get noRemindersYet => '아직 알림이 없습니다';

  @override
  String get reminderListExplanation => '월세, 빚, 예산 점검처럼 기한이 있는 일을 기록해 놓치지 마세요.';

  @override
  String get unmark => '완료 표시 해제';

  @override
  String get markDone => '완료로 표시';

  @override
  String get holdToDeleteMultiline => '길게 눌러\n삭제';

  @override
  String dueNow(String time) {
    return '지금 할 일 — $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 지남 — $time';
  }

  @override
  String todayAt(String time) {
    return '오늘 $time';
  }

  @override
  String tomorrowAt(String time) {
    return '내일 $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 남음 — $time';
  }

  @override
  String get deleteReminderTitle => '알림 삭제';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '“$title” 항목을 삭제할까요?';
  }

  @override
  String get upgradePlanPageTitle => '요금제 업그레이드';

  @override
  String get upgradeAccountHeading => '계정 업그레이드';

  @override
  String get inUse => '사용 중';

  @override
  String expiresOn(String date) {
    return '$date 만료';
  }

  @override
  String get logoutDeviceTooltip => '이 기기 로그아웃';

  @override
  String get logoutDeviceTitle => '이 기기를 로그아웃할까요?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName 기기가 로그아웃되며 다시 로그인해야 합니다.\n\n데이터에는 영향이 없습니다. 지갑, 거래, 예산은 서버에 그대로 남아 있습니다.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return '기기 $used/$max대 사용 중';
  }

  @override
  String get deviceQuotaFullMessage =>
      '한도에 도달했습니다. 새 기기를 추가하기 전에 기기 하나를 로그아웃하세요.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '지갑을 $max개',
    );
    return '무료 요금제에서는 $_temp0까지 만들 수 있습니다. 더 만들려면 Premium이 필요합니다.';
  }

  @override
  String get freePlanCategoryLimit =>
      '무료 요금제에서는 지출 카테고리를 만들 수 없습니다. 기본 카테고리는 계속 사용할 수 있습니다.';

  @override
  String importNeedsPremiumCategory(String names) {
    return '무료 요금제에서는 지출 카테고리를 만들 수 없습니다. 다음 항목에 기본 카테고리를 선택하세요: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan => '최대 기기 수는 구독 요금제에 따라 다릅니다.';

  @override
  String get deviceCalculationTitle => '기기 계산 방법';

  @override
  String get deviceCalculationExplanation =>
      '같은 기기에서 여러 번 로그인해도 한 대로 계산합니다. 로그아웃하면 바로 자리가 비워집니다. 앱을 다시 설치하면 새 기기로 계산됩니다.';

  @override
  String get noDevicesRecordedYet => '아직 기록된 기기가 없습니다';

  @override
  String get pullToReloadHint => '아래로 당겨 새로고침하세요. 그래도 비어 있으면 다시 로그인해 보세요.';

  @override
  String get currentDeviceBadge => '이 기기';

  @override
  String lastActive(String label) {
    return '활동: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices대',
    );
    return '기기 한도($_temp0)에 도달했습니다';
  }

  @override
  String get chooseDeviceToLogoutHint => '로그아웃할 기기를 선택하면 이 기기에서 로그인됩니다.';

  @override
  String get phoneNumberLabel => '전화번호';

  @override
  String get phoneNumberHint => '예: 0912345678';

  @override
  String get dateOfBirthLabel => '생년월일';

  @override
  String get notSetYet => '설정 안 됨';

  @override
  String get addressLabel => '주소';

  @override
  String get addressHint => '예: 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => '다른 통화에서 변환';

  @override
  String get convertCurrencyTitle => '환율 변환';

  @override
  String get convertFromLabel => '시작';

  @override
  String get convertAmountHint => '금액 입력';

  @override
  String get applyAction => '적용';

  @override
  String get checkRateAction => '환율 확인';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return '$amount에서 참고 환율로 환산했습니다.';
  }

  @override
  String get convertHelperNote => '금액 입력을 돕는 참고용이며 잔액이나 합계에 자동으로 적용되지 않습니다.';

  @override
  String get insightWeekTitle => '이번 주와 지난주 비교';

  @override
  String get insightMonthTitle => '이번 달과 지난달 비교';

  @override
  String get thisWeekLabel => '이번 주';

  @override
  String get lastWeekLabel => '지난주';

  @override
  String get thisMonthLabel => '이번 달';

  @override
  String get noPreviousPeriodToCompare => '이전 기간의 데이터가 아직 없습니다';

  @override
  String get insightHelpText =>
      '연속된 두 기간의 들어온 돈과 나간 돈을 비교합니다. 참고용이며 잔액이나 저장된 합계에는 영향을 주지 않습니다.';

  @override
  String get settingsTitle => '설정';

  @override
  String get displaySection => '화면';

  @override
  String get systemSection => '시스템';

  @override
  String get databaseSection => '데이터베이스';

  @override
  String get firstDayOfWeekLabel => '한 주의 시작';

  @override
  String get weekdayMonday => '월요일';

  @override
  String get weekdaySunday => '일요일';

  @override
  String get moneyDisplayStyleLabel => '금액 표시 방식';

  @override
  String get moneyAbbreviateLabel => '큰 금액 줄여서 표시';

  @override
  String get moneyShowCurrencyUnitLabel => '통화 단위 표시';

  @override
  String get moneyAlwaysShowDecimalsSection => '소수점 항상 표시';

  @override
  String get moneyDecimalSeparatorSection => '소수점 기호';

  @override
  String get moneyNegativeStyleSection => '양수/음수 표시 방식';

  @override
  String get moneyNegativeStyleDefault => '기본 색상';

  @override
  String get moneyNegativeStyleSign => '+/- 기호 사용';

  @override
  String get moneyNegativeStyleParentheses => '( ) 괄호 사용';

  @override
  String get dateFormatLabel => '날짜 형식';

  @override
  String get overviewDisplayModeLabel => '개요 표시 방식';

  @override
  String get chooseOverviewDisplayMode => '표시 방식 선택';

  @override
  String get overviewModeMoneyInOut => '들어온 돈/나간 돈';

  @override
  String get overviewModeBalance => '기초/기말 잔액';

  @override
  String get openingBalanceLabel => '기초 잔액';

  @override
  String get closingBalanceLabel => '기말 잔액';

  @override
  String get todayAllowance => '오늘 쓸 수 있는 금액';

  @override
  String get todayAllowanceOver => '이번 달 예산 초과';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '월간 예산 기준, $_temp0 남음';
  }

  @override
  String get monthlyLimitTitle => '월간 한도';

  @override
  String periodLimitTitle(String period) {
    return '한도 $period개';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 남음, 하루 $amount';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 남음';
  }

  @override
  String get budgetGroupMonthly => '매월';

  @override
  String get budgetGroupOther => '다른 기간';

  @override
  String budgetOverBy(String amount) {
    return '$amount 초과';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount 남음';
  }

  @override
  String budgetLimitOf(String amount) {
    return '한도 $amount';
  }

  @override
  String get budgetProjected => '예상';

  @override
  String get noBudgetsForFilter => '이 기간 유형의 예산이 없습니다';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return '$name 예산이 $left 남았고, 이 거래 후에는 $after 남습니다';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return '$name 예산이 $left 남았고, 이 거래로 $over 초과됩니다';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return '$name 예산을 이미 $over 초과했습니다';
  }

  @override
  String get filterAll => '전체';

  @override
  String get filterExpense => '지출';

  @override
  String get filterIncome => '수입';

  @override
  String get filterDebt => '대여/차입';

  @override
  String get filterTransfer => '이체';

  @override
  String get noTransactionsOfType => '이 기간에 이 유형의 거래가 없습니다';

  @override
  String get moneyDifference => '차액';

  @override
  String get otherCategory => '기타';

  @override
  String get accountGroupMoney => '내 돈';

  @override
  String get accountGroupSecurity => '보안 및 설정';

  @override
  String get freePlanShort => '무료';

  @override
  String get yesterdayShort => '어제';

  @override
  String get todayShort => '오늘';

  @override
  String get themeDark => '다크';

  @override
  String get themeSystem => '시스템';

  @override
  String get forgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get forgotPasswordTitle => '비밀번호 찾기';

  @override
  String get forgotPasswordIntro =>
      '가입할 때 사용한 이메일을 입력하세요. 새 비밀번호를 설정할 수 있는 링크를 보내 드립니다.';

  @override
  String get sendResetLink => '링크 보내기';

  @override
  String get backToLogin => '로그인으로 돌아가기';

  @override
  String get resendResetLink => '받지 못하셨나요? 다시 보내기';

  @override
  String get resetLinkSentTitle => '받은편지함을 확인하세요';

  @override
  String resetLinkSentMessage(String email) {
    return '$email 계정이 등록되어 있으면 몇 분 안에 재설정 링크가 도착합니다. 스팸함도 확인하세요.';
  }

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteForever => '영구 삭제';

  @override
  String get deleteAccountWarningTitle => '되돌릴 수 없습니다';

  @override
  String get deleteAccountWarning =>
      '모든 지갑, 거래, 예산, 목표, 알림과 현재 요금제가 서버와 이 기기에서 삭제됩니다. 사본이 필요하면 먼저 CSV로 내보내세요.';

  @override
  String get deleteAccountPasswordHint => '확인을 위해 비밀번호를 입력하세요';

  @override
  String get deleteAccountGoogleHint => 'Google로 가입해 비밀번호가 없으신가요?';

  @override
  String get confirmWithGoogle => 'Google로 확인';

  @override
  String get deleteAccountConfirmTitle => '이 계정을 삭제할까요?';

  @override
  String get deleteAccountConfirmMessage => '모든 데이터가 즉시 삭제되며 복구할 수 없습니다.';

  @override
  String get newCategory => '새 카테고리';

  @override
  String get parentCategoryLabel => '상위 카테고리';

  @override
  String get noParentCategory => '없음';

  @override
  String get futureTransactionHint => '예정됨: 잔액은 이 날짜가 되어야 바뀝니다.';

  @override
  String budgetIncludesChildren(String names) {
    return '하위 카테고리 지출 포함: $names';
  }

  @override
  String get addCategory => '카테고리 추가';

  @override
  String get editCategory => '카테고리 편집';

  @override
  String get categoryNameHint => '카테고리 이름';

  @override
  String get categoryGroupLabel => '그룹';

  @override
  String get chooseCategoryGroup => '그룹 선택';

  @override
  String get chooseIcon => '아이콘 선택';

  @override
  String get iconGroupFamily => '가족';

  @override
  String get iconGroupMoney => '돈';

  @override
  String get iconLabel => '아이콘';

  @override
  String get myCategoriesSection => '내가 만든 항목';

  @override
  String get systemCategoriesSection => '기본 제공';

  @override
  String get noCustomCategories => '만든 카테고리가 없습니다. 눌러서 추가하세요.';

  @override
  String get categoryHidden => '숨김';

  @override
  String get hideCategory => '숨기기';

  @override
  String get showCategory => '다시 표시';

  @override
  String deleteCategoryTitle(String name) {
    return '$name 카테고리를 삭제할까요?';
  }

  @override
  String get deleteCategoryMessage =>
      '거래와 예산에는 영향이 없습니다. 사용 중인 카테고리는 삭제할 수 없고 숨길 수만 있습니다.';

  @override
  String get accountGroupInfo => '정보';

  @override
  String get contactUs => '문의하기';

  @override
  String get registerAgreement =>
      '계정을 만들면 [이용약관]과 [개인정보 처리방침]에 동의하는 것으로 간주됩니다.';

  @override
  String get termsOfUse => '이용약관';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get openSourceLicenses => '오픈소스 라이선스';

  @override
  String get aboutDescription => '지출, 지갑, 예산, 저축 목표를 관리하세요.';

  @override
  String get faqCurrencyQ => 'USD 지갑이 왜 합계에 더해지지 않나요?';

  @override
  String get faqCurrencyA =>
      '통화별로 따로 계산하며 변환하지 않습니다. 환율은 매일 바뀌므로 합친 금액은 실제 잔액이 아닙니다.';

  @override
  String get faqFutureQ => '미래 거래도 예산에 포함되나요?';

  @override
  String get faqFutureA => '아직 아닙니다. 미리 기록한 거래는 해당 날짜가 되어야 지출로 계산됩니다.';

  @override
  String get faqAllowanceQ => '“오늘 쓸 수 있는 금액”은 어떻게 계산하나요?';

  @override
  String get faqAllowanceA =>
      '월간 예산의 남은 금액을 오늘을 포함한 남은 일수로 나눈 값입니다. 월간 예산이 없으면 표시되지 않습니다.';

  @override
  String get faqOfflineQ => '오프라인에서도 앱을 쓸 수 있나요?';

  @override
  String get faqOfflineA =>
      '지갑, 거래, 예산은 가능합니다. 다시 온라인이 되면 전송됩니다. 카테고리, 알림, 반복 거래는 연결이 필요합니다.';

  @override
  String get faqCategoryQ => '카테고리를 왜 삭제할 수 없나요?';

  @override
  String get faqCategoryA =>
      '거래, 예산, 반복 일정에 사용된 카테고리는 숨길 수만 있습니다. 선택 목록에는 더 이상 나오지 않지만 기록은 그대로 유지됩니다.';

  @override
  String get faqDeviceQ => '휴대전화를 바꾸면 데이터가 사라지나요?';

  @override
  String get faqDeviceA =>
      '아니요. 같은 계정으로 로그인하면 자동으로 다운로드됩니다. 오프라인에서 기록한 내용이 전송되도록 먼저 이전 휴대전화에서 온라인 상태로 앱을 여세요.';

  @override
  String get comingSoon => '출시 예정';

  @override
  String get plansComingSoonMessage =>
      '이 요금제는 아직 준비 중이라 구매할 수 없습니다. 무료 버전의 모든 기능은 평소대로 작동합니다.';

  @override
  String get transactionTypeLabel => '거래 유형';

  @override
  String get categoryTypeLabel => '카테고리 유형';

  @override
  String get clearFilter => '필터 해제';

  @override
  String get shareWallet => '지갑 공유';

  @override
  String get inviteByEmail => '이메일로 초대';

  @override
  String get shareWalletExplanation =>
      '초대받은 사람은 수락해야 지갑을 볼 수 있습니다. 수락하면 모든 거래와 내가 만든 카테고리 이름을 볼 수 있습니다. 지갑 편집, 삭제와 다른 사람 초대는 나만 할 수 있습니다.';

  @override
  String get shareWaiting => '수락 대기 중';

  @override
  String get permissionView => '보기만 가능';

  @override
  String get permissionWrite => '거래 추가 가능';

  @override
  String get permissionViewDescription => '잔액과 거래를 볼 수 있지만 아무것도 바꿀 수 없습니다.';

  @override
  String get permissionWriteDescription =>
      '거래를 추가하고 자신이 추가한 거래를 편집하거나 삭제할 수 있습니다.';

  @override
  String get removeMember => '지갑에서 내보내기';

  @override
  String get cancelInvitation => '초대 취소';

  @override
  String get shareEmptyTitle => '이 지갑은 아직 공유되지 않았습니다';

  @override
  String get shareEmptyHint => '이메일로 초대해 이 지갑을 함께 관리하세요.';

  @override
  String get inviteEmailHint => '초대할 사람의 이메일';

  @override
  String get inviteExplanation =>
      '상대방은 이메일을 받고, 이 이메일로 로그인하면 앱에서 초대를 볼 수 있습니다. 계정이 없으면 이 이메일로 가입한 후 볼 수 있습니다.';

  @override
  String get sendInvitation => '초대 보내기';

  @override
  String get walletInvitations => '지갑 초대';

  @override
  String get noInvitationsTitle => '초대가 없습니다';

  @override
  String get noInvitationsHint => '누군가 지갑 공유에 초대하면 여기에 표시됩니다.';

  @override
  String get declineInvitation => '거절';

  @override
  String get acceptInvitation => '수락';

  @override
  String get sharedWithMe => '공유받은 지갑';

  @override
  String get walletOwnerLabel => '소유자';

  @override
  String get yourPermissionLabel => '내 권한';

  @override
  String get leaveWallet => '이 지갑에서 나가기';

  @override
  String get readOnlyTransactionNote => '이 거래는 보기만 할 수 있습니다.';

  @override
  String changePermissionTo(String permission) {
    return '$permission(으)로 변경';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name님은 더 이상 이 지갑을 볼 수 없습니다. 추가한 거래는 유지됩니다.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return '$email에 보낸 초대는 더 이상 사용할 수 없습니다.';
  }

  @override
  String invitedBy(String name, String email) {
    return '$name($email)님이 초대함';
  }

  @override
  String invitationCount(int count) {
    return '$count개 대기 중';
  }

  @override
  String get walletEventsShared => '지갑을 함께 쓰는 사람은 그 지갑에 지정된 이벤트도 볼 수 있습니다.';

  @override
  String walletOfOwner(String name) {
    return '소유자: $name';
  }

  @override
  String recordedBy(String name) {
    return '작성자: $name';
  }

  @override
  String get recordedByMe => '내가 추가함';

  @override
  String get recorder => '추가한 사람';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return '$wallet 지갑을 더 이상 볼 수 없습니다. 내가 추가한 거래는 $owner님의 지갑에 남습니다.';
  }

  @override
  String get verifyEmail => '이메일 인증';

  @override
  String get emailNotVerified => '인증 안 됨';

  @override
  String get wrongEmailGoBack => '이메일이 틀렸나요? 돌아가서 수정하세요';

  @override
  String get verifyEmailReason => '지갑 초대는 이메일로 전송되므로 본인의 주소인지 확인해야 합니다.';

  @override
  String get verifyEmailToSeeInvitations => '초대를 보려면 이메일을 인증하세요';

  @override
  String verificationCodeSent(String email) {
    return '$email(으)로 6자리 코드를 보냈습니다. 15분 동안 유효합니다. 스팸함도 확인하세요.';
  }

  @override
  String get resendCode => '코드 다시 보내기';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds초 후 코드 다시 보내기';
  }

  @override
  String get confirmCode => '인증';

  @override
  String get appLock => '앱 잠금';

  @override
  String get appLockWithPin => 'PIN으로 잠금';

  @override
  String get appLockOn => '켜짐';

  @override
  String get appLockOff => '꺼짐';

  @override
  String get appLockExplain => '앱을 다시 열거나 30초 이상 떠나 있으면 잠깁니다. 로그아웃하면 잠금이 꺼집니다.';

  @override
  String get unlockWithBiometrics => '지문 또는 얼굴로 잠금 해제';

  @override
  String get biometricReason => '앱을 열려면 본인임을 확인하세요';

  @override
  String get changePin => 'PIN 변경';

  @override
  String get createPin => 'PIN 만들기';

  @override
  String get createPinHint => '나만 아는 숫자를 정하세요';

  @override
  String get repeatPin => 'PIN 다시 입력';

  @override
  String get repeatPinHint => '같은 숫자를 한 번 더 입력하세요';

  @override
  String get useFourDigitPin => '4자리 PIN 사용';

  @override
  String get useSixDigitPin => '6자리 PIN 사용';

  @override
  String get enterPin => 'PIN 입력';

  @override
  String get enterCurrentPin => '현재 PIN 입력';

  @override
  String get wrongPin => 'PIN이 틀렸습니다';

  @override
  String get pinMismatch => 'PIN이 일치하지 않습니다. 처음부터 다시 하세요.';

  @override
  String get pinTooEasy => '추측하기 너무 쉬운 PIN입니다. 다른 PIN을 정하세요.';

  @override
  String get pinErase => '한 자리 지우기';

  @override
  String get forgotPin => 'PIN을 잊음';

  @override
  String get forgotPinExplain =>
      '로그아웃됩니다. 다시 로그인하여 새 PIN을 설정하세요. 이 기기의 데이터는 유지됩니다.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds초',
    );
    return '잘못된 시도가 너무 많습니다. $_temp0 후에 다시 시도하세요.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$total자리 중 $count자리 입력됨';
  }

  @override
  String get debtBook => '대여/차입 장부';

  @override
  String get addDebt => '대여/차입 추가';

  @override
  String get debtOwedToMe => '받을 돈';

  @override
  String get debtIOwe => '갚을 돈';

  @override
  String get debtSettled => '정산 완료';

  @override
  String get debtTheyOweMe => '아직 받을 금액';

  @override
  String get debtIOweThem => '아직 갚을 금액';

  @override
  String get debtCollect => '받은 돈 기록';

  @override
  String get debtRepay => '갚은 돈 기록';

  @override
  String get debtSetReminder => '알림 설정';

  @override
  String get debtPerson => '빌린/빌려준 사람';

  @override
  String get debtPersonHint => '이름을 입력하세요';

  @override
  String debtSamePerson(String name) {
    return '대여/차입 장부에 있는 이름 사용: $name';
  }

  @override
  String get debtRename => '이름 변경 또는 합치기';

  @override
  String debtMergeWith(String target) {
    return '$target에 합치기';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return '$source의 이름을 $target(으)로 바꿀까요?';
  }

  @override
  String debtRenameNote(String source) {
    return '$source 이름으로 된 모든 대여와 상환에 새 이름이 적용됩니다.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return '$source 이름으로 된 모든 대여와 상환이 $target(으)로 옮겨집니다. 되돌릴 수 없으므로 같은 사람일 때만 합치세요.';
  }

  @override
  String get debtDueDate => '기한';

  @override
  String get debtNoDueDate => '기한 없음';

  @override
  String get debtClearDueDate => '기한 지우기';

  @override
  String get debtDueToday => '오늘까지';

  @override
  String get debtUnnamed => '이름 없음';

  @override
  String get debtUnnamedHint => '대여/차입 장부에 포함하려면 이름을 추가하세요';

  @override
  String get debtNotCountedYet => '예정, 아직 계산 안 됨';

  @override
  String get debtPersonEmpty => '남은 항목이 없습니다.';

  @override
  String get debtBookEmpty =>
      '아직 대여/차입 내역이 없습니다. 빌려주거나 빌린 돈을 이름과 함께 기록하면 앱이 남은 금액을 관리합니다.';

  @override
  String get debtBookExplain =>
      '남은 금액은 이름이 있는 대여/차입 거래로 계산합니다. 일부를 돌려받거나 갚으면 같은 이름으로 받은 돈이나 갚은 돈을 기록하세요. 이자는 별도의 수입이나 지출로 기록하세요.';

  @override
  String debtDueOn(String date) {
    return '기한 $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 지남',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이름 없는 대여/차입 $count건',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return '$name에게 받기: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return '$name에게 갚기: $amount';
  }

  @override
  String get quickEntry => '빠른 입력';

  @override
  String get quickEntryHint => '예: 커피 4500';

  @override
  String get quickEntryExamples =>
      '금액을 넣어 한 줄로 입력하면 앱이 카테고리를 골라 줍니다:\n• 점심 12000원 어제\n• 택시 8500 월요일\n• 민수에게 5만원 빌려줌';

  @override
  String get quickEntryNoAmount => '아직 금액이 없습니다';

  @override
  String get quickEntryEditMore => '더 편집';

  @override
  String get quickEntryDate => '날짜';

  @override
  String get importFile => 'CSV/Excel에서 가져오기';

  @override
  String get importIntro => '다른 앱이나 스프레드시트에서 거래를 가져옵니다.';

  @override
  String get importHelp =>
      '날짜 열과 금액 열이 있는 .xlsx 또는 .csv 파일을 사용하세요. 카테고리, 지갑, 메모 열이 있으면 함께 사용합니다.\n\n가져오기 전에 모두 확인할 수 있고, 직후에 실행 취소할 수 있습니다.';

  @override
  String get importChooseFile => '파일 선택';

  @override
  String get importOtherFile => '다른 파일 선택';

  @override
  String get importNeedWallet => '가져오기 전에 지갑을 하나 이상 만드세요.';

  @override
  String get importColumns => '파일의 열';

  @override
  String get importColumnsMissing => '날짜와 금액이 어느 열에 있는지 알려 주세요.';

  @override
  String get importColumnNone => '없음';

  @override
  String get importFieldDate => '날짜';

  @override
  String get importFieldAmount => '금액';

  @override
  String get importFieldMoneyIn => '들어온 돈';

  @override
  String get importFieldMoneyOut => '나간 돈';

  @override
  String get importFieldType => '유형(수입/지출)';

  @override
  String get importFieldCategory => '카테고리';

  @override
  String get importFieldWallet => '지갑';

  @override
  String get importFieldCurrency => '통화';

  @override
  String get importFieldNote => '메모';

  @override
  String get importFieldPerson => '빌린/빌려준 사람';

  @override
  String get importFieldDueDate => '기한';

  @override
  String get importWallets => '가져올 지갑';

  @override
  String get importWalletUnnamed => '모든 거래';

  @override
  String get importCategories => '아직 앱에 없는 카테고리';

  @override
  String get importCategoryUnnamed => '카테고리 미지정';

  @override
  String get importSimilarNames => '비슷한 이름';

  @override
  String get importSimilarNamesHelp =>
      '같은 사람이면 켜세요. 대여/차입 장부에서 두 사람으로 나뉘지 않습니다.';

  @override
  String importRecordAs(String name, String target) {
    return '$name 대신 $target 이름으로 기록';
  }

  @override
  String get importKeepBalance => '지갑 잔액 유지';

  @override
  String get importKeepBalanceHelp =>
      '지갑 잔액이 이미 맞으면 켜세요. 첫 거래 앞에 조정 항목 하나를 추가합니다. 비어 있는 새 지갑이면 끄세요.';

  @override
  String get importBalanceAfter => '가져온 후 잔액';

  @override
  String get importSample => '미리보기';

  @override
  String get importNothing => '가져올 새 거래가 없습니다.';

  @override
  String get importTransfersNote => '이체는 수입이나 지출이 아니라 잔액 조정으로 저장됩니다.';

  @override
  String get importUndo => '실행 취소';

  @override
  String get importUndone => '실행 취소했습니다. 새로 만든 카테고리는 유지됩니다.';

  @override
  String get importFinish => '완료';

  @override
  String get importNoGroup => '카테고리 그룹을 아직 불러오지 못했습니다. 인터넷에 연결하고 다시 시도하세요.';

  @override
  String importCategoryNew(String name) {
    return '“$name” 만들기';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 행',
    );
    return '$_temp0을 가져오지 못했습니다';
  }

  @override
  String importIssueLine(int line, String reason) {
    return '$line행: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '이미 장부에 있는 $_temp0을 건너뛰었습니다.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$_temp0 가져오기';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$_temp0을 가져왔습니다';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$_temp0, $from ~ $to';
  }

  @override
  String get events => '이벤트';

  @override
  String get eventAdd => '이벤트 추가';

  @override
  String get eventNew => '새 이벤트';

  @override
  String get eventEdit => '이벤트 편집';

  @override
  String get eventEmpty => '아직 이벤트가 없습니다';

  @override
  String get eventExplanation => '여행이나 결혼식처럼 한 행사의 수입과 지출을 묶어 비용을 확인하세요.';

  @override
  String get eventRunning => '진행 중';

  @override
  String get eventFinished => '종료됨';

  @override
  String get eventLoadFailed => '이벤트를 불러오지 못했습니다';

  @override
  String get eventName => '이벤트 이름';

  @override
  String get eventNameHint => '예: 다낭 여행';

  @override
  String get eventStart => '시작일';

  @override
  String get eventEnd => '종료일';

  @override
  String get eventNoEnd => '설정 안 됨';

  @override
  String get eventWallet => '지갑';

  @override
  String get eventAllWallets => '내 모든 지갑';

  @override
  String get eventEndBeforeStart => '종료일은 시작일보다 빠를 수 없습니다.';

  @override
  String eventFromDate(String date) {
    return '보낸 곳: $date';
  }

  @override
  String get eventSpent => '지출';

  @override
  String get eventReceived => '받음';

  @override
  String get eventNothingYet => '거래 없음';

  @override
  String get eventNoTransactions =>
      '아직 거래가 없습니다. 거래를 추가할 때 추가 정보에서 이 이벤트를 선택하거나, 여행 모드를 켜면 자동으로 선택됩니다.';

  @override
  String get eventNone => '이벤트 없음';

  @override
  String get eventChoose => '이벤트 선택';

  @override
  String get eventDeleteTitle => '이벤트 삭제';

  @override
  String eventDeleteMessage(String name) {
    return '“$name” 이벤트를 삭제할까요? 거래는 장부에 남습니다.';
  }

  @override
  String get travelMode => '여행 모드';

  @override
  String get travelModeHelp => '새 거래가 자동으로 이 이벤트에 들어갑니다. 이벤트가 끝나면 꺼집니다.';

  @override
  String get travelModeOn => '켜짐';

  @override
  String get moreDetails => '추가 정보';

  @override
  String get excludeFromReport => '보고서에서 제외';

  @override
  String get excludeFromReportHelp =>
      '지갑 잔액은 바뀌지만 수입, 지출, 예산, 보고서에는 포함되지 않습니다.';

  @override
  String get excludedIncomeRow => '보고서에서 제외된 수입';

  @override
  String get excludedExpenseRow => '보고서에서 제외된 지출';

  @override
  String get transferFee => '이체 수수료';

  @override
  String get transferFeeAdd => '수수료 추가';

  @override
  String get transferFeeHelp => '수수료는 보내는 지갑에 별도 지출로 기록됩니다.';

  @override
  String get transferFeeCategory => '수수료 카테고리';

  @override
  String get transferFeeNote => '이체 수수료';

  @override
  String suggestedCategory(String name) {
    return '추천: $name';
  }

  @override
  String get walletTypeCredit => '신용카드';

  @override
  String get walletTypeCreditSubtitle => '한도, 결제할 금액, 결제일 관리';

  @override
  String get creditLimit => '신용 한도';

  @override
  String get creditOwed => '결제할 금액';

  @override
  String get creditOwedAtStart => '시작 시 결제할 금액';

  @override
  String get creditOwedHelp =>
      '최근 명세서의 금액을 입력하세요. 카드 지출은 결제할 금액을 늘리고, 카드로 이체하면 상환됩니다.';

  @override
  String get creditAvailable => '사용 가능 한도';

  @override
  String get statementDay => '명세서 작성일';

  @override
  String get paymentDueDay => '결제일';

  @override
  String dayOfEveryMonth(int day) {
    return '매월 $day일';
  }

  @override
  String get dayOfMonthNote => '해당 날짜가 없는 달에는 그달의 마지막 날을 사용합니다.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 후',
      one: '내일',
      zero: '오늘',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 후 마감',
      one: '내일까지',
      zero: '오늘까지',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return '결제할 금액은 $amount입니다';
  }

  @override
  String get nextDueDate => '다음 결제일';

  @override
  String get payCredit => '카드 대금 갚기';

  @override
  String get archived => '보관됨';

  @override
  String get archiveWallet => '지갑 보관';

  @override
  String get unarchiveWallet => '이 지갑 다시 사용';

  @override
  String archiveWalletTitle(String name) {
    return '$name 지갑을 보관할까요?';
  }

  @override
  String get archiveWalletMessage =>
      '이 지갑은 선택 목록에서 빠지고 총 잔액에도 포함되지 않습니다. 지난 거래는 장부와 보고서에 남습니다.\n\n이 지갑의 반복 거래는 꺼집니다. 지갑을 다시 사용하면 직접 다시 켜야 합니다.';

  @override
  String get archivedWalletNote => '보관된 지갑이라 거래를 추가할 수 없습니다.';

  @override
  String get walletEditHint => '왼쪽 손잡이를 끌어 순서를 바꾸세요. 스위치를 끄면 지갑이 합계에서 제외됩니다.';

  @override
  String get walletCategories => '지갑 카테고리';

  @override
  String get walletCategoriesAll => '모든 카테고리 사용 중';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '카테고리 $count개',
    );
    return '$_temp0 꺼짐';
  }

  @override
  String get walletCategoriesHelp =>
      '끈 카테고리는 이 지갑에 거래를 추가할 때 더 이상 표시되지 않습니다. 지난 거래와 보고서는 바뀌지 않습니다.';

  @override
  String get turnAllOn => '모두 켜기';

  @override
  String get turnAllOff => '모두 끄기';

  @override
  String get categoryWallets => '사용하는 지갑';

  @override
  String get categoryWalletsHelp =>
      '지갑에서 끄면 그 지갑에 거래를 추가할 때 이 카테고리가 더 이상 표시되지 않습니다. 지난 거래와 보고서는 바뀌지 않습니다.';

  @override
  String get mergeCategory => '다른 카테고리로 병합';

  @override
  String get mergeAction => '병합';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '$source 카테고리를 $target 카테고리로 병합할까요?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$_temp0이 $target 카테고리로 이동합니다.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '하위 카테고리 $count개',
    );
    return '$_temp0가 $target 카테고리로 이동합니다.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '예산 $count개',
    );
    return '$_temp0가 $target 카테고리로 이동합니다.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '예산 $count개',
    );
    return '$target 카테고리에 이미 해당 기간의 예산이 있어 $_temp0가 삭제됩니다.';
  }

  @override
  String mergeFinalNote(String source) {
    return '$source 카테고리가 삭제됩니다. 되돌릴 수 없습니다.';
  }

  @override
  String get noMergeTarget => '병합할 수 있는 같은 유형의 카테고리가 없습니다.';

  @override
  String get sortCategories => '정렬';

  @override
  String get sortByName => '이름순';

  @override
  String get sortByFrequency => '많이 사용한 순';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $countString건',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => '하루 마감 잔액';

  @override
  String get viewMode => '보기 방식';

  @override
  String get viewByTransaction => '거래별';

  @override
  String get viewByCategory => '카테고리별';

  @override
  String get viewCalendar => '달력';

  @override
  String get calendarTitle => '거래 달력';

  @override
  String get calendarDayEmpty => '이 날에는 거래가 없습니다.';

  @override
  String calendarCurrencyNote(String currency) {
    return '날짜 칸에는 $currency만 표시됩니다. 날짜를 누르면 모든 거래를 볼 수 있습니다.';
  }

  @override
  String get advancedSearch => '상세 검색';

  @override
  String get searchResults => '검색 결과';

  @override
  String get searchResetFilters => '초기화';

  @override
  String get allCategoriesOption => '모든 카테고리';

  @override
  String get amountFrom => '최소 금액';

  @override
  String get amountTo => '최대 금액';

  @override
  String get anyDate => '제한 없음';

  @override
  String get amountRangeInvalid => '최소 금액은 최대 금액보다 클 수 없습니다.';

  @override
  String get searchNothingFound => '조건에 맞는 거래가 없습니다. 조건을 줄여 보세요.';

  @override
  String get searchTotalsNote =>
      '들어온 돈과 나간 돈에는 이체, 잔액 조정, 보고서에서 제외한 거래가 포함되지 않습니다.';

  @override
  String get duplicateTitle => '거래 복제';

  @override
  String get duplicateNotCopied => '사진과 기한은 복사되지 않습니다.';

  @override
  String get duplicateEditFirst => '저장 전에 편집';

  @override
  String get duplicateDone => '거래를 복제했습니다';

  @override
  String duplicateDoneOn(String date) {
    return '새 거래의 날짜는 $date입니다.';
  }

  @override
  String get viewAction => '보기';

  @override
  String get previousDay => '이전 날';

  @override
  String get nextDay => '다음 날';

  @override
  String get photos => '사진';

  @override
  String photosHelp(int max) {
    return '영수증, 청구서 등 사진 최대 $max장.';
  }

  @override
  String get addPhoto => '사진 추가';

  @override
  String get removePhoto => '사진 삭제';

  @override
  String get takePhoto => '사진 찍기';

  @override
  String get chooseFromLibrary => '보관함에서 선택';

  @override
  String get photoOpenFailed => '카메라나 사진 보관함을 열지 못했습니다. 기기 설정에서 앱 권한을 확인하세요.';

  @override
  String photoUnsupported(int size) {
    return '이 사진은 사용할 수 없습니다. $size MB 미만의 JPG, PNG, WebP를 선택하세요.';
  }

  @override
  String get photoLoadFailed => '사진을 불러오지 못함';

  @override
  String photoCounter(int index, int total) {
    return '사진 $index/$total';
  }

  @override
  String get budgetScopeTitle => '예산 대상';

  @override
  String get budgetScopeTotalHelp => '기간 내 모든 지출';

  @override
  String get budgetScopeCategoriesHelp => '하나의 한도를 공유하는 카테고리 하나 이상';

  @override
  String get remainingCategories => '나머지 카테고리';

  @override
  String get budgetScopeRemainingHelp => '같은 기간에 별도 예산이 없는 카테고리의 지출';

  @override
  String doneWithCount(int count) {
    return '완료($count)';
  }

  @override
  String includedInParent(String parent) {
    return '$parent에 포함됨';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return '$range 기간에 “$name” 예산이 이미 있습니다. 기존 예산을 편집하거나 다른 카테고리 또는 기간을 선택하세요.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names 외 $count개';
  }

  @override
  String get finishedBudgets => '종료된 예산';

  @override
  String get noFinishedBudgets => '아직 종료된 예산이 없습니다. 기간이 끝난 예산이 여기에 표시됩니다.';

  @override
  String get firstDayOfMonthLabel => '한 달의 시작일';

  @override
  String get firstDayOfMonthHelp =>
      '월급날을 선택하면 “이번 달”이 그날부터 다음 달 전날까지로 계산됩니다. 이 기기의 개요, 거래, 보고서, 새 예산에 적용됩니다. 기존 예산의 기간은 그대로 유지됩니다.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지난 $count개월 평균',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => '이전 달';

  @override
  String get byMemberTitle => '구성원별';

  @override
  String get byMemberMe => '나';

  @override
  String get bills => '청구서';

  @override
  String get billAdd => '청구서 추가';

  @override
  String get billEdit => '청구서 편집';

  @override
  String get billEmpty => '아직 청구서가 없습니다';

  @override
  String get billExplanation =>
      '전기, 수도, 인터넷, 학비... 청구서 기한이 되면 알려 드리며, 납부를 눌러야만 기록됩니다.';

  @override
  String get billOverdue => '기한 지남';

  @override
  String get billDueSoon => '7일 이내 납부';

  @override
  String get billLater => '예정';

  @override
  String get billFinished => '종료됨';

  @override
  String get billPay => '납부';

  @override
  String get billSkip => '이번 기간 건너뛰기';

  @override
  String billSkipTitle(String date) {
    return '$date 기간을 건너뛸까요?';
  }

  @override
  String get billSkipMessage => '청구서가 다음 기간으로 넘어가며 지출은 기록되지 않습니다.';

  @override
  String get billFinish => '청구서 종료';

  @override
  String get billResume => '청구서 재개';

  @override
  String get billDeleteTitle => '청구서를 삭제할까요?';

  @override
  String billDeleteMessage(String name) {
    return '“$name” 청구서를 삭제할까요? 이미 기록된 납부 내역은 거래에 남습니다.';
  }

  @override
  String billDueOn(String date, String when) {
    return '기한 $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일',
    );
    return '$_temp0 지남';
  }

  @override
  String billLastPaid(String date) {
    return '마지막으로 완료한 기간: $date';
  }

  @override
  String get billFirstDue => '첫 납부 기한';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '청구서 $count건',
    );
    return '납부할 $_temp0';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, $wallet에서 $amount($category)을(를) 납부하도록 알려 드립니다. 금액은 납부할 때마다 바꿀 수 있습니다.';
  }

  @override
  String billActionFailed(String message) {
    return '처리하지 못했습니다: $message';
  }

  @override
  String get exportFile => 'CSV/Excel로 내보내기';

  @override
  String get exportTitle => '거래 내보내기';

  @override
  String get exportRange => '기간';

  @override
  String get exportAllTime => '전체 기간';

  @override
  String get exportLastMonth => '지난달';

  @override
  String get exportThisYear => '올해';

  @override
  String get exportCustomRange => '직접 설정';

  @override
  String get exportType => '거래 유형';

  @override
  String get exportAllTypes => '전체';

  @override
  String get exportFormat => '형식';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래 $count건',
    );
    return '$_temp0을 내보냅니다.';
  }

  @override
  String get exportNothing => '선택한 조건에 맞는 거래가 없습니다.';

  @override
  String get exportTypeNote => '이체와 잔액 조정은 “전체”를 선택해야만 포함됩니다.';

  @override
  String get exportOfflineNote => '오프라인 상태이므로 파일에는 이 기기에 있는 데이터만 들어갑니다.';

  @override
  String get exportAction => '내보내기';

  @override
  String exportFailed(String message) {
    return '내보내지 못했습니다: $message';
  }

  @override
  String get widgetAdd => '거래 추가';

  @override
  String get agree => '동의';

  @override
  String get send => '보내기';

  @override
  String get skip => '건너뛰기';

  @override
  String get viewPlans => '요금제 보기';

  @override
  String get aiUnavailable => '이 기능을 사용할 수 없습니다. 연결을 확인하고 나중에 다시 시도하세요.';

  @override
  String get aiNeedsPremium => '영수증 스캔과 AI 도우미는 Premium 요금제가 필요합니다.';

  @override
  String get aiConsentTitle => 'AI 서비스로 데이터 전송';

  @override
  String get aiConsentBody =>
      '이 기능을 사용하면 스캔한 영수증 사진, 질문, 장부의 관련 정보(금액, 카테고리, 메모, 지갑 이름, 돈을 빌리거나 빌려준 사람의 이름)가 미국 Anthropic이 운영하는 Claude AI 서비스로 전송됩니다.\n\n앱 서버는 대화를 저장하지 않습니다. Anthropic은 데이터를 최대 30일 동안 보관할 수 있습니다.\n\n설정에서 언제든지 끌 수 있습니다.';

  @override
  String get aiConsentSetting => 'AI로 데이터 전송';

  @override
  String get aiConsentOn => '허용됨';

  @override
  String get aiConsentOff => '허용 안 됨';

  @override
  String get aiConsentRevoke => '다시 동의할 때까지 영수증 스캔과 도우미를 사용할 수 없습니다.';

  @override
  String get turnOff => '끄기';

  @override
  String get scanReceipt => '영수증 스캔';

  @override
  String get readingReceipt => '영수증 읽는 중...';

  @override
  String get receiptNoAmount => '영수증의 금액을 읽을 수 없습니다. 직접 입력하세요.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return '영수증은 $currency인데 $currency 지갑이 없습니다. 원래 금액은 메모에 있으니 변환한 금액을 입력하세요.';
  }

  @override
  String get assistant => 'AI 도우미';

  @override
  String get assistantIntro =>
      '지출에 대해 편하게 물어보세요. 도우미는 장부를 읽기만 하며 추가하거나 변경하지 않습니다.';

  @override
  String get assistantSampleTop => '이번 달 어디에 가장 많이 썼나요?';

  @override
  String get assistantSampleCompare => '지난달보다 더 쓰고 있는 곳은 어디인가요?';

  @override
  String get assistantSampleBudget => '거의 다 쓴 예산은 무엇인가요?';

  @override
  String get assistantHint => '질문 입력';

  @override
  String get assistantThinking => '장부를 살펴보는 중...';

  @override
  String get assistantDisclaimer => 'AI는 틀릴 수 있습니다. 중요한 숫자는 다시 확인하세요.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '질문 $count개',
    );
    return '오늘 $_temp0 남음.';
  }

  @override
  String get bankInbox => '은행 거래';

  @override
  String bankItemsWaiting(int count) {
    return '확인할 은행 거래 $count건';
  }

  @override
  String get bankInboxEmpty =>
      '확인할 항목이 없습니다. 은행에서 입출금을 알리면 여기에 표시되어 확인할 수 있습니다.';

  @override
  String get bankRecord => '기록';

  @override
  String get bankMaybeRecorded => '이 날짜의 장부에 이미 같은 금액이 있습니다.';

  @override
  String get bankNeedsVndWallet => '아직 연결되지 않은 VND 지갑이 필요합니다.';

  @override
  String get bankReadTitle => '은행 알림 읽기';

  @override
  String get bankReadSubtitle => '이 기기에서 처리됨';

  @override
  String get bankReadDisclosure =>
      '앱이 닫혀 있어도 은행 및 전자지갑 앱의 알림을 읽어 입출금을 찾습니다.\n\n알림은 이 기기에만 남으며 서버로 전송되지 않습니다. OTP 코드가 있는 알림은 저장하지 않고 다른 앱은 무시합니다.\n\n다음 화면의 Android 목록에서 이 앱을 켜세요.';

  @override
  String get bankReadOffTitle => '알림 읽기 중지';

  @override
  String get bankReadOffBody =>
      '알림에서 찾은 항목 중 아직 기록하지 않은 것은 삭제됩니다. 기록한 거래는 남습니다.';

  @override
  String get bankLinks => '은행 연결';

  @override
  String get bankLinksSubtitle => 'SePay로 거래 받기';

  @override
  String get bankLinkIntro =>
      'SePay는 잔액 변동을 추적하는 서비스입니다. 그곳에서 계정을 만들고 은행을 연결합니다. 이 앱은 은행 비밀번호를 묻거나 보지 않습니다.';

  @override
  String get bankLinkAdd => '지갑 연결';

  @override
  String get bankLinkPickWallet => '은행 계좌용 지갑';

  @override
  String get bankLinkWaiting => '아직 받은 거래가 없습니다';

  @override
  String bankLinkLast(String date) {
    return '마지막 수신: $date';
  }

  @override
  String get bankLinkNewKey => '새 키';

  @override
  String get bankLinkNewKeyConfirm =>
      '기존 키는 더 이상 작동하지 않습니다. 거래를 계속 받으려면 새 키를 SePay에 붙여 넣으세요.';

  @override
  String get bankLinkRemove => '연결 해제';

  @override
  String get bankLinkRemoveConfirm =>
      '이 지갑에서 아직 기록하지 않은 항목은 삭제됩니다. 기록한 거래는 남습니다.';

  @override
  String get bankLinkStep1 => 'sepay.vn에서 계정을 만들고 은행 계좌를 추가하세요.';

  @override
  String get bankLinkStep2 => 'WebHooks를 열고 웹훅을 추가한 뒤 입금과 출금을 모두 선택하세요.';

  @override
  String get bankLinkStep3 => '아래 주소를 호출할 URL로 붙여 넣으세요.';

  @override
  String get bankLinkStep4 => 'API Key 인증을 선택하고 아래 키를 붙여 넣으세요.';

  @override
  String get bankLinkUrl => '웹훅 주소';

  @override
  String get bankLinkKey => '키';

  @override
  String get bankLinkKeyOnce =>
      '키는 한 번만 표시됩니다. 키를 아는 사람은 확인 목록에 가짜 항목을 보낼 수 있으니 공개하지 마세요.';

  @override
  String get bankNeedsWallet => '이 항목을 기록하려면 VND 지갑이 필요합니다.';

  @override
  String get errorUnexpected => '문제가 발생했습니다. 다시 시도하세요.';

  @override
  String get errorTimeout => '서버 응답이 너무 오래 걸렸습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get errorOffline => '서버에 연결할 수 없습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get errorCancelled => '요청이 취소되었습니다.';

  @override
  String get errorInsecure => '서버와의 연결이 안전하지 않습니다.';

  @override
  String get errorDeviceLimit => '요금제의 기기 한도에 도달했습니다.';

  @override
  String get errorBadRequest => '일부 정보가 올바르지 않습니다.';

  @override
  String get errorSessionExpired => '세션이 만료되었습니다. 다시 로그인하세요.';

  @override
  String get errorForbidden => '이 작업을 할 권한이 없습니다.';

  @override
  String get errorNotFound => '찾을 수 없습니다.';

  @override
  String get errorConflict => '이미 존재합니다.';

  @override
  String get errorServer => '서버에 문제가 있습니다. 나중에 다시 시도하세요.';

  @override
  String get typeDebt => '대여/차입';

  @override
  String get typeTransferOut => '보낸 이체';

  @override
  String get typeTransferIn => '받은 이체';

  @override
  String get transferInTitle => '이체받음';

  @override
  String transferTo(String wallet) {
    return '받는 곳: $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return '보낸 곳: $wallet';
  }

  @override
  String get periodFuture => '예정';

  @override
  String get periodThisQuarter => '이번 분기';

  @override
  String get periodLastQuarter => '지난 분기';

  @override
  String get periodLastYear => '작년';

  @override
  String get modeDay => '일별';

  @override
  String get modeWeek => '주별';

  @override
  String get modeMonth => '월별';

  @override
  String get modeQuarter => '분기별';

  @override
  String get modeYear => '연도별';

  @override
  String get modeCustom => '기간 직접 설정';

  @override
  String get periodAll => '전체 기간';

  @override
  String get freqDaily => '매일';

  @override
  String get freqWeekly => '매주';

  @override
  String get freqBiweekly => '2주마다';

  @override
  String get freqMonthly => '매월';

  @override
  String get freqQuarterly => '분기마다';

  @override
  String get freqYearly => '매년';

  @override
  String get reminderTypeGoal => '목표';

  @override
  String get unknownDevice => '이름 없는 기기';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 전',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월 전',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => '은행 계좌';

  @override
  String get walletTypeSavingsLabel => '저축';

  @override
  String get allWalletsScope => '모든 지갑';

  @override
  String get transactionsLoadFailed => '거래를 불러오지 못했습니다';

  @override
  String get notificationChannel => '알림';

  @override
  String get notificationsTitle => '알림';

  @override
  String get noNotificationsYet => '아직 알림이 없습니다';

  @override
  String get notificationsExplanation =>
      '미리 알림, 청구서, 예산, 공유 지갑의 변경 내용이 여기에 표시됩니다.';

  @override
  String get couldNotLoadNotifications => '알림을 불러오지 못했습니다';

  @override
  String get unreadLabel => '읽지 않음';

  @override
  String get csvType => '유형';

  @override
  String get csvCurrency => '통화';

  @override
  String get importBadDate => '날짜를 읽지 못했습니다';

  @override
  String get importBadAmount => '금액을 읽지 못했습니다';

  @override
  String get importZeroAmount => '금액이 0입니다';

  @override
  String get importAmountTooLarge => '금액이 너무 큽니다';

  @override
  String get importEmptyFile => '파일이 비어 있습니다.';

  @override
  String get importFileTooLarge => '파일이 너무 큽니다(최대 10 MB). 작은 파일로 나누세요.';

  @override
  String get importNoData => '파일에 데이터가 없습니다.';

  @override
  String get importBadEncoding =>
      '이 파일의 텍스트를 읽지 못했습니다. .xlsx 또는 “CSV UTF-8”로 다시 저장하세요.';

  @override
  String get importOldExcel =>
      '이전 Excel 파일(.xls)과 비밀번호로 보호된 파일은 읽을 수 없습니다. Excel에서 열어 .xlsx 또는 .csv로 저장하세요.';

  @override
  String get importBadExcel => '이 Excel 파일을 읽지 못했습니다. Excel에서 열어 다시 저장하세요.';

  @override
  String get importExcelTooLarge => 'Excel 파일이 너무 큽니다. 작은 파일로 나누세요.';

  @override
  String get importExcelNoData => 'Excel 파일에 데이터가 없습니다.';

  @override
  String importColumn(int number) {
    return '$number열';
  }

  @override
  String get uncategorized => '미분류';

  @override
  String get importBalanceNote => '가져온 파일의 잔액 보정';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from 금액은 $to 지갑으로 가져올 수 없습니다';
  }

  @override
  String get categoryInUse => '사용 중인 카테고리라 삭제할 수 없습니다. 대신 숨길 수 있습니다.';

  @override
  String get categoryPendingSync =>
      '이 카테고리의 일부 거래가 아직 업로드되지 않았습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get googleNotConfigured => '웹에서는 Google 로그인이 설정되어 있지 않습니다.';

  @override
  String get googleNoToken => 'Google에서 본인 확인을 하지 못했습니다. 다시 시도하세요.';

  @override
  String get reminderNotFound => '알림을 찾을 수 없습니다.';

  @override
  String get recurringNeedsWallet => '반복 거래에 사용할 지갑을 선택하세요.';

  @override
  String get recurringNotFound => '반복 거래를 찾을 수 없습니다.';

  @override
  String get walletNotFound => '이 지갑은 이 기기에 없습니다.';

  @override
  String get budgetNotFound => '이 예산은 이 기기에 없습니다.';

  @override
  String get perkWallets => '지갑';

  @override
  String get perkDevices => '기기';

  @override
  String get perkCategories => '나만의 지출 카테고리 만들기';

  @override
  String get perkAi => '영수증 스캔과 AI 도우미';

  @override
  String get upgradeToPremium => 'Premium으로 업그레이드';

  @override
  String get premiumPlan => 'Premium 요금제';

  @override
  String get purchaseFailed => '구매를 완료하지 못했습니다. 결제되지 않았다면 다시 시도해 주세요.';

  @override
  String get purchasePending =>
      'Google Play에서 결제를 기다리고 있습니다. 결제가 완료되면 요금제가 활성화됩니다.';

  @override
  String get purchaseNotConfirmed =>
      '서버에 연결할 수 없습니다. 이미 결제했다면 다시 온라인 상태가 될 때 요금제가 활성화됩니다.';

  @override
  String get noPurchaseToRestore => '이 Google 계정으로 구매한 요금제를 찾을 수 없습니다.';

  @override
  String get subscribePlan => '구독하기';

  @override
  String pricePerMonth(String price) {
    return '월 $price';
  }

  @override
  String pricePerYear(String price) {
    return '연 $price';
  }

  @override
  String get planAutoRenews =>
      '요금제는 취소할 때까지 Google Play를 통해 자동으로 갱신됩니다. Google Play에서 언제든지 취소할 수 있습니다.';

  @override
  String get restorePurchase => '구매 복원';

  @override
  String get manageInGooglePlay => 'Google Play에서 요금제 관리';

  @override
  String get changePlan => '요금제 변경';

  @override
  String get changePlanNote =>
      'Google Play에서 새 요금제 금액이 바로 결제되고 현재 요금제의 남은 기간이 더해집니다. 현재 요금제는 더 이상 갱신되지 않습니다.';

  @override
  String get planOnOtherGoogleAccount =>
      '현재 요금제가 이 Google 계정에 없습니다. 구매할 때 사용한 Google 계정으로 전환한 후 다시 시도하세요.';

  @override
  String get deleteAccountKeepsPlan =>
      '계정을 삭제해도 Google Play 요금제는 취소되지 않습니다. 다시 결제되지 않도록 먼저 Google Play에서 취소하세요.';
}
