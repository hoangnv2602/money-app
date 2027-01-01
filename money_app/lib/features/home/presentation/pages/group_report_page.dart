import 'package:flutter/material.dart';

import '../report_refresh_mixin.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../../category/presentation/pages/category_picker_page.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../transaction/domain/entities/transaction_period.dart';
import '../../../transaction/domain/repositories/transaction_repository.dart';
import '../widgets/donut_chart.dart';
import '../widgets/simple_bar_chart.dart';
import 'category_transactions_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

class _ChildAmount {
  final Category category;
  final double amount;

  const _ChildAmount({required this.category, required this.amount});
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

/// Số liệu của một kỳ cụ thể, cho danh mục đang chọn — tách khỏi state chung để mỗi
/// tab trong [TabBarView] tự tải và giữ đúng số liệu của kỳ đó, vuốt qua thấy ngay
/// (giống `report_page.dart` và `transaction_list_page.dart`).
class _GroupPeriodData {
  final double total;
  final double dailyAverage;
  final double threeMonthAverage;
  final List<_ChildAmount> childBreakdown;
  final List<_Bucket> dayBuckets;
  final List<_Bucket> monthBuckets;
  final DateTime periodStart;
  final DateTime? periodEnd;

  const _GroupPeriodData({
    required this.total,
    required this.dailyAverage,
    required this.threeMonthAverage,
    required this.childBreakdown,
    required this.dayBuckets,
    required this.monthBuckets,
    required this.periodStart,
    required this.periodEnd,
  });
}

/// Báo cáo đào sâu theo một danh mục ("nhóm") do người dùng tự chọn — mở từ các liên
/// kết "Xem chi tiết"/"Khoản thu"/"Khoản chi"/"Xem báo cáo theo nhóm" ở [ReportPage].
///
/// Danh mục cha (còn con): tổng + tỉ trọng từng con qua biểu đồ tròn, chạm vào một con
/// để đào sâu tiếp (đẩy thêm một trang [GroupReportPage] với danh mục con đó).
/// Danh mục không còn con (cấp cuối, tối đa 2 cấp — xem `Category.isParent`): tổng +
/// biểu đồ cột theo tuần trong kỳ, không có gì để đào sâu thêm nữa.
class GroupReportPage extends StatefulWidget {
  final String? walletId;
  final int initialPeriodIndex;

  /// Cách chia kỳ kế thừa từ nơi mở trang này — mặc định Tháng khi không truyền vào.
  final PeriodMode initialMode;
  final DateTimeRange? initialCustomRange;

  /// Tab mở sẵn khi bấm "Chọn nhóm": 0 = chi, 1 = thu, 2 = vay/nợ.
  final int initialPickerTab;

  /// Đào sâu từ một trang [GroupReportPage] khác thì đã có sẵn danh mục, không cần
  /// người dùng chọn lại.
  final Category? initialCategory;

  const GroupReportPage({
    super.key,
    this.walletId,
    required this.initialPeriodIndex,
    this.initialMode = PeriodMode.month,
    this.initialCustomRange,
    this.initialPickerTab = 0,
    this.initialCategory,
  });

  /// Tab của `CategoryPickerPage` ứng với loại danh mục: 0 = chi, 1 = thu, 2 = vay/nợ.
  static int pickerTabFor(int? type) => switch (type) {
    1 => 1,
    3 || 6 => 2,
    _ => 0,
  };

  @override
  State<GroupReportPage> createState() => _GroupReportPageState();
}

class _GroupReportPageState extends State<GroupReportPage>
    with TickerProviderStateMixin, ReportRefreshMixin {
  late PeriodMode _mode;
  DateTimeRange? _customRange;

  late TabController _periodTabController;
  late int _periodIndex;
  int _periodCount = TransactionPeriod.minCount;

  bool _initializing = true;
  List<Category> _allCategories = [];
  Category? _selected;
  String _currency = FinanceService.defaultCurrency;

  bool _showComparison = true;
  bool _showTrend = false;

  DateTime? _earliestDate;

  /// Số liệu theo kỳ, nhớ tạm để đổi tab không phải tải lại — dọn sạch mỗi khi đổi
  /// nhóm vì số liệu phụ thuộc cả nhóm lẫn kỳ.
  final Map<int, Future<_GroupPeriodData>> _periodDataCache = {};

  /// Chỉ số tab ↔ chỉ số kỳ, giống hệt quy đổi ở `report_page.dart`.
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
    _selected = widget.initialCategory;
    _init();
  }

  @override
  void dispose() {
    // Thoát ra trước khi tải xong thì thanh kỳ còn chưa được tạo.
    if (!_initializing) _disposeTabController(_periodTabController);
    super.dispose();
  }

  List<Category> get _children => _selected == null
      ? []
      : _allCategories
            .where((c) => c.parentCategoryId == _selected!.id)
            .toList();

  bool get _hasChildren => _children.isNotEmpty;

  Set<String> get _relevantCategoryIds =>
      _selected == null ? {} : {_selected!.id, ..._children.map((c) => c.id)};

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
    _allCategories = await sl<CategoryRepository>().getCategories();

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

  /// Bám theo từng khung hình lúc vuốt — xem giải thích ở `report_page.dart`.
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

  Future<_GroupPeriodData> _periodDataFuture(int periodIndex) =>
      _periodDataCache.putIfAbsent(
        periodIndex,
        () => _fetchPeriodData(periodIndex),
      );

  ({DateTime? start, DateTime? end}) _rangeOf(int periodIndex) =>
      TransactionPeriod.range(
        _mode,
        periodIndex,
        now: DateTime.now(),
        custom: _customRange,
        firstWeekday: _firstWeekday,
      );

  Future<_GroupPeriodData> _fetchPeriodData(int periodIndex) async {
    final now = DateTime.now();
    final period = _rangeOf(periodIndex);
    // "Tất cả" không có mốc đầu (start null nghĩa là "từ đầu lịch sử") — lấy ngày giao
    // dịch cũ nhất làm mốc, hoặc bây giờ nếu chưa có giao dịch nào.
    final periodStart = period.start ?? _earliestDate ?? now;

    // Kỳ đang xem + tối đa 5 kỳ liền trước, đủ cho cả "trung bình 3 tháng trước" lẫn
    // biểu đồ xu hướng 6 tháng — gộp một lượt đọc thay vì hỏi CSDL nhiều lần.
    final fetchStart = _rangeOf(periodIndex + 5).start ?? _earliestDate ?? now;

    final transactions = await sl<TransactionRepository>().getTransactions(
      walletId: widget.walletId,
      startDate: fetchStart,
      endDate: period.end,
      pageSize: 1000,
    );

    final relevantIds = _relevantCategoryIds;
    final currencies = await sl<FinanceService>().walletCurrencies();
    final relevant = transactions
        .where(
          (t) =>
              !t.excludeFromReport &&
              relevantIds.contains(t.categoryId) &&
              (currencies[t.walletId] ?? _currency) == _currency,
        )
        .toList();

    double sumInRange(DateTime start, DateTime? end) => relevant
        .where(
          (t) =>
              !t.transactionDate.isBefore(start) &&
              (end == null || !t.transactionDate.isAfter(end)),
        )
        .fold<double>(0, (sum, t) => sum + t.amount);

    final total = sumInRange(periodStart, period.end);
    final days = _daysElapsed(periodStart, period.end, now);
    final dailyAverage = days <= 0 ? 0.0 : total / days;

    // Không lùi quá kỳ có dữ liệu xa nhất ([_periodCount] đã tính theo giao dịch cũ
    // nhất): kỳ nào trước đó chắc chắn trống, tính vào trung bình chỉ kéo số xuống sai.
    final priorCount = (_periodCount - 1 - periodIndex).clamp(0, 3);
    var priorSum = 0.0;
    for (var i = 1; i <= priorCount; i++) {
      final prior = _rangeOf(periodIndex + i);
      priorSum += sumInRange(prior.start ?? _earliestDate ?? now, prior.end);
    }
    final threeMonthAverage = priorCount == 0 ? 0.0 : priorSum / priorCount;

    var childBreakdown = <_ChildAmount>[];
    if (_hasChildren) {
      final byChild = <String, double>{};
      for (final t in relevant) {
        if (t.transactionDate.isBefore(periodStart)) continue;
        if (period.end != null && t.transactionDate.isAfter(period.end!)) {
          continue;
        }
        // Giao dịch gắn thẳng vào danh mục cha (không thuộc con nào) vẫn phải hiện —
        // gộp vào một "lát" riêng dùng chính tên/icon của danh mục cha, không thì tổng
        // trên cùng khớp mà danh sách bên dưới thiếu tiền, trông như báo cáo hỏng.
        byChild[t.categoryId!] = (byChild[t.categoryId!] ?? 0) + t.amount;
      }
      childBreakdown =
          byChild.entries
              .map(
                (e) => _ChildAmount(
                  category: e.key == _selected!.id
                      ? _selected!
                      : _allCategories.firstWhere((c) => c.id == e.key),
                  amount: e.value,
                ),
              )
              .toList()
            ..sort((a, b) => b.amount.compareTo(a.amount));
    }

    final dayBuckets = _hasChildren
        ? <_Bucket>[]
        : _buildDayBuckets(periodStart, period.end ?? now, relevant);

    final monthBuckets = <_Bucket>[];
    if (_hasChildren) {
      // Không lùi quá kỳ có dữ liệu xa nhất ([_periodCount] đã tính theo giao dịch cũ
      // nhất) — không thì biểu đồ toàn cột rỗng ở đầu, trông như màn hình hỏng, đúng
      // lý do các tab kỳ ở trên cũng chặn lại như vậy.
      final monthsBack = (_periodCount - periodIndex).clamp(1, 6);
      for (var i = monthsBack - 1; i >= 0; i--) {
        final p = _rangeOf(periodIndex + i);
        final pStart = p.start ?? _earliestDate ?? now;
        monthBuckets.add(
          _Bucket(
            label: TransactionPeriod.label(
              _mode,
              periodIndex + i,
              now: now,
              custom: _customRange,
              firstWeekday: _firstWeekday,
            ),
            start: pStart,
            end: p.end ?? now,
            amount: sumInRange(pStart, p.end),
          ),
        );
      }
    }

    return _GroupPeriodData(
      total: total,
      dailyAverage: dailyAverage,
      threeMonthAverage: threeMonthAverage,
      childBreakdown: childBreakdown,
      dayBuckets: dayBuckets,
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

  /// Chia kỳ thành các khoảng theo tuần lịch (ngày đầu tuần lấy từ Cài đặt), tuần đầu
  /// và tuần cuối có thể chỉ là một phần nếu kỳ không bắt đầu/kết thúc đúng đầu tuần.
  List<_Bucket> _buildDayBuckets(
    DateTime start,
    DateTime end,
    List<Transaction> transactions,
  ) {
    final firstWeekday = sl<WeekStartCubit>().state.isoWeekday;
    final buckets = <_Bucket>[];
    var cursor = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);

    while (!cursor.isAfter(endDay)) {
      final offset = (cursor.weekday - firstWeekday + 7) % 7;
      final weekStart = cursor.subtract(Duration(days: offset));
      var weekEnd = weekStart.add(const Duration(days: 6));
      if (weekEnd.isAfter(endDay)) weekEnd = endDay;

      final amount = transactions
          .where((t) {
            final day = DateTime(
              t.transactionDate.year,
              t.transactionDate.month,
              t.transactionDate.day,
            );
            return !day.isBefore(cursor) && !day.isAfter(weekEnd);
          })
          .fold<double>(0, (sum, t) => sum + t.amount);

      buckets.add(
        _Bucket(
          label: '${cursor.day}-${weekEnd.day}',
          start: cursor,
          // Hết ngày cuối, không thì danh sách mở ra thiếu giao dịch của chính ngày đó.
          end: DateTime(weekEnd.year, weekEnd.month, weekEnd.day, 23, 59, 59),
          amount: amount,
        ),
      );
      cursor = weekEnd.add(const Duration(days: 1));
    }

    return buckets;
  }

  Future<void> _pickCategory() async {
    final picked = await Navigator.push<Category>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          // Xem gộp chỉ có ví của mình nên danh mục riêng của người khác luôn ra số 0.
          categories: widget.walletId == null ? _allCategories.mine : _allCategories,
          selected: _selected,
          initialTab: widget.initialPickerTab,
          allowCreate: false,
        ),
      ),
    );

    if (picked == null) return;
    setState(() {
      _selected = picked;
      _showTrend = false;
      _periodDataCache.clear();
    });
  }

  void _openChild(Category child, int periodIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupReportPage(
          walletId: widget.walletId,
          initialPeriodIndex: periodIndex,
          initialMode: _mode,
          initialCustomRange: _customRange,
          initialPickerTab: GroupReportPage.pickerTabFor(child.type),
          initialCategory: child,
        ),
      ),
    );
  }

  void _openTransactionList({
    required DateTime start,
    required DateTime? end,
    String? title,
    Set<String>? categoryIds,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryTransactionsPage(
          categoryIds: categoryIds ?? _relevantCategoryIds,
          title: title ?? _selected!.name,
          walletId: widget.walletId,
          start: start,
          end: end ?? DateTime.now(),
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
          l10n.reportByGroupLabel,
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
                const SizedBox(height: 16),
                Center(child: _buildGroupPill(l10n)),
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

  /// Bọc trong `Builder` để chỉ tải đúng trang Flutter thật sự dựng — xem giải thích
  /// đầy đủ ở `report_page.dart`.
  Widget _buildPeriodPage(AppLocalizations l10n, int periodIndex) {
    return Builder(builder: (context) => _buildPeriodPageContent(l10n, periodIndex));
  }

  Widget _buildPeriodPageContent(AppLocalizations l10n, int periodIndex) {
    if (_selected == null) return _buildEmptyState(l10n);

    return FutureBuilder<_GroupPeriodData>(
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

  Widget _buildGroupPill(AppLocalizations l10n) {
    final selected = _selected;

    return GestureDetector(
      onTap: _pickCategory,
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
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected == null
                    ? const Color(0xFFCBD5E1)
                    : parseCategoryColor(selected.color),
              ),
              child: selected == null
                  ? null
                  : Icon(
                      categoryIcon(selected.icon),
                      color: Colors.white,
                      size: 12,
                    ),
            ),
            const SizedBox(width: 8),
            Text(
              selected?.name ?? l10n.chooseGroupLabel,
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
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: AppTheme.textSecondary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.chooseGroupToViewReport,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  /// Tối đa 3 kỳ, dàn đều hết chiều ngang màn hình — không cuộn. Cửa sổ trượt theo
  /// kỳ đang chọn nhưng ghim lại ở hai đầu: mới nhất là kỳ hiện tại, cũ nhất là kỳ có
  /// dữ liệu xa nhất ([_periodCount] đã tính theo giao dịch cũ nhất trong máy) — không
  /// bao giờ hiện một kỳ chắc chắn trống ở rìa chỉ để cho đủ ba ô.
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

  Widget _buildContent(
    AppLocalizations l10n,
    _GroupPeriodData data,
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
        if (_hasChildren) ...[
          _buildSegmentedControl(l10n),
          const SizedBox(height: 16),
          _showTrend
              ? _buildTrendChart(data)
              : _buildChildrenSection(l10n, data, periodIndex),
        ] else
          _buildLeafSection(l10n, data),
        const SizedBox(height: 20),
        Center(
          child: GestureDetector(
            onTap: () => _openTransactionList(
              start: data.periodStart,
              end: data.periodEnd,
            ),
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

  /// Vay (3) cùng dấu số dư với thu (1); trả nợ/cho vay (6) cùng dấu với chi (2) —
  /// khớp [TxnType.balanceSign] bên `finance_calculator.dart`.
  Color get _amountColor => (_selected!.type == 1 || _selected!.type == 3)
      ? AppTheme.successColor
      : AppTheme.errorColor;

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

  Widget _buildComparisonCard(AppLocalizations l10n, _GroupPeriodData data) {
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

  static const _palette = [
    Color(0xFF2563EB),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFF94A3B8),
  ];

  Widget _buildChildrenSection(
    AppLocalizations l10n,
    _GroupPeriodData data,
    int periodIndex,
  ) {
    if (data.childBreakdown.isEmpty) {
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

    final total = data.childBreakdown.fold<double>(
      0,
      (sum, c) => sum + c.amount,
    );
    final segments = <DonutSegment>[];
    final legend = <Widget>[];

    for (var i = 0; i < data.childBreakdown.length; i++) {
      final item = data.childBreakdown[i];
      final percent = total <= 0 ? 0.0 : item.amount / total * 100;
      final color = _palette[i % _palette.length];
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
                categoryIcon(item.category.icon),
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
        for (final item in data.childBreakdown)
          _buildChildRow(item, total, periodIndex, data),
      ],
    );
  }

  Widget _buildChildRow(
    _ChildAmount item,
    double total,
    int periodIndex,
    _GroupPeriodData data,
  ) {
    final percent = total <= 0 ? 0.0 : item.amount / total;
    // Lát đại diện chính danh mục cha (giao dịch không gắn con nào) không có gì để đào
    // sâu thêm — chạm vào thì mở thẳng danh sách giao dịch, giống một danh mục lá.
    final isSelfEntry = item.category.id == _selected!.id;

    return GestureDetector(
      onTap: isSelfEntry
          ? () => _openTransactionList(
              categoryIds: {item.category.id},
              start: data.periodStart,
              end: data.periodEnd,
            )
          : () => _openChild(item.category, periodIndex),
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
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: parseCategoryColor(item.category.color),
              ),
              child: Icon(
                categoryIcon(item.category.icon),
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.category.label,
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
              color: AppTheme.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChart(_GroupPeriodData data) {
    final color = _amountColor;

    return Column(
      children: [
        SimpleBarChart(
          values: [for (final b in data.monthBuckets) b.amount],
          labels: [for (final b in data.monthBuckets) b.label],
          color: color,
        ),
        const SizedBox(height: 16),
        for (final bucket in data.monthBuckets) _buildBucketRow(bucket),
      ],
    );
  }

  Widget _buildLeafSection(AppLocalizations l10n, _GroupPeriodData data) {
    if (data.dayBuckets.isEmpty) {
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

    final color = _amountColor;

    return Column(
      children: [
        SimpleBarChart(
          values: [for (final b in data.dayBuckets) b.amount],
          labels: [for (final b in data.dayBuckets) b.label],
          color: color,
        ),
        const SizedBox(height: 16),
        for (final bucket in data.dayBuckets) _buildBucketRow(bucket),
      ],
    );
  }

  Widget _buildBucketRow(_Bucket bucket) {
    return GestureDetector(
      onTap: () => _openTransactionList(start: bucket.start, end: bucket.end),
      child: Container(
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
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            MoneyText(
              maxShare: 0.5,
              AppMoneyFormat.currency(bucket.amount, _currency),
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
}
