import 'package:flutter/material.dart';

import '../report_refresh_mixin.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../widgets/donut_chart.dart';
import '../widgets/simple_bar_chart.dart';
import 'category_transactions_page.dart';
import 'group_report_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

class _CategoryItem {
  final Category? category;
  final double amount;

  const _CategoryItem({required this.category, required this.amount});
}

class _Bucket {
  final String label;
  final DateTime start;
  final DateTime end;
  final double amount;

  const _Bucket({
    required this.label,
    required this.start,
    required this.end,
    required this.amount,
  });
}

/// Số liệu của một kỳ — tách riêng khỏi state chung vì mỗi tab trong [TabBarView] tự
/// tải và giữ đúng số liệu của kỳ đó, giống `report_page.dart`.
class _CategoryBreakdownData {
  final double total;
  final double dailyAverage;
  final double threeMonthAverage;
  final List<_CategoryItem> items;
  final List<_Bucket> monthBuckets;
  final DateTime periodStart;
  final DateTime? periodEnd;

  const _CategoryBreakdownData({
    required this.total,
    required this.dailyAverage,
    required this.threeMonthAverage,
    required this.items,
    required this.monthBuckets,
    required this.periodStart,
    required this.periodEnd,
  });
}

/// Đào sâu "Chi tiêu nhiều nhất" ở màn tổng quan: gộp mọi danh mục thu (hoặc chi) lại
/// một chỗ, không cần chọn nhóm trước như [GroupReportPage] — bấm vào một danh mục ở
/// đây mới đào tiếp bằng chính [GroupReportPage] đó.
class CategoryBreakdownDetailPage extends StatefulWidget {
  final bool isIncomeSide;
  final String title;
  final String? walletId;
  final int initialPeriodIndex;
  final PeriodMode initialMode;
  final DateTimeRange? initialCustomRange;

  const CategoryBreakdownDetailPage({
    super.key,
    required this.isIncomeSide,
    required this.title,
    this.walletId,
    required this.initialPeriodIndex,
    this.initialMode = PeriodMode.month,
    this.initialCustomRange,
  });

  @override
  State<CategoryBreakdownDetailPage> createState() =>
      _CategoryBreakdownDetailPageState();
}

class _CategoryBreakdownDetailPageState
    extends State<CategoryBreakdownDetailPage>
    with TickerProviderStateMixin, ReportRefreshMixin {
  late PeriodMode _mode;
  DateTimeRange? _customRange;

  late TabController _periodTabController;
  late int _periodIndex;
  int _periodCount = TransactionPeriod.minCount;

  bool _initializing = true;
  String _currency = FinanceService.defaultCurrency;
  Map<String, Category> _categoriesById = {};

  bool _showComparison = true;
  bool _showTrend = false;

  DateTime? _earliestDate;

  final Map<int, Future<_CategoryBreakdownData>> _periodDataCache = {};

  int _periodOf(int tabIndex) => _periodCount - 1 - tabIndex;
  int _tabOf(int periodIndex) => _periodCount - 1 - periodIndex;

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
    _periodIndex = _isSinglePeriodMode
        ? 0
        : _periodIndex.clamp(TransactionPeriod.current, _periodCount - 1);
    _currency = await service.resolveCurrency(widget.walletId);

    final categories = await sl<CategoryRepository>().getCategories();
    _categoriesById = {for (final c in categories) c.id: c};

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

  Future<_CategoryBreakdownData> _periodDataFuture(int periodIndex) =>
      _periodDataCache.putIfAbsent(
        periodIndex,
        () => _fetchPeriodData(periodIndex),
      );

  Future<double> _totalFor(DateTime? start, DateTime? end) async {
    final service = sl<FinanceService>();
    final breakdown = await service.categoryBreakdown(
      currency: _currency,
      isIncomeSide: widget.isIncomeSide,
      walletId: widget.walletId,
      start: start,
      end: end,
    );
    return breakdown.fold<double>(
      0,
      (sum, c) => sum + Money.fromStorage(c.amount),
    );
  }

  Future<_CategoryBreakdownData> _fetchPeriodData(int periodIndex) async {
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
    // dịch cũ nhất làm mốc, hoặc bây giờ nếu chưa có giao dịch nào.
    final periodStart = period.start ?? _earliestDate ?? now;

    final breakdown = await service.categoryBreakdown(
      currency: _currency,
      isIncomeSide: widget.isIncomeSide,
      walletId: widget.walletId,
      start: period.start,
      end: period.end,
    );

    final items = [
      for (final entry in breakdown)
        _CategoryItem(
          category: entry.categoryId == null
              ? null
              : _categoriesById[entry.categoryId],
          amount: Money.fromStorage(entry.amount),
        ),
    ]..sort((a, b) => b.amount.compareTo(a.amount));

    final total = items.fold<double>(0, (sum, item) => sum + item.amount);
    final days = _daysElapsed(periodStart, period.end, now);
    final dailyAverage = days <= 0 ? 0.0 : total / days;

    // Không lùi quá kỳ có dữ liệu xa nhất ([_periodCount] đã tính theo giao dịch cũ
    // nhất): kỳ nào trước đó chắc chắn trống, tính vào cả trung bình lẫn biểu đồ xu
    // hướng chỉ kéo số xuống sai và vẽ ra một dải cột rỗng trông như màn hình hỏng.
    final priorCount = (_periodCount - 1 - periodIndex).clamp(0, 3);
    var priorSum = 0.0;
    for (var i = 1; i <= priorCount; i++) {
      final prior = TransactionPeriod.range(
        _mode,
        periodIndex + i,
        now: now,
        custom: _customRange,
        firstWeekday: _firstWeekday,
      );
      priorSum += await _totalFor(prior.start, prior.end);
    }
    final threeMonthAverage = priorCount == 0 ? 0.0 : priorSum / priorCount;

    final monthsBack = (_periodCount - periodIndex).clamp(1, 6);
    final monthBuckets = <_Bucket>[];
    for (var i = monthsBack - 1; i >= 0; i--) {
      final p = TransactionPeriod.range(
        _mode,
        periodIndex + i,
        now: now,
        custom: _customRange,
        firstWeekday: _firstWeekday,
      );
      monthBuckets.add(
        _Bucket(
          label: TransactionPeriod.label(
            _mode,
            periodIndex + i,
            now: now,
            custom: _customRange,
            firstWeekday: _firstWeekday,
          ),
          start: p.start ?? _earliestDate ?? now,
          end: p.end ?? now,
          amount: await _totalFor(p.start, p.end),
        ),
      );
    }

    return _CategoryBreakdownData(
      total: total,
      dailyAverage: dailyAverage,
      threeMonthAverage: threeMonthAverage,
      items: items,
      monthBuckets: monthBuckets,
      periodStart: periodStart,
      periodEnd: period.end,
    );
  }

  int _daysElapsed(DateTime start, DateTime? end, DateTime now) {
    final effectiveEnd = (end == null || end.isAfter(now)) ? now : end;
    final days = effectiveEnd.difference(start).inDays + 1;
    return days < 1 ? 1 : days;
  }

  void _openCategory(Category category, int periodIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupReportPage(
          walletId: widget.walletId,
          initialPeriodIndex: periodIndex,
          initialMode: _mode,
          initialCustomRange: _customRange,
          initialPickerTab: GroupReportPage.pickerTabFor(category.type),
          initialCategory: category,
        ),
      ),
    );
  }

  void _openTransactionList(_CategoryBreakdownData data) {
    final shown = {
      for (final item in data.items)
        if (item.category != null) item.category!.id,
    };
    // Mỗi dòng đã gộp cả danh mục con, nên danh sách cũng phải có giao dịch của chúng.
    final categoryIds = {
      ...shown,
      for (final c in _categoriesById.values)
        if (shown.contains(c.parentCategoryId)) c.id,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryTransactionsPage(
          categoryIds: categoryIds,
          title: widget.title,
          walletId: widget.walletId,
          start: data.periodStart,
          end: data.periodEnd ?? DateTime.now(),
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
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        title: Text(
          widget.title,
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
            onPressed: _initializing ? null : () => _showTimeRangePicker(l10n),
          ),
        ],
      ),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 8),
                _buildPeriodTabs(),
                const SizedBox(height: 8),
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

  /// Bọc trong `Builder` để chỉ tải đúng trang Flutter thật sự dựng — xem giải thích
  /// đầy đủ ở `report_page.dart`.
  Widget _buildPeriodPage(AppLocalizations l10n, int periodIndex) {
    return Builder(builder: (context) => _buildPeriodPageContent(l10n, periodIndex));
  }

  Widget _buildPeriodPageContent(AppLocalizations l10n, int periodIndex) {
    return FutureBuilder<_CategoryBreakdownData>(
      future: _periodDataFuture(periodIndex),
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildContent(l10n, data, periodIndex);
      },
    );
  }

  Widget _buildContent(
    AppLocalizations l10n,
    _CategoryBreakdownData data,
    int periodIndex,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildStat(l10n.overallTotal, data.total),
        const SizedBox(height: 8),
        _buildStat(l10n.dailyAverageLabel, data.dailyAverage, isAverage: true),
        const SizedBox(height: 16),
        _buildComparisonCard(l10n, data),
        const SizedBox(height: 20),
        _buildSegmentedControl(l10n),
        const SizedBox(height: 16),
        _showTrend
            ? _buildTrendChart(data)
            : _buildCategorySection(l10n, data, periodIndex),
        const SizedBox(height: 20),
        Center(
          child: GestureDetector(
            onTap: () => _openTransactionList(data),
            child: Text(
              l10n.transactionListLink,
              style: const TextStyle(
                color: AppTheme.successColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color get _amountColor =>
      widget.isIncomeSide ? AppTheme.successColor : AppTheme.errorColor;

  Widget _buildStat(String label, double value, {bool isAverage = false}) {
    return MoneyRow(
      label: label,
      amount: isAverage
          ? AppMoneyFormat.average(value, _currency)
          : AppMoneyFormat.currency(value, _currency),
      color: _amountColor,
      amountSize: 18,
    );
  }

  Widget _buildComparisonCard(
    AppLocalizations l10n,
    _CategoryBreakdownData data,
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
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.compareToThreeMonthsAvgLabel,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _showComparison = !_showComparison),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showComparison
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 16,
                      color: _showComparison
                          ? AppTheme.successColor
                          : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _showComparison ? l10n.showAction : l10n.hideAction,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _showComparison
                            ? AppTheme.successColor
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_showComparison) ...[
            const SizedBox(height: 8),
            MoneyText(
              data.threeMonthAverage <= 0
                  ? l10n.noPreviousPeriodToCompare
                  : AppMoneyFormat.average(data.threeMonthAverage, _currency),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSegmentedControl(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.subtleColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSegment(
              l10n.detailsTabLabel,
              !_showTrend,
              () => setState(() => _showTrend = false),
            ),
          ),
          Expanded(
            child: _buildSegment(
              l10n.trendTabLabel,
              _showTrend,
              () => setState(() => _showTrend = true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.cardColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    AppLocalizations l10n,
    _CategoryBreakdownData data,
    int periodIndex,
  ) {
    if (data.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            l10n.noDataForPeriod,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    final total = data.total;
    final segments = <DonutSegment>[];
    final legend = <Widget>[];

    for (final item in data.items) {
      final percent = total <= 0 ? 0.0 : item.amount / total * 100;
      final color = item.category != null
          ? parseCategoryColor(item.category!.color)
          : AppTheme.textSecondary;
      segments.add(DonutSegment(percent: percent, color: color));
      legend.add(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.15),
              ),
              child: Icon(
                item.category != null
                    ? categoryIcon(item.category!.icon)
                    : Icons.category_outlined,
                color: color,
                size: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${percent.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Center(
          child: DonutChart(segments: segments, size: 160, strokeWidth: 24),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: legend,
        ),
        const SizedBox(height: 16),
        for (final item in data.items)
          _buildCategoryRow(l10n, item, total, periodIndex),
      ],
    );
  }

  Widget _buildCategoryRow(
    AppLocalizations l10n,
    _CategoryItem item,
    double total,
    int periodIndex,
  ) {
    final category = item.category;
    final percent = total <= 0 ? 0.0 : item.amount / total;
    final color = category != null
        ? parseCategoryColor(category.color)
        : AppTheme.textSecondary;

    return GestureDetector(
      onTap: category == null
          ? null
          : () => _openCategory(category, periodIndex),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: Icon(
                category != null
                    ? categoryIcon(category.icon)
                    : Icons.category_outlined,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                category?.label ?? l10n.otherShortLabel,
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
                  maxShare: 0.45,
                  AppMoneyFormat.currency(item.amount, _currency),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${(percent * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: category == null
                  ? Colors.transparent
                  : AppTheme.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChart(_CategoryBreakdownData data) {
    return Column(
      children: [
        SimpleBarChart(
          values: [for (final b in data.monthBuckets) b.amount],
          labels: [for (final b in data.monthBuckets) b.label],
          color: _amountColor,
        ),
        const SizedBox(height: 16),
        for (final bucket in data.monthBuckets) _buildBucketRow(bucket),
      ],
    );
  }

  Widget _buildBucketRow(_Bucket bucket) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              bucket.label,
              style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
            ),
          ),
          MoneyText(
            maxShare: 0.5,
            AppMoneyFormat.currency(bucket.amount, _currency),
            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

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
          onTap: () => _showTimeRangePicker(AppLocalizations.of(context)!),
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.date_range, size: 18, color: AppTheme.primaryColor),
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
}
