import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_header.dart';
import '../../../../features/transaction/presentation/widgets/period_bar.dart';
import '../report_refresh_mixin.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../widgets/net_income_bar_chart.dart';
import 'category_transactions_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

class _WeekBucket {
  final String label;
  final DateTime start;
  final DateTime end;
  final double income;
  final double expense;

  const _WeekBucket({
    required this.label,
    required this.start,
    required this.end,
    required this.income,
    required this.expense,
  });

  double get net => income - expense;
}

/// Số liệu thu/chi theo tuần của một kỳ — tách riêng khỏi state chung vì mỗi tab trong
/// [TabBarView] tự tải và giữ đúng số liệu của kỳ đó, giống `report_page.dart`.
class _NetIncomeData {
  final double income;
  final double expense;
  final List<_WeekBucket> buckets;

  const _NetIncomeData({
    required this.income,
    required this.expense,
    required this.buckets,
  });

  double get net => income - expense;
}

/// Đào sâu "Thu nhập ròng" ở [ReportPage]: chia kỳ đang xem thành từng tuần, mỗi tuần
/// hiện cả thu lẫn chi (không lọc theo danh mục) để thấy tuần nào lệch nhiều nhất.
///
/// Khác với "Báo cáo theo nhóm" ([GroupReportPage]) — trang đó đào sâu theo **danh
/// mục**, trang này đào sâu theo **thời gian** trong cùng một kỳ.
class NetIncomeDetailPage extends StatefulWidget {
  final String? walletId;
  final int initialPeriodIndex;

  /// Cách chia kỳ kế thừa từ [ReportPage] đang xem — mặc định Tháng khi mở từ chỗ
  /// khác không truyền vào.
  final PeriodMode initialMode;
  final DateTimeRange? initialCustomRange;

  const NetIncomeDetailPage({
    super.key,
    this.walletId,
    required this.initialPeriodIndex,
    this.initialMode = PeriodMode.month,
    this.initialCustomRange,
  });

  @override
  State<NetIncomeDetailPage> createState() => _NetIncomeDetailPageState();
}

class _NetIncomeDetailPageState extends State<NetIncomeDetailPage>
    with TickerProviderStateMixin, ReportRefreshMixin {
  late PeriodMode _mode;
  DateTimeRange? _customRange;

  late TabController _periodTabController;
  late int _periodIndex;
  int _periodCount = TransactionPeriod.minCount;

  bool _initializing = true;
  String _currency = FinanceService.defaultCurrency;

  /// Ngày giao dịch cũ nhất — dùng làm mốc đầu thay cho `period.start` khi xem "Tất
  /// cả" ([PeriodMode.all]), vì kỳ đó không có mốc đầu (`start` null nghĩa là "từ đầu
  /// lịch sử").
  DateTime? _earliestDate;

  final Map<int, Future<_NetIncomeData>> _periodDataCache = {};

  int _periodOf(int tabIndex) => _periodCount - 1 - tabIndex;
  int _tabOf(int periodIndex) => _periodCount - 1 - periodIndex;

  /// [PeriodMode.custom] và [PeriodMode.all] chỉ có đúng một kỳ, không có "Tương lai"
  /// để loại trừ — khác các mode còn lại, nơi trang này luôn bỏ tab "Tương lai" vì báo
  /// cáo cho một kỳ chưa diễn ra không có ý nghĩa gì.
  bool get _isSinglePeriodMode =>
      _mode == PeriodMode.custom || _mode == PeriodMode.all;

  int get _tabLength =>
      _isSinglePeriodMode ? _periodCount : _periodCount - TransactionPeriod.current;

  int get _firstWeekday => sl<WeekStartCubit>().state.isoWeekday;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _customRange = widget.initialCustomRange;
    _periodIndex = widget.initialPeriodIndex;
    _init();
  }

  @override
  void dispose() {
    // Thoát ra trước khi tải xong thì thanh kỳ còn chưa được tạo.
    if (!_initializing) _disposeTabController(_periodTabController);
    super.dispose();
  }

  Future<void> _init() async {
    final service = sl<FinanceService>();
    final now = DateTime.now();

    _earliestDate = await service.earliestTransactionDate();
    _periodCount = TransactionPeriod.count(
      _mode,
      _earliestDate,
      now: now,
      firstWeekday: _firstWeekday,
    ).clamp(TransactionPeriod.minCount, 1200);
    _currency = await service.resolveCurrency(widget.walletId);

    if (!mounted) return;

    _periodTabController = _newTabController();

    setState(() => _initializing = false);
  }

  @override
  void onDataChanged() {
    if (!_initializing) setState(_periodDataCache.clear);
  }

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

  void _onTabAnimation() {
    final value = _periodTabController.animation?.value;
    if (value == null) return;

    final tab = value.round().clamp(0, _periodTabController.length - 1);
    final period = _periodOf(tab);
    if (period != _periodIndex) setState(() => _periodIndex = period);
  }

  void _onTabChanged() {
    if (_periodTabController.indexIsChanging) return;
    final period = _periodOf(_periodTabController.index);
    if (period != _periodIndex) setState(() => _periodIndex = period);
  }

  void _selectPeriod(int index) {
    if (index == _periodIndex) return;
    _periodTabController.animateTo(_tabOf(index));
  }

  /// Đổi cách chia kỳ. Chọn "Tuỳ chỉnh" thì hỏi ngày trước; huỷ giữa chừng là giữ
  /// nguyên cách đang xem.
  Future<void> _selectPeriodMode(PeriodMode mode) async {
    DateTimeRange? custom;

    if (mode == PeriodMode.custom) {
      custom = await _askCustomRange();
      if (custom == null) return;
    }

    final count = TransactionPeriod.count(
      mode,
      _earliestDate,
      now: DateTime.now(),
      firstWeekday: _firstWeekday,
    ).clamp(TransactionPeriod.minCount, 1200);

    if (!mounted) return;
    setState(() {
      _mode = mode;
      _customRange = custom;
      _periodCount = count;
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
      firstDate: start,
      title: l10n.toDate,
    );
    if (end == null) return null;

    return DateTimeRange(start: start, end: end);
  }

  Future<_NetIncomeData> _periodDataFuture(int periodIndex) => _periodDataCache
      .putIfAbsent(periodIndex, () => _fetchPeriodData(periodIndex));

  Future<_NetIncomeData> _fetchPeriodData(int periodIndex) async {
    final service = sl<FinanceService>();
    final now = DateTime.now();
    final period = TransactionPeriod.range(
      _mode,
      periodIndex,
      now: now,
      custom: _customRange,
      firstWeekday: _firstWeekday,
    );
    // "Tất cả" không có mốc đầu (start null nghĩa là "từ đầu lịch sử") — lấy ngày giao
    // dịch cũ nhất làm mốc chia tuần, hoặc bây giờ nếu chưa có giao dịch nào.
    final start = period.start ?? _earliestDate ?? now;
    final end = period.end ?? now;

    final firstWeekday = _firstWeekday;
    final buckets = <_WeekBucket>[];
    var cursor = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);

    while (!cursor.isAfter(endDay)) {
      final offset = (cursor.weekday - firstWeekday + 7) % 7;
      final weekStart = cursor.subtract(Duration(days: offset));
      var weekEnd = weekStart.add(const Duration(days: 6));
      if (weekEnd.isAfter(endDay)) weekEnd = endDay;

      // Hết ngày cuối, không phải 00:00 của nó — không thì mất giao dịch của chính ngày đó.
      final bucketEnd =
          DateTime(weekEnd.year, weekEnd.month, weekEnd.day, 23, 59, 59);

      final weekTotals = await service.totals(
        walletId: widget.walletId,
        start: cursor,
        end: bucketEnd,
        currency: _currency,
      );

      buckets.add(
        _WeekBucket(
          // Tuần vắt qua hai tháng mà chỉ ghi ngày thì ra "28-2", đọc không hiểu.
          label: cursor.month == weekEnd.month
              ? '${cursor.day}-${weekEnd.day}'
              : '${AppDateFormat.dayMonth(cursor)} - ${AppDateFormat.dayMonth(weekEnd)}',
          start: cursor,
          end: bucketEnd,
          income: Money.fromStorage(weekTotals.income),
          expense: Money.fromStorage(weekTotals.expense),
        ),
      );
      cursor = weekEnd.add(const Duration(days: 1));
    }

    final periodTotals = await service.totals(
      walletId: widget.walletId,
      start: start,
      end: period.end,
      currency: _currency,
    );

    return _NetIncomeData(
      income: Money.fromStorage(periodTotals.income),
      expense: Money.fromStorage(periodTotals.expense),
      buckets: buckets,
    );
  }

  void _openTransactionList(_WeekBucket bucket) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryTransactionsPage(
          title:
              '${AppLocalizations.of(context)!.netIncomeDetailTitle} ${bucket.label}',
          walletId: widget.walletId,
          start: bucket.start,
          end: bucket.end,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.netIncomeDetailTitle),
        actions: [
          IconButton(
            icon: Icon(
              Icons.calendar_today_outlined,
              color: AppTheme.textPrimary,
            ),
            onPressed: _initializing ? null : () => _showTimeRangePicker(l10n),
          ),
        ],
      ),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildPeriodBar(),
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

  /// Bọc trong `Builder` để [_periodDataFuture] chỉ chạy đúng lúc Flutter thật sự dựng
  /// trang này (trang đang xem + vài trang kề) — xem giải thích đầy đủ ở
  /// `report_page.dart`. Không bọc thì đổi mode Ngày/Tuần (số kỳ có thể tới 1200) bắn
  /// hàng nghìn truy vấn cùng lúc, màn hình treo quay rất lâu.
  Widget _buildPeriodPage(AppLocalizations l10n, int periodIndex) {
    return Builder(
      builder: (context) => FutureBuilder<_NetIncomeData>(
        future: _periodDataFuture(periodIndex),
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildContent(l10n, data);
        },
      ),
    );
  }

  Widget _buildContent(AppLocalizations l10n, _NetIncomeData data) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.overallTotal,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            MoneyText(
              maxShare: 0.6,
              AppMoneyFormat.signed(data.net, _currency, positive: data.net >= 0),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: data.net >= 0
                    ? AppTheme.successColor
                    : AppTheme.errorColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (data.buckets.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.noDataForPeriod,
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          )
        else ...[
          NetIncomeBarChart(
            incomeValues: [for (final b in data.buckets) b.income],
            expenseValues: [for (final b in data.buckets) b.expense],
            labels: [for (final b in data.buckets) b.label],
          ),
          const SizedBox(height: 20),
          for (final bucket in data.buckets) _buildBucketRow(bucket),
        ],
      ],
    );
  }

  Widget _buildBucketRow(_WeekBucket bucket) {
    return GestureDetector(
      onTap: () => _openTransactionList(bucket),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: AppTheme.cardDecoration,
        child: Row(
          children: [
            Expanded(
              child: Text(
                bucket.label,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyText(
                  maxShare: 0.5,
                  AppMoneyFormat.currency(bucket.income, _currency),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.successColor,
                  ),
                ),
                const SizedBox(height: 2),
                MoneyText(
                  maxShare: 0.5,
                  AppMoneyFormat.currency(bucket.expense, _currency),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.errorColor,
                  ),
                ),
                const SizedBox(height: 2),
                MoneyText(
                  maxShare: 0.5,
                  AppMoneyFormat.signed(bucket.net, _currency, positive: bucket.net >= 0),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: bucket.net >= 0
                        ? AppTheme.successColor
                        : AppTheme.errorColor,
                  ),
                ),
              ],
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

  Widget _buildPeriodBar() => PeriodBar(
        mode: _mode,
        index: _periodIndex,
        count: _periodCount,
        firstIndex: TransactionPeriod.current,
        custom: _customRange,
        firstWeekday: _firstWeekday,
        onSelected: _selectPeriod,
        onEditRange: () => _showTimeRangePicker(AppLocalizations.of(context)!),
      );

  String _periodModeLabel(AppLocalizations l10n, PeriodMode mode) => switch (mode) {
        PeriodMode.day => l10n.periodTypeDay,
        PeriodMode.week => l10n.periodTypeWeek,
        PeriodMode.month => l10n.periodTypeMonth,
        PeriodMode.quarter => l10n.periodTypeQuarter,
        PeriodMode.year => l10n.periodTypeYear,
        PeriodMode.all => l10n.periodTypeAll,
        PeriodMode.custom => l10n.periodTypeCustom,
      };

  void _showTimeRangePicker(AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(l10n.timeRangeSheetTitle),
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
}
