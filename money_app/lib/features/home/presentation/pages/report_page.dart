import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../report_refresh_mixin.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_calculator.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../widgets/donut_chart.dart';
import '../widgets/income_expense_bar_chart.dart';
import 'category_breakdown_detail_page.dart';
import 'group_report_page.dart';
import 'category_transactions_page.dart';
import 'debt_transactions_page.dart';
import 'net_income_detail_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/locale/app_text.dart';

/// Số liệu của một kỳ cụ thể — tách khỏi state chung của trang vì mỗi tab trong
/// [TabBarView] tự tải và giữ đúng số liệu của kỳ đó. Vuốt sang tab kề thấy ngay số
/// liệu của tab đó (đã tải sẵn hoặc đang tải riêng), giống hệt cách sổ giao dịch
/// (`transaction_list_page.dart`) làm — không phải đợi cả trang tải lại từ đầu.
class _PeriodData {
  final double opening;
  final double closing;
  final Totals totals;
  final List<CategoryAmount> incomeBreakdown;
  final List<CategoryAmount> expenseBreakdown;
  final double debtTotal;
  final double lendTotal;
  final DateTime? periodStart;
  final DateTime? periodEnd;

  /// Thu/chi theo người ghi, khoá null là chính mình.
  final Map<String?, Totals> members;

  /// Vài kỳ liên tiếp kết thúc ở kỳ này; rỗng khi cách chia kỳ không có "kỳ trước".
  final List<({String label, double income, double expense})> trend;

  const _PeriodData({
    required this.opening,
    required this.closing,
    required this.totals,
    required this.incomeBreakdown,
    required this.expenseBreakdown,
    required this.debtTotal,
    required this.lendTotal,
    required this.periodStart,
    required this.periodEnd,
    required this.trend,
    required this.members,
  });
}

/// Màn báo cáo đầy đủ: số dư đầu/cuối kỳ, thu/chi ròng, và tỉ trọng theo danh mục.
///
/// Trước đây "Xem báo cáo" trên trang chủ (`monthly_report.dart`) không dẫn tới đâu cả.
/// Đây là trang thật cho liên kết đó, mở bằng `Navigator.push` (không cần deep-link nên
/// không qua go_router, giống `WalletFormPage.edit`).
class ReportPage extends StatefulWidget {
  /// Kỳ mở sẵn, để bấm từ thẻ nào ở Tổng quan thì thấy đúng kỳ của thẻ đó.
  final PeriodMode initialMode;
  final int initialPeriodIndex;

  const ReportPage({
    super.key,
    this.initialMode = PeriodMode.month,
    this.initialPeriodIndex = TransactionPeriod.current,
  });

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> with TickerProviderStateMixin, ReportRefreshMixin {
  /// Cách chia kỳ, đổi được qua icon quả địa cầu trên AppBar.
  late PeriodMode _mode = widget.initialMode;

  /// Khoảng người dùng tự đặt; chỉ có nghĩa khi [_mode] là [PeriodMode.custom].
  DateTimeRange? _customRange;

  late final WalletCubit _walletCubit;
  late TabController _periodTabController;

  late int _periodIndex = widget.initialPeriodIndex;
  int _periodCount = TransactionPeriod.minCount;
  String? _selectedWalletId;

  bool _initializing = true;
  String _currency = FinanceService.defaultCurrency;
  double _liveBalance = 0;
  Map<String, Category> _categoriesById = {};

  /// Số liệu theo kỳ, nhớ tạm để đổi tab không phải tải lại — dọn sạch mỗi khi đổi ví
  /// vì số liệu phụ thuộc cả ví lẫn kỳ.
  final Map<int, Future<_PeriodData>> _periodDataCache = {};

  /// Chỉ số tab ↔ chỉ số kỳ: tab 0 là kỳ xa nhất, tab cuối cùng là kỳ hiện tại — ngược
  /// với chỉ số kỳ (0 luôn là kỳ hiện tại). Quy đổi giống hệt `transaction_list_page.dart`.
  int _periodOf(int tabIndex) => _periodCount - 1 - tabIndex;
  int _tabOf(int periodIndex) => _periodCount - 1 - periodIndex;

  /// [PeriodMode.custom] và [PeriodMode.all] chỉ có đúng một kỳ (chỉ số 0, không có
  /// "Tương lai" để loại trừ) — khác các mode còn lại, nơi trang này luôn bỏ tab
  /// "Tương lai" vì báo cáo cho một kỳ chưa diễn ra không có ý nghĩa gì.
  bool get _isSinglePeriodMode =>
      _mode == PeriodMode.custom || _mode == PeriodMode.all;

  int get _tabLength => _isSinglePeriodMode
      ? _periodCount
      : _periodCount - TransactionPeriod.current;

  /// Ngày đầu tuần người dùng chọn ở Cài Đặt — mặc định Thứ 2.
  int get _firstWeekday => sl<WeekStartCubit>().state.isoWeekday;

  @override
  void initState() {
    super.initState();
    _walletCubit = sl<WalletCubit>()..loadWallets();
    _init();
  }

  @override
  void dispose() {
    // Thoát ra trước khi tải xong thì thanh kỳ còn chưa được tạo.
    if (!_initializing) _disposeTabController(_periodTabController);
    _walletCubit.close();
    super.dispose();
  }

  Future<void> _init() async {
    final service = sl<FinanceService>();
    final now = DateTime.now();

    final earliest = await service.earliestTransactionDate();
    _periodCount = TransactionPeriod.count(
      _mode,
      earliest,
      now: now,
      firstWeekday: _firstWeekday,
    ).clamp(TransactionPeriod.minCount, 1200);

    final categories = await sl<CategoryRepository>().getCategories();
    final currency = await service.resolveCurrency(_selectedWalletId);
    final liveBalance = await _fetchLiveBalance(currency, _selectedWalletId);

    if (!mounted) return;

    _periodTabController = _newTabController();

    setState(() {
      _categoriesById = {for (final c in categories) c.id: c};
      _currency = currency;
      _liveBalance = liveBalance;
      _initializing = false;
    });
  }

  @override
  Future<void> onDataChanged() async {
    if (_initializing) return;

    final walletId = _selectedWalletId;
    final balance = await _fetchLiveBalance(_currency, walletId);
    if (!mounted || walletId != _selectedWalletId) return;

    setState(() {
      _liveBalance = balance;
      _periodDataCache.clear();
    });
  }

  Future<double> _fetchLiveBalance(String currency, String? walletId) async =>
      (await sl<FinanceService>().periodBalance(
        currency: currency,
        walletId: walletId,
        countedOnly: true,
        end: sl<FinanceService>().endOfToday,
      )).$2;

  TabController _newTabController() {
    final controller = TabController(
      length: _tabLength,
      initialIndex: _tabOf(_periodIndex).clamp(0, _tabLength - 1),
      vsync: this,
    )..addListener(_onTabChanged);

    controller.animation?.addListener(_onTabAnimation);
    return controller;
  }

  void _disposeTabController(TabController controller) {
    controller.animation?.removeListener(_onTabAnimation);
    controller.removeListener(_onTabChanged);
    controller.dispose();
  }

  /// Dựng lại thanh kỳ, dùng khi đổi cách chia kỳ (số tab đổi hẳn theo mode mới).
  ///
  /// Controller cũ chỉ huỷ ở khung hình kế tiếp: `TabBar`/`TabBarView` đang hiển thị
  /// vẫn còn trỏ vào nó lúc `setState` chạy — giống hệt `transaction_list_page.dart`.
  void _rebuildTabs() {
    final previous = _periodTabController;

    setState(() {
      _periodIndex = _periodIndex.clamp(0, _periodCount - 1);
      _periodTabController = _newTabController();
      _periodDataCache.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _disposeTabController(previous);
    });
  }

  /// Bám theo từng khung hình lúc vuốt: cập nhật kỳ đang chọn ngay khi cửa sổ tab và
  /// phần thân trôi qua giữa hai kỳ, không đợi vuốt xong mới đổi — đây chính là hiệu
  /// ứng "kéo theo ngón tay" giống sổ giao dịch.
  void _onTabAnimation() {
    final value = _periodTabController.animation?.value;
    if (value == null) return;

    final tab = value.round().clamp(0, _periodTabController.length - 1);
    final period = _periodOf(tab);
    if (period != _periodIndex) setState(() => _periodIndex = period);
  }

  /// Lưới an toàn cho các đường đổi tab không đi qua animation (ví dụ bấm thẳng vào
  /// tab thay vì vuốt).
  void _onTabChanged() {
    if (_periodTabController.indexIsChanging) return;
    final period = _periodOf(_periodTabController.index);
    if (period != _periodIndex) setState(() => _periodIndex = period);
  }

  Future<_PeriodData> _periodDataFuture(int periodIndex) => _periodDataCache
      .putIfAbsent(periodIndex, () => _fetchPeriodData(periodIndex));

  Future<_PeriodData> _fetchPeriodData(int periodIndex) async {
    final service = sl<FinanceService>();
    final now = DateTime.now();
    final period = TransactionPeriod.range(
      _mode,
      periodIndex,
      now: now,
      custom: _customRange,
      firstWeekday: _firstWeekday,
    );

    final periodBalance = await service.periodBalance(
      currency: _currency,
      walletId: _selectedWalletId,
      countedOnly: true,
      start: period.start,
      end: period.end,
    );
    final totals = await service.totals(
      currency: _currency,
      walletId: _selectedWalletId,
      start: period.start,
      end: period.end,
    );
    final incomeBreakdown = await service.categoryBreakdown(
      currency: _currency,
      isIncomeSide: true,
      walletId: _selectedWalletId,
      start: period.start,
      end: period.end,
    );
    final expenseBreakdown = await service.categoryBreakdown(
      currency: _currency,
      isIncomeSide: false,
      walletId: _selectedWalletId,
      start: period.start,
      end: period.end,
    );
    final debtTotal = await service.totalByType(
      type: TxnType.debt,
      currency: _currency,
      walletId: _selectedWalletId,
      start: period.start,
      end: period.end,
    );
    final lendTotal = await service.totalByType(
      type: TxnType.debtOut,
      currency: _currency,
      walletId: _selectedWalletId,
      start: period.start,
      end: period.end,
    );

    return _PeriodData(
      opening: periodBalance.$1,
      closing: periodBalance.$2,
      totals: totals,
      incomeBreakdown: incomeBreakdown,
      expenseBreakdown: expenseBreakdown,
      debtTotal: debtTotal,
      lendTotal: lendTotal,
      periodStart: period.start,
      periodEnd: period.end,
      trend: await _fetchTrend(periodIndex, now),
      members: await service.memberTotals(
        currency: _currency,
        walletId: _selectedWalletId,
        start: period.start,
        end: period.end,
      ),
    );
  }

  static const _trendLength = 6;

  Future<List<({String label, double income, double expense})>> _fetchTrend(
    int periodIndex,
    DateTime now,
  ) async {
    if (_isSinglePeriodMode) return const [];

    final service = sl<FinanceService>();
    final result = <({String label, double income, double expense})>[];

    for (
      var index = periodIndex + _trendLength - 1;
      index >= periodIndex;
      index--
    ) {
      final range = TransactionPeriod.range(
        _mode,
        index,
        now: now,
        firstWeekday: _firstWeekday,
      );
      final totals = await service.totals(
        currency: _currency,
        walletId: _selectedWalletId,
        start: range.start,
        end: range.end,
      );
      result.add((
        label: _trendLabel(range.start!),
        income: Money.fromStorage(totals.income),
        expense: Money.fromStorage(totals.expense),
      ));
    }
    return result;
  }

  String _trendLabel(DateTime start) => switch (_mode) {
    // Sáu nhãn nằm sát nhau dưới biểu đồ, tên tháng tiếng Việt viết đủ là dính vào nhau.
    PeriodMode.month => appText.localeName == 'vi'
        ? 'T${start.month}'
        : DateFormat.MMM(appText.localeName).format(start),
    PeriodMode.quarter => 'Q${(start.month - 1) ~/ 3 + 1}',
    PeriodMode.year => '${start.year}',
    _ => AppDateFormat.dayMonth(start),
  };

  void _selectPeriod(int index) {
    if (index == _periodIndex) return;
    _periodTabController.animateTo(_tabOf(index));
  }

  /// Đổi cách chia kỳ. Chọn "Tuỳ chỉnh" thì hỏi ngày trước; huỷ giữa chừng là giữ
  /// nguyên cách đang xem, không bỏ người dùng lại ở một khoảng rỗng.
  Future<void> _selectPeriodMode(PeriodMode mode) async {
    DateTimeRange? custom;

    if (mode == PeriodMode.custom) {
      custom = await _askCustomRange();
      if (custom == null) return;
    }

    final service = sl<FinanceService>();
    final earliest = await service.earliestTransactionDate();
    if (!mounted) return;

    final count = TransactionPeriod.count(
      mode,
      earliest,
      now: DateTime.now(),
      firstWeekday: _firstWeekday,
    ).clamp(TransactionPeriod.minCount, 1200);

    setState(() {
      _mode = mode;
      _customRange = custom;
      _periodCount = count;
      // Về kỳ đang diễn ra: giữ nguyên chỉ số cũ thì "3 tháng trước" thành "3 tuần
      // trước", người dùng đổi cách xem chứ không đổi chỗ đang đứng. Khoảng tuỳ chọn
      // và "Tất cả" chỉ có đúng một kỳ (chỉ số 0).
      _periodIndex = mode == PeriodMode.custom || mode == PeriodMode.all
          ? 0
          : TransactionPeriod.current;
    });

    _rebuildTabs();
  }

  Future<DateTimeRange?> _askCustomRange() async {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();

    final start = await showAppDatePicker(
      context: context,
      initialDate: _customRange?.start ?? DateTime(now.year, now.month, 1),
      title: l10n.fromDate,
    );
    if (start == null || !mounted) return null;

    final end = await showAppDatePicker(
      context: context,
      initialDate: _customRange?.end ?? now,
      // Chặn ngay ở lịch thay vì báo lỗi sau: khoảng ngược đầu đuôi thì truy vấn nào
      // cũng trả về rỗng, mà người dùng không hiểu vì sao.
      firstDate: start,
      title: l10n.toDate,
    );
    if (end == null) return null;

    return DateTimeRange(start: start, end: end);
  }

  Future<void> _selectWallet(String? walletId) async {
    if (walletId == _selectedWalletId) return;

    final service = sl<FinanceService>();
    final currency = await service.resolveCurrency(walletId);
    final liveBalance = await _fetchLiveBalance(currency, walletId);

    if (!mounted) return;
    setState(() {
      _selectedWalletId = walletId;
      _currency = currency;
      _liveBalance = liveBalance;
      _periodDataCache.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          l10n.reportPageTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.calendar_today_outlined,
              color: AppTheme.textPrimary,
            ),
            onPressed: _initializing ? null : _showTimeRangePicker,
          ),
          IconButton(
            icon: Icon(Icons.help_outline, color: AppTheme.textPrimary),
            onPressed: _showHelp,
          ),
        ],
      ),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 16),
                Center(child: _buildWalletPill(l10n)),
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      Text(
                        l10n.balanceLabel,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      MoneyText(
                        AppMoneyFormat.currency(_liveBalance, _currency),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      _buildExcludedNote(l10n),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildPeriodTabs(),
                const SizedBox(height: 16),
                Expanded(
                  child: TabBarView(
                    controller: _periodTabController,
                    children: [
                      for (
                        var tab = 0;
                        tab < _periodTabController.length;
                        tab++
                      )
                        _buildPeriodPage(l10n, _periodOf(tab)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  /// [TabBarView] chỉ dựng Element cho trang đang xem và vài trang kề — nhưng chỉ khi
  /// việc gọi [_periodDataFuture] nằm **trong** hàm `build` của chính Element đó.
  ///
  /// Gọi thẳng `_periodDataFuture(periodIndex)` ngay khi dựng danh sách `children` (như
  /// trước đây) thì Future đã chạy ngay lập tức cho **mọi** kỳ, kể cả những kỳ chưa và
  /// có thể chẳng bao giờ được xem tới — với mode Ngày, đây có thể là cả nghìn kỳ, mỗi
  /// kỳ lại bắn tới sáu truy vấn SQLite cùng lúc, nên đổi mode là màn hình treo quay
  /// rất lâu. Bọc trong `Builder` để lời gọi chỉ chạy đúng lúc Flutter thật sự cần dựng
  /// trang đó.
  Widget _buildPeriodPage(AppLocalizations l10n, int periodIndex) {
    return Builder(
      builder: (context) => FutureBuilder<_PeriodData>(
        future: _periodDataFuture(periodIndex),
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () async {
              _periodDataCache.remove(periodIndex);
              setState(() {});
              await _periodDataFuture(periodIndex);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBalanceRow(l10n.openingBalanceLabel, data.opening),
                const SizedBox(height: 4),
                _buildBalanceRow(l10n.closingBalanceLabel, data.closing),
                const SizedBox(height: 20),
                _buildNetIncomeCard(l10n, data, periodIndex),
                const SizedBox(height: 16),
                _buildGroupReportCard(l10n, data, periodIndex),
                const SizedBox(height: 16),
                // Chỉ mình mình ghi thì thẻ này không nói thêm được gì.
                if (data.members.keys.any((name) => name != null)) ...[
                  _buildMembersCard(l10n, data),
                  const SizedBox(height: 16),
                ],
                _buildDebtCard(l10n, data, periodIndex),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Không nói ra thì người dùng lấy cuối kỳ trừ đầu kỳ sẽ thấy lệch với thu nhập ròng.
  Widget _buildExcludedNote(AppLocalizations l10n) {
    return BlocBuilder<WalletCubit, WalletState>(
      bloc: _walletCubit,
      builder: (context, state) {
        final count = _selectedWalletId != null || state is! WalletLoaded
            ? 0
            : state.ownWallets
                  .where((w) => (w.excludeFromTotal || !w.isActive) && w.currency == _currency)
                  .length;
        if (count == 0) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text(
            l10n.reportExcludedNote(count),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
        );
      },
    );
  }

  Widget _buildBalanceRow(String label, double value) {
    return MoneyRow(
      label: label,
      amount: AppMoneyFormat.currency(value, _currency),
      color: AppTheme.textPrimary,
      labelSize: 13,
      amountSize: 14,
    );
  }

  Widget _buildWalletPill(AppLocalizations l10n) {
    return BlocBuilder<WalletCubit, WalletState>(
      bloc: _walletCubit,
      builder: (context, state) {
        final wallets = state is WalletLoaded ? state.allWallets : <Wallet>[];
        final selected = _selectedWalletId == null
            ? null
            : wallets.where((w) => w.id == _selectedWalletId).firstOrNull;

        return GestureDetector(
          onTap: () => _showWalletScopePicker(l10n, wallets),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected == null
                      ? Icons.public
                      : Icons.account_balance_wallet_outlined,
                  size: 16,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  selected?.name ?? l10n.overallTotal,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.unfold_more,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showWalletScopePicker(AppLocalizations l10n, List<Wallet> wallets) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.chooseWalletScopeTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.public,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                ),
                title: Text(
                  l10n.overallTotal,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(l10n.allWalletsSubtitle),
                trailing: _selectedWalletId == null
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _selectWallet(null);
                },
              ),
              const Divider(),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: wallets.map((wallet) {
                    final isSelected = wallet.id == _selectedWalletId;
                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: parseCategoryColor(
                            wallet.color,
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: parseCategoryColor(wallet.color),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        wallet.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        [
                          walletSubtitle(l10n, wallet),
                          if (!wallet.isActive) l10n.archived,
                        ].join(' • '),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check,
                              color: AppTheme.primaryColor,
                            )
                          : null,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _selectWallet(wallet.id);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tối đa 3 kỳ, dàn đều hết chiều ngang màn hình — không cuộn. Cửa sổ trượt theo kỳ
  /// đang chọn nhưng ghim lại ở hai đầu: mới nhất là kỳ hiện tại, cũ nhất là kỳ có dữ
  /// liệu xa nhất ([_periodCount] đã tính theo giao dịch cũ nhất trong máy) — không bao
  /// giờ hiện một kỳ chắc chắn trống ở rìa chỉ để cho đủ ba ô.
  List<int> _visiblePeriodIndices() {
    final minIndex = TransactionPeriod.current;
    final maxIndex = _periodCount - 1;

    if (maxIndex - minIndex + 1 <= 3) {
      return [for (var i = maxIndex; i >= minIndex; i--) i];
    }

    final windowHigh = (_periodIndex + 1).clamp(minIndex + 2, maxIndex);
    return [windowHigh, windowHigh - 1, windowHigh - 2];
  }

  Widget _buildPeriodTabs() {
    // Khoảng tuỳ chọn và "Tất cả" chỉ có đúng một kỳ: không có kỳ nào bên cạnh để vuốt
    // sang, nên thay ba ô bằng chính khoảng đang xem, bấm vào để chọn lại — giống hệt
    // `transaction_list_page.dart`.
    if (_isSinglePeriodMode) return _buildSinglePeriodBar();

    final now = DateTime.now();

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          for (final index in _visiblePeriodIndices())
            Expanded(child: _buildPeriodTab(index, now)),
        ],
      ),
    );
  }

  Widget _buildSinglePeriodBar() {
    final label = TransactionPeriod.label(
      _mode,
      0,
      now: DateTime.now(),
      custom: _customRange,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Center(
        child: GestureDetector(
          onTap: _showTimeRangePicker,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.date_range,
                size: 18,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.edit, size: 14, color: AppTheme.primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodTab(int index, DateTime now) {
    final isSelected = index == _periodIndex;
    final label = TransactionPeriod.label(
      _mode,
      index,
      now: now,
      firstWeekday: _firstWeekday,
    );

    return GestureDetector(
      onTap: () => _selectPeriod(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 28,
            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          ),
        ],
      ),
    );
  }

  /// Nhãn hiển thị của mỗi lựa chọn trong sheet "Khoảng thời gian" — chuỗi ngắn kiểu
  /// "Tuần"/"Tháng" (không phải "Theo tuần" như [TransactionPeriod.modeLabel], vốn
  /// dùng cho menu ba chấm của sổ giao dịch).
  String _periodModeLabel(AppLocalizations l10n, PeriodMode mode) =>
      switch (mode) {
        PeriodMode.day => l10n.periodTypeDay,
        PeriodMode.week => l10n.periodTypeWeek,
        PeriodMode.month => l10n.periodTypeMonth,
        PeriodMode.quarter => l10n.periodTypeQuarter,
        PeriodMode.year => l10n.periodTypeYear,
        PeriodMode.all => l10n.periodTypeAll,
        PeriodMode.custom => l10n.periodTypeCustom,
      };

  void _showTimeRangePicker() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                l10n.timeRangeSheetTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            for (final mode in PeriodMode.values)
              ListTile(
                title: Text(_periodModeLabel(l10n, mode)),
                trailing: mode == _mode
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _selectPeriodMode(mode);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showHelp() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.reportPageTitle),
        content: Text(l10n.reportHelpMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Widget _buildNetIncomeCard(
    AppLocalizations l10n,
    _PeriodData data,
    int periodIndex,
  ) {
    final totals = data.totals;
    final maxAmount = totals.income > totals.expense
        ? totals.income
        : totals.expense;
    final incomeRatio = maxAmount <= 0 ? 0.0 : totals.income / maxAmount;
    final expenseRatio = maxAmount <= 0 ? 0.0 : totals.expense / maxAmount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.netIncomeLabel,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => _openNetIncomeDetail(periodIndex),
                child: Text(
                  l10n.viewDetailsAction,
                  style: const TextStyle(
                    color: AppTheme.successColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          MoneyText(
            AppMoneyFormat.signed(Money.fromStorage(totals.net), _currency,
                positive: totals.net >= 0),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: totals.net >= 0
                  ? AppTheme.successColor
                  : AppTheme.errorColor,
            ),
          ),
          const SizedBox(height: 16),
          if (data.trend.isNotEmpty) ...[
            IncomeExpenseBarChart(periods: data.trend),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend(l10n.incomeShortLabel, AppTheme.successColor),
                const SizedBox(width: 16),
                _buildLegend(l10n.expenseShortLabel, AppTheme.errorColor),
              ],
            ),
          ] else ...[
            _buildAmountBar(
              AppMoneyFormat.currency(
                Money.fromStorage(totals.income),
                _currency,
              ),
              l10n.incomeShortLabel,
              incomeRatio,
              AppTheme.successColor,
            ),
            const SizedBox(height: 12),
            _buildAmountBar(
              AppMoneyFormat.currency(
                Money.fromStorage(totals.expense),
                _currency,
              ),
              l10n.expenseShortLabel,
              expenseRatio,
              AppTheme.errorColor,
            ),
          ],
          ?_buildAverage(l10n, data),
        ],
      ),
    );
  }

  /// Trung bình vài tháng liền trước, để biết tháng này nhiều hay ít hơn thường lệ. Tháng
  /// chưa dùng app (trống ở đầu dãy) không tính, không thì trung bình bị kéo xuống.
  Widget? _buildAverage(AppLocalizations l10n, _PeriodData data) {
    if (_mode != PeriodMode.month || data.trend.length < 4) return null;

    final before = data.trend
        .sublist(data.trend.length - 4, data.trend.length - 1)
        .skipWhile((m) => m.income == 0 && m.expense == 0)
        .toList();
    if (before.isEmpty) return null;

    String average(double Function(({String label, double income, double expense})) of) =>
        AppMoneyFormat.average(
          before.fold<double>(0, (sum, m) => sum + of(m)) / before.length,
          _currency,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        Text(
          before.length == 1
              ? l10n.averageOfPreviousMonth
              : l10n.averageOfPreviousMonths(before.length),
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 8),
        MoneyRow(
          label: l10n.incomeShortLabel,
          amount: average((m) => m.income),
          color: AppTheme.successColor,
        ),
        const SizedBox(height: 4),
        MoneyRow(
          label: l10n.expenseShortLabel,
          amount: average((m) => m.expense),
          color: AppTheme.errorColor,
        ),
      ],
    );
  }

  Widget _buildMembersCard(AppLocalizations l10n, _PeriodData data) {
    final members = data.members.entries.toList()
      ..sort((a, b) => b.value.expense.compareTo(a.value.expense));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.byMemberTitle,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          for (final MapEntry(key: name, value: totals) in members) ...[
            const SizedBox(height: 12),
            Text(
              name ?? l10n.byMemberMe,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            for (final (label, amount, color) in [
              (l10n.expenseShortLabel, totals.expense, AppTheme.errorColor),
              (l10n.incomeShortLabel, totals.income, AppTheme.successColor),
            ])
              if (amount != 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: MoneyRow(
                    label: label,
                    amount: AppMoneyFormat.currency(Money.fromStorage(amount), _currency),
                    color: color,
                  ),
                ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegend(String label, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
    ],
  );

  Widget _buildAmountBar(
    String amount,
    String label,
    double ratio,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoneyText(
          amount,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Container(
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Container(
                  height: 28,
                  width: constraints.maxWidth * ratio.clamp(0.08, 1.0),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsetsDirectional.only(start: 10),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildGroupReportCard(
    AppLocalizations l10n,
    _PeriodData data,
    int periodIndex,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.reportByGroupLabel,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildGroupSummaryBox(
            l10n.incomeShortLabel,
            Money.fromStorage(data.totals.income),
            AppTheme.successColor,
            () => _openBreakdown(isIncomeSide: true, periodIndex: periodIndex),
          ),
          const SizedBox(height: 8),
          _buildGroupSummaryBox(
            l10n.expenseShortLabel,
            Money.fromStorage(data.totals.expense),
            AppTheme.errorColor,
            () => _openBreakdown(isIncomeSide: false, periodIndex: periodIndex),
          ),
          const SizedBox(height: 20),
          if (data.incomeBreakdown.isEmpty && data.expenseBreakdown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  l10n.noDataForPeriod,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            // Báo cáo mở ra trước hết để xem tiền đi đâu; kỳ chưa chi gì thì mới tới thu.
            data.expenseBreakdown.isNotEmpty
                ? _buildBreakdown(
                    l10n.expenseShortLabel,
                    data.expenseBreakdown,
                    _expenseColors,
                    periodIndex,
                    isIncomeSide: false,
                  )
                : _buildBreakdown(
                    l10n.incomeShortLabel,
                    data.incomeBreakdown,
                    _incomeColors,
                    periodIndex,
                    isIncomeSide: true,
                  ),
          const Divider(height: 24),
          GestureDetector(
            onTap: () => _openGroupReport(periodIndex),
            child: Row(
              children: [
                const Icon(
                  Icons.donut_small_outlined,
                  color: AppTheme.successColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.viewGroupReportAction,
                    style: const TextStyle(
                      color: AppTheme.successColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.successColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupSummaryBox(
    String label,
    double amount,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: MoneyRow(
                label: label,
                amount: AppMoneyFormat.currency(amount, _currency),
                color: color,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // Bảng màu cố định cho các lát bánh — không lấy màu danh mục vì hai danh mục khác
  // nhóm (thu/chi) có thể trùng màu, và bảng này cần các màu phân biệt rõ trên một
  // vòng tròn nhỏ hơn là đúng màu thương hiệu của danh mục.
  static const _incomeColors = [
    Color(0xFF2563EB),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
    Color(0xFF06B6D4),
    Color(0xFF8B5CF6),
    Color(0xFF94A3B8),
  ];
  static const _expenseColors = [
    Color(0xFFEF4444),
    Color(0xFFF97316),
    Color(0xFFF59E0B),
    Color(0xFF22C55E),
    Color(0xFF2563EB),
    Color(0xFF94A3B8),
  ];

  /// Vòng tròn cơ cấu, tổng ở giữa, và từng danh mục kèm thanh tỉ trọng bên dưới.
  Widget _buildBreakdown(
    String title,
    List<CategoryAmount> breakdown,
    List<Color> palette,
    int periodIndex, {
    required bool isIncomeSide,
  }) {
    // Tối đa 5 danh mục lớn nhất, phần còn lại gộp vào "Khác" — vẽ hết mọi danh mục
    // trên một vòng nhỏ chỉ khiến các lát mảnh không đọc nổi phần trăm.
    final total = breakdown.fold<int>(0, (sum, item) => sum + item.amount);
    final rest = breakdown
        .skip(5)
        .fold<int>(0, (sum, item) => sum + item.amount);
    double percentOf(int amount) => total <= 0 ? 0 : amount / total * 100;

    final slices = [
      for (final (index, item) in breakdown.take(5).indexed)
        (
          category: _categoriesById[item.categoryId],
          amount: item.amount,
          color: palette[index % palette.length],
        ),
      if (rest > 0)
        (category: null, amount: rest, color: const Color(0xFF94A3B8)),
    ];

    void openAll() =>
        _openBreakdown(isIncomeSide: isIncomeSide, periodIndex: periodIndex);

    return GestureDetector(
      onTap: openAll,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              DonutChart(
                size: 140,
                strokeWidth: 22,
                segments: [
                  for (final s in slices)
                    DonutSegment(percent: percentOf(s.amount), color: s.color),
                ],
              ),
              SizedBox(
                width: 84,
                child: Column(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppMoneyFormat.decimal(Money.fromStorage(total)),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final s in slices)
            _buildBreakdownRow(
              s.category,
              s.amount,
              percentOf(s.amount),
              s.color,
              s.category == null
                  ? openAll
                  : () => _openGroupReport(periodIndex, category: s.category),
            ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(
    Category? category,
    int amount,
    double percent,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(categoryIcon(category?.icon), color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category?.label ?? AppLocalizations.of(context)!.otherCategory,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 6,
                      backgroundColor: AppTheme.borderColor,
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyText(
                  maxShare: 0.45,
                  AppMoneyFormat.currency(Money.fromStorage(amount), _currency),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${percent.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDebtCard(
    AppLocalizations l10n,
    _PeriodData data,
    int periodIndex,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildDebtRow(
            l10n.debtLabel,
            data.debtTotal,
            onTap: () => _openDebtTransactions(
              TransactionType.debt,
              start: data.periodStart,
              end: data.periodEnd,
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _buildDebtRow(
            l10n.lendLabel,
            data.lendTotal,
            onTap: () => _openDebtTransactions(
              TransactionType.debtOut,
              start: data.periodStart,
              end: data.periodEnd,
            ),
          ),
          for (final (label, amount) in [
            (l10n.excludedIncomeRow, data.totals.excludedIncome),
            (l10n.excludedExpenseRow, data.totals.excludedExpense),
          ])
            if (amount != 0) ...[
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildDebtRow(
                label,
                Money.fromStorage(amount),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => CategoryTransactionsPage(
                      excludedOnly: true,
                      title: l10n.excludeFromReport,
                      walletId: _selectedWalletId,
                      start: data.periodStart,
                      end: data.periodEnd,
                    ),
                  ),
                ),
              ),
            ],
        ],
      ),
    );
  }

  void _openDebtTransactions(
    TransactionType type, {
    required DateTime? start,
    required DateTime? end,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DebtTransactionsPage(
          type: type,
          walletId: _selectedWalletId,
          start: start,
          end: end,
        ),
      ),
    );
  }

  Widget _buildDebtRow(String label, double amount, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            MoneyText(
              maxShare: 0.45,
              AppMoneyFormat.currency(amount, _currency),
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  /// [NetIncomeDetailPage] và [GroupReportPage] chia kỳ theo đúng mode đang xem ở đây —
  /// truyền thẳng `_mode`/`_customRange`/`_periodIndex`, không cần quy đổi gì cả.
  void _openNetIncomeDetail(int periodIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NetIncomeDetailPage(
          walletId: _selectedWalletId,
          initialPeriodIndex: periodIndex,
          initialMode: _mode,
          initialCustomRange: _customRange,
        ),
      ),
    );
  }

  void _openBreakdown({required bool isIncomeSide, required int periodIndex}) {
    final l10n = AppLocalizations.of(context)!;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryBreakdownDetailPage(
          isIncomeSide: isIncomeSide,
          title: isIncomeSide ? l10n.incomeDetailTitle : l10n.expenseDetailTitle,
          walletId: _selectedWalletId,
          initialPeriodIndex: periodIndex,
          initialMode: _mode,
          initialCustomRange: _customRange,
        ),
      ),
    );
  }

  /// Không truyền [category] thì trang kia cho người dùng tự chọn nhóm.
  void _openGroupReport(int periodIndex, {Category? category}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupReportPage(
          walletId: _selectedWalletId,
          initialPeriodIndex: periodIndex,
          initialMode: _mode,
          initialCustomRange: _customRange,
          initialPickerTab: GroupReportPage.pickerTabFor(category?.type),
          initialCategory: category,
        ),
      ),
    );
  }
}
