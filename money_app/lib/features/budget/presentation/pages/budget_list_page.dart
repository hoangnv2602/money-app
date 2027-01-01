import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/settings/month_start_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/app_percent.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/active_filter_tag.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../../../category/domain/entities/category.dart';
import '../../../category/domain/repositories/category_repository.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/budget_overview.dart';
import '../../domain/entities/budget_period_type.dart';
import '../widgets/budget_progress_row.dart';
import '../cubit/budget_cubit.dart';
import '../budget_label.dart';
import 'budget_form_page.dart';
import 'finished_budgets_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

class BudgetListPage extends StatefulWidget {
  const BudgetListPage({super.key});

  @override
  State<BudgetListPage> createState() => _BudgetListPageState();
}

class _BudgetListPageState extends State<BudgetListPage> {

  late final BudgetCubit _budgetCubit;

  /// Null = mọi loại kỳ.
  BudgetPeriodType? _filter;

  /// Ngân sách chỉ giữ id danh mục; icon và màu phải tra từ danh sách danh mục.
  Map<String, Category> _categories = const {};

  @override
  void initState() {
    super.initState();
    // Gọi một lần; trước đây load hai lần liên tiếp (constructor + microtask).
    _budgetCubit = sl<BudgetCubit>()..loadBudgets();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await sl<CategoryRepository>().getCategories();
      if (!mounted) return;
      setState(() => _categories = {for (final c in categories) c.id: c});
    } catch (_) {
      // Thiếu icon thì dòng ngân sách dùng icon mặc định, không đáng chặn cả màn hình.
    }
  }

  @override
  void dispose() {
    _budgetCubit.close();
    super.dispose();
  }

  /// Loại tiền của ví mặc định, đứng đầu khi có nhiều loại.
  String _primaryCurrency = FinanceService.defaultCurrency;

  Future<void> _loadBudgets() async {
    final primary = await sl<FinanceService>().resolveCurrency(null);
    if (mounted && primary != _primaryCurrency) setState(() => _primaryCurrency = primary);
    await _budgetCubit.loadBudgets();
  }

  /// Mở form ngân sách rồi nạp lại khi quay về — nếu không, ngân sách vừa tạo hoặc vừa
  /// sửa sẽ không xuất hiện cho tới lần mở màn hình sau.
  ///
  /// Truyền tháng đang xem xuống form: xem tháng sau rồi bấm thêm mà ngân sách rơi vào
  /// tháng hiện tại là sai.
  Future<void> _openBudgetForm({Budget? budget}) async {
    await showFullScreenSheet(
      context: context,
      builder: (_) => BudgetFormPage(
        args: BudgetFormArgs(
          budget: budget,
          month: _budgetCubit.month,
          year: _budgetCubit.year,
        ),
      ),
    );
    if (mounted) await _loadBudgets();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider<BudgetCubit>.value(
      value: _budgetCubit,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.cardColor,
          elevation: 0,
          title: Text(
            l10n.budgetTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          centerTitle: true,
          actions: [
            OptionMenuButton(options: () => _menuOptions(l10n)),
          ],
        ),
        body: Column(
          children: [
            _buildMonthNavigator(l10n),
            Expanded(child: _buildBody(l10n)),
          ],
        ),
      ),
    );
  }

  List<MenuOption> _menuOptions(AppLocalizations l10n) => [
        MenuOption.choices(
          icon: Icons.calendar_month_outlined,
          label: l10n.periodTypeLabel,
          choices: [
            for (final type in <BudgetPeriodType?>[null, ...BudgetPeriodType.values])
              MenuChoice(
                label: _filterLabel(l10n, type),
                selected: type == _filter,
                onTap: () => setState(() => _filter = type),
              ),
          ],
        ),
        MenuOption(
          icon: Icons.history,
          label: l10n.finishedBudgets,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => FinishedBudgetsPage(categories: _categories),
            ),
          ),
        ),
        MenuOption(icon: Icons.refresh, label: l10n.reload, onTap: _loadBudgets),
      ];

  String _filterLabel(AppLocalizations l10n, BudgetPeriodType? type) => switch (type) {
        null => l10n.filterAll,
        BudgetPeriodType.week => l10n.periodTypeWeek,
        BudgetPeriodType.month => l10n.periodTypeMonth,
        BudgetPeriodType.quarter => l10n.periodTypeQuarter,
        BudgetPeriodType.year => l10n.periodTypeYear,
        BudgetPeriodType.custom => l10n.periodTypeCustom,
      };

  Widget _buildMonthNavigator(AppLocalizations l10n) {
    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        final month = state is BudgetLoaded ? state.month : _budgetCubit.month;
        final year = state is BudgetLoaded ? state.year : _budgetCubit.year;

        return Container(
          color: AppTheme.cardColor,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _budgetCubit.shiftMonth(-1),
                icon: Icon(Icons.chevron_left, color: AppTheme.textSecondary),
                tooltip: l10n.previousMonth,
              ),
              Column(
                children: [
                  Text(
                    l10n.monthSlashYear(month, year),
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (MonthStart.day != 1)
                    Text(
                      '${AppDateFormat.date(DateTime(year, month, MonthStart.day))} - '
                      '${AppDateFormat.date(DateTime(year, month + 1, MonthStart.day - 1))}',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                ],
              ),
              IconButton(
                onPressed: () => _budgetCubit.shiftMonth(1),
                icon: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                tooltip: l10n.nextMonth,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    return BlocBuilder<BudgetCubit, BudgetState>(
      builder: (context, state) {
        if (state is BudgetLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is BudgetError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                const SizedBox(height: 12),
                Text(
                  l10n.couldNotLoadBudgets,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loadBudgets,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        if (state is BudgetLoaded) {
          if (state.budgets.isEmpty) {
            return _buildEmptyState(l10n);
          }
          return _buildBudgetContent(l10n, state);
        }

        return _buildEmptyState(l10n);
      },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pie_chart, size: 64, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          Text(
            l10n.noBudgetsYet,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.createBudgetToTrackSpending,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openBudgetForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.add, size: 20),
            label: Text(l10n.createBudget),
          ),
        ],
      ),
    );
  }

  /// Ngày đại diện cho tháng đang xem: hôm nay nếu là tháng này, không thì ngày đầu tháng.
  DateTime _anchor(BudgetLoaded state) {
    final now = DateTime.now();
    final start = DateTime(state.year, state.month, MonthStart.day);
    return start == MonthStart.of(now) ? now : start;
  }

  Widget _buildBudgetContent(AppLocalizations l10n, BudgetLoaded state) {
    final anchor = _anchor(state);
    final filter = _filter;
    final visible = filter == null
        ? BudgetOverview.collapseWeeks(state.budgets, anchor)
        : state.budgets.where((b) => b.periodType == filter).toList();

    // Gom theo loại tiền: một hạn mức 200 USD không cộng chung được với hạn mức VND.
    final groups = <String, List<Budget>>{};
    for (final b in visible) {
      groups.putIfAbsent(b.currency, () => []).add(b);
    }
    final currencies = BudgetOverview.sortCurrencies(groups.keys, _primaryCurrency);

    return RefreshIndicator(
      onRefresh: _loadBudgets,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (filter != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ActiveFilterTag(
                label: _filterLabel(l10n, filter),
                clearTooltip: l10n.clearFilter,
                onClear: () => setState(() => _filter = null),
              ),
            ),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Text(
                l10n.noBudgetsForFilter,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          for (final currency in currencies)
            ..._buildCurrencySection(
              l10n,
              currency,
              groups[currency]!,
              anchor,
              showCurrency: currencies.length > 1,
            ),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _openBudgetForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                l10n.createBudget,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCurrencySection(
    AppLocalizations l10n,
    String currency,
    List<Budget> budgets,
    DateTime anchor, {
    required bool showCurrency,
  }) {
    final type = _filter ?? BudgetPeriodType.month;
    // Mỗi ngân sách tuỳ chỉnh một khoảng ngày riêng, không có "kỳ chung" để cộng lại.
    final headline = type == BudgetPeriodType.custom
        ? const <Budget>[]
        : BudgetOverview.headline(budgets, type, anchor);

    final monthly = budgets.where((b) => b.periodType == BudgetPeriodType.month).toList();
    final others = budgets.where((b) => b.periodType != BudgetPeriodType.month).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return [
      if (showCurrency)
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 8, start: 4),
          child: Text(
            currency,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      if (headline.isNotEmpty) ...[
        _buildHeadlineCard(l10n, currency, type, headline),
        const SizedBox(height: 16),
      ],
      if (monthly.isNotEmpty) ...[
        _buildGroupCard(l10n.budgetGroupMonthly, monthly),
        const SizedBox(height: 16),
      ],
      if (others.isNotEmpty) ...[
        _buildGroupCard(
          _filter == null ? l10n.budgetGroupOther : _periodName(l10n, _filter!),
          others,
        ),
        const SizedBox(height: 16),
      ],
    ];
  }

  String _periodName(AppLocalizations l10n, BudgetPeriodType type) => switch (type) {
        BudgetPeriodType.week => l10n.periodTypeWeek,
        BudgetPeriodType.month => l10n.periodTypeMonth,
        BudgetPeriodType.quarter => l10n.periodTypeQuarter,
        BudgetPeriodType.year => l10n.periodTypeYear,
        BudgetPeriodType.custom => l10n.periodTypeCustom,
      };

  Widget _buildHeadlineCard(
    AppLocalizations l10n,
    String currency,
    BudgetPeriodType type,
    List<Budget> budgets,
  ) {
    final now = DateTime.now();
    final total = budgets.fold<double>(0, (sum, b) => sum + b.amount);
    final spent = budgets.fold<double>(0, (sum, b) => sum + b.spentAmount);
    final remaining = total - spent;
    final progress = total > 0 ? spent / total : 0.0;
    final isOver = remaining < 0;

    String? hint;
    if (budgets.first.coversDate(now)) {
      final days = BudgetOverview.daysLeft(budgets.first, now);
      hint = isOver
          ? l10n.daysLeftOnly(days)
          : l10n.daysLeftPerDay(
              days,
              AppMoneyFormat.currency(BudgetOverview.perDay(remaining, days, currency), currency),
            );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(100, 100),
                      painter: CircularProgressPainter(
                        progress: progress,
                        progressColor: isOver ? Colors.red : AppTheme.primaryColor,
                        backgroundColor: AppTheme.borderColor,
                        strokeWidth: 8,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          progressPercentText(progress * 100),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          l10n.spentLabel,
                          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type == BudgetPeriodType.month
                          ? l10n.monthlyLimitTitle
                          : l10n.periodLimitTitle(_periodName(l10n, type).toLowerCase()),
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppMoneyFormat.currency(total, currency),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    MoneyRow(
                      label: l10n.spentLabel,
                      amount: AppMoneyFormat.decimal(spent),
                      color: Colors.red,
                      labelSize: 12,
                      amountSize: 14,
                    ),
                    const SizedBox(height: 4),
                    MoneyRow(
                      label: isOver ? l10n.overLimit : l10n.remaining,
                      amount: AppMoneyFormat.decimal(remaining.abs()),
                      color: isOver ? Colors.red : Colors.green,
                      labelSize: 12,
                      amountSize: 14,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hint != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_outlined,
                      color: AppTheme.primaryColor, size: 16),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      hint,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupCard(String title, List<Budget> budgets) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (final budget in budgets) _buildBudgetRow(budget),
        ],
      ),
    );
  }

  Widget _buildBudgetRow(Budget budget) {
    final category = _categories[budget.categoryId];

    return InkWell(
      // Kỳ dự kiến chưa tồn tại nên sửa là sửa kỳ gốc sinh ra nó.
      onTap: () => _openBudgetForm(budget: budget.projectedFrom ?? budget),
      onLongPress: budget.isProjected ? null : () => _confirmDelete(budget),
      child: BudgetProgressRow(
        budget: budget,
        name: budgetLabel(AppLocalizations.of(context)!, budget, _categories),
        icon: category == null ? Icons.pie_chart : categoryIcon(category.icon),
        color: category == null
            ? AppTheme.primaryColor
            : parseCategoryColor(category.color),
      ),
    );
  }

  Future<void> _confirmDelete(Budget budget) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteBudgetTitle),
        content: Text(l10n.deleteBudgetConfirmMessage(budgetLabel(l10n, budget, _categories))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) await _budgetCubit.deleteBudget(budget.id);
  }
}

class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  CircularProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    this.strokeWidth = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.progressColor != progressColor;
  }
}